/// - **Overlay**: builder-values — Zero-alloc `StringView` Tailwind v4 utility conflict-family dispatcher.

///|
/// Classify a Tailwind v4 utility body (without variant prefix) into `(conflict_family, has_text_lh_mod)`.
fn body_family_view(body : StringView) -> (String, Bool) {
  let (unmarked, _) = strip_important_view(body)
  let bare = if unmarked.length() > 1 && unmarked.unsafe_get(0) == 45 {
    unmarked.clamped_view(start=1)
  } else {
    unmarked
  }
  let len = bare.length()
  if len == 0 {
    return ("", false)
  }
  let c0 = bare.unsafe_get(0)
  // Arbitrary CSS property `[prop:val]` -> map known properties to standard conflict groups
  if c0 == 91 && bare.unsafe_get(len - 1) == 93 {
    let colon = find_char_cu(bare, 58)
    if colon > 1 {
      let prop = bare.clamped_view(start=1, end=colon)
      return (arbitrary_prop_family(prop), false)
    }
    return (bare.to_owned(), false)
  }
  match classify_v4_family(bare) {
    Some(fam) => return (fam, false)
    None => ()
  }
  match c0 {
    // 'a'
    97 =>
      match bare {
        "absolute" => ("position", false)
        "appearance-none" | "appearance-auto" => ("appearance", false)
        _ =>
          if bare.has_prefix("aspect-") {
            ("aspect", false)
          } else if bare.has_prefix("animate-") {
            ("animate", false)
          } else if bare.has_prefix("align-") {
            ("align", false)
          } else if bare.has_prefix("accent-") {
            ("accent", false)
          } else if bare.has_prefix("auto-cols-") {
            ("auto-cols", false)
          } else if bare.has_prefix("auto-rows-") {
            ("auto-rows", false)
          } else if bare.has_prefix("arc-start-") {
            ("arc-start", false)
          } else if bare.has_prefix("arc-sweep-") {
            ("arc-sweep", false)
          } else if bare.has_prefix("arc-width-") {
            ("arc-width", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'b'
    98 =>
      match bare {
        "block" => ("display", false)
        "border" => ("border", false)
        "box-border" | "box-content" => ("box-sizing", false)
        "blur" => ("blur", false)
        "backdrop-blur" => ("backdrop-blur", false)
        "break-normal" => ("break-normal", false)
        "break-words" => ("overflow-wrap", false)
        "break-all" | "break-keep" => ("word-break", false)
        _ =>
          if bare.has_prefix("bg-") {
            if bare.has_prefix("bg-gradient-to-") ||
              bare.has_prefix("bg-linear-") ||
              bare.has_prefix("bg-radial") ||
              bare.has_prefix("bg-conic") ||
              bare == "bg-none" ||
              bare.has_prefix("bg-[url(") ||
              bare.has_prefix("bg-[image:") ||
              bare.has_prefix("bg-(image:") ||
              bare.has_prefix("bg-[linear-gradient(") ||
              bare.has_prefix("bg-[radial-gradient(") ||
              bare.has_prefix("bg-[conic-gradient(") {
              ("bg-gradient", false)
            } else {
              ("bg", false)
            }
          } else if bare.has_prefix("border-") {
            let rest = bare.clamped_view(start=7)
            let rlen = rest.length()
            if rlen >= 1 && (rlen == 1 || rest.unsafe_get(1) == 45) {
              let sc = rest.unsafe_get(0)
              if sc == 120 ||
                sc == 121 ||
                sc == 116 ||
                sc == 114 ||
                sc == 98 ||
                sc == 108 ||
                sc == 115 ||
                sc == 101 {
                let side = rest.clamped_view(end=1).to_owned()
                let part = if rlen > 2 {
                  rest.clamped_view(start=2)
                } else {
                  ""
                }
                return if is_border_width_part(part) {
                  ("border-" + side, false)
                } else {
                  ("border-" + side + "-color", false)
                }
              }
            }
            match rest {
              "solid" | "dashed" | "dotted" | "double" | "hidden" | "none" =>
                ("border-style", false)
              _ =>
                if is_border_width_part(rest) {
                  ("border", false)
                } else {
                  ("border-color", false)
                }
            }
          } else if bare.has_prefix("basis-") {
            ("basis", false)
          } else if bare.has_prefix("bottom-") {
            ("bottom", false)
          } else if bare.has_prefix("blur-") {
            ("blur", false)
          } else if bare.has_prefix("backdrop-blur-") {
            ("backdrop-blur", false)
          } else if bare.has_prefix("brightness-") {
            ("brightness", false)
          } else if bare.has_prefix("backface-") {
            ("backface", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'c'
    99 =>
      match bare {
        "contents" => ("display", false)
        "capitalize" => ("text-transform", false)
        "collapse" => ("visibility", false)
        _ =>
          if bare.has_prefix("col-span-") {
            ("col-span", false)
          } else if bare.has_prefix("col-start-") {
            ("col-start", false)
          } else if bare.has_prefix("col-end-") {
            ("col-end", false)
          } else if bare.has_prefix("content-") {
            ("content", false)
          } else if bare.has_prefix("cursor-") {
            ("cursor", false)
          } else if bare.has_prefix("caret-") {
            ("caret", false)
          } else if bare.has_prefix("contrast-") {
            ("contrast", false)
          } else if bare.has_prefix("corner-") {
            ("corner-curve", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'd'
    100 =>
      match bare {
        "divide-x" => ("divide-x", false)
        "divide-y" => ("divide-y", false)
        "divide-x-reverse" => ("divide-x-reverse", false)
        "divide-y-reverse" => ("divide-y-reverse", false)
        "divide-solid"
        | "divide-dashed"
        | "divide-dotted"
        | "divide-double"
        | "divide-none" => ("divide-style", false)
        "diagonal-fractions" => ("fvn-fraction", false)
        _ =>
          if bare.has_prefix("divide-x-") {
            ("divide-x", false)
          } else if bare.has_prefix("divide-y-") {
            ("divide-y", false)
          } else if bare.has_prefix("divide-") {
            ("divide-color", false)
          } else if bare.has_prefix("decoration-") {
            let rest = bare.clamped_view(start=11)
            match rest {
              "solid" | "double" | "dotted" | "dashed" | "wavy" =>
                ("decoration-style", false)
              "auto" | "from-font" => ("decoration-thickness", false)
              _ =>
                if is_nonneg_num_view(rest) || is_arbitrary_length_view(rest) {
                  ("decoration-thickness", false)
                } else {
                  ("decoration-color", false)
                }
            }
          } else if bare.has_prefix("duration-") {
            ("duration", false)
          } else if bare.has_prefix("delay-") {
            ("delay", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'e'
    101 =>
      if bare.has_prefix("end-") {
        ("end", false)
      } else if bare.has_prefix("ease-") {
        ("ease", false)
      } else {
        (bare.to_owned(), false)
      }
    // 'f'
    102 =>
      match bare {
        "flex" | "flow-root" => ("display", false)
        "fixed" => ("position", false)
        "flex-row" | "flex-col" | "flex-row-reverse" | "flex-col-reverse" =>
          ("flex-dir", false)
        "flex-wrap" | "flex-nowrap" | "flex-wrap-reverse" =>
          ("flex-wrap", false)
        "flex-1" | "flex-auto" | "flex-initial" | "flex-none" =>
          ("flex-basis", false)
        "font-thin"
        | "font-extralight"
        | "font-light"
        | "font-normal"
        | "font-medium"
        | "font-semibold"
        | "font-bold"
        | "font-extrabold"
        | "font-black" => ("font-weight", false)
        "font-sans" | "font-mono" | "font-serif" | "font-display" =>
          ("font-family", false)
        _ =>
          if bare.has_prefix("from-") {
            let rest = bare.clamped_view(start=5)
            if rest.has_suffix("%") {
              ("from-pos", false)
            } else {
              ("from", false)
            }
          } else if bare.has_prefix("fill-") {
            ("fill", false)
          } else if bare.has_prefix("font-") {
            let rest = bare.clamped_view(start=5)
            if rest.has_prefix("[") &&
              is_nonneg_num_view(
                rest.clamped_view(start=1, end=rest.length() - 1),
              ) {
              ("font-weight", false)
            } else {
              ("font-family", false)
            }
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'g'
    103 =>
      match bare {
        "grid" => ("display", false)
        "grow" => ("grow", false)
        "glass" => ("glass", false)
        "grayscale" => ("grayscale", false)
        _ =>
          if bare.has_prefix("gap-x-") {
            ("gap-x", false)
          } else if bare.has_prefix("gap-y-") {
            ("gap-y", false)
          } else if bare.has_prefix("gap-") {
            ("gap", false)
          } else if bare.has_prefix("grow-") {
            ("grow", false)
          } else if bare.has_prefix("grid-cols-") {
            ("grid-cols", false)
          } else if bare.has_prefix("grid-rows-") {
            ("grid-rows", false)
          } else if bare.has_prefix("grid-flow-") {
            ("grid-flow", false)
          } else if bare.has_prefix("grayscale-") {
            ("grayscale", false)
          } else if bare.has_prefix("glass-") {
            ("glass", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'h'
    104 =>
      if bare == "hidden" {
        ("display", false)
      } else if bare.has_prefix("h-") {
        ("h", false)
      } else if bare.has_prefix("hue-rotate-") {
        ("hue-rotate", false)
      } else {
        (bare.to_owned(), false)
      }
    // 'i'
    105 =>
      match bare {
        "inline" | "inline-block" | "inline-flex" | "inline-grid" =>
          ("display", false)
        "italic" => ("font-style", false)
        "invisible" => ("visibility", false)
        "isolate" | "isolation-auto" => ("isolation", false)
        "invert" => ("invert", false)
        "inset-ring" => ("inset-ring-width", false)
        _ =>
          if bare.has_prefix("inset-ring-") {
            let rest = bare.clamped_view(start=11)
            if is_ring_width_rest(rest) {
              ("inset-ring-width", false)
            } else {
              ("inset-ring-color", false)
            }
          } else if bare.has_prefix("inset-shadow-") {
            let rest = bare.clamped_view(start=13)
            if is_inset_shadow_size_rest(rest) {
              ("inset-shadow", false)
            } else {
              ("inset-shadow-color", false)
            }
          } else if bare.has_prefix("inset-x-") {
            ("inset-x", false)
          } else if bare.has_prefix("inset-y-") {
            ("inset-y", false)
          } else if bare.has_prefix("inset-s-") {
            ("start", false)
          } else if bare.has_prefix("inset-e-") {
            ("end", false)
          } else if bare.has_prefix("inset-") {
            ("inset", false)
          } else if bare.has_prefix("items-") {
            ("items", false)
          } else if bare.has_prefix("indent-") {
            ("indent", false)
          } else if bare.has_prefix("invert-") {
            ("invert", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'j'
    106 =>
      if bare.has_prefix("justify-items-") {
        ("justify-items", false)
      } else if bare.has_prefix("justify-self-") {
        ("justify-self", false)
      } else if bare.has_prefix("justify-") {
        ("justify", false)
      } else {
        (bare.to_owned(), false)
      }
    // 'l'
    108 =>
      match bare {
        "lowercase" => ("text-transform", false)
        "ltr" => ("direction", false)
        "line-through" | "no-line-through" => ("line-through", false)
        "lining-nums" => ("fvn-figure", false)
        _ =>
          if bare.has_prefix("leading-") {
            ("leading", false)
          } else if bare.has_prefix("left-") {
            ("left", false)
          } else if bare.has_prefix("line-clamp-") {
            ("line-clamp", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'm'
    109 =>
      if len >= 2 && bare.unsafe_get(1) == 45 {
        ("m", false)
      } else if bare.has_prefix("mx-") {
        ("mx", false)
      } else if bare.has_prefix("my-") {
        ("my", false)
      } else if bare.has_prefix("mt-") {
        ("mt", false)
      } else if bare.has_prefix("mr-") {
        ("mr", false)
      } else if bare.has_prefix("mb-") {
        ("mb", false)
      } else if bare.has_prefix("ml-") {
        ("ml", false)
      } else if bare.has_prefix("ms-") {
        ("ms", false)
      } else if bare.has_prefix("me-") {
        ("me", false)
      } else if bare.has_prefix("min-w-") {
        ("min-w", false)
      } else if bare.has_prefix("min-h-") {
        ("min-h", false)
      } else if bare.has_prefix("max-w-") {
        ("max-w", false)
      } else if bare.has_prefix("max-h-") {
        ("max-h", false)
      } else if bare.has_prefix("mix-blend-") {
        ("mix-blend", false)
      } else {
        (bare.to_owned(), false)
      }
    // 'n'
    110 =>
      match bare {
        "no-underline" => ("underline", false)
        "not-italic" => ("font-style", false)
        "normal-case" => ("text-transform", false)
        "normal-nums" => ("fvn-normal", false)
        _ => (bare.to_owned(), false)
      }
    // 'o'
    111 =>
      match bare {
        "overline" => ("underline", false)
        "ordinal" => ("fvn-ordinal", false)
        "oldstyle-nums" => ("fvn-figure", false)
        "outline" => ("outline-width", false)
        "overflow-ellipsis" => ("truncate", false)
        _ =>
          if bare.has_prefix("opacity-") {
            ("opacity", false)
          } else if bare.has_prefix("overflow-x-") {
            ("overflow-x", false)
          } else if bare.has_prefix("overflow-y-") {
            ("overflow-y", false)
          } else if bare.has_prefix("overflow-") {
            ("overflow", false)
          } else if bare.has_prefix("origin-") {
            ("origin", false)
          } else if bare.has_prefix("order-") {
            ("order", false)
          } else if bare.has_prefix("outline-offset-") {
            ("outline-offset", false)
          } else if bare.has_prefix("outline-") {
            let rest = bare.clamped_view(start=8)
            match rest {
              "solid" | "dashed" | "dotted" | "double" | "none" | "hidden" =>
                ("outline-style", false)
              _ =>
                if is_nonneg_num_view(rest) || is_arbitrary_length_view(rest) {
                  ("outline-width", false)
                } else {
                  ("outline-color", false)
                }
            }
          } else if bare.has_prefix("object-") {
            match bare.clamped_view(start=7) {
              "contain" | "cover" | "fill" | "none" | "scale-down" =>
                ("object-fit", false)
              _ => ("object-position", false)
            }
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'p'
    112 =>
      match bare {
        "p-safe" | "p-safe-0" => ("p-safe", false)
        "px-safe" | "px-safe-0" => ("px-safe", false)
        "py-safe" | "py-safe-0" => ("py-safe", false)
        "pt-safe" | "pt-safe-0" => ("pt-safe", false)
        "pr-safe" | "pr-safe-0" => ("pr-safe", false)
        "pb-safe" | "pb-safe-0" => ("pb-safe", false)
        "pl-safe" | "pl-safe-0" => ("pl-safe", false)
        "ps-safe" | "ps-safe-0" => ("ps-safe", false)
        "pe-safe" | "pe-safe-0" => ("pe-safe", false)
        _ =>
          if len >= 2 && bare.unsafe_get(1) == 45 {
            ("p", false)
          } else if bare.has_prefix("px-") {
            ("px", false)
          } else if bare.has_prefix("py-") {
            ("py", false)
          } else if bare.has_prefix("pt-") {
            ("pt", false)
          } else if bare.has_prefix("pr-") {
            ("pr", false)
          } else if bare.has_prefix("pb-") {
            ("pb", false)
          } else if bare.has_prefix("pl-") {
            ("pl", false)
          } else if bare.has_prefix("ps-") {
            ("ps", false)
          } else if bare.has_prefix("pe-") {
            ("pe", false)
          } else if bare.has_prefix("place-content-") {
            ("place-content", false)
          } else if bare.has_prefix("place-items-") {
            ("place-items", false)
          } else if bare.has_prefix("place-self-") {
            ("place-self", false)
          } else if bare.has_prefix("pointer-events-") {
            ("pointer-events", false)
          } else if bare.has_prefix("perspective-") {
            ("perspective", false)
          } else if bare == "proportional-nums" {
            ("fvn-spacing", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'r'
    114 =>
      match bare {
        "relative" => ("position", false)
        "rtl" => ("direction", false)
        "ring" => ("ring-width", false)
        "ring-inset" => ("ring-inset", false)
        "rounded" => ("rounded", false)
        "resize" | "resize-none" | "resize-x" | "resize-y" => ("resize", false)
        _ =>
          if bare.has_prefix("rounded-") {
            (rounded_family_view(bare), false)
          } else if bare.has_prefix("ring-offset-") {
            let rest = bare.clamped_view(start=12)
            if is_nonneg_num_view(rest) || is_arbitrary_length_view(rest) {
              ("ring-offset", false)
            } else {
              ("ring-offset-color", false)
            }
          } else if bare.has_prefix("ring-") {
            let rest = bare.clamped_view(start=5)
            if is_ring_width_rest(rest) {
              ("ring-width", false)
            } else {
              ("ring-color", false)
            }
          } else if bare.has_prefix("right-") {
            ("right", false)
          } else if bare.has_prefix("rotate-x-") {
            ("rotate-x", false)
          } else if bare.has_prefix("rotate-y-") {
            ("rotate-y", false)
          } else if bare.has_prefix("rotate-") {
            ("rotate", false)
          } else if bare.has_prefix("row-span-") {
            ("row-span", false)
          } else if bare.has_prefix("row-start-") {
            ("row-start", false)
          } else if bare.has_prefix("row-end-") {
            ("row-end", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 's'
    115 =>
      match bare {
        "static" | "sticky" => ("position", false)
        "shrink" => ("shrink", false)
        "shadow" => ("shadow", false)
        "sepia" => ("sepia", false)
        "slashed-zero" => ("fvn-slashed", false)
        "stacked-fractions" => ("fvn-fraction", false)
        "space-x-reverse" => ("space-x-reverse", false)
        "space-y-reverse" => ("space-y-reverse", false)
        "select-none" | "select-text" | "select-all" | "select-auto" =>
          ("select", false)
        _ =>
          if bare.has_prefix("shadow-") {
            if is_shadow_size_rest(bare.clamped_view(start=7)) {
              ("shadow", false)
            } else {
              ("shadow-color", false)
            }
          } else if bare.has_prefix("size-") {
            ("size", false)
          } else if bare.has_prefix("space-x-") {
            ("space-x", false)
          } else if bare.has_prefix("space-y-") {
            ("space-y", false)
          } else if bare.has_prefix("self-") {
            ("self", false)
          } else if bare.has_prefix("shrink-") {
            ("shrink", false)
          } else if bare.has_prefix("start-") {
            ("start", false)
          } else if bare.has_prefix("scale-x-") {
            ("scale-x", false)
          } else if bare.has_prefix("scale-y-") {
            ("scale-y", false)
          } else if bare.has_prefix("scale-") {
            ("scale", false)
          } else if bare.has_prefix("skew-x-") {
            ("skew-x", false)
          } else if bare.has_prefix("skew-y-") {
            ("skew-y", false)
          } else if bare.has_prefix("saturate-") {
            ("saturate", false)
          } else if bare.has_prefix("sepia-") {
            ("sepia", false)
          } else if bare.has_prefix("stroke-") {
            let rest = bare.clamped_view(start=7)
            if is_nonneg_num_view(rest) ||
              is_arbitrary_length_view(rest) ||
              rest.has_prefix("[number:") {
              ("stroke-width", false)
            } else {
              ("stroke-color", false)
            }
          } else {
            (bare.to_owned(), false)
          }
      }
    // 't'
    116 =>
      match bare {
        "table" | "table-row" | "table-cell" => ("display", false)
        "truncate" => ("truncate", false)
        "tabular-nums" => ("fvn-spacing", false)
        "transition"
        | "transition-all"
        | "transition-colors"
        | "transition-opacity"
        | "transition-shadow"
        | "transition-transform"
        | "transition-none" => ("transition", false)
        _ =>
          if bare.has_prefix("text-") {
            classify_text_body(bare.clamped_view(start=5))
          } else if bare.has_prefix("top-") {
            ("top", false)
          } else if bare.has_prefix("tracking-") {
            ("tracking", false)
          } else if bare.has_prefix("translate-x-") {
            ("translate-x", false)
          } else if bare.has_prefix("translate-y-") {
            ("translate-y", false)
          } else if bare.has_prefix("translate-z-") {
            ("translate-z", false)
          } else if bare.has_prefix("translate-") {
            ("translate", false)
          } else if bare.has_prefix("to-") {
            let rest = bare.clamped_view(start=3)
            if rest.has_suffix("%") {
              ("to-pos", false)
            } else {
              ("to", false)
            }
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'u'
    117 =>
      match bare {
        "underline" => ("underline", false)
        "uppercase" => ("text-transform", false)
        _ =>
          if bare.has_prefix("underline-offset-") {
            ("underline-offset", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'v'
    118 =>
      if bare == "visible" {
        ("visibility", false)
      } else if bare.has_prefix("via-") {
        let rest = bare.clamped_view(start=4)
        if rest.has_suffix("%") {
          ("via-pos", false)
        } else {
          ("via", false)
        }
      } else {
        (bare.to_owned(), false)
      }
    // 'w'
    119 =>
      match bare {
        "wrap-break-word" | "wrap-anywhere" | "wrap-normal" =>
          ("overflow-wrap", false)
        _ =>
          if bare.has_prefix("w-") {
            ("w", false)
          } else if bare.has_prefix("whitespace-") {
            ("whitespace", false)
          } else if bare.has_prefix("will-change-") {
            ("will-change", false)
          } else {
            (bare.to_owned(), false)
          }
      }
    // 'z'
    122 =>
      if bare.has_prefix("z-") {
        ("z", false)
      } else {
        (bare.to_owned(), false)
      }
    _ => (bare.to_owned(), false)
  }
}
