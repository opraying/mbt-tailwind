/// - **Overlay**: builder-values — Stripe + Codex accessible theme mapper for Tailwind v4 / shadcn `DesignSystemSpec` and Codex CSS variables.

///|
fn color_to_u32(c : @Colors.Color) -> UInt32 {
  @Colors.rgba_u32(c.r(), c.g(), c.b(), a=c.a())
}

///|
fn u32_to_oklch_css(rgba : UInt32) -> String {
  @Colors.Color::from_packed(rgba).to_rgba().to_css_oklch()
}

///|
/// Map a `@ColorsDesign.SurfaceScheme` into the full Tailwind v4 / shadcn
/// semantic color token map (`Map[String, UInt32]`).
pub fn surface_scheme_to_token_map(
  scheme : @ColorsDesign.SurfaceScheme,
) -> Map[String, UInt32] {
  let chart5 = scheme.accent.lerp_oklab(
    scheme.text_primary,
    if scheme.seed.is_dark {
      0.24
    } else {
      0.32
    },
  )
  let code_hl = scheme.text_primary.lerp_oklab(
    scheme.elevated_secondary,
    if scheme.seed.is_dark {
      0.90
    } else {
      0.94
    },
  )
  Map([
    ("canvas", color_to_u32(scheme.surface)),
    ("background", color_to_u32(scheme.surface)),
    ("surface", color_to_u32(scheme.surface)),
    ("surface-under", color_to_u32(scheme.surface_under)),
    ("panel", color_to_u32(scheme.panel)),
    ("card", color_to_u32(scheme.panel)),
    ("card-foreground", color_to_u32(scheme.text_primary)),
    ("popover", color_to_u32(scheme.elevated_primary)),
    ("popover-foreground", color_to_u32(scheme.text_primary)),
    ("elevated", color_to_u32(scheme.elevated_secondary)),
    ("hover", color_to_u32(scheme.accent_bg_hover)),
    ("control", color_to_u32(scheme.control)),
    ("label", color_to_u32(scheme.text_primary)),
    ("foreground", color_to_u32(scheme.text_primary)),
    ("primary", color_to_u32(scheme.accent)),
    ("primary-foreground", color_to_u32(scheme.on_accent)),
    ("accent", color_to_u32(scheme.accent_bg)),
    ("accent-foreground", color_to_u32(scheme.text_primary)),
    ("on-accent", color_to_u32(scheme.on_accent)),
    ("text-accent", color_to_u32(scheme.text_accent)),
    ("secondary", color_to_u32(scheme.surface_under)),
    ("secondary-foreground", color_to_u32(scheme.text_primary)),
    ("muted", color_to_u32(scheme.elevated_secondary)),
    ("muted-foreground", color_to_u32(scheme.text_secondary)),
    ("tertiary-foreground", color_to_u32(scheme.text_tertiary)),
    ("danger", color_to_u32(scheme.danger)),
    ("destructive", color_to_u32(scheme.danger)),
    ("destructive-foreground", color_to_u32(scheme.on_danger)),
    ("destructive-soft", color_to_u32(scheme.danger_soft)),
    ("success", color_to_u32(scheme.success)),
    ("success-foreground", color_to_u32(scheme.on_success)),
    ("success-soft", color_to_u32(scheme.success_soft)),
    ("warning", color_to_u32(scheme.warning)),
    ("warning-foreground", color_to_u32(scheme.on_warning)),
    ("warning-soft", color_to_u32(scheme.warning_soft)),
    ("info", color_to_u32(scheme.info)),
    ("info-foreground", color_to_u32(scheme.on_info)),
    ("info-soft", color_to_u32(scheme.info_soft)),
    ("line", color_to_u32(scheme.border)),
    ("border", color_to_u32(scheme.border)),
    ("border-soft", color_to_u32(scheme.border_light)),
    ("border-heavy", color_to_u32(scheme.border_heavy)),
    ("input", color_to_u32(scheme.border)),
    ("ring", color_to_u32(scheme.border_focus)),
    ("selection", color_to_u32(scheme.selection)),
    ("selection-foreground", color_to_u32(scheme.text_primary)),
    ("sidebar", color_to_u32(scheme.surface_under)),
    ("sidebar-foreground", color_to_u32(scheme.text_primary)),
    ("sidebar-primary", color_to_u32(scheme.accent)),
    ("sidebar-primary-foreground", color_to_u32(scheme.on_accent)),
    ("sidebar-accent", color_to_u32(scheme.elevated_secondary)),
    ("sidebar-accent-foreground", color_to_u32(scheme.text_primary)),
    ("sidebar-border", color_to_u32(scheme.border_light)),
    ("sidebar-ring", color_to_u32(scheme.border_focus)),
    ("chart-1", color_to_u32(scheme.accent)),
    ("chart-2", color_to_u32(scheme.info)),
    ("chart-3", color_to_u32(scheme.success)),
    ("chart-4", color_to_u32(scheme.danger)),
    ("chart-5", color_to_u32(chart5)),
    ("code", color_to_u32(scheme.elevated_secondary)),
    ("code-foreground", color_to_u32(scheme.text_primary)),
    ("code-highlight", color_to_u32(code_hl)),
    ("code-number", color_to_u32(scheme.text_secondary)),
  ])
}

///|
/// Generate a complete multi-dimensional Tailwind v4 / shadcn `DesignSystemSpec`
/// from light and dark `@ColorsDesign.ThemeSeed`s (combining Codex surface
/// topology with Stripe OKLCH perceptual mixing and WCAG contrast guarantees).
pub fn generate_tailwind_theme(
  light_seed~ : @ColorsDesign.ThemeSeed,
  dark_seed~ : @ColorsDesign.ThemeSeed,
  name~ : String = "accessible-theme",
) -> DesignSystemSpec {
  let light_scheme = @ColorsDesign.generate_surface_scheme(light_seed)
  let dark_scheme = @ColorsDesign.generate_surface_scheme(dark_seed)
  let base = shadcn_design_system()
  base.extend_spec(name~, tokens_patch={
    ..DesignTokensPatch::empty(),
    light: Some(surface_scheme_to_token_map(light_scheme)),
    dark: Some(surface_scheme_to_token_map(dark_scheme)),
  })
}

///|
/// Export a `@ColorsDesign.SurfaceScheme` into Codex-compatible CSS custom
/// properties (`--color-background-*`, `--color-text-*`, `--color-border-*`,
/// `--color-icon-*`) formatted in `oklch(...)`.
pub fn scheme_to_codex_css_vars(
  scheme : @ColorsDesign.SurfaceScheme,
) -> Map[String, String] {
  let ok = fn(c : @Colors.Color) -> String { c.to_rgba().to_css_oklch() }
  Map([
    ("--app-base-accent", scheme.seed.accent.to_hex()),
    ("--app-base-surface", scheme.seed.surface.to_hex()),
    ("--app-base-ink", scheme.seed.ink.to_hex()),
    ("--app-base-contrast", scheme.seed.contrast.to_string()),
    ("--color-background-surface", ok(scheme.surface)),
    ("--color-background-surface-under", ok(scheme.surface_under)),
    ("--color-background-panel", ok(scheme.panel)),
    ("--color-background-elevated-primary", ok(scheme.elevated_primary)),
    ("--color-background-elevated-secondary", ok(scheme.elevated_secondary)),
    ("--color-background-control", ok(scheme.control)),
    ("--color-background-editor", ok(scheme.editor)),
    ("--color-background-accent", ok(scheme.accent_bg)),
    ("--color-background-accent-hover", ok(scheme.accent_bg_hover)),
    ("--color-background-accent-active", ok(scheme.accent_bg_active)),
    ("--color-background-button-primary", ok(scheme.button_primary)),
    ("--color-background-button-secondary", ok(scheme.button_secondary)),
    ("--color-border-light", ok(scheme.border_light)),
    ("--color-border", ok(scheme.border)),
    ("--color-border-heavy", ok(scheme.border_heavy)),
    ("--color-border-focus", ok(scheme.border_focus)),
    ("--color-simple-scrim", ok(scheme.scrim)),
    ("--color-text-foreground", ok(scheme.text_primary)),
    ("--color-text-foreground-secondary", ok(scheme.text_secondary)),
    ("--color-text-foreground-tertiary", ok(scheme.text_tertiary)),
    ("--color-text-accent", ok(scheme.text_accent)),
    ("--color-text-button-primary", ok(scheme.on_button_primary)),
    ("--color-text-button-secondary", ok(scheme.on_button_secondary)),
    ("--color-icon-primary", ok(scheme.icon_primary)),
    ("--color-icon-secondary", ok(scheme.icon_secondary)),
    ("--color-icon-tertiary", ok(scheme.icon_tertiary)),
    ("--color-icon-accent", ok(scheme.icon_accent)),
    ("--color-semantic-success", ok(scheme.success)),
    ("--color-semantic-warning", ok(scheme.warning)),
    ("--color-semantic-danger", ok(scheme.danger)),
    ("--color-semantic-info", ok(scheme.info)),
  ])
}

///|
/// Emit Tailwind v4 `oklch(...)` CSS custom properties (`:root`, `.dark`,
/// `[data-theme="dark"]`, and `@media (prefers-color-scheme: dark)`).
pub fn DesignSystemSpec::to_oklch_css_variables_stylesheet(
  self : DesignSystemSpec,
) -> String {
  let out = StringBuilder(capacity=4096)
  out.write_string("/* DesignSystem (OKLCH): ")
  out.write_string(self.name)
  out.write_string(" */\n:root {\n")
  for k in sorted_map_keys(self.tokens.light) {
    let css_col = u32_to_oklch_css(self.tokens.light[k])
    out.write_string("  --color-")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(css_col)
    out.write_string(";\n  --")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(css_col)
    out.write_string(";\n")
  }
  out.write_string("}\n")
  let dark_keys = sorted_map_keys(self.tokens.dark)
  if dark_keys.length() > 0 {
    out.write_string(".dark, [data-theme=\"dark\"] {\n")
    for k in dark_keys {
      let css_col = u32_to_oklch_css(self.tokens.dark[k])
      out.write_string("  --color-")
      out.write_string(k)
      out.write_string(": ")
      out.write_string(css_col)
      out.write_string(";\n  --")
      out.write_string(k)
      out.write_string(": ")
      out.write_string(css_col)
      out.write_string(";\n")
    }
    out.write_string("}\n")
  }
  out.to_string()
}
