/// - **Overlay**: builder-values — Canonical Tailwind v4 bitmasks, `TwContext`, `VariantRank`, `VariantCondition`, `TwDecl` IR, and `CompiledClassList`.

///|
/// Interaction state bit: `:active` / pressed.
pub const TW_STATE_PRESSED : UInt32 = 1U

///|
/// Interaction state bit: `:hover`.
pub const TW_STATE_HOVERED : UInt32 = 2U

///|
/// Interaction state bit: `:focus`.
pub const TW_STATE_FOCUSED : UInt32 = 4U

///|
/// Interaction state bit: `:disabled`.
pub const TW_STATE_DISABLED : UInt32 = 8U

///|
/// Interaction state bit: `:focus-within`.
pub const TW_STATE_FOCUS_WITHIN : UInt32 = 16U

///|
/// Interaction state bit: `selected:` / `aria-selected:`.
pub const TW_STATE_SELECTED : UInt32 = 32U

///|
/// Interaction state bit: `:checked` / `aria-checked:`.
pub const TW_STATE_CHECKED : UInt32 = 64U

///|
/// Interaction state bit: `:indeterminate`.
pub const TW_STATE_INDETERMINATE : UInt32 = 128U

///|
/// Interaction state bit: `:focus-visible`.
pub const TW_STATE_FOCUS_VISIBLE : UInt32 = 256U

///|
/// Interaction state bit: `expanded:` / `aria-expanded:`.
pub const TW_STATE_EXPANDED : UInt32 = 512U

///|
/// Interaction state bit: `aria-pressed:`.
pub const TW_STATE_ARIA_PRESSED : UInt32 = 1024U

///|
/// Interaction state bit: `busy:` / `aria-busy:`.
pub const TW_STATE_BUSY : UInt32 = 2048U

///|
/// Interaction state bit: `invalid:` / `aria-invalid:`.
pub const TW_STATE_INVALID : UInt32 = 4096U

///|
/// Interaction state bit: `open:` (`[open]` / `data-open`).
pub const TW_STATE_OPEN : UInt32 = 8192U

///|
/// Combined interaction mask gated off automatically when `TW_STATE_DISABLED` is set.
pub const TW_STATE_INTERACTION : UInt32 = 1U | 2U | 4U | 16U | 256U

///|
/// Sibling position bit: `:first-child`.
pub const TW_POS_FIRST : UInt32 = 1U

///|
/// Sibling position bit: `:last-child`.
pub const TW_POS_LAST : UInt32 = 2U

///|
/// Sibling position bit: `:nth-child(odd)`.
pub const TW_POS_ODD : UInt32 = 4U

///|
/// Sibling position bit: `:nth-child(even)`.
pub const TW_POS_EVEN : UInt32 = 8U

///|
/// Sibling position bit: `:only-child`.
pub const TW_POS_ONLY : UInt32 = 16U

///|
/// Dependency bit: dark/light mode (`dark:`, `light:`, semantic theme colors).
pub const TW_DEP_DARK : UInt32 = 1U

///|
/// Dependency bit: viewport width (`sm:`..`2xl:`, `max-*`, `min-[...]`, `landscape:`/`portrait:`).
pub const TW_DEP_WIDTH : UInt32 = 2U

///|
/// Dependency bit: viewport height (`landscape:` / `portrait:`).
pub const TW_DEP_HEIGHT : UInt32 = 4U

///|
/// Dependency bit: writing direction (`rtl:`, `ltr:`).
pub const TW_DEP_RTL : UInt32 = 8U

///|
/// Dependency bit: element states or ARIA attributes.
pub const TW_DEP_STATE : UInt32 = 16U

///|
/// Dependency bit: ancestor group states or selectors (`group-*:`, `group-[...]:`).
pub const TW_DEP_GROUP : UInt32 = 32U

///|
/// Dependency bit: sibling position (`first:`, `last:`, `only:`, `odd:`, `even:`).
pub const TW_DEP_POSITION : UInt32 = 64U

///|
/// Dependency bit: reduced-motion preference (`motion-safe:`, `motion-reduce:`).
pub const TW_DEP_MOTION : UInt32 = 128U

///|
/// Dependency bit: design-system semantic theme token resolution.
pub const TW_DEP_THEME : UInt32 = 256U

///|
/// Dependency bit: `currentColor` inheritance.
pub const TW_DEP_CURRENT_COLOR : UInt32 = 512U

///|
/// Dependency bit: `data-*` attribute predicates.
pub const TW_DEP_DATA : UInt32 = 1024U

///|
/// Dependency bit: container query widths (`@xs:`..`@7xl:`, `@md/name:`).
pub const TW_DEP_CONTAINER : UInt32 = 2048U

///|
/// Dependency bit: preceding sibling peer states or selectors (`peer-*:`, `peer-[...]:`).
pub const TW_DEP_PEER : UInt32 = 4096U

///|
/// Combined environment dependency mask (`TW_DEP_DARK | TW_DEP_MOTION`).
pub const TW_DEP_ENV : UInt32 = TW_DEP_DARK | TW_DEP_MOTION

///|
/// Evaluation context passed to `CompiledClassList::resolve`, `apply`, and `VariantCondition::matches`.
#derive(Eq, Debug)
pub(all) struct TwContext {
  dark : Bool
  window_width : Double
  window_height : Double
  container_width : Double
  container_widths : Map[String, Double]
  rtl : Bool
  reduce_motion : Bool
  states : UInt32
  position : UInt32
  group_states : Map[String, UInt32]
  group_attrs : Map[String, Map[String, String]]
  peer_states : Map[String, UInt32]
  peer_attrs : Map[String, Map[String, String]]
  data_attrs : Map[String, String]
  aria_attrs : Map[String, String]
  current_color : UInt32
}

///|
/// Return the default evaluation context (`1024x768`, light mode, LTR, no active states).
pub fn TwContext::default() -> TwContext {
  {
    dark: false,
    window_width: 1024.0,
    window_height: 768.0,
    container_width: 1024.0,
    container_widths: Map([]),
    rtl: false,
    reduce_motion: false,
    states: 0U,
    position: 0U,
    group_states: Map([]),
    group_attrs: Map([]),
    peer_states: Map([]),
    peer_attrs: Map([]),
    data_attrs: Map([]),
    aria_attrs: Map([]),
    current_color: 0x000000FFU,
  }
}

///|
/// Compute the incremental `TW_DEP_*` dirty bitmask between two `TwContext` snapshots.
/// Nodes whose `compiled.deps & dirty == 0U` can skip style re-evaluation in O(1).
pub fn TwContext::diff_deps(before : TwContext, after : TwContext) -> UInt32 {
  let mut dirty = 0U
  if before.dark != after.dark {
    dirty = dirty | TW_DEP_DARK
  }
  if before.window_width != after.window_width {
    dirty = dirty | TW_DEP_WIDTH
  }
  if before.window_height != after.window_height {
    dirty = dirty | TW_DEP_HEIGHT
  }
  if before.container_width != after.container_width ||
    before.container_widths != after.container_widths {
    dirty = dirty | TW_DEP_CONTAINER
  }
  if before.rtl != after.rtl {
    dirty = dirty | TW_DEP_RTL
  }
  if before.reduce_motion != after.reduce_motion {
    dirty = dirty | TW_DEP_MOTION
  }
  if before.states != after.states || before.aria_attrs != after.aria_attrs {
    dirty = dirty | TW_DEP_STATE
  }
  if before.position != after.position {
    dirty = dirty | TW_DEP_POSITION
  }
  if before.group_states != after.group_states ||
    before.group_attrs != after.group_attrs {
    dirty = dirty | TW_DEP_GROUP
  }
  if before.peer_states != after.peer_states ||
    before.peer_attrs != after.peer_attrs {
    dirty = dirty | TW_DEP_PEER
  }
  if before.data_attrs != after.data_attrs {
    dirty = dirty | TW_DEP_DATA
  }
  if before.current_color != after.current_color {
    dirty = dirty | TW_DEP_CURRENT_COLOR
  }
  dirty
}

///|
/// Sort key for a single variant in Tailwind v4's deterministic cascade order.
#derive(Eq, Debug)
pub(all) struct RankKey {
  order : Int32
  unit : Int32
  value : Int64
  name : String
}

///|
/// Construct a simple `RankKey` with the given precedence `order`.
pub fn RankKey::simple(order : Int32) -> RankKey {
  { order, unit: 0, value: 0L, name: "", }
}

///|
/// Compare two `RankKey` values lexicographically (`-1`, `0`, or `1`).
pub fn RankKey::compare(self : RankKey, other : RankKey) -> Int32 {
  if self.order != other.order {
    return if self.order < other.order { -1 } else { 1 }
  }
  if self.unit != other.unit {
    return if self.unit < other.unit { -1 } else { 1 }
  }
  if self.value != other.value {
    return if self.value < other.value { -1 } else { 1 }
  }
  self.name.compare(other.name)
}

///|
/// Compound variant cascade rank: keys sorted highest-first and compared lexicographically.
#derive(Eq, Debug)
pub(all) struct VariantRank {
  keys : Array[RankKey]
}

///|
/// Construct an empty `VariantRank` representing an unprefixed utility rule.
pub fn VariantRank::empty() -> VariantRank {
  { keys: [], }
}

///|
/// Insert a `RankKey` into this `VariantRank` in descending order, deduplicating exact matches.
pub fn VariantRank::add(self : VariantRank, key : RankKey) -> Unit {
  let mut i = 0
  while i < self.keys.length() {
    let cmp = key.compare(self.keys[i])
    if cmp == 0 {
      return
    }
    if cmp > 0 {
      self.keys.insert(i, key)
      return
    }
    i = i + 1
  }
  self.keys.push(key)
}

///|
/// Compare two compound `VariantRank` values in Tailwind v4 cascade order.
pub fn VariantRank::compare(self : VariantRank, other : VariantRank) -> Int32 {
  let n = if self.keys.length() < other.keys.length() {
    self.keys.length()
  } else {
    other.keys.length()
  }
  let mut i = 0
  while i < n {
    let cmp = self.keys[i].compare(other.keys[i])
    if cmp != 0 {
      return cmp
    }
    i = i + 1
  }
  if self.keys.length() == other.keys.length() {
    0
  } else if self.keys.length() < other.keys.length() {
    -1
  } else {
    1
  }
}

///|
/// Named or anonymous container query constraint (`@md:`, `@max-lg/card:`).
#derive(Eq, Debug)
pub(all) struct ContainerConstraint {
  name : String
  min_width : Double?
  max_width : Double?
}

///|
/// Variant predicates for a single compiled rule (all predicates must match).
#derive(Eq, Debug)
pub(all) struct VariantCondition {
  mut dark : Bool?
  mut min_width : Double?
  mut max_width : Double?
  mut container_min_width : Double?
  mut container_max_width : Double?
  container_queries : Array[ContainerConstraint]
  mut landscape : Bool?
  mut rtl : Bool?
  mut reduce_motion : Bool?
  mut states : UInt32
  mut not_states : UInt32
  mut position : UInt32
  mut group : (String, UInt32)?
  group_selectors : Array[(String, String)]
  mut peer : (String, UInt32)?
  peer_selectors : Array[(String, String)]
  data_attrs : Array[(String, String?)]
  aria_attrs : Array[(String, String?)]
}

///|
/// Construct an unconditional `VariantCondition` matching every context.
pub fn VariantCondition::default() -> VariantCondition {
  {
    dark: None,
    min_width: None,
    max_width: None,
    container_min_width: None,
    container_max_width: None,
    container_queries: [],
    landscape: None,
    rtl: None,
    reduce_motion: None,
    states: 0U,
    not_states: 0U,
    position: 0U,
    group: None,
    group_selectors: [],
    peer: None,
    peer_selectors: [],
    data_attrs: [],
    aria_attrs: [],
  }
}

///|
/// Return a deep copy of this `VariantCondition`.
pub fn VariantCondition::copy(self : VariantCondition) -> VariantCondition {
  {
    dark: self.dark,
    min_width: self.min_width,
    max_width: self.max_width,
    container_min_width: self.container_min_width,
    container_max_width: self.container_max_width,
    container_queries: self.container_queries.copy(),
    landscape: self.landscape,
    rtl: self.rtl,
    reduce_motion: self.reduce_motion,
    states: self.states,
    not_states: self.not_states,
    position: self.position,
    group: self.group,
    group_selectors: self.group_selectors.copy(),
    peer: self.peer,
    peer_selectors: self.peer_selectors.copy(),
    data_attrs: self.data_attrs.copy(),
    aria_attrs: self.aria_attrs.copy(),
  }
}

///|
fn match_selector_attr(attrs : Map[String, String], raw_sel : String) -> Bool {
  let clean = raw_sel.trim().to_owned()
  if clean.length() == 0 {
    return false
  }
  let inner = if clean.has_prefix("[") &&
    clean.has_suffix("]") &&
    clean.length() >= 3 {
    clean.clamped_view(start=1, end=clean.length() - 1).to_owned()
  } else {
    clean
  }
  let normalized = match inner.strip_prefix("data-") {
    Some(r) => r.to_owned()
    None => inner
  }
  match normalized.split_once("=") {
    Some((k, v)) => {
      let key = k.trim().to_owned()
      let val = v.trim().to_owned()
      let unquoted = if (val.has_prefix("\"") && val.has_suffix("\"")) ||
        (val.has_prefix("'") && val.has_suffix("'")) {
        if val.length() >= 2 {
          val.clamped_view(start=1, end=val.length() - 1).to_owned()
        } else {
          val
        }
      } else {
        val
      }
      match attrs.get(key) {
        Some(actual) => actual == unquoted
        None =>
          match attrs.get("data-" + key) {
            Some(actual) => actual == unquoted
            None => false
          }
      }
    }
    None =>
      match attrs.get(normalized) {
        Some(actual) => actual != "false"
        None =>
          match attrs.get(inner) {
            Some(actual) => actual != "false"
            None =>
              match attrs.get(clean) {
                Some(actual) => actual != "false"
                None => false
              }
          }
      }
  }
}

///|
/// Evaluate whether all variant predicates in `self` hold for `ctx`.
pub fn VariantCondition::matches(
  self : VariantCondition,
  ctx : TwContext,
) -> Bool {
  match self.dark {
    Some(d) => if d != ctx.dark { return false }
    None => ()
  }
  match self.min_width {
    Some(w) => if ctx.window_width < w { return false }
    None => ()
  }
  match self.max_width {
    Some(w) => if ctx.window_width >= w { return false }
    None => ()
  }
  match self.container_min_width {
    Some(w) => if ctx.container_width < w { return false }
    None => ()
  }
  match self.container_max_width {
    Some(w) => if ctx.container_width >= w { return false }
    None => ()
  }
  for cq in self.container_queries {
    let actual_w = if cq.name.length() == 0 {
      ctx.container_width
    } else {
      match ctx.container_widths.get(cq.name) {
        Some(w) => w
        None => return false
      }
    }
    match cq.min_width {
      Some(mw) => if actual_w < mw { return false }
      None => ()
    }
    match cq.max_width {
      Some(mw) => if actual_w >= mw { return false }
      None => ()
    }
  }
  match self.landscape {
    Some(l) => if l != (ctx.window_width > ctx.window_height) { return false }
    None => ()
  }
  match self.rtl {
    Some(r) => if r != ctx.rtl { return false }
    None => ()
  }
  match self.reduce_motion {
    Some(rm) => if rm != ctx.reduce_motion { return false }
    None => ()
  }
  if (ctx.states & self.states) != self.states {
    return false
  }
  if (ctx.states & self.not_states) != 0U {
    return false
  }
  if self.position != 0U && (ctx.position & self.position) == 0U {
    return false
  }
  match self.group {
    Some((gname, req)) => {
      let gstates = ctx.group_states.get(gname).unwrap_or(0U)
      if (gstates & req) != req {
        return false
      }
    }
    None => ()
  }
  for pair in self.group_selectors {
    let (gname, sel) = pair
    match ctx.group_attrs.get(gname) {
      Some(attrs) => if !match_selector_attr(attrs, sel) { return false }
      None => return false
    }
  }
  match self.peer {
    Some((pname, req)) => {
      let pstates = ctx.peer_states.get(pname).unwrap_or(0U)
      if (pstates & req) != req {
        return false
      }
    }
    None => ()
  }
  for pair in self.peer_selectors {
    let (pname, sel) = pair
    match ctx.peer_attrs.get(pname) {
      Some(attrs) => if !match_selector_attr(attrs, sel) { return false }
      None => return false
    }
  }
  for pair in self.data_attrs {
    let (attr, expected) = pair
    match ctx.data_attrs.get(attr) {
      None => return false
      Some(actual) =>
        match expected {
          Some(exp) => if actual != exp { return false }
          None => if actual == "false" { return false }
        }
    }
  }
  for pair in self.aria_attrs {
    let (attr, expected) = pair
    match ctx.aria_attrs.get(attr) {
      None => return false
      Some(actual) =>
        match expected {
          Some(exp) => if actual != exp { return false }
          None => if actual == "false" { return false }
        }
    }
  }
  true
}

///|
/// Compute the `TW_DEP_*` dependency bitmask read by this `VariantCondition`.
pub fn VariantCondition::deps(self : VariantCondition) -> UInt32 {
  let mut d = 0U
  if self.dark is Some(_) {
    d = d | TW_DEP_DARK
  }
  if self.min_width is Some(_) || self.max_width is Some(_) {
    d = d | TW_DEP_WIDTH
  }
  if self.container_min_width is Some(_) ||
    self.container_max_width is Some(_) ||
    self.container_queries.length() > 0 {
    d = d | TW_DEP_CONTAINER
  }
  if self.landscape is Some(_) {
    d = d | TW_DEP_WIDTH | TW_DEP_HEIGHT
  }
  if self.rtl is Some(_) {
    d = d | TW_DEP_RTL
  }
  if self.reduce_motion is Some(_) {
    d = d | TW_DEP_MOTION
  }
  if self.states != 0U || self.not_states != 0U || self.aria_attrs.length() > 0 {
    d = d | TW_DEP_STATE
  }
  if self.group is Some(_) || self.group_selectors.length() > 0 {
    d = d | TW_DEP_GROUP
  }
  if self.peer is Some(_) || self.peer_selectors.length() > 0 {
    d = d | TW_DEP_PEER
  }
  if self.position != 0U {
    d = d | TW_DEP_POSITION
  }
  if self.data_attrs.length() > 0 {
    d = d | TW_DEP_DATA
  }
  d
}

///|
/// Border target sides for border declarations.
#derive(Eq, Debug)
pub(all) enum BorderSideMask {
  All
  Horizontal
  Vertical
  Top
  Right
  Bottom
  Left
  Start
  End
}

///|
/// Corner target mask for border-radius declarations.
#derive(Eq, Debug)
pub(all) enum CornerMask {
  All
  Top
  Right
  Bottom
  Left
  TopLeft
  TopRight
  BottomRight
  BottomLeft
}

///|
/// Consumer-neutral atomic declaration produced by the Tailwind v4 compiler.
#derive(Eq, Debug)
pub(all) enum TwDecl {
  DefaultFlexRow
  SetDisplay(Display)
  SetPosition(Position)
  SetZIndex(Int32)
  SetOverflow(OverflowMode)
  SetOverflowX(OverflowMode)
  SetOverflowY(OverflowMode)
  SetVisibilityHidden(Bool)
  SetFlexDir(FlexDirection)
  SetFlexWrap(FlexWrap)
  SetFlexGrow(Double)
  SetFlexShrink(Double)
  SetFlexBasis(CssLength)
  SetAlignItems(AlignItems)
  SetAlignSelf(AlignSelf)
  SetAlignContent(AlignContent)
  SetJustifyContent(JustifyContent)
  SetWidth(CssLength)
  SetHeight(CssLength)
  SetMinWidth(CssLength)
  SetMaxWidth(CssLength)
  SetMinHeight(CssLength)
  SetMaxHeight(CssLength)
  SetAspectRatio(Double?)
  SetGridCols(Int32?)
  SetGridRows(Int32?)
  SetColSpan(Int32?)
  SetRowSpan(Int32?)
  SetGridColStart(Int32?)
  SetGridRowStart(Int32?)
  SetGridColEnd(Int32?)
  SetGridRowEnd(Int32?)
  SetGridAutoFlow(GridAutoFlowSpec)
  SetGridColTracks(Array[GridTrackSpec])
  SetGridRowTracks(Array[GridTrackSpec])
  SetMarginTop(CssLength)
  SetMarginRight(CssLength)
  SetMarginBottom(CssLength)
  SetMarginLeft(CssLength)
  SetMarginStart(CssLength)
  SetMarginEnd(CssLength)
  SetPaddingTop(CssLength)
  SetPaddingRight(CssLength)
  SetPaddingBottom(CssLength)
  SetPaddingLeft(CssLength)
  SetPaddingStart(CssLength)
  SetPaddingEnd(CssLength)
  SetRowGap(CssLength)
  SetColumnGap(CssLength)
  SetTop(CssLength)
  SetRight(CssLength)
  SetBottom(CssLength)
  SetLeft(CssLength)
  SetInsetStart(CssLength)
  SetInsetEnd(CssLength)
  SetBgColor(UInt32)
  SetBgCurrent(Double)
  SetBgTheme(String, Double)
  SetTextColor(UInt32?)
  SetTextTheme(String, Double)
  SetFontSize(Double)
  SetDefaultLineHeightPoints(Double)
  SetLineHeightMult(Double)
  SetLineHeightPoints(Double)
  SetLineHeightEm(Double)
  SetFontFamily(String?)
  SetFontWeight(Int32)
  SetItalic(Bool)
  SetLetterSpacing(Double)
  SetTextAlign(TextAlign)
  SetTextDecoration(TextDecoration)
  SetTextTransform(TextTransform)
  SetTruncate(Bool)
  SetEllipsize(EllipsizeMode)
  SetWhiteSpace(WhiteSpace)
  SetNumberOfLines(Int32)
  SetOpacity(Double)
  SetCornerRadius(CornerMask, Double)
  SetCornerCurve(CornerCurve)
  SetBorderWidth(BorderSideMask, Double)
  SetBorderColor(BorderSideMask, UInt32)
  SetBorderCurrent(BorderSideMask, Double)
  SetBorderTheme(BorderSideMask, String, Double)
  SetBorderStyle(BorderLineStyle)
  SetOutlineWidth(Double)
  SetOutlineOffset(Double)
  SetOutlineColor(UInt32)
  SetOutlineCurrent(Double)
  SetOutlineStyle(BorderLineStyle)
  SetShadow(Array[BoxShadowSpec])
  SetShadowColor(UInt32)
  SetRingWidth(Double)
  SetRingInset(Bool)
  SetRingColor(UInt32)
  SetRingCurrent(Double)
  SetRingTheme(String, Double)
  SetRingOffset(Double)
  SetRingOffsetColor(UInt32)
  SetGradientKind(GradientKindSpec?)
  SetGradientFrom(UInt32, Double?)
  SetGradientVia(UInt32, Double?)
  SetGradientTo(UInt32, Double?)
  SetBackdropBlur(Double)
  SetBlur(Double)
  SetFilterBrightness(Double)
  SetFilterContrast(Double)
  SetFilterGrayscale(Double)
  SetFilterSaturate(Double)
  SetFilterSepia(Double)
  SetFilterHueRotate(Double)
  SetFilterInvert(Double)
  SetCursor(CursorStyleSpec)
  SetPointerEvents(PointerEvents)
  SetUserSelect(Bool?)
  SetTransformOp(TransformOp)
  SetTransformOrigin(String)
  SetTransformNone
  SetTransition(Double, Double, (Double, Double, Double)?)
  SetSpaceX(CssLength)
  SetSpaceY(CssLength)
  SetSpaceReverse(Bool, Bool)
  SetDivideX(Double)
  SetDivideY(Double)
  SetDivideColor(UInt32)
  SetContainer(String)
}

///|
/// One compiled Tailwind utility token with its variant condition, cascade rank, and declarations.
#derive(Eq, Debug)
pub(all) struct CompiledRule {
  cond : VariantCondition
  rank : VariantRank
  important : Bool
  decls : Array[TwDecl]
  raw_token : String
}

///|
/// Non-box child-distribution and auxiliary properties emitted alongside `ResolvedStyle`.
#derive(Eq, Debug)
pub(all) struct ClassProps {
  mut space_x : CssLength?
  mut space_y : CssLength?
  mut space_reverse_x : Bool
  mut space_reverse_y : Bool
  mut divide_x : Double?
  mut divide_y : Double?
  mut divide_color : UInt32?
  mut user_select : Bool?
  mut blur_radius : Double?
}

///|
/// Construct a default empty `ClassProps`.
pub fn ClassProps::default() -> ClassProps {
  {
    space_x: None,
    space_y: None,
    space_reverse_x: false,
    space_reverse_y: false,
    divide_x: None,
    divide_y: None,
    divide_color: None,
    user_select: None,
    blur_radius: None,
  }
}

///|
/// Compiled Tailwind v4 class list ready for IR inspection, cached style resolution, or CSS generation.
#derive(Eq, Debug)
pub(all) struct CompiledClassList {
  rules : Array[CompiledRule]
  deps : UInt32
  tracked_states : UInt32
  groups : Array[String]
  peers : Array[String]
  containers : Array[String]
  unknown : Array[String]
  has_display_flex : Bool
}

///|
/// Return an empty `CompiledClassList`.
pub fn CompiledClassList::empty() -> CompiledClassList {
  {
    rules: [],
    deps: 0U,
    tracked_states: 0U,
    groups: [],
    peers: [],
    containers: [],
    unknown: [],
    has_display_flex: false,
  }
}
