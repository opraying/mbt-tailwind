/// - **Overlay**: builder-values — Structured visual effect IR types (borders, corners, shadows, gradients, filters, transforms, transitions).

///|
/// Border line drawing style (`Solid | Dashed | Dotted | Double | None`).
#derive(Eq, Debug)
pub(all) enum BorderLineStyle {
  Solid
  Dashed
  Dotted
  Double
  None
}

///|
/// Return the default `BorderLineStyle` (`Solid`).
pub fn BorderLineStyle::default() -> BorderLineStyle {
  Solid
}

///|
/// Parse a CSS border-style keyword.
pub fn BorderLineStyle::parse(s : StringView) -> BorderLineStyle? {
  match s.to_owned() {
    "solid" => Some(Solid)
    "dashed" => Some(Dashed)
    "dotted" => Some(Dotted)
    "double" => Some(Double)
    "none" | "hidden" => Some(None)
    _ => Option::None
  }
}

///|
/// Return the CSS keyword for this `BorderLineStyle`.
pub fn BorderLineStyle::name(self : BorderLineStyle) -> String {
  match self {
    Solid => "solid"
    Dashed => "dashed"
    Dotted => "dotted"
    Double => "double"
    None => "none"
  }
}

///|
/// Per-side border widths, colors (`0xRRGGBBAA`), and line style.
#derive(Eq, Debug)
pub(all) struct BorderSides {
  mut top_width : Double
  mut right_width : Double
  mut bottom_width : Double
  mut left_width : Double
  mut top_color : UInt32
  mut right_color : UInt32
  mut bottom_color : UInt32
  mut left_color : UInt32
  mut style : BorderLineStyle
}

///|
/// Construct a zero-width `BorderSides` specification.
pub fn BorderSides::none() -> BorderSides {
  {
    top_width: 0.0,
    right_width: 0.0,
    bottom_width: 0.0,
    left_width: 0.0,
    top_color: 0x000000FFU,
    right_color: 0x000000FFU,
    bottom_color: 0x000000FFU,
    left_color: 0x000000FFU,
    style: Solid,
  }
}

///|
/// Construct a uniform `BorderSides` specification with equal width and color on all four edges.
pub fn BorderSides::uniform(
  width : Double,
  color : UInt32,
  style~ : BorderLineStyle = Solid,
) -> BorderSides {
  let w = width.max(0.0)
  {
    top_width: w,
    right_width: w,
    bottom_width: w,
    left_width: w,
    top_color: color,
    right_color: color,
    bottom_color: color,
    left_color: color,
    style,
  }
}

///|
/// Return a shallow copy of this `BorderSides`.
pub fn BorderSides::copy(self : BorderSides) -> BorderSides {
  {
    top_width: self.top_width,
    right_width: self.right_width,
    bottom_width: self.bottom_width,
    left_width: self.left_width,
    top_color: self.top_color,
    right_color: self.right_color,
    bottom_color: self.bottom_color,
    left_color: self.left_color,
    style: self.style,
  }
}

///|
/// Return `true` when at least one border edge has positive width and non-zero alpha.
pub fn BorderSides::is_visible(self : BorderSides) -> Bool {
  if self.style == None {
    return false
  }
  (self.top_width > 0.0 && (self.top_color & 0xFFU) > 0U) ||
  (self.right_width > 0.0 && (self.right_color & 0xFFU) > 0U) ||
  (self.bottom_width > 0.0 && (self.bottom_color & 0xFFU) > 0U) ||
  (self.left_width > 0.0 && (self.left_color & 0xFFU) > 0U)
}

///|
/// Corner curve geometry (`Circular | Continuous | Bevel | Square`).
#derive(Eq, Debug)
pub(all) enum CornerCurve {
  Circular
  Continuous
  Bevel
  Square
}

///|
/// Parse a corner-curve keyword (`circular`, `continuous`, `squircle`, `bevel`, `square`).
pub fn CornerCurve::parse(s : StringView) -> CornerCurve? {
  match s.to_owned().trim().to_lower() {
    "circular" | "round" => Some(Circular)
    "continuous" | "squircle" => Some(Continuous)
    "bevel" => Some(Bevel)
    "square" | "none" => Some(Square)
    _ => Option::None
  }
}

///|
/// Return the canonical name of this `CornerCurve`.
pub fn CornerCurve::name(self : CornerCurve) -> String {
  match self {
    Circular => "circular"
    Continuous => "continuous"
    Bevel => "bevel"
    Square => "square"
  }
}

///|
/// Per-corner radii with explicit corner curve geometry.
#derive(Eq, Debug)
pub(all) struct CornerRadiiSpec {
  mut tl : Double
  mut tr : Double
  mut br : Double
  mut bl : Double
  mut curve : CornerCurve
}

///|
/// Construct zero-radius corners with the given curve.
pub fn CornerRadiiSpec::zero(
  curve~ : CornerCurve = Circular,
) -> CornerRadiiSpec {
  { tl: 0.0, tr: 0.0, br: 0.0, bl: 0.0, curve, }
}

///|
/// Construct uniform corner radii across all four corners.
pub fn CornerRadiiSpec::all(
  r : Double,
  curve~ : CornerCurve = Circular,
) -> CornerRadiiSpec {
  let v = r.max(0.0)
  { tl: v, tr: v, br: v, bl: v, curve, }
}

///|
/// Construct per-corner radii (`tl`, `tr`, `br`, `bl`).
pub fn CornerRadiiSpec::from_corners(
  tl~ : Double,
  tr~ : Double,
  br~ : Double,
  bl~ : Double,
  curve~ : CornerCurve = Circular,
) -> CornerRadiiSpec {
  { tl: tl.max(0.0), tr: tr.max(0.0), br: br.max(0.0), bl: bl.max(0.0), curve, }
}

///|
/// Return a copy of this `CornerRadiiSpec`.
pub fn CornerRadiiSpec::copy(self : CornerRadiiSpec) -> CornerRadiiSpec {
  { tl: self.tl, tr: self.tr, br: self.br, bl: self.bl, curve: self.curve, }
}

///|
/// Format this `CornerRadiiSpec` as a CSS `border-radius` value.
pub fn CornerRadiiSpec::to_css(self : CornerRadiiSpec) -> String {
  if self.curve == Square {
    return "0px"
  }
  if self.tl == self.tr && self.tr == self.br && self.br == self.bl {
    "\{self.tl}px"
  } else {
    "\{self.tl}px \{self.tr}px \{self.br}px \{self.bl}px"
  }
}

///|
/// Single layer of `box-shadow` (`dx`, `dy`, `blur`, `spread`, `color` as `0xRRGGBBAA`, `inset`).
///
/// A non-empty `token` names a semantic color token (`edge`, `primary`, ...)
/// that paints the layer instead of `color`, so one shadow follows the light
/// and dark palettes; `color` is then the fallback for consumers that do not
/// resolve tokens (see `DesignSystemSpec::resolve_shadow_layers`).
#derive(Eq, Debug)
pub(all) struct BoxShadowSpec {
  dx : Double
  dy : Double
  blur : Double
  spread : Double
  color : UInt32
  inset : Bool
  token : String
}

///|
/// Keep only CSS-identifier-safe characters (`A-Z a-z 0-9 - _`) of a token or
/// custom-property name.
pub fn css_ident_safe(s : StringView) -> String {
  let out = StringBuilder()
  for ch in s {
    if (ch >= 'a' && ch <= 'z') ||
      (ch >= 'A' && ch <= 'Z') ||
      (ch >= '0' && ch <= '9') ||
      ch == '-' ||
      ch == '_' {
      out.write_char(ch)
    }
  }
  out.to_string()
}

///|
/// Construct a `BoxShadowSpec` layer with clamped non-negative blur.
pub fn BoxShadowSpec::new(
  dx~ : Double = 0.0,
  dy~ : Double = 0.0,
  blur~ : Double = 0.0,
  spread~ : Double = 0.0,
  color~ : UInt32 = 0x0000001AU,
  inset~ : Bool = false,
  token~ : StringView = "",
) -> BoxShadowSpec {
  {
    dx,
    dy,
    blur: blur.max(0.0),
    spread,
    color,
    inset,
    token: css_ident_safe(token),
  }
}

///|
/// CSS color of this layer: `var(--color-<token>)` when `token` is set,
/// otherwise the literal `color`.
pub fn BoxShadowSpec::color_css(self : BoxShadowSpec) -> String {
  if self.token.length() > 0 {
    "var(--color-\{self.token})"
  } else {
    rgba_u32_to_css(self.color)
  }
}

///|
/// Return `true` when this shadow layer has non-zero alpha.
pub fn BoxShadowSpec::is_visible(self : BoxShadowSpec) -> Bool {
  (self.color & 0xFFU) > 0U
}

///|
/// Format this shadow layer as a CSS `box-shadow` entry.
pub fn BoxShadowSpec::to_css(self : BoxShadowSpec) -> String {
  let prefix = if self.inset { "inset " } else { "" }
  let c = self.color_css()
  "\{prefix}\{self.dx}px \{self.dy}px \{self.blur}px \{self.spread}px \{c}"
}

///|
/// Format a slice of `BoxShadowSpec` layers as a CSS `box-shadow` property value.
pub fn box_shadows_to_css(layers : ArrayView[BoxShadowSpec]) -> String {
  if layers.length() == 0 {
    return "none"
  }
  let parts : Array[String] = []
  for l in layers {
    parts.push(l.to_css())
  }
  parts.join(", ")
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
fn parse_shadow_px(tok : String) -> Double? {
  let t = tok.trim().to_owned()
  if t == "0" {
    return Some(0.0)
  }
  match t.strip_suffix("px") {
    Some(n) => parse_double_opt_c(n.to_owned())
    None =>
      match t.strip_suffix("rem") {
        Some(n) => parse_double_opt_c(n.to_owned()).map(fn(v) { v * 16.0 })
        None =>
          match t.strip_suffix("pt") {
            Some(n) => parse_double_opt_c(n.to_owned())
            None => parse_double_opt_c(t)
          }
      }
  }
}

///|
fn split_ws_tokens(s : String) -> Array[String] {
  let out : Array[String] = []
  let mut start = -1
  let mut i = 0
  let mut depth = 0
  for c in s {
    if c == '(' {
      depth += 1
    } else if c == ')' && depth > 0 {
      depth -= 1
    }
    if depth == 0 && (c == ' ' || c == '\t' || c == '\n' || c == '\r') {
      if start >= 0 {
        out.push(s.clamped_view(start~, end=i).to_owned())
        start = -1
      }
    } else if start < 0 {
      start = i
    }
    i = i + 1
  }
  if start >= 0 {
    out.push(s.clamped_view(start~).to_owned())
  }
  out
}

///|
/// Parse a CSS `box-shadow` string (comma-separated layers) into `Array[BoxShadowSpec]`.
pub fn parse_box_shadows(raw : StringView) -> Array[BoxShadowSpec]? {
  let s = raw.to_owned()
  let out : Array[BoxShadowSpec] = []
  // Layers are separated by *top-level* commas only: `rgba(0,0,0,.3)` /
  // `color-mix(...)` arguments keep their commas and inner spaces.
  for part in grad_split_top_level_commas(s) {
    let tokens = split_ws_tokens(part.trim().to_owned())
    if tokens.length() == 0 {
      continue
    }
    let mut inset = false
    let nums : Array[Double] = []
    let mut col : UInt32 = 0x00000040U
    let mut token = ""
    for tok in tokens {
      if tok == "inset" {
        inset = true
      } else if tok.strip_prefix("var(--color-") is Some(rest) &&
        rest.strip_suffix(")") is Some(name) {
        token = name.to_owned()
      } else {
        match parse_shadow_px(tok) {
          Some(n) => nums.push(n)
          None =>
            match parse_css_color(tok) {
              Some(c) => col = c
              None => ()
            }
        }
      }
    }
    if nums.length() >= 2 {
      let dx = nums[0]
      let dy = nums[1]
      let blur = if nums.length() >= 3 { nums[2] } else { 0.0 }
      let spread = if nums.length() >= 4 { nums[3] } else { 0.0 }
      out.push(
        BoxShadowSpec::new(dx~, dy~, blur~, spread~, color=col, inset~, token~),
      )
    } else {
      return None
    }
  }
  if out.length() > 0 {
    Some(out)
  } else {
    None
  }
}

///|
/// Structured outline around the border box.
#derive(Eq, Debug)
pub(all) struct OutlineSpec {
  width : Double
  offset : Double
  color : UInt32
  style : BorderLineStyle
}

///|
/// Construct a zero-width `OutlineSpec`.
pub fn OutlineSpec::none() -> OutlineSpec {
  { width: 0.0, offset: 0.0, color: 0x000000FFU, style: Solid, }
}

///|
/// Return `true` when this outline has positive width, visible style, and non-zero alpha.
pub fn OutlineSpec::is_visible(self : OutlineSpec) -> Bool {
  self.width > 0.0 && self.style != None && (self.color & 0xFFU) > 0U
}

///|
/// Single color stop in a gradient (`color` as `0xRRGGBBAA`, normalized `position` in `0.0..=1.0`).
#derive(Eq, Debug)
pub(all) struct GradientStop {
  color : UInt32
  position : Double
}

///|
/// Construct a `GradientStop`.
pub fn GradientStop::new(color : UInt32, position : Double) -> GradientStop {
  { color, position: position.clamp(min=0.0, max=1.0), }
}

///|
/// Format this `GradientStop` as a CSS gradient stop string.
pub fn GradientStop::to_css(self : GradientStop) -> String {
  let pct = (self.position * 1000.0).round() / 10.0
  "\{rgba_u32_to_css(self.color)} \{pct}%"
}

///|
/// Linear gradient specification with angle in degrees and ordered stops.
#derive(Eq, Debug)
pub(all) struct LinearGradientSpec {
  angle_deg : Double
  stops : Array[GradientStop]
}

///|
/// Construct a `LinearGradientSpec` from an angle and slice of stops.
pub fn LinearGradientSpec::new(
  angle_deg : Double,
  stops : ArrayView[GradientStop],
) -> LinearGradientSpec {
  let copied : Array[GradientStop] = []
  for s in stops {
    copied.push(s)
  }
  { angle_deg, stops: copied, }
}

///|
/// Format this `LinearGradientSpec` as a CSS `linear-gradient(...)` expression.
pub fn LinearGradientSpec::to_css(self : LinearGradientSpec) -> String {
  let body = self.stops.map(fn(s) { s.to_css() }).join(", ")
  "linear-gradient(\{self.angle_deg}deg, \{body})"
}

///|
/// Radial gradient specification with ordered color stops.
#derive(Eq, Debug)
pub(all) struct RadialGradientSpec {
  stops : Array[GradientStop]
}

///|
/// Construct a `RadialGradientSpec` from a slice of stops.
pub fn RadialGradientSpec::new(
  stops : ArrayView[GradientStop],
) -> RadialGradientSpec {
  let copied : Array[GradientStop] = []
  for s in stops {
    copied.push(s)
  }
  { stops: copied, }
}

///|
/// Format this `RadialGradientSpec` as a CSS `radial-gradient(...)` expression.
pub fn RadialGradientSpec::to_css(self : RadialGradientSpec) -> String {
  let body = self.stops.map(fn(s) { s.to_css() }).join(", ")
  "radial-gradient(\{body})"
}

///|
/// Gradient geometry kind (`Linear(angle_deg) | Radial | Conic`).
#derive(Eq, Debug)
pub(all) enum GradientKindSpec {
  Linear(Double)
  LinearIn(Double, String)
  Radial
  RadialCustom(String)
  Conic
  ConicFrom(Double, String)
}

///|
/// Unified gradient background specification (`Linear | Radial | Conic`).
#derive(Eq, Debug)
pub(all) struct GradientSpec {
  kind : GradientKindSpec
  stops : Array[GradientStop]
}

///|
/// Construct a `GradientSpec` from a geometry kind and slice of stops.
pub fn GradientSpec::new(
  kind : GradientKindSpec,
  stops : ArrayView[GradientStop],
) -> GradientSpec {
  let copied : Array[GradientStop] = []
  for s in stops {
    copied.push(s)
  }
  { kind, stops: copied, }
}

///|
/// Return a `LinearGradientSpec` if this gradient is linear.
pub fn GradientSpec::to_linear(self : GradientSpec) -> LinearGradientSpec? {
  match self.kind {
    Linear(angle_deg) | LinearIn(angle_deg, _) =>
      Some({ angle_deg, stops: self.stops.copy(), })
    _ => None
  }
}

///|
/// Return a `RadialGradientSpec` if this gradient is radial.
pub fn GradientSpec::to_radial(self : GradientSpec) -> RadialGradientSpec? {
  match self.kind {
    Radial | RadialCustom(_) => Some({ stops: self.stops.copy(), })
    _ => None
  }
}

///|
/// Format this `GradientSpec` as a CSS gradient function string.
pub fn GradientSpec::to_css(self : GradientSpec) -> String {
  let body = self.stops.map(fn(s) { s.to_css() }).join(", ")
  match self.kind {
    Linear(angle_deg) => "linear-gradient(\{angle_deg}deg, \{body})"
    LinearIn(angle_deg, interp) =>
      "linear-gradient(\{angle_deg}deg \{interp}, \{body})"
    Radial => "radial-gradient(\{body})"
    RadialCustom(prelude) => "radial-gradient(\{prelude}, \{body})"
    Conic => "conic-gradient(\{body})"
    ConicFrom(angle_deg, interp) =>
      if interp.length() > 0 {
        "conic-gradient(from \{angle_deg}deg \{interp}, \{body})"
      } else {
        "conic-gradient(from \{angle_deg}deg, \{body})"
      }
  }
}

///|
/// Structured CSS filter / backdrop-filter specification.
#derive(Eq, Debug)
pub(all) struct FilterSpec {
  mut blur_px : Double?
  mut brightness : Double?
  mut contrast : Double?
  mut grayscale : Double?
  mut saturate : Double?
  mut sepia : Double?
  mut hue_rotate_deg : Double?
  mut invert : Double?
  mut opacity : Double?
  mut drop_shadow : String?
}

///|
/// Construct an empty `FilterSpec` with no filter operations set.
pub fn FilterSpec::default() -> FilterSpec {
  {
    blur_px: None,
    brightness: None,
    contrast: None,
    grayscale: None,
    saturate: None,
    sepia: None,
    hue_rotate_deg: None,
    invert: None,
    opacity: None,
    drop_shadow: None,
  }
}

///|
/// Return a copy of this `FilterSpec`.
pub fn FilterSpec::copy(self : FilterSpec) -> FilterSpec {
  {
    blur_px: self.blur_px,
    brightness: self.brightness,
    contrast: self.contrast,
    grayscale: self.grayscale,
    saturate: self.saturate,
    sepia: self.sepia,
    hue_rotate_deg: self.hue_rotate_deg,
    invert: self.invert,
    opacity: self.opacity,
    drop_shadow: self.drop_shadow,
  }
}

///|
/// Return `true` when no filter operations are active.
pub fn FilterSpec::is_empty(self : FilterSpec) -> Bool {
  self.blur_px is None &&
  self.brightness is None &&
  self.contrast is None &&
  self.grayscale is None &&
  self.saturate is None &&
  self.sepia is None &&
  self.hue_rotate_deg is None &&
  self.invert is None &&
  self.opacity is None &&
  self.drop_shadow is None
}

///|
/// Format this `FilterSpec` as a CSS `filter` / `backdrop-filter` value.
pub fn FilterSpec::to_css(self : FilterSpec) -> String {
  let parts : Array[String] = []
  match self.blur_px {
    Some(v) if v > 0.0 => parts.push("blur(\{v}px)")
    _ => ()
  }
  match self.brightness {
    Some(v) => parts.push("brightness(\{v})")
    None => ()
  }
  match self.contrast {
    Some(v) => parts.push("contrast(\{v})")
    None => ()
  }
  match self.grayscale {
    Some(v) => parts.push("grayscale(\{v})")
    None => ()
  }
  match self.saturate {
    Some(v) => parts.push("saturate(\{v})")
    None => ()
  }
  match self.sepia {
    Some(v) => parts.push("sepia(\{v})")
    None => ()
  }
  match self.hue_rotate_deg {
    Some(v) => parts.push("hue-rotate(\{v}deg)")
    None => ()
  }
  match self.invert {
    Some(v) => parts.push("invert(\{v})")
    None => ()
  }
  match self.opacity {
    Some(v) => parts.push("opacity(\{v})")
    None => ()
  }
  match self.drop_shadow {
    Some(ds) if ds.length() > 0 && ds != "none" =>
      parts.push("drop-shadow(\{ds})")
    _ => ()
  }
  if parts.length() == 0 {
    "none"
  } else {
    parts.join(" ")
  }
}

///|
/// Canonical 2D/3D CSS transform operations.
#derive(Eq, Debug)
pub(all) enum TransformOp {
  TranslateX(Double)
  TranslateY(Double)
  TranslateZ(Double)
  TranslateXPercent(Double)
  TranslateYPercent(Double)
  ScaleX(Double)
  ScaleY(Double)
  ScaleZ(Double)
  RotateDeg(Double)
  RotateX(Double)
  RotateY(Double)
  RotateZ(Double)
  SkewX(Double)
  SkewY(Double)
  Perspective(Double)
}

///|
/// Format a single `TransformOp` as a CSS transform function.
pub fn TransformOp::to_css(self : TransformOp) -> String {
  match self {
    TranslateX(v) => "translateX(\{v}px)"
    TranslateY(v) => "translateY(\{v}px)"
    TranslateZ(v) => "translateZ(\{v}px)"
    TranslateXPercent(v) => "translateX(\{v}%)"
    TranslateYPercent(v) => "translateY(\{v}%)"
    ScaleX(v) => "scaleX(\{v})"
    ScaleY(v) => "scaleY(\{v})"
    ScaleZ(v) => "scaleZ(\{v})"
    RotateDeg(v) => "rotate(\{v}deg)"
    RotateX(v) => "rotateX(\{v}deg)"
    RotateY(v) => "rotateY(\{v}deg)"
    RotateZ(v) => "rotateZ(\{v}deg)"
    SkewX(v) => "skewX(\{v}deg)"
    SkewY(v) => "skewY(\{v}deg)"
    Perspective(v) => "perspective(\{v}px)"
  }
}

///|
/// Format a slice of `TransformOp` values as a CSS `transform` property value.
pub fn transforms_to_css(ops : ArrayView[TransformOp]) -> String {
  if ops.length() == 0 {
    return "none"
  }
  let parts : Array[String] = []
  for op in ops {
    parts.push(op.to_css())
  }
  parts.join(" ")
}

///|
/// Structured CSS transform list with optional `transform-origin`.
#derive(Eq, Debug)
pub(all) struct TransformSpec {
  ops : Array[TransformOp]
  mut origin : String?
}

///|
/// Construct an empty `TransformSpec`.
pub fn TransformSpec::default() -> TransformSpec {
  { ops: [], origin: None, }
}

///|
/// Return a copy of this `TransformSpec`.
pub fn TransformSpec::copy(self : TransformSpec) -> TransformSpec {
  { ops: self.ops.copy(), origin: self.origin, }
}

///|
/// Format this `TransformSpec` as a CSS `transform` value.
pub fn TransformSpec::to_css(self : TransformSpec) -> String {
  transforms_to_css(self.ops)
}

///|
/// Structured CSS transition timing with optional spring parameters `(stiffness, damping, mass)`.
#derive(Eq, Debug)
pub(all) struct TransitionSpec {
  duration_ms : Double
  delay_ms : Double
  spring : (Double, Double, Double)?
}

///|
/// Construct a `TransitionSpec`.
pub fn TransitionSpec::new(
  duration_ms~ : Double = 150.0,
  delay_ms~ : Double = 0.0,
  spring~ : (Double, Double, Double)? = None,
) -> TransitionSpec {
  { duration_ms: duration_ms.max(0.0), delay_ms: delay_ms.max(0.0), spring, }
}

///|
/// Return total transition wall time in seconds (`(duration_ms + delay_ms) / 1000`).
pub fn TransitionSpec::total_seconds(self : TransitionSpec) -> Double {
  (self.duration_ms.max(0.0) + self.delay_ms.max(0.0)) / 1000.0
}

///|
/// Format this `TransitionSpec` as CSS duration and delay declarations.
pub fn TransitionSpec::to_css(self : TransitionSpec) -> String {
  "transition-duration: \{self.duration_ms}ms; transition-delay: \{self.delay_ms}ms;"
}
