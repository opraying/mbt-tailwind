/// - **Overlay**: builder-values — Zero-alloc `StringView`-scanning conflict-group Tailwind class deduplication preserving variant prefixes and important modifiers.

///|
fn is_ws_cu(cu : UInt16) -> Bool {
  cu == 32 || cu == 9 || cu == 10 || cu == 13
}

///|
/// Index of the last top-level `:` in `token` (outside `[...]` / `(...)`),
/// or `-1`; the variant prefix is `token[:i]` and the utility body `token[i+1:]`.
fn last_top_level_colon(token : StringView) -> Int32 {
  let len = token.length()
  let mut depth = 0
  let mut last_colon = -1
  for i in 0..<len {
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
  }
  last_colon
}

///|
/// `true` when a `text-size` body carries a `/leading` modifier
/// (`text-lg/7`), which also supersedes `leading-*`.
fn has_text_lh_modifier(body : StringView) -> Bool {
  let unmarked = unmark_important_view(body)
  let bare = if unmarked.length() > 1 && unmarked.unsafe_get(0) == 45 {
    unmarked.clamped_view(start=1)
  } else {
    unmarked
  }
  bare.has_prefix("text-") &&
  find_top_level_slash_cu(bare.clamped_view(start=5)) >= 0
}

///|
/// `true` when a variant prefix chains several variants (`md:hover`).
fn has_top_level_colon(prefix : StringView) -> Bool {
  let mut depth = 0
  for i in 0..<prefix.length() {
    let cu = prefix.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 58 && depth == 0 {
      return true
    }
  }
  false
}

///|
/// Canonicalize a chained variant prefix (`hover:md` and `md:hover` -> `hover:md:`)
/// so differently ordered equivalent variant chains deduplicate properly.
/// Callers pass a non-empty prefix with a top-level `:`; a single variant's
/// canonical form is just `prefix:` and is taken from the token directly.
fn canonicalize_prefix_colon(prefix : StringView) -> String {
  let len = prefix.length()
  let segs : Array[String] = []
  let mut seg_start = 0
  let mut depth = 0
  for i in 0..<len {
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
/// Number of conflict-key hash buckets (power of two).
const MERGE_BUCKETS : Int32 = 64

///|
/// Code unit `i` of the virtual conflict key `canon ++ family`.
#inline
fn key_cu(canon : StringView, family : String, i : Int32) -> Int32 {
  let cl = canon.length()
  if i < cl {
    canon.unsafe_get(i).to_int()
  } else {
    family.unsafe_get(i - cl).to_int()
  }
}

///|
/// Bucket of the virtual conflict key `canon ++ family`, where `canon` is the
/// canonical variant prefix including its trailing `:` (or `""`). Depends only
/// on the concatenated text (length and edge code units), never on where it is
/// split, so it matches the previous `prefix_colon + family` string key.
fn key_bucket(canon : StringView, family : String) -> Int32 {
  let len = canon.length() + family.length()
  if len == 0 {
    return 0
  }
  let h = len * 31 +
    key_cu(canon, family, 0) +
    key_cu(canon, family, len - 1) * 7 +
    (if len > 1 { key_cu(canon, family, len - 2) * 3 } else { 0 })
  h & (MERGE_BUCKETS - 1)
}

///|
/// `canon_a ++ family_a == canon_b ++ family_b` without building either string.
fn key_eq(
  canon_a : StringView,
  family_a : String,
  canon_b : StringView,
  family_b : String,
) -> Bool {
  let len = canon_a.length() + family_a.length()
  if len != canon_b.length() + family_b.length() {
    return false
  }
  if canon_a.length() == canon_b.length() {
    return canon_a == canon_b &&
      (physical_equal(family_a, family_b) || family_a == family_b)
  }
  for i in 0..<len {
    if key_cu(canon_a, family_a, i) != key_cu(canon_b, family_b, i) {
      return false
    }
  }
  true
}

///|
/// Merge state shared by `cn_merge` / `cn_merge_all`: a small chained hash
/// table over the kept tokens, keyed by the virtual conflict key
/// `canon ++ family` (the string the previous implementation allocated and
/// stored in a `Map`). `meta[i]` packs `(next + 1) << 2 | important << 1 | alive`;
/// dropped tokens stay in their chain with `alive` cleared.
priv struct MergeState {
  kept : Array[StringView]
  canon : Array[StringView]
  family : Array[String]
  meta : Array[Int32]
  head : FixedArray[Int32]
  mut live : Int32
}

///|
fn MergeState::new(tokens : Int32) -> MergeState {
  {
    kept: Array(capacity=tokens),
    canon: Array(capacity=tokens),
    family: Array(capacity=tokens),
    meta: Array(capacity=tokens),
    head: FixedArray::make(MERGE_BUCKETS, -1),
    live: 0,
  }
}

///|
/// Position of the live kept token whose key is `canon ++ family`, or `-1`.
fn MergeState::find(
  self : MergeState,
  canon : StringView,
  family : String,
  bucket : Int32,
) -> Int32 {
  let mut j = self.head.unsafe_get(bucket)
  while j >= 0 {
    let m = self.meta.unsafe_get(j)
    if (m & 1) != 0 &&
      key_eq(self.canon.unsafe_get(j), self.family.unsafe_get(j), canon, family) {
      return j
    }
    j = (m >> 2) - 1
  }
  -1
}

///|
#inline
fn MergeState::is_important_at(self : MergeState, at : Int32) -> Bool {
  (self.meta.unsafe_get(at) & 2) != 0
}

///|
fn MergeState::drop_at(self : MergeState, at : Int32) -> Unit {
  self.meta.unsafe_set(at, self.meta.unsafe_get(at) & -2)
  self.live = self.live - 1
}

///|
fn MergeState::push(
  self : MergeState,
  token : StringView,
  canon : StringView,
  family : String,
  bucket : Int32,
  important : Bool,
) -> Unit {
  let at = self.kept.length()
  self.kept.push(token)
  self.canon.push(canon)
  self.family.push(family)
  self.meta.push(
    ((self.head.unsafe_get(bucket) + 1) << 2) |
    (if important { 2 } else { 0 }) |
    1,
  )
  self.head.unsafe_set(bucket, at)
  self.live = self.live + 1
}

///|
fn merge_into(input : StringView, st : MergeState) -> Unit {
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
    let colon = last_top_level_colon(token)
    let body = if colon >= 0 {
      token.clamped_view(start=colon + 1)
    } else {
      token
    }
    // Canonical variant prefix with its trailing `:`: the token's own
    // `prefix:` for a single variant, sorted segments for a chain.
    let canon : StringView = if colon <= 0 {
      ""
    } else {
      let prefix = token.clamped_view(end=colon)
      if has_top_level_colon(prefix) {
        canonicalize_prefix_colon(prefix)
      } else {
        token.clamped_view(end=colon + 1)
      }
    }
    let incoming = is_important_view(body)
    let family = body_family(body)
    let bucket = key_bucket(canon, family)
    let found = st.find(canon, family, bucket)
    if found >= 0 {
      if @TailwindKernel.merge_blocked(st.is_important_at(found), incoming) {
        // An earlier important utility blocks this plain one.
        continue
      }
      st.drop_at(found)
    }
    let sup = supersede(
      family,
      family == "text-size" && has_text_lh_modifier(body),
    )
    for k in 0..<sup.length() {
      let other_family = sup[k]
      let other_bucket = key_bucket(canon, other_family)
      if st.head.unsafe_get(other_bucket) < 0 {
        continue
      }
      let other = st.find(canon, other_family, other_bucket)
      if other >= 0 &&
        !@TailwindKernel.merge_blocked(st.is_important_at(other), incoming) {
        st.drop_at(other)
      }
    }
    st.push(token, canon, family, bucket, incoming)
  }
}

///|
fn join_kept(st : MergeState, size_hint : Int32) -> String {
  let buf = StringBuilder(capacity=size_hint)
  let mut first = true
  for i in 0..<st.kept.length() {
    if (st.meta.unsafe_get(i) & 1) != 0 {
      if !first {
        buf.write_char(' ')
      }
      buf.write_view(st.kept.unsafe_get(i))
      first = false
    }
  }
  buf.to_string()
}

///|
/// Number of whitespace-separated tokens in `input` (`-1` when `input` is
/// one token with no whitespace at all).
fn count_tokens(input : StringView) -> Int32 {
  let mut n = 0
  let mut in_token = false
  let mut saw_ws = false
  for i in 0..<input.length() {
    if is_ws_cu(input.unsafe_get(i)) {
      in_token = false
      saw_ws = true
    } else if !in_token {
      in_token = true
      n = n + 1
    }
  }
  if saw_ws {
    n
  } else {
    -1
  }
}

///|
/// Deduplicate conflicting Tailwind utility classes in a whitespace-separated string.
/// Later tokens win within the same variant prefix and conflict group.
/// An earlier `!utility` or `utility!` important token is preserved over a later plain utility.
pub fn cn_merge(input : StringView) -> String {
  if input.length() == 0 {
    return ""
  }
  // A lone token can never conflict with anything: it is the result.
  let tokens = count_tokens(input)
  if tokens < 0 {
    return input.to_owned()
  }
  if tokens == 0 {
    return ""
  }
  let st = MergeState::new(tokens)
  merge_into(input, st)
  if st.live == 0 {
    return ""
  }
  join_kept(st, input.length())
}

///|
/// Concatenate and deduplicate conflicting Tailwind utility classes across multiple strings.
pub fn cn_merge_all(inputs : ArrayView[String]) -> String {
  if inputs.length() == 0 {
    return ""
  }
  let mut tokens = 0
  for i in 0..<inputs.length() {
    tokens = tokens + inputs[i].length() / 4 + 1
  }
  let st = MergeState::new(tokens)
  let mut total = 0
  for i in 0..<inputs.length() {
    let chunk = inputs[i]
    if chunk.length() > 0 {
      merge_into(chunk, st)
      total = total + chunk.length() + 1
    }
  }
  if st.live == 0 {
    return ""
  }
  join_kept(st, total)
}
