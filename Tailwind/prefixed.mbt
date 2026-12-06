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
      if starts_with(raw, "length:") {
        return Some([SetTextDecorationThickness(strip_hint(raw, "length"))])
      } else if !starts_with(raw, "#") &&
        !starts_with(raw, "rgb") &&
        !starts_with(raw, "hsl") &&
        !starts_with(raw, "oklch") &&
        !starts_with(raw, "color:") &&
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
priv enum SizeProp {
  MinW
  MaxW
  MinH
  MaxH
  W
  H
  Basis
  Size
}

///|
let size_prop_table : ReadOnlyArray[(String, SizeProp)] = [
  ("min-w-", MinW),
  ("max-w-", MaxW),
  ("min-h-", MinH),
  ("max-h-", MaxH),
  ("w-", W),
  ("h-", H),
  ("basis-", Basis),
  ("size-", Size),
]

///|
priv enum GridPosProp {
  ColSpan
  ColStart
  ColEnd
  RowSpan
  RowStart
  RowEnd
}

///|
let grid_pos_table : ReadOnlyArray[(String, GridPosProp)] = [
  ("col-span-", ColSpan),
  ("col-start-", ColStart),
  ("col-end-", ColEnd),
  ("row-span-", RowSpan),
  ("row-start-", RowStart),
  ("row-end-", RowEnd),
]

///|
let align_keyword_table : ReadOnlyArray[String] = [
  "baseline", "bottom", "middle", "sub", "super", "text-bottom", "text-top", "top",
]

///|
fn parse_aspect_fraction(s : String) -> Array[TwDecl]? {
  match s.split_once("/") {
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
    None => None
  }
}

///|
fn parse_grid_template(vs : String, is_cols : Bool) -> Array[TwDecl]? {
  match parse_bare_nonneg_int(vs) {
    Some(n) if n > 0 =>
      Some([if is_cols { SetGridCols(Some(n)) } else { SetGridRows(Some(n)) }])
    _ =>
      match unwrap_bracket(vs) {
        Some(raw) =>
          match parse_grid_track_list(raw) {
            Some(ts) =>
              Some([
                if is_cols {
                  SetGridColTracks(ts)
                } else {
                  SetGridRowTracks(ts)
                },
              ])
            None => None
          }
        None => None
      }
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
  match match_prefix_table(size_prop_table, u) {
    Some((prop, vs)) =>
      match prop {
        MaxW if vs == "none" => return Some([SetMaxWidth(CssLength::None_)])
        MaxH if vs == "none" => return Some([SetMaxHeight(CssLength::None_)])
        Size if vs == "screen" => return None
        _ =>
          return match parse_size_val(design, vs) {
            Some(l) =>
              Some(
                match prop {
                  MinW => [SetMinWidth(l)]
                  MaxW => [SetMaxWidth(l)]
                  MinH => [SetMinHeight(l)]
                  MaxH => [SetMaxHeight(l)]
                  W => [SetWidth(l)]
                  H => [SetHeight(l)]
                  Basis => [SetFlexBasis(l)]
                  Size => [SetWidth(l), SetHeight(l)]
                },
              )
            None => None
          }
      }
    None => ()
  }
  match match_prefix_table(grid_pos_table, u) {
    Some((prop, vs)) =>
      return match parse_bare_nonneg_int(vs) {
        Some(n) if n > 0 =>
          Some([
            match prop {
              ColSpan => SetColSpan(Some(n))
              ColStart => SetGridColStart(Some(n))
              ColEnd => SetGridColEnd(Some(n))
              RowSpan => SetRowSpan(Some(n))
              RowStart => SetGridRowStart(Some(n))
              RowEnd => SetGridRowEnd(Some(n))
            },
          ])
        _ => None
      }
    None => ()
  }
  match u.unsafe_get(0) {
    // 's' -> shrink-*
    115 =>
      match strip_prefix_str(u, "shrink-") {
        Some(vs) =>
          match parse_bare_nonneg_num(vs) {
            Some(n) => Some([SetFlexShrink(n)])
            None => None
          }
        None => None
      }
    // 'a' -> aspect-*, align-*, auto-cols-*, auto-rows-*
    97 =>
      if strip_prefix_str(u, "aspect-") is Some(vs) {
        if vs == "video" {
          return Some([SetAspectRatioFraction(16, 9)])
        }
        match @tokens.aspect_ratio_value(vs) {
          Some(r) => Some([SetAspectRatio(Some(r))])
          None =>
            match parse_aspect_fraction(vs) {
              Some(d) => Some(d)
              None =>
                match unwrap_bracket(vs) {
                  Some(raw) => {
                    let clean = raw.replace(old=" ", new="")
                    match parse_aspect_fraction(clean) {
                      Some(d) => Some(d)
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
      } else if strip_prefix_str(u, "align-") is Some(vs) {
        if bsearch_sv_set(align_keyword_table, vs) {
          Some([SetVerticalAlign(vs)])
        } else {
          match unwrap_bracket(vs) {
            Some(raw) => Some([SetVerticalAlign(raw)])
            None => None
          }
        }
      } else if strip_prefix_str(u, "auto-cols-") is Some(vs) {
        match parse_grid_auto_track(vs) {
          Some(v) => Some([SetGridAutoCols(v)])
          None => None
        }
      } else if strip_prefix_str(u, "auto-rows-") is Some(vs) {
        match parse_grid_auto_track(vs) {
          Some(v) => Some([SetGridAutoRows(v)])
          None => None
        }
      } else {
        None
      }
    // 'f' -> flex-*, font-*
    102 =>
      if strip_prefix_str(u, "flex-") is Some(vs) {
        let num_opt = match parse_bare_nonneg_num(vs) {
          Some(n) => Some(n)
          None =>
            match unwrap_bracket(vs) {
              Some(raw) => parse_double_opt(raw.trim().to_owned())
              None => None
            }
        }
        match num_opt {
          Some(n) =>
            Some([
              SetFlexGrow(n),
              SetFlexShrink(1.0),
              SetFlexBasis(CssLength::Points(0.0)),
            ])
          None => None
        }
      } else if strip_prefix_str(u, "font-") is Some(vs) {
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
            if starts_with(raw, "family-name:") {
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
      if strip_prefix_str(u, "grow-") is Some(vs) {
        match parse_bare_nonneg_num(vs) {
          Some(n) => Some([SetFlexGrow(n)])
          None => None
        }
      } else if strip_prefix_str(u, "grid-cols-") is Some(vs) {
        parse_grid_template(vs, true)
      } else if strip_prefix_str(u, "grid-rows-") is Some(vs) {
        parse_grid_template(vs, false)
      } else {
        None
      }
    // 'd' -> divide-*, decoration-*
    100 =>
      if strip_prefix_str(u, "divide-x-") is Some(vs) {
        match parse_bare_nonneg_int(vs) {
          Some(w) => Some([SetDivideX(w.to_double())])
          None => None
        }
      } else if strip_prefix_str(u, "divide-y-") is Some(vs) {
        match parse_bare_nonneg_int(vs) {
          Some(w) => Some([SetDivideY(w.to_double())])
          None => None
        }
      } else if strip_prefix_str(u, "divide-") is Some(vs) {
        match parse_color_token(design, vs) {
          Some(Static(c)) => Some([SetDivideColor(c)])
          Some(Theme(name, a)) =>
            Some([
              SetDivideColor(
                resolve_theme_color_u32(design, name, a, 0x000000FFU),
              ),
            ])
          _ => None
        }
      } else if strip_prefix_str(u, "decoration-") is Some(vs) {
        parse_decoration_utility(design, vs)
      } else {
        None
      }
    // 't' -> text-*
    116 =>
      match strip_prefix_str(u, "text-") {
        Some(vs) => parse_text_utility(design, vs)
        None => None
      }
    // 'l' -> leading-*, line-clamp-*
    108 =>
      if strip_prefix_str(u, "leading-") is Some(vs) {
        match parse_line_height_decl(design, vs) {
          Some(d) => Some([d])
          None => None
        }
      } else if strip_prefix_str(u, "line-clamp-") is Some(vs) {
        match parse_bare_nonneg_int(vs) {
          Some(n) => Some([SetNumberOfLines(n)])
          None => None
        }
      } else {
        None
      }
    _ => None
  }
}
