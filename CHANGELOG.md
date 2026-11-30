# Changelog

## 0.1.0 (2026-11-30)

- Initial release of standalone pure-MoonBit (`native + js`, zero-FFI) Tailwind v4 styling engine `opraying/tailwind`.
- `TailwindMerge`: Bracket-aware conflict-group deduplication (`cn_merge`, `cn_merge_all`) supporting variant prefixes, leading/trailing `!` important modifiers, and shorthand-vs-longhand superseding.
- `TailwindTokens`: Complete Tailwind v4 & v3 static token tables, neutral value IR types (`CssLength`, `RgbaColor`, `CornerCurve`, `BoxShadowSpec`, `GradientSpec`, `FilterSpec`, `TransformSpec`, `TransitionSpec`), and multi-dimensional `DesignSystemSpec` (`default`, `shadcn`, `8bit`, JSON codec, CSS variables emission).
- `Tailwind`: Full Tailwind v4 utility & compound-variant compiler (`TailwindCompiler` bounded LRU cache, `VariantRank` cascade sorting, `TwContext::diff_deps` dirty bitmasks, consumer-neutral `TwDecl` IR, built-in `ResolvedStyle` evaluator, and `TailwindSheet` deduplicated CSS emitter).
