/// - **Overlay**: builder-values — Built-in style recipes: complete seed + shape + motion definitions that generate first-class `DesignSystemSpec` presets (`joyful-tactile`, `vaporwave-pixel`).

///|
/// Everything needed to generate a complete design system: light and dark
/// `ThemeSeed`s, a contrast target, a `ThemeShape`, and the type and motion
/// dimensions the shape does not model. Tools can load a recipe, let users
/// tune any field, and regenerate; `design_system` / `semantic_design_system`
/// turn it into a spec.
#derive(Eq, Debug)
pub(all) struct StyleRecipe {
  id : String
  name : String
  tagline : String
  light_seed : @ColorsDesign.ThemeSeed
  dark_seed : @ColorsDesign.ThemeSeed
  /// The appearance the style was designed around.
  prefers_dark : Bool
  target : ContrastTarget
  shape : ThemeShape
  type_scale : Double
  type_leading : Double
  durations : Map[String, Double]
  springs : Map[String, (Double, Double, Double)]
}

///|
/// Type ramp, durations, and springs of this recipe as a `DesignTokensPatch`.
pub fn StyleRecipe::tokens_patch(self : StyleRecipe) -> DesignTokensPatch {
  {
    ..DesignTokensPatch::empty(),
    text_scale: Some(
      scaled_text_scale(scale=self.type_scale, leading=self.type_leading),
    ),
    durations: Some(self.durations),
    springs: Some(self.springs),
  }
}

///|
/// Generate the Tailwind v4 / shadcn-named `DesignSystemSpec` of this recipe.
pub fn StyleRecipe::design_system(self : StyleRecipe) -> DesignSystemSpec {
  generate_tailwind_theme(
    light_seed=self.light_seed,
    dark_seed=self.dark_seed,
    name=self.id,
    target=self.target,
    shape=self.shape,
    tokens_patch=self.tokens_patch(),
  )
}

///|
/// Generate the app-shell-named `DesignSystemSpec` of this recipe (`accent`
/// is the fill, `muted` is text), built on `default_design_system()`.
pub fn StyleRecipe::semantic_design_system(
  self : StyleRecipe,
) -> DesignSystemSpec {
  semantic_design_system(
    light_scheme=apply_contrast_target(
      @ColorsDesign.generate_surface_scheme(self.light_seed),
      self.target,
    ),
    dark_scheme=apply_contrast_target(
      @ColorsDesign.generate_surface_scheme(self.dark_seed),
      self.target,
    ),
    name=self.id,
    shape=self.shape,
    tokens_patch=self.tokens_patch(),
  )
}

///|
fn recipe_seed(
  dark : Bool,
  surface : UInt32,
  ink : UInt32,
  accent : UInt32,
  success : UInt32,
  warning : UInt32,
  danger : UInt32,
  info : UInt32,
  contrast : Double,
) -> @ColorsDesign.ThemeSeed {
  let c = fn(hex : UInt32) { @Colors.Color::from_rgb_hex(hex) }
  {
    accent: c(accent),
    surface: c(surface),
    ink: c(ink),
    contrast,
    is_dark: dark,
    success: c(success),
    warning: c(warning),
    danger: c(danger),
    info: c(info),
    enforce_wcag: true,
  }
}

///|
/// Spring `(stiffness, damping, mass)` from a perceptual response time in
/// seconds and a bounce amount in `0..1` (`0` is critically damped).
pub fn spring_from_response(
  response : Double,
  bounce~ : Double = 0.0,
) -> (Double, Double, Double) {
  let r = response.max(0.05)
  let w = 2.0 * @math.PI / r
  let k = w * w
  let c = 2.0 * (1.0 - bounce.max(0.0).min(0.95)) * w
  (round_px(k), round_px(c), 1.0)
}

///|
/// **Joyful Tactile** — toy-like game-console UI: warm card-stock canvas (or a
/// deep-sea navy at night), a signal red accent with sky blue, star gold and
/// pipe green companions, big squircle corners, chunky 2px outlines, solid
/// push-down lips under every control, bouncy springs, and a curtain-style
/// stage transition.
pub fn joyful_tactile_recipe() -> StyleRecipe {
  {
    id: "joyful-tactile",
    name: "Joyful Tactile",
    tagline: "Toy-plastic surfaces, push-down lips, bouncy stage curtains",
    light_seed: recipe_seed(
      false, 0xFAF7F2, 0x2B2420, 0xE60012, 0x00A859, 0xFFB800, 0xC2185B, 0x0AB9E6,
      60.0,
    ),
    dark_seed: recipe_seed(
      true, 0x0E1A2B, 0xF6F2EA, 0xE60012, 0x00A859, 0xFFB800, 0xC2185B, 0x0AB9E6,
      60.0,
    ),
    prefers_dark: false,
    target: Standard,
    shape: ThemeShape::new(
      spacing_unit=4.0,
      radius_style=Rounded,
      radius_scale=1.2,
      corner_curve=Continuous,
      border_width=2.0,
      font_sans="\"SF Pro Rounded\", \"Hiragino Maru Gothic ProN\", \"Varela Round\", Nunito, Quicksand, ui-rounded, system-ui, sans-serif",
      font_mono="ui-monospace, \"SF Mono\", Menlo, monospace",
      shadow_strength=1.0,
      surface=Tactile,
      depth=4.0,
      texture=Halftone,
      texture_strength=1.0,
    ),
    type_scale: 1.0,
    type_leading: 1.0,
    durations: Map([
      ("fast", 120.0),
      ("normal", 200.0),
      ("slow", 380.0),
      ("curtain", 520.0),
    ]),
    springs: Map([
      ("snappy", spring_from_response(0.28, bounce=0.38)),
      ("bouncy", spring_from_response(0.5, bounce=0.5)),
      ("gentle", spring_from_response(0.6, bounce=0.2)),
      ("smooth", spring_from_response(0.45, bounce=0.1)),
      ("interactive", spring_from_response(0.15)),
    ]),
  }
}

///|
/// **Vaporwave Pixel** — 1990s neon arcade: a deep CRT indigo canvas (or a
/// retro paper magazine by day), electric magenta with laser cyan, sunset
/// amber and phosphor green, square pixel corners, 2px solid outlines,
/// zero-blur offset shadows in clashing neon layers, monospace type with
/// uppercase labels, scanlines, and quick stepped transitions.
pub fn vaporwave_pixel_recipe() -> StyleRecipe {
  let mono = "\"SF Mono\", ui-monospace, \"JetBrains Mono\", \"IBM Plex Mono\", Menlo, Consolas, monospace"
  {
    id: "vaporwave-pixel",
    name: "Vaporwave Pixel",
    tagline: "CRT indigo, neon offset shadows, arcade-quick motion",
    light_seed: recipe_seed(
      false, 0xF4ECDD, 0x1A0B3B, 0xFF2A85, 0x39FF14, 0xFFB800, 0xFF3B30, 0x00F0FF,
      72.0,
    ),
    dark_seed: recipe_seed(
      true, 0x0B061A, 0xF3EEFF, 0xFF2A85, 0x39FF14, 0xFFB800, 0xFF3B30, 0x00F0FF,
      72.0,
    ),
    prefers_dark: true,
    target: Standard,
    shape: ThemeShape::new(
      spacing_unit=4.0,
      radius_style=Sharp,
      radius_scale=1.0,
      corner_curve=Square,
      border_width=2.0,
      font_sans=mono,
      font_mono=mono,
      shadow_strength=1.0,
      surface=Pixel,
      depth=3.0,
      texture=Scanlines,
      texture_strength=1.0,
    ),
    type_scale: 0.94,
    type_leading: 1.0,
    durations: Map([
      ("fast", 60.0),
      ("normal", 100.0),
      ("slow", 160.0),
      ("curtain", 300.0),
    ]),
    springs: Map([
      ("snappy", spring_from_response(0.16)),
      ("bouncy", spring_from_response(0.22, bounce=0.12)),
      ("gentle", spring_from_response(0.3)),
      ("smooth", spring_from_response(0.25)),
      ("interactive", spring_from_response(0.12)),
    ]),
  }
}

///|
/// Every built-in style recipe.
pub fn style_recipes() -> Array[StyleRecipe] {
  [joyful_tactile_recipe(), vaporwave_pixel_recipe()]
}

///|
let joyful_tactile_slot : PresetCacheSlot = { spec: None, }

///|
let vaporwave_pixel_slot : PresetCacheSlot = { spec: None, }

///|
/// Return the built-in `"joyful-tactile"` `DesignSystemSpec` preset
/// (see `joyful_tactile_recipe`).
pub fn joyful_tactile_design_system() -> DesignSystemSpec {
  match joyful_tactile_slot.spec {
    Some(s) => s
    None => {
      let s = joyful_tactile_recipe().design_system()
      joyful_tactile_slot.spec = Some(s)
      s
    }
  }
}

///|
/// Return the built-in `"vaporwave-pixel"` `DesignSystemSpec` preset
/// (see `vaporwave_pixel_recipe`).
pub fn vaporwave_pixel_design_system() -> DesignSystemSpec {
  match vaporwave_pixel_slot.spec {
    Some(s) => s
    None => {
      let s = vaporwave_pixel_recipe().design_system()
      vaporwave_pixel_slot.spec = Some(s)
      s
    }
  }
}
