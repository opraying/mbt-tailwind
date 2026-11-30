/// - **Overlay**: builder-values — Prefixed Tailwind v4 utility parsers (spacing, sizing, flex, grid, typography, colors, borders, radii, shadows, rings, gradients, filters, transforms, transitions).

///|
fn slice_after(s : String, prefix : String) -> String {
  s.clamped_view(start=prefix.length()).to_owned()
}

///|
fn parse_spacing_inset_transform(
  design : DesignSystemSpec,
  u : String,
  neg : Bool,
) -> Array[TwDecl]? {
  if !neg {
    if u.has_prefix("px-") {
      return parse_length_val(
        design,
        slice_after(u, "px-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingLeft(l), SetPaddingRight(l)] })
    } else if u.has_prefix("py-") {
      return parse_length_val(
        design,
        slice_after(u, "py-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingTop(l), SetPaddingBottom(l)] })
    } else if u.has_prefix("pt-") {
      return parse_length_val(
        design,
        slice_after(u, "pt-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingTop(l)] })
    } else if u.has_prefix("pr-") {
      return parse_length_val(
        design,
        slice_after(u, "pr-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingRight(l)] })
    } else if u.has_prefix("pb-") {
      return parse_length_val(
        design,
        slice_after(u, "pb-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingBottom(l)] })
    } else if u.has_prefix("pl-") {
      return parse_length_val(
        design,
        slice_after(u, "pl-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingLeft(l)] })
    } else if u.has_prefix("ps-") {
      return parse_length_val(
        design,
        slice_after(u, "ps-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingStart(l)] })
    } else if u.has_prefix("pe-") {
      return parse_length_val(
        design,
        slice_after(u, "pe-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetPaddingEnd(l)] })
    } else if u.has_prefix("p-") {
      return parse_length_val(design, slice_after(u, "p-"), false, false, false).map(fn(
          l,
        ) {
          [
            SetPaddingTop(l),
            SetPaddingRight(l),
            SetPaddingBottom(l),
            SetPaddingLeft(l),
          ]
        },
      )
    } else if u.has_prefix("gap-x-") {
      return parse_length_val(
        design,
        slice_after(u, "gap-x-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetColumnGap(l)] })
    } else if u.has_prefix("gap-y-") {
      return parse_length_val(
        design,
        slice_after(u, "gap-y-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetRowGap(l)] })
    } else if u.has_prefix("gap-") {
      return parse_length_val(
        design,
        slice_after(u, "gap-"),
        false,
        false,
        false,
      ).map(fn(l) { [SetRowGap(l), SetColumnGap(l)] })
    }
  }
  if u.has_prefix("mx-") {
    parse_length_val(design, slice_after(u, "mx-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginLeft(l), SetMarginRight(l)]
    })
  } else if u.has_prefix("my-") {
    parse_length_val(design, slice_after(u, "my-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginTop(l), SetMarginBottom(l)]
    })
  } else if u.has_prefix("mt-") {
    parse_length_val(design, slice_after(u, "mt-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginTop(l)]
    })
  } else if u.has_prefix("mr-") {
    parse_length_val(design, slice_after(u, "mr-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginRight(l)]
    })
  } else if u.has_prefix("mb-") {
    parse_length_val(design, slice_after(u, "mb-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginBottom(l)]
    })
  } else if u.has_prefix("ml-") {
    parse_length_val(design, slice_after(u, "ml-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginLeft(l)]
    })
  } else if u.has_prefix("ms-") {
    parse_length_val(design, slice_after(u, "ms-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginStart(l)]
    })
  } else if u.has_prefix("me-") {
    parse_length_val(design, slice_after(u, "me-"), neg, true, false).map(fn(
      l,
    ) {
      [SetMarginEnd(l)]
    })
  } else if u.has_prefix("m-") {
    parse_length_val(design, slice_after(u, "m-"), neg, true, false).map(fn(l) {
      [SetMarginTop(l), SetMarginRight(l), SetMarginBottom(l), SetMarginLeft(l)]
    })
  } else if u.has_prefix("space-x-") {
    parse_length_val(design, slice_after(u, "space-x-"), neg, false, false).map(fn(
        l,
      ) {
        [SetSpaceX(l)]
      },
    )
  } else if u.has_prefix("space-y-") {
    parse_length_val(design, slice_after(u, "space-y-"), neg, false, false).map(fn(
        l,
      ) {
        [SetSpaceY(l)]
      },
    )
  } else if u.has_prefix("inset-x-") {
    parse_length_val(design, slice_after(u, "inset-x-"), neg, true, true).map(fn(
      l,
    ) {
      [SetLeft(l), SetRight(l)]
    })
  } else if u.has_prefix("inset-y-") {
    parse_length_val(design, slice_after(u, "inset-y-"), neg, true, true).map(fn(
      l,
    ) {
      [SetTop(l), SetBottom(l)]
    })
  } else if u.has_prefix("inset-s-") {
    parse_length_val(design, slice_after(u, "inset-s-"), neg, true, true).map(fn(
      l,
    ) {
      [SetInsetStart(l)]
    })
  } else if u.has_prefix("inset-e-") {
    parse_length_val(design, slice_after(u, "inset-e-"), neg, true, true).map(fn(
      l,
    ) {
      [SetInsetEnd(l)]
    })
  } else if u.has_prefix("inset-") {
    parse_length_val(design, slice_after(u, "inset-"), neg, true, true).map(fn(
      l,
    ) {
      [SetTop(l), SetRight(l), SetBottom(l), SetLeft(l)]
    })
  } else if u.has_prefix("top-") {
    parse_length_val(design, slice_after(u, "top-"), neg, true, true).map(fn(
      l,
    ) {
      [SetTop(l)]
    })
  } else if u.has_prefix("right-") {
    parse_length_val(design, slice_after(u, "right-"), neg, true, true).map(fn(
      l,
    ) {
      [SetRight(l)]
    })
  } else if u.has_prefix("bottom-") {
    parse_length_val(design, slice_after(u, "bottom-"), neg, true, true).map(fn(
      l,
    ) {
      [SetBottom(l)]
    })
  } else if u.has_prefix("left-") {
    parse_length_val(design, slice_after(u, "left-"), neg, true, true).map(fn(
      l,
    ) {
      [SetLeft(l)]
    })
  } else if u.has_prefix("start-") {
    parse_length_val(design, slice_after(u, "start-"), neg, true, true).map(fn(
      l,
    ) {
      [SetInsetStart(l)]
    })
  } else if u.has_prefix("end-") {
    parse_length_val(design, slice_after(u, "end-"), neg, true, true).map(fn(
      l,
    ) {
      [SetInsetEnd(l)]
    })
  } else if u.has_prefix("z-") {
    let vs = slice_after(u, "z-")
    if vs == "auto" && !neg {
      return Some([SetZIndex(0)])
    }
    match parse_bare_nonneg_int(vs) {
      Some(n) => Some([SetZIndex(if neg { -n } else { n })])
      None =>
        match unwrap_bracket(vs) {
          Some(raw) =>
            parse_int_opt(raw.trim().to_owned()).map(fn(n) {
              [SetZIndex(if neg { -n } else { n })]
            })
          None => None
        }
    }
  } else if u.has_prefix("translate-x-") {
    match
      parse_length_val(design, slice_after(u, "translate-x-"), neg, false, true) {
      Some(CssLength::Points(p)) => Some([SetTransformOp(TranslateX(p))])
      Some(CssLength::Percent(pct)) =>
        Some([SetTransformOp(TranslateXPercent(pct))])
      _ => None
    }
  } else if u.has_prefix("translate-y-") {
    match
      parse_length_val(design, slice_after(u, "translate-y-"), neg, false, true) {
      Some(CssLength::Points(p)) => Some([SetTransformOp(TranslateY(p))])
      Some(CssLength::Percent(pct)) =>
        Some([SetTransformOp(TranslateYPercent(pct))])
      _ => None
    }
  } else if u.has_prefix("translate-z-") {
    match
      parse_length_val(
        design,
        slice_after(u, "translate-z-"),
        neg,
        false,
        false,
      ) {
      Some(CssLength::Points(p)) => Some([SetTransformOp(TranslateZ(p))])
      _ => None
    }
  } else if u.has_prefix("translate-") {
    match
      parse_length_val(design, slice_after(u, "translate-"), neg, false, true) {
      Some(CssLength::Points(p)) =>
        Some([SetTransformOp(TranslateX(p)), SetTransformOp(TranslateY(p))])
      Some(CssLength::Percent(pct)) =>
        Some([
          SetTransformOp(TranslateXPercent(pct)),
          SetTransformOp(TranslateYPercent(pct)),
        ])
      _ => None
    }
  } else if u.has_prefix("scale-x-") {
    parse_scale_factor(design, slice_after(u, "scale-x-"), neg).map(fn(s) {
      [SetTransformOp(ScaleX(s))]
    })
  } else if u.has_prefix("scale-y-") {
    parse_scale_factor(design, slice_after(u, "scale-y-"), neg).map(fn(s) {
      [SetTransformOp(ScaleY(s))]
    })
  } else if u.has_prefix("scale-") {
    parse_scale_factor(design, slice_after(u, "scale-"), neg).map(fn(s) {
      [SetTransformOp(ScaleX(s)), SetTransformOp(ScaleY(s))]
    })
  } else if u.has_prefix("rotate-") {
    parse_angle_deg(slice_after(u, "rotate-"), neg).map(fn(a) {
      [SetTransformOp(RotateDeg(a))]
    })
  } else if u.has_prefix("skew-x-") {
    parse_angle_deg(slice_after(u, "skew-x-"), neg).map(fn(a) {
      [SetTransformOp(SkewX(a))]
    })
  } else if u.has_prefix("skew-y-") {
    parse_angle_deg(slice_after(u, "skew-y-"), neg).map(fn(a) {
      [SetTransformOp(SkewY(a))]
    })
  } else if u.has_prefix("hue-rotate-") {
    parse_angle_deg(slice_after(u, "hue-rotate-"), neg).map(fn(a) {
      [SetFilterHueRotate(a)]
    })
  } else if u.has_prefix("tracking-") {
    let vs = slice_after(u, "tracking-")
    let sign = if neg { -1.0 } else { 1.0 }
    match @tokens.tracking_em(vs) {
      Some(em) => Some([SetLetterSpacing(sign * em * 16.0)])
      None =>
        match unwrap_bracket(vs) {
          Some(raw) =>
            parse_css_length_px(raw).map(fn(px) {
              [SetLetterSpacing(sign * px)]
            })
          None => None
        }
    }
  } else {
    None
  }
}

///|
fn parse_sizing_flex_grid_typo(
  design : DesignSystemSpec,
  u : String,
) -> Array[TwDecl]? {
  if u.has_prefix("min-w-") {
    parse_size_val(design, slice_after(u, "min-w-")).map(fn(l) {
      [SetMinWidth(l)]
    })
  } else if u.has_prefix("max-w-") {
    let vs = slice_after(u, "max-w-")
    if vs == "none" {
      Some([SetMaxWidth(CssLength::Auto)])
    } else {
      parse_size_val(design, vs).map(fn(l) { [SetMaxWidth(l)] })
    }
  } else if u.has_prefix("min-h-") {
    parse_size_val(design, slice_after(u, "min-h-")).map(fn(l) {
      [SetMinHeight(l)]
    })
  } else if u.has_prefix("max-h-") {
    let vs = slice_after(u, "max-h-")
    if vs == "none" {
      Some([SetMaxHeight(CssLength::Auto)])
    } else {
      parse_size_val(design, vs).map(fn(l) { [SetMaxHeight(l)] })
    }
  } else if u.has_prefix("size-") {
    let vs = slice_after(u, "size-")
    if vs == "screen" {
      return None
    }
    parse_size_val(design, vs).map(fn(sz) { [SetWidth(sz), SetHeight(sz)] })
  } else if u.has_prefix("w-") {
    parse_size_val(design, slice_after(u, "w-")).map(fn(l) { [SetWidth(l)] })
  } else if u.has_prefix("h-") {
    parse_size_val(design, slice_after(u, "h-")).map(fn(l) { [SetHeight(l)] })
  } else if u.has_prefix("aspect-") {
    let vs = slice_after(u, "aspect-")
    match @tokens.aspect_ratio_value(vs) {
      Some(r) => Some([SetAspectRatio(Some(r))])
      None =>
        match parse_fraction(vs) {
          Some(r) => Some([SetAspectRatio(Some(r))])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => {
                let clean = raw.replace(old=" ", new="")
                match parse_fraction(clean) {
                  Some(r) => Some([SetAspectRatio(Some(r))])
                  None =>
                    match parse_double_opt(clean) {
                      Some(r) if r > 0.0 => Some([SetAspectRatio(Some(r))])
                      _ => None
                    }
                }
              }
              None => None
            }
        }
    }
  } else if u.has_prefix("basis-") {
    parse_size_val(design, slice_after(u, "basis-")).map(fn(l) {
      [SetFlexBasis(l)]
    })
  } else if u.has_prefix("flex-") {
    let vs = slice_after(u, "flex-")
    match parse_bare_nonneg_num(vs) {
      Some(n) =>
        Some([
          SetFlexGrow(n),
          SetFlexShrink(1.0),
          SetFlexBasis(CssLength::Points(0.0)),
        ])
      None =>
        match unwrap_bracket(vs) {
          Some(raw) =>
            parse_double_opt(raw.trim().to_owned()).map(fn(n) {
              [
                SetFlexGrow(n),
                SetFlexShrink(1.0),
                SetFlexBasis(CssLength::Points(0.0)),
              ]
            })
          None => None
        }
    }
  } else if u.has_prefix("grow-") {
    parse_bare_nonneg_num(slice_after(u, "grow-")).map(fn(n) {
      [SetFlexGrow(n)]
    })
  } else if u.has_prefix("shrink-") {
    parse_bare_nonneg_num(slice_after(u, "shrink-")).map(fn(n) {
      [SetFlexShrink(n)]
    })
  } else if u.has_prefix("grid-cols-") {
    let vs = slice_after(u, "grid-cols-")
    match parse_bare_nonneg_int(vs) {
      Some(n) if n > 0 => Some([SetGridCols(Some(n))])
      _ =>
        match unwrap_bracket(vs) {
          Some(raw) =>
            parse_grid_track_list(raw).map(fn(ts) { [SetGridColTracks(ts)] })
          None => None
        }
    }
  } else if u.has_prefix("grid-rows-") {
    let vs = slice_after(u, "grid-rows-")
    match parse_bare_nonneg_int(vs) {
      Some(n) if n > 0 => Some([SetGridRows(Some(n))])
      _ =>
        match unwrap_bracket(vs) {
          Some(raw) =>
            parse_grid_track_list(raw).map(fn(ts) { [SetGridRowTracks(ts)] })
          None => None
        }
    }
  } else if u.has_prefix("col-span-") {
    match parse_bare_nonneg_int(slice_after(u, "col-span-")) {
      Some(n) if n > 0 => Some([SetColSpan(Some(n))])
      _ => None
    }
  } else if u.has_prefix("row-span-") {
    match parse_bare_nonneg_int(slice_after(u, "row-span-")) {
      Some(n) if n > 0 => Some([SetRowSpan(Some(n))])
      _ => None
    }
  } else if u.has_prefix("col-start-") {
    match parse_bare_nonneg_int(slice_after(u, "col-start-")) {
      Some(n) if n > 0 => Some([SetGridColStart(Some(n))])
      _ => None
    }
  } else if u.has_prefix("row-start-") {
    match parse_bare_nonneg_int(slice_after(u, "row-start-")) {
      Some(n) if n > 0 => Some([SetGridRowStart(Some(n))])
      _ => None
    }
  } else if u.has_prefix("col-end-") {
    match parse_bare_nonneg_int(slice_after(u, "col-end-")) {
      Some(n) if n > 0 => Some([SetGridColEnd(Some(n))])
      _ => None
    }
  } else if u.has_prefix("row-end-") {
    match parse_bare_nonneg_int(slice_after(u, "row-end-")) {
      Some(n) if n > 0 => Some([SetGridRowEnd(Some(n))])
      _ => None
    }
  } else if u.has_prefix("divide-x-") {
    parse_bare_nonneg_int(slice_after(u, "divide-x-")).map(fn(w) {
      [SetDivideX(w.to_double())]
    })
  } else if u.has_prefix("divide-y-") {
    parse_bare_nonneg_int(slice_after(u, "divide-y-")).map(fn(w) {
      [SetDivideY(w.to_double())]
    })
  } else if u.has_prefix("divide-") {
    match parse_color_token(design, slice_after(u, "divide-")) {
      Some(Static(c)) => Some([SetDivideColor(c)])
      Some(Theme(name, a)) =>
        Some([
          SetDivideColor(
            @tokens.rgba_u32_with_alpha(
              design.resolve_color(name).unwrap_or(0x000000FFU),
              a,
            ),
          ),
        ])
      _ => None
    }
  } else if u.has_prefix("font-") {
    let vs = slice_after(u, "font-")
    match @tokens.font_weight_value(vs) {
      Some(w) => return Some([SetFontWeight(w)])
      None => ()
    }
    match design.resolve_font(vs) {
      Some(f) => return Some([SetFontFamily(Some(f))])
      None => ()
    }
    match unwrap_paren_var(vs) {
      Some((hint, var_name)) =>
        if hint is Some("family-name") || hint is None {
          match design.resolve_font(var_name) {
            Some(f) => return Some([SetFontFamily(Some(f))])
            None => ()
          }
        }
      None => ()
    }
    match unwrap_bracket(vs) {
      Some(raw) =>
        if raw.has_prefix("family-name:") {
          Some([SetFontFamily(Some(strip_hint(raw, "family-name")))])
        } else {
          match parse_bare_nonneg_int(raw) {
            Some(w) => Some([SetFontWeight(w)])
            None => Some([SetFontFamily(Some(raw))])
          }
        }
      None => None
    }
  } else if u.has_prefix("text-") {
    parse_text_utility(design, slice_after(u, "text-"))
  } else if u.has_prefix("leading-") {
    parse_line_height_decl(design, slice_after(u, "leading-")).map(fn(d) { [d] })
  } else if u.has_prefix("line-clamp-") {
    parse_bare_nonneg_int(slice_after(u, "line-clamp-")).map(fn(n) {
      [SetNumberOfLines(n)]
    })
  } else {
    None
  }
}
