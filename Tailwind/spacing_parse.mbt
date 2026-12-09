/// - **Overlay**: builder-values — Prefixed Tailwind v4 utility parsers (spacing, sizing, flex, grid, alignment, typography, logical properties, transforms).

///|
#inline(never)
fn starts_with(s : StringView, prefix : String) -> Bool {
  s.has_prefix(prefix)
}

///|
#inline(never)
fn ends_with(s : StringView, suffix : String) -> Bool {
  s.has_suffix(suffix)
}

///|
#inline(never)
fn slice_after(s : String, prefix : String) -> String {
  s.clamped_view(start=prefix.length()).to_owned()
}

///|
#inline(never)
fn strip_prefix_str(s : String, prefix : String) -> String? {
  if s.has_prefix(prefix) {
    Some(s.clamped_view(start=prefix.length()).to_owned())
  } else {
    None
  }
}

///|
#inline(never)
fn[V] match_prefix_table(
  table : ReadOnlyArray[(String, V)],
  u : String,
) -> (V, String)? {
  if u.length() == 0 {
    return None
  }
  let c0 = u.unsafe_get(0)
  // Indexed scan: `for entry in table` goes through a closure-based iterator.
  for i in 0..<table.length() {
    let entry = table[i]
    let pre = entry.0
    if pre.unsafe_get(0) == c0 && u.has_prefix(pre) {
      return Some((entry.1, u.clamped_view(start=pre.length()).to_owned()))
    }
  }
  None
}

///|
#inline(never)
fn parse_signed_int_val(vs : String, neg : Bool) -> Int32? {
  match parse_bare_nonneg_int(vs) {
    Some(n) => Some(if neg { -n } else { n })
    None =>
      match unwrap_bracket(vs) {
        Some(raw) =>
          match parse_int_opt(raw.trim().to_owned()) {
            Some(n) => Some(if neg { -n } else { n })
            None => None
          }
        None => None
      }
  }
}

///|
priv enum LengthProp {
  PadX
  PadY
  PadTop
  PadRight
  PadBottom
  PadLeft
  PadStart
  PadEnd
  PadAll
  GapX
  GapY
  GapAll
  MarginX
  MarginY
  MarginTop
  MarginRight
  MarginBottom
  MarginLeft
  MarginStart
  MarginEnd
  MarginAll
  SpaceX
  SpaceY
  InsetX
  InsetY
  InsetStart
  InsetEnd
  InsetAll
  InsetTop
  InsetRight
  InsetBottom
  InsetLeft
  Indent
}

///|
/// Pure-static prefix table: `(prefix, prop, allow_neg, allow_auto, allow_pct)`.
/// More specific prefixes precede shorter prefixes sharing the same start.
let length_prop_table : ReadOnlyArray[(String, LengthProp, Bool, Bool, Bool)] = [
  ("px-", PadX, false, false, false),
  ("py-", PadY, false, false, false),
  ("pt-", PadTop, false, false, false),
  ("pr-", PadRight, false, false, false),
  ("pb-", PadBottom, false, false, false),
  ("pl-", PadLeft, false, false, false),
  ("ps-", PadStart, false, false, false),
  ("pe-", PadEnd, false, false, false),
  ("p-", PadAll, false, false, false),
  ("gap-x-", GapX, false, false, false),
  ("gap-y-", GapY, false, false, false),
  ("gap-", GapAll, false, false, false),
  ("mx-", MarginX, true, true, false),
  ("my-", MarginY, true, true, false),
  ("mt-", MarginTop, true, true, false),
  ("mr-", MarginRight, true, true, false),
  ("mb-", MarginBottom, true, true, false),
  ("ml-", MarginLeft, true, true, false),
  ("ms-", MarginStart, true, true, false),
  ("me-", MarginEnd, true, true, false),
  ("m-", MarginAll, true, true, false),
  ("space-x-", SpaceX, true, false, false),
  ("space-y-", SpaceY, true, false, false),
  ("start-", InsetStart, true, true, true),
  ("inset-x-", InsetX, true, true, true),
  ("inset-y-", InsetY, true, true, true),
  ("inset-s-", InsetStart, true, true, true),
  ("inset-e-", InsetEnd, true, true, true),
  ("inset-", InsetAll, true, true, true),
  ("indent-", Indent, true, false, false),
  ("top-", InsetTop, true, true, true),
  ("right-", InsetRight, true, true, true),
  ("bottom-", InsetBottom, true, true, true),
  ("left-", InsetLeft, true, true, true),
  ("end-", InsetEnd, true, true, true),
]

///|
fn emit_length_prop(prop : LengthProp, l : CssLength) -> Array[TwDecl] {
  match prop {
    PadX => [SetPaddingLeft(l), SetPaddingRight(l)]
    PadY => [SetPaddingTop(l), SetPaddingBottom(l)]
    PadTop => [SetPaddingTop(l)]
    PadRight => [SetPaddingRight(l)]
    PadBottom => [SetPaddingBottom(l)]
    PadLeft => [SetPaddingLeft(l)]
    PadStart => [SetPaddingStart(l)]
    PadEnd => [SetPaddingEnd(l)]
    PadAll =>
      [
        SetPaddingTop(l),
        SetPaddingRight(l),
        SetPaddingBottom(l),
        SetPaddingLeft(l),
      ]
    GapX => [SetColumnGap(l)]
    GapY => [SetRowGap(l)]
    GapAll => [SetRowGap(l), SetColumnGap(l)]
    MarginX => [SetMarginLeft(l), SetMarginRight(l)]
    MarginY => [SetMarginTop(l), SetMarginBottom(l)]
    MarginTop => [SetMarginTop(l)]
    MarginRight => [SetMarginRight(l)]
    MarginBottom => [SetMarginBottom(l)]
    MarginLeft => [SetMarginLeft(l)]
    MarginStart => [SetMarginStart(l)]
    MarginEnd => [SetMarginEnd(l)]
    MarginAll =>
      [SetMarginTop(l), SetMarginRight(l), SetMarginBottom(l), SetMarginLeft(l)]
    SpaceX => [SetSpaceX(l)]
    SpaceY => [SetSpaceY(l)]
    InsetX => [SetLeft(l), SetRight(l)]
    InsetY => [SetTop(l), SetBottom(l)]
    InsetStart => [SetInsetStart(l)]
    InsetEnd => [SetInsetEnd(l)]
    InsetAll => [SetTop(l), SetRight(l), SetBottom(l), SetLeft(l)]
    InsetTop => [SetTop(l)]
    InsetRight => [SetRight(l)]
    InsetBottom => [SetBottom(l)]
    InsetLeft => [SetLeft(l)]
    Indent => [SetTextIndent(l)]
  }
}

///|
priv enum TranslateAxis {
  X
  Y
  Z
  Both
}

///|
let translate_prefix_table : ReadOnlyArray[(String, TranslateAxis)] = [
  ("translate-x-", X),
  ("translate-y-", Y),
  ("translate-z-", Z),
  ("translate-", Both),
]

///|
fn parse_translate_utility(
  design : DesignSystemSpec,
  axis : TranslateAxis,
  vs : String,
  neg : Bool,
) -> Array[TwDecl]? {
  let allow_pct = !(axis is Z)
  match parse_length_val(design, vs, neg, false, allow_pct) {
    Some(CssLength::Points(p)) =>
      match axis {
        X => Some([SetTransformOp(TranslateX(p))])
        Y => Some([SetTransformOp(TranslateY(p))])
        Z => Some([SetTransformOp(TranslateZ(p))])
        Both =>
          Some([SetTransformOp(TranslateX(p)), SetTransformOp(TranslateY(p))])
      }
    Some(CssLength::Percent(pct)) =>
      match axis {
        X => Some([SetTransformOp(TranslateXPercent(pct))])
        Y => Some([SetTransformOp(TranslateYPercent(pct))])
        Z => None
        Both =>
          Some([
            SetTransformOp(TranslateXPercent(pct)),
            SetTransformOp(TranslateYPercent(pct)),
          ])
      }
    _ => None
  }
}

///|
fn safe_area_side_for_length_prop(prop : LengthProp) -> BorderSideMask? {
  match prop {
    PadAll => Some(All)
    PadX => Some(Horizontal)
    PadY => Some(Vertical)
    PadTop => Some(Top)
    PadRight => Some(Right)
    PadBottom => Some(Bottom)
    PadLeft => Some(Left)
    PadStart => Some(Start)
    PadEnd => Some(End)
    _ => None
  }
}

///|
fn parse_spacing_inset_transform(
  design : DesignSystemSpec,
  u : String,
  neg : Bool,
) -> Array[TwDecl]? {
  if u.length() < 2 {
    return None
  }
  let c0 = u.unsafe_get(0)
  for i in 0..<length_prop_table.length() {
    let (pre, prop, allow_neg, allow_auto, allow_pct) = length_prop_table[i]
    if pre.unsafe_get(0) == c0 && u.has_prefix(pre) {
      if neg && !allow_neg {
        return None
      }
      if prop is InsetAll &&
        (starts_with(u, "inset-ring") || starts_with(u, "inset-shadow")) {
        return None
      }
      let vs = u.clamped_view(start=pre.length()).to_owned()
      if !neg {
        match safe_area_side_for_length_prop(prop) {
          Some(side) =>
            if vs == "safe" {
              return Some([SetSafeAreaPadding(side, true)])
            } else if vs == "safe-0" {
              return Some([SetSafeAreaPadding(side, false)])
            }
          None => ()
        }
      }
      return match parse_length_val(design, vs, neg, allow_auto, allow_pct) {
        Some(l) => Some(emit_length_prop(prop, l))
        None => None
      }
    }
  }
  match c0 {
    // 's' -> scale-*, skew-*
    115 =>
      if strip_prefix_str(u, "scale-x-") is Some(vs) {
        match parse_scale_factor(design, vs, neg) {
          Some(s) => Some([SetTransformOp(ScaleX(s))])
          None => None
        }
      } else if strip_prefix_str(u, "scale-y-") is Some(vs) {
        match parse_scale_factor(design, vs, neg) {
          Some(s) => Some([SetTransformOp(ScaleY(s))])
          None => None
        }
      } else if strip_prefix_str(u, "scale-") is Some(vs) {
        match parse_scale_factor(design, vs, neg) {
          Some(s) =>
            Some([SetTransformOp(ScaleX(s)), SetTransformOp(ScaleY(s))])
          None => None
        }
      } else if strip_prefix_str(u, "skew-x-") is Some(vs) {
        match parse_angle_deg(vs, neg) {
          Some(a) => Some([SetTransformOp(SkewX(a))])
          None => None
        }
      } else if strip_prefix_str(u, "skew-y-") is Some(vs) {
        match parse_angle_deg(vs, neg) {
          Some(a) => Some([SetTransformOp(SkewY(a))])
          None => None
        }
      } else {
        None
      }
    // 't' -> translate-*, tracking-*
    116 =>
      match match_prefix_table(translate_prefix_table, u) {
        Some((axis, vs)) => parse_translate_utility(design, axis, vs, neg)
        None =>
          match strip_prefix_str(u, "tracking-") {
            Some(vs) => {
              let sign = if neg { -1.0 } else { 1.0 }
              match @tokens.tracking_em(vs) {
                Some(em) => Some([SetLetterSpacing(sign * em * 16.0)])
                None =>
                  match unwrap_paren_var(vs) {
                    Some((hint, var_name)) =>
                      if hint is None || hint is Some("length") {
                        match design.resolve_number(var_name) {
                          Some(v) => Some([SetLetterSpacing(sign * v)])
                          None =>
                            Some([
                              SetCssProp(
                                "letter-spacing",
                                if neg {
                                  "calc(var(\{var_name}) * -1)"
                                } else {
                                  "var(\{var_name})"
                                },
                              ),
                            ])
                        }
                      } else {
                        None
                      }
                    None =>
                      match unwrap_bracket(vs) {
                        Some(raw) => {
                          let s = strip_hint_view(raw, "length").trim()
                          match unwrap_var_fn(s) {
                            Some(var_name) =>
                              match design.resolve_number(var_name) {
                                Some(v) => Some([SetLetterSpacing(sign * v)])
                                None => None
                              }
                            None =>
                              match s.strip_suffix("em") {
                                Some(n) if !s.has_suffix("rem") =>
                                  parse_double_opt(n).map(fn(em) {
                                    [SetLetterSpacingEm(sign * em)]
                                  })
                                _ =>
                                  parse_css_length_px(s).map(fn(px) {
                                    [SetLetterSpacing(sign * px)]
                                  })
                              }
                          }
                        }
                        None => None
                      }
                  }
              }
            }
            None => None
          }
      }
    // 'r' -> rotate-*
    114 =>
      match strip_prefix_str(u, "rotate-") {
        Some(vs) =>
          match parse_angle_deg(vs, neg) {
            Some(a) => Some([SetTransformOp(RotateDeg(a))])
            None => None
          }
        None => None
      }
    // 'z' -> z-*
    122 =>
      match strip_prefix_str(u, "z-") {
        Some(vs) =>
          if vs == "auto" && !neg {
            Some([SetZIndex(0)])
          } else {
            match parse_signed_int_val(vs, neg) {
              Some(n) => Some([SetZIndex(n)])
              None => None
            }
          }
        None => None
      }
    // 'h' -> hue-rotate-*
    104 =>
      match strip_prefix_str(u, "hue-rotate-") {
        Some(vs) =>
          match parse_angle_deg(vs, neg) {
            Some(a) => Some([SetFilterHueRotate(a)])
            None => None
          }
        None => None
      }
    // 'o' -> order-*, outline-offset-*
    111 =>
      if strip_prefix_str(u, "order-") is Some(vs) {
        match parse_signed_int_val(vs, neg) {
          Some(n) => Some([SetOrder(n)])
          None => None
        }
      } else if strip_prefix_str(u, "outline-offset-") is Some(vs) {
        let sign = if neg { -1.0 } else { 1.0 }
        match parse_bare_nonneg_num(vs) {
          Some(n) => Some([SetOutlineOffset(sign * n)])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) =>
                parse_css_length_px(strip_hint_view(raw, "length")).map(fn(px) {
                  [SetOutlineOffset(sign * px)]
                })
              None => None
            }
        }
      } else {
        None
      }
    // 'u' -> underline-offset-*
    117 =>
      match strip_prefix_str(u, "underline-offset-") {
        Some(vs) =>
          if vs == "auto" && !neg {
            Some([SetUnderlineOffset("auto")])
          } else {
            match parse_bare_nonneg_int(vs) {
              Some(n) => {
                let v = if neg { -n } else { n }
                Some([SetUnderlineOffset("\{v}px")])
              }
              None =>
                match unwrap_bracket(vs) {
                  Some(raw) =>
                    Some([
                      SetUnderlineOffset(
                        if neg {
                          "calc(\{raw} * -1)"
                        } else {
                          raw
                        },
                      ),
                    ])
                  None => None
                }
            }
          }
        None => None
      }
    _ => None
  }
}
