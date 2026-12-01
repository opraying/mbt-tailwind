/// - **Overlay**: builder-values — Tailwind v4 value, arbitrary-expression, color-alpha, and compound-variant parsers.

///|
fn tw_split_ws(s : String) -> Array[String] {
  let out : Array[String] = []
  let len = s.length()
  let mut i = 0
  while i < len {
    while i < len && is_ws_cu(s.unsafe_get(i)) {
      i = i + 1
    }
    if i >= len {
      break
    }
    let start = i
    while i < len && !is_ws_cu(s.unsafe_get(i)) {
      i = i + 1
    }
    out.push(s.clamped_view(start~, end=i).to_owned())
  }
  out
}

///|
fn parse_double_opt(s : String) -> Double? {
  if s.length() == 0 {
    return None
  }
  Some(@string.parse_double(s)) catch {
    _ => None
  }
}

///|
fn parse_int_opt(s : String) -> Int32? {
  if s.length() == 0 {
    return None
  }
  Some(@string.parse_int(s)) catch {
    _ => None
  }
}

///|
fn parse_bare_nonneg_num(s : String) -> Double? {
  if s.length() == 0 || s.has_prefix("-") || s.has_prefix("+") {
    return None
  }
  match parse_double_opt(s) {
    Some(n) => if n >= 0.0 { Some(n) } else { None }
    None => None
  }
}

///|
fn parse_bare_nonneg_int(s : String) -> Int32? {
  if s.length() == 0 || s.has_prefix("-") || s.has_prefix("+") {
    return None
  }
  for c in s {
    if c < '0' || c > '9' {
      return None
    }
  }
  parse_int_opt(s)
}

///|
/// Extract `[inner]` converting unescaped `_` to space outside `url(...)`.
fn unwrap_bracket(v : String) -> String? {
  if !v.has_prefix("[") || !v.has_suffix("]") || v.length() < 3 {
    return None
  }
  let inner = v.clamped_view(start=1, end=v.length() - 1).to_owned()
  let out = StringBuilder()
  let chars = inner.to_array()
  let len = chars.length()
  let mut i = 0
  let mut url_depth = 0
  while i < len {
    if url_depth == 0 &&
      i + 4 <= len &&
      (chars[i] == 'u' || chars[i] == 'U') &&
      (chars[i + 1] == 'r' || chars[i + 1] == 'R') &&
      (chars[i + 2] == 'l' || chars[i + 2] == 'L') &&
      chars[i + 3] == '(' {
      out.write_char(chars[i])
      out.write_char(chars[i + 1])
      out.write_char(chars[i + 2])
      out.write_char('(')
      url_depth = 1
      i = i + 4
      continue
    }
    let ch = chars[i]
    if url_depth > 0 {
      if ch == '(' {
        url_depth = url_depth + 1
      } else if ch == ')' {
        url_depth = url_depth - 1
      }
      out.write_char(ch)
      i = i + 1
      continue
    }
    if ch == '\\' && i + 1 < len && chars[i + 1] == '_' {
      out.write_char('_')
      i = i + 2
    } else if ch == '_' {
      out.write_char(' ')
      i = i + 1
    } else {
      out.write_char(ch)
      i = i + 1
    }
  }
  let s = out.to_string()
  if s.length() == 0 {
    None
  } else {
    Some(s)
  }
}

///|
/// Extract `(var)` or `(hint:var)` Tailwind v4 CSS-variable shorthand.
fn unwrap_paren_var(v : String) -> (String?, String)? {
  if !v.has_prefix("(") || !v.has_suffix(")") || v.length() < 4 {
    return None
  }
  let inner = v.clamped_view(start=1, end=v.length() - 1).to_owned()
  match inner.split_once(":") {
    Some((h, rest)) => {
      let var_name = rest.to_owned()
      if var_name.has_prefix("--") {
        Some((Some(h.to_owned()), var_name))
      } else {
        None
      }
    }
    None => if inner.has_prefix("--") { Some((None, inner)) } else { None }
  }
}

///|
/// Extract `var(--name)` from a bracket expression like `[var(--my-var)]`.
fn unwrap_var_fn(raw : String) -> String? {
  let t = raw.trim().to_owned()
  match t.strip_prefix("var(") {
    Some(rest) =>
      match rest.strip_suffix(")") {
        Some(inner) => {
          let name = inner.to_owned().trim().to_owned()
          if name.has_prefix("--") {
            Some(name)
          } else {
            None
          }
        }
        None => None
      }
    None => None
  }
}

///|
fn strip_hint(s : String, hint : String) -> String {
  let prefix = hint + ":"
  match s.strip_prefix(prefix) {
    Some(r) => r.to_owned()
    None => s
  }
}

///|
fn parse_css_length_px(s : String, rem~ : Double = 16.0) -> Double? {
  let t = s.trim().to_owned()
  if t == "0" {
    return Some(0.0)
  }
  match t.strip_suffix("px") {
    Some(n) => return parse_double_opt(n.to_owned())
    None => ()
  }
  match t.strip_suffix("rem") {
    Some(n) =>
      return match parse_double_opt(n.to_owned()) {
        Some(v) => Some(v * rem)
        None => None
      }
    None => ()
  }
  match t.strip_suffix("pt") {
    Some(n) => return parse_double_opt(n.to_owned())
    None => ()
  }
  parse_double_opt(t)
}

///|
fn parse_fraction(s : String) -> Double? {
  match s.split_once("/") {
    Some((a_s, b_s)) =>
      match
        (
          parse_bare_nonneg_int(a_s.to_owned()),
          parse_bare_nonneg_int(b_s.to_owned()),
        ) {
        (Some(a), Some(b)) =>
          if b > 0 {
            Some(a.to_double() / b.to_double())
          } else {
            None
          }
        _ => None
      }
    None => None
  }
}

///|
fn parse_alpha_modifier(m : String) -> Double? {
  match unwrap_bracket(m) {
    Some(a) => {
      let t = a.trim().to_owned()
      match t.strip_suffix("%") {
        Some(p) =>
          match parse_double_opt(p.to_owned()) {
            Some(v) => Some((v / 100.0).clamp(min=0.0, max=1.0))
            None => None
          }
        None =>
          match parse_double_opt(t) {
            Some(v) => Some(v.clamp(min=0.0, max=1.0))
            None => None
          }
      }
    }
    None =>
      match parse_bare_nonneg_num(m) {
        Some(n) => Some((n / 100.0).clamp(min=0.0, max=1.0))
        None => None
      }
  }
}

///|
priv enum ParsedColor {
  Static(UInt32)
  Current(Double)
  Theme(String, Double)
  CssVar(String, Double)
}

///|
fn css_var_color_expr(var_name : String, alpha : Double) -> String {
  if alpha >= 0.9999 {
    "var(\{var_name})"
  } else {
    let pct = (alpha * 1000.0).round() / 10.0
    "color-mix(in oklab, var(\{var_name}) \{pct}%, transparent)"
  }
}

///|
fn parse_color_token(design : DesignSystemSpec, v : String) -> ParsedColor? {
  let (base, mod_str) = if v.has_prefix("[") {
    match v.find("]") {
      Some(end_idx) => {
        let b = v.clamped_view(end=end_idx + 1).to_owned()
        let rest = v.clamped_view(start=end_idx + 1).to_owned()
        let m = match rest.strip_prefix("/") {
          Some(mm) => Some(mm.to_owned())
          None => if rest.length() == 0 { None } else { return None }
        }
        (b, m)
      }
      None => return None
    }
  } else if v.has_prefix("(") {
    match v.find(")") {
      Some(end_idx) => {
        let b = v.clamped_view(end=end_idx + 1).to_owned()
        let rest = v.clamped_view(start=end_idx + 1).to_owned()
        let m = match rest.strip_prefix("/") {
          Some(mm) => Some(mm.to_owned())
          None => if rest.length() == 0 { None } else { return None }
        }
        (b, m)
      }
      None => return None
    }
  } else {
    match v.rev_find("/") {
      Some(idx) =>
        (
          v.clamped_view(end=idx).to_owned(),
          Some(v.clamped_view(start=idx + 1).to_owned()),
        )
      None => (v, None)
    }
  }
  let alpha = match mod_str {
    Some(m) =>
      match parse_alpha_modifier(m) {
        Some(a) => a
        None => return None
      }
    None => 1.0
  }
  if base == "transparent" {
    return Some(Static(0x00000000U))
  }
  if base == "current" || base == "currentColor" {
    return Some(Current(alpha))
  }
  if base == "white" {
    return Some(Static(@tokens.rgba_u32_with_alpha(0xFFFFFFFFU, alpha)))
  }
  if base == "black" {
    return Some(Static(@tokens.rgba_u32_with_alpha(0x000000FFU, alpha)))
  }
  match unwrap_paren_var(base) {
    Some((hint, var_name)) => {
      if hint is Some(h) && h != "color" {
        return None
      }
      if design.resolve_color(var_name, dark=false) is Some(_) ||
        design.resolve_color(var_name, dark=true) is Some(_) {
        return Some(Theme(@tokens.strip_css_var_prefix(var_name), alpha))
      }
      return Some(CssVar(var_name, alpha))
    }
    None => ()
  }
  match unwrap_bracket(base) {
    Some(raw) => {
      let cstr = strip_hint(raw, "color")
      if cstr == "currentColor" {
        return Some(Current(alpha))
      }
      match unwrap_var_fn(cstr) {
        Some(var_name) => {
          if design.resolve_color(var_name, dark=false) is Some(_) ||
            design.resolve_color(var_name, dark=true) is Some(_) {
            return Some(Theme(@tokens.strip_css_var_prefix(var_name), alpha))
          }
          return Some(CssVar(var_name, alpha))
        }
        None => ()
      }
      match @tokens.parse_css_color(cstr) {
        Some(c) => return Some(Static(@tokens.rgba_u32_with_alpha(c, alpha)))
        None => return None
      }
    }
    None => ()
  }
  match @tokens.palette_v4_rgb(base) {
    Some(rgb) =>
      return Some(
        Static(@tokens.rgba_u32_with_alpha(@tokens.rgb_u32(rgb), alpha)),
      )
    None => ()
  }
  if design.resolve_color(base, dark=false) is Some(_) ||
    design.resolve_color(base, dark=true) is Some(_) {
    return Some(Theme(base, alpha))
  }
  None
}

///|
fn parse_length_val(
  design : DesignSystemSpec,
  v : String,
  neg : Bool,
  allow_auto : Bool,
  allow_frac : Bool,
) -> CssLength? {
  let sign = if neg { -1.0 } else { 1.0 }
  if v == "0" {
    return Some(CssLength::Points(0.0))
  }
  if v == "px" {
    return Some(CssLength::Points(sign * 1.0))
  }
  if v == "auto" {
    return if allow_auto && !neg { Some(CssLength::Auto) } else { None }
  }
  if v == "full" {
    return if allow_frac {
      Some(CssLength::Percent(sign * 100.0))
    } else {
      None
    }
  }
  match parse_bare_nonneg_num(v) {
    Some(steps) =>
      return Some(CssLength::Points(sign * steps * design.tokens.spacing_unit))
    None => ()
  }
  if allow_frac && v.contains("/") && !v.has_prefix("[") {
    match parse_fraction(v) {
      Some(f) => return Some(CssLength::Percent(sign * f * 100.0))
      None => return None
    }
  }
  match unwrap_paren_var(v) {
    Some((hint, var_name)) => {
      if hint is Some(h) && h != "length" {
        return None
      }
      match design.resolve_number(var_name) {
        Some(n) => return Some(CssLength::Points(sign * n))
        None =>
          return Some(
            CssLength::Raw(
              if neg {
                "calc(var(\{var_name}) * -1)"
              } else {
                "var(\{var_name})"
              },
            ),
          )
      }
    }
    None => ()
  }
  match unwrap_bracket(v) {
    Some(raw) => {
      let s = strip_hint(raw, "length").trim().to_owned()
      if s == "auto" {
        return if allow_auto && !neg { Some(CssLength::Auto) } else { None }
      }
      match unwrap_var_fn(s) {
        Some(var_name) =>
          return match design.resolve_number(var_name) {
            Some(n) => Some(CssLength::Points(sign * n))
            None =>
              Some(
                CssLength::Raw(
                  if neg {
                    "calc(var(\{var_name}) * -1)"
                  } else {
                    "var(\{var_name})"
                  },
                ),
              )
          }
        None => ()
      }
      if s.has_prefix("calc(") ||
        s.has_prefix("min(") ||
        s.has_prefix("max(") ||
        s.has_prefix("clamp(") {
        let norm = normalize_css_math_spaces(s)
        return Some(
          CssLength::Raw(if neg { "calc((\{norm}) * -1)" } else { norm }),
        )
      }
      match s.strip_suffix("%") {
        Some(p) =>
          return match parse_double_opt(p.to_owned()) {
            Some(pct) => Some(CssLength::Percent(sign * pct))
            None => None
          }
        None => ()
      }
      match s.strip_suffix("ch") {
        Some(n) =>
          match parse_double_opt(n.to_owned()) {
            Some(val) => return Some(CssLength::Ch(sign * val))
            None => ()
          }
        None => ()
      }
      match parse_css_length_px(s) {
        Some(px) => return Some(CssLength::Points(sign * px))
        None => ()
      }
      match parse_css_raw_unit_length(s, neg) {
        Some(raw_len) => return Some(raw_len)
        None => ()
      }
    }
    None => ()
  }
  None
}

///|
fn parse_css_raw_unit_length(s : String, neg : Bool) -> CssLength? {
  let units = [
    "dvw", "dvh", "svw", "svh", "lvw", "lvh", "cqw", "cqh", "cqi", "cqb", "cqmin",
    "cqmax", "vmin", "vmax", "rlh", "dvi", "dvb", "svi", "svb", "lvi", "lvb", "vw",
    "vh", "em", "ex", "cap", "ic", "lh", "vi", "vb",
  ]
  for u in units {
    match s.strip_suffix(u) {
      Some(num_s) =>
        match parse_double_opt(num_s.to_owned()) {
          Some(v) => {
            let signed = if neg { -v } else { v }
            return Some(CssLength::Raw("\{signed}\{u}"))
          }
          None => ()
        }
      None => ()
    }
  }
  None
}

///|
fn is_math_lhs_char(ch : Char) -> Bool {
  (ch >= '0' && ch <= '9') ||
  ch == '%' ||
  ch == ')' ||
  (ch >= 'a' && ch <= 'z') ||
  (ch >= 'A' && ch <= 'Z')
}

///|
/// Insert required spaces around binary `+` and `-` operators inside CSS `calc()`/`min()`/`max()`/`clamp()`.
fn normalize_css_math_spaces(s : String) -> String {
  let chars = s.to_array()
  let len = chars.length()
  let out = StringBuilder()
  let mut var_depth = 0
  let mut i = 0
  while i < len {
    let ch = chars[i]
    if i + 4 <= len &&
      chars[i] == 'v' &&
      chars[i + 1] == 'a' &&
      chars[i + 2] == 'r' &&
      chars[i + 3] == '(' {
      var_depth = var_depth + 1
      out.write_string("var(")
      i = i + 4
      continue
    }
    if var_depth > 0 {
      if ch == '(' {
        var_depth = var_depth + 1
      } else if ch == ')' {
        var_depth = var_depth - 1
      }
      out.write_char(ch)
      i = i + 1
      continue
    }
    if (ch == '+' || ch == '-') && i > 0 && i + 1 < len {
      let prev = chars[i - 1]
      let next = chars[i + 1]
      if is_math_lhs_char(prev) &&
        prev != 'e' &&
        prev != 'E' &&
        next != '-' &&
        next != ' ' {
        out.write_char(' ')
        out.write_char(ch)
        out.write_char(' ')
        i = i + 1
        continue
      }
    }
    out.write_char(ch)
    i = i + 1
  }
  out.to_string()
}

///|
fn parse_radius_px(design : DesignSystemSpec, v : String) -> Double? {
  if v == "none" {
    return Some(0.0)
  }
  if v == "full" {
    return Some(9999.0)
  }
  match design.tokens.radii.get(v) {
    Some(r) => return Some(r)
    None => ()
  }
  match unwrap_paren_var(v) {
    Some((hint, var_name)) => {
      if hint is Some(h) && h != "length" {
        return None
      }
      return design.resolve_number(var_name)
    }
    None => ()
  }
  match unwrap_bracket(v) {
    Some(raw) => {
      let inner = strip_hint(raw, "length")
      match unwrap_var_fn(inner) {
        Some(var_name) => return design.resolve_number(var_name)
        None => ()
      }
      return parse_css_length_px(inner)
    }
    None => ()
  }
  None
}

///|
fn parse_border_width_px(design : DesignSystemSpec, v : String) -> Double? {
  match parse_bare_nonneg_int(v) {
    Some(n) => return Some(n.to_double())
    None => ()
  }
  match unwrap_paren_var(v) {
    Some((hint, var_name)) => {
      if hint is Some(h) && h != "length" {
        return None
      }
      return design.resolve_number(var_name)
    }
    None => ()
  }
  match unwrap_bracket(v) {
    Some(raw) => {
      let inner = strip_hint(raw, "length")
      match unwrap_var_fn(inner) {
        Some(var_name) => return design.resolve_number(var_name)
        None => ()
      }
      return match parse_css_length_px(inner) {
        Some(w) => if w >= 0.0 { Some(w) } else { None }
        None => None
      }
    }
    None => ()
  }
  None
}

///|
/// Parse space-separated CSS grid tracks (e.g. from `grid-cols-[200px_1fr_auto_25%]`).
fn parse_grid_track_list(raw : String) -> Array[GridTrackSpec]? {
  let tokens = tw_split_ws(raw.trim().to_owned())
  if tokens.length() == 0 {
    return None
  }
  let tracks : Array[GridTrackSpec] = []
  for tok in tokens {
    if tok == "auto" {
      tracks.push(GridTrackSpec::Auto)
    } else {
      match tok.strip_suffix("fr") {
        Some(v) =>
          match parse_double_opt(v.to_owned()) {
            Some(n) if n >= 0.0 => tracks.push(GridTrackSpec::Fr(n))
            _ => return None
          }
        None =>
          match tok.strip_suffix("px") {
            Some(v) =>
              match parse_double_opt(v.to_owned()) {
                Some(n) if n >= 0.0 => tracks.push(GridTrackSpec::Px(n))
                _ => return None
              }
            None =>
              match tok.strip_suffix("%") {
                Some(v) =>
                  match parse_double_opt(v.to_owned()) {
                    Some(n) if n >= 0.0 =>
                      tracks.push(GridTrackSpec::Percent(n / 100.0))
                    _ => return None
                  }
                None =>
                  match parse_double_opt(tok) {
                    Some(n) if n >= 0.0 => tracks.push(GridTrackSpec::Px(n))
                    _ => return None
                  }
              }
          }
      }
    }
  }
  Some(tracks)
}

///|
fn parse_angle_deg(v : String, neg : Bool) -> Double? {
  let sign = if neg { -1.0 } else { 1.0 }
  match parse_bare_nonneg_num(v) {
    Some(d) => return Some(sign * d)
    None => ()
  }
  match unwrap_bracket(v) {
    Some(raw) => {
      let t = raw.trim().to_owned()
      match t.strip_suffix("deg") {
        Some(n) =>
          return match parse_double_opt(n.to_owned()) {
            Some(d) => Some(sign * d)
            None => None
          }
        None => ()
      }
      match t.strip_suffix("turn") {
        Some(n) =>
          return match parse_double_opt(n.to_owned()) {
            Some(d) => Some(sign * d * 360.0)
            None => None
          }
        None => ()
      }
    }
    None => ()
  }
  None
}

///|
fn parse_scale_factor(
  design : DesignSystemSpec,
  v : String,
  neg : Bool,
) -> Double? {
  let sign = if neg { -1.0 } else { 1.0 }
  match parse_bare_nonneg_num(v) {
    Some(n) => return Some(sign * n / 100.0)
    None => ()
  }
  match unwrap_paren_var(v) {
    Some((_, var_name)) =>
      return match design.resolve_number(var_name) {
        Some(n) => Some(sign * n)
        None => None
      }
    None => ()
  }
  match unwrap_bracket(v) {
    Some(raw) => {
      let s = strip_hint(raw, "number").trim().to_owned()
      return match parse_double_opt(s) {
        Some(n) => Some(sign * n)
        None => None
      }
    }
    None => ()
  }
  None
}
