/// - **Overlay**: builder-values — Prefixed Tailwind v4 sizing, flex, grid, alignment, decoration, and typography parsers.

///|
fn parse_grid_auto_track(vs : String) -> String? {
  match vs {
    "auto" => Some("auto")
    "min" => Some("min-content")
    "max" => Some("max-content")
    "fr" => Some("minmax(0, 1fr)")
    _ => unwrap_bracket(vs)
  }
}

///|
fn parse_decoration_utility(
  design : DesignSystemSpec,
  vs : String,
) -> Array[TwDecl]? {
  match vs {
    "solid" | "double" | "dotted" | "dashed" | "wavy" =>
      return Some([SetTextDecorationStyle(vs)])
    "auto" | "from-font" => return Some([SetTextDecorationThickness(vs)])
    _ => ()
  }
  match parse_bare_nonneg_int(vs) {
    Some(n) => return Some([SetTextDecorationThickness("\{n}px")])
    None => ()
  }
  match unwrap_bracket(vs) {
    Some(raw) =>
      if raw.has_prefix("length:") {
        return Some([SetTextDecorationThickness(strip_hint(raw, "length"))])
      } else if !raw.has_prefix("#") &&
        !raw.has_prefix("rgb") &&
        !raw.has_prefix("hsl") &&
        !raw.has_prefix("oklch") &&
        !raw.has_prefix("color:") &&
        parse_css_length_px(raw) is Some(_) {
        return Some([SetTextDecorationThickness(raw)])
      }
    None => ()
  }
  match parse_color_token(design, vs) {
    Some(Static(c)) => Some([SetTextDecorationColor(c)])
    Some(Current(a)) => Some([SetTextDecorationColorCurrent(a)])
    Some(Theme(name, a)) => Some([SetTextDecorationColorTheme(name, a)])
    Some(CssVar(var_name, a)) =>
      Some([
        SetCssProp("text-decoration-color", css_var_color_expr(var_name, a)),
      ])
    None => None
  }
}

///|
fn parse_sizing_flex_grid_typo(
  design : DesignSystemSpec,
  u : String,
) -> Array[TwDecl]? {
  if u.length() < 2 {
    return None
  }
  match u.unsafe_get(0) {
    // 'm' -> min-w, max-w, min-h, max-h
    109 =>
      if u.has_prefix("min-w-") {
        parse_size_val(design, slice_after(u, "min-w-")).map(fn(l) {
          [SetMinWidth(l)]
        })
      } else if u.has_prefix("max-w-") {
        let vs = slice_after(u, "max-w-")
        if vs == "none" {
          Some([SetMaxWidth(CssLength::None_)])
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
          Some([SetMaxHeight(CssLength::None_)])
        } else {
          parse_size_val(design, vs).map(fn(l) { [SetMaxHeight(l)] })
        }
      } else {
        None
      }
    // 's' -> size-*, shrink-*
    115 =>
      if u.has_prefix("size-") {
        let vs = slice_after(u, "size-")
        if vs == "screen" {
          return None
        }
        parse_size_val(design, vs).map(fn(sz) { [SetWidth(sz), SetHeight(sz)] })
      } else if u.has_prefix("shrink-") {
        parse_bare_nonneg_num(slice_after(u, "shrink-")).map(fn(n) {
          [SetFlexShrink(n)]
        })
      } else {
        None
      }
    // 'w' -> w-*
    119 =>
      if u.has_prefix("w-") {
        parse_size_val(design, slice_after(u, "w-")).map(fn(l) { [SetWidth(l)] })
      } else {
        None
      }
    // 'h' -> h-*
    104 =>
      if u.has_prefix("h-") {
        parse_size_val(design, slice_after(u, "h-")).map(fn(l) {
          [SetHeight(l)]
        })
      } else {
        None
      }
    // 'a' -> aspect-*, align-*, auto-cols-*, auto-rows-*
    97 =>
      if u.has_prefix("aspect-") {
        let vs = slice_after(u, "aspect-")
        if vs == "video" {
          return Some([SetAspectRatioFraction(16, 9)])
        }
        match @tokens.aspect_ratio_value(vs) {
          Some(r) => Some([SetAspectRatio(Some(r))])
          None =>
            match vs.split_once("/") {
              Some((a_s, b_s)) =>
                match
                  (
                    parse_bare_nonneg_int(a_s.to_owned()),
                    parse_bare_nonneg_int(b_s.to_owned()),
                  ) {
                  (Some(a), Some(b)) if a > 0 && b > 0 =>
                    Some([SetAspectRatioFraction(a, b)])
                  _ => None
                }
              None =>
                match unwrap_bracket(vs) {
                  Some(raw) => {
                    let clean = raw.replace(old=" ", new="")
                    match clean.split_once("/") {
                      Some((a_s, b_s)) =>
                        match
                          (
                            parse_bare_nonneg_int(a_s.to_owned()),
                            parse_bare_nonneg_int(b_s.to_owned()),
                          ) {
                          (Some(a), Some(b)) if a > 0 && b > 0 =>
                            Some([SetAspectRatioFraction(a, b)])
                          _ => None
                        }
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
      } else if u.has_prefix("align-") {
        let vs = slice_after(u, "align-")
        match vs {
          "baseline"
          | "top"
          | "middle"
          | "bottom"
          | "text-top"
          | "text-bottom"
          | "sub"
          | "super" => Some([SetVerticalAlign(vs)])
          _ => unwrap_bracket(vs).map(fn(raw) { [SetVerticalAlign(raw)] })
        }
      } else if u.has_prefix("auto-cols-") {
        parse_grid_auto_track(slice_after(u, "auto-cols-")).map(fn(v) {
          [SetGridAutoCols(v)]
        })
      } else if u.has_prefix("auto-rows-") {
        parse_grid_auto_track(slice_after(u, "auto-rows-")).map(fn(v) {
          [SetGridAutoRows(v)]
        })
      } else {
        None
      }
    // 'b' -> basis-*
    98 =>
      if u.has_prefix("basis-") {
        parse_size_val(design, slice_after(u, "basis-")).map(fn(l) {
          [SetFlexBasis(l)]
        })
      } else {
        None
      }
    // 'f' -> flex-*, font-*
    102 =>
      if u.has_prefix("flex-") {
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
      } else {
        None
      }
    // 'g' -> grow-*, grid-cols-*, grid-rows-*
    103 =>
      if u.has_prefix("grow-") {
        parse_bare_nonneg_num(slice_after(u, "grow-")).map(fn(n) {
          [SetFlexGrow(n)]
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
      } else {
        None
      }
    // 'c' -> col-span-*, col-start-*, col-end-*
    99 =>
      if u.has_prefix("col-span-") {
        match parse_bare_nonneg_int(slice_after(u, "col-span-")) {
          Some(n) if n > 0 => Some([SetColSpan(Some(n))])
          _ => None
        }
      } else if u.has_prefix("col-start-") {
        match parse_bare_nonneg_int(slice_after(u, "col-start-")) {
          Some(n) if n > 0 => Some([SetGridColStart(Some(n))])
          _ => None
        }
      } else if u.has_prefix("col-end-") {
        match parse_bare_nonneg_int(slice_after(u, "col-end-")) {
          Some(n) if n > 0 => Some([SetGridColEnd(Some(n))])
          _ => None
        }
      } else {
        None
      }
    // 'r' -> row-span-*, row-start-*, row-end-*
    114 =>
      if u.has_prefix("row-span-") {
        match parse_bare_nonneg_int(slice_after(u, "row-span-")) {
          Some(n) if n > 0 => Some([SetRowSpan(Some(n))])
          _ => None
        }
      } else if u.has_prefix("row-start-") {
        match parse_bare_nonneg_int(slice_after(u, "row-start-")) {
          Some(n) if n > 0 => Some([SetGridRowStart(Some(n))])
          _ => None
        }
      } else if u.has_prefix("row-end-") {
        match parse_bare_nonneg_int(slice_after(u, "row-end-")) {
          Some(n) if n > 0 => Some([SetGridRowEnd(Some(n))])
          _ => None
        }
      } else {
        None
      }
    // 'p' -> place-content-*, place-items-*, place-self-*
    112 =>
      if u.has_prefix("place-content-") {
        match slice_after(u, "place-content-") {
          "center" => Some([SetPlaceContent("center")])
          "start" => Some([SetPlaceContent("start")])
          "end" => Some([SetPlaceContent("end")])
          "between" => Some([SetPlaceContent("space-between")])
          "around" => Some([SetPlaceContent("space-around")])
          "evenly" => Some([SetPlaceContent("space-evenly")])
          "baseline" => Some([SetPlaceContent("baseline")])
          "stretch" => Some([SetPlaceContent("stretch")])
          _ => None
        }
      } else if u.has_prefix("place-items-") {
        match slice_after(u, "place-items-") {
          "start" | "end" | "center" | "baseline" | "stretch" as v =>
            Some([SetPlaceItems(v)])
          _ => None
        }
      } else if u.has_prefix("place-self-") {
        match slice_after(u, "place-self-") {
          "auto" | "start" | "end" | "center" | "stretch" as v =>
            Some([SetPlaceSelf(v)])
          _ => None
        }
      } else {
        None
      }
    // 'j' -> justify-items-*, justify-self-*
    106 =>
      if u.has_prefix("justify-items-") {
        match slice_after(u, "justify-items-") {
          "start" | "end" | "center" | "stretch" | "normal" as v =>
            Some([SetJustifyItems(v)])
          _ => None
        }
      } else if u.has_prefix("justify-self-") {
        match slice_after(u, "justify-self-") {
          "auto" => Some([SetJustifySelf("auto")])
          "start" => Some([SetJustifySelf("flex-start")])
          "end" => Some([SetJustifySelf("flex-end")])
          "center" => Some([SetJustifySelf("center")])
          "stretch" => Some([SetJustifySelf("stretch")])
          _ => None
        }
      } else {
        None
      }
    // 'd' -> divide-*, decoration-*
    100 =>
      if u.has_prefix("divide-x-") {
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
      } else if u.has_prefix("decoration-") {
        parse_decoration_utility(design, slice_after(u, "decoration-"))
      } else {
        None
      }
    // 't' -> text-*
    116 =>
      if u.has_prefix("text-") {
        parse_text_utility(design, slice_after(u, "text-"))
      } else {
        None
      }
    // 'l' -> leading-*, line-clamp-*
    108 =>
      if u.has_prefix("leading-") {
        parse_line_height_decl(design, slice_after(u, "leading-")).map(fn(d) {
          [d]
        })
      } else if u.has_prefix("line-clamp-") {
        parse_bare_nonneg_int(slice_after(u, "line-clamp-")).map(fn(n) {
          [SetNumberOfLines(n)]
        })
      } else {
        None
      }
    _ => None
  }
}
