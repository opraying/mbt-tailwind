/// - **Overlay**: builder-values — Conflict-group family classification and shorthand-vs-longhand superseding tables.

///|
fn text_size(rest : String) -> Bool {
  let base = match rest.split_once("/") {
    Some((b, _)) => b.to_owned()
    None => rest
  }
  base == "xs" ||
  base == "sm" ||
  base == "base" ||
  base == "lg" ||
  base == "xl" ||
  base == "2xl" ||
  base == "3xl" ||
  base == "4xl" ||
  base == "5xl" ||
  base == "6xl" ||
  base == "7xl" ||
  base == "8xl" ||
  base == "9xl" ||
  base.has_prefix("(length:") ||
  base.has_prefix("[length:")
}

///|
fn family_prefixes() -> Array[String] {
  [
    "pointer-events", "translate-x", "translate-y", "translate-z", "perspective",
    "arc-start", "arc-sweep", "arc-width", "grid-cols", "grid-rows", "auto-cols",
    "auto-rows", "col-start", "row-start", "rotate-x", "rotate-y", "col-span", "row-span",
    "backface", "tracking", "inset-x", "inset-y", "scale-x", "scale-y", "col-end",
    "row-end", "justify", "opacity", "leading", "origin", "bottom", "rotate", "shrink",
    "min-w", "min-h", "max-w", "max-h", "items", "inset", "basis", "right", "start",
    "scale", "left", "grow", "gap", "top", "end", "px", "py", "pt", "pr", "pb", "pl",
    "ps", "pe", "mx", "my", "mt", "mr", "mb", "ml", "ms", "me", "z", "w", "h", "p",
    "m",
  ]
}

///|
fn supersede(family : String) -> Array[String] {
  match family {
    "size" => ["w", "h"]
    "w" => ["size"]
    "h" => ["size"]
    "p" => ["px", "py", "pt", "pr", "pb", "pl", "ps", "pe"]
    "px" => ["pr", "pl"]
    "py" => ["pt", "pb"]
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
      ["border-x", "border-y", "border-t", "border-r", "border-b", "border-l"]
    "border-x" => ["border-r", "border-l"]
    "border-y" => ["border-t", "border-b"]
    "border-color" =>
      [
        "border-x-color", "border-y-color", "border-t-color", "border-r-color", "border-b-color",
        "border-l-color",
      ]
    "border-x-color" => ["border-r-color", "border-l-color"]
    "border-y-color" => ["border-t-color", "border-b-color"]
    "rounded" =>
      [
        "rounded-t", "rounded-r", "rounded-b", "rounded-l", "rounded-tl", "rounded-tr",
        "rounded-br", "rounded-bl",
      ]
    "rounded-t" => ["rounded-tl", "rounded-tr"]
    "rounded-r" => ["rounded-tr", "rounded-br"]
    "rounded-b" => ["rounded-br", "rounded-bl"]
    "rounded-l" => ["rounded-tl", "rounded-bl"]
    _ => []
  }
}

///|
fn slice_from(s : String, n : Int32) -> String {
  if n >= s.length() {
    ""
  } else {
    s.clamped_view(start=n).to_owned()
  }
}

///|
fn matches_family_prefix(s : String, p : String) -> Bool {
  s == p || s.has_prefix(p + "-")
}

///|
fn ring_width(bare : String) -> Bool {
  bare == "ring" ||
  bare.has_prefix("ring-0") ||
  bare.has_prefix("ring-1") ||
  bare.has_prefix("ring-2") ||
  bare.has_prefix("ring-4") ||
  bare.has_prefix("ring-8") ||
  (bare.has_prefix("ring-[") && !bare.has_prefix("ring-[#"))
}

///|
/// `rounded`, or `rounded-<side or corner>` for a side / corner utility.
fn rounded_family(bare : String) -> String {
  let rest = slice_from(bare, 8)
  for side in ["tl", "tr", "br", "bl", "t", "r", "b", "l"] {
    if rest == side || rest.has_prefix(side + "-") {
      return "rounded-" + side
    }
  }
  "rounded"
}

///|
/// A border width part: none (1px), a step, or an arbitrary non-color length.
fn border_width_part(part : String) -> Bool {
  part.length() == 0 ||
  part == "0" ||
  part == "2" ||
  part == "4" ||
  part == "8" ||
  part.has_prefix("(length:") ||
  (part.has_prefix("[") && !part.has_prefix("[#"))
}

///|
fn shadow_size(bare : String) -> Bool {
  bare == "shadow" ||
  bare == "shadow-2xs" ||
  bare == "shadow-xs" ||
  bare == "shadow-sm" ||
  bare == "shadow-md" ||
  bare == "shadow-lg" ||
  bare == "shadow-xl" ||
  bare == "shadow-2xl" ||
  bare == "shadow-none" ||
  bare == "shadow-inner" ||
  bare.has_prefix("shadow-(") ||
  (bare.has_prefix("shadow-[") && !bare.has_prefix("shadow-[#"))
}

///|
fn border_side(rest : String) -> String? {
  if rest.length() == 0 {
    return None
  }
  let c = rest.clamped_view(end=1).to_owned()
  if !(c == "x" || c == "y" || c == "t" || c == "r" || c == "b" || c == "l") {
    return None
  }
  if rest.length() == 1 || slice_from(rest, 1).has_prefix("-") {
    Some(c)
  } else {
    None
  }
}

///|
fn strip_important_body(body : String) -> String {
  if body.has_prefix("!") && body.length() > 1 {
    slice_from(body, 1)
  } else if body.has_suffix("!") && body.length() > 1 {
    body.clamped_view(end=body.length() - 1).to_owned()
  } else {
    body
  }
}

///|
fn body_family(body : String) -> String {
  let unmarked = strip_important_body(body)
  let bare = if unmarked.has_prefix("-") {
    slice_from(unmarked, 1)
  } else {
    unmarked
  }
  if bare.has_prefix("bg-gradient-to-") ||
    bare.has_prefix("bg-linear-") ||
    bare.has_prefix("bg-radial") ||
    bare.has_prefix("bg-conic") {
    return "bg-gradient"
  }
  if bare.has_prefix("inset-shadow") {
    return "inset-shadow"
  }
  if bare == "inline-flex" ||
    bare == "flex" ||
    bare == "block" ||
    bare == "inline-block" ||
    bare == "inline" ||
    bare == "grid" ||
    bare == "inline-grid" ||
    bare == "hidden" ||
    bare == "contents" ||
    bare == "flow-root" ||
    bare == "table" ||
    bare == "table-row" ||
    bare == "table-cell" {
    return "display"
  }
  if bare == "static" ||
    bare == "relative" ||
    bare == "absolute" ||
    bare == "fixed" ||
    bare == "sticky" {
    return "position"
  }
  if bare == "border" {
    return "border"
  }
  if bare == "divide-x" || bare.has_prefix("divide-x-") {
    return "divide-x"
  }
  if bare == "divide-y" || bare.has_prefix("divide-y-") {
    return "divide-y"
  }
  if bare.has_prefix("divide-") {
    return "divide-color"
  }
  if bare == "rtl" || bare == "ltr" {
    return "direction"
  }
  if bare.has_prefix("self-") {
    return "self"
  }
  if bare == "flex-row" ||
    bare == "flex-col" ||
    bare == "flex-row-reverse" ||
    bare == "flex-col-reverse" {
    return "flex-dir"
  }
  if bare == "flex-wrap" || bare == "flex-nowrap" || bare == "flex-wrap-reverse" {
    return "flex-wrap"
  }
  if bare == "grow" || bare.has_prefix("grow-") {
    return "grow"
  }
  if bare == "shrink" || bare.has_prefix("shrink-") {
    return "shrink"
  }
  if bare == "font-thin" ||
    bare == "font-extralight" ||
    bare == "font-light" ||
    bare == "font-normal" ||
    bare == "font-medium" ||
    bare == "font-semibold" ||
    bare == "font-bold" ||
    bare == "font-extrabold" ||
    bare == "font-black" {
    return "font-weight"
  }
  if bare == "font-sans" ||
    bare == "font-mono" ||
    bare == "font-serif" ||
    bare == "font-display" {
    return "font-family"
  }
  if bare == "flex-1" ||
    bare == "flex-auto" ||
    bare == "flex-initial" ||
    bare == "flex-none" {
    return "flex-basis"
  }
  if bare == "truncate" ||
    bare == "text-ellipsis" ||
    bare == "text-clip" ||
    bare == "overflow-ellipsis" {
    return "truncate"
  }
  if bare.has_prefix("whitespace-") {
    return "whitespace"
  }
  if bare.has_prefix("animate-") {
    return "animate"
  }
  if bare == "glass" || bare.has_prefix("glass-") {
    return "glass"
  }
  if bare == "backdrop-blur" || bare.has_prefix("backdrop-blur-") {
    return "backdrop-blur"
  }
  if bare == "blur" || bare.has_prefix("blur-") {
    return "blur"
  }
  if bare.has_prefix("aspect-") {
    return "aspect"
  }
  if bare.has_prefix("size-") {
    return "size"
  }
  if bare.has_prefix("place-items-") {
    return "place-items"
  }
  if bare == "underline" || bare == "no-underline" {
    return "underline"
  }
  if bare == "line-through" || bare == "no-line-through" {
    return "line-through"
  }
  if bare == "italic" || bare == "not-italic" {
    return "font-style"
  }
  if bare == "uppercase" ||
    bare == "lowercase" ||
    bare == "capitalize" ||
    bare == "normal-case" {
    return "text-transform"
  }
  if bare.has_prefix("line-clamp-") {
    return "line-clamp"
  }
  if ring_width(bare) {
    return "ring-width"
  }
  if bare == "ring-inset" {
    return "ring-inset"
  }
  if bare.has_prefix("ring-offset-") {
    return "ring-offset"
  }
  if bare.has_prefix("ring-") {
    return "ring-color"
  }
  if bare.has_prefix("pointer-events-") {
    return "pointer-events"
  }
  if bare.has_prefix("overflow-x-") {
    return "overflow-x"
  }
  if bare.has_prefix("overflow-y-") {
    return "overflow-y"
  }
  if bare.has_prefix("overflow-") {
    return "overflow"
  }
  if bare.has_prefix("tracking-") {
    return "tracking"
  }
  if bare == "rounded" || bare.has_prefix("rounded-") {
    return rounded_family(bare)
  }
  if bare.has_prefix("corner-") {
    return "corner-curve"
  }
  if shadow_size(bare) {
    return "shadow"
  }
  if bare.has_prefix("shadow-") {
    return "shadow-color"
  }
  if bare.has_prefix("bg-") {
    return "bg"
  }
  if bare.has_prefix("from-") {
    return "from"
  }
  if bare.has_prefix("via-") {
    return "via"
  }
  if bare.has_prefix("to-") {
    return "to"
  }
  if bare.has_prefix("text-") {
    let rest = slice_from(bare, 5)
    if rest == "left" ||
      rest == "center" ||
      rest == "right" ||
      rest == "start" ||
      rest == "end" ||
      rest == "justify" {
      return "text-align"
    }
    if text_size(rest) {
      return "text-size"
    }
    return "text-color"
  }
  if bare.has_prefix("space-x-") || bare.has_prefix("gap-x-") {
    return "gap-x"
  }
  if bare.has_prefix("space-y-") || bare.has_prefix("gap-y-") {
    return "gap-y"
  }
  if bare.has_prefix("border-") {
    let rest = slice_from(bare, 7)
    match border_side(rest) {
      Some(side) => {
        let part = slice_from(rest, 2)
        return if border_width_part(part) {
          "border-" + side
        } else {
          "border-" + side + "-color"
        }
      }
      None => ()
    }
    if rest == "solid" ||
      rest == "dashed" ||
      rest == "dotted" ||
      rest == "double" ||
      rest == "hidden" ||
      rest == "none" {
      return "border-style"
    }
    if border_width_part(rest) {
      return "border"
    }
    return "border-color"
  }
  if bare.has_prefix("leading-") {
    return "leading"
  }
  for prefix in family_prefixes() {
    if matches_family_prefix(bare, prefix) {
      return prefix
    }
  }
  bare
}
