/// - **Overlay**: builder-values — Visual, border, shadow, ring, gradient, filter, cursor, and transition utility parsers.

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
fn parse_visual_effects_utility(
  design : DesignSystemSpec,
  u : String,
) -> Array[TwDecl]? {
  if u.has_prefix("bg-linear-") {
    parse_angle_deg(slice_after(u, "bg-linear-"), false).map(fn(d) {
      [SetGradientKind(Some(GradientKindSpec::Linear(d)))]
    })
  } else if u.has_prefix("bg-") {
    match parse_color_token(design, slice_after(u, "bg-")) {
      Some(Static(c)) => Some([SetBgColor(c)])
      Some(Current(a)) => Some([SetBgCurrent(a)])
      Some(Theme(name, a)) => Some([SetBgTheme(name, a)])
      None => None
    }
  } else if u.has_prefix("from-") {
    let vs = slice_after(u, "from-")
    match parse_stop_pct(vs) {
      Some(p) => return Some([SetGradientFrom(0x00000000U, Some(p))])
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
  } else if u.has_prefix("via-") {
    let vs = slice_after(u, "via-")
    match parse_stop_pct(vs) {
      Some(p) => return Some([SetGradientVia(0x00000000U, Some(p))])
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
  } else if u.has_prefix("to-") {
    let vs = slice_after(u, "to-")
    match parse_stop_pct(vs) {
      Some(p) => return Some([SetGradientTo(0x00000000U, Some(p))])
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
  } else if u.has_prefix("rounded-tl-") {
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
  } else if u.has_prefix("rounded-") {
    parse_radius_px(design, slice_after(u, "rounded-")).map(fn(r) {
      [SetCornerRadius(All, r)]
    })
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
  } else if u.has_prefix("outline-offset-") {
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
      None => None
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
    match parse_color_token(design, vs) {
      Some(Static(c)) => Some([SetRingColor(c)])
      Some(Current(a)) => Some([SetRingCurrent(a)])
      Some(Theme(name, a)) => Some([SetRingTheme(name, a)])
      None => None
    }
  } else if u.has_prefix("shadow-") {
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
  } else if u.has_prefix("contrast-") {
    parse_bare_nonneg_num(slice_after(u, "contrast-")).map(fn(n) {
      [SetFilterContrast(n / 100.0)]
    })
  } else if u.has_prefix("saturate-") {
    parse_bare_nonneg_num(slice_after(u, "saturate-")).map(fn(n) {
      [SetFilterSaturate(n / 100.0)]
    })
  } else if u.has_prefix("grayscale-") {
    parse_bare_nonneg_num(slice_after(u, "grayscale-")).map(fn(n) {
      [SetFilterGrayscale((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  } else if u.has_prefix("sepia-") {
    parse_bare_nonneg_num(slice_after(u, "sepia-")).map(fn(n) {
      [SetFilterSepia((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  } else if u.has_prefix("invert-") {
    parse_bare_nonneg_num(slice_after(u, "invert-")).map(fn(n) {
      [SetFilterInvert((n / 100.0).clamp(min=0.0, max=1.0))]
    })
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
  } else if u.has_prefix("cursor-") {
    CursorStyleSpec::parse(slice_after(u, "cursor-")).map(fn(c) {
      [SetCursor(c)]
    })
  } else if u.has_prefix("duration-") {
    parse_bare_nonneg_num(slice_after(u, "duration-")).map(fn(ms) {
      [SetTransition(ms, 0.0, None)]
    })
  } else if u.has_prefix("delay-") {
    parse_bare_nonneg_num(slice_after(u, "delay-")).map(fn(ms) {
      [SetTransition(150.0, ms, None)]
    })
  } else if u.has_prefix("ease-spring-") {
    design.tokens.springs
    .get(slice_after(u, "ease-spring-"))
    .map(fn(sp) { [SetTransition(250.0, 0.0, Some(sp))] })
  } else if u.has_prefix("perspective-") {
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
}
