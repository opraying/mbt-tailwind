/// - **Overlay**: builder-values — Tailwind v4 conflict-group family classification and shorthand-vs-longhand superseding tables using zero-alloc `StringView` dispatch.

///|
fn find_char_cu(s : StringView, target : UInt16) -> Int32 {
  let len = s.length()
  let mut i = 0
  while i < len {
    if s.unsafe_get(i) == target {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn is_ascii_digit_cu(cu : UInt16) -> Bool {
  cu >= 48 && cu <= 57
}

///|
fn is_nonneg_num_view(s : StringView) -> Bool {
  let len = s.length()
  if len == 0 {
    return false
  }
  let mut seen_digit = false
  let mut seen_dot = false
  let mut i = 0
  while i < len {
    let cu = s.unsafe_get(i)
    if is_ascii_digit_cu(cu) {
      seen_digit = true
    } else if cu == 46 && !seen_dot {
      seen_dot = true
    } else {
      return false
    }
    i = i + 1
  }
  seen_digit
}

///|
fn find_top_level_slash_cu(s : StringView) -> Int32 {
  let len = s.length()
  let mut depth = 0
  let mut i = 0
  while i < len {
    let cu = s.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 47 && depth == 0 {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn is_length_unit_view(u : StringView) -> Bool {
  match u {
    ""
    | "px"
    | "rem"
    | "em"
    | "pt"
    | "pc"
    | "in"
    | "cm"
    | "mm"
    | "q"
    | "ch"
    | "ex"
    | "cap"
    | "ic"
    | "lh"
    | "rlh"
    | "vw"
    | "vh"
    | "vi"
    | "vb"
    | "vmin"
    | "vmax"
    | "svw"
    | "svh"
    | "svi"
    | "svb"
    | "svmin"
    | "svmax"
    | "lvw"
    | "lvh"
    | "lvi"
    | "lvb"
    | "lvmin"
    | "lvmax"
    | "dvw"
    | "dvh"
    | "dvi"
    | "dvb"
    | "dvmin"
    | "dvmax"
    | "cqw"
    | "cqh"
    | "cqi"
    | "cqb"
    | "cqmin"
    | "cqmax"
    | "%" => true
    _ => false
  }
}

///|
fn is_arbitrary_length_view(s : StringView) -> Bool {
  let len = s.length()
  if len < 3 {
    return false
  }
  if s.has_prefix("(length:") && s.unsafe_get(len - 1) == 41 {
    return true
  }
  if s.unsafe_get(0) != 91 || s.unsafe_get(len - 1) != 93 {
    return false
  }
  let inner = s.clamped_view(start=1, end=len - 1)
  if inner.has_prefix("length:") ||
    inner.has_prefix("calc(") ||
    inner.has_prefix("min(") ||
    inner.has_prefix("max(") ||
    inner.has_prefix("clamp(") {
    return true
  }
  let ilen = inner.length()
  let mut i = 0
  if i < ilen && (inner.unsafe_get(i) == 45 || inner.unsafe_get(i) == 43) {
    i = i + 1
  }
  let mut seen_digit = false
  let mut seen_dot = false
  while i < ilen {
    let cu = inner.unsafe_get(i)
    if is_ascii_digit_cu(cu) {
      seen_digit = true
      i = i + 1
    } else if cu == 46 && !seen_dot {
      seen_dot = true
      i = i + 1
    } else {
      break
    }
  }
  if !seen_digit {
    return false
  }
  is_length_unit_view(inner.clamped_view(start=i))
}

///|
fn is_text_size_base(base : StringView) -> Bool {
  match base {
    "xs"
    | "sm"
    | "base"
    | "lg"
    | "xl"
    | "2xl"
    | "3xl"
    | "4xl"
    | "5xl"
    | "6xl"
    | "7xl"
    | "8xl"
    | "9xl" => true
    _ => is_arbitrary_length_view(base)
  }
}

///|
/// Return `(family, has_line_height_modifier)`.
fn classify_text_body(rest : StringView) -> (String, Bool) {
  match rest {
    "left" | "center" | "right" | "start" | "end" | "justify" =>
      return ("text-align", false)
    "wrap" | "nowrap" | "balance" | "pretty" => return ("text-wrap", false)
    "ellipsis" | "clip" => return ("truncate", false)
    _ => ()
  }
  let slash = find_top_level_slash_cu(rest)
  if slash >= 0 {
    let base = rest.clamped_view(end=slash)
    if is_text_size_base(base) {
      return ("text-size", true)
    }
    return ("text-color", false)
  }
  if is_text_size_base(rest) {
    ("text-size", false)
  } else {
    ("text-color", false)
  }
}

///|
fn supersede(family : String, has_text_lh : Bool) -> Array[String] {
  if has_text_lh && family == "text-size" {
    return ["leading"]
  }
  match family {
    "size" => ["w", "h"]
    "p" => ["px", "py", "pt", "pr", "pb", "pl", "ps", "pe"]
    "px" => ["pr", "pl"]
    "py" => ["pt", "pb"]
    "p-safe" =>
      [
        "px-safe", "py-safe", "pt-safe", "pr-safe", "pb-safe", "pl-safe", "ps-safe",
        "pe-safe",
      ]
    "px-safe" => ["pr-safe", "pl-safe"]
    "py-safe" => ["pt-safe", "pb-safe"]
    "m" => ["mx", "my", "mt", "mr", "mb", "ml", "ms", "me"]
    "mx" => ["mr", "ml"]
    "my" => ["mt", "mb"]
    "gap" => ["gap-x", "gap-y"]
    "overflow" => ["overflow-x", "overflow-y"]
    "inset" =>
      ["inset-x", "inset-y", "top", "right", "bottom", "left", "start", "end"]
    "inset-x" => ["right", "left"]
    "inset-y" => ["top", "bottom"]
    "border" =>
      [
        "border-x", "border-y", "border-t", "border-r", "border-b", "border-l", "border-s",
        "border-e",
      ]
    "border-x" => ["border-r", "border-l"]
    "border-y" => ["border-t", "border-b"]
    "border-color" =>
      [
        "border-x-color", "border-y-color", "border-t-color", "border-r-color", "border-b-color",
        "border-l-color", "border-s-color", "border-e-color",
      ]
    "border-x-color" => ["border-r-color", "border-l-color"]
    "border-y-color" => ["border-t-color", "border-b-color"]
    "rounded" =>
      [
        "rounded-t", "rounded-r", "rounded-b", "rounded-l", "rounded-tl", "rounded-tr",
        "rounded-br", "rounded-bl", "rounded-s", "rounded-e", "rounded-ss", "rounded-se",
        "rounded-es", "rounded-ee",
      ]
    "rounded-t" => ["rounded-tl", "rounded-tr"]
    "rounded-r" => ["rounded-tr", "rounded-br"]
    "rounded-b" => ["rounded-br", "rounded-bl"]
    "rounded-l" => ["rounded-tl", "rounded-bl"]
    "rounded-s" => ["rounded-ss", "rounded-es"]
    "rounded-e" => ["rounded-se", "rounded-ee"]
    "break-normal" => ["overflow-wrap", "word-break"]
    "fvn-normal" =>
      [
        "fvn-ordinal", "fvn-slashed", "fvn-figure", "fvn-spacing", "fvn-fraction",
      ]
    "scroll-m" =>
      [
        "scroll-mx", "scroll-my", "scroll-mt", "scroll-mr", "scroll-mb", "scroll-ml",
        "scroll-ms", "scroll-me",
      ]
    "scroll-mx" => ["scroll-mr", "scroll-ml"]
    "scroll-my" => ["scroll-mt", "scroll-mb"]
    "scroll-p" =>
      [
        "scroll-px", "scroll-py", "scroll-pt", "scroll-pr", "scroll-pb", "scroll-pl",
        "scroll-ps", "scroll-pe",
      ]
    "scroll-px" => ["scroll-pr", "scroll-pl"]
    "scroll-py" => ["scroll-pt", "scroll-pb"]
    "overscroll" => ["overscroll-x", "overscroll-y"]
    "border-spacing" => ["border-spacing-x", "border-spacing-y"]
    _ => []
  }
}

///|
fn is_ring_width_rest(rest : StringView) -> Bool {
  rest.length() == 0 ||
  is_nonneg_num_view(rest) ||
  is_arbitrary_length_view(rest)
}

///|
fn is_border_width_part(part : StringView) -> Bool {
  part.length() == 0 ||
  is_nonneg_num_view(part) ||
  is_arbitrary_length_view(part)
}

///|
fn rounded_family_view(bare : StringView) -> String {
  if bare.length() <= 8 {
    return "rounded"
  }
  let rest = bare.clamped_view(start=8)
  let rlen = rest.length()
  if rlen >= 2 {
    let c0 = rest.unsafe_get(0)
    let c1 = rest.unsafe_get(1)
    if rlen == 2 || rest.unsafe_get(2) == 45 {
      if c0 == 116 && c1 == 108 {
        return "rounded-tl"
      }
      if c0 == 116 && c1 == 114 {
        return "rounded-tr"
      }
      if c0 == 98 && c1 == 114 {
        return "rounded-br"
      }
      if c0 == 98 && c1 == 108 {
        return "rounded-bl"
      }
      if c0 == 115 && c1 == 115 {
        return "rounded-ss"
      }
      if c0 == 115 && c1 == 101 {
        return "rounded-se"
      }
      if c0 == 101 && c1 == 115 {
        return "rounded-es"
      }
      if c0 == 101 && c1 == 101 {
        return "rounded-ee"
      }
    }
  }
  if rlen >= 1 && (rlen == 1 || rest.unsafe_get(1) == 45) {
    match rest.unsafe_get(0) {
      116 => return "rounded-t"
      114 => return "rounded-r"
      98 => return "rounded-b"
      108 => return "rounded-l"
      115 => return "rounded-s"
      101 => return "rounded-e"
      _ => ()
    }
  }
  "rounded"
}

///|
fn is_shadow_size_rest(rest : StringView) -> Bool {
  match rest {
    "" | "2xs" | "xs" | "sm" | "md" | "lg" | "xl" | "2xl" | "none" | "inner" =>
      true
    _ =>
      rest.has_prefix("(") ||
      (rest.has_prefix("[") && !is_arbitrary_color_view(rest))
  }
}

///|
fn is_inset_shadow_size_rest(rest : StringView) -> Bool {
  match rest {
    "2xs" | "xs" | "sm" | "none" => true
    _ =>
      rest.has_prefix("(") ||
      (rest.has_prefix("[") && !is_arbitrary_color_view(rest))
  }
}

///|
fn strip_important_view(body : StringView) -> (StringView, Bool) {
  let len = body.length()
  if len > 1 && body.unsafe_get(0) == 33 {
    (body.clamped_view(start=1), true)
  } else if len > 1 && body.unsafe_get(len - 1) == 33 {
    (body.clamped_view(end=len - 1), true)
  } else {
    (body, false)
  }
}
