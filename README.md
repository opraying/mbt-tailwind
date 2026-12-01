# `opraying/tailwind` (`mbt-tailwind`)

Zero-FFI, dual-target (`native + js`) Tailwind v4 compiler, token tables, conflict-aware class merge, multi-dimensional `DesignSystemSpec`, and CSS stylesheet emitter for MoonBit (`v0.10.22+`).

## Packages

| Package | Role |
| :--- | :--- |
| `TailwindMerge` | Conflict-group deduplication (`cn_merge`, `cn_merge_all`) with compound variant canonicalization, arbitrary property conflict mapping, leading/trailing `!` important modifiers, and shorthand-vs-longhand overrides (`p`/`px`/`pt`, `size` vs `w`/`h`, `rounded`, `border`, `gap`, `text`, `font`, `bg`, `ring`, `shadow`, `text-shadow`, `drop-shadow`, `mask`, `backdrop-*`, `scroll-*`). |
| `TailwindTokens` | Static Tailwind v4 & v3 token tables (`palette_v4_rgb`, `palette_rgb`, `spacing_px`, `text_scale_entry`, `breakpoint_px`, `container_px`, `font_slot_*`), CSS Color 4 parsers (`oklch`, `oklab`, `lab`, `lch`, `hwb`, `color-mix`, 148 named colors), neutral value types (`CssLength`, `RgbaColor`, `CornerCurve`, `BoxShadowSpec`, `GradientSpec`, `FilterSpec`, `TransformSpec`, `TransitionSpec`), and multi-dimensional `DesignSystemSpec` (`default_design_system`, `shadcn_design_system`, `eightbit_design_system`, O(1) memoized `cache_key`, JSON parse/encode, CSS custom-property emission). |
| `Tailwind` | Full Tailwind v4.3.2 utility & compound-variant compiler (`TailwindCompiler` O(1) arena LRU cache, `CompiledClassList`, `VariantCondition`, Tailwind v4 `VariantRank` & shorthand-before-longhand cascade sorting, `TwContext` + `TwContext::diff_deps` dirty masks, single-pass `ResolvedStyle` resolver, and `TailwindSheet` with `TailwindSheetOptions` for `@layer`, `@property`, `color-mix(in oklab, ...)`, dark & hover strategies). |

## Quick Start

```moonbit
let compiler = @Tailwind.TailwindCompiler::new()
let compiled = compiler.compile("flex items-center gap-2 px-4 py-2 rounded-lg bg-blue-600 hover:bg-blue-700 text-white")
let ctx : @Tailwind.TwContext = { ..@Tailwind.TwContext::default(), states: @Tailwind.TW_STATE_HOVERED }
let style = compiled.resolve(ctx)
let css_rules = compiled.to_css_rules()
```

## Build & Verify

See [`BUILD.md`](BUILD.md) and [`AGENTS.md`](AGENTS.md).
