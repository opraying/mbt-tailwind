/// - **Overlay**: builder-values — Tailwind v4 compound variant parser (`hover:`, `dark:`, `@container`, `group-*`, `peer-*`, `*:`, `**:`, `not-*`, `has-*`, `in-*`, `nth-*`, `starting:`, `print:`, arbitrary `[&>*]:` / `[@supports(...)]:`).

///|
fn parse_state_bit_for_rel(state_part : StringView) -> (UInt32, Int32)? {
  match state_part {
    "hover" => Some((TW_STATE_HOVERED, 34))
    "active" => Some((TW_STATE_PRESSED, 37))
    "focus" => Some((TW_STATE_FOCUSED, 35))
    "focus-visible" => Some((TW_STATE_FOCUS_VISIBLE, 36))
    "focus-within" => Some((TW_STATE_FOCUS_WITHIN, 33))
    "disabled" => Some((TW_STATE_DISABLED, 39))
    "selected" => Some((TW_STATE_SELECTED, 32))
    "checked" => Some((TW_STATE_CHECKED, 30))
    "indeterminate" => Some((TW_STATE_INDETERMINATE, 31))
    "expanded" => Some((TW_STATE_EXPANDED, 42))
    "invalid" => Some((TW_STATE_INVALID, 43))
    "open" => Some((TW_STATE_OPEN, 46))
    "empty" => Some((TW_STATE_EMPTY, 25))
    "required" => Some((TW_STATE_REQUIRED, 26))
    "read-only" => Some((TW_STATE_READ_ONLY, 27))
    "placeholder-shown" => Some((TW_STATE_PLACEHOLDER_SHOWN, 28))
    "autofill" => Some((TW_STATE_AUTOFILL, 29))
    "inert" => Some((TW_STATE_INERT, 40))
    _ => None
  }
}

///|
fn variant_pseudo_for_simple(name : StringView) -> String? {
  match name {
    "hover" => Some(":hover")
    "focus" => Some(":focus")
    "focus-visible" => Some(":focus-visible")
    "focus-within" => Some(":focus-within")
    "active" => Some(":active")
    "checked" => Some(":checked")
    "indeterminate" => Some(":indeterminate")
    "disabled" => Some(":disabled")
    "enabled" => Some(":enabled")
    "empty" => Some(":empty")
    "required" => Some(":required")
    "optional" => Some(":optional")
    "read-only" => Some(":read-only")
    "placeholder-shown" => Some(":placeholder-shown")
    "autofill" => Some(":autofill")
    "valid" => Some(":valid")
    "invalid" => Some(":invalid")
    "visited" => Some(":visited")
    "target" => Some(":target")
    "default" => Some(":default")
    "first" => Some(":first-child")
    "last" => Some(":last-child")
    "only" => Some(":only-child")
    "odd" => Some(":nth-child(odd)")
    "even" => Some(":nth-child(even)")
    "open" => Some(":is([open], :popover-open, [data-open])")
    "inert" => Some(":is([inert], [inert] *)")
    "expanded" | "aria-expanded" => Some("[aria-expanded=\"true\"]")
    "selected" | "aria-selected" => Some("[aria-selected=\"true\"]")
    "aria-checked" => Some("[aria-checked=\"true\"]")
    "aria-pressed" => Some("[aria-pressed=\"true\"]")
    "busy" | "aria-busy" => Some("[aria-busy=\"true\"]")
    "aria-invalid" => Some("[aria-invalid=\"true\"]")
    _ => {
      if name.has_prefix("data-[") && name.has_suffix("]") {
        return unwrap_bracket(name.clamped_view(start=5).to_owned()).map(fn(
          raw,
        ) {
          "[data-\{raw}]"
        })
      }
      if name.has_prefix("data-") && name.length() > 5 {
        let attr = name.clamped_view(start=5).to_owned()
        return Some("[data-\{attr}]")
      }
      if name.has_prefix("aria-[") && name.has_suffix("]") {
        return unwrap_bracket(name.clamped_view(start=5).to_owned()).map(fn(
          raw,
        ) {
          "[aria-\{raw}]"
        })
      }
      if name.has_prefix("[") && name.has_suffix("]") {
        return unwrap_bracket(name.to_owned())
      }
      None
    }
  }
}

///|
fn split_rel_name(rest : String) -> (String, String) {
  let len = rest.length()
  let mut depth = 0
  let mut slash = -1
  let mut i = 0
  while i < len {
    let cu = rest.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 47 && depth == 0 {
      slash = i
    }
    i = i + 1
  }
  if slash < 0 {
    (rest, "")
  } else {
    (
      rest.clamped_view(end=slash).to_owned(),
      rest.clamped_view(start=slash + 1).to_owned(),
    )
  }
}

///|
/// Parse one variant token into `cond` and return its Tailwind v4 `RankKey`.
fn parse_variant(v_view : StringView, cond : VariantCondition) -> RankKey? {
  match v_view {
    "*" => {
      cond.child_scope = 1
      return Some(RankKey::simple(5))
    }
    "**" => {
      cond.child_scope = 2
      return Some(RankKey::simple(6))
    }
    "first" => {
      cond.position = cond.position | TW_POS_FIRST
      return Some(RankKey::simple(20))
    }
    "last" => {
      cond.position = cond.position | TW_POS_LAST
      return Some(RankKey::simple(21))
    }
    "only" => {
      cond.position = cond.position | TW_POS_ONLY
      return Some(RankKey::simple(22))
    }
    "odd" => {
      cond.position = cond.position | TW_POS_ODD
      return Some(RankKey::simple(23))
    }
    "even" => {
      cond.position = cond.position | TW_POS_EVEN
      return Some(RankKey::simple(24))
    }
    "empty" => {
      cond.states = cond.states | TW_STATE_EMPTY
      return Some(RankKey::simple(25))
    }
    "required" => {
      cond.states = cond.states | TW_STATE_REQUIRED
      return Some(RankKey::simple(26))
    }
    "read-only" => {
      cond.states = cond.states | TW_STATE_READ_ONLY
      return Some(RankKey::simple(27))
    }
    "placeholder-shown" => {
      cond.states = cond.states | TW_STATE_PLACEHOLDER_SHOWN
      return Some(RankKey::simple(28))
    }
    "autofill" => {
      cond.states = cond.states | TW_STATE_AUTOFILL
      return Some(RankKey::simple(29))
    }
    "checked" => {
      cond.states = cond.states | TW_STATE_CHECKED
      return Some(RankKey::simple(30))
    }
    "indeterminate" => {
      cond.states = cond.states | TW_STATE_INDETERMINATE
      return Some(RankKey::simple(31))
    }
    "selected" => {
      cond.states = cond.states | TW_STATE_SELECTED
      return Some(RankKey::simple(32))
    }
    "focus-within" => {
      cond.states = cond.states | TW_STATE_FOCUS_WITHIN
      return Some(RankKey::simple(33))
    }
    "hover" => {
      cond.states = cond.states | TW_STATE_HOVERED
      return Some(RankKey::simple(34))
    }
    "focus" => {
      cond.states = cond.states | TW_STATE_FOCUSED
      return Some(RankKey::simple(35))
    }
    "focus-visible" => {
      cond.states = cond.states | TW_STATE_FOCUS_VISIBLE
      return Some(RankKey::simple(36))
    }
    "active" => {
      cond.states = cond.states | TW_STATE_PRESSED
      return Some(RankKey::simple(37))
    }
    "enabled" => {
      cond.not_states = cond.not_states | TW_STATE_DISABLED
      return Some(RankKey::simple(38))
    }
    "disabled" => {
      cond.states = cond.states | TW_STATE_DISABLED
      return Some(RankKey::simple(39))
    }
    "inert" => {
      cond.states = cond.states | TW_STATE_INERT
      return Some(RankKey::simple(40))
    }
    "busy" | "aria-busy" => {
      cond.states = cond.states | TW_STATE_BUSY
      return Some(RankKey::simple(40))
    }
    "aria-checked" => {
      cond.states = cond.states | TW_STATE_CHECKED
      return Some(RankKey::simple(41))
    }
    "expanded" | "aria-expanded" => {
      cond.states = cond.states | TW_STATE_EXPANDED
      return Some(RankKey::simple(42))
    }
    "invalid" | "aria-invalid" => {
      cond.states = cond.states | TW_STATE_INVALID
      return Some(RankKey::simple(43))
    }
    "aria-pressed" => {
      cond.states = cond.states | TW_STATE_ARIA_PRESSED
      return Some(RankKey::simple(44))
    }
    "aria-selected" => {
      cond.states = cond.states | TW_STATE_SELECTED
      return Some(RankKey::simple(45))
    }
    "open" => {
      cond.states = cond.states | TW_STATE_OPEN
      return Some(RankKey::simple(46))
    }
    "valid" => {
      cond.extra_pseudos.push(":valid")
      return Some(RankKey::simple(26))
    }
    "optional" => {
      cond.extra_pseudos.push(":optional")
      return Some(RankKey::simple(26))
    }
    "default" => {
      cond.extra_pseudos.push(":default")
      return Some(RankKey::simple(26))
    }
    "visited" => {
      cond.extra_pseudos.push(":visited")
      return Some(RankKey::simple(26))
    }
    "target" => {
      cond.extra_pseudos.push(":target")
      return Some(RankKey::simple(26))
    }
    "user-valid" => {
      cond.extra_pseudos.push(":user-valid")
      return Some(RankKey::simple(26))
    }
    "user-invalid" => {
      cond.extra_pseudos.push(":user-invalid")
      return Some(RankKey::simple(26))
    }
    "in-range" => {
      cond.extra_pseudos.push(":in-range")
      return Some(RankKey::simple(26))
    }
    "out-of-range" => {
      cond.extra_pseudos.push(":out-of-range")
      return Some(RankKey::simple(26))
    }
    "popover-open" => {
      cond.extra_pseudos.push(":popover-open")
      return Some(RankKey::simple(46))
    }
    "before" => {
      cond.extra_pseudos.push("::before")
      return Some(RankKey::simple(12))
    }
    "after" => {
      cond.extra_pseudos.push("::after")
      return Some(RankKey::simple(13))
    }
    "placeholder" => {
      cond.extra_pseudos.push("::placeholder")
      return Some(RankKey::simple(14))
    }
    "selection" => {
      cond.extra_pseudos.push("::selection")
      return Some(RankKey::simple(15))
    }
    "marker" => {
      cond.extra_pseudos.push("::marker")
      return Some(RankKey::simple(16))
    }
    "file" => {
      cond.extra_pseudos.push("::file-selector-button")
      return Some(RankKey::simple(16))
    }
    "backdrop" => {
      cond.extra_pseudos.push("::backdrop")
      return Some(RankKey::simple(16))
    }
    "first-letter" => {
      cond.extra_pseudos.push("::first-letter")
      return Some(RankKey::simple(16))
    }
    "first-line" => {
      cond.extra_pseudos.push("::first-line")
      return Some(RankKey::simple(16))
    }
    "details-content" => {
      cond.extra_pseudos.push("::details-content")
      return Some(RankKey::simple(16))
    }
    "pointer-coarse" => {
      cond.at_rules.push("@media (pointer: coarse)")
      return Some(RankKey::simple(57))
    }
    "pointer-fine" => {
      cond.at_rules.push("@media (pointer: fine)")
      return Some(RankKey::simple(57))
    }
    "any-pointer-coarse" => {
      cond.at_rules.push("@media (any-pointer: coarse)")
      return Some(RankKey::simple(57))
    }
    "any-pointer-fine" => {
      cond.at_rules.push("@media (any-pointer: fine)")
      return Some(RankKey::simple(57))
    }
    "inverted-colors" => {
      cond.at_rules.push("@media (inverted-colors: inverted)")
      return Some(RankKey::simple(57))
    }
    "noscript" => {
      cond.at_rules.push("@media (scripting: none)")
      return Some(RankKey::simple(57))
    }
    "motion-safe" => {
      cond.reduce_motion = Some(false)
      return Some(RankKey::simple(47))
    }
    "motion-reduce" => {
      cond.reduce_motion = Some(true)
      return Some(RankKey::simple(48))
    }
    "contrast-more" => {
      cond.contrast_more = Some(true)
      return Some(RankKey::simple(55))
    }
    "contrast-less" => {
      cond.contrast_more = Some(false)
      return Some(RankKey::simple(56))
    }
    "forced-colors" => {
      cond.forced_colors = true
      return Some(RankKey::simple(57))
    }
    "starting" => {
      cond.starting_style = true
      return Some(RankKey::simple(58))
    }
    "print" => {
      cond.print_media = true
      return Some(RankKey::simple(59))
    }
    "portrait" => {
      cond.landscape = Some(false)
      return Some(RankKey::simple(60))
    }
    "landscape" => {
      cond.landscape = Some(true)
      return Some(RankKey::simple(61))
    }
    "ltr" => {
      cond.rtl = Some(false)
      return Some(RankKey::simple(62))
    }
    "rtl" => {
      cond.rtl = Some(true)
      return Some(RankKey::simple(63))
    }
    "light" => {
      cond.dark = Some(false)
      return Some(RankKey::simple(64))
    }
    "dark" => {
      cond.dark = Some(true)
      return Some(RankKey::simple(64))
    }
    _ => ()
  }
  let v = v_view.to_owned()
  if v.has_prefix("[") && v.has_suffix("]") {
    match unwrap_bracket(v) {
      Some(raw) => {
        let trimmed = raw.trim().to_owned()
        if trimmed.has_prefix("@") {
          cond.at_rules.push(trimmed)
          return Some({ order: 66, unit: 0, value: 0L, name: trimmed, })
        }
        cond.arbitrary_variants.push(trimmed)
        return Some({ order: 65, unit: 0, value: 0L, name: trimmed, })
      }
      None => return None
    }
  }
  if v.has_prefix("supports-[") && v.has_suffix("]") {
    match unwrap_bracket(v.clamped_view(start=9).to_owned()) {
      Some(raw) => {
        let expr = if raw.contains(":") { raw } else { "\{raw}: var(--tw)" }
        cond.at_rules.push("@supports (\{expr})")
        return Some({ order: 65, unit: 0, value: 0L, name: "supports:" + expr, })
      }
      None => return None
    }
  }
  if v.has_prefix("not-supports-[") && v.has_suffix("]") {
    match unwrap_bracket(v.clamped_view(start=13).to_owned()) {
      Some(raw) => {
        let expr = if raw.contains(":") { raw } else { "\{raw}: var(--tw)" }
        cond.at_rules.push("@supports not (\{expr})")
        return Some({
          order: 65,
          unit: 1,
          value: 0L,
          name: "not-supports:" + expr,
        })
      }
      None => return None
    }
  }
  if v.has_prefix("not-") && v.length() > 4 {
    let rest = v_view.clamped_view(start=4)
    match parse_state_bit_for_rel(rest) {
      Some((bit, _)) => cond.not_states = cond.not_states | bit
      None => ()
    }
    match variant_pseudo_for_simple(rest) {
      Some(ps) => {
        cond.extra_pseudos.push(":not(\{ps})")
        return Some({ order: 18, unit: 0, value: 0L, name: ps, })
      }
      None => return None
    }
  }
  if v.has_prefix("has-") && v.length() > 4 {
    let rest = v_view.clamped_view(start=4)
    match variant_pseudo_for_simple(rest) {
      Some(ps) => {
        cond.extra_pseudos.push(":has(\{ps})")
        return Some({ order: 19, unit: 0, value: 0L, name: ps, })
      }
      None => return None
    }
  }
  if v.has_prefix("in-data-[") && v.has_suffix("]") {
    match unwrap_bracket(v.clamped_view(start=8).to_owned()) {
      Some(raw) => {
        let sel = match raw.split_once("=") {
          Some((kk, vv)) =>
            "[data-\{kk.trim().to_owned()}=\"\{vv.trim().to_owned()}\"]"
          None => "[data-\{raw.trim().to_owned()}]"
        }
        cond.ancestor_selectors.push(sel)
        return Some({ order: 3, unit: 1, value: 0L, name: sel, })
      }
      None => return None
    }
  }
  if v.has_prefix("in-data-") && v.length() > 8 {
    let name = v.clamped_view(start=8).to_owned()
    let sel = "[data-\{name}]"
    cond.ancestor_selectors.push(sel)
    return Some({ order: 3, unit: 1, value: 0L, name: sel, })
  }
  if v.has_prefix("in-") && v.length() > 3 {
    let rest = v_view.clamped_view(start=3)
    match variant_pseudo_for_simple(rest) {
      Some(ps) => {
        cond.ancestor_selectors.push(ps)
        return Some({ order: 3, unit: 0, value: 0L, name: ps, })
      }
      None => return None
    }
  }
  if v.has_prefix("nth-last-") && v.length() > 9 {
    let rest = v.clamped_view(start=9).to_owned()
    let expr = if rest.has_prefix("[") && rest.has_suffix("]") {
      match unwrap_bracket(rest) {
        Some(raw) => raw
        None => return None
      }
    } else if rest == "odd" ||
      rest == "even" ||
      parse_bare_nonneg_int(rest) is Some(_) {
      rest
    } else {
      return None
    }
    cond.extra_pseudos.push(":nth-last-child(\{expr})")
    return Some({ order: 24, unit: 2, value: 0L, name: expr, })
  }
  if v.has_prefix("nth-") && v.length() > 4 {
    let rest = v.clamped_view(start=4).to_owned()
    let expr = if rest.has_prefix("[") && rest.has_suffix("]") {
      match unwrap_bracket(rest) {
        Some(raw) => raw
        None => return None
      }
    } else if rest == "odd" ||
      rest == "even" ||
      parse_bare_nonneg_int(rest) is Some(_) {
      rest
    } else {
      return None
    }
    cond.extra_pseudos.push(":nth-child(\{expr})")
    return Some({ order: 24, unit: 1, value: 0L, name: expr, })
  }
  if v.has_prefix("aria-[") && v.has_suffix("]") {
    match unwrap_bracket(v.clamped_view(start=5).to_owned()) {
      Some(raw) => {
        let (k, exp) = match raw.split_once("=") {
          Some((kk, vv)) => (kk.trim().to_owned(), Some(vv.trim().to_owned()))
          None => (raw.trim().to_owned(), None)
        }
        cond.aria_attrs.push((k, exp))
        return Some({ order: 45, unit: 0, value: 0L, name: k, })
      }
      None => return None
    }
  }
  if v.has_prefix("data-[") && v.has_suffix("]") {
    match unwrap_bracket(v.clamped_view(start=5).to_owned()) {
      Some(raw) => {
        let (k, exp) = match raw.split_once("=") {
          Some((kk, vv)) => (kk.trim().to_owned(), Some(vv.trim().to_owned()))
          None => (raw.trim().to_owned(), None)
        }
        cond.data_attrs.push((k, exp))
        return Some({ order: 46, unit: 0, value: 0L, name: k, })
      }
      None => return None
    }
  }
  if v.has_prefix("data-") && v.length() > 5 {
    let name = v.clamped_view(start=5).to_owned()
    cond.data_attrs.push((name, None))
    return Some({ order: 46, unit: 0, value: 0L, name, })
  }
  if v.has_prefix("group-") && v.length() > 6 {
    let rest = v.clamped_view(start=6).to_owned()
    let (state_part, gname) = split_rel_name(rest)
    if state_part.has_prefix("has-") && state_part.length() > 4 {
      let inner = state_part.clamped_view(start=4).to_owned()
      let sel_opt = if inner.has_prefix("[") && inner.has_suffix("]") {
        unwrap_bracket(inner)
      } else {
        variant_pseudo_for_simple(inner)
      }
      match sel_opt {
        Some(sel) => {
          let hsel = ":has(\{sel})"
          cond.group_selectors.push((gname, hsel))
          return Some({
            order: 1,
            unit: 2,
            value: 0L,
            name: gname + ":" + hsel,
          })
        }
        None => return None
      }
    }
    if state_part.has_prefix("[") && state_part.has_suffix("]") {
      match unwrap_bracket(state_part) {
        Some(sel) => {
          cond.group_selectors.push((gname, sel))
          return Some({ order: 1, unit: 1, value: 0L, name: gname + ":" + sel, })
        }
        None => return None
      }
    }
    match parse_state_bit_for_rel(state_part) {
      Some((bit, inner_order)) => {
        match cond.group {
          Some((existing_name, existing_bits)) => {
            if existing_name != gname {
              return None
            }
            cond.group = Some((gname, existing_bits | bit))
          }
          None => cond.group = Some((gname, bit))
        }
        return Some({
          order: 1,
          unit: 0,
          value: inner_order.to_int64(),
          name: gname,
        })
      }
      None => return None
    }
  }
  if v.has_prefix("peer-") && v.length() > 5 {
    let rest = v.clamped_view(start=5).to_owned()
    let (state_part, pname) = split_rel_name(rest)
    if state_part.has_prefix("has-") && state_part.length() > 4 {
      let inner = state_part.clamped_view(start=4).to_owned()
      let sel_opt = if inner.has_prefix("[") && inner.has_suffix("]") {
        unwrap_bracket(inner)
      } else {
        variant_pseudo_for_simple(inner)
      }
      match sel_opt {
        Some(sel) => {
          let hsel = ":has(\{sel})"
          cond.peer_selectors.push((pname, hsel))
          return Some({
            order: 2,
            unit: 2,
            value: 0L,
            name: pname + ":" + hsel,
          })
        }
        None => return None
      }
    }
    if state_part.has_prefix("[") && state_part.has_suffix("]") {
      match unwrap_bracket(state_part) {
        Some(sel) => {
          cond.peer_selectors.push((pname, sel))
          return Some({ order: 2, unit: 1, value: 0L, name: pname + ":" + sel, })
        }
        None => return None
      }
    }
    match parse_state_bit_for_rel(state_part) {
      Some((bit, inner_order)) => {
        match cond.peer {
          Some((existing_name, existing_bits)) => {
            if existing_name != pname {
              return None
            }
            cond.peer = Some((pname, existing_bits | bit))
          }
          None => cond.peer = Some((pname, bit))
        }
        return Some({
          order: 2,
          unit: 0,
          value: inner_order.to_int64(),
          name: pname,
        })
      }
      None => return None
    }
  }
  if v.has_prefix("@") && v.length() > 1 {
    let rest = v.clamped_view(start=1).to_owned()
    let (size_part, container_name) = split_rel_name(rest)
    let (is_max, cname) = match size_part.strip_prefix("max-") {
      Some(n) => (true, n.to_owned())
      None => (false, size_part)
    }
    let cw = match @tokens.container_px(cname) {
      Some(w) => w
      None =>
        match unwrap_bracket(cname) {
          Some(raw) =>
            match parse_css_length_px(raw) {
              Some(w) => w
              None => return None
            }
          None => return None
        }
    }
    let thou = (cw * 1000.0).round().to_int64()
    if container_name.length() > 0 {
      if is_max {
        cond.container_queries.push({
          name: container_name,
          min_width: None,
          max_width: Some(cw),
        })
        return Some({ order: 49, unit: 0, value: -thou, name: container_name, })
      } else {
        cond.container_queries.push({
          name: container_name,
          min_width: Some(cw),
          max_width: None,
        })
        return Some({ order: 49, unit: 1, value: thou, name: container_name, })
      }
    } else if is_max {
      cond.container_max_width = Some(
        match cond.container_max_width {
          Some(cur) => cur.min(cw)
          None => cw
        },
      )
      return Some({ order: 49, unit: 0, value: -thou, name: "", })
    } else {
      cond.container_min_width = Some(
        match cond.container_min_width {
          Some(cur) => cur.max(cw)
          None => cw
        },
      )
      return Some({ order: 49, unit: 1, value: thou, name: "", })
    }
  }
  let (is_max, bname) = match v.strip_prefix("max-") {
    Some(n) => (true, n.to_owned())
    None =>
      match v.strip_prefix("min-") {
        Some(n) => (false, n.to_owned())
        None => (false, v)
      }
  }
  let bw = match @tokens.breakpoint_px(bname) {
    Some(w) => w
    None =>
      match unwrap_bracket(bname) {
        Some(raw) =>
          match parse_css_length_px(raw) {
            Some(w) => w
            None => return None
          }
        None => return None
      }
  }
  let thou = (bw * 1000.0).round().to_int64()
  if is_max {
    cond.max_width = Some(
      match cond.max_width {
        Some(cur) => cur.min(bw)
        None => bw
      },
    )
    Some({ order: 50, unit: 2, value: -thou, name: "", })
  } else {
    cond.min_width = Some(
      match cond.min_width {
        Some(cur) => cur.max(bw)
        None => bw
      },
    )
    Some({ order: 51, unit: 2, value: thou, name: "", })
  }
}
