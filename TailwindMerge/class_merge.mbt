/// - **Overlay**: builder-values — Zero-alloc `StringView`-scanning conflict-group Tailwind class deduplication preserving variant prefixes and important modifiers.

///|
fn is_ws_cu(cu : UInt16) -> Bool {
  cu == 32 || cu == 9 || cu == 10 || cu == 13
}

///|
/// Split a Tailwind token `StringView` into `(variant_prefix, utility_body)` respecting `[...]` and `(...)`.
fn split_prefix_body_view(token : StringView) -> (StringView, StringView) {
  let len = token.length()
  let mut depth = 0
  let mut last_colon = -1
  let mut i = 0
  while i < len {
    let cu = token.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 58 && depth == 0 {
      last_colon = i
    }
    i = i + 1
  }
  if last_colon < 0 {
    ("", token)
  } else {
    (
      token.clamped_view(end=last_colon),
      token.clamped_view(start=last_colon + 1),
    )
  }
}

///|
/// Canonicalize compound variant prefixes (`hover:md` and `md:hover` -> `hover:md:`)
/// so differently ordered equivalent variant chains deduplicate properly.
fn canonicalize_prefix_colon(prefix : StringView) -> String {
  let len = prefix.length()
  if len == 0 {
    return ""
  }
  // Fast path: single variant (no top-level colon)
  let mut depth = 0
  let mut has_colon = false
  for i = 0; i < len; i = i + 1 {
    let cu = prefix.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 58 && depth == 0 {
      has_colon = true
      break
    }
  }
  if !has_colon {
    return prefix.to_owned() + ":"
  }
  let segs : Array[String] = []
  let mut seg_start = 0
  depth = 0
  for i = 0; i < len; i = i + 1 {
    let cu = prefix.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 58 && depth == 0 {
      segs.push(prefix.clamped_view(start=seg_start, end=i).to_owned())
      seg_start = i + 1
    }
  }
  segs.push(prefix.clamped_view(start=seg_start).to_owned())
  segs.sort_by(fn(a, b) { a.compare(b) })
  segs.join(":") + ":"
}

///|
fn merge_into(
  input : StringView,
  kept : Array[StringView?],
  index : Map[String, (Int32, Bool)],
) -> Unit {
  let len = input.length()
  let mut i = 0
  while i < len {
    while i < len && is_ws_cu(input.unsafe_get(i)) {
      i = i + 1
    }
    if i >= len {
      break
    }
    let start = i
    while i < len && !is_ws_cu(input.unsafe_get(i)) {
      i = i + 1
    }
    let token = input.clamped_view(start~, end=i)
    let (prefix, body) = split_prefix_body_view(token)
    let (_, incoming) = strip_important_view(body)
    let (family, has_text_lh) = body_family_view(body)
    let has_prefix = prefix.length() > 0
    let prefix_colon = if has_prefix {
      canonicalize_prefix_colon(prefix)
    } else {
      ""
    }
    let key = if has_prefix { prefix_colon + family } else { family }
    let mut blocked = false
    match index.get(key) {
      None => ()
      Some((at, important)) =>
        if important && !incoming {
          blocked = true
        } else {
          kept[at] = None
          ignore(index.remove(key))
        }
    }
    if !blocked {
      let sup = supersede(family, has_text_lh)
      if sup.length() > 0 {
        for other in sup {
          let other_key = if has_prefix { prefix_colon + other } else { other }
          match index.get(other_key) {
            None => ()
            Some((at, important)) =>
              if important && !incoming {
                blocked = true
                break
              } else {
                kept[at] = None
                ignore(index.remove(other_key))
              }
          }
        }
      }
    }
    if !blocked {
      index.set(key, (kept.length(), incoming))
      kept.push(Some(token))
    }
  }
}

///|
fn join_kept(kept : Array[StringView?]) -> String {
  let buf = StringBuilder()
  let mut first = true
  for item in kept {
    match item {
      Some(sv) => {
        if !first {
          buf.write_char(' ')
        }
        buf.write_view(sv)
        first = false
      }
      None => ()
    }
  }
  buf.to_string()
}

///|
/// Deduplicate conflicting Tailwind utility classes in a whitespace-separated string.
/// Later tokens win within the same variant prefix and conflict group.
/// An earlier `!utility` or `utility!` important token is preserved over a later plain utility.
pub fn cn_merge(input : StringView) -> String {
  if input.length() == 0 {
    return ""
  }
  let kept : Array[StringView?] = []
  let index : Map[String, (Int32, Bool)] = Map([])
  merge_into(input, kept, index)
  if kept.length() == 0 {
    return ""
  }
  join_kept(kept)
}

///|
/// Concatenate and deduplicate conflicting Tailwind utility classes across multiple strings.
pub fn cn_merge_all(inputs : ArrayView[String]) -> String {
  if inputs.length() == 0 {
    return ""
  }
  let kept : Array[StringView?] = []
  let index : Map[String, (Int32, Bool)] = Map([])
  for chunk in inputs {
    if chunk.length() > 0 {
      merge_into(chunk, kept, index)
    }
  }
  if kept.length() == 0 {
    return ""
  }
  join_kept(kept)
}
