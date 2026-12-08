///|
test "token-painted shadows compile to per-appearance CSS and resolve natively" {
  let spec = @tokens.joyful_tactile_design_system()
  let sheet = @Tailwind.TailwindSheet::new(design=spec)
  let compiled = @Tailwind.compile_tw_classes(
    "shadow-(--shadow-control) hover:shadow-(--shadow-control-hover) active:shadow-(--shadow-control-pressed) [--tw-shadow-color:var(--color-primary-edge)] active:[translate:var(--press-x)_var(--press-y)] duration-curtain",
    design=spec,
  )
  assert_eq(compiled.unknown, [])
  sheet.add_compiled(compiled)
  let css = sheet.to_css()
  assert_true(
    css.contains("0px 4px 0px 0px var(--tw-shadow-color, var(--color-edge))"),
  )
  assert_true(
    css.contains("0px 6px 0px 0px var(--tw-shadow-color, var(--color-edge))"),
  )
  assert_true(css.contains("520ms"))
}
