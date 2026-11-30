/// - **Overlay**: builder-values — Multi-dimensional `DesignTokens`, `DesignTokensPatch`, and `DesignSystemSpec` with CSS custom-property emission.

///|
/// Paired font-size and line-height (in pixels) for a typography scale entry.
#derive(Eq, Debug)
pub(all) struct TextScaleEntry {
  font_size : Double
  line_height : Double
}

///|
/// Construct a `TextScaleEntry` with `font_size` and `line_height` in pixels.
pub fn TextScaleEntry::new(
  font_size : Double,
  line_height : Double,
) -> TextScaleEntry {
  { font_size, line_height, }
}

///|
/// Multi-dimensional design tokens driving Tailwind v4 compilation, layout spacing,
/// corner geometry, border widths, typography, shadows, and motion.
#derive(Eq, Debug)
pub(all) struct DesignTokens {
  light : Map[String, UInt32]
  dark : Map[String, UInt32]
  spacing_unit : Double
  numbers : Map[String, Double]
  radii : Map[String, Double]
  corner_curve : CornerCurve
  border_widths : Map[String, Double]
  fonts : Map[String, String]
  text_scale : Map[String, TextScaleEntry]
  shadows : Map[String, Array[BoxShadowSpec]]
  durations : Map[String, Double]
  springs : Map[String, (Double, Double, Double)]
}

///|
/// Partial patch for `DesignSystemSpec::extend_spec`. Only supplied fields and keys override.
#derive(Eq, Debug)
pub(all) struct DesignTokensPatch {
  light : Map[String, UInt32]?
  dark : Map[String, UInt32]?
  spacing_unit : Double?
  numbers : Map[String, Double]?
  radii : Map[String, Double]?
  corner_curve : CornerCurve?
  border_widths : Map[String, Double]?
  fonts : Map[String, String]?
  text_scale : Map[String, TextScaleEntry]?
  shadows : Map[String, Array[BoxShadowSpec]]?
  durations : Map[String, Double]?
  springs : Map[String, (Double, Double, Double)]?
}

///|
/// Return an empty `DesignTokensPatch` with no overrides set.
pub fn DesignTokensPatch::empty() -> DesignTokensPatch {
  {
    light: None,
    dark: None,
    spacing_unit: None,
    numbers: None,
    radii: None,
    corner_curve: None,
    border_widths: None,
    fonts: None,
    text_scale: None,
    shadows: None,
    durations: None,
    springs: None,
  }
}

///|
/// Complete multi-dimensional design system specification: semantic tokens and component-part class recipes.
#derive(Eq, Debug)
pub(all) struct DesignSystemSpec {
  name : String
  tokens : DesignTokens
  parts : Map[String, String]
}

///|
fn clone_u32_map(src : Map[String, UInt32]) -> Map[String, UInt32] {
  let out : Map[String, UInt32] = Map([])
  src.each(fn(k, v) { out[k] = v })
  out
}

///|
fn clone_f64_map(src : Map[String, Double]) -> Map[String, Double] {
  let out : Map[String, Double] = Map([])
  src.each(fn(k, v) { out[k] = v })
  out
}

///|
fn clone_str_map(src : Map[String, String]) -> Map[String, String] {
  let out : Map[String, String] = Map([])
  src.each(fn(k, v) { out[k] = v })
  out
}

///|
fn clone_text_scale_map(
  src : Map[String, TextScaleEntry],
) -> Map[String, TextScaleEntry] {
  let out : Map[String, TextScaleEntry] = Map([])
  src.each(fn(k, v) { out[k] = v })
  out
}

///|
fn clone_shadow_map(
  src : Map[String, Array[BoxShadowSpec]],
) -> Map[String, Array[BoxShadowSpec]] {
  let out : Map[String, Array[BoxShadowSpec]] = Map([])
  src.each(fn(k, v) { out[k] = v.copy() })
  out
}

///|
fn clone_spring_map(
  src : Map[String, (Double, Double, Double)],
) -> Map[String, (Double, Double, Double)] {
  let out : Map[String, (Double, Double, Double)] = Map([])
  src.each(fn(k, v) { out[k] = v })
  out
}

///|
fn merge_u32_map(
  base : Map[String, UInt32],
  patch : Map[String, UInt32]?,
) -> Map[String, UInt32] {
  let out = clone_u32_map(base)
  match patch {
    Some(p) => p.each(fn(k, v) { out[k] = v })
    None => ()
  }
  out
}

///|
fn merge_f64_map(
  base : Map[String, Double],
  patch : Map[String, Double]?,
) -> Map[String, Double] {
  let out = clone_f64_map(base)
  match patch {
    Some(p) => p.each(fn(k, v) { out[k] = v })
    None => ()
  }
  out
}

///|
fn merge_str_map(
  base : Map[String, String],
  patch : Map[String, String]?,
) -> Map[String, String] {
  let out = clone_str_map(base)
  match patch {
    Some(p) => p.each(fn(k, v) { out[k] = v })
    None => ()
  }
  out
}

///|
/// Return the default Tailwind v4 paired typography scale (`xs`..`9xl`).
pub fn default_text_scale() -> Map[String, TextScaleEntry] {
  let m : Map[String, TextScaleEntry] = Map([])
  for entry in text_scale_v4_defaults() {
    let (name, fs, lh) = entry
    m[name] = { font_size: fs, line_height: lh, }
  }
  m
}

///|
/// Return the default Tailwind v4 multi-layer soft Gaussian box shadows.
pub fn default_shadows() -> Map[String, Array[BoxShadowSpec]] {
  let m : Map[String, Array[BoxShadowSpec]] = Map([])
  let c05 = 0x0000000DU
  let c10 = 0x0000001AU
  let c25 = 0x00000040U
  m["none"] = []
  m["2xs"] = [
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=0.0, spread=0.0, color=c05),
  ]
  m["xs"] = [
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=2.0, spread=0.0, color=c05),
  ]
  m["sm"] = [
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=3.0, spread=0.0, color=c10),
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=2.0, spread=-1.0, color=c10),
  ]
  m[""] = [
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=3.0, spread=0.0, color=c10),
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=2.0, spread=-1.0, color=c10),
  ]
  m["md"] = [
    BoxShadowSpec::new(dx=0.0, dy=4.0, blur=6.0, spread=-1.0, color=c10),
    BoxShadowSpec::new(dx=0.0, dy=2.0, blur=4.0, spread=-2.0, color=c10),
  ]
  m["lg"] = [
    BoxShadowSpec::new(dx=0.0, dy=10.0, blur=15.0, spread=-3.0, color=c10),
    BoxShadowSpec::new(dx=0.0, dy=4.0, blur=6.0, spread=-4.0, color=c10),
  ]
  m["xl"] = [
    BoxShadowSpec::new(dx=0.0, dy=20.0, blur=25.0, spread=-5.0, color=c10),
    BoxShadowSpec::new(dx=0.0, dy=8.0, blur=10.0, spread=-6.0, color=c10),
  ]
  m["2xl"] = [
    BoxShadowSpec::new(dx=0.0, dy=25.0, blur=50.0, spread=-12.0, color=c25),
  ]
  m["control"] = [
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=2.0, spread=0.0, color=c05),
  ]
  m["card"] = [
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=3.0, spread=0.0, color=c10),
    BoxShadowSpec::new(dx=0.0, dy=1.0, blur=2.0, spread=-1.0, color=c10),
  ]
  m
}

///|
/// Return the default multi-dimensional `DesignTokens` (supporting standard semantic names and shadcn aliases).
pub fn default_design_tokens() -> DesignTokens {
  let light : Map[String, UInt32] = Map([
    ("canvas", 0xF8FAFCFFU),
    ("background", 0xF8FAFCFFU),
    ("surface", 0xFFFFFFFFU),
    ("card", 0xFFFFFFFFU),
    ("card-foreground", 0x0F172AFFU),
    ("elevated", 0xF1F5F9FFU),
    ("popover", 0xFFFFFFFFU),
    ("popover-foreground", 0x0F172AFFU),
    ("label", 0x0F172AFFU),
    ("foreground", 0x0F172AFFU),
    ("muted", 0x64748BFFU),
    ("muted-foreground", 0x64748BFFU),
    ("accent", 0x2563EBFFU),
    ("primary", 0x2563EBFFU),
    ("on-accent", 0xFFFFFFFFU),
    ("primary-foreground", 0xFFFFFFFFU),
    ("secondary", 0xF1F5F9FFU),
    ("secondary-foreground", 0x0F172AFFU),
    ("danger", 0xDC2626FFU),
    ("destructive", 0xDC2626FFU),
    ("destructive-foreground", 0xFFFFFFFFU),
    ("warning", 0xD97706FFU),
    ("warning-bg", 0xFEF3C7FFU),
    ("danger-bg", 0xFEE2E2FFU),
    ("success", 0x16A34AFFU),
    ("info", 0x0284C7FFU),
    ("line", 0xCBD5E1FFU),
    ("border", 0xCBD5E1FFU),
    ("input", 0xCBD5E1FFU),
    ("ring", 0x2563EBFFU),
    ("hover", 0xE2E8F0FFU),
    ("selection", 0xBFDBFEFFU),
    ("bubble", 0xEFF6FFFFU),
    ("code-string", 0x15803DFFU),
    ("code-number", 0xB45309FFU),
    ("code-key", 0x0369A1FFU),
    ("code-literal", 0x7E22CEFFU),
    ("code-tag", 0xBE123CFFU),
    ("code-attr", 0x0F766EFFU),
  ])
  let dark : Map[String, UInt32] = Map([
    ("canvas", 0x020617FFU),
    ("background", 0x020617FFU),
    ("surface", 0x0F172AFFU),
    ("card", 0x0F172AFFU),
    ("card-foreground", 0xF8FAFCFFU),
    ("elevated", 0x1E293BFFU),
    ("popover", 0x0F172AFFU),
    ("popover-foreground", 0xF8FAFCFFU),
    ("label", 0xF8FAFCFFU),
    ("foreground", 0xF8FAFCFFU),
    ("muted", 0x94A3B8FFU),
    ("muted-foreground", 0x94A3B8FFU),
    ("accent", 0x38BDF8FFU),
    ("primary", 0x38BDF8FFU),
    ("on-accent", 0x020617FFU),
    ("primary-foreground", 0x020617FFU),
    ("secondary", 0x1E293BFFU),
    ("secondary-foreground", 0xF8FAFCFFU),
    ("danger", 0xEF4444FFU),
    ("destructive", 0xEF4444FFU),
    ("destructive-foreground", 0xFFFFFFFFU),
    ("warning", 0xF59E0BFFU),
    ("warning-bg", 0x451A03FFU),
    ("danger-bg", 0x450A0AFFU),
    ("success", 0x22C55EFFU),
    ("info", 0x38BDF8FFU),
    ("line", 0x334155FFU),
    ("border", 0x334155FFU),
    ("input", 0x334155FFU),
    ("ring", 0x38BDF8FFU),
    ("hover", 0x1E293BFFU),
    ("selection", 0x1E3A8AFFU),
    ("bubble", 0x1E293BFFU),
    ("code-string", 0x4ADE80FFU),
    ("code-number", 0xFBBF24FFU),
    ("code-key", 0x38BDF8FFU),
    ("code-literal", 0xC084FCFFU),
    ("code-tag", 0xFB7185FFU),
    ("code-attr", 0x2DD4BFFFU),
  ])
  let numbers : Map[String, Double] = Map([
    ("control-h-sm", 28.0),
    ("control-h-md", 32.0),
    ("control-h-lg", 36.0),
    ("card-pad", 16.0),
    ("panel-pad", 12.0),
    ("nav-width", 240.0),
  ])
  let radii : Map[String, Double] = Map([])
  for pair in radius_defaults() {
    let (k, v) = pair
    radii[k] = v
  }
  radii["card"] = 12.0
  radii["control"] = 6.0
  radii["panel"] = 8.0
  let border_widths : Map[String, Double] = Map([
    ("default", 1.0),
    ("card", 1.0),
    ("control", 1.0),
  ])
  let fonts : Map[String, String] = Map([
    ("sans", "system-ui, -apple-system, sans-serif"),
    ("mono", "ui-monospace, SFMono-Regular, monospace"),
    ("serif", "ui-serif, Georgia, serif"),
    ("display", "system-ui, -apple-system, sans-serif"),
  ])
  let durations : Map[String, Double] = Map([
    ("fast", 100.0),
    ("normal", 150.0),
    ("slow", 300.0),
  ])
  let springs : Map[String, (Double, Double, Double)] = Map([
    ("snappy", (300.0, 24.0, 1.0)),
    ("bouncy", (260.0, 16.0, 1.0)),
    ("gentle", (180.0, 22.0, 1.0)),
  ])
  {
    light,
    dark,
    spacing_unit: 4.0,
    numbers,
    radii,
    corner_curve: Continuous,
    border_widths,
    fonts,
    text_scale: default_text_scale(),
    shadows: default_shadows(),
    durations,
    springs,
  }
}

///|
/// Return the default built-in `DesignSystemSpec` with light and dark semantic palettes.
pub fn default_design_system() -> DesignSystemSpec {
  {
    name: "default",
    tokens: default_design_tokens(),
    parts: default_design_parts(),
  }
}

///|
/// Extend a `DesignSystemSpec` with token overrides and/or component-part recipe overrides.
/// Part overrides are merged onto base recipes via `cn_merge` so unoverridden state variants remain intact.
pub fn DesignSystemSpec::extend_spec(
  self : DesignSystemSpec,
  name~ : StringView = "",
  tokens_patch~ : DesignTokensPatch = DesignTokensPatch::empty(),
  parts_patch~ : Map[String, String] = Map([]),
) -> DesignSystemSpec {
  let t = self.tokens
  let next_text_scale = clone_text_scale_map(t.text_scale)
  match tokens_patch.text_scale {
    Some(p) => p.each(fn(k, v) { next_text_scale[k] = v })
    None => ()
  }
  let next_shadows = clone_shadow_map(t.shadows)
  match tokens_patch.shadows {
    Some(p) => p.each(fn(k, v) { next_shadows[k] = v.copy() })
    None => ()
  }
  let next_springs = clone_spring_map(t.springs)
  match tokens_patch.springs {
    Some(p) => p.each(fn(k, v) { next_springs[k] = v })
    None => ()
  }
  let next_tokens : DesignTokens = {
    light: merge_u32_map(t.light, tokens_patch.light),
    dark: merge_u32_map(t.dark, tokens_patch.dark),
    spacing_unit: tokens_patch.spacing_unit.unwrap_or(t.spacing_unit),
    numbers: merge_f64_map(t.numbers, tokens_patch.numbers),
    radii: merge_f64_map(t.radii, tokens_patch.radii),
    corner_curve: tokens_patch.corner_curve.unwrap_or(t.corner_curve),
    border_widths: merge_f64_map(t.border_widths, tokens_patch.border_widths),
    fonts: merge_str_map(t.fonts, tokens_patch.fonts),
    text_scale: next_text_scale,
    shadows: next_shadows,
    durations: merge_f64_map(t.durations, tokens_patch.durations),
    springs: next_springs,
  }
  let next_parts = clone_str_map(self.parts)
  parts_patch.each(fn(k, patch_cls) {
    match next_parts.get(k) {
      Some(base_cls) =>
        next_parts[k] = @merge.cn_merge(base_cls + " " + patch_cls)
      None => next_parts[k] = patch_cls
    }
  })
  let next_name = name.to_owned()
  {
    name: if next_name.length() > 0 {
      next_name
    } else {
      self.name
    },
    tokens: next_tokens,
    parts: next_parts,
  }
}

///|
/// Look up a component part class string (`"card.title"`, `"button.root.primary.md"`, ...).
pub fn DesignSystemSpec::part(
  self : DesignSystemSpec,
  key : StringView,
) -> String? {
  self.parts.get(key.to_owned())
}

///|
/// Resolve a part class string from `self.parts` and optionally merge `extra` classes via `cn_merge`.
pub fn DesignSystemSpec::part_class(
  self : DesignSystemSpec,
  key : StringView,
  extra~ : StringView = "",
) -> String {
  let base = self.parts.get(key.to_owned()).unwrap_or("")
  let ext = extra.to_owned()
  if ext.length() == 0 {
    base
  } else if base.length() == 0 {
    ext
  } else {
    @merge.cn_merge(base + " " + ext)
  }
}

///|
/// Strip an optional leading `--` CSS custom-property prefix.
pub fn strip_css_var_prefix(name : StringView) -> String {
  let s = name.to_owned()
  match s.strip_prefix("--") {
    Some(r) => r.to_owned()
    None => s
  }
}

///|
/// Resolve a semantic color token (`0xRRGGBBAA`), normalizing optional `--` and `color-` prefixes.
pub fn DesignSystemSpec::resolve_color(
  self : DesignSystemSpec,
  name : StringView,
  dark~ : Bool = false,
) -> UInt32? {
  let clean = strip_css_var_prefix(name)
  let short = match clean.strip_prefix("color-") {
    Some(s) => s.to_owned()
    None => clean
  }
  let map = if dark { self.tokens.dark } else { self.tokens.light }
  match map.get(clean) {
    Some(v) => Some(v)
    None => map.get(short)
  }
}

///|
/// Resolve a numeric token from `numbers`, `radii`, `border_widths`, or `spacing_unit`.
pub fn DesignSystemSpec::resolve_number(
  self : DesignSystemSpec,
  name : StringView,
) -> Double? {
  let clean = strip_css_var_prefix(name)
  if clean == "spacing" {
    return Some(self.tokens.spacing_unit)
  }
  match self.tokens.numbers.get(clean) {
    Some(v) => Some(v)
    None =>
      match self.tokens.radii.get(clean) {
        Some(v) => Some(v)
        None =>
          match clean.strip_prefix("radius-") {
            Some(r) =>
              match self.tokens.radii.get(r.to_owned()) {
                Some(v) => Some(v)
                None => self.tokens.border_widths.get(clean)
              }
            None =>
              if clean == "border-w" {
                match self.tokens.border_widths.get(clean) {
                  Some(v) => Some(v)
                  None => self.tokens.border_widths.get("default")
                }
              } else {
                match clean.strip_prefix("border-w-") {
                  Some(bw) =>
                    match self.tokens.border_widths.get(clean) {
                      Some(v) => Some(v)
                      None => self.tokens.border_widths.get(bw.to_owned())
                    }
                  None => self.tokens.border_widths.get(clean)
                }
              }
          }
      }
  }
}

///|
/// Resolve a font family token (`sans`, `mono`, `serif`, `display`, or `--font-*`).
pub fn DesignSystemSpec::resolve_font(
  self : DesignSystemSpec,
  name : StringView,
) -> String? {
  let clean = strip_css_var_prefix(name)
  let short = match clean.strip_prefix("font-") {
    Some(s) => s.to_owned()
    None => clean
  }
  match self.tokens.fonts.get(clean) {
    Some(v) => Some(v)
    None => self.tokens.fonts.get(short)
  }
}

///|
/// Resolve a shadow token (`sm`, `md`, `2xl`, `card`, or custom names).
pub fn DesignSystemSpec::resolve_shadow(
  self : DesignSystemSpec,
  name : StringView,
) -> Array[BoxShadowSpec]? {
  let clean = strip_css_var_prefix(name)
  let short = match clean.strip_prefix("shadow-") {
    Some(s) => s.to_owned()
    None => clean
  }
  match self.tokens.shadows.get(clean) {
    Some(v) => Some(v)
    None => self.tokens.shadows.get(short)
  }
}

///|
/// Normalize CSS font-family stacks into canonical short names (`mono`, `serif`, `rounded`, `sans`) or preserve custom families.
pub fn normalize_font_family_stack(raw : StringView) -> String {
  let trimmed = raw.to_owned().trim().to_owned()
  let low = trimmed.to_lower()
  if low == "mono" ||
    low.contains("monospace") ||
    low.contains("menlo") ||
    low.contains("sf mono") ||
    low.contains("courier") {
    "mono"
  } else if low == "serif" ||
    (low.contains("serif") && !low.contains("sans-serif")) {
    "serif"
  } else if low == "rounded" {
    "rounded"
  } else if low == "sans" ||
    low == "system" ||
    low.contains("system-ui") ||
    low.contains("sans-serif") ||
    low.contains("-apple-system") {
    "sans"
  } else {
    trimmed
  }
}

///|
fn sort_string_array(arr : Array[String]) -> Unit {
  arr.sort_by(fn(a, b) { a.compare(b) })
}

///|
fn sorted_keys_u32(m : Map[String, UInt32]) -> Array[String] {
  let keys : Array[String] = []
  m.each(fn(k, _) { keys.push(k) })
  sort_string_array(keys)
  keys
}

///|
fn sorted_keys_f64(m : Map[String, Double]) -> Array[String] {
  let keys : Array[String] = []
  m.each(fn(k, _) { keys.push(k) })
  sort_string_array(keys)
  keys
}

///|
fn sorted_keys_str(m : Map[String, String]) -> Array[String] {
  let keys : Array[String] = []
  m.each(fn(k, _) { keys.push(k) })
  sort_string_array(keys)
  keys
}

///|
fn sorted_keys_text(m : Map[String, TextScaleEntry]) -> Array[String] {
  let keys : Array[String] = []
  m.each(fn(k, _) { keys.push(k) })
  sort_string_array(keys)
  keys
}

///|
fn sorted_keys_shadow(m : Map[String, Array[BoxShadowSpec]]) -> Array[String] {
  let keys : Array[String] = []
  m.each(fn(k, _) { keys.push(k) })
  sort_string_array(keys)
  keys
}

///|
/// Return a deterministic cache-key fingerprint for this `DesignSystemSpec`.
pub fn DesignSystemSpec::cache_key(self : DesignSystemSpec) -> String {
  let buf = StringBuilder()
  buf.write_string(self.name)
  buf.write_string("|sp=")
  buf.write_string(self.tokens.spacing_unit.to_string())
  buf.write_string("|cv=")
  buf.write_string(self.tokens.corner_curve.name())
  for k in sorted_keys_u32(self.tokens.light) {
    buf.write_string("|l:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(self.tokens.light[k].to_string())
  }
  for k in sorted_keys_u32(self.tokens.dark) {
    buf.write_string("|d:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(self.tokens.dark[k].to_string())
  }
  for k in sorted_keys_f64(self.tokens.numbers) {
    buf.write_string("|n:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(self.tokens.numbers[k].to_string())
  }
  for k in sorted_keys_f64(self.tokens.radii) {
    buf.write_string("|r:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(self.tokens.radii[k].to_string())
  }
  for k in sorted_keys_f64(self.tokens.border_widths) {
    buf.write_string("|b:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(self.tokens.border_widths[k].to_string())
  }
  for k in sorted_keys_str(self.tokens.fonts) {
    buf.write_string("|f:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(self.tokens.fonts[k])
  }
  for k in sorted_keys_text(self.tokens.text_scale) {
    let e = self.tokens.text_scale[k]
    buf.write_string("|t:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(e.font_size.to_string())
    buf.write_string("/")
    buf.write_string(e.line_height.to_string())
  }
  for k in sorted_keys_shadow(self.tokens.shadows) {
    buf.write_string("|sh:")
    buf.write_string(k)
    buf.write_string("=")
    buf.write_string(box_shadows_to_css(self.tokens.shadows[k]))
  }
  buf.to_string()
}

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
