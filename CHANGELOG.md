# Changelog

## 0.2.0 (2026-12-01)

### Accuracy & Official Tailwind CSS v4.3.2 / W3C CSSOM Parity
- **`.flex` / `.inline-flex` spec fix**: Removed `DefaultFlexRow` (`flex-direction: row`) from `.flex` and `.inline-flex` CSS output so `class="flex-col md:flex"` preserves `flex-direction: column` in both W3C CSSOM and `ResolvedStyle`.
- **Official Tailwind v4.3.2 242-color OKLCH -> sRGB palette**: Updated `TailwindTokens.palette_v4_rgb` across all 22 families x 11 stops (`50..950`) to match official `tailwindcss@4.3.2` OKLCH gamut-mapped sRGB values (`<= 1/255` delta vs CSS Color 4 & Chromium), while preserving `palette_rgb` for Tailwind v3 compatibility.
- **Tailwind v4 defaults & scales**: Bare `ring` aligned to `1px currentColor`; added `inset-ring` / `inset-ring-*` and `inset-shadow-2xs`/`xs`/`sm`/`none`; aligned v4 radius (`xs`..`4xl`, `rounded-full` -> `calc(infinity * 1px)`), shadow, blur (`blur-xs`..`3xl`, `backdrop-blur-xs`), and `@container` (`@3xs`..`@7xl`) scales; fixed `h-screen` -> `100vh`, `max-w-none` -> `none`, `max-w-prose` -> `65ch`, `aspect-4/3` -> `4 / 3`, and composed CSS custom-property chains for borders, outlines, 5-slot box-shadows, filters, `font-variant-numeric`, gradients, and individual `translate`/`scale`/`rotate` transforms.
- **Expanded Tailwind v4 utilities**:
  - Typography: `text-<size>/<leading>` modifiers (`text-sm/6`, `text-base/tight`, `text-lg/[22px]`, `text-[15px]/5`), `font-variant-numeric` (`tabular-nums`, `lining-nums`, `oldstyle-nums`, `proportional-nums`, `diagonal-fractions`, `stacked-fractions`, `ordinal`, `slashed-zero`, `normal-nums`), `decoration-*` (color/style/thickness), `underline-offset-*`, `overline`, `indent-*`, `align-*`, `break-*`, v4 `wrap-break-word`/`wrap-anywhere`/`wrap-normal`, `text-wrap`/`text-nowrap`/`text-balance`/`text-pretty`, and distinct `text-left`/`text-right` vs `text-start`/`text-end`.
  - Layout, sizing, grid & logical properties: `box-border`/`box-content`, `order-*`/`-order-*`, `place-content-*`/`place-items-*`/`place-self-*`/`justify-items-*`/`justify-self-*`, `auto-cols-*`/`auto-rows-*`, `grid-cols-subgrid`/`grid-rows-subgrid`, logical `border-s`/`border-e` & `rounded-s*`/`rounded-e*`/`rounded-ss*`/`rounded-se*`/`rounded-es*`/`rounded-ee*`, and real child-combinator CSS emission for `space-x-*`/`space-y-*`/`space-*-reverse`/`divide-x*`/`divide-y*`/`divide-*` color/style/reverse.
  - Effects, gradients, SVG, transitions & arbitrary props: `-bg-linear-*`, `bg-conic*`, independent `from-10%`/`via-50%`/`to-90%` stop positions, `fill-*`/`stroke-*`, `duration-*`/`delay-*`/`ease-*`/`transition*` (`transition-property`, `transition-duration`, `transition-delay`, `transition-timing-function`), `animate-*` with automatic `@keyframes` emission, `object-*`, `mix-blend-*`, `isolate`/`isolation-auto`, `accent-*`, `caret-*`, `appearance-*`, `resize*`, `will-change-*`, and arbitrary CSS properties `[mask-type:luminance]` / `[--card-pad:16px]`.
- **Expanded Tailwind v4 variants**: `*:`, `**:`, `not-*:`, `has-*:`, `has-[...]:`, `in-*:`, `nth-*:`, `nth-last-*:`, `empty:`, `enabled:`, `required:`, `read-only:`, `placeholder-shown:`, `autofill:`, `inert:`, `starting:`, `print:`, `portrait:`/`landscape:`, `contrast-more:`/`contrast-less:`, `forced-colors:`, and arbitrary variants `[&>*]:`, `[&_p]:`, `[@supports(...)]:`.
- **`TailwindMerge` (`cn_merge`) v4 completeness**: Aligned conflict groups across all new utilities (`text-sm/6` superseding `leading-*` while `leading-*` preserves `text-sm`, `inset-ring` vs `ring`, `inset-shadow` vs `shadow`, logical `ps`/`pe`/`ms`/`me`/`start`/`end`/`rounded-s*`/`border-s*`, `space-x` distinct from `gap-x`, `divide-*`, `wrap-*`/`break-*`, `box-*`, `order-*`, `decoration-*`, `object-*`, `fvn-*`, and arbitrary `[prop:val]`).

### Performance
- Replaced O(N) `touch_lru` array scan/shift in `TailwindCompiler` and `compile_tw_classes` with an O(1) arena doubly-linked index list (`ArenaLru` keyed by `StringView` for zero-alloc cache hits).
- Rewrote `parse_tw_classes` and `TailwindMerge::cn_merge` to scan `StringView` UTF-16 code units in-place with fast first-code-unit dispatch, delivering **2.69x** speedup on `cn_merge_10k`, **1.70x** on `warm_lru_lookup_50k`, and **1.33x** on `cold_compile_corpus_x200` (native `--release`).

### Verification
- Added live dual differential oracle script `./scripts/verify-parity.sh` (Stage 1: official `tailwindcss@4.3.2` compiler across 242 OKLCH colors + 477 cases; Stage 2: Headless Chromium W3C CSSOM `getComputedStyle` across 180 cases / 292 computed-style assertions + 43 `ResolvedStyle` checks).
- Distilled 280+ v4 parity cases directly into MoonBit `*_test.mbt` suites enforced on every `moon test` (`native + js`, debug + release).

## 0.1.0 (2026-11-30)

- Initial release of standalone pure-MoonBit (`native + js`, zero-FFI) Tailwind v4 styling engine `opraying/tailwind`.
- `TailwindMerge`: Bracket-aware conflict-group deduplication (`cn_merge`, `cn_merge_all`) supporting variant prefixes, leading/trailing `!` important modifiers, and shorthand-vs-longhand superseding.
- `TailwindTokens`: Complete Tailwind v4 & v3 static token tables, neutral value IR types (`CssLength`, `RgbaColor`, `CornerCurve`, `BoxShadowSpec`, `GradientSpec`, `FilterSpec`, `TransformSpec`, `TransitionSpec`), and multi-dimensional `DesignSystemSpec` (`default`, `shadcn`, `8bit`, JSON codec, CSS variables emission).
- `Tailwind`: Full Tailwind v4 utility & compound-variant compiler (`TailwindCompiler` bounded LRU cache, `VariantRank` cascade sorting, `TwContext::diff_deps` dirty bitmasks, consumer-neutral `TwDecl` IR, built-in `ResolvedStyle` evaluator, and `TailwindSheet` deduplicated CSS emitter).
