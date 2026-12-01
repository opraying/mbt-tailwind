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
fn parse_visual_effects_utility(
  design : DesignSystemSpec,
  u : String,
) -> Array[TwDecl]? {
  if u.length() < 2 {
    return None
  }
  match u.unsafe_get(0) {
    // 'b' -> bg-*, border-*, backdrop-blur-*, blur-*, brightness-*
    98 =>
      if u.has_prefix("bg-linear-") {
        parse_angle_deg(slice_after(u, "bg-linear-"), false).map(fn(d) {
          [SetGradientKind(Some(GradientKindSpec::Linear(d)))]
        })
      } else if u.has_prefix("bg-conic-") {
        parse_angle_deg(slice_after(u, "bg-conic-"), false).map(fn(_) {
          [SetGradientKind(Some(GradientKindSpec::Conic))]
        })
      } else if u.has_prefix("bg-") {
        match parse_color_token(design, slice_after(u, "bg-")) {
          Some(Static(c)) => Some([SetBgColor(c)])
          Some(Current(a)) => Some([SetBgCurrent(a)])
          Some(Theme(name, a)) => Some([SetBgTheme(name, a)])
          Some(CssVar(var_name, a)) =>
            Some([
              SetCssProp("background-color", css_var_color_expr(var_name, a)),
            ])
          None => None
        }
      } else if u.has_prefix("border-x-") {
        parse_border_utility(design, Horizontal, slice_after(u, "border-x-"))
      } else if u.has_prefix("border-y-") {
        parse_border_utility(design, Vertical, slice_after(u, "border-y-"))
      } else if u.has_prefix("border-t-") {
        parse_border_utility(design, Top, slice_after(u, "border-t-"))
      } else if u.has_prefix("border-r-") {
        parse_border_utility(design, Right, slice_after(u, "border-r-"))
      } else if u.has_prefix("border-b-") {
        parse_border_utility(design, Bottom, slice_after(u, "border-b-"))
      } else if u.has_prefix("border-l-") {
        parse_border_utility(design, Left, slice_after(u, "border-l-"))
      } else if u.has_prefix("border-s-") {
        parse_border_utility(design, Start, slice_after(u, "border-s-"))
      } else if u.has_prefix("border-e-") {
        parse_border_utility(design, End, slice_after(u, "border-e-"))
      } else if u.has_prefix("border-") {
        parse_border_utility(design, All, slice_after(u, "border-"))
      } else if u.has_prefix("backdrop-blur-") {
        let vs = slice_after(u, "backdrop-blur-")
        match @tokens.blur_px(vs) {
          Some(r) => Some([SetBackdropBlur(r)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) =>
                parse_css_length_px(raw).map(fn(r) { [SetBackdropBlur(r)] })
              None => None
            }
        }
      } else if u.has_prefix("blur-") {
        let vs = slice_after(u, "blur-")
        match @tokens.blur_px(vs) {
          Some(r) => Some([SetBlur(r)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => parse_css_length_px(raw).map(fn(r) { [SetBlur(r)] })
              None => None
            }
        }
      } else if u.has_prefix("brightness-") {
        parse_bare_nonneg_num(slice_after(u, "brightness-")).map(fn(n) {
          [SetFilterBrightness(n / 100.0)]
        })
      } else {
        None
      }
    // 'f' -> from-*, fill-*
    102 =>
      if u.has_prefix("from-") {
        let vs = slice_after(u, "from-")
        match parse_stop_pct(vs) {
          Some(p) => return Some([SetGradientFromPos(p)])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetGradientFrom(c, None)])
          Some(Theme(name, a)) =>
            Some([
              SetGradientFrom(
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0x000000FFU),
                  a,
                ),
                None,
              ),
            ])
          _ => None
        }
      } else if u.has_prefix("fill-") {
        let vs = slice_after(u, "fill-")
        if vs == "none" {
          Some([SetFill("none")])
        } else {
          color_token_to_css(design, vs).map(fn(c) { [SetFill(c)] })
        }
      } else {
        None
      }
    // 'v' -> via-*
    118 =>
      if u.has_prefix("via-") {
        let vs = slice_after(u, "via-")
        match parse_stop_pct(vs) {
          Some(p) => return Some([SetGradientViaPos(p)])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetGradientVia(c, None)])
          Some(Theme(name, a)) =>
            Some([
              SetGradientVia(
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0x000000FFU),
                  a,
                ),
                None,
              ),
            ])
          _ => None
        }
      } else {
        None
      }
    // 't' -> to-*
    116 =>
      if u.has_prefix("to-") {
        let vs = slice_after(u, "to-")
        match parse_stop_pct(vs) {
          Some(p) => return Some([SetGradientToPos(p)])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetGradientTo(c, None)])
          Some(Theme(name, a)) =>
            Some([
              SetGradientTo(
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0x000000FFU),
                  a,
                ),
                None,
              ),
            ])
          _ => None
        }
      } else {
        None
      }
    // 'r' -> rounded-*, ring-*
    114 =>
      if u.has_prefix("rounded-") {
        if u.has_prefix("rounded-tl-") {
          parse_radius_px(design, slice_after(u, "rounded-tl-")).map(fn(r) {
            [SetCornerRadius(TopLeft, r)]
          })
        } else if u.has_prefix("rounded-tr-") {
          parse_radius_px(design, slice_after(u, "rounded-tr-")).map(fn(r) {
            [SetCornerRadius(TopRight, r)]
          })
        } else if u.has_prefix("rounded-br-") {
          parse_radius_px(design, slice_after(u, "rounded-br-")).map(fn(r) {
            [SetCornerRadius(BottomRight, r)]
          })
        } else if u.has_prefix("rounded-bl-") {
          parse_radius_px(design, slice_after(u, "rounded-bl-")).map(fn(r) {
            [SetCornerRadius(BottomLeft, r)]
          })
        } else if u.has_prefix("rounded-ss-") {
          parse_radius_px(design, slice_after(u, "rounded-ss-")).map(fn(r) {
            [SetCornerRadius(StartStart, r)]
          })
        } else if u.has_prefix("rounded-se-") {
          parse_radius_px(design, slice_after(u, "rounded-se-")).map(fn(r) {
            [SetCornerRadius(StartEnd, r)]
          })
        } else if u.has_prefix("rounded-es-") {
          parse_radius_px(design, slice_after(u, "rounded-es-")).map(fn(r) {
            [SetCornerRadius(EndStart, r)]
          })
        } else if u.has_prefix("rounded-ee-") {
          parse_radius_px(design, slice_after(u, "rounded-ee-")).map(fn(r) {
            [SetCornerRadius(EndEnd, r)]
          })
        } else if u.has_prefix("rounded-t-") {
          parse_radius_px(design, slice_after(u, "rounded-t-")).map(fn(r) {
            [SetCornerRadius(Top, r)]
          })
        } else if u.has_prefix("rounded-r-") {
          parse_radius_px(design, slice_after(u, "rounded-r-")).map(fn(r) {
            [SetCornerRadius(Right, r)]
          })
        } else if u.has_prefix("rounded-b-") {
          parse_radius_px(design, slice_after(u, "rounded-b-")).map(fn(r) {
            [SetCornerRadius(Bottom, r)]
          })
        } else if u.has_prefix("rounded-l-") {
          parse_radius_px(design, slice_after(u, "rounded-l-")).map(fn(r) {
            [SetCornerRadius(Left, r)]
          })
        } else if u.has_prefix("rounded-s-") {
          parse_radius_px(design, slice_after(u, "rounded-s-")).map(fn(r) {
            [SetCornerRadius(Start, r)]
          })
        } else if u.has_prefix("rounded-e-") {
          parse_radius_px(design, slice_after(u, "rounded-e-")).map(fn(r) {
            [SetCornerRadius(End, r)]
          })
        } else {
          parse_radius_px(design, slice_after(u, "rounded-")).map(fn(r) {
            [SetCornerRadius(All, r)]
          })
        }
      } else if u.has_prefix("ring-offset-") {
        let vs = slice_after(u, "ring-offset-")
        match parse_bare_nonneg_int(vs) {
          Some(n) => return Some([SetRingOffset(n.to_double())])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetRingOffsetColor(c)])
          Some(Theme(name, a)) =>
            Some([
              SetRingOffsetColor(
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0xFFFFFFFFU),
                  a,
                ),
              ),
            ])
          _ => None
        }
      } else if u.has_prefix("ring-") {
        let vs = slice_after(u, "ring-")
        match parse_bare_nonneg_int(vs) {
          Some(n) => return Some([SetRingWidth(n.to_double())])
          None => ()
        }
        match unwrap_bracket(vs) {
          Some(raw) if !raw.has_prefix("#") && !raw.has_prefix("rgb") =>
            match parse_css_length_px(strip_hint(raw, "length")) {
              Some(w) => return Some([SetRingWidth(w)])
              None => ()
            }
          _ => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetRingColor(c)])
          Some(Current(a)) => Some([SetRingCurrent(a)])
          Some(Theme(name, a)) => Some([SetRingTheme(name, a)])
          Some(CssVar(var_name, a)) =>
            Some([
              SetCssProp("--tw-ring-color", css_var_color_expr(var_name, a)),
            ])
          None => None
        }
      } else {
        None
      }
    // 'i' -> inset-ring-*, inset-shadow-*, invert-*
    105 =>
      if u.has_prefix("inset-ring-") {
        let vs = slice_after(u, "inset-ring-")
        match parse_bare_nonneg_int(vs) {
          Some(n) => return Some([SetInsetRingWidth(n.to_double())])
          None => ()
        }
        match unwrap_bracket(vs) {
          Some(raw) if !raw.has_prefix("#") && !raw.has_prefix("rgb") =>
            match parse_css_length_px(strip_hint(raw, "length")) {
              Some(w) => return Some([SetInsetRingWidth(w)])
              None => ()
            }
          _ => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetInsetRingColor(c)])
          Some(Current(a)) => Some([SetInsetRingCurrent(a)])
          Some(Theme(name, a)) => Some([SetInsetRingTheme(name, a)])
          Some(CssVar(var_name, a)) =>
            Some([
              SetCssProp(
                "--tw-inset-ring-color",
                css_var_color_expr(var_name, a),
              ),
            ])
          None => None
        }
      } else if u.has_prefix("inset-shadow-") {
        let vs = slice_after(u, "inset-shadow-")
        let (base, alpha_opt) = match vs.split_once("/") {
          Some((b, m)) => (b.to_owned(), parse_alpha_modifier(m.to_owned()))
          None => (vs, None)
        }
        match @tokens.inset_shadow_spec(base) {
          Some(layers) => {
            let adjusted = match alpha_opt {
              Some(a) =>
                layers.map(fn(l) {
                  { ..l, color: @tokens.rgba_u32_with_alpha(l.color, a), }
                })
              None => layers.copy()
            }
            return Some([SetInsetShadow(adjusted)])
          }
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetInsetShadowColor(c)])
          Some(Theme(name, a)) =>
            Some([
              SetInsetShadowColor(
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0x0000000DU),
                  a,
                ),
              ),
            ])
          _ => None
        }
      } else if u.has_prefix("invert-") {
        parse_bare_nonneg_num(slice_after(u, "invert-")).map(fn(n) {
          [SetFilterInvert((n / 100.0).clamp(min=0.0, max=1.0))]
        })
      } else {
        None
      }
    // 'o' -> outline-*, opacity-*, origin-*, object-*
    111 =>
      if u.has_prefix("outline-offset-") {
        parse_bare_nonneg_num(slice_after(u, "outline-offset-")).map(fn(n) {
          [SetOutlineOffset(n)]
        })
      } else if u.has_prefix("outline-") {
        let vs = slice_after(u, "outline-")
        match parse_bare_nonneg_int(vs) {
          Some(n) =>
            return Some([
              SetOutlineWidth(n.to_double()),
              SetOutlineStyle(BorderLineStyle::Solid),
            ])
          None => ()
        }
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetOutlineColor(c)])
          Some(Current(a)) => Some([SetOutlineCurrent(a)])
          Some(Theme(name, a)) =>
            Some([
              SetOutlineColor(
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0x000000FFU),
                  a,
                ),
              ),
            ])
          Some(CssVar(var_name, a)) =>
            Some([SetCssProp("outline-color", css_var_color_expr(var_name, a))])
          None => None
        }
      } else if u.has_prefix("opacity-") {
        let vs = slice_after(u, "opacity-")
        match parse_bare_nonneg_num(vs) {
          Some(n) => Some([SetOpacity((n / 100.0).clamp(min=0.0, max=1.0))])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) =>
                parse_double_opt(raw.trim().to_owned()).map(fn(o) {
                  [SetOpacity(o.clamp(min=0.0, max=1.0))]
                })
              None => None
            }
        }
      } else if u.has_prefix("origin-") {
        match slice_after(u, "origin-") {
          "center" => Some([SetTransformOrigin("center")])
          "top" => Some([SetTransformOrigin("top")])
          "top-right" => Some([SetTransformOrigin("top right")])
          "right" => Some([SetTransformOrigin("right")])
          "bottom-right" => Some([SetTransformOrigin("bottom right")])
          "bottom" => Some([SetTransformOrigin("bottom")])
          "bottom-left" => Some([SetTransformOrigin("bottom left")])
          "left" => Some([SetTransformOrigin("left")])
          "top-left" => Some([SetTransformOrigin("top left")])
          other =>
            match unwrap_bracket(other) {
              Some(raw) => Some([SetTransformOrigin(raw)])
              None => None
            }
        }
      } else if u.has_prefix("object-") {
        match slice_after(u, "object-") {
          "contain" | "cover" | "fill" | "none" | "scale-down" as v =>
            Some([SetObjectFit(v)])
          "center" | "top" | "bottom" | "left" | "right" as v =>
            Some([SetObjectPosition(v)])
          "left-top" | "top-left" => Some([SetObjectPosition("left top")])
          "right-top" | "top-right" => Some([SetObjectPosition("right top")])
          "left-bottom" | "bottom-left" =>
            Some([SetObjectPosition("left bottom")])
          "right-bottom" | "bottom-right" =>
            Some([SetObjectPosition("right bottom")])
          other =>
            unwrap_bracket(other).map(fn(raw) { [SetObjectPosition(raw)] })
        }
      } else {
        None
      }
    // 's' -> shadow-*, saturate-*, sepia-*, stroke-*
    115 =>
      if u.has_prefix("shadow-") {
        let vs = slice_after(u, "shadow-")
        let (base, alpha_opt) = match vs.split_once("/") {
          Some((b, m)) => (b.to_owned(), parse_alpha_modifier(m.to_owned()))
          None => (vs, None)
        }
        match unwrap_paren_var(base) {
          Some((hint, var_name)) =>
            if hint is None || hint is Some("shadow") {
              match design.resolve_shadow(var_name) {
                Some(layers) => {
                  let adjusted = match alpha_opt {
                    Some(a) =>
                      layers.map(fn(l) {
                        { ..l, color: @tokens.rgba_u32_with_alpha(l.color, a), }
                      })
                    None => layers.copy()
                  }
                  return Some([SetShadow(adjusted)])
                }
                None => ()
              }
            }
          None => ()
        }
        match design.resolve_shadow(base) {
          Some(layers) => {
            let adjusted = match alpha_opt {
              Some(a) =>
                layers.map(fn(l) {
                  { ..l, color: @tokens.rgba_u32_with_alpha(l.color, a), }
                })
              None => layers.copy()
            }
            return Some([SetShadow(adjusted)])
          }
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
                @tokens.rgba_u32_with_alpha(
                  design.resolve_color(name).unwrap_or(0x00000040U),
                  a,
                ),
              ),
            ])
          _ => None
        }
      } else if u.has_prefix("saturate-") {
        parse_bare_nonneg_num(slice_after(u, "saturate-")).map(fn(n) {
          [SetFilterSaturate(n / 100.0)]
        })
      } else if u.has_prefix("sepia-") {
        parse_bare_nonneg_num(slice_after(u, "sepia-")).map(fn(n) {
          [SetFilterSepia((n / 100.0).clamp(min=0.0, max=1.0))]
        })
      } else if u.has_prefix("stroke-") {
        let vs = slice_after(u, "stroke-")
        if vs == "none" {
          return Some([SetStroke("none")])
        }
        match parse_bare_nonneg_num(vs) {
          Some(_) => return Some([SetStrokeWidth(vs)])
          None => ()
        }
        match unwrap_bracket(vs) {
          Some(raw) if raw.has_prefix("length:") ||
            raw.has_prefix("number:") ||
            parse_css_length_px(raw) is Some(_) =>
            return Some([
              SetStrokeWidth(strip_hint(strip_hint(raw, "length"), "number")),
            ])
          _ => ()
        }
        color_token_to_css(design, vs).map(fn(c) { [SetStroke(c)] })
      } else {
        None
      }
    // 'c' -> contrast-*, cursor-*, caret-*
    99 =>
      if u.has_prefix("contrast-") {
        parse_bare_nonneg_num(slice_after(u, "contrast-")).map(fn(n) {
          [SetFilterContrast(n / 100.0)]
        })
      } else if u.has_prefix("cursor-") {
        CursorStyleSpec::parse(slice_after(u, "cursor-")).map(fn(c) {
          [SetCursor(c)]
        })
      } else if u.has_prefix("caret-") {
        color_token_to_css(design, slice_after(u, "caret-")).map(fn(c) {
          [SetCaretColor(c)]
        })
      } else {
        None
      }
    // 'g' -> grayscale-*
    103 =>
      if u.has_prefix("grayscale-") {
        parse_bare_nonneg_num(slice_after(u, "grayscale-")).map(fn(n) {
          [SetFilterGrayscale((n / 100.0).clamp(min=0.0, max=1.0))]
        })
      } else {
        None
      }
    // 'd' -> duration-*, delay-*
    100 =>
      if u.has_prefix("duration-") {
        parse_duration_ms(slice_after(u, "duration-")).map(fn(ms) {
          [SetTransitionDuration(ms)]
        })
      } else if u.has_prefix("delay-") {
        parse_duration_ms(slice_after(u, "delay-")).map(fn(ms) {
          [SetTransitionDelay(ms)]
        })
      } else {
        None
      }
    // 'e' -> ease-*
    101 =>
      if u.has_prefix("ease-spring-") {
        design.tokens.springs
        .get(slice_after(u, "ease-spring-"))
        .map(fn(sp) { [SetTransition(250.0, 0.0, Some(sp))] })
      } else if u.has_prefix("ease-") {
        let vs = slice_after(u, "ease-")
        match @tokens.ease_timing_css(vs) {
          Some(tf) => Some([SetTransitionTiming(tf)])
          None => unwrap_bracket(vs).map(fn(raw) { [SetTransitionTiming(raw)] })
        }
      } else {
        None
      }
    // 'a' -> animate-*, accent-*
    97 =>
      if u.has_prefix("animate-") {
        let vs = slice_after(u, "animate-")
        match @tokens.animate_css(vs) {
          Some(anim) => Some([SetAnimation(anim)])
          None => unwrap_bracket(vs).map(fn(raw) { [SetAnimation(raw)] })
        }
      } else if u.has_prefix("accent-") {
        let vs = slice_after(u, "accent-")
        if vs == "auto" {
          Some([SetAccentColor("auto")])
        } else {
          color_token_to_css(design, vs).map(fn(c) { [SetAccentColor(c)] })
        }
      } else {
        None
      }
    // 'm' -> mix-blend-*
    109 =>
      if u.has_prefix("mix-blend-") {
        match slice_after(u, "mix-blend-") {
          "normal"
          | "multiply"
          | "screen"
          | "overlay"
          | "darken"
          | "lighten"
          | "color-dodge"
          | "color-burn"
          | "hard-light"
          | "soft-light"
          | "difference"
          | "exclusion"
          | "hue"
          | "saturation"
          | "color"
          | "luminosity"
          | "plus-darker"
          | "plus-lighter" as v => Some([SetMixBlendMode(v)])
          _ => None
        }
      } else {
        None
      }
    // 'w' -> will-change-*
    119 =>
      if u.has_prefix("will-change-") {
        match slice_after(u, "will-change-") {
          "auto" => Some([SetWillChange("auto")])
          "scroll" => Some([SetWillChange("scroll-position")])
          "contents" => Some([SetWillChange("contents")])
          "transform" => Some([SetWillChange("transform")])
          other => unwrap_bracket(other).map(fn(raw) { [SetWillChange(raw)] })
        }
      } else {
        None
      }
    // 'p' -> perspective-*
    112 =>
      if u.has_prefix("perspective-") {
        match slice_after(u, "perspective-") {
          "dramatic" => Some([SetTransformOp(Perspective(100.0))])
          "near" => Some([SetTransformOp(Perspective(300.0))])
          "normal" => Some([SetTransformOp(Perspective(500.0))])
          "midrange" => Some([SetTransformOp(Perspective(800.0))])
          "distant" => Some([SetTransformOp(Perspective(1200.0))])
          _ => None
        }
      } else {
        None
      }
    _ => None
  }
}
