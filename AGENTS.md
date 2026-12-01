# tailwind (`mbt-tailwind`)

Pure-MoonBit Tailwind v4 compiler, token tables, class merge, design systems, and CSS sheet emitter (`opraying/tailwind`, `0.3.0`): zero-FFI `native+js` packages (`TailwindMerge`, `TailwindTokens`, `Tailwind`).

## Layout

| Path | Role |
| --- | --- |
| `TailwindMerge/` | Conflict-group class merger (`cn_merge`, `cn_merge_all`, `supported_targets = "native+js"`, zero FFI). |
| `TailwindTokens/` | Static Tailwind v3/v4 token tables, neutral value IR types, and `DesignSystemSpec` presets & JSON codec (`supported_targets = "native+js"`, zero FFI). |
| `Tailwind/` | Full Tailwind v4 parser, `VariantRank` cascade engine, bounded-LRU `TailwindCompiler`, `TwContext::diff_deps`, `ResolvedStyle` evaluator, and `TailwindSheet` CSS emitter. |
| `examples/` | Runnable sample applications (`examples/hello`). |
| `bench/` | Deterministic compile, LRU cache, `cn_merge`, 1k-node restyle, and CSS sheet benchmarks (`bench/results/baseline.json`). |
| `scripts/` | `tailwind-build.sh`, `ci.sh`, `check-tree.sh`, `check-fmt.sh`, `pack-sdk.sh`, `test-sdk-consumer.sh`, `new-app.sh`, `api-snapshot.sh`, `check-mbt-idioms.mjs`, `idiom-ratchet.json`. |

## Invariants

- **Strict target isolation**: Every package declares `supported_targets = "native+js"` with zero `extern` FFI declarations and zero external module dependencies, compiling and passing tests cleanly on both `--target native` and `--target js`.
- **Consumer neutrality**: Zero consumer-specific internal names or machine-local paths in source files or docs.
- **No generated TypeScript or JavaScript in git**: `check-tree.sh` rejects any `.ts`/`.js`/`.mts`/`.cjs` files.
- **Single-process checking**: `./scripts/tailwind-build.sh check` runs ONE `moon check --deny-warn` per target (`native`, `js`), never per-package loops.
- **No machine-local paths**: Resolve tools via `PATH`, `MOON_HOME`, and `API_BASELINE_DIR`.

## Forced Recipes

| # | Situation | Command (from repo root) | Forbidden substitutes |
| --- | --- | --- | --- |
| R1 | Regenerate / stamp one package | `./scripts/tailwind-build.sh generate <Pkg> --with-deps` then `check` | per-pkg loops; `ci.sh` |
| R2 | Regenerate / stamp all packages | `./scripts/tailwind-build.sh generate` then `check` | manual `_build` deletes |
| R3 | Whole-module 0-warning check (`native` + `js`) | `./scripts/tailwind-build.sh check` | `for p in ...; moon check` |
| R4 | Package unit tests (debug and release) | `./scripts/tailwind-build.sh test` / `test --release` | skipping either target |
| R5 | Tree, formatting, and packaging checks | `./scripts/check-tree.sh`, `./scripts/tailwind-build.sh fmt-check`, `./scripts/tailwind-build.sh publish-check` | skipping `--check` |
| R6 | Full CI gate (**once** at end) | `./scripts/ci.sh` | running `ci.sh` per save |
| R7 | Consumer SDK tarball & standalone smoke | `./scripts/tailwind-build.sh pack --check` and `./scripts/test-sdk-consumer.sh` | packing without `--check` |
| R14 | Force generate hook | `./scripts/tailwind-build.sh generate --force` | `rm -rf _build` |
| R15 | Targeted generate hook | `./scripts/tailwind-build.sh generate <Pkg>` | ad-hoc scripts |

## Emitter and Performance Guardrails

- **Write-if-changed**: Pure-MoonBit source tree (no codegen emitter); keep `moon info` and `moonfmt` idempotent so warm `moon check` stays incremental.
- **Regression check**: After modifying build or packaging scripts, run `../../mbt-platforms/verify-script-ux.sh` and `../../mbt-platforms/bench-platforms.py --help`.
