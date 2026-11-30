# Dovetail

Dovetail is a typed UI framework for fusing independently built frontend modules into one application that works the
first time.

Many people build panels apart, at the same time or not, against one shared backend. Each panel is cut to a contract,
the way each side of a dovetail joint is cut separately, and the pieces only go together when both sides match the
joint. A panel that passes its checks fuses with every other panel that passes theirs, with no coordination between
their authors.

Inside its slot a panel's author is free: layout, wording, charts, components and motion are theirs. Dovetail governs
only the effects that cross the slot's edge, the nine seams: overlays, navigation, storage, events, data, keyboard,
lifecycle, identity and layout.

## How it fits together

```
contract.rb --compile--> shape.json + brief.md --> the panel's author (and their AI agent)
                    \--> types, client, schema          |
                                                        v
                                     dovetail check  (every change, pure Ruby)
                                                        |
all panels + the shell ----------> dovetail fuse --verify --> one application
```

1. **Contract.** Each module declares its interface in a small Ruby DSL: its types, the operations its panel may call,
   the events it sends and hears, and the shape of its panel.
2. **Compile.** Dovetail turns each contract into JSON Schema, TypeScript types, a typed data client, the panel's
   shape and a plain-language brief.
3. **Check.** The shape checker reads the panel's Svelte, TypeScript and CSS and refuses anything that crosses the slot
   edge without its primitive. It runs on Ruby 2.6.10 with the standard library only, so it runs anywhere.
4. **Fuse.** The fuser checks every panel together, catches collisions between them, generates the shell's registry
   and builds the application.
5. **Verify.** The composition verifier drives the fused application in headless Chrome and exercises every seam
   across panels: overlays, routes, events, view states, unmounting, slot bounds and crashes.

## Requirements

| For | Needs |
| --- | --- |
| Contracts, compile, check, fuse without a build | Ruby 2.6.10 to 4.0.x, standard library only |
| Building the application, type checks, `dovetail dev` | Node 22 or newer |
| `dovetail verify` | Ruby 3.0 or newer, the `ferrum` gem, and Chrome or Chromium |

## Setting up a checkout

```console
$ git clone git@github.com:SteveBenner/dovetail.git
$ cd dovetail
$ (cd runtime && npm install && npm run build)
$ bundle config set --local path vendor/bundle
$ bundle install --with verify
$ ruby exe/dovetail --version
dovetail 0.3.2
```

Put `exe/` on your `PATH` or call `ruby path/to/dovetail/exe/dovetail`.

## A first application

```console
$ dovetail new shell myapp
$ cd myapp
$ dovetail new panel finance
$ dovetail fuse --app ui --verify
```

[Getting started](docs/guides/getting-started.md) walks through it.

## Type check mode

`dovetail.yml` takes `typecheck: strict | advisory | off`, and `dovetail fuse --typecheck MODE` overrides it.

- `strict` (the default) fails the fuse with `D-FUS-001 type check failed for <module>` when svelte-check reports an error.
- `advisory` never fails the fuse. The `type_check` entry of `<out>/fuse-report.json` holds `{ok, findings: [{file, line, column, severity, message}]}` for each module, with `file` relative to the application root, and the CLI prints `typecheck advisory <module>: <n> errors in <files>` to stderr for each module with errors.
- `off` skips the step and records `{skipped: "off"}`.

When `contain` is configured and `typecheck` is not set, the mode is `advisory`.

## Contained fusion

By default one component that fails its checks or its build fails the whole fuse. Contained fusion replaces such a component with a known good fallback and fuses the rest.

```yaml
contain:
  components:
    - src/cutouts/*.svelte
  fallback_root: fallbacks
```

`components` are globs relative to each panel directory. `fallback_root` is relative to the application root: the fallback of a component at `modules/finance/panel/src/cutouts/Chart.svelte` is `fallbacks/modules/finance/panel/src/cutouts/Chart.svelte`, and a component without a fallback file cannot be contained. `dovetail fuse --contain GLOB` (repeatable) and `--fallback-root DIR` set the same values from the command line.

With contain on, fuse copies each panel to `<out>/staged/<module>/panel` and its `contract.rb` to `<out>/staged/<module>/contract.rb`, and every later step reads the copies. A component is contained when

- the shape checker reports an error in it (stage `checks`). An error in a file that is not containable, such as a view the host requires that a component left out, is resolved by bisection: every containable file that differs from its fallback is replaced, and then restored one at a time. Only the files whose restoration brings an error back stay contained. If the panel still fails with every fallback in place, the fuse fails with `D-FUS-001` as before.
- a failed node build names it (stage `build`). Fuse builds again, once for each contained file, and fails with `D-FUS-004` when a failure names no containable file.
- svelte-check reports a type error in it while the mode is `strict` (stage `typecheck`). In `advisory` mode type errors are only reported.

Contained components are recorded in three places:

- `<out>/fuse-report.json` gains `contained: [{module, file, stage, reason, findings}]`. `reason` is one line of at most 240 characters.
- `<out>/generated/contained.json` is an object keyed by the component's cutout id, the first static `data-cutout` attribute in its fallback file or else its root-relative path. Each value is `{file, stage, reason}`.
- `registry.generated.ts` and `registry.development.generated.ts` gain a `contained` field holding the same object, an empty one when nothing was contained. Without contain both files are unchanged.

The CLI prints `contained <module> <file> (<stage>): <reason>` to stderr for each contained file and exits 0 when the fuse otherwise succeeded.

The runtime stores the registry's `contained` field at boot as a read-only `runtime.contained`, an empty object when the registry has none, and exports `runtime` from `@dovetail/runtime/internal`.

## Boundaries

A panel built from many parts wraps each part in a `Boundary` named by the part's cutout id, so one broken part shows as broken and the rest of the panel keeps working:

```svelte
<script lang="ts">
  import { Boundary } from '@dovetail/runtime';
  import Lookup from './cutouts/Lookup.svelte';
</script>

<Boundary name="orders.lookup" fallback={{ 'data-cutout': 'orders.lookup' }}>
  <Lookup />
</Boundary>
```

- When contained fusion replaced the part, `runtime.contained` has an entry for its name and the boundary renders a warning `Failure` card instead of the fallback: role `status`, `data-health="contained"`, the stage and the reason the fuse recorded, and no retry.
- When the part throws while rendering, the boundary renders a danger `Failure` card with Try again: role `alert`, `data-health="crashed"`. Pressing Try again from the keyboard keeps focus: on the new Try again when the part fails again, on the part's root when it recovers. In an embed it raises the host event `dovetail-boundary-error` with `{name, message}`, and a development build logs `D-RUN-009`.
- `fallback`, `crashed` and `contained` are attributes spread onto the card, so a host can keep its own hooks, such as `data-cutout` or `data-state`, on whatever replaces the part.
- Errors thrown in event handlers or after an `await` are not render errors, and a boundary does not catch them.

`Failure` is exported too, for a host that wants the same card elsewhere: props `name`, `message`, `tone` (`danger` or `warning`), `stage`, `title`, `retry` and `retryLabel`. Below a 400px card width its action moves to its own row, and the reason wraps to at most three lines.

## Host stylesheet and optional tokens

`shell_css` in `dovetail.yml` names one stylesheet or a list, relative to the application root. `app.css` imports each right after the Tailwind import, for the page build, the embed, contained builds and the dev server. A missing file fails with `D-CON-002`.

```yaml
shell_css: ui/shell.css
```

Declare a layer after Tailwind's in the host stylesheet (for example `@layer theme, base, components, utilities, host;`) so its framing beats utility classes. Component styles are unlayered and win over every layer; to adjust a component inside your framing, set its custom properties: `--card-bg`, `--card-border`, `--card-radius`, `--card-padding` and `--table-head-bg`.

A theme may also define ten optional tokens, which the shape checker accepts in `var()`: `--focus`, `--label-transform`, `--label-tracking`, `--label-family`, `--numeric-family`, `--primary-bg`, `--primary-fg`, `--primary-border`, `--primary-bg-hover` and `--primary-fg-hover`. Components fall back to the vocabulary tokens when they are absent, so a theme written for 0.6.0 fuses unchanged. Tailwind's preflight takes its default families from the theme's `family-sans` and `family-mono`.

## Error details

When `dovetail fuse` fails, the CLI prints `<code> <message>` and then the details: each finding as `<file>:<line>:<column> <rule> <severity> <message>`, and the last 60 lines of the `output` detail.

## Documentation

Guides:

- [Getting started](docs/guides/getting-started.md)
- [Writing a contract](docs/guides/writing-a-contract.md)
- [The nine seams](docs/guides/the-nine-seams.md)
- [Working with an AI agent and a brief](docs/guides/working-with-an-ai-agent.md)
- [Fusing and verifying](docs/guides/fusing-and-verifying.md)
- [Live components](docs/guides/live-components.md)
- [Embedding in another web app](docs/guides/embedding.md)
- [Versioning contracts](docs/guides/versioning-contracts.md)

Reference:

- [Contract DSL](docs/reference/contract-dsl.md)
- [Shape JSON](docs/reference/shape-json.md)
- [Rule catalogue](docs/reference/rules.md)
- [Runtime API](docs/reference/runtime-api.md)
- [CLI](docs/reference/cli.md)

The full specification is [specs/dovetail.spec.yml](specs/dovetail.spec.yml).

## Repository layout

| Path | Holds |
| --- | --- |
| `exe/dovetail` | The command line |
| `lib/dovetail/contract/` | The DSL, the contract model and its validation |
| `lib/dovetail/compiler/` | The JSON Schema, TypeScript, client, shape, brief and registry emitters |
| `lib/dovetail/shape/` | The shape checker and its rule catalogue |
| `bin/components-table` | Regenerates `lib/dovetail/shape/components.yml`, the table of runtime component props the shape checker reads; `--check` exits 1 when it is stale |
| `lib/dovetail/tokens/` | The token vocabulary and the class grammar |
| `lib/dovetail/fuse/`, `lib/dovetail/verify/` | The fuser and the composition verifier |
| `runtime/` | `@dovetail/runtime`, the Svelte 5 and TypeScript browser library |
| `templates/` | The starter shell and panel |
| `docs/` | Guides and reference |
| `specs/` | The specification and the implementation blueprint |

## Status

0.1.0 is the first release. Grokit is its first consumer: ten teams each build one module's panel, and Reach runs
`dovetail check` on every change a student makes. Dovetail knows nothing about Grokit's domain.

## Licence

Dovetail is licensed AGPL-3.0-only, matching Grokit, as `dovetail.gemspec` and `runtime/package.json` declare, and
`LICENSE` carries the licence text the AGPL requires to travel with the code. Whether the library should move to a
permissive licence so other projects can adopt it is still an open question in the specification. A change would
replace `LICENSE` in the release that makes it.
