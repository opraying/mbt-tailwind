/// - **Overlay**: builder-values — Unboxed `RgbaColor` (`0xRRGGBBAA`) value type and pure-MoonBit CSS color parser/formatter.

///|
/// Unboxed 32-bit packed RGBA color (`0xRRGGBBAA`).
#derive(Eq, Debug)
pub struct RgbaColor(UInt32)

///|
/// Pack RGBA channels (`0..255`) into `0xRRGGBBAA` `UInt`.
pub fn rgba_u32(r : Int32, g : Int32, b : Int32, a~ : Int32 = 255) -> UInt32 {
  let rc = r.clamp(min=0, max=255).reinterpret_as_uint()
  let gc = g.clamp(min=0, max=255).reinterpret_as_uint()
  let bc = b.clamp(min=0, max=255).reinterpret_as_uint()
  let ac = a.clamp(min=0, max=255).reinterpret_as_uint()
  (rc << 24) | (gc << 16) | (bc << 8) | ac
}

///|
/// Convert `0xRRGGBB` RGB + alpha (`0..255`) to `0xRRGGBBAA`.
pub fn rgb_u32(rgb : UInt32, a~ : Int32 = 255) -> UInt32 {
  let ac = a.clamp(min=0, max=255).reinterpret_as_uint()
  ((rgb & 0xFFFFFFU) << 8) | ac
}

///|
/// Scale a `0xRRGGBBAA` color's alpha channel by `factor` (`0.0..=1.0`).
pub fn rgba_u32_with_alpha(rgba : UInt32, factor : Double) -> UInt32 {
  let a = (rgba & 0xFFU).reinterpret_as_int().to_double()
  let next_a = (a * factor.clamp(min=0.0, max=1.0))
    .round()
    .to_int()
    .clamp(min=0, max=255)
  (rgba & 0xFFFFFF00U) | next_a.reinterpret_as_uint()
}

///|
/// Format `0xRRGGBBAA` `UInt` as a CSS color string (`rgb(...)` or `rgba(...)`).
pub fn rgba_u32_to_css(rgba : UInt32) -> String {
  let r = ((rgba >> 24) & 0xFFU).reinterpret_as_int()
  let g = ((rgba >> 16) & 0xFFU).reinterpret_as_int()
  let b = ((rgba >> 8) & 0xFFU).reinterpret_as_int()
  let a = (rgba & 0xFFU).reinterpret_as_int()
  if a >= 255 {
    "rgb(\{r}, \{g}, \{b})"
  } else {
    let alpha = (a.to_double() / 255.0 * 1000.0).round() / 1000.0
    "rgba(\{r}, \{g}, \{b}, \{alpha})"
  }
}

///|
fn u32_hex_byte(n : UInt32) -> String {
  let hi = (n >> 4) & 0xFU
  let lo = n & 0xFU
  let hex_ch = fn(d : UInt32) -> Char {
    if d < 10U {
      Int32::unsafe_to_char(48 + d.reinterpret_as_int())
    } else {
      Int32::unsafe_to_char(87 + d.reinterpret_as_int())
    }
  }
  let buf = StringBuilder()
  buf.write_char(hex_ch(hi))
  buf.write_char(hex_ch(lo))
  buf.to_string()
}

///|
/// Format `0xRRGGBBAA` `UInt` as `#rrggbb` (when opaque) or `#rrggbbaa`.
pub fn rgba_u32_to_hex(rgba : UInt32) -> String {
  let r = (rgba >> 24) & 0xFFU
  let g = (rgba >> 16) & 0xFFU
  let b = (rgba >> 8) & 0xFFU
  let a = rgba & 0xFFU
  if a == 255U {
    "#" + u32_hex_byte(r) + u32_hex_byte(g) + u32_hex_byte(b)
  } else {
    "#" + u32_hex_byte(r) + u32_hex_byte(g) + u32_hex_byte(b) + u32_hex_byte(a)
  }
}

///|
/// Construct an `RgbaColor` from 8-bit channels (`0..255`).
pub fn RgbaColor::rgba(
  r : Int32,
  g : Int32,
  b : Int32,
  a~ : Int32 = 255,
) -> RgbaColor {
  RgbaColor(rgba_u32(r, g, b, a~))
}

///|
/// Construct an `RgbaColor` from a `0xRRGGBB` value and optional alpha (`0..255`).
pub fn RgbaColor::from_rgb(rgb : UInt32, a~ : Int32 = 255) -> RgbaColor {
  RgbaColor(rgb_u32(rgb, a~))
}

///|
/// Wrap a packed `0xRRGGBBAA` `UInt` as `RgbaColor`.
pub fn RgbaColor::from_u32(rgba : UInt32) -> RgbaColor {
  RgbaColor(rgba)
}

///|
/// Return the underlying packed `0xRRGGBBAA` `UInt`.
pub fn RgbaColor::to_u32(self : RgbaColor) -> UInt32 {
  self.0
}

///|
/// Return the red channel (`0..255`).
pub fn RgbaColor::r(self : RgbaColor) -> Int32 {
  ((self.0 >> 24) & 0xFFU).reinterpret_as_int()
}

///|
/// Return the green channel (`0..255`).
pub fn RgbaColor::g(self : RgbaColor) -> Int32 {
  ((self.0 >> 16) & 0xFFU).reinterpret_as_int()
}

///|
/// Return the blue channel (`0..255`).
pub fn RgbaColor::b(self : RgbaColor) -> Int32 {
  ((self.0 >> 8) & 0xFFU).reinterpret_as_int()
}

///|
/// Return the alpha channel (`0..255`).
pub fn RgbaColor::a(self : RgbaColor) -> Int32 {
  (self.0 & 0xFFU).reinterpret_as_int()
}

///|
/// Return transparent black (`0x00000000`).
pub fn RgbaColor::transparent() -> RgbaColor {
  RgbaColor(0x00000000U)
}

///|
/// Return opaque black (`0x000000FF`).
pub fn RgbaColor::black() -> RgbaColor {
  RgbaColor(0x000000FFU)
}

///|
/// Return opaque white (`0xFFFFFFFF`).
pub fn RgbaColor::white() -> RgbaColor {
  RgbaColor(0xFFFFFFFFU)
}

///|
/// Return a copy of this color with alpha scaled by `factor` (`0.0..=1.0`).
pub fn RgbaColor::with_alpha(self : RgbaColor, factor : Double) -> RgbaColor {
  RgbaColor(rgba_u32_with_alpha(self.0, factor))
}

///|
/// Format this color as CSS `rgb(...)` or `rgba(...)`.
pub fn RgbaColor::to_css(self : RgbaColor) -> String {
  rgba_u32_to_css(self.0)
}

///|
/// Format this color as `#rrggbb` or `#rrggbbaa`.
pub fn RgbaColor::to_hex(self : RgbaColor) -> String {
  rgba_u32_to_hex(self.0)
}

///|
fn hex_nibble(code : Int32) -> Int32? {
  if code >= 48 && code <= 57 {
    Some(code - 48)
  } else if code >= 97 && code <= 102 {
    Some(code - 97 + 10)
  } else if code >= 65 && code <= 70 {
    Some(code - 65 + 10)
  } else {
    None
  }
}

///|
fn hex_byte(s : String, i : Int32) -> Int32? {
  match (hex_nibble(s[i].to_int()), hex_nibble(s[i + 1].to_int())) {
    (Some(hi), Some(lo)) => Some((hi << 4) | lo)
    _ => None
  }
}

///|
fn is_hex_digits(s : String) -> Bool {
  if s.length() == 0 {
    return false
  }
  for c in s {
    if hex_nibble(c.to_int()) is None {
      return false
    }
  }
  true
}

///|
fn parse_hex_u32(raw : String) -> UInt32? {
  let digits = match raw.strip_prefix("#") {
    Some(rest) => rest.to_owned()
    None => raw
  }
  if !is_hex_digits(digits) {
    return None
  }
  match digits.length() {
    3 =>
      match
        (
          hex_nibble(digits[0].to_int()),
          hex_nibble(digits[1].to_int()),
          hex_nibble(digits[2].to_int()),
        ) {
        (Some(r), Some(g), Some(b)) =>
          Some(rgba_u32((r << 4) | r, (g << 4) | g, (b << 4) | b))
        _ => None
      }
    4 =>
      match
        (
          hex_nibble(digits[0].to_int()),
          hex_nibble(digits[1].to_int()),
          hex_nibble(digits[2].to_int()),
          hex_nibble(digits[3].to_int()),
        ) {
        (Some(r), Some(g), Some(b), Some(a)) =>
          Some(
            rgba_u32((r << 4) | r, (g << 4) | g, (b << 4) | b, a=(a << 4) | a),
          )
        _ => None
      }
    6 =>
      match (hex_byte(digits, 0), hex_byte(digits, 2), hex_byte(digits, 4)) {
        (Some(r), Some(g), Some(b)) => Some(rgba_u32(r, g, b))
        _ => None
      }
    8 =>
      match
        (
          hex_byte(digits, 0),
          hex_byte(digits, 2),
          hex_byte(digits, 4),
          hex_byte(digits, 6),
        ) {
        (Some(r), Some(g), Some(b), Some(a)) => Some(rgba_u32(r, g, b, a~))
        _ => None
      }
    _ => None
  }
}

///|
fn parse_double_opt_c(s : String) -> Double? {
  let t = s.trim().to_owned()
  if t.length() == 0 {
    return None
  }
  Some(@string.parse_double(t)) catch {
    _ => None
  }
}

///|
fn split_color_args(inner : String) -> Array[String] {
  let out : Array[String] = []
  let cur = StringBuilder()
  for c in inner {
    if c == ',' || c == '/' || c == ' ' || c == '\t' {
      let part = cur.to_string()
      if part.length() > 0 {
        out.push(part)
        cur.reset()
      }
    } else {
      cur.write_char(c)
    }
  }
  let tail = cur.to_string()
  if tail.length() > 0 {
    out.push(tail)
  }
  out
}

///|
fn parse_alpha_channel(tok : String) -> Int32? {
  match tok.strip_suffix("%") {
    Some(p) =>
      parse_double_opt_c(p.to_owned()).map(fn(v) {
        (v.clamp(min=0.0, max=100.0) / 100.0 * 255.0).round().to_int()
      })
    None =>
      parse_double_opt_c(tok).map(fn(v) {
        (v.clamp(min=0.0, max=1.0) * 255.0).round().to_int()
      })
  }
}

///|
fn parse_rgb_channel(tok : String) -> Int32? {
  match tok.strip_suffix("%") {
    Some(p) =>
      parse_double_opt_c(p.to_owned()).map(fn(v) {
        (v.clamp(min=0.0, max=100.0) / 100.0 * 255.0).round().to_int()
      })
    None =>
      parse_double_opt_c(tok).map(fn(v) {
        v.round().to_int().clamp(min=0, max=255)
      })
  }
}

///|
fn parse_rgb_fn(lower : String) -> UInt32? {
  let inner = match lower.strip_prefix("rgba(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(i) => i.to_owned()
        None => return None
      }
    None =>
      match lower.strip_prefix("rgb(") {
        Some(r) =>
          match r.strip_suffix(")") {
            Some(i) => i.to_owned()
            None => return None
          }
        None => return None
      }
  }
  let args = split_color_args(inner)
  if args.length() != 3 && args.length() != 4 {
    return None
  }
  match
    (
      parse_rgb_channel(args[0]),
      parse_rgb_channel(args[1]),
      parse_rgb_channel(args[2]),
    ) {
    (Some(r), Some(g), Some(b)) =>
      if args.length() == 4 {
        parse_alpha_channel(args[3]).map(fn(a) { rgba_u32(r, g, b, a~) })
      } else {
        Some(rgba_u32(r, g, b))
      }
    _ => None
  }
}

///|
fn hue_to_rgb(p : Double, q : Double, t_in : Double) -> Double {
  let mut t = t_in
  if t < 0.0 {
    t = t + 1.0
  }
  if t > 1.0 {
    t = t - 1.0
  }
  if t < 1.0 / 6.0 {
    p + (q - p) * 6.0 * t
  } else if t < 0.5 {
    q
  } else if t < 2.0 / 3.0 {
    p + (q - p) * (2.0 / 3.0 - t) * 6.0
  } else {
    p
  }
}

///|
fn parse_hsl_fn(lower : String) -> UInt32? {
  let inner = match lower.strip_prefix("hsla(") {
    Some(r) =>
      match r.strip_suffix(")") {
        Some(i) => i.to_owned()
        None => return None
      }
    None =>
      match lower.strip_prefix("hsl(") {
        Some(r) =>
          match r.strip_suffix(")") {
            Some(i) => i.to_owned()
            None => return None
          }
        None => return None
      }
  }
  let args = split_color_args(inner)
  if args.length() != 3 && args.length() != 4 {
    return None
  }
  let h_str = match args[0].strip_suffix("deg") {
    Some(x) => x.to_owned()
    None => args[0]
  }
  let s_str = match args[1].strip_suffix("%") {
    Some(x) => x.to_owned()
    None => args[1]
  }
  let l_str = match args[2].strip_suffix("%") {
    Some(x) => x.to_owned()
    None => args[2]
  }
  match
    (
      parse_double_opt_c(h_str),
      parse_double_opt_c(s_str),
      parse_double_opt_c(l_str),
    ) {
    (Some(h_deg), Some(s_pct), Some(l_pct)) => {
      let mut h = h_deg % 360.0 / 360.0
      if h < 0.0 {
        h = h + 1.0
      }
      let s = (s_pct / 100.0).clamp(min=0.0, max=1.0)
      let l = (l_pct / 100.0).clamp(min=0.0, max=1.0)
      let (rf, gf, bf) = if s == 0.0 {
        (l, l, l)
      } else {
        let q = if l < 0.5 { l * (1.0 + s) } else { l + s - l * s }
        let p = 2.0 * l - q
        (
          hue_to_rgb(p, q, h + 1.0 / 3.0),
          hue_to_rgb(p, q, h),
          hue_to_rgb(p, q, h - 1.0 / 3.0),
        )
      }
      let r = (rf * 255.0).round().to_int().clamp(min=0, max=255)
      let g = (gf * 255.0).round().to_int().clamp(min=0, max=255)
      let b = (bf * 255.0).round().to_int().clamp(min=0, max=255)
      if args.length() == 4 {
        parse_alpha_channel(args[3]).map(fn(a) { rgba_u32(r, g, b, a~) })
      } else {
        Some(rgba_u32(r, g, b))
      }
    }
    _ => None
  }
}

///|
/// Parse a CSS color string (`#rgb`, `#rgba`, `#rrggbb`, `#rrggbbaa`, `rgb(...)`,
/// `rgba(...)`, `hsl(...)`, `hsla(...)`, `oklch(...)`, `oklab(...)`, `lab(...)`,
/// `lch(...)`, `hwb(...)`, `color-mix(...)`, and CSS named colors) into `0xRRGGBBAA`.
pub fn parse_css_color(s : StringView) -> UInt32? {
  let t = s.to_owned().trim().to_owned()
  if t.length() == 0 {
    return None
  }
  if t.has_prefix("#") {
    return parse_hex_u32(t)
  }
  let lower = t.to_lower()
  match parse_named_css_color(lower) {
    Some(c) => return Some(c)
    None => ()
  }
  if lower.has_prefix("rgba(") || lower.has_prefix("rgb(") {
    return parse_rgb_fn(lower)
  }
  if lower.has_prefix("hsla(") || lower.has_prefix("hsl(") {
    return parse_hsl_fn(lower)
  }
  if lower.has_prefix("oklch(") {
    return parse_oklch_fn(lower)
  }
  if lower.has_prefix("oklab(") {
    return parse_oklab_fn(lower)
  }
  if lower.has_prefix("lab(") {
    return parse_lab_fn(lower)
  }
  if lower.has_prefix("lch(") {
    return parse_lch_fn(lower)
  }
  if lower.has_prefix("hwb(") {
    return parse_hwb_fn(lower)
  }
  if lower.has_prefix("color-mix(") {
    return parse_color_mix_fn(lower)
  }
  if is_hex_digits(t) {
    return parse_hex_u32(t)
  }
  None
}

///|
/// Parse a CSS color string into an `RgbaColor`.
pub fn RgbaColor::parse(s : StringView) -> RgbaColor? {
  parse_css_color(s).map(fn(u) { RgbaColor(u) })
}
