/// - **Overlay**: builder-values — JS-target MoonBit bridge powering the Stripe + Codex Color System Studio HTML demo.

///|
fn parse_hex_or(s : String, fallback : @Colors.Color) -> @Colors.Color {
  match @Colors.Color::parse(s) {
    Some(c) => c
    None => fallback
  }
}

///|
fn round2(x : Double) -> Double {
  (x * 100.0).round() / 100.0
}

///|
fn round3(x : Double) -> Double {
  (x * 1000.0).round() / 1000.0
}

///|
fn level_str(l : @ColorsDesign.WcagLevel) -> String {
  match l {
    @ColorsDesign.WcagLevel::Aaa => "AAA"
    @ColorsDesign.WcagLevel::Aa => "AA"
    @ColorsDesign.WcagLevel::AaLarge => "AA-Large"
    @ColorsDesign.WcagLevel::Fail => "Fail"
  }
}

///|
fn maybe_cvd(c : @Colors.Color, cvd_mode : String) -> @Colors.Color {
  let rgba = c.to_rgba()
  let sim = match cvd_mode {
    "protanopia" =>
      @ColorsDesign.simulate_cvd(
        rgba,
        @ColorsDesign.ColorVisionDeficiency::Protanopia,
      )
    "deuteranopia" =>
      @ColorsDesign.simulate_cvd(
        rgba,
        @ColorsDesign.ColorVisionDeficiency::Deuteranopia,
      )
    "tritanopia" =>
      @ColorsDesign.simulate_cvd(
        rgba,
        @ColorsDesign.ColorVisionDeficiency::Tritanopia,
      )
    "achromatopsia" =>
      @ColorsDesign.simulate_cvd(
        rgba,
        @ColorsDesign.ColorVisionDeficiency::Achromatopsia,
      )
    _ => rgba
  }
  sim.to_color()
}

///|
fn hue_row_json(
  name : String,
  seed : @Colors.Color,
  bg : @Colors.Color,
  cvd_mode : String,
) -> Json {
  let seed_rgba = seed.to_rgba()
  let bg_rgba = bg.to_rgba()
  let acc_scale = @ColorsDesign.generate_accessible_scale(
    seed_rgba,
    bg_rgba,
    name~,
  )
  let acc_steps : Array[Json] = []
  for step in acc_scale.steps {
    let display = maybe_cvd(step.color, cvd_mode)
    let m : Map[String, Json] = Map([
      ("name", Json::string(step.name)),
      ("targetContrast", Json::number(round2(step.target_contrast))),
      ("hex", Json::string(step.color.to_hex())),
      ("displayHex", Json::string(display.to_hex())),
      ("oklchCss", Json::string(step.color.to_rgba().to_css_oklch())),
      ("oklchL", Json::number(round2(step.oklch_l))),
      ("oklchC", Json::number(round3(step.oklch_c))),
      ("oklchH", Json::number(round2(step.oklch_h))),
      ("labL", Json::number(round2(step.lab_l))),
      ("wcag", Json::number(round2(step.wcag_vs_bg))),
      ("apca", Json::number(round2(step.apca_vs_bg))),
      ("level", Json::string(level_str(step.level))),
    ])
    acc_steps.push(Json::object(m))
  }

  let naive = @ColorsDesign.hsl_naive_scale(seed_rgba, steps=10)
  let naive_steps : Array[Json] = []
  let step_names = [
    "50", "100", "200", "300", "400", "500", "600", "700", "800", "900",
  ]
  for i in 0..<naive.length() {
    let col = naive[i]
    let rgba = col.to_rgba()
    let display = maybe_cvd(col, cvd_mode)
    let m : Map[String, Json] = Map([
      ("name", Json::string(step_names[i])),
      ("hex", Json::string(col.to_hex())),
      ("displayHex", Json::string(display.to_hex())),
      ("labL", Json::number(round2(rgba.to_lab().l))),
      ("oklchL", Json::number(round2(rgba.to_oklch().l))),
      ("wcag", Json::number(round2(@ColorsDesign.wcag_contrast(rgba, bg_rgba)))),
    ])
    naive_steps.push(Json::object(m))
  }

  let row : Map[String, Json] = Map([
    ("name", Json::string(name)),
    ("seedHex", Json::string(seed.to_hex())),
    ("accessible", Json::array(acc_steps)),
    ("naiveHsl", Json::array(naive_steps)),
  ])
  Json::object(row)
}

///|
/// Compute the entire Stripe + Codex Color System Studio state as a JSON string.
/// Exported directly to ES Modules under `--target js`.
pub fn compute_studio_json(
  accent_hex : String,
  surface_hex : String,
  ink_hex : String,
  contrast : Double,
  is_dark : Bool,
  enforce_wcag : Bool,
  success_hex : String,
  warning_hex : String,
  danger_hex : String,
  info_hex : String,
  cvd_mode : String,
) -> String {
  let accent = parse_hex_or(accent_hex, @Colors.Color::rgb(r=99, g=91, b=255))
  let surface = parse_hex_or(
    surface_hex,
    if is_dark {
      @Colors.Color::rgb(r=17, g=19, b=24)
    } else {
      @Colors.Color::rgb(r=255, g=255, b=255)
    },
  )
  let ink = parse_hex_or(
    ink_hex,
    if is_dark {
      @Colors.Color::rgb(r=241, g=245, b=249)
    } else {
      @Colors.Color::rgb(r=15, g=23, b=42)
    },
  )
  let success = parse_hex_or(success_hex, @Colors.Color::rgb(r=22, g=163, b=74))
  let warning = parse_hex_or(warning_hex, @Colors.Color::rgb(r=217, g=119, b=6))
  let danger = parse_hex_or(danger_hex, @Colors.Color::rgb(r=225, g=29, b=72))
  let info = parse_hex_or(info_hex, @Colors.Color::rgb(r=124, g=58, b=237))

  let active_seed : @ColorsDesign.ThemeSeed = {
    accent,
    surface,
    ink,
    contrast: contrast.max(0.0).min(100.0),
    is_dark,
    success,
    warning,
    danger,
    info,
    enforce_wcag,
  }
  let light_seed = if is_dark {
    @ColorsDesign.ThemeSeed::light(
      accent~,
      contrast~,
      success~,
      warning~,
      danger~,
      info~,
      enforce_wcag~,
    )
  } else {
    active_seed
  }
  let dark_seed = if is_dark {
    active_seed
  } else {
    @ColorsDesign.ThemeSeed::dark(
      accent~,
      contrast~,
      success~,
      warning~,
      danger~,
      info~,
      enforce_wcag~,
    )
  }

  let scheme = @ColorsDesign.generate_surface_scheme(active_seed)
  let spec = @TailwindTokens.generate_tailwind_theme(
    light_seed~,
    dark_seed~,
    name="stripe-codex-studio",
  )

  // Multi-hue Stripe matrix (6 hues)
  let hues : Array[Json] = [
    hue_row_json("Accent", accent, surface, cvd_mode),
    hue_row_json(
      "Blue",
      @Colors.Color::rgb(r=37, g=99, b=235),
      surface,
      cvd_mode,
    ),
    hue_row_json("Emerald", success, surface, cvd_mode),
    hue_row_json("Amber", warning, surface, cvd_mode),
    hue_row_json("Rose", danger, surface, cvd_mode),
    hue_row_json("Violet", info, surface, cvd_mode),
  ]

  // 10x10 Stripe contrast pairing matrix for Accent scale
  let acc_colors : Array[@Colors.Color] = []
  for s in scheme.accent_scale.steps {
    acc_colors.push(s.color)
  }
  let mat = @ColorsDesign.contrast_matrix(acc_colors)
  let mat_json : Array[Json] = []
  for row in mat {
    let rj : Array[Json] = []
    for v in row {
      rj.push(Json::number(round2(v)))
    }
    mat_json.push(Json::array(rj))
  }

  // Active Tailwind/shadcn token map (both exact CSS & CVD display hex)
  let active_tokens = @TailwindTokens.surface_scheme_to_token_map(scheme)
  let shadcn_vars : Map[String, Json] = Map([])
  let shadcn_display : Map[String, Json] = Map([])
  active_tokens.each(fn(k, u) {
    let col = @Colors.Color::from_packed(u)
    let ok = col.to_rgba().to_css_oklch()
    let disp = maybe_cvd(col, cvd_mode).to_rgba().to_css_oklch()
    shadcn_vars["--color-" + k] = Json::string(ok)
    shadcn_vars["--" + k] = Json::string(ok)
    shadcn_display["--color-" + k] = Json::string(disp)
    shadcn_display["--" + k] = Json::string(disp)
  })

  // Codex desktop CSS vars
  let codex_map = @TailwindTokens.scheme_to_codex_css_vars(scheme)
  let codex_vars : Map[String, Json] = Map([])
  codex_map.each(fn(k, v) { codex_vars[k] = Json::string(v) })

  // Accessibility audit
  let audits : Array[Json] = []
  let mut passed_count = 0
  let audit_list = scheme.audit()
  for e in audit_list {
    if e.passed {
      passed_count = passed_count + 1
    }
    let m : Map[String, Json] = Map([
      ("pair", Json::string(e.pair)),
      ("fgHex", Json::string(e.fg.to_hex())),
      ("bgHex", Json::string(e.bg.to_hex())),
      ("fgDisplay", Json::string(maybe_cvd(e.fg, cvd_mode).to_hex())),
      ("bgDisplay", Json::string(maybe_cvd(e.bg, cvd_mode).to_hex())),
      ("wcag", Json::number(round2(e.wcag))),
      ("apca", Json::number(round2(e.apca))),
      ("level", Json::string(level_str(e.level))),
      ("required", Json::number(round2(e.required))),
      ("passed", Json::boolean(e.passed)),
    ])
    audits.push(Json::object(m))
  }

  let root : Map[String, Json] = Map([
    ("isDark", Json::boolean(is_dark)),
    ("enforceWcag", Json::boolean(enforce_wcag)),
    ("contrast", Json::number(round2(contrast))),
    ("hues", Json::array(hues)),
    ("contrastMatrix", Json::array(mat_json)),
    ("shadcnVars", Json::object(shadcn_vars)),
    ("shadcnDisplayVars", Json::object(shadcn_display)),
    ("codexVars", Json::object(codex_vars)),
    ("oklchStylesheet", Json::string(spec.to_oklch_css_variables_stylesheet())),
    ("audit", Json::array(audits)),
    ("auditPassed", Json::number(passed_count.to_double())),
    ("auditTotal", Json::number(audit_list.length().to_double())),
  ])
  Json::object(root).stringify()
}

///|
/// Dogfood `opraying/tailwind/Tailwind` (`TailwindSheet`) directly in the browser
/// to compile all utility classes used by the studio HTML page itself into a
/// Tailwind v4 CSS stylesheet (returned as JSON `{ css, ruleCount, bytes }`).
pub fn compile_tailwind_css_json(all_classes : String) -> String {
  let base_spec = @TailwindTokens.generate_tailwind_theme(
    light_seed=@ColorsDesign.ThemeSeed::light(
      accent=@Colors.Color::rgb(r=99, g=91, b=255),
    ),
    dark_seed=@ColorsDesign.ThemeSeed::dark(
      accent=@Colors.Color::rgb(r=122, g=115, b=255),
    ),
    name="stripe-codex-studio",
  )
  let sheet = @Tailwind.TailwindSheet::new(design=base_spec)
  sheet.add_classes(all_classes)
  let opts : @Tailwind.TailwindSheetOptions = {
    ..@Tailwind.TailwindSheetOptions::tailwind_v4(),
    include_theme_vars: false,
  }
  let css = sheet.to_css_with_options(opts)
  let out : Map[String, Json] = Map([
    ("css", Json::string(css)),
    ("ruleCount", Json::number(sheet.rule_count().to_double())),
    ("bytes", Json::number(css.length().to_double())),
  ])
  Json::object(out).stringify()
}
