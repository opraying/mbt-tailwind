/// - **Overlay**: builder-values — Tailwind CSS v4.3.2 mask, backdrop filter chain, and background utility parsers.

///|
fn parse_mask_utility(u : String, neg : Bool) -> Array[TwDecl]? {
  if u == "mask-none" && !neg {
    return Some([SetMaskImage("none")])
  }
  if u.has_prefix("mask-linear-") {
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
    if !neg && vs.has_prefix("from-") {
      return Some([
        SetCssProp("--tw-mask-linear-from-position", slice_after(vs, "from-")),
      ])
    }
    if !neg && vs.has_prefix("to-") {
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
  if u.has_prefix("mask-radial-") {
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
    if vs.has_prefix("at-") {
      let pos = slice_after(vs, "at-").replace_all(old="-", new=" ")
      return Some([
        SetMaskImage(
          "radial-gradient(at \{pos}, var(--tw-mask-radial-from-color, black), var(--tw-mask-radial-to-color, transparent))",
        ),
      ])
    }
    if vs.has_prefix("from-") {
      return Some([
        SetCssProp("--tw-mask-radial-from-position", slice_after(vs, "from-")),
      ])
    }
    if vs.has_prefix("to-") {
      return Some([
        SetCssProp("--tw-mask-radial-to-position", slice_after(vs, "to-")),
      ])
    }
    return None
  }
  match u {
    "mask-auto" => return Some([SetCssProp("mask-size", "auto")])
    "mask-cover" => return Some([SetCssProp("mask-size", "cover")])
    "mask-contain" => return Some([SetCssProp("mask-size", "contain")])
    "mask-center" => return Some([SetCssProp("mask-position", "center")])
    "mask-top" => return Some([SetCssProp("mask-position", "top")])
    "mask-bottom" => return Some([SetCssProp("mask-position", "bottom")])
    "mask-left" => return Some([SetCssProp("mask-position", "left")])
    "mask-right" => return Some([SetCssProp("mask-position", "right")])
    "mask-top-left" => return Some([SetCssProp("mask-position", "top left")])
    "mask-top-right" => return Some([SetCssProp("mask-position", "top right")])
    "mask-bottom-left" =>
      return Some([SetCssProp("mask-position", "bottom left")])
    "mask-bottom-right" =>
      return Some([SetCssProp("mask-position", "bottom right")])
    "mask-repeat" => return Some([SetCssProp("mask-repeat", "repeat")])
    "mask-no-repeat" => return Some([SetCssProp("mask-repeat", "no-repeat")])
    "mask-repeat-x" => return Some([SetCssProp("mask-repeat", "repeat-x")])
    "mask-repeat-y" => return Some([SetCssProp("mask-repeat", "repeat-y")])
    "mask-repeat-round" => return Some([SetCssProp("mask-repeat", "round")])
    "mask-repeat-space" => return Some([SetCssProp("mask-repeat", "space")])
    "mask-clip-border" => return Some([SetCssProp("mask-clip", "border-box")])
    "mask-clip-padding" => return Some([SetCssProp("mask-clip", "padding-box")])
    "mask-clip-content" => return Some([SetCssProp("mask-clip", "content-box")])
    "mask-clip-fill" => return Some([SetCssProp("mask-clip", "fill-box")])
    "mask-clip-stroke" => return Some([SetCssProp("mask-clip", "stroke-box")])
    "mask-clip-view" => return Some([SetCssProp("mask-clip", "view-box")])
    "mask-no-clip" => return Some([SetCssProp("mask-clip", "no-clip")])
    "mask-origin-border" =>
      return Some([SetCssProp("mask-origin", "border-box")])
    "mask-origin-padding" =>
      return Some([SetCssProp("mask-origin", "padding-box")])
    "mask-origin-content" =>
      return Some([SetCssProp("mask-origin", "content-box")])
    "mask-origin-fill" => return Some([SetCssProp("mask-origin", "fill-box")])
    "mask-origin-stroke" =>
      return Some([SetCssProp("mask-origin", "stroke-box")])
    "mask-origin-view" => return Some([SetCssProp("mask-origin", "view-box")])
    "mask-add" | "mask-composite-add" =>
      return Some([SetCssProp("mask-composite", "add")])
    "mask-subtract" | "mask-composite-subtract" =>
      return Some([SetCssProp("mask-composite", "subtract")])
    "mask-intersect" | "mask-composite-intersect" =>
      return Some([SetCssProp("mask-composite", "intersect")])
    "mask-exclude" | "mask-composite-exclude" =>
      return Some([SetCssProp("mask-composite", "exclude")])
    "mask-alpha" => return Some([SetCssProp("mask-mode", "alpha")])
    "mask-luminance" => return Some([SetCssProp("mask-mode", "luminance")])
    "mask-match" | "mask-match-source" =>
      return Some([SetCssProp("mask-mode", "match-source")])
    "mask-circle" =>
      return Some([SetCssProp("--tw-mask-radial-shape", "circle")])
    "mask-ellipse" =>
      return Some([SetCssProp("--tw-mask-radial-shape", "ellipse")])
    _ => ()
  }
  if u.has_prefix("mask-size-") {
    return unwrap_bracket(slice_after(u, "mask-size-")).map(fn(raw) {
      [SetCssProp("mask-size", raw)]
    })
  }
  if u.has_prefix("mask-position-") {
    return unwrap_bracket(slice_after(u, "mask-position-")).map(fn(raw) {
      [SetCssProp("mask-position", raw)]
    })
  }
  if u.has_prefix("mask-") {
    return unwrap_bracket(slice_after(u, "mask-")).map(fn(raw) {
      [SetMaskImage(raw)]
    })
  }
  None
}

///|
fn parse_backdrop_v4(u : String, neg : Bool) -> Array[TwDecl]? {
  if u.has_prefix("backdrop-hue-rotate-") {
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
  if u.has_prefix("backdrop-brightness-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-brightness-")).map(fn(
      n,
    ) {
      [SetBackdropBrightness(n / 100.0)]
    })
  }
  if u.has_prefix("backdrop-contrast-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-contrast-")).map(fn(
      n,
    ) {
      [SetBackdropContrast(n / 100.0)]
    })
  }
  if u.has_prefix("backdrop-grayscale-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-grayscale-")).map(fn(
      n,
    ) {
      [SetBackdropGrayscale((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  if u.has_prefix("backdrop-invert-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-invert-")).map(fn(n) {
      [SetBackdropInvert((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  if u.has_prefix("backdrop-opacity-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-opacity-")).map(fn(
      n,
    ) {
      [SetBackdropOpacity((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  if u.has_prefix("backdrop-saturate-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-saturate-")).map(fn(
      n,
    ) {
      [SetBackdropSaturate(n / 100.0)]
    })
  }
  if u.has_prefix("backdrop-sepia-") {
    return parse_bare_nonneg_num(slice_after(u, "backdrop-sepia-")).map(fn(n) {
      [SetBackdropSepia((n / 100.0).clamp(min=0.0, max=1.0))]
    })
  }
  None
}

///|
fn parse_bg_extras(u : String) -> Array[TwDecl]? {
  match u {
    "bg-auto" => Some([SetCssProp("background-size", "auto")])
    "bg-cover" => Some([SetCssProp("background-size", "cover")])
    "bg-contain" => Some([SetCssProp("background-size", "contain")])
    "bg-center" => Some([SetCssProp("background-position", "center")])
    "bg-top" => Some([SetCssProp("background-position", "top")])
    "bg-bottom" => Some([SetCssProp("background-position", "bottom")])
    "bg-left" => Some([SetCssProp("background-position", "left")])
    "bg-right" => Some([SetCssProp("background-position", "right")])
    "bg-left-top" | "bg-top-left" =>
      Some([SetCssProp("background-position", "left top")])
    "bg-left-bottom" | "bg-bottom-left" =>
      Some([SetCssProp("background-position", "left bottom")])
    "bg-right-top" | "bg-top-right" =>
      Some([SetCssProp("background-position", "right top")])
    "bg-right-bottom" | "bg-bottom-right" =>
      Some([SetCssProp("background-position", "right bottom")])
    "bg-repeat" => Some([SetCssProp("background-repeat", "repeat")])
    "bg-no-repeat" => Some([SetCssProp("background-repeat", "no-repeat")])
    "bg-repeat-x" => Some([SetCssProp("background-repeat", "repeat-x")])
    "bg-repeat-y" => Some([SetCssProp("background-repeat", "repeat-y")])
    "bg-repeat-round" => Some([SetCssProp("background-repeat", "round")])
    "bg-repeat-space" => Some([SetCssProp("background-repeat", "space")])
    "bg-fixed" => Some([SetCssProp("background-attachment", "fixed")])
    "bg-local" => Some([SetCssProp("background-attachment", "local")])
    "bg-scroll" => Some([SetCssProp("background-attachment", "scroll")])
    "bg-clip-border" => Some([SetCssProp("background-clip", "border-box")])
    "bg-clip-padding" => Some([SetCssProp("background-clip", "padding-box")])
    "bg-clip-content" => Some([SetCssProp("background-clip", "content-box")])
    "bg-clip-text" => Some([SetCssProp("background-clip", "text")])
    "bg-origin-border" => Some([SetCssProp("background-origin", "border-box")])
    "bg-origin-padding" =>
      Some([SetCssProp("background-origin", "padding-box")])
    "bg-origin-content" =>
      Some([SetCssProp("background-origin", "content-box")])
    _ =>
      if u.has_prefix("bg-blend-") {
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
      } else if u.has_prefix("bg-size-") {
        unwrap_bracket(slice_after(u, "bg-size-")).map(fn(raw) {
          [SetCssProp("background-size", raw)]
        })
      } else if u.has_prefix("bg-position-") {
        unwrap_bracket(slice_after(u, "bg-position-")).map(fn(raw) {
          [SetCssProp("background-position", raw)]
        })
      } else {
        None
      }
  }
}
