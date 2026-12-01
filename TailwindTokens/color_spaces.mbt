/// - **Overlay**: builder-values — CSS Color 4 parsers (`oklch`, `oklab`, `lab`, `lch`, `hwb`, `color-mix`, and standard CSS named colors).

///|
fn clamp01(v : Double) -> Double {
  if v < 0.0 {
    0.0
  } else if v > 1.0 {
    1.0
  } else {
    v
  }
}

///|
fn linear_to_srgb(c : Double) -> Double {
  let x = clamp01(c)
  if x <= 0.0031308 {
    12.92 * x
  } else {
    1.055 * @math.pow(x, 1.0 / 2.4) - 0.055
  }
}

///|
fn srgb_to_linear(c : Double) -> Double {
  let x = clamp01(c)
  if x <= 0.04045 {
    x / 12.92
  } else {
    @math.pow((x + 0.055) / 1.055, 2.4)
  }
}

///|
fn oklab_to_u32(l : Double, a : Double, b : Double, alpha : Int32) -> UInt32 {
  let l_ = l + 0.3963377774 * a + 0.2158037573 * b
  let m_ = l - 0.1055613458 * a - 0.0638541728 * b
  let s_ = l - 0.0894841775 * a - 1.2914855480 * b
  let lc = l_ * l_ * l_
  let mc = m_ * m_ * m_
  let sc = s_ * s_ * s_
  let r_lin = 4.0767416621 * lc - 3.3077115913 * mc + 0.2309699292 * sc
  let g_lin = -1.2684380046 * lc + 2.6097574011 * mc - 0.3413193965 * sc
  let b_lin = -0.0041960863 * lc - 0.7034186147 * mc + 1.7076147010 * sc
  let r = (linear_to_srgb(r_lin) * 255.0).round().to_int()
  let g = (linear_to_srgb(g_lin) * 255.0).round().to_int()
  let bl = (linear_to_srgb(b_lin) * 255.0).round().to_int()
  rgba_u32(r, g, bl, a=alpha)
}

///|
fn srgb_u32_to_oklab(c : UInt32) -> (Double, Double, Double, Double) {
  let r = srgb_to_linear(
    ((c >> 24) & 0xFFU).reinterpret_as_int().to_double() / 255.0,
  )
  let g = srgb_to_linear(
    ((c >> 16) & 0xFFU).reinterpret_as_int().to_double() / 255.0,
  )
  let b = srgb_to_linear(
    ((c >> 8) & 0xFFU).reinterpret_as_int().to_double() / 255.0,
  )
  let a = (c & 0xFFU).reinterpret_as_int().to_double() / 255.0
  let l = @math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b)
  let m = @math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b)
  let s = @math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
  let ol = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s
  let oa = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
  let ob = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
  (ol, oa, ob, a)
}

///|
fn parse_angle_rad(s : String) -> Double? {
  let t = s.trim().to_owned()
  if t == "none" {
    return Some(0.0)
  }
  match t.strip_suffix("deg") {
    Some(n) =>
      return parse_double_opt_c(n.to_owned()).map(fn(d) {
        d * 3.141592653589793 / 180.0
      })
    None => ()
  }
  match t.strip_suffix("rad") {
    Some(n) => return parse_double_opt_c(n.to_owned())
    None => ()
  }
  match t.strip_suffix("turn") {
    Some(n) =>
      return parse_double_opt_c(n.to_owned()).map(fn(v) {
        v * 6.283185307179586
      })
    None => ()
  }
  match t.strip_suffix("grad") {
    Some(n) =>
      return parse_double_opt_c(n.to_owned()).map(fn(g) {
        g * 3.141592653589793 / 200.0
      })
    None => ()
  }
  parse_double_opt_c(t).map(fn(d) { d * 3.141592653589793 / 180.0 })
}

///|
fn parse_unit_or_pct(s : String, pct_scale : Double) -> Double? {
  let t = s.trim().to_owned()
  if t == "none" {
    return Some(0.0)
  }
  match t.strip_suffix("%") {
    Some(p) =>
      parse_double_opt_c(p.to_owned()).map(fn(v) { v / 100.0 * pct_scale })
    None => parse_double_opt_c(t)
  }
}

///|
fn parse_oklch_fn(s : String) -> UInt32? {
  let inner = match s.strip_prefix("oklch(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(x) => x.to_owned()
        None => return None
      }
    None => return None
  }
  let parts = split_color_args(inner)
  if parts.length() != 3 && parts.length() != 4 {
    return None
  }
  let l = match parse_unit_or_pct(parts[0], 1.0) {
    Some(v) => v
    None => return None
  }
  let c = match parse_unit_or_pct(parts[1], 0.4) {
    Some(v) => v
    None => return None
  }
  let h_rad = match parse_angle_rad(parts[2]) {
    Some(v) => v
    None => return None
  }
  let alpha = if parts.length() == 4 {
    match parse_alpha_channel(parts[3]) {
      Some(v) => v
      None => return None
    }
  } else {
    255
  }
  let a = c * @math.cos(h_rad)
  let b = c * @math.sin(h_rad)
  Some(oklab_to_u32(l, a, b, alpha))
}

///|
fn parse_oklab_fn(s : String) -> UInt32? {
  let inner = match s.strip_prefix("oklab(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(x) => x.to_owned()
        None => return None
      }
    None => return None
  }
  let parts = split_color_args(inner)
  if parts.length() != 3 && parts.length() != 4 {
    return None
  }
  let l = match parse_unit_or_pct(parts[0], 1.0) {
    Some(v) => v
    None => return None
  }
  let a = match parse_unit_or_pct(parts[1], 0.4) {
    Some(v) => v
    None => return None
  }
  let b = match parse_unit_or_pct(parts[2], 0.4) {
    Some(v) => v
    None => return None
  }
  let alpha = if parts.length() == 4 {
    match parse_alpha_channel(parts[3]) {
      Some(v) => v
      None => return None
    }
  } else {
    255
  }
  Some(oklab_to_u32(l, a, b, alpha))
}

///|
fn cielab_to_u32(l : Double, a : Double, b : Double, alpha : Int32) -> UInt32 {
  let fy = (l + 16.0) / 116.0
  let fx = a / 500.0 + fy
  let fz = fy - b / 200.0
  let eps = 216.0 / 24389.0
  let kappa = 24389.0 / 27.0
  let xr = if fx * fx * fx > eps {
    fx * fx * fx
  } else {
    (116.0 * fx - 16.0) / kappa
  }
  let yr = if l > kappa * eps {
    let t = (l + 16.0) / 116.0
    t * t * t
  } else {
    l / kappa
  }
  let zr = if fz * fz * fz > eps {
    fz * fz * fz
  } else {
    (116.0 * fz - 16.0) / kappa
  }
  // D50 white point
  let x50 = xr * 0.96422
  let y50 = yr * 1.0
  let z50 = zr * 0.82521
  // Bradford D50 -> D65
  let x65 = 0.9555766 * x50 - 0.0230393 * y50 + 0.0631636 * z50
  let y65 = -0.0282895 * x50 + 1.0099416 * y50 + 0.0210077 * z50
  let z65 = 0.0122982 * x50 - 0.0204830 * y50 + 1.3299098 * z50
  // XYZ D65 -> linear sRGB
  let r_lin = 3.2404542 * x65 - 1.5371385 * y65 - 0.4985314 * z65
  let g_lin = -0.9692660 * x65 + 1.8760108 * y65 + 0.0415560 * z65
  let b_lin = 0.0556434 * x65 - 0.2040259 * y65 + 1.0572252 * z65
  let r = (linear_to_srgb(r_lin) * 255.0).round().to_int()
  let g = (linear_to_srgb(g_lin) * 255.0).round().to_int()
  let bl = (linear_to_srgb(b_lin) * 255.0).round().to_int()
  rgba_u32(r, g, bl, a=alpha)
}

///|
fn parse_lab_fn(s : String) -> UInt32? {
  let inner = match s.strip_prefix("lab(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(x) => x.to_owned()
        None => return None
      }
    None => return None
  }
  let parts = split_color_args(inner)
  if parts.length() != 3 && parts.length() != 4 {
    return None
  }
  let l = match parse_unit_or_pct(parts[0], 100.0) {
    Some(v) => v
    None => return None
  }
  let a = match parse_unit_or_pct(parts[1], 125.0) {
    Some(v) => v
    None => return None
  }
  let b = match parse_unit_or_pct(parts[2], 125.0) {
    Some(v) => v
    None => return None
  }
  let alpha = if parts.length() == 4 {
    match parse_alpha_channel(parts[3]) {
      Some(v) => v
      None => return None
    }
  } else {
    255
  }
  Some(cielab_to_u32(l, a, b, alpha))
}

///|
fn parse_lch_fn(s : String) -> UInt32? {
  let inner = match s.strip_prefix("lch(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(x) => x.to_owned()
        None => return None
      }
    None => return None
  }
  let parts = split_color_args(inner)
  if parts.length() != 3 && parts.length() != 4 {
    return None
  }
  let l = match parse_unit_or_pct(parts[0], 100.0) {
    Some(v) => v
    None => return None
  }
  let c = match parse_unit_or_pct(parts[1], 150.0) {
    Some(v) => v
    None => return None
  }
  let h_rad = match parse_angle_rad(parts[2]) {
    Some(v) => v
    None => return None
  }
  let alpha = if parts.length() == 4 {
    match parse_alpha_channel(parts[3]) {
      Some(v) => v
      None => return None
    }
  } else {
    255
  }
  Some(cielab_to_u32(l, c * @math.cos(h_rad), c * @math.sin(h_rad), alpha))
}

///|
fn parse_hwb_fn(s : String) -> UInt32? {
  let inner = match s.strip_prefix("hwb(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(x) => x.to_owned()
        None => return None
      }
    None => return None
  }
  let parts = split_color_args(inner)
  if parts.length() != 3 && parts.length() != 4 {
    return None
  }
  let h_rad = match parse_angle_rad(parts[0]) {
    Some(v) => v
    None => return None
  }
  let h_deg = (h_rad * 180.0 / 3.141592653589793 % 360.0 + 360.0) % 360.0
  let w = match parse_unit_or_pct(parts[1], 1.0) {
    Some(v) => clamp01(v)
    None => return None
  }
  let bl = match parse_unit_or_pct(parts[2], 1.0) {
    Some(v) => clamp01(v)
    None => return None
  }
  let alpha = if parts.length() == 4 {
    match parse_alpha_channel(parts[3]) {
      Some(v) => v
      None => return None
    }
  } else {
    255
  }
  if w + bl >= 1.0 {
    let gray = (w / (w + bl) * 255.0).round().to_int()
    return Some(rgba_u32(gray, gray, gray, a=alpha))
  }
  let h = h_deg / 360.0
  let r0 = hue_to_rgb(0.0, 1.0, h + 1.0 / 3.0)
  let g0 = hue_to_rgb(0.0, 1.0, h)
  let b0 = hue_to_rgb(0.0, 1.0, h - 1.0 / 3.0)
  let scale = 1.0 - w - bl
  let r = ((r0 * scale + w) * 255.0).round().to_int()
  let g = ((g0 * scale + w) * 255.0).round().to_int()
  let b = ((b0 * scale + w) * 255.0).round().to_int()
  Some(rgba_u32(r, g, b, a=alpha))
}

///|
fn split_top_level_commas(s : String) -> Array[String] {
  let out : Array[String] = []
  let buf = StringBuilder()
  let mut depth = 0
  for ch in s {
    if ch == '(' {
      depth = depth + 1
      buf.write_char(ch)
    } else if ch == ')' {
      if depth > 0 {
        depth = depth - 1
      }
      buf.write_char(ch)
    } else if ch == ',' && depth == 0 {
      out.push(buf.to_string().trim().to_owned())
      buf.reset()
    } else {
      buf.write_char(ch)
    }
  }
  let last = buf.to_string().trim().to_owned()
  if last.length() > 0 {
    out.push(last)
  }
  out
}

///|
fn parse_mix_item(s : String) -> (UInt32, Double?)? {
  let t = s.trim().to_owned()
  // Split off trailing percentage if any (outside parens)
  let mut depth = 0
  let mut last_ws = -1
  let chars = t.to_array()
  for i = 0; i < chars.length(); i = i + 1 {
    let ch = chars[i]
    if ch == '(' {
      depth = depth + 1
    } else if ch == ')' && depth > 0 {
      depth = depth - 1
    } else if (ch == ' ' || ch == '\t') && depth == 0 {
      last_ws = i
    }
  }
  if last_ws > 0 {
    let left = t.clamped_view(end=last_ws).to_owned().trim().to_owned()
    let right = t.clamped_view(start=last_ws + 1).to_owned().trim().to_owned()
    match right.strip_suffix("%") {
      Some(p) =>
        match (parse_css_color(left), parse_double_opt_c(p.to_owned())) {
          (Some(c), Some(pct)) => return Some((c, Some(clamp01(pct / 100.0))))
          _ => ()
        }
      None => ()
    }
  }
  parse_css_color(t).map(fn(c) { (c, None) })
}

///|
fn parse_color_mix_fn(s : String) -> UInt32? {
  let inner = match s.strip_prefix("color-mix(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(x) => x.to_owned()
        None => return None
      }
    None => return None
  }
  let args = split_top_level_commas(inner)
  if args.length() != 3 || !args[0].has_prefix("in ") {
    return None
  }
  let (c1, p1_opt) = match parse_mix_item(args[1]) {
    Some(v) => v
    None => return None
  }
  let (c2, p2_opt) = match parse_mix_item(args[2]) {
    Some(v) => v
    None => return None
  }
  let (w1, w2, alpha_mult) = match (p1_opt, p2_opt) {
    (None, None) => (0.5, 0.5, 1.0)
    (Some(p1), None) => (p1, 1.0 - p1, 1.0)
    (None, Some(p2)) => (1.0 - p2, p2, 1.0)
    (Some(p1), Some(p2)) => {
      let sum = p1 + p2
      if sum <= 0.0 {
        return None
      } else if sum < 1.0 {
        (p1 / sum, p2 / sum, sum)
      } else {
        (p1 / sum, p2 / sum, 1.0)
      }
    }
  }
  if args[0].contains("oklab") || args[0].contains("oklch") {
    let (l1, a1, b1, al1) = srgb_u32_to_oklab(c1)
    let (l2, a2, b2, al2) = srgb_u32_to_oklab(c2)
    let al = al1 * w1 + al2 * w2
    if al <= 0.0001 {
      return Some(0x00000000U)
    }
    let l = (l1 * al1 * w1 + l2 * al2 * w2) / al
    let a = (a1 * al1 * w1 + a2 * al2 * w2) / al
    let b = (b1 * al1 * w1 + b2 * al2 * w2) / al
    return Some(
      oklab_to_u32(l, a, b, (clamp01(al * alpha_mult) * 255.0).round().to_int()),
    )
  }
  let r1 = ((c1 >> 24) & 0xFFU).reinterpret_as_int().to_double()
  let g1 = ((c1 >> 16) & 0xFFU).reinterpret_as_int().to_double()
  let b1 = ((c1 >> 8) & 0xFFU).reinterpret_as_int().to_double()
  let al1 = (c1 & 0xFFU).reinterpret_as_int().to_double() / 255.0
  let r2 = ((c2 >> 24) & 0xFFU).reinterpret_as_int().to_double()
  let g2 = ((c2 >> 16) & 0xFFU).reinterpret_as_int().to_double()
  let b2 = ((c2 >> 8) & 0xFFU).reinterpret_as_int().to_double()
  let al2 = (c2 & 0xFFU).reinterpret_as_int().to_double() / 255.0
  let al = al1 * w1 + al2 * w2
  if al <= 0.0001 {
    return Some(0x00000000U)
  }
  let r = ((r1 * al1 * w1 + r2 * al2 * w2) / al).round().to_int()
  let g = ((g1 * al1 * w1 + g2 * al2 * w2) / al).round().to_int()
  let b = ((b1 * al1 * w1 + b2 * al2 * w2) / al).round().to_int()
  Some(rgba_u32(r, g, b, a=(clamp01(al * alpha_mult) * 255.0).round().to_int()))
}

///|
fn parse_named_css_color(lower : String) -> UInt32? {
  match lower {
    "transparent" => Some(0x00000000U)
    "aliceblue" => Some(0xF0F8FFFFU)
    "antiquewhite" => Some(0xFAEBD7FFU)
    "aqua" | "cyan" => Some(0x00FFFFFFU)
    "aquamarine" => Some(0x7FFFD4FFU)
    "azure" => Some(0xF0FFFFFFU)
    "beige" => Some(0xF5F5DCFFU)
    "bisque" => Some(0xFFE4C4FFU)
    "black" => Some(0x000000FFU)
    "blanchedalmond" => Some(0xFFEBCDFFU)
    "blue" => Some(0x0000FFFFU)
    "blueviolet" => Some(0x8A2BE2FFU)
    "brown" => Some(0xA52A2AFFU)
    "burlywood" => Some(0xDEB887FFU)
    "cadetblue" => Some(0x5F9EA0FFU)
    "chartreuse" => Some(0x7FFF00FFU)
    "chocolate" => Some(0xD2691EFFU)
    "coral" => Some(0xFF7F50FFU)
    "cornflowerblue" => Some(0x6495EDFFU)
    "cornsilk" => Some(0xFFF8DCFFU)
    "crimson" => Some(0xDC143CFFU)
    "darkblue" => Some(0x00008BFFU)
    "darkcyan" => Some(0x008B8BFFU)
    "darkgoldenrod" => Some(0xB8860BFFU)
    "darkgray" | "darkgrey" => Some(0xA9A9A9FFU)
    "darkgreen" => Some(0x006400FFU)
    "darkkhaki" => Some(0xBDB76BFFU)
    "darkmagenta" => Some(0x8B008BFFU)
    "darkolivegreen" => Some(0x556B2FFFU)
    "darkorange" => Some(0xFF8C00FFU)
    "darkorchid" => Some(0x9932CCFFU)
    "darkred" => Some(0x8B0000FFU)
    "darksalmon" => Some(0xE9967AFFU)
    "darkseagreen" => Some(0x8FBC8FFFU)
    "darkslateblue" => Some(0x483D8BFFU)
    "darkslategray" | "darkslategrey" => Some(0x2F4F4FFFU)
    "darkturquoise" => Some(0x00CED1FFU)
    "darkviolet" => Some(0x9400D3FFU)
    "deeppink" => Some(0xFF1493FFU)
    "deepskyblue" => Some(0x00BFFFFFU)
    "dimgray" | "dimgrey" => Some(0x696969FFU)
    "dodgerblue" => Some(0x1E90FFFFU)
    "firebrick" => Some(0xB22222FFU)
    "floralwhite" => Some(0xFFFAF0FFU)
    "forestgreen" => Some(0x228B22FFU)
    "fuchsia" | "magenta" => Some(0xFF00FFFFU)
    "gainsboro" => Some(0xDCDCDCFFU)
    "ghostwhite" => Some(0xF8F8FFFFU)
    "gold" => Some(0xFFD700FFU)
    "goldenrod" => Some(0xDAA520FFU)
    "gray" | "grey" => Some(0x808080FFU)
    "green" => Some(0x008000FFU)
    "greenyellow" => Some(0xADFF2FFFU)
    "honeydew" => Some(0xF0FFF0FFU)
    "hotpink" => Some(0xFF69B4FFU)
    "indianred" => Some(0xCD5C5CFFU)
    "indigo" => Some(0x4B0082FFU)
    "ivory" => Some(0xFFFFF0FFU)
    "khaki" => Some(0xF0E68CFFU)
    "lavender" => Some(0xE6E6FAFFU)
    "lavenderblush" => Some(0xFFF0F5FFU)
    "lawngreen" => Some(0x7CFC00FFU)
    "lemonchiffon" => Some(0xFFFACDFFU)
    "lightblue" => Some(0xADD8E6FFU)
    "lightcoral" => Some(0xF08080FFU)
    "lightcyan" => Some(0xE0FFFFFFU)
    "lightgoldenrodyellow" => Some(0xFAFAD2FFU)
    "lightgray" | "lightgrey" => Some(0xD3D3D3FFU)
    "lightgreen" => Some(0x90EE90FFU)
    "lightpink" => Some(0xFFB6C1FFU)
    "lightsalmon" => Some(0xFFA07AFFU)
    "lightseagreen" => Some(0x20B2AAFFU)
    "lightskyblue" => Some(0x87CEFAFFU)
    "lightslategray" | "lightslategrey" => Some(0x778899FFU)
    "lightsteelblue" => Some(0xB0C4DEFFU)
    "lightyellow" => Some(0xFFFFE0FFU)
    "lime" => Some(0x00FF00FFU)
    "limegreen" => Some(0x32CD32FFU)
    "linen" => Some(0xFAF0E6FFU)
    "maroon" => Some(0x800000FFU)
    "mediumaquamarine" => Some(0x66CDAAFFU)
    "mediumblue" => Some(0x0000CDFFU)
    "mediumorchid" => Some(0xBA55D3FFU)
    "mediumpurple" => Some(0x9370DBFFU)
    "mediumseagreen" => Some(0x3CB371FFU)
    "mediumslateblue" => Some(0x7B68EEFFU)
    "mediumspringgreen" => Some(0x00FA9AFFU)
    "mediumturquoise" => Some(0x48D1CCFFU)
    "mediumvioletred" => Some(0xC71585FFU)
    "midnightblue" => Some(0x191970FFU)
    "mintcream" => Some(0xF5FFFAFFU)
    "mistyrose" => Some(0xFFE4E1FFU)
    "moccasin" => Some(0xFFE4B5FFU)
    "navajowhite" => Some(0xFFDEADFFU)
    "navy" => Some(0x000080FFU)
    "oldlace" => Some(0xFDF5E6FFU)
    "olive" => Some(0x808000FFU)
    "olivedrab" => Some(0x6B8E23FFU)
    "orange" => Some(0xFFA500FFU)
    "orangered" => Some(0xFF4500FFU)
    "orchid" => Some(0xDA70D6FFU)
    "palegoldenrod" => Some(0xEEE8AAFFU)
    "palegreen" => Some(0x98FB98FFU)
    "paleturquoise" => Some(0xAFEEEEFFU)
    "palevioletred" => Some(0xDB7093FFU)
    "papayawhip" => Some(0xFFEFD5FFU)
    "peachpuff" => Some(0xFFDAB9FFU)
    "peru" => Some(0xCD853FFFU)
    "pink" => Some(0xFFC0CBFFU)
    "plum" => Some(0xDDA0DDFFU)
    "powderblue" => Some(0xB0E0E6FFU)
    "purple" => Some(0x800080FFU)
    "rebeccapurple" => Some(0x663399FFU)
    "red" => Some(0xFF0000FFU)
    "rosybrown" => Some(0xBC8F8FFFU)
    "royalblue" => Some(0x4169E1FFU)
    "saddlebrown" => Some(0x8B4513FFU)
    "salmon" => Some(0xFA8072FFU)
    "sandybrown" => Some(0xF4A460FFU)
    "seagreen" => Some(0x2E8B57FFU)
    "seashell" => Some(0xFFF5EEFFU)
    "sienna" => Some(0xA0522DFFU)
    "silver" => Some(0xC0C0C0FFU)
    "skyblue" => Some(0x87CEEBFFU)
    "slateblue" => Some(0x6A5ACDFFU)
    "slategray" | "slategrey" => Some(0x708090FFU)
    "snow" => Some(0xFFFAFAFFU)
    "springgreen" => Some(0x00FF7FFFU)
    "steelblue" => Some(0x4682B4FFU)
    "tan" => Some(0xD2B48CFFU)
    "teal" => Some(0x008080FFU)
    "thistle" => Some(0xD8BFD8FFU)
    "tomato" => Some(0xFF6347FFU)
    "turquoise" => Some(0x40E0D0FFU)
    "violet" => Some(0xEE82EEFFU)
    "wheat" => Some(0xF5DEB3FFU)
    "white" => Some(0xFFFFFFFFU)
    "whitesmoke" => Some(0xF5F5F5FFU)
    "yellow" => Some(0xFFFF00FFU)
    "yellowgreen" => Some(0x9ACD32FFU)
    _ => None
  }
}
