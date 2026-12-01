/// - **Overlay**: builder-values — Tailwind CSS v4.3.2 utilities (`text-shadow`, `mask-*`, `drop-shadow`, `backdrop-*`, `bg-*`, 3D transforms, `scroll-*`/`snap-*`, `columns-*`, `list-*`, `table-*`, `sr-only`, `content-*`, gradients).

///|
fn parse_gradient_interp(mod_s : String) -> String? {
  match mod_s {
    "srgb" => Some("in srgb")
    "hsl" => Some("in hsl")
    "oklab" => Some("in oklab")
    "oklch" => Some("in oklch")
    "longer" => Some("in oklch longer hue")
    "shorter" => Some("in oklch shorter hue")
    "increasing" => Some("in oklch increasing hue")
    "decreasing" => Some("in oklch decreasing hue")
    _ => None
  }
}

///|
fn parse_gradient_v4(u : String, neg : Bool) -> Array[TwDecl]? {
  // Split optional interpolation modifier outside brackets
  let (base, interp_opt) = if u.contains("/") {
    let idx = match u.rev_find("/") {
      Some(i) => i
      None => -1
    }
    let b_close = match u.rev_find("]") {
      Some(i) => i
      None => -1
    }
    if idx > b_close {
      let left = u.clamped_view(end=idx).to_owned()
      let right = u.clamped_view(start=idx + 1).to_owned()
      match parse_gradient_interp(right) {
        Some(interp) => (left, Some(interp))
        None => return None
      }
    } else {
      (u, None)
    }
  } else {
    (u, None)
  }
  if base.has_prefix("bg-linear-to-") || base.has_prefix("bg-gradient-to-") {
    if neg {
      return None
    }
    let dir = if base.has_prefix("bg-linear-to-") {
      slice_after(base, "bg-linear-to-")
    } else {
      slice_after(base, "bg-gradient-to-")
    }
    let deg = match dir {
      "t" => 0.0
      "tr" => 45.0
      "r" => 90.0
      "br" => 135.0
      "b" => 180.0
      "bl" => 225.0
      "l" => 270.0
      "tl" => 315.0
      _ => return None
    }
    let kind = match interp_opt {
      Some(interp) => GradientKindSpec::LinearIn(deg, interp)
      None => GradientKindSpec::Linear(deg)
    }
    return Some([SetGradientKind(Some(kind))])
  }
  if base.has_prefix("bg-linear-") {
    return parse_angle_deg(slice_after(base, "bg-linear-"), neg).map(fn(d) {
      let kind = match interp_opt {
        Some(interp) => GradientKindSpec::LinearIn(d, interp)
        None => GradientKindSpec::Linear(d)
      }
      [SetGradientKind(Some(kind))]
    })
  }
  if base == "bg-radial" && !neg {
    let kind = match interp_opt {
      Some(interp) => GradientKindSpec::RadialCustom(interp)
      None => GradientKindSpec::Radial
    }
    return Some([SetGradientKind(Some(kind))])
  }
  if base.has_prefix("bg-radial-") && !neg {
    let vs = slice_after(base, "bg-radial-")
    match unwrap_bracket(vs) {
      Some(raw) => {
        let prelude = match interp_opt {
          Some(interp) => "\{raw} \{interp}"
          None => raw
        }
        return Some([
          SetGradientKind(Some(GradientKindSpec::RadialCustom(prelude))),
        ])
      }
      None => return None
    }
  }
  if base == "bg-conic" && !neg {
    let kind = match interp_opt {
      Some(interp) => GradientKindSpec::ConicFrom(0.0, interp)
      None => GradientKindSpec::Conic
    }
    return Some([SetGradientKind(Some(kind))])
  }
  if base.has_prefix("bg-conic-") {
    return parse_angle_deg(slice_after(base, "bg-conic-"), neg).map(fn(d) {
      let interp = interp_opt.unwrap_or("")
      [SetGradientKind(Some(GradientKindSpec::ConicFrom(d, interp)))]
    })
  }
  None
}

///|
fn parse_text_shadow_utility(
  design : DesignSystemSpec,
  vs : String,
) -> Array[TwDecl]? {
  match vs {
    "2xs" =>
      return Some([
        SetTextShadow(
          "0px 1px 0px var(--tw-text-shadow-color, rgb(0 0 0 / 0.15))",
        ),
      ])
    "xs" =>
      return Some([
        SetTextShadow(
          "0px 1px 1px var(--tw-text-shadow-color, rgb(0 0 0 / 0.2))",
        ),
      ])
    "sm" =>
      return Some([
        SetTextShadow(
          "0px 1px 0px var(--tw-text-shadow-color, rgb(0 0 0 / 0.075)), 0px 1px 1px var(--tw-text-shadow-color, rgb(0 0 0 / 0.075)), 0px 2px 2px var(--tw-text-shadow-color, rgb(0 0 0 / 0.075))",
        ),
      ])
    "md" =>
      return Some([
        SetTextShadow(
          "0px 1px 1px var(--tw-text-shadow-color, rgb(0 0 0 / 0.1)), 0px 1px 2px var(--tw-text-shadow-color, rgb(0 0 0 / 0.1)), 0px 2px 4px var(--tw-text-shadow-color, rgb(0 0 0 / 0.1))",
        ),
      ])
    "lg" =>
      return Some([
        SetTextShadow(
          "0px 1px 2px var(--tw-text-shadow-color, rgb(0 0 0 / 0.1)), 0px 3px 2px var(--tw-text-shadow-color, rgb(0 0 0 / 0.1)), 0px 4px 8px var(--tw-text-shadow-color, rgb(0 0 0 / 0.1))",
        ),
      ])
    "none" => return Some([SetTextShadow("none")])
    _ => ()
  }
  match unwrap_bracket(vs) {
    Some(raw) =>
      if raw.has_prefix("color:") {
        return Some([SetTextShadowColor(slice_after(raw, "color:"))])
      } else if @tokens.parse_css_color(raw) is Some(c) {
        return Some([SetTextShadowColor(@tokens.rgba_u32_to_css(c))])
      } else {
        return Some([SetTextShadow(raw)])
      }
    None => ()
  }
  color_token_to_css(design, vs).map(fn(c) { [SetTextShadowColor(c)] })
}

///|
fn parse_drop_shadow_utility(
  design : DesignSystemSpec,
  vs : String,
) -> Array[TwDecl]? {
  match vs {
    "xs" =>
      return Some([
        SetDropShadow(
          "0 1px 1px var(--tw-drop-shadow-color, rgb(0 0 0 / 0.05))",
        ),
      ])
    "sm" =>
      return Some([
        SetDropShadow(
          "0 1px 2px var(--tw-drop-shadow-color, rgb(0 0 0 / 0.15))",
        ),
      ])
    "md" =>
      return Some([
        SetDropShadow(
          "0 3px 3px var(--tw-drop-shadow-color, rgb(0 0 0 / 0.12))",
        ),
      ])
    "lg" =>
      return Some([
        SetDropShadow(
          "0 4px 4px var(--tw-drop-shadow-color, rgb(0 0 0 / 0.15))",
        ),
      ])
    "xl" =>
      return Some([
        SetDropShadow("0 9px 7px var(--tw-drop-shadow-color, rgb(0 0 0 / 0.1))"),
      ])
    "2xl" =>
      return Some([
        SetDropShadow(
          "0 25px 25px var(--tw-drop-shadow-color, rgb(0 0 0 / 0.15))",
        ),
      ])
    "none" => return Some([SetDropShadow("none")])
    _ => ()
  }
  match unwrap_bracket(vs) {
    Some(raw) =>
      if raw.has_prefix("color:") {
        return Some([SetDropShadowColor(slice_after(raw, "color:"))])
      } else if @tokens.parse_css_color(raw) is Some(c) {
        return Some([SetDropShadowColor(@tokens.rgba_u32_to_css(c))])
      } else {
        return Some([SetDropShadow(raw)])
      }
    None => ()
  }
  color_token_to_css(design, vs).map(fn(c) { [SetDropShadowColor(c)] })
}

///|
fn parse_scroll_spacing(
  design : DesignSystemSpec,
  u : String,
  neg : Bool,
) -> Array[TwDecl]? {
  let prefixes : Array[(String, String)] = [
    ("scroll-mx-", "scroll-margin-inline"),
    ("scroll-my-", "scroll-margin-block"),
    ("scroll-mt-", "scroll-margin-top"),
    ("scroll-mr-", "scroll-margin-right"),
    ("scroll-mb-", "scroll-margin-bottom"),
    ("scroll-ml-", "scroll-margin-left"),
    ("scroll-ms-", "scroll-margin-inline-start"),
    ("scroll-me-", "scroll-margin-inline-end"),
    ("scroll-m-", "scroll-margin"),
    ("scroll-px-", "scroll-padding-inline"),
    ("scroll-py-", "scroll-padding-block"),
    ("scroll-pt-", "scroll-padding-top"),
    ("scroll-pr-", "scroll-padding-right"),
    ("scroll-pb-", "scroll-padding-bottom"),
    ("scroll-pl-", "scroll-padding-left"),
    ("scroll-ps-", "scroll-padding-inline-start"),
    ("scroll-pe-", "scroll-padding-inline-end"),
    ("scroll-p-", "scroll-padding"),
  ]
  for pair in prefixes {
    let (pre, prop) = pair
    if u.has_prefix(pre) {
      if neg && pre.has_prefix("scroll-p") {
        return None
      }
      return parse_length_val(design, slice_after(u, pre), neg, false, false).map(fn(
          l,
        ) {
          [SetCssProp(prop, l.to_css())]
        },
      )
    }
  }
  None
}

///|
fn parse_v4_utilities(
  design : DesignSystemSpec,
  u : String,
  neg : Bool,
) -> Array[TwDecl]? {
  // Gradients with interpolation modifiers, radial arbitrary, conic angles
  if u.has_prefix("bg-linear") ||
    u.has_prefix("bg-gradient-") ||
    u.has_prefix("bg-radial") ||
    u.has_prefix("bg-conic") {
    match parse_gradient_v4(u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // 3D transforms (support negative)
  if u.has_prefix("rotate-x-") {
    return parse_angle_deg(slice_after(u, "rotate-x-"), neg).map(fn(d) {
      [SetTransformOp(TransformOp::RotateX(d))]
    })
  }
  if u.has_prefix("rotate-y-") {
    return parse_angle_deg(slice_after(u, "rotate-y-"), neg).map(fn(d) {
      [SetTransformOp(TransformOp::RotateY(d))]
    })
  }
  if u.has_prefix("rotate-z-") {
    return parse_angle_deg(slice_after(u, "rotate-z-"), neg).map(fn(d) {
      [SetTransformOp(TransformOp::RotateZ(d))]
    })
  }
  if u.has_prefix("scale-z-") {
    return parse_scale_factor(design, slice_after(u, "scale-z-"), neg).map(fn(
      s,
    ) {
      [SetTransformOp(TransformOp::ScaleZ(s))]
    })
  }
  // Scroll margin/padding (scroll-m* supports negative)
  if u.has_prefix("scroll-m") || u.has_prefix("scroll-p") {
    match parse_scroll_spacing(design, u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // Mask (mask-linear supports negative angles)
  if u.has_prefix("mask-") {
    match parse_mask_utility(u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // Backdrop composable filter chain (backdrop-hue-rotate supports negative)
  if u.has_prefix("backdrop-") {
    match parse_backdrop_v4(u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  if neg {
    return None
  }
  // Text shadow & drop shadow
  if u.has_prefix("text-shadow-") {
    return parse_text_shadow_utility(design, slice_after(u, "text-shadow-"))
  }
  if u.has_prefix("drop-shadow-") {
    return parse_drop_shadow_utility(design, slice_after(u, "drop-shadow-"))
  }
  // Background extras
  if u.has_prefix("bg-") {
    match parse_bg_extras(u) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // Perspective origin
  if u.has_prefix("perspective-origin-") {
    let vs = slice_after(u, "perspective-origin-")
    let val = match vs {
      "center" => Some("center")
      "top" => Some("top")
      "top-right" => Some("top right")
      "right" => Some("right")
      "bottom-right" => Some("bottom right")
      "bottom" => Some("bottom")
      "bottom-left" => Some("bottom left")
      "left" => Some("left")
      "top-left" => Some("top left")
      _ => unwrap_bracket(vs)
    }
    return val.map(fn(v) { [SetCssProp("perspective-origin", v)] })
  }
  // Font stretch
  if u.has_prefix("font-stretch-") {
    let vs = slice_after(u, "font-stretch-")
    let val = match vs {
      "ultra-condensed"
      | "extra-condensed"
      | "condensed"
      | "semi-condensed"
      | "normal"
      | "semi-expanded"
      | "expanded"
      | "extra-expanded"
      | "ultra-expanded" => Some(vs)
      _ => if vs.has_suffix("%") { Some(vs) } else { unwrap_bracket(vs) }
    }
    return val.map(fn(v) { [SetCssProp("font-stretch", v)] })
  }
  // Columns
  if u.has_prefix("columns-") {
    let vs = slice_after(u, "columns-")
    let val = match vs {
      "auto" => Some("auto")
      "3xs" => Some("16rem")
      "2xs" => Some("18rem")
      "xs" => Some("20rem")
      "sm" => Some("24rem")
      "md" => Some("28rem")
      "lg" => Some("32rem")
      "xl" => Some("36rem")
      "2xl" => Some("42rem")
      "3xl" => Some("48rem")
      "4xl" => Some("56rem")
      "5xl" => Some("64rem")
      "6xl" => Some("72rem")
      "7xl" => Some("80rem")
      _ =>
        match parse_bare_nonneg_int(vs) {
          Some(n) if n > 0 => Some(n.to_string())
          _ => unwrap_bracket(vs)
        }
    }
    return val.map(fn(v) { [SetCssProp("columns", v)] })
  }
  // Break before / after / inside
  if u.has_prefix("break-before-") {
    let vs = slice_after(u, "break-before-")
    match vs {
      "auto"
      | "avoid"
      | "all"
      | "avoid-page"
      | "page"
      | "left"
      | "right"
      | "column" => return Some([SetCssProp("break-before", vs)])
      _ => return None
    }
  }
  if u.has_prefix("break-after-") {
    let vs = slice_after(u, "break-after-")
    match vs {
      "auto"
      | "avoid"
      | "all"
      | "avoid-page"
      | "page"
      | "left"
      | "right"
      | "column" => return Some([SetCssProp("break-after", vs)])
      _ => return None
    }
  }
  if u.has_prefix("break-inside-") {
    let vs = slice_after(u, "break-inside-")
    match vs {
      "auto" | "avoid" | "avoid-page" | "avoid-column" =>
        return Some([SetCssProp("break-inside", vs)])
      _ => return None
    }
  }
  // Border spacing
  if u.has_prefix("border-spacing-x-") {
    return parse_length_val(
      design,
      slice_after(u, "border-spacing-x-"),
      false,
      false,
      false,
    ).map(fn(l) {
      let lv = l.to_css()
      [
        SetCssProp("--tw-border-spacing-x", lv),
        SetCssProp(
          "border-spacing", "var(--tw-border-spacing-x, 0) var(--tw-border-spacing-y, 0)",
        ),
      ]
    })
  }
  if u.has_prefix("border-spacing-y-") {
    return parse_length_val(
      design,
      slice_after(u, "border-spacing-y-"),
      false,
      false,
      false,
    ).map(fn(l) {
      let lv = l.to_css()
      [
        SetCssProp("--tw-border-spacing-y", lv),
        SetCssProp(
          "border-spacing", "var(--tw-border-spacing-x, 0) var(--tw-border-spacing-y, 0)",
        ),
      ]
    })
  }
  if u.has_prefix("border-spacing-") {
    return parse_length_val(
      design,
      slice_after(u, "border-spacing-"),
      false,
      false,
      false,
    ).map(fn(l) {
      let lv = l.to_css()
      [SetCssProp("border-spacing", "\{lv} \{lv}")]
    })
  }
  // Content
  if u.has_prefix("content-") {
    let vs = slice_after(u, "content-")
    if vs == "none" {
      return Some([SetCssProp("content", "none")])
    }
    return unwrap_bracket(vs).map(fn(raw) { [SetCssProp("content", raw)] })
  }
  // List arbitrary
  if u.has_prefix("list-") {
    match u {
      "list-none" => return Some([SetCssProp("list-style-type", "none")])
      "list-disc" => return Some([SetCssProp("list-style-type", "disc")])
      "list-decimal" => return Some([SetCssProp("list-style-type", "decimal")])
      "list-inside" =>
        return Some([SetCssProp("list-style-position", "inside")])
      "list-outside" =>
        return Some([SetCssProp("list-style-position", "outside")])
      _ =>
        return unwrap_bracket(slice_after(u, "list-")).map(fn(raw) {
          [SetCssProp("list-style-type", raw)]
        })
    }
  }
  // Keywords: field-sizing, scheme, 3d, snap, scroll, touch, overscroll, float, clear, table, caption, sr-only, hyphens, forced-color-adjust
  match u {
    "field-sizing-content" => Some([SetCssProp("field-sizing", "content")])
    "field-sizing-fixed" => Some([SetCssProp("field-sizing", "fixed")])
    "scheme-normal" => Some([SetCssProp("color-scheme", "normal")])
    "scheme-light" => Some([SetCssProp("color-scheme", "light")])
    "scheme-dark" => Some([SetCssProp("color-scheme", "dark")])
    "scheme-light-dark" => Some([SetCssProp("color-scheme", "light dark")])
    "scheme-only-light" => Some([SetCssProp("color-scheme", "only light")])
    "scheme-only-dark" => Some([SetCssProp("color-scheme", "only dark")])
    "backface-visible" => Some([SetCssProp("backface-visibility", "visible")])
    "backface-hidden" => Some([SetCssProp("backface-visibility", "hidden")])
    "transform-3d" => Some([SetCssProp("transform-style", "preserve-3d")])
    "transform-flat" => Some([SetCssProp("transform-style", "flat")])
    "snap-none" => Some([SetCssProp("scroll-snap-type", "none")])
    "snap-x" =>
      Some([
        SetCssProp(
          "scroll-snap-type", "x var(--tw-scroll-snap-strictness, proximity)",
        ),
      ])
    "snap-y" =>
      Some([
        SetCssProp(
          "scroll-snap-type", "y var(--tw-scroll-snap-strictness, proximity)",
        ),
      ])
    "snap-both" =>
      Some([
        SetCssProp(
          "scroll-snap-type", "both var(--tw-scroll-snap-strictness, proximity)",
        ),
      ])
    "snap-mandatory" =>
      Some([SetCssProp("--tw-scroll-snap-strictness", "mandatory")])
    "snap-proximity" =>
      Some([SetCssProp("--tw-scroll-snap-strictness", "proximity")])
    "snap-start" => Some([SetCssProp("scroll-snap-align", "start")])
    "snap-end" => Some([SetCssProp("scroll-snap-align", "end")])
    "snap-center" => Some([SetCssProp("scroll-snap-align", "center")])
    "snap-align-none" => Some([SetCssProp("scroll-snap-align", "none")])
    "snap-normal" => Some([SetCssProp("scroll-snap-stop", "normal")])
    "snap-always" => Some([SetCssProp("scroll-snap-stop", "always")])
    "scroll-auto" => Some([SetCssProp("scroll-behavior", "auto")])
    "scroll-smooth" => Some([SetCssProp("scroll-behavior", "smooth")])
    "touch-auto" => Some([SetCssProp("touch-action", "auto")])
    "touch-none" => Some([SetCssProp("touch-action", "none")])
    "touch-pan-x" => Some([SetCssProp("touch-action", "pan-x")])
    "touch-pan-left" => Some([SetCssProp("touch-action", "pan-left")])
    "touch-pan-right" => Some([SetCssProp("touch-action", "pan-right")])
    "touch-pan-y" => Some([SetCssProp("touch-action", "pan-y")])
    "touch-pan-up" => Some([SetCssProp("touch-action", "pan-up")])
    "touch-pan-down" => Some([SetCssProp("touch-action", "pan-down")])
    "touch-pinch-zoom" => Some([SetCssProp("touch-action", "pinch-zoom")])
    "touch-manipulation" => Some([SetCssProp("touch-action", "manipulation")])
    "overscroll-auto" => Some([SetCssProp("overscroll-behavior", "auto")])
    "overscroll-contain" => Some([SetCssProp("overscroll-behavior", "contain")])
    "overscroll-none" => Some([SetCssProp("overscroll-behavior", "none")])
    "overscroll-x-auto" => Some([SetCssProp("overscroll-behavior-x", "auto")])
    "overscroll-x-contain" =>
      Some([SetCssProp("overscroll-behavior-x", "contain")])
    "overscroll-x-none" => Some([SetCssProp("overscroll-behavior-x", "none")])
    "overscroll-y-auto" => Some([SetCssProp("overscroll-behavior-y", "auto")])
    "overscroll-y-contain" =>
      Some([SetCssProp("overscroll-behavior-y", "contain")])
    "overscroll-y-none" => Some([SetCssProp("overscroll-behavior-y", "none")])
    "float-start" => Some([SetCssProp("float", "inline-start")])
    "float-end" => Some([SetCssProp("float", "inline-end")])
    "float-right" => Some([SetCssProp("float", "right")])
    "float-left" => Some([SetCssProp("float", "left")])
    "float-none" => Some([SetCssProp("float", "none")])
    "clear-start" => Some([SetCssProp("clear", "inline-start")])
    "clear-end" => Some([SetCssProp("clear", "inline-end")])
    "clear-left" => Some([SetCssProp("clear", "left")])
    "clear-right" => Some([SetCssProp("clear", "right")])
    "clear-both" => Some([SetCssProp("clear", "both")])
    "clear-none" => Some([SetCssProp("clear", "none")])
    "border-collapse" => Some([SetCssProp("border-collapse", "collapse")])
    "border-separate" => Some([SetCssProp("border-collapse", "separate")])
    "table-auto" => Some([SetCssProp("table-layout", "auto")])
    "table-fixed" => Some([SetCssProp("table-layout", "fixed")])
    "caption-top" => Some([SetCssProp("caption-side", "top")])
    "caption-bottom" => Some([SetCssProp("caption-side", "bottom")])
    "sr-only" =>
      Some([
        SetPosition(Position::Absolute),
        SetWidth(CssLength::Points(1.0)),
        SetHeight(CssLength::Points(1.0)),
        SetPaddingTop(CssLength::Points(0.0)),
        SetPaddingRight(CssLength::Points(0.0)),
        SetPaddingBottom(CssLength::Points(0.0)),
        SetPaddingLeft(CssLength::Points(0.0)),
        SetMarginTop(CssLength::Points(-1.0)),
        SetMarginRight(CssLength::Points(-1.0)),
        SetMarginBottom(CssLength::Points(-1.0)),
        SetMarginLeft(CssLength::Points(-1.0)),
        SetOverflow(OverflowMode::Hidden),
        SetCssProp("clip-path", "inset(50%)"),
        SetWhiteSpace(WhiteSpace::Nowrap),
        SetBorderWidth(BorderSideMask::All, 0.0),
      ])
    "not-sr-only" =>
      Some([
        SetPosition(Position::Static),
        SetWidth(CssLength::Auto),
        SetHeight(CssLength::Auto),
        SetPaddingTop(CssLength::Points(0.0)),
        SetPaddingRight(CssLength::Points(0.0)),
        SetPaddingBottom(CssLength::Points(0.0)),
        SetPaddingLeft(CssLength::Points(0.0)),
        SetMarginTop(CssLength::Points(0.0)),
        SetMarginRight(CssLength::Points(0.0)),
        SetMarginBottom(CssLength::Points(0.0)),
        SetMarginLeft(CssLength::Points(0.0)),
        SetOverflow(OverflowMode::Visible),
        SetCssProp("clip-path", "none"),
        SetWhiteSpace(WhiteSpace::Normal),
      ])
    "hyphens-none" => Some([SetCssProp("hyphens", "none")])
    "hyphens-manual" => Some([SetCssProp("hyphens", "manual")])
    "hyphens-auto" => Some([SetCssProp("hyphens", "auto")])
    "forced-color-adjust-auto" =>
      Some([SetCssProp("forced-color-adjust", "auto")])
    "forced-color-adjust-none" =>
      Some([SetCssProp("forced-color-adjust", "none")])
    _ => None
  }
}
