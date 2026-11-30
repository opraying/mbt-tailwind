/// - **Overlay**: builder-values — Prefixed Tailwind v4 utility parsers (spacing, sizing, flex, grid, alignment, typography, logical properties, transforms).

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
  if u.length() < 2 {
    return None
  }
  let c0 = u.unsafe_get(0)
  // Fast first-code-unit dispatch
  match c0 {
    // 'p' -> px/py/pt/pr/pb/pl/ps/pe/p
    112 => {
      if neg {
        return None
      }
      if u.has_prefix("px-") {
        parse_length_val(design, slice_after(u, "px-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingLeft(l), SetPaddingRight(l)]
          },
        )
      } else if u.has_prefix("py-") {
        parse_length_val(design, slice_after(u, "py-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingTop(l), SetPaddingBottom(l)]
          },
        )
      } else if u.has_prefix("pt-") {
        parse_length_val(design, slice_after(u, "pt-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingTop(l)]
          },
        )
      } else if u.has_prefix("pr-") {
        parse_length_val(design, slice_after(u, "pr-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingRight(l)]
          },
        )
      } else if u.has_prefix("pb-") {
        parse_length_val(design, slice_after(u, "pb-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingBottom(l)]
          },
        )
      } else if u.has_prefix("pl-") {
        parse_length_val(design, slice_after(u, "pl-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingLeft(l)]
          },
        )
      } else if u.has_prefix("ps-") {
        parse_length_val(design, slice_after(u, "ps-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingStart(l)]
          },
        )
      } else if u.has_prefix("pe-") {
        parse_length_val(design, slice_after(u, "pe-"), false, false, false).map(fn(
            l,
          ) {
            [SetPaddingEnd(l)]
          },
        )
      } else if u.has_prefix("p-") {
        parse_length_val(design, slice_after(u, "p-"), false, false, false).map(fn(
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
      } else {
        None
      }
    }
    // 'g' -> gap-*
    103 => {
      if neg {
        return None
      }
      if u.has_prefix("gap-x-") {
        parse_length_val(design, slice_after(u, "gap-x-"), false, false, false).map(fn(
            l,
          ) {
            [SetColumnGap(l)]
          },
        )
      } else if u.has_prefix("gap-y-") {
        parse_length_val(design, slice_after(u, "gap-y-"), false, false, false).map(fn(
            l,
          ) {
            [SetRowGap(l)]
          },
        )
      } else if u.has_prefix("gap-") {
        parse_length_val(design, slice_after(u, "gap-"), false, false, false).map(fn(
            l,
          ) {
            [SetRowGap(l), SetColumnGap(l)]
          },
        )
      } else {
        None
      }
    }
    // 'm' -> mx/my/mt/mr/mb/ml/ms/me/m
    109 =>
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
        parse_length_val(design, slice_after(u, "m-"), neg, true, false).map(fn(
          l,
        ) {
          [
            SetMarginTop(l),
            SetMarginRight(l),
            SetMarginBottom(l),
            SetMarginLeft(l),
          ]
        })
      } else {
        None
      }
    // 's' -> space-x/y, start, scale-*, skew-*
    115 =>
      if u.has_prefix("space-x-") {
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
      } else if u.has_prefix("start-") {
        parse_length_val(design, slice_after(u, "start-"), neg, true, true).map(fn(
            l,
          ) {
            [SetInsetStart(l)]
          },
        )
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
      } else if u.has_prefix("skew-x-") {
        parse_angle_deg(slice_after(u, "skew-x-"), neg).map(fn(a) {
          [SetTransformOp(SkewX(a))]
        })
      } else if u.has_prefix("skew-y-") {
        parse_angle_deg(slice_after(u, "skew-y-"), neg).map(fn(a) {
          [SetTransformOp(SkewY(a))]
        })
      } else {
        None
      }
    // 'i' -> inset-*, indent-*
    105 =>
      if u.has_prefix("inset-x-") {
        parse_length_val(design, slice_after(u, "inset-x-"), neg, true, true).map(fn(
            l,
          ) {
            [SetLeft(l), SetRight(l)]
          },
        )
      } else if u.has_prefix("inset-y-") {
        parse_length_val(design, slice_after(u, "inset-y-"), neg, true, true).map(fn(
            l,
          ) {
            [SetTop(l), SetBottom(l)]
          },
        )
      } else if u.has_prefix("inset-s-") {
        parse_length_val(design, slice_after(u, "inset-s-"), neg, true, true).map(fn(
            l,
          ) {
            [SetInsetStart(l)]
          },
        )
      } else if u.has_prefix("inset-e-") {
        parse_length_val(design, slice_after(u, "inset-e-"), neg, true, true).map(fn(
            l,
          ) {
            [SetInsetEnd(l)]
          },
        )
      } else if u.has_prefix("inset-") &&
        !u.has_prefix("inset-ring") &&
        !u.has_prefix("inset-shadow") {
        parse_length_val(design, slice_after(u, "inset-"), neg, true, true).map(fn(
            l,
          ) {
            [SetTop(l), SetRight(l), SetBottom(l), SetLeft(l)]
          },
        )
      } else if u.has_prefix("indent-") {
        parse_length_val(design, slice_after(u, "indent-"), neg, false, false).map(fn(
            l,
          ) {
            [SetTextIndent(l)]
          },
        )
      } else {
        None
      }
    // 't' -> top-*, translate-*, tracking-*
    116 =>
      if u.has_prefix("top-") {
        parse_length_val(design, slice_after(u, "top-"), neg, true, true).map(fn(
          l,
        ) {
          [SetTop(l)]
        })
      } else if u.has_prefix("translate-x-") {
        match
          parse_length_val(
            design,
            slice_after(u, "translate-x-"),
            neg,
            false,
            true,
          ) {
          Some(CssLength::Points(p)) => Some([SetTransformOp(TranslateX(p))])
          Some(CssLength::Percent(pct)) =>
            Some([SetTransformOp(TranslateXPercent(pct))])
          _ => None
        }
      } else if u.has_prefix("translate-y-") {
        match
          parse_length_val(
            design,
            slice_after(u, "translate-y-"),
            neg,
            false,
            true,
          ) {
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
          parse_length_val(
            design,
            slice_after(u, "translate-"),
            neg,
            false,
            true,
          ) {
          Some(CssLength::Points(p)) =>
            Some([SetTransformOp(TranslateX(p)), SetTransformOp(TranslateY(p))])
          Some(CssLength::Percent(pct)) =>
            Some([
              SetTransformOp(TranslateXPercent(pct)),
              SetTransformOp(TranslateYPercent(pct)),
            ])
          _ => None
        }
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
    // 'r' -> right-*, rotate-*
    114 =>
      if u.has_prefix("right-") {
        parse_length_val(design, slice_after(u, "right-"), neg, true, true).map(fn(
            l,
          ) {
            [SetRight(l)]
          },
        )
      } else if u.has_prefix("rotate-") {
        parse_angle_deg(slice_after(u, "rotate-"), neg).map(fn(a) {
          [SetTransformOp(RotateDeg(a))]
        })
      } else {
        None
      }
    // 'b' -> bottom-*
    98 =>
      if u.has_prefix("bottom-") {
        parse_length_val(design, slice_after(u, "bottom-"), neg, true, true).map(fn(
            l,
          ) {
            [SetBottom(l)]
          },
        )
      } else {
        None
      }
    // 'l' -> left-*
    108 =>
      if u.has_prefix("left-") {
        parse_length_val(design, slice_after(u, "left-"), neg, true, true).map(fn(
          l,
        ) {
          [SetLeft(l)]
        })
      } else {
        None
      }
    // 'e' -> end-*
    101 =>
      if u.has_prefix("end-") {
        parse_length_val(design, slice_after(u, "end-"), neg, true, true).map(fn(
          l,
        ) {
          [SetInsetEnd(l)]
        })
      } else {
        None
      }
    // 'z' -> z-*
    122 =>
      if u.has_prefix("z-") {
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
      } else {
        None
      }
    // 'h' -> hue-rotate-*
    104 =>
      if u.has_prefix("hue-rotate-") {
        parse_angle_deg(slice_after(u, "hue-rotate-"), neg).map(fn(a) {
          [SetFilterHueRotate(a)]
        })
      } else {
        None
      }
    // 'o' -> order-*
    111 =>
      if u.has_prefix("order-") {
        let vs = slice_after(u, "order-")
        match parse_bare_nonneg_int(vs) {
          Some(n) => Some([SetOrder(if neg { -n } else { n })])
          None =>
            match unwrap_bracket(vs) {
              Some(raw) =>
                parse_int_opt(raw.trim().to_owned()).map(fn(n) {
                  [SetOrder(if neg { -n } else { n })]
                })
              None => None
            }
        }
      } else {
        None
      }
    // 'u' -> underline-offset-*
    117 =>
      if u.has_prefix("underline-offset-") {
        let vs = slice_after(u, "underline-offset-")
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
      } else {
        None
      }
    _ => None
  }
}
