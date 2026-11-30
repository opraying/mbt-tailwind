/// - **Overlay**: builder-values — Tailwind v4 compound variant parser (`hover:`, `dark:`, `@container`, `group-*`, `peer-*`, `data-[...]`, `aria-[...]`, breakpoints).

///|
fn parse_state_bit_for_rel(state_part : String) -> (UInt32, Int32)? {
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
    _ => None
  }
}

///|
fn split_rel_name(rest : String) -> (String, String) {
  let mut depth = 0
  let mut slash = -1
  let mut i = 0
  for c in rest {
    if c == '[' || c == '(' {
      depth = depth + 1
    } else if c == ']' || c == ')' {
      if depth > 0 {
        depth = depth - 1
      }
    } else if c == '/' && depth == 0 {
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
fn parse_variant(v : String, cond : VariantCondition) -> RankKey? {
  match v {
    "first" => {
      cond.position = cond.position | TW_POS_FIRST
      Some(RankKey::simple(20))
    }
    "last" => {
      cond.position = cond.position | TW_POS_LAST
      Some(RankKey::simple(21))
    }
    "only" => {
      cond.position = cond.position | TW_POS_ONLY
      Some(RankKey::simple(22))
    }
    "odd" => {
      cond.position = cond.position | TW_POS_ODD
      Some(RankKey::simple(23))
    }
    "even" => {
      cond.position = cond.position | TW_POS_EVEN
      Some(RankKey::simple(24))
    }
    "checked" => {
      cond.states = cond.states | TW_STATE_CHECKED
      Some(RankKey::simple(30))
    }
    "indeterminate" => {
      cond.states = cond.states | TW_STATE_INDETERMINATE
      Some(RankKey::simple(31))
    }
    "selected" => {
      cond.states = cond.states | TW_STATE_SELECTED
      Some(RankKey::simple(32))
    }
    "focus-within" => {
      cond.states = cond.states | TW_STATE_FOCUS_WITHIN
      Some(RankKey::simple(33))
    }
    "hover" => {
      cond.states = cond.states | TW_STATE_HOVERED
      Some(RankKey::simple(34))
    }
    "focus" => {
      cond.states = cond.states | TW_STATE_FOCUSED
      Some(RankKey::simple(35))
    }
    "focus-visible" => {
      cond.states = cond.states | TW_STATE_FOCUS_VISIBLE
      Some(RankKey::simple(36))
    }
    "active" => {
      cond.states = cond.states | TW_STATE_PRESSED
      Some(RankKey::simple(37))
    }
    "enabled" => {
      cond.not_states = cond.not_states | TW_STATE_DISABLED
      Some(RankKey::simple(38))
    }
    "disabled" => {
      cond.states = cond.states | TW_STATE_DISABLED
      Some(RankKey::simple(39))
    }
    "busy" | "aria-busy" => {
      cond.states = cond.states | TW_STATE_BUSY
      Some(RankKey::simple(40))
    }
    "aria-checked" => {
      cond.states = cond.states | TW_STATE_CHECKED
      Some(RankKey::simple(41))
    }
    "expanded" | "aria-expanded" => {
      cond.states = cond.states | TW_STATE_EXPANDED
      Some(RankKey::simple(42))
    }
    "invalid" | "aria-invalid" => {
      cond.states = cond.states | TW_STATE_INVALID
      Some(RankKey::simple(43))
    }
    "aria-pressed" => {
      cond.states = cond.states | TW_STATE_ARIA_PRESSED
      Some(RankKey::simple(44))
    }
    "aria-selected" => {
      cond.states = cond.states | TW_STATE_SELECTED
      Some(RankKey::simple(45))
    }
    "open" => {
      cond.states = cond.states | TW_STATE_OPEN
      Some(RankKey::simple(46))
    }
    "motion-safe" => {
      cond.reduce_motion = Some(false)
      Some(RankKey::simple(47))
    }
    "motion-reduce" => {
      cond.reduce_motion = Some(true)
      Some(RankKey::simple(48))
    }
    "portrait" => {
      cond.landscape = Some(false)
      Some(RankKey::simple(60))
    }
    "landscape" => {
      cond.landscape = Some(true)
      Some(RankKey::simple(61))
    }
    "ltr" => {
      cond.rtl = Some(false)
      Some(RankKey::simple(62))
    }
    "rtl" => {
      cond.rtl = Some(true)
      Some(RankKey::simple(63))
    }
    "light" => {
      cond.dark = Some(false)
      Some(RankKey::simple(64))
    }
    "dark" => {
      cond.dark = Some(true)
      Some(RankKey::simple(64))
    }
    _ => {
      if v.has_prefix("aria-[") && v.has_suffix("]") {
        match unwrap_bracket(v.clamped_view(start=5).to_owned()) {
          Some(raw) => {
            let (k, exp) = match raw.split_once("=") {
              Some((kk, vv)) =>
                (kk.trim().to_owned(), Some(vv.trim().to_owned()))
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
              Some((kk, vv)) =>
                (kk.trim().to_owned(), Some(vv.trim().to_owned()))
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
        if state_part.has_prefix("[") && state_part.has_suffix("]") {
          match unwrap_bracket(state_part) {
            Some(sel) => {
              cond.group_selectors.push((gname, sel))
              return Some({
                order: 1,
                unit: 1,
                value: 0L,
                name: gname + ":" + sel,
              })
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
        if state_part.has_prefix("[") && state_part.has_suffix("]") {
          match unwrap_bracket(state_part) {
            Some(sel) => {
              cond.peer_selectors.push((pname, sel))
              return Some({
                order: 2,
                unit: 1,
                value: 0L,
                name: pname + ":" + sel,
              })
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
            return Some({
              order: 49,
              unit: 0,
              value: -thou,
              name: container_name,
            })
          } else {
            cond.container_queries.push({
              name: container_name,
              min_width: Some(cw),
              max_width: None,
            })
            return Some({
              order: 49,
              unit: 1,
              value: thou,
              name: container_name,
            })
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
  }
}
