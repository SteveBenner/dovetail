require "optparse"
require "json"
require "dovetail/fuse"

module Dovetail
  module CLI
    module Fuse
      class << self
        def run(args, stdout:, stderr:)
          app = nil
          panels = []
          verify = false
          out = nil
          development = false
          live = []
          embed = false
          typecheck = nil
          contain = []
          fallback_root = nil
          OptionParser.new do |o|
            o.on("--app DIR") { |v| app = v }
            o.on("--panels DIR") { |v| panels << v }
            o.on("--verify") { verify = true }
            o.on("--out DIR") { |v| out = v }
            o.on("--development") { development = true }
            o.on("--live GLOB") { |v| live << v }
            o.on("--embed") { embed = true }
            o.on("--typecheck MODE") { |v| typecheck = v }
            o.on("--contain GLOB") { |v| contain << v }
            o.on("--fallback-root DIR") { |v| fallback_root = v }
          end.parse!(args)

          unless app
            raise Dovetail::Error.new("D-USE-001", "--app is required")
          end

          begin
            report = Dovetail::Fuse.run(app: app, panel_dirs: panels, verify: verify, out: out, development: development, live: live, embed: embed, typecheck: typecheck, contain: contain, fallback_root: fallback_root)
            print_advisories(report, stderr)
            print_contained(report, stderr)
            stdout.puts("fused #{report["panels"].length} panels") unless Dovetail::CLI.quiet
            0
          rescue Dovetail::Error => e
            stderr.puts("#{e.code} #{e.message}")
            print_details(e, stderr)
            case e.code
            when "D-CON-002", "D-CON-003", "D-FUS-001", "D-FUS-002", "D-FUS-003", "D-FUS-004", "D-TOK-001", "D-VER-001"
              1
            else
              2
            end
          end
        end

        private

        MACHINE_LINE = /\A\d+ (ERROR|WARNING) "((?:[^"\\]|\\.)*)" (\d+):(\d+) "((?:[^"\\]|\\.)*)"\z/
        OUTPUT_TAIL = 60

        def print_advisories(report, stderr)
          step = report["steps"]["type_check"]
          return unless step.is_a?(Hash)
          step.each do |mod, result|
            next unless result.is_a?(Hash) && result["findings"].is_a?(Array)
            errors = result["findings"].select { |f| f["severity"] == "error" }
            next if errors.empty?
            files = errors.map { |f| f["file"] }.uniq
            stderr.puts("typecheck advisory #{mod}: #{errors.length} errors in #{files.join(", ")}")
          end
        end

        def print_contained(report, stderr)
          Array(report["contained"]).each do |entry|
            stderr.puts("contained #{entry["module"]} #{entry["file"]} (#{entry["stage"]}): #{entry["reason"]}")
          end
        end

        def print_details(error, stderr)
          details = error.details
          return unless details.is_a?(Hash)
          Array(details[:findings]).each do |f|
            next unless f.is_a?(Hash)
            location = f["file"] ? "#{f["file"]}:#{f["line"]}:#{f["column"]}" : f["module_id"]
            stderr.puts([location, f["rule"], f["severity"], f["message"].to_s.gsub(/\s+/, " ")].compact.join(" "))
          end
          output = details[:output]
          return unless output.is_a?(String)
          output.lines.last(OUTPUT_TAIL).each do |line|
            stderr.puts(machine_to_finding(line.chomp))
          end
        end

        def machine_to_finding(line)
          match = MACHINE_LINE.match(line)
          return line unless match
          file = decode(match[2])
          "#{file}:#{match[3]}:#{match[4]} typecheck #{match[1].downcase} #{decode(match[5]).gsub(/\s+/, " ")}"
        end

        def decode(quoted)
          JSON.parse("\"#{quoted}\"")
        rescue JSON::ParserError
          quoted
        end
      end
    end
  end
end
