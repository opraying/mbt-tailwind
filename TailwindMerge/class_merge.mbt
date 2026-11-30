/// - **Overlay**: builder-values — Conflict-group Tailwind class list deduplication preserving variant prefixes and important modifiers.

///|
fn is_ws(c : Char) -> Bool {
  c == ' ' || c == '\t' || c == '\n' || c == '\r'
}

///|
fn split_ws(s : StringView) -> Array[String] {
  let out : Array[String] = []
  let src = s.to_owned()
  let mut start = -1
  let mut i = 0
  for c in src {
    if is_ws(c) {
      if start >= 0 {
        out.push(src.clamped_view(start~, end=i).to_owned())
        start = -1
      }
    } else if start < 0 {
      start = i
    }
    i = i + 1
  }
  if start >= 0 {
    out.push(src.clamped_view(start~).to_owned())
  }
  out
}

///|
/// Split a Tailwind token into `(variant_prefix, utility_body)` respecting `[...]` and `(...)`.
fn split_prefix_body(token : String) -> (String, String) {
  let mut depth = 0
  let mut last_colon = -1
  let mut i = 0
  for c in token {
    if c == '[' || c == '(' {
      depth = depth + 1
    } else if c == ']' || c == ')' {
      if depth > 0 {
        depth = depth - 1
      }
    } else if c == ':' && depth == 0 {
      last_colon = i
    }
    i = i + 1
  }
  if last_colon < 0 {
    ("", token)
  } else {
    (
      token.clamped_view(end=last_colon).to_owned(),
      token.clamped_view(start=last_colon + 1).to_owned(),
    )
  }
}

///|
fn body_is_important(body : String) -> Bool {
  (body.has_prefix("!") && body.length() > 1) ||
  (body.has_suffix("!") && body.length() > 1)
}

///|
fn merge_tokens(tokens : Array[String]) -> String {
  let kept : Array[String?] = []
  let index : Map[String, (Int32, Bool)] = Map([])
  for token in tokens {
    let (prefix, body) = split_prefix_body(token)
    let family = body_family(body)
    let key = if prefix.length() > 0 { prefix + ":" + family } else { family }
    let incoming = body_is_important(body)
    let mut blocked = false
    fn drop(other : String) -> Unit {
      let other_key = if prefix.length() > 0 {
        prefix + ":" + other
      } else {
        other
      }
      match index.get(other_key) {
        None => ()
        Some((at, important)) =>
          if important && !incoming {
            blocked = true
          } else {
            kept[at] = None
            ignore(index.remove(other_key))
          }
      }
    }
    drop(family)
    if !blocked {
      for other in supersede(family) {
        drop(other)
      }
    }
    if !blocked {
      index.set(key, (kept.length(), incoming))
      kept.push(Some(token))
    }
  }
  let out : Array[String] = []
  for t in kept {
    match t {
      Some(s) => out.push(s)
      None => ()
    }
  }
  out.join(" ")
}

///|
/// Deduplicate conflicting Tailwind utility classes in a whitespace-separated string.
/// Later tokens win within the same variant prefix and conflict group.
/// An earlier `!utility` or `utility!` important token is preserved over a later plain utility.
pub fn cn_merge(input : StringView) -> String {
  let tokens = split_ws(input)
  if tokens.length() == 0 {
    return ""
  }
  merge_tokens(tokens)
}

///|
/// Concatenate and deduplicate conflicting Tailwind utility classes across multiple strings.
pub fn cn_merge_all(inputs : ArrayView[String]) -> String {
  let tokens : Array[String] = []
  for chunk in inputs {
    for tok in split_ws(chunk) {
      tokens.push(tok)
    }
  }
  if tokens.length() == 0 {
    return ""
  }
  merge_tokens(tokens)
}
