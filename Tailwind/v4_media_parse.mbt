/// - **Overlay**: builder-values — Tailwind CSS v4.3.2 mask, backdrop filter chain, and background utility parsers.

///|
let mask_css_prop_table : ReadOnlyArray[(String, String, String)] = [
  ("mask-add", "mask-composite", "add"),
  ("mask-alpha", "mask-mode", "alpha"),
  ("mask-auto", "mask-size", "auto"),
  ("mask-bottom", "mask-position", "bottom"),
  ("mask-bottom-left", "mask-position", "bottom left"),
  ("mask-bottom-right", "mask-position", "bottom right"),
  ("mask-center", "mask-position", "center"),
  ("mask-circle", "--tw-mask-radial-shape", "circle"),
  ("mask-clip-border", "mask-clip", "border-box"),
  ("mask-clip-content", "mask-clip", "content-box"),
  ("mask-clip-fill", "mask-clip", "fill-box"),
  ("mask-clip-padding", "mask-clip", "padding-box"),
  ("mask-clip-stroke", "mask-clip", "stroke-box"),
  ("mask-clip-view", "mask-clip", "view-box"),
  ("mask-composite-add", "mask-composite", "add"),
  ("mask-composite-exclude", "mask-composite", "exclude"),
  ("mask-composite-intersect", "mask-composite", "intersect"),
  ("mask-composite-subtract", "mask-composite", "subtract"),
  ("mask-contain", "mask-size", "contain"),
  ("mask-cover", "mask-size", "cover"),
  ("mask-ellipse", "--tw-mask-radial-shape", "ellipse"),
  ("mask-exclude", "mask-composite", "exclude"),
  ("mask-intersect", "mask-composite", "intersect"),
  ("mask-left", "mask-position", "left"),
  ("mask-luminance", "mask-mode", "luminance"),
  ("mask-match", "mask-mode", "match-source"),
  ("mask-match-source", "mask-mode", "match-source"),
  ("mask-no-clip", "mask-clip", "no-clip"),
  ("mask-no-repeat", "mask-repeat", "no-repeat"),
  ("mask-origin-border", "mask-origin", "border-box"),
  ("mask-origin-content", "mask-origin", "content-box"),
  ("mask-origin-fill", "mask-origin", "fill-box"),
  ("mask-origin-padding", "mask-origin", "padding-box"),
  ("mask-origin-stroke", "mask-origin", "stroke-box"),
  ("mask-origin-view", "mask-origin", "view-box"),
  ("mask-repeat", "mask-repeat", "repeat"),
  ("mask-repeat-round", "mask-repeat", "round"),
  ("mask-repeat-space", "mask-repeat", "space"),
  ("mask-repeat-x", "mask-repeat", "repeat-x"),
  ("mask-repeat-y", "mask-repeat", "repeat-y"),
  ("mask-right", "mask-position", "right"),
  ("mask-subtract", "mask-composite", "subtract"),
  ("mask-top", "mask-position", "top"),
  ("mask-top-left", "mask-position", "top left"),
  ("mask-top-right", "mask-position", "top right"),
]

///|
fn parse_mask_utility(u : String, neg : Bool) -> Array[TwDecl]? {
  if u == "mask-none" && !neg {
    return Some([SetMaskImage("none")])
  }
  if starts_with(u, "mask-linear-") {
    let vs = slice_after(u, "mask-linear-")
    match parse_angle_deg(vs, neg) {
      Some(d) =>
        return Some([
          SetMaskImage(
            "linear-gradient(\{d}deg, var(--tw-mask-linear-from-color, black) var(--tw-mask-linear-from-position, 0%), var(--tw-mask-linear-to-color, transparent) var(--tw-mask-linear-to-position, 100%))",
          ),
        ])
      None => ()
    }
    if !neg && starts_with(vs, "from-") {
      return Some([
        SetCssProp("--tw-mask-linear-from-position", slice_after(vs, "from-")),
      ])
    }
    if !neg && starts_with(vs, "to-") {
      return Some([
        SetCssProp("--tw-mask-linear-to-position", slice_after(vs, "to-")),
      ])
    }
    return None
  }
  if neg {
    return None
  }
  if u == "mask-radial" {
    return Some([
      SetMaskImage(
        "radial-gradient(var(--tw-mask-radial-from-color, black) var(--tw-mask-radial-from-position, 0%), var(--tw-mask-radial-to-color, transparent) var(--tw-mask-radial-to-position, 100%))",
      ),
    ])
  }
  if starts_with(u, "mask-radial-") {
    let vs = slice_after(u, "mask-radial-")
    match unwrap_bracket(vs) {
      Some(raw) =>
        return Some([
          SetMaskImage(
            "radial-gradient(\{raw}, var(--tw-mask-radial-from-color, black), var(--tw-mask-radial-to-color, transparent))",
          ),
        ])
      None => ()
    }
    if starts_with(vs, "at-") {
      let pos = slice_after(vs, "at-").replace_all(old="-", new=" ")
      return Some([
        SetMaskImage(
          "radial-gradient(at \{pos}, var(--tw-mask-radial-from-color, black), var(--tw-mask-radial-to-color, transparent))",
        ),
      ])
    }
    if starts_with(vs, "from-") {
      return Some([
        SetCssProp("--tw-mask-radial-from-position", slice_after(vs, "from-")),
      ])
    }
    if starts_with(vs, "to-") {
      return Some([
        SetCssProp("--tw-mask-radial-to-position", slice_after(vs, "to-")),
      ])
    }
    return None
  }
  match bsearch_sv_kv2(mask_css_prop_table, u) {
    Some((prop, val)) => return Some([SetCssProp(prop, val)])
    None => ()
  }
  if starts_with(u, "mask-size-") {
    return unwrap_bracket(slice_after(u, "mask-size-")).map(fn(raw) {
      [SetCssProp("mask-size", raw)]
    })
  }
  if starts_with(u, "mask-position-") {
    return unwrap_bracket(slice_after(u, "mask-position-")).map(fn(raw) {
      [SetCssProp("mask-position", raw)]
    })
  }
  if starts_with(u, "mask-") {
    return unwrap_bracket(slice_after(u, "mask-")).map(fn(raw) {
      [SetMaskImage(raw)]
    })
  }
  None
}

///|
fn parse_backdrop_v4(u : String, neg : Bool) -> Array[TwDecl]? {
  if starts_with(u, "backdrop-hue-rotate-") {
    return parse_angle_deg(slice_after(u, "backdrop-hue-rotate-"), neg).map(fn(
      d,
    ) {
      [SetBackdropHueRotate(d)]
    })
  }
  if neg {
    return None
  }
  match u {
    "backdrop-grayscale" => return Some([SetBackdropGrayscale(1.0)])
    "backdrop-invert" => return Some([SetBackdropInvert(1.0)])
    "backdrop-sepia" => return Some([SetBackdropSepia(1.0)])
    _ => ()
  }
  if starts_with(u, "backdrop-brightness-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-brightness-")).map(fn(
      n,
    ) {
      [SetBackdropBrightness(n / 100.0)]
    })
  }
  if starts_with(u, "backdrop-contrast-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-contrast-")).map(fn(
      n,
    ) {
      [SetBackdropContrast(n / 100.0)]
    })
  }
  if starts_with(u, "backdrop-grayscale-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-grayscale-")).map(fn(
      n,
    ) {
      [SetBackdropGrayscale((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  if starts_with(u, "backdrop-invert-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-invert-")).map(fn(n) {
      [SetBackdropInvert((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  if starts_with(u, "backdrop-opacity-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-opacity-")).map(fn(
      n,
    ) {
      [SetBackdropOpacity((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  if starts_with(u, "backdrop-saturate-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-saturate-")).map(fn(
      n,
    ) {
      [SetBackdropSaturate(n / 100.0)]
    })
  }
  if starts_with(u, "backdrop-sepia-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-sepia-")).map(fn(n) {
      [SetBackdropSepia((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  None
}

///|
let bg_extra_prop_table : ReadOnlyArray[(String, String, String)] = [
  ("bg-auto", "background-size", "auto"),
  ("bg-bottom", "background-position", "bottom"),
  ("bg-bottom-left", "background-position", "left bottom"),
  ("bg-bottom-right", "background-position", "right bottom"),
  ("bg-center", "background-position", "center"),
  ("bg-clip-border", "background-clip", "border-box"),
  ("bg-clip-content", "background-clip", "content-box"),
  ("bg-clip-padding", "background-clip", "padding-box"),
  ("bg-clip-text", "background-clip", "text"),
  ("bg-contain", "background-size", "contain"),
  ("bg-cover", "background-size", "cover"),
  ("bg-fixed", "background-attachment", "fixed"),
  ("bg-left", "background-position", "left"),
  ("bg-left-bottom", "background-position", "left bottom"),
  ("bg-left-top", "background-position", "left top"),
  ("bg-local", "background-attachment", "local"),
  ("bg-no-repeat", "background-repeat", "no-repeat"),
  ("bg-origin-border", "background-origin", "border-box"),
  ("bg-origin-content", "background-origin", "content-box"),
  ("bg-origin-padding", "background-origin", "padding-box"),
  ("bg-repeat", "background-repeat", "repeat"),
  ("bg-repeat-round", "background-repeat", "round"),
  ("bg-repeat-space", "background-repeat", "space"),
  ("bg-repeat-x", "background-repeat", "repeat-x"),
  ("bg-repeat-y", "background-repeat", "repeat-y"),
  ("bg-right", "background-position", "right"),
  ("bg-right-bottom", "background-position", "right bottom"),
  ("bg-right-top", "background-position", "right top"),
  ("bg-scroll", "background-attachment", "scroll"),
  ("bg-top", "background-position", "top"),
  ("bg-top-left", "background-position", "left top"),
  ("bg-top-right", "background-position", "right top"),
]

///|
fn parse_bg_extras(u : String) -> Array[TwDecl]? {
  match bsearch_sv_kv2(bg_extra_prop_table, u) {
    Some((prop, val)) => return Some([SetCssProp(prop, val)])
    None => ()
  }
  if starts_with(u, "bg-blend-") {
    let mode = slice_after(u, "bg-blend-")
    match mode {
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
      | "luminosity" => Some([SetCssProp("background-blend-mode", mode)])
      _ => None
    }
  } else if starts_with(u, "bg-size-") {
    unwrap_bracket(slice_after(u, "bg-size-")).map(fn(raw) {
      [SetCssProp("background-size", raw)]
    })
  } else if starts_with(u, "bg-position-") {
    unwrap_bracket(slice_after(u, "bg-position-")).map(fn(raw) {
      [SetCssProp("background-position", raw)]
    })
  } else {
    None
  }
}
