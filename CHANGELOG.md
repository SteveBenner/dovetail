# Changelog

All notable changes to Dovetail are recorded here. The project follows [Semantic Versioning](https://semver.org/):
rule ids are stable, the shape schema changes only with a new schema id, and the runtime's exported API follows
semver.

## [0.7.5] - 2026-12-07

### Fixed

- The class vocabulary accepts `break-words`, the long-standing Tailwind name for `overflow-wrap: break-word` that Tailwind 4 still generates beside `wrap-break-word`. A part that used it was refused with S-CSS-001 and contained, so the page showed "This part could not be built" in its place; it now builds and wraps long words as written.

## [0.7.4] - 2026-12-06

### Fixed

- A mouse pick in a `Select` now takes. The window `pointerdown` handler that closes the list on an outside press also counted a press on an option as outside, so the list unmounted before the option's `click` arrived and the value never changed; only the keyboard could choose. The handler now ignores presses inside the open listbox.

## [0.7.3] - 2026-11-30

### Fixed

- The HTTP transport works on a page served over plain HTTP from a non-local address. Its `X-Request-Id` came from `crypto.randomUUID()`, which browsers expose only in a secure context, so on such a page every module call threw `TypeError: crypto.randomUUID is not a function` and each part showed it as its error. The id now uses `crypto.randomUUID()` when present and otherwise a version 4 UUID from `crypto.getRandomValues()`, which every context has.

## [0.7.2] - 2026-11-30

### Fixed

- Try again on a crashed `Boundary` keeps keyboard focus. When the retry fails again, focus moves to the new card's Try again button; when it succeeds, focus moves to the restored part's root element, which takes `tabindex="-1"` until it loses focus. Focus moves only when it was inside the card when Try again was pressed and nothing else took it afterwards, so a part that crashes on its own never moves focus.

## [0.7.1] - 2026-11-30

### Fixed

- A `Failure` card shows its reason on up to three wrapped lines instead of cutting it to one line with an ellipsis. A build failure's reason begins with the compiler's name and the file path, so the single line hid the message that says what is wrong; the full text stays in the card's `title`.

## [0.7.0] - 2026-11-30

### Added

- `Boundary`: a host wraps each part of a panel in `<Boundary name="<cutout id>">`. A part that `runtime.contained` lists renders a warning `Failure` (role `status`, `data-health="contained"`) with the stage and the reason contained fusion recorded, and no retry. A part that throws while rendering renders a danger `Failure` (role `alert`, `data-health="crashed"`) with Try again, and the parts around it keep rendering. Props `fallback`, `crashed` and `contained` spread extra attributes onto the card in each state. A crash raises the host event `dovetail-boundary-error` with `{name, message}` in an embed, and development builds log `D-RUN-009` once. Errors thrown in event handlers or after an `await` are not caught by a boundary.
- `Failure`: the card `Boundary` renders, also exported for hosts. Props `name`, `message`, `tone` (`danger` or `warning`), `stage`, `title`, `retry` and `retryLabel`. Below a 400px card width the action moves to its own row under the message.
- `shell_css`: `dovetail.yml` takes a path or a list of paths relative to the application root. Each file is imported into `app.css` right after the Tailwind import, for the page build, the embed, contained builds and the dev server. A missing file fails with `D-CON-002`.
- Ten optional theme tokens a host may define and the shape checker accepts in `var()`: `--focus`, `--label-transform`, `--label-tracking`, `--label-family`, `--numeric-family`, `--primary-bg`, `--primary-fg`, `--primary-border`, `--primary-bg-hover` and `--primary-fg-hover`. Every component falls back to the existing tokens when they are absent, so 0.6.0 themes fuse unchanged.
- Custom properties a host can set around a component: `--card-bg`, `--card-border`, `--card-radius`, `--card-padding` and `--table-head-bg`.
- Tailwind's preflight takes its default sans and mono families from the theme's `family-sans` and `family-mono`.

### Changed

- Every component and the shell are restyled from theme tokens on the 4px grid. Controls are 32px tall (28px for `sm`), Field puts 4px between label and control, the Switch track is 40 by 24, table rows are 28px with a 1px rule, and every interactive element shows focus as a 2px outline in `--focus` or the accent, with no glow. Resting surfaces such as cards and inputs carry a 1px border and no shadow, and floating surfaces such as menus, tooltips, modals and toasts carry an elevation shadow and no border. Motion uses the motion tokens and stops under reduced motion.
- A `Button` with no `variant` renders `secondary`. In 0.6.0 it rendered `primary`, so a caller that relied on the old default now gets a quieter button; pass `variant="primary"` to keep the old look. The danger variant is a tinted fill with a danger border, and a loading button keeps its label at full strength while the bar moves.
- The checked Checkbox and the on Switch take the primary treatment (`--primary-bg`, `--primary-border`, `--primary-fg`), so an outlined primary theme gets outlined controls.
- The panel fallback card that replaces a crashed panel is now a danger `Failure` (class `dt-fallback`, role `alert`), and the not-built card is a quiet dashed placeholder.
- In a page build DovetailShell paints the `html` element with the theme's surface and color scheme, so the canvas around the app matches the theme. An embed leaves the host page alone.

### Course term exception

- `course_term_rule` allows only patch releases during a term. The instructor granted 0.7.0 an exception on 2026-11-30, recorded under `release_process.course_term_exceptions`. Without opting in, existing callers see only the restyle and the `Button` default; no prop, class, attribute, role or accessible name is removed.

## [0.6.0] - 2026-11-30

### Added

- `typecheck_mode`: `dovetail.yml` takes `typecheck: strict | advisory | off`, and `dovetail fuse --typecheck MODE` overrides it. `strict`, the default, is the 0.5.0 behavior. `advisory` runs svelte-check with `--output machine` for every module, never fails the fuse, records `{ok, findings: [{file, line, column, severity, message}]}` per module under `type_check` in the fuse report with `file` relative to the application root, and prints one `typecheck advisory <module>: <n> errors in <files>` line per module with errors to stderr. `off` skips the step and records `{skipped: "off"}`. When `contain` is configured and `typecheck` is not set, the mode is `advisory`.
- `contain`: contained fusion. `dovetail.yml` takes `contain: { components: [<glob>...], fallback_root: <dir> }`, and `dovetail fuse` takes `--contain GLOB` (repeatable) and `--fallback-root DIR`. Globs are relative to each panel directory. The fallback of a component at a root-relative path is `<fallback_root>/<that path>`, and a component without a fallback file cannot be contained. With contain on, fuse copies each panel to `<out>/staged/<module>/panel` and works only on the copies. A component with an error finding at the checks step, a component named by a failed node build, and (in strict mode) a component with a type error is replaced by its fallback instead of failing the fuse. A panel finding in a file that is not containable, such as a view the host requires that a component left out, is resolved by bisection: every differing containable file is replaced, then restored one at a time, and only those whose restoration brings an error back stay contained. The fuse report gains `contained: [{module, file, stage, reason, findings}]`, `<out>/generated/contained.json` maps each cutout id to `{file, stage, reason}`, and both generated registry files gain a `contained` field. The CLI prints `contained <module> <file> (<stage>): <reason>` to stderr and exits 0. Without the setting, the registry files are unchanged and nothing is staged.
- `runtime.contained`: the runtime types `Registry.contained` as optional, stores it at boot as a read-only `runtime.contained` (an empty object when the registry has none), and exports `runtime` from `@dovetail/runtime/internal` for a later release's boundary to read. No component renders it yet.
- `cli_details`: when `dovetail fuse` fails the CLI keeps its first line `<code> <message>` and then prints each finding as `<file>:<line>:<column> <rule> <severity> <message>` and the last 60 lines of an `output` detail. Exit codes are unchanged.

### Changed

- `argv_launch`: svelte-check and the node build launch through `Open3.capture2e` with argument arrays, so a path that holds a space or a quote works.

### Course term exception

- `course_term_rule` allows only patch releases during a term. The instructor granted 0.6.0 an exception on 2026-11-30, recorded under `release_process.course_term_exceptions`. Every addition is opt-in: without the new settings the fuse output matches 0.5.0, so nothing a student runs changes and no announcement is needed.

## [0.5.0] - 2026-10-28

### Added

- A cutout component can carry its own wording. One `<script module lang="ts">` calls `messages('<cutout_id>', {...})` with a strict JSON object of locale to `{key: text}`. Every key starts with the cutout id. en-US is required, other locales fall back to en-US, and the limits are 40 keys per locale and 200 characters per value. The runtime merges the block after the panel's own messages, drops entries that break a limit, and warns about each drop in development. `messages` is exported from `@dovetail/runtime`, from the per-module bind files and from the live runtime.
- `dovetail messages check --panels` reports an invalid cutout block as `cutout_block_invalid`.

### Fixed

- The shape checker treats Svelte 5's bare `<script module>` as a module script, the same as `context="module"`.

### Course term exception

- `course_term_rule` allows only patch releases during a term. The instructor granted 0.5.0 an exception on 2026-10-28, recorded under `release_process.course_term_exceptions`. A student's panels needed wording that the shared messages file did not have. Existing behaviour does not change. The student announcement names the block, its limits and the en-US fallback.

## [0.4.2] - 2026-10-13

### Fixed

- The README's Licence section no longer says that no licence file ships. `LICENSE` carries the AGPL-3.0 text that the package declares. Whether to move to a permissive licence is still an open question in the specification.

## [0.4.1] - 2026-10-13

### Fixed

- `LICENSE` carries the GNU AGPL-3.0 text that `dovetail.gemspec` declares (`AGPL-3.0-only`), and the gem includes it in `spec.files`. The AGPL requires its text to travel with the code.
- `runtime/package.json` and `specs/dovetail.spec.yml` now carry the same version as `VERSION` and `lib/dovetail/version.rb`. They had stayed at 0.3.2 through 0.4.0.

## [0.4.0] - 2026-10-03

### Added

- The shape checker knows every runtime component's props. `lib/dovetail/shape/components.yml` is generated from the
  runtime's `Props` interfaces by `bin/components-table` (`--check` exits 1 when it is stale) and ships in the
  exported checker.
- Rule `S-PROP-001` (warning, strict profile) reports an attribute given to an imported `@dovetail/runtime`
  component that the component does not declare, for example `label` on `Select`, which `svelte-check` rejects
  during `dovetail fuse`. It never fires on spreads, directives other than `bind:`, `this`, `slot`, `key`, or a
  component that takes `...rest`.

## [0.3.2] - 2026-09-30

### Added

- Every operation call carries `Accept-Language` with the active locale code, so a server may localize what it
  answers (labels drawn from its own data, for example) without a panel passing the locale itself.

## [0.3.1] - 2026-09-30

### Added

- `Select` takes `aria-label` and `data-testid`, set on its trigger, so a picker can be labelled and found without a
  spread attribute or a wrapping element.
- `dovetail messages check`, given the shell (`--app` or `dovetail.yml`), reports `missing_runtime_key` for each
  runtime `dovetail.*` key the shell's `messages/<locale>.json` does not translate, for every locale other than en-US
  that the shell or a panel ships. The shell's entries already override the runtime's; the spec now says so.

### Fixed

- The live-component loader read any text `from'` in a compiled component as an import, so a message key ending in
  `from` failed the whole panel with a disallowed import. It now rewrites only import and export statements and
  dynamic `import()` calls.

## [0.3.0] - 2026-09-28

### Added

- **Embedding.** `dovetail.yml` gains `embed` and `embed_tag` (default `dovetail-app`); `dovetail fuse` gains
  `--embed`. The fuse also builds `<out>/dist/embed/<embed_tag>.js`, the whole application as one custom element with
  an open shadow root, so any page (React, Vue, a server template, plain HTML) can host it without Svelte, a build
  step or an iframe. Attributes `theme`, `locale`, `routing` (`memory` by default, or `history`), `path`, `api-base`,
  `version-policy` and `prefetch`; events `dovetail-ready`, `dovetail-route` and `dovetail-panel-error`. Host styles
  do not reach in and Dovetail's styles, including its reset, do not reach out. One element per tag may be mounted
  (`D-RUN-007`). An invalid `embed_tag` fails with `D-CFG-001`; a live build skips the embed build and says why. See
  [Embedding](docs/guides/embedding.md).
- **Open schemas.** `dovetail compile` also writes `schema-open/<module>.schema.json`, the same schemas without
  `additionalProperties: false`, for backends and other clients that validate with a standard JSON Schema validator
  and must accept the optional fields a compatible change adds.
- **`dovetail contract compat <old> <new> [--format text|json]`** and `Dovetail::Negotiation.compat`: for every
  operation and event of the old contract, whether the changes between two versions leave it compatible, following
  every type its input, output or payload reaches.
- **Negotiated responses.** A server may answer an older version's call to a compatible operation with
  `negotiated: {requested, served}`; the runtime accepts it after validating the data against the panel's own output
  schema, and the result carries `negotiated`. A `contract_version_mismatch` may carry `supported_versions`.
  `DovetailShell` gains `versionPolicy` (`strict` by default; `tolerant` also accepts undeclared responses and server
  events at another version when they validate). Development builds log `D-RUN-008` once per accepted operation or
  event.
- **Prefetch.** Registry entries carry `prefetch`, the view data operations that take no input and are idempotent.
  On every route change the shell starts them for every panel placed on the route, in parallel and through the
  transport's limits; a panel's first call within 5 seconds takes the held result. `DovetailShell` gains `prefetch`
  (default `true`). The fuse writes `<out>/prefetch.json`, the operations per route, for backends and edges.
- `DovetailShell` gains `routing` and `initialPath`; a `memory` route never touches the page URL.
- Development hook `overlays.topLayer(id)`.
- Composition journeys: every overlay must be in the top layer, and with `embed` the element is checked in a
  deliberately hostile host page.

### Changed

- **Overlays render in the browser's top layer.** A blocking overlay is a native modal `dialog` with the scrim as its
  backdrop; other overlays, the toast region and the tooltip layer are manual popovers. No ancestor's `z-index`,
  transform or `overflow` can clip or cover them. Overlays keep their size, placement and styling; the modal centres
  without a transform.
- The shell's listeners, theme style, overlay and tooltip lookups and active-element reads are scoped to the root the
  application lives in (the document, or the embed element's shadow root). Routing goes through a location adapter.

### Fixed

- One Escape press closed two stacked dismissible overlays, because both the overlay and the shell handled it. It now
  closes exactly one, the topmost dismissible overlay.

## [0.2.0] - 2026-09-28

### Added

- **Live components.** `dovetail.yml` gains `live` (a list of globs) and `live_base`; `dovetail fuse` gains
  `--live <glob>`, repeatable. A matching component is left out of the bundle; the browser fetches it at `live_base`,
  compiles it with the Svelte compiler and mounts it, so a machine with only Ruby and a Chromium can render an edited
  component with no build. The Svelte runtime and `@dovetail/runtime` (with its `components`, `icons` and `internal`
  entries) are each built once as a shared ES module and named in an import map in `index.html`, so bundled and live
  code use one instance of each. A live component may import `@dovetail/runtime` and its `components`, `icons` and
  `internal` entries, `svelte` and its entries, its own module's generated client, type-only imports of generated
  types, and another live file by a relative path; anything else fails with a message naming the specifier.
  A fetch, compile or import failure renders inside the panel's existing fallback card with the compiler's message
  and logs one `console.error` naming the file. `dovetail fuse --verify`'s own server serves live sources for a live
  build; a build with no live globs is unchanged. See [Live components](docs/guides/live-components.md).
- **`dovetail checker export <dir>`**: writes a self-contained copy of the shape checker, standard library only, that
  runs `dovetail check`, `dovetail brief`, `dovetail rules` and `dovetail --version` from its own directory on Ruby
  2.6.10 and later with no repository, no bundler and no gems. It takes exactly one argument; a flag or a second
  argument fails with D-USE-001 instead of being taken for the directory.
- Development hooks `focusInside(id)` and `homeModule()`, and a `data-dovetail-overlay` attribute naming each open
  overlay.

### Changed

- The overlay host moves focus into every overlay when it opens, to its first focusable element or the overlay itself;
  a blocking overlay still also traps it. A non-blocking popover used to open with focus left behind.
- The composition verifier judges a non-blocking overlay by where focus is instead of by the focus trap it never has,
  and looks for a view the panel places in a tile slot on the home module's route, where tiles render.
- The shell template's `index.html` declares an empty favicon, so a new app does not request `/favicon.ico` and log a
  404 on first load.

### Fixed

- `Tooltip` no longer writes its state while it is being torn down. Closing an overlay with Escape while its close
  button's tooltip was pending could fire the tooltip's timer, or its focusout handler, after the overlay unmounted,
  which Svelte reports as `state_unsafe_mutation`. A bundled build hid the race; a live build exposed it on every
  Escape close. The tooltip now clears its timer on destroy and hides in a microtask, outside Svelte's flush.
- `NumberInput` normalises its value on blur in a microtask. A focused input removed during a render fires blur
  inside Svelte's flush, where the old synchronous write threw `state_unsafe_mutation`.
- Runtime icons beside a text label (field errors, checkboxes, selects, table sort carets, empty, error and unavailable
  states, stats, toasts, fallback and not-built cards, icon buttons) are `aria-hidden`, so axe reports no
  `svg-img-alt` on any panel.
- A live component's own generated client (`$generated/client/<module>`) now resolves: the vendor build compiles each
  module's client and the import map names it. Before, every live component that called its module failed to load.
- A live build's import map names Svelte's `internal/flags/legacy`, `async` and `tracing` entries, which compiled
  components import; before, a live component compiled with those flags failed to load.
- The live loader accepts `@dovetail/runtime/components`, `/icons` and `/internal`, which the checker already allowed
  and the import map already named.

## [0.1.0] - 2026-09-28

The first release: contracts, the compiler, the shape checker, the fuser, the composition verifier and the Svelte 5
runtime, with the starter shell and panel.

### Added

- **Contract DSL.** One module's interface in Ruby: types with field options, operations, events, dependencies and
  the panel's shape (slots, views, capabilities, routes, props, tokens, storage keys, shortcuts, overlays). A contract
  file is parsed with Ripper and accepted only when every construct is one the DSL uses, then evaluated in an empty
  context. Misspelled options and values outside a statement's allowed set fail with the file and line.
- **Validation** C001 to C007 across all contracts together, including a module's routes living in its own
  namespace (`/<module id>` with `_` written as `-`) and breaking changes that keep their version.
- **`dovetail compile`**: JSON Schema, TypeScript types, a typed data client, the shape, the brief, the registry
  entry and the contract model per module, byte-identical on Ruby 2.6.10, 3.3 and 4.0.
- **The brief**: a plain-language account of what a panel may and may not do, for its author and their AI agent.
- **`dovetail check`**: the pure-Ruby shape checker, 32 rules across the nine seams plus tokens, markup, messages,
  view states and dependencies. It tracks aliases of `window`, `globalThis`, `self` and `document`, including
  destructuring, and reports what it cannot read as a warning rather than treating it as safe. Text and JSON output;
  strict and relaxed profiles; `--changed` for one file. Also accepts the form Reach calls,
  `dovetail check --require-signed <shape.json>`.
- **Shape signing**: `dovetail sign` with RSA-PSS and SHA-256 over canonical JSON; keys from `--public-key`,
  `DOVETAIL_PUBLIC_KEYS` or `dovetail.yml`, with several keys accepted for rotation.
- **`dovetail fuse`**: validates every contract, checks every panel, type-checks panels against their generated
  types, detects shortcut and overlay collisions between panels, checks every theme supplies every token, generates
  the shell registry, and builds with Vite. `<out>/dist` holds only the production bundle; the report is
  `<out>/fuse-report.json`. With `node: false` it decides everything without Node.
- **`dovetail verify`**: drives a development build in headless Chrome through Ferrum and runs the composition
  journeys (overlays, stacked overlays, routes, events, forced view states, leaks, slot bounds, crashes and an
  axe-core pass), failing on any uncaught exception, unhandled rejection, `console.error` or failed request.
- **`@dovetail/runtime`**: the shell host with placement and routing, a panel host with an error boundary and a
  failure budget, one primitive per seam, translations in ICU MessageFormat with locale formatting, and 18 components
  styled only from theme tokens. The HTTP transport limits each module to six requests in flight and ten a second,
  retries only idempotent operations with full-jitter backoff, honours `Retry-After`, has a circuit breaker with a
  single half-open probe and kill switches; server events arrive over Server-Sent Events. About 43 KB gzipped.
- **`dovetail new`**: a starter shell with apple-noir, apple-austere and tronwave themes mapped onto Dovetail's
  tokens, and a starter panel with a working view.
- **`dovetail dev`**: a development server that re-checks each changed file and shows findings in the terminal and
  an in-page toolbar that can force view states and crash a panel; `--static` serves findings without Node.
- **`dovetail messages check`**, `dovetail rules`, `dovetail brief`, `dovetail contract lint|diff|show`.
- Guides and reference under `docs/`.

### Known limitations

- The shell passes no props to panels yet: `prop` is declared and typed, and `useProps()` returns an empty object.
- `dovetail verify` needs Ruby 3.0 or newer; everything else runs on Ruby 2.6.10.
- The gem and the npm package are not published; use a checkout.
- The licence is declared as AGPL-3.0-only and is not final.
