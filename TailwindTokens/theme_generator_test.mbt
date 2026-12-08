///|
test "generate_tailwind_theme produces full shadcn + oklch CSS variables" {
  let indigo = @Colors.Color::rgb(r=99, g=91, b=255)
  let spec = @TailwindTokens.generate_tailwind_theme(
    light_seed=@ColorsDesign.ThemeSeed::light(accent=indigo),
    dark_seed=@ColorsDesign.ThemeSeed::dark(accent=indigo),
    name="stripe-codex",
  )
  assert_eq(spec.name, "stripe-codex")
  assert_true(spec.tokens.light.contains("background"))
  assert_true(spec.tokens.light.contains("primary"))
  assert_true(spec.tokens.light.contains("sidebar-ring"))
  assert_true(spec.tokens.light.contains("chart-5"))
  assert_true(spec.tokens.dark.contains("destructive-foreground"))

  let css = spec.to_oklch_css_variables_stylesheet()
  assert_true(css.contains(":root {"))
  assert_true(css.contains(".dark, [data-theme=\"dark\"] {"))
  assert_true(css.contains("oklch("))
  assert_true(css.contains("--primary:"))
}

///|
test "scheme_to_codex_css_vars emits Codex desktop tokens" {
  let scheme = @ColorsDesign.generate_surface_scheme(
    @ColorsDesign.ThemeSeed::dark(accent=@Colors.Color::rgb(r=99, g=91, b=255)),
  )
  let vars = @TailwindTokens.scheme_to_codex_css_vars(scheme)
  assert_true(vars.contains("--color-background-surface"))
  assert_true(vars.contains("--color-background-surface-under"))
  assert_true(vars.contains("--color-text-foreground"))
  assert_true(vars.contains("--color-border-focus"))
}
