/// - **Overlay**: builder-values — Tailwind CSS v4.3.2 utilities (`text-shadow`, `mask-*`, `drop-shadow`, `backdrop-*`, `bg-*`, 3D transforms, `scroll-*`/`snap-*`, `columns-*`, `list-*`, `table-*`, `sr-only`, `content-*`, gradients).

///|
fn parse_gradient_interp(mod_s : StringView) -> String? {
  match mod_s.to_owned() {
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
      let right = u.clamped_view(start=idx + 1)
      match parse_gradient_interp(right) {
        Some(interp) => (u.clamped_view(end=idx).to_owned(), Some(interp))
        None => return None
      }
    } else {
      (u, None)
    }
  } else {
    (u, None)
  }
  if starts_with(base, "bg-linear-to-") || starts_with(base, "bg-gradient-to-") {
    if neg {
      return None
    }
    let dir = if starts_with(base, "bg-linear-to-") {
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
  if starts_with(base, "bg-linear-") {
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
  if starts_with(base, "bg-radial-") && !neg {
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
  if starts_with(base, "bg-conic-") {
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
      if starts_with(raw, "color:") {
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
      if starts_with(raw, "color:") {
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
let scroll_spacing_prefixes : ReadOnlyArray[(String, String)] = [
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

///|
fn parse_scroll_spacing(
  design : DesignSystemSpec,
  u : String,
  neg : Bool,
) -> Array[TwDecl]? {
  for pair in scroll_spacing_prefixes {
    let (pre, prop) = pair
    if u.has_prefix(pre) {
      if neg && starts_with(pre, "scroll-p") {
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
let v4_css_prop_table : ReadOnlyArray[(String, String, String)] = [
  ("backface-hidden", "backface-visibility", "hidden"),
  ("backface-visible", "backface-visibility", "visible"),
  ("border-collapse", "border-collapse", "collapse"),
  ("border-separate", "border-collapse", "separate"),
  ("break-after-all", "break-after", "all"),
  ("break-after-auto", "break-after", "auto"),
  ("break-after-avoid", "break-after", "avoid"),
  ("break-after-avoid-page", "break-after", "avoid-page"),
  ("break-after-column", "break-after", "column"),
  ("break-after-left", "break-after", "left"),
  ("break-after-page", "break-after", "page"),
  ("break-after-right", "break-after", "right"),
  ("break-before-all", "break-before", "all"),
  ("break-before-auto", "break-before", "auto"),
  ("break-before-avoid", "break-before", "avoid"),
  ("break-before-avoid-page", "break-before", "avoid-page"),
  ("break-before-column", "break-before", "column"),
  ("break-before-left", "break-before", "left"),
  ("break-before-page", "break-before", "page"),
  ("break-before-right", "break-before", "right"),
  ("break-inside-auto", "break-inside", "auto"),
  ("break-inside-avoid", "break-inside", "avoid"),
  ("break-inside-avoid-column", "break-inside", "avoid-column"),
  ("break-inside-avoid-page", "break-inside", "avoid-page"),
  ("caption-bottom", "caption-side", "bottom"),
  ("caption-top", "caption-side", "top"),
  ("clear-both", "clear", "both"),
  ("clear-end", "clear", "inline-end"),
  ("clear-left", "clear", "left"),
  ("clear-none", "clear", "none"),
  ("clear-right", "clear", "right"),
  ("clear-start", "clear", "inline-start"),
  ("field-sizing-content", "field-sizing", "content"),
  ("field-sizing-fixed", "field-sizing", "fixed"),
  ("float-end", "float", "inline-end"),
  ("float-left", "float", "left"),
  ("float-none", "float", "none"),
  ("float-right", "float", "right"),
  ("float-start", "float", "inline-start"),
  ("forced-color-adjust-auto", "forced-color-adjust", "auto"),
  ("forced-color-adjust-none", "forced-color-adjust", "none"),
  ("hyphens-auto", "hyphens", "auto"),
  ("hyphens-manual", "hyphens", "manual"),
  ("hyphens-none", "hyphens", "none"),
  ("list-decimal", "list-style-type", "decimal"),
  ("list-disc", "list-style-type", "disc"),
  ("list-inside", "list-style-position", "inside"),
  ("list-none", "list-style-type", "none"),
  ("list-outside", "list-style-position", "outside"),
  ("overscroll-auto", "overscroll-behavior", "auto"),
  ("overscroll-contain", "overscroll-behavior", "contain"),
  ("overscroll-none", "overscroll-behavior", "none"),
  ("overscroll-x-auto", "overscroll-behavior-x", "auto"),
  ("overscroll-x-contain", "overscroll-behavior-x", "contain"),
  ("overscroll-x-none", "overscroll-behavior-x", "none"),
  ("overscroll-y-auto", "overscroll-behavior-y", "auto"),
  ("overscroll-y-contain", "overscroll-behavior-y", "contain"),
  ("overscroll-y-none", "overscroll-behavior-y", "none"),
  ("scheme-dark", "color-scheme", "dark"),
  ("scheme-light", "color-scheme", "light"),
  ("scheme-light-dark", "color-scheme", "light dark"),
  ("scheme-normal", "color-scheme", "normal"),
  ("scheme-only-dark", "color-scheme", "only dark"),
  ("scheme-only-light", "color-scheme", "only light"),
  ("scroll-auto", "scroll-behavior", "auto"),
  ("scroll-smooth", "scroll-behavior", "smooth"),
  ("snap-align-none", "scroll-snap-align", "none"),
  ("snap-always", "scroll-snap-stop", "always"),
  (
    "snap-both", "scroll-snap-type", "both var(--tw-scroll-snap-strictness, proximity)",
  ),
  ("snap-center", "scroll-snap-align", "center"),
  ("snap-end", "scroll-snap-align", "end"),
  ("snap-mandatory", "--tw-scroll-snap-strictness", "mandatory"),
  ("snap-none", "scroll-snap-type", "none"),
  ("snap-normal", "scroll-snap-stop", "normal"),
  ("snap-proximity", "--tw-scroll-snap-strictness", "proximity"),
  ("snap-start", "scroll-snap-align", "start"),
  (
    "snap-x", "scroll-snap-type", "x var(--tw-scroll-snap-strictness, proximity)",
  ),
  (
    "snap-y", "scroll-snap-type", "y var(--tw-scroll-snap-strictness, proximity)",
  ),
  ("table-auto", "table-layout", "auto"),
  ("table-fixed", "table-layout", "fixed"),
  ("touch-auto", "touch-action", "auto"),
  ("touch-manipulation", "touch-action", "manipulation"),
  ("touch-none", "touch-action", "none"),
  ("touch-pan-down", "touch-action", "pan-down"),
  ("touch-pan-left", "touch-action", "pan-left"),
  ("touch-pan-right", "touch-action", "pan-right"),
  ("touch-pan-up", "touch-action", "pan-up"),
  ("touch-pan-x", "touch-action", "pan-x"),
  ("touch-pan-y", "touch-action", "pan-y"),
  ("touch-pinch-zoom", "touch-action", "pinch-zoom"),
  ("transform-3d", "transform-style", "preserve-3d"),
  ("transform-flat", "transform-style", "flat"),
]

///|
let font_stretch_table : ReadOnlyArray[String] = [
  "condensed", "expanded", "extra-condensed", "extra-expanded", "normal", "semi-condensed",
  "semi-expanded", "ultra-condensed", "ultra-expanded",
]

///|
let columns_keyword_table : ReadOnlyArray[(String, String)] = [
  ("2xl", "42rem"),
  ("2xs", "18rem"),
  ("3xl", "48rem"),
  ("3xs", "16rem"),
  ("4xl", "56rem"),
  ("5xl", "64rem"),
  ("6xl", "72rem"),
  ("7xl", "80rem"),
  ("auto", "auto"),
  ("lg", "32rem"),
  ("md", "28rem"),
  ("sm", "24rem"),
  ("xl", "36rem"),
  ("xs", "20rem"),
]

///|
fn parse_v4_utilities(
  design : DesignSystemSpec,
  u : String,
  neg : Bool,
) -> Array[TwDecl]? {
  // Gradients with interpolation modifiers, radial arbitrary, conic angles
  if starts_with(u, "bg-linear") ||
    starts_with(u, "bg-gradient-") ||
    starts_with(u, "bg-radial") ||
    starts_with(u, "bg-conic") {
    match parse_gradient_v4(u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // 3D transforms (support negative)
  if strip_prefix_str(u, "rotate-x-") is Some(vs) {
    return match parse_angle_deg(vs, neg) {
      Some(d) => Some([SetTransformOp(TransformOp::RotateX(d))])
      None => None
    }
  }
  if strip_prefix_str(u, "rotate-y-") is Some(vs) {
    return match parse_angle_deg(vs, neg) {
      Some(d) => Some([SetTransformOp(TransformOp::RotateY(d))])
      None => None
    }
  }
  if strip_prefix_str(u, "rotate-z-") is Some(vs) {
    return match parse_angle_deg(vs, neg) {
      Some(d) => Some([SetTransformOp(TransformOp::RotateZ(d))])
      None => None
    }
  }
  if strip_prefix_str(u, "scale-z-") is Some(vs) {
    return match parse_scale_factor(design, vs, neg) {
      Some(s) => Some([SetTransformOp(TransformOp::ScaleZ(s))])
      None => None
    }
  }
  // Scroll margin/padding (scroll-m* supports negative)
  if starts_with(u, "scroll-m") || starts_with(u, "scroll-p") {
    match parse_scroll_spacing(design, u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // Mask (mask-linear supports negative angles)
  if starts_with(u, "mask-") {
    match parse_mask_utility(u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // Backdrop composable filter chain (backdrop-hue-rotate supports negative)
  if starts_with(u, "backdrop-") {
    match parse_backdrop_v4(u, neg) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  if neg {
    return None
  }
  // Keywords: field-sizing, scheme, 3d, snap, scroll, touch, overscroll, float, clear, table, caption, break-*, list-*, hyphens, forced-color-adjust
  match bsearch_sv_kv2(v4_css_prop_table, u) {
    Some((prop, val)) => return Some([SetCssProp(prop, val)])
    None => ()
  }
  // Text shadow & drop shadow
  if strip_prefix_str(u, "text-shadow-") is Some(vs) {
    return parse_text_shadow_utility(design, vs)
  }
  if strip_prefix_str(u, "drop-shadow-") is Some(vs) {
    return parse_drop_shadow_utility(design, vs)
  }
  // Background extras
  if starts_with(u, "bg-") {
    match parse_bg_extras(u) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  // Perspective origin
  if strip_prefix_str(u, "perspective-origin-") is Some(vs) {
    let val = match bsearch_sv_kv(origin_keyword_table, vs) {
      Some(v) => Some(v)
      None => unwrap_bracket(vs)
    }
    return match val {
      Some(v) => Some([SetCssProp("perspective-origin", v)])
      None => None
    }
  }
  // Font stretch
  if strip_prefix_str(u, "font-stretch-") is Some(vs) {
    let val = if bsearch_sv_set(font_stretch_table, vs) || ends_with(vs, "%") {
      Some(vs)
    } else {
      unwrap_bracket(vs)
    }
    return match val {
      Some(v) => Some([SetCssProp("font-stretch", v)])
      None => None
    }
  }
  // Columns
  if strip_prefix_str(u, "columns-") is Some(vs) {
    let val = match bsearch_sv_kv(columns_keyword_table, vs) {
      Some(v) => Some(v)
      None =>
        match parse_bare_nonneg_int(vs) {
          Some(n) if n > 0 => Some(n.to_string())
          _ => unwrap_bracket(vs)
        }
    }
    return match val {
      Some(v) => Some([SetCssProp("columns", v)])
      None => None
    }
  }
  // Border spacing
  if starts_with(u, "border-spacing-") {
    let (axis, vs) = if strip_prefix_str(u, "border-spacing-x-") is Some(r) {
      (1, r)
    } else if strip_prefix_str(u, "border-spacing-y-") is Some(r) {
      (2, r)
    } else {
      (0, slice_after(u, "border-spacing-"))
    }
    return match parse_length_val(design, vs, false, false, false) {
      Some(l) => {
        let lv = l.to_css()
        if axis == 0 {
          Some([SetCssProp("border-spacing", "\{lv} \{lv}")])
        } else {
          let var_name = if axis == 1 {
            "--tw-border-spacing-x"
          } else {
            "--tw-border-spacing-y"
          }
          Some([
            SetCssProp(var_name, lv),
            SetCssProp(
              "border-spacing", "var(--tw-border-spacing-x, 0) var(--tw-border-spacing-y, 0)",
            ),
          ])
        }
      }
      None => None
    }
  }
  // Content
  if strip_prefix_str(u, "content-") is Some(vs) {
    if vs == "none" {
      return Some([SetCssProp("content", "none")])
    }
    return match unwrap_bracket(vs) {
      Some(raw) => Some([SetCssProp("content", raw)])
      None => None
    }
  }
  // List arbitrary (exact list-* keywords are already handled by v4_css_prop_table)
  if strip_prefix_str(u, "list-") is Some(vs) {
    return match unwrap_bracket(vs) {
      Some(raw) => Some([SetCssProp("list-style-type", raw)])
      None => None
    }
  }
  match u {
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
    _ => None
  }
}
