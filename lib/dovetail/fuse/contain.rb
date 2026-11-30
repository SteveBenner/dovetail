# frozen_string_literal: true

require "fileutils"
require_relative "../shape"

module Dovetail
  class Fuse
    class Contain
      REASON_LIMIT = 240
      BLOCK_LINES = 40
      ANSI = /\e\[[0-9;?]*[ -\/]*[@-~]/.freeze
      TOKEN = /[^\s"'`()<>\[\]{},;|]+/.freeze
      POSITION = /(?::\d+){1,2}\z/.freeze

      attr_reader :entries

      def initialize(root:, out:, globs:, fallback_root:)
        @root = File.expand_path(root)
        @out = File.expand_path(out)
        @globs = globs
        @fallback_root = fallback_root
        @staged = {}
        @originals = {}
        @entries = []
      end

      def stage(mod, source_dir, contract_path)
        source_dir = File.expand_path(source_dir)
        target = File.join(@out, "staged", mod)
        FileUtils.rm_rf(target)
        panel_target = File.join(target, "panel")
        FileUtils.mkdir_p(panel_target)
        FileUtils.cp_r(File.join(source_dir, "."), panel_target)
        FileUtils.cp(contract_path, File.join(target, "contract.rb")) if File.file?(contract_path)
        @staged[mod] = { source: source_dir, panel: panel_target }
        @originals[mod] = containable(mod).each_with_object({}) do |rel, h|
          h[rel] = File.binread(File.join(panel_target, rel))
        end
        panel_target
      end

      def staged_dir(mod)
        @staged.fetch(mod)[:panel]
      end

      def containable(mod)
        return [] if @fallback_root.nil?
        dir = staged_dir(mod)
        @globs.flat_map { |g| Dir.glob(g, base: dir) }
              .uniq
              .sort
              .select { |rel| File.file?(File.join(dir, rel)) && File.file?(fallback_path(mod, rel)) }
      end

      def scrub(mod, text)
        text.gsub(staged_dir(mod) + File::SEPARATOR, root_relative(mod, ""))
      end

      def contained?(mod, rel)
        @entries.any? { |e| e[:module] == mod && e[:rel] == rel }
      end

      def fixable(mod)
        containable(mod).reject { |rel| contained?(mod, rel) }
      end

      def root_relative(mod, rel)
        source = @staged.fetch(mod)[:source]
        prefix = "#{@root}#{File::SEPARATOR}"
        base = source.start_with?(prefix) ? source[prefix.length..-1] : source
        File.join(base, rel).gsub(File::SEPARATOR, "/")
      end

      def check_panel(mod, shape, profile)
        first = run_check(mod, shape, profile)
        return first if first.errors == 0
        report = first
        loop do
          hit = error_files(report) & fixable(mod)
          break if hit.empty?
          hit.each do |rel|
            contain(mod, rel, stage: "checks", findings: findings_for(mod, report, rel))
          end
          report = run_check(mod, shape, profile)
          return report if report.errors == 0
        end
        bisect(mod, shape, profile, first)
      end

      def contain(mod, rel, stage:, findings:, reason: nil)
        swap_to_fallback(mod, rel)
        record(mod, rel, stage, findings, reason)
      end

      def contain_from_build(mod, rel, output)
        block = error_block(mod, rel, strip_ansi(output))
        headline = block.lines.find { |l| l =~ /error/i } || block.lines.first
        contain(mod, rel, stage: "build", findings: block, reason: one_line(headline, mod, rel))
      end

      def report
        @entries.map do |e|
          { "module" => e[:module], "file" => e[:file], "stage" => e[:stage], "reason" => e[:reason], "findings" => e[:findings] }
        end
      end

      def contained_map
        @entries.each_with_object({}) do |e, h|
          h[e[:id]] = { "file" => e[:file], "stage" => e[:stage], "reason" => e[:reason] }
        end.sort.to_h
      end

      def build_failures(output, bases)
        @bases = bases
        text = strip_ansi(output)
        wanted = {}
        @staged.keys.each do |mod|
          fixable(mod).each { |rel| wanted[File.join(staged_dir(mod), rel)] = [mod, rel] }
        end
        found = []
        text.scan(TOKEN) do |token|
          path, = split_token(token)
          candidates(path).each do |abs|
            hit = wanted[abs]
            found << hit if hit && !found.include?(hit)
          end
        end
        found
      end

      def total_containable
        @staged.keys.sum { |mod| containable(mod).length }
      end

      private

      def run_check(mod, shape, profile)
        Dovetail::Shape.check(panel_dir: staged_dir(mod), shape: shape, profile: profile)
      end

      def error_files(report)
        report.findings.select { |f| f.severity == "error" }.map(&:file).uniq
      end

      def findings_for(mod, report, rel)
        report.findings.select { |f| f.severity == "error" && f.file == rel }.map { |f| mapped(mod, f) }
      end

      def mapped(mod, finding)
        h = finding.to_h
        h["file"] = root_relative(mod, h["file"])
        h
      end

      def bisect(mod, shape, profile, first)
        candidates = fixable(mod).select { |rel| differs_from_fallback?(mod, rel) }
        failure = lambda do
          raise Dovetail::Error.new("D-FUS-001", "panel #{mod} failed its checks", findings: first.to_h["findings"])
        end
        failure.call if candidates.empty?
        candidates.each { |rel| swap_to_fallback(mod, rel) }
        failure.call if run_check(mod, shape, profile).errors > 0
        candidates.each do |rel|
          swap_to_original(mod, rel)
          attempt = run_check(mod, shape, profile)
          next if attempt.errors == 0
          errors = attempt.findings.select { |f| f.severity == "error" }.map { |f| mapped(mod, f) }
          swap_to_fallback(mod, rel)
          record(mod, rel, "checks", errors, nil)
        end
        run_check(mod, shape, profile)
      end

      def differs_from_fallback?(mod, rel)
        File.binread(File.join(staged_dir(mod), rel)) != File.binread(fallback_path(mod, rel))
      end

      def fallback_path(mod, rel)
        File.join(@fallback_root, root_relative(mod, rel))
      end

      def swap_to_fallback(mod, rel)
        FileUtils.cp(fallback_path(mod, rel), File.join(staged_dir(mod), rel))
      end

      def swap_to_original(mod, rel)
        File.binwrite(File.join(staged_dir(mod), rel), @originals.fetch(mod).fetch(rel))
      end

      def record(mod, rel, stage, findings, reason)
        file = root_relative(mod, rel)
        text = reason || reason_from_findings(findings)
        @entries << {
          module: mod,
          rel: rel,
          file: file,
          id: cutout_id(mod, rel, file),
          stage: stage,
          reason: text[0, REASON_LIMIT],
          findings: findings
        }
      end

      def reason_from_findings(findings)
        first = Array(findings).first
        return "contained" unless first.is_a?(Hash)
        one_line("#{first["rule"]} #{first["message"]}".strip)
      end

      def one_line(text, mod = nil, _rel = nil)
        line = text.to_s
        line = scrub(mod, unstage(line)) if mod
        line.gsub(/\s+/, " ").strip
      end


      def cutout_id(mod, rel, file)
        text = File.read(fallback_path(mod, rel))
        match = text.match(/data-cutout\s*=\s*(?:"([^"{}]*)"|'([^'{}]*)')/)
        id = match && (match[1] || match[2])
        id.nil? || id.empty? ? file : id
      end

      def strip_ansi(text)
        text.gsub(ANSI, "")
      end

      def split_token(token)
        body = token.sub(/\Afile:\/\//, "")
        position = body[POSITION].to_s
        body = body.sub(POSITION, "")
        trailer = body[/[:,.]+\z/].to_s
        body = body.sub(/[:,.]+\z/, "") unless trailer.empty? || body =~ /\A\.+\z/
        [body, position, trailer]
      end

      def candidates(path)
        return [] if path.empty?
        return [File.expand_path(path)] if path.start_with?("/")
        Array(@bases).map { |base| File.expand_path(path, base) }.uniq
      end

      def unstage(text)
        text.gsub(TOKEN) do |token|
          path, position, trailer = split_token(token)
          replacement = nil
          candidates(path).each do |abs|
            @staged.each_key do |mod|
              prefix = staged_dir(mod) + File::SEPARATOR
              next unless abs.start_with?(prefix)
              replacement = root_relative(mod, abs[prefix.length..-1])
            end
            break if replacement
          end
          replacement ? replacement + position + trailer : token
        end
      end

      def error_block(mod, rel, output)
        path = File.join(staged_dir(mod), rel)
        lines = output.lines
        start = lines.index do |l|
          l.scan(TOKEN).any? { |t| candidates(split_token(t).first).include?(path) }
        end || 0
        block = []
        lines[start..-1].each do |l|
          break if !block.empty? && (l.strip.empty? || l =~ /\A\s+at /)
          block << l
          break if block.length >= BLOCK_LINES
        end
        scrub(mod, unstage(block.join))
      end
    end
  end
end
