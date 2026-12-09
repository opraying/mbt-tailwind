# opraying/tailwind

A Tailwind compiler for MoonBit, on `native` and `js`, with no FFI. It resolves utilities, merges conflicting classes, and emits a stylesheet from a design-system spec.

There is no Node process in the compile. A native application and a JavaScript application call the same functions.

## Scripts

`./scripts/tailwind-build.sh` is the entry point: `check` and `test`. `./scripts/ci.sh` is the full gate and includes the differential oracle. `./scripts/new-app.sh` scaffolds an example. Commands and invariants are in `AGENTS.md`.

## Design

Behavior follows [Tailwind CSS](https://tailwindcss.com): utilities, variants, and the rule that a later conflicting class wins. `./scripts/verify-parity.sh` compares colors and computed styles with the official compiler and with a headless browser. The compiler pin lives with the oracle, not in this introduction.

## Example

`examples/hello` merges a class string, compiles it, and reads the hovered background:

```moonbit
fn main {
  let merged = @Tailwind.cn_merge(
    "flex items-center gap-2 p-2 px-4 rounded-lg bg-blue-600 hover:bg-blue-700 text-white",
  )
  let compiler = @Tailwind.TailwindCompiler::new()
  let compiled = compiler.compile(merged)
  let hover_ctx : @Tailwind.TwContext = {
    ..@Tailwind.TwContext::default(),
    states: @Tailwind.TW_STATE_HOVERED,
  }
  let style = compiled.resolve(hover_ctx)
  println(style.background_color.to_u32().to_string())
}
```

Run it with `moon run examples/hello` on `native` or `js`.

The interactive color studio that used to live in `examples/color-system-studio` is now `ColorStudio` in `opraying/design-studio`.

## What it emits

`cn_merge` returns one class string. `TailwindCompiler` turns that string into rules. `resolve` applies a context, such as hover or a dark scheme, and returns concrete lengths and colors. `TailwindSheet` collects those rules into a stylesheet.

## License

Apache-2.0. Copyright the opraying contributors.

Tailwind CSS is MIT, copyright Tailwind Labs.
