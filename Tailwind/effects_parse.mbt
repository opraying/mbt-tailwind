/// - **Overlay**: builder-values — Visual, border, logical radius, shadow/inset-shadow, ring/inset-ring, gradient, filter, SVG, cursor, transition, animation, and misc utility parsers.

///|
fn parse_stop_pct(v : String) -> Double? {
  match v.strip_suffix("%") {
    Some(p) =>
      parse_bare_nonneg_num(p.to_owned()).map(fn(n) {
        (n / 100.0).clamp(min=0.0, max=1.0)
      })
    None => None
  }
}

///|
fn color_token_to_css(design : DesignSystemSpec, v : String) -> String? {
  match parse_color_token(design, v) {
    Some(Static(c)) => Some(@tokens.rgba_u32_to_css(c))
    Some(Current(_)) => Some("currentColor")
    Some(Theme(name, a)) =>
      Some(
        @tokens.rgba_u32_to_css(
          @tokens.rgba_u32_with_alpha(
            design.resolve_color(name).unwrap_or(0x000000FFU),
            a,
          ),
        ),
      )
    Some(CssVar(var_name, a)) => Some(css_var_color_expr(var_name, a))
    None => None
  }
}

///|
fn parse_duration_ms(vs : String) -> Double? {
  match parse_bare_nonneg_num(vs) {
    Some(ms) => Some(ms)
    None =>
      match unwrap_bracket(vs) {
        Some(raw) => {
          let t = raw.trim().to_owned()
          match t.strip_suffix("ms") {
            Some(n) => parse_double_opt(n.to_owned())
            None =>
              match t.strip_suffix("s") {
                Some(n) =>
                  parse_double_opt(n.to_owned()).map(fn(sec) { sec * 1000.0 })
                None => parse_double_opt(t)
              }
          }
        }
        None => None
      }
  }
}

///|
let border_prefix_table : ReadOnlyArray[(String, BorderSideMask)] = [
  ("border-x-", Horizontal),
  ("border-y-", Vertical),
  ("border-t-", Top),
  ("border-r-", Right),
  ("border-b-", Bottom),
  ("border-l-", Left),
  ("border-s-", Start),
  ("border-e-", End),
  ("border-", All),
]

///|
let rounded_prefix_table : ReadOnlyArray[(String, CornerMask)] = [
  ("rounded-tl-", TopLeft),
  ("rounded-tr-", TopRight),
  ("rounded-br-", BottomRight),
  ("rounded-bl-", BottomLeft),
  ("rounded-ss-", StartStart),
  ("rounded-se-", StartEnd),
  ("rounded-es-", EndStart),
  ("rounded-ee-", EndEnd),
  ("rounded-t-", Top),
  ("rounded-r-", Right),
  ("rounded-b-", Bottom),
  ("rounded-l-", Left),
  ("rounded-s-", Start),
  ("rounded-e-", End),
  ("rounded-", All),
]

///|
fn parse_gradient_stop(
  design : DesignSystemSpec,
  vs : String,
  slot : Int32,
) -> Array[TwDecl]? {
  match parse_stop_pct(vs) {
    Some(p) =>
      return Some([
        if slot == 0 {
          SetGradientFromPos(p)
        } else if slot == 1 {
          SetGradientViaPos(p)
        } else {
          SetGradientToPos(p)
        },
      ])
    None => ()
  }
  match parse_color_token(design, vs) {
    Some(Static(c)) =>
      Some([
        if slot == 0 {
          SetGradientFrom(c, None)
        } else if slot == 1 {
          SetGradientVia(c, None)
        } else {
          SetGradientTo(c, None)
        },
      ])
    Some(Theme(name, a)) =>
      Some([
        if slot == 0 {
          SetGradientFromTheme(name, a)
        } else if slot == 1 {
          SetGradientViaTheme(name, a)
        } else {
          SetGradientToTheme(name, a)
        },
      ])
    Some(Current(a)) =>
      Some([
        if slot == 0 {
          SetGradientFromCurrent(a)
        } else if slot == 1 {
          SetGradientViaCurrent(a)
        } else {
          SetGradientToCurrent(a)
        },
      ])
    Some(CssVar(var_name, a)) => {
      let prop = if slot == 0 {
        "--tw-gradient-from"
      } else if slot == 1 {
        "--tw-gradient-via"
      } else {
        "--tw-gradient-to"
      }
      Some([SetCssProp(prop, css_var_color_expr(var_name, a))])
    }
    None => None
  }
}

///|
fn adjust_shadow_layers(
  layers : Array[BoxShadowSpec],
  alpha_opt : Double?,
) -> Array[BoxShadowSpec] {
  match alpha_opt {
    Some(a) =>
      layers.map(fn(l) {
        { ..l, color: @tokens.rgba_u32_with_alpha(l.color, a), }
      })
    None => layers.copy()
  }
}

///|
#inline(never)
fn resolve_theme_color_u32(
  design : DesignSystemSpec,
  name : String,
  alpha : Double,
  fallback : UInt32,
) -> UInt32 {
  @tokens.rgba_u32_with_alpha(
    design.resolve_color(name).unwrap_or(fallback),
    alpha,
  )
}

///|
#inline(never)
fn parse_blur_px(vs : String) -> Double? {
  match @tokens.blur_px(vs) {
    Some(r) => Some(r)
    None =>
      match unwrap_bracket(vs) {
        Some(raw) => parse_css_length_px(raw)
        None => None
      }
  }
}

///|
#inline(never)
fn parse_ring_utility(
  design : DesignSystemSpec,
  vs : String,
  is_inset : Bool,
) -> Array[TwDecl]? {
  match parse_bare_nonneg_int(vs) {
    Some(n) =>
      return Some([
        if is_inset {
          SetInsetRingWidth(n.to_double())
        } else {
          SetRingWidth(n.to_double())
        },
      ])
    None => ()
  }
  match unwrap_bracket(vs) {
    Some(raw) if !starts_with(raw, "#") && !starts_with(raw, "rgb") =>
      match parse_css_length_px(strip_hint(raw, "length")) {
        Some(w) =>
          return Some([
            if is_inset {
              SetInsetRingWidth(w)
            } else {
              SetRingWidth(w)
            },
          ])
        None => ()
      }
    _ => ()
  }
  match parse_color_token(design, vs) {
    Some(Static(c)) =>
      Some([if is_inset { SetInsetRingColor(c) } else { SetRingColor(c) }])
    Some(Current(a)) =>
      Some([if is_inset { SetInsetRingCurrent(a) } else { SetRingCurrent(a) }])
    Some(Theme(name, a)) =>
      Some([
        if is_inset {
          SetInsetRingTheme(name, a)
        } else {
          SetRingTheme(name, a)
        },
      ])
    Some(CssVar(var_name, a)) =>
      Some([
        SetCssProp(
          if is_inset {
            "--tw-inset-ring-color"
          } else {
            "--tw-ring-color"
          },
          css_var_color_expr(var_name, a),
        ),
      ])
    None => None
  }
}

///|
priv enum PctFilterKind {
  Brightness
  Contrast
  Grayscale
  Invert
  Saturate
  Sepia
}

///|
/// Pure-static table: `(prefix, kind, clamp_01)`.
let pct_filter_table : ReadOnlyArray[(String, PctFilterKind, Bool)] = [
  ("brightness-", Brightness, false),
  ("contrast-", Contrast, false),
  ("grayscale-", Grayscale, true),
  ("invert-", Invert, true),
  ("saturate-", Saturate, false),
  ("sepia-", Sepia, true),
]

///|
/// Sorted keyword table shared by `origin-*` and `perspective-origin-*`.
let origin_keyword_table : ReadOnlyArray[(String, String)] = [
  ("bottom", "bottom"),
  ("bottom-left", "bottom left"),
  ("bottom-right", "bottom right"),
  ("center", "center"),
  ("left", "left"),
  ("right", "right"),
  ("top", "top"),
  ("top-left", "top left"),
  ("top-right", "top right"),
]

///|
priv enum ObjectKeyword {
  Fit(String)
  Pos(String)
}

///|
let object_keyword_table : ReadOnlyArray[(String, ObjectKeyword)] = [
  ("bottom", Pos("bottom")),
  ("bottom-left", Pos("left bottom")),
  ("bottom-right", Pos("right bottom")),
  ("center", Pos("center")),
  ("contain", Fit("contain")),
  ("cover", Fit("cover")),
  ("fill", Fit("fill")),
  ("left", Pos("left")),
  ("left-bottom", Pos("left bottom")),
  ("left-top", Pos("left top")),
  ("none", Fit("none")),
  ("right", Pos("right")),
  ("right-bottom", Pos("right bottom")),
  ("right-top", Pos("right top")),
  ("scale-down", Fit("scale-down")),
  ("top", Pos("top")),
  ("top-left", Pos("left top")),
  ("top-right", Pos("right top")),
]

///|
let will_change_table : ReadOnlyArray[(String, String)] = [
  ("auto", "auto"),
  ("contents", "contents"),
  ("scroll", "scroll-position"),
  ("transform", "transform"),
]

///|
fn parse_visual_effects_utility(
  design : DesignSystemSpec,
  u : String,
) -> Array[TwDecl]? {
  if u.length() < 2 {
    return None
  }
  let c0 = u.unsafe_get(0)
  for i in 0..<pct_filter_table.length() {
    let (pre, kind, clamp01) = pct_filter_table[i]
    if pre.unsafe_get(0) == c0 && u.has_prefix(pre) {
      let vs = u.clamped_view(start=pre.length()).to_owned()
      return match parse_bare_nonneg_num(vs) {
        Some(n) => {
          let ratio = n / 100.0
          let v = if clamp01 { ratio.clamp(min=0.0, max=1.0) } else { ratio }
          Some([
            match kind {
              Brightness => SetFilterBrightness(v)
              Contrast => SetFilterContrast(v)
              Grayscale => SetFilterGrayscale(v)
              Invert => SetFilterInvert(v)
              Saturate => SetFilterSaturate(v)
              Sepia => SetFilterSepia(v)
            },
          ])
        }
        None => None
      }
    }
  }
  match c0 {
    // 'b' -> bg-*, border-*, backdrop-blur-*, blur-*
    98 =>
      if strip_prefix_str(u, "bg-linear-") is Some(vs) {
        match parse_angle_deg(vs, false) {
          Some(d) => Some([SetGradientKind(Some(GradientKindSpec::Linear(d)))])
          None => None
        }
      } else if strip_prefix_str(u, "bg-conic-") is Some(vs) {
        match parse_angle_deg(vs, false) {
          Some(_) => Some([SetGradientKind(Some(GradientKindSpec::Conic))])
          None => None
        }
      } else if strip_prefix_str(u, "bg-") is Some(vs) {
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetBgColor(c)])
          Some(Current(a)) => Some([SetBgCurrent(a)])
          Some(Theme(name, a)) => Some([SetBgTheme(name, a)])
          Some(CssVar(var_name, a)) =>
            Some([
              SetCssProp("background-color", css_var_color_expr(var_name, a)),
            ])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) =>
                match @tokens.parse_css_gradient_with_deps(raw, design~) {
                  Some((spec, uses_theme, uses_current)) =>
                    if !uses_theme && !uses_current {
                      Some([SetGradientSpec(spec)])
                    } else {
                      let mut gdeps = 0U
                      if uses_theme {
                        gdeps = gdeps | TW_DEP_DARK | TW_DEP_THEME
                      }
                      if uses_current {
                        gdeps = gdeps | TW_DEP_CURRENT_COLOR
                      }
                      Some([SetGradientCss(raw, gdeps)])
                    }
                  None => None
                }
              None => None
            }
        }
      } else if starts_with(u, "border-") {
        match match_prefix_table(border_prefix_table, u) {
          Some((side, vs)) => parse_border_utility(design, side, vs)
          None => None
        }
      } else if strip_prefix_str(u, "backdrop-blur-") is Some(vs) {
        match parse_blur_px(vs) {
          Some(r) => Some([SetBackdropBlur(r)])
          None => None
        }
      } else if strip_prefix_str(u, "blur-") is Some(vs) {
        match parse_blur_px(vs) {
          Some(r) => Some([SetBlur(r)])
          None => None
        }
      } else {
        None
      }
    // 'f' -> from-*, fill-*
    102 =>
      if strip_prefix_str(u, "from-") is Some(vs) {
        parse_gradient_stop(design, vs, 0)
      } else if strip_prefix_str(u, "fill-") is Some(vs) {
        if vs == "none" {
          Some([SetFill("none")])
        } else {
          match color_token_to_css(design, vs) {
            Some(c) => Some([SetFill(c)])
            None => None
          }
        }
      } else {
        None
      }
    // 'v' -> via-*
    118 =>
      match strip_prefix_str(u, "via-") {
        Some(vs) => parse_gradient_stop(design, vs, 1)
        None => None
      }
    // 't' -> to-*
    116 =>
      match strip_prefix_str(u, "to-") {
        Some(vs) => parse_gradient_stop(design, vs, 2)
        None => None
      }
    // 'r' -> rounded-*, ring-*
    114 =>
      if starts_with(u, "rounded-") {
        match match_prefix_table(rounded_prefix_table, u) {
          Some((mask, vs)) =>
            match parse_radius_px(design, vs) {
              Some(r) => Some([SetCornerRadius(mask, r)])
              None => None
            }
          None => None
        }
      } else if strip_prefix_str(u, "ring-offset-") is Some(vs) {
        match parse_bare_nonneg_int(vs) {
          Some(n) => return Some([SetRingOffset(n.to_double())])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetRingOffsetColor(c)])
          Some(Theme(name, a)) =>
            Some([
              SetRingOffsetColor(
                resolve_theme_color_u32(design, name, a, 0xFFFFFFFFU),
              ),
            ])
          _ => None
        }
      } else if strip_prefix_str(u, "ring-") is Some(vs) {
        parse_ring_utility(design, vs, false)
      } else {
        None
      }
    // 'i' -> inset-ring-*, inset-shadow-*
    105 =>
      if strip_prefix_str(u, "inset-ring-") is Some(vs) {
        parse_ring_utility(design, vs, true)
      } else if strip_prefix_str(u, "inset-shadow-") is Some(vs) {
        let (base, alpha_opt) = match vs.split_once("/") {
          Some((b, m)) => (b.to_owned(), parse_alpha_modifier(m.to_owned()))
          None => (vs, None)
        }
        match @tokens.inset_shadow_spec(base) {
          Some(layers) =>
            return Some([
              SetInsetShadow(adjust_shadow_layers(layers, alpha_opt)),
            ])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetInsetShadowColor(c)])
          Some(Theme(name, a)) =>
            Some([
              SetInsetShadowColor(
                resolve_theme_color_u32(design, name, a, 0x0000000DU),
              ),
            ])
          _ => None
        }
      } else {
        None
      }
    // 'o' -> outline-*, opacity-*, origin-*, object-*
    111 =>
      if strip_prefix_str(u, "outline-") is Some(vs) {
        match parse_bare_nonneg_num(vs) {
          Some(w) => return Some([SetOutlineWidth(w)])
          None => ()
        }
        match unwrap_bracket(vs) {
          Some(raw) if !starts_with(raw, "#") &&
            !starts_with(raw, "rgb") &&
            !starts_with(raw, "hsl") &&
            !starts_with(raw, "oklch") &&
            !starts_with(raw, "var(") &&
            !starts_with(raw, "color:") =>
            match parse_css_length_px(strip_hint_view(raw, "length")) {
              Some(w) if w >= 0.0 => return Some([SetOutlineWidth(w)])
              _ => ()
            }
          _ => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetOutlineColor(c)])
          Some(Current(a)) => Some([SetOutlineCurrent(a)])
          Some(Theme(name, a)) => Some([SetOutlineTheme(name, a)])
          Some(CssVar(var_name, a)) =>
            Some([SetCssProp("outline-color", css_var_color_expr(var_name, a))])
          None => None
        }
      } else if strip_prefix_str(u, "opacity-") is Some(vs) {
        match parse_bare_nonneg_num(vs) {
          Some(n) => Some([SetOpacity((n / 100.0).clamp(min=0.0, max=1.0))])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) =>
                match parse_double_opt(raw.trim().to_owned()) {
                  Some(o) => Some([SetOpacity(o.clamp(min=0.0, max=1.0))])
                  None => None
                }
              None => None
            }
        }
      } else if strip_prefix_str(u, "origin-") is Some(vs) {
        match bsearch_sv_kv(origin_keyword_table, vs) {
          Some(v) => Some([SetTransformOrigin(v)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => Some([SetTransformOrigin(raw)])
              None => None
            }
        }
      } else if strip_prefix_str(u, "object-") is Some(vs) {
        match bsearch_sv_kv(object_keyword_table, vs) {
          Some(Fit(v)) => Some([SetObjectFit(v)])
          Some(Pos(v)) => Some([SetObjectPosition(v)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => Some([SetObjectPosition(raw)])
              None => None
            }
        }
      } else {
        None
      }
    // 's' -> shadow-*, stroke-*
    115 =>
      if strip_prefix_str(u, "shadow-") is Some(vs) {
        let (base, alpha_opt) = match vs.split_once("/") {
          Some((b, m)) => (b.to_owned(), parse_alpha_modifier(m.to_owned()))
          None => (vs, None)
        }
        match unwrap_paren_var(base) {
          Some((hint, var_name)) =>
            if hint is None || hint is Some("shadow") {
              match design.resolve_shadow(var_name) {
                Some(layers) =>
                  return Some([
                    SetShadow(adjust_shadow_layers(layers, alpha_opt)),
                  ])
                None => ()
              }
            }
          None => ()
        }
        match design.resolve_shadow(base) {
          Some(layers) =>
            return Some([SetShadow(adjust_shadow_layers(layers, alpha_opt))])
          None => ()
        }
        match unwrap_bracket(base) {
          Some(raw) =>
            match @tokens.parse_box_shadows(raw) {
              Some(layers) => return Some([SetShadow(layers)])
              None => ()
            }
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetShadowColor(c)])
          Some(Theme(name, a)) =>
            Some([
              SetShadowColor(
                resolve_theme_color_u32(design, name, a, 0x00000040U),
              ),
            ])
          _ => None
        }
      } else if strip_prefix_str(u, "stroke-") is Some(vs) {
        if vs == "none" {
          return Some([SetStroke("none")])
        }
        match parse_bare_nonneg_num(vs) {
          Some(_) => return Some([SetStrokeWidth(vs)])
          None => ()
        }
        match unwrap_bracket(vs) {
          Some(raw) if starts_with(raw, "length:") ||
            starts_with(raw, "number:") ||
            parse_css_length_px(raw) is Some(_) =>
            return Some([
              SetStrokeWidth(strip_hint(strip_hint(raw, "length"), "number")),
            ])
          _ => ()
        }
        match color_token_to_css(design, vs) {
          Some(c) => Some([SetStroke(c)])
          None => None
        }
      } else {
        None
      }
    // 'c' -> cursor-*, caret-*
    99 =>
      if strip_prefix_str(u, "cursor-") is Some(vs) {
        match CursorStyleSpec::parse(vs) {
          Some(c) => Some([SetCursor(c)])
          None => None
        }
      } else if strip_prefix_str(u, "caret-") is Some(vs) {
        match color_token_to_css(design, vs) {
          Some(c) => Some([SetCaretColor(c)])
          None => None
        }
      } else {
        None
      }
    // 'd' -> duration-*, delay-*
    100 =>
      // Numeric / arbitrary values first, then the design system's named
      // duration tokens (`duration-fast`, `duration-normal`, `duration-slow`).
      if strip_prefix_str(u, "duration-") is Some(vs) {
        match parse_duration_ms(vs) {
          Some(ms) => Some([SetTransitionDuration(ms)])
          None =>
            match design.tokens.durations.get(vs) {
              Some(ms) => Some([SetTransitionDuration(ms)])
              None => None
            }
        }
      } else if strip_prefix_str(u, "delay-") is Some(vs) {
        match parse_duration_ms(vs) {
          Some(ms) => Some([SetTransitionDelay(ms)])
          None =>
            match design.tokens.durations.get(vs) {
              Some(ms) => Some([SetTransitionDelay(ms)])
              None => None
            }
        }
      } else {
        None
      }
    // 'e' -> ease-*
    101 =>
      if strip_prefix_str(u, "ease-spring-") is Some(vs) {
        match design.tokens.springs.get(vs) {
          Some(sp) => Some([SetTransition(250.0, 0.0, Some(sp))])
          None => None
        }
      } else if strip_prefix_str(u, "ease-") is Some(vs) {
        match @tokens.ease_timing_css(vs) {
          Some(tf) => Some([SetTransitionTiming(tf)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => Some([SetTransitionTiming(raw)])
              None => None
            }
        }
      } else {
        None
      }
    // 'a' -> animate-*, accent-*
    97 =>
      if strip_prefix_str(u, "animate-") is Some(vs) {
        match @tokens.animate_css(vs) {
          Some(anim) => Some([SetAnimation(anim)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => Some([SetAnimation(raw)])
              None => None
            }
        }
      } else if strip_prefix_str(u, "accent-") is Some(vs) {
        if vs == "auto" {
          Some([SetAccentColor("auto")])
        } else {
          match color_token_to_css(design, vs) {
            Some(c) => Some([SetAccentColor(c)])
            None => None
          }
        }
      } else {
        None
      }
    // 'w' -> will-change-*
    119 =>
      match strip_prefix_str(u, "will-change-") {
        Some(vs) =>
          match bsearch_sv_kv(will_change_table, vs) {
            Some(v) => Some([SetWillChange(v)])
            None =>
              match unwrap_bracket(vs) {
                Some(raw) => Some([SetWillChange(raw)])
                None => None
              }
          }
        None => None
      }
    _ => None
  }
}
