/// - **Overlay**: builder-values — CSS custom-property stylesheet emission for `DesignSystemSpec`.

///|
/// Emit CSS custom properties (`:root`, `.dark`, `[data-theme="dark"]`,
/// `@media (prefers-color-scheme: dark)`) for Web targets.
pub fn DesignSystemSpec::to_css_variables_stylesheet(
  self : DesignSystemSpec,
) -> String {
  let out = StringBuilder()
  out.write_string("/* DesignSystem: ")
  out.write_string(self.name)
  out.write_string(" */\n:root {\n")
  out.write_string("  --spacing: ")
  out.write_string(self.tokens.spacing_unit.to_string())
  out.write_string("px;\n")
  out.write_string("  --corner-curve: ")
  out.write_string(self.tokens.corner_curve.name())
  out.write_string(";\n")
  for k in sorted_keys_u32(self.tokens.light) {
    let css_col = rgba_u32_to_css(self.tokens.light[k])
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
  for k in sorted_keys_f64(self.tokens.numbers) {
    out.write_string("  --")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(self.tokens.numbers[k].to_string())
    out.write_string("px;\n")
  }
  for k in sorted_keys_f64(self.tokens.radii) {
    let var_name = if k.has_prefix("radius-") { k } else { "radius-" + k }
    out.write_string("  --")
    out.write_string(var_name)
    out.write_string(": ")
    out.write_string(self.tokens.radii[k].to_string())
    out.write_string("px;\n")
  }
  for k in sorted_keys_f64(self.tokens.border_widths) {
    let var_name = if k.has_prefix("border-w-") { k } else { "border-w-" + k }
    out.write_string("  --")
    out.write_string(var_name)
    out.write_string(": ")
    out.write_string(self.tokens.border_widths[k].to_string())
    out.write_string("px;\n")
  }
  for k in sorted_keys_str(self.tokens.fonts) {
    out.write_string("  --font-")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(self.tokens.fonts[k])
    out.write_string(";\n")
  }
  for k in sorted_keys_text(self.tokens.text_scale) {
    let e = self.tokens.text_scale[k]
    out.write_string("  --text-")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(e.font_size.to_string())
    out.write_string("px;\n  --text-")
    out.write_string(k)
    out.write_string("--line-height: ")
    out.write_string(e.line_height.to_string())
    out.write_string("px;\n")
  }
  for k in sorted_keys_shadow(self.tokens.shadows) {
    let var_name = if k.length() == 0 { "shadow" } else { "shadow-" + k }
    out.write_string("  --")
    out.write_string(var_name)
    out.write_string(": ")
    out.write_string(box_shadows_to_css(self.tokens.shadows[k]))
    out.write_string(";\n")
  }
  for k in sorted_keys_f64(self.tokens.durations) {
    out.write_string("  --duration-")
    out.write_string(k)
    out.write_string(": ")
    out.write_string(self.tokens.durations[k].to_string())
    out.write_string("ms;\n")
  }
  out.write_string("}\n")
  let dark_keys = sorted_keys_u32(self.tokens.dark)
  if dark_keys.length() > 0 {
    out.write_string(".dark, [data-theme=\"dark\"] {\n")
    for k in dark_keys {
      let css_col = rgba_u32_to_css(self.tokens.dark[k])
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
    out.write_string(
      "}\n@media (prefers-color-scheme: dark) {\n  :root:not([data-theme=\"light\"]) {\n",
    )
    for k in dark_keys {
      let css_col = rgba_u32_to_css(self.tokens.dark[k])
      out.write_string("    --color-")
      out.write_string(k)
      out.write_string(": ")
      out.write_string(css_col)
      out.write_string(";\n    --")
      out.write_string(k)
      out.write_string(": ")
      out.write_string(css_col)
      out.write_string(";\n")
    }
    out.write_string("  }\n}\n")
  }
  out.to_string()
}
