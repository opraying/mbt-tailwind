/// - **Overlay**: builder-values — Standard Tailwind v4 CSS rule emission (`to_css_rules`) and deduplicated `TailwindSheet` stylesheet collector.

///|
/// Escape a Tailwind utility token into a valid CSS class identifier (without leading `.`).
pub fn css_escape_class(token : StringView) -> String {
  let s = token.to_owned()
  let buf = StringBuilder()
  let mut idx = 0
  for c in s {
    let needs_escape = c == ':' ||
      c == '/' ||
      c == '[' ||
      c == ']' ||
      c == '(' ||
      c == ')' ||
      c == '#' ||
      c == '%' ||
      c == '.' ||
      c == '!' ||
      c == '@' ||
      c == ',' ||
      c == '=' ||
      c == '\\' ||
      c == ' ' ||
      c == '"' ||
      c == '\'' ||
      c == '+' ||
      c == '*' ||
      c == '&'
    if idx == 0 && c >= '0' && c <= '9' {
      buf.write_string("\\3")
      buf.write_char(c)
      buf.write_char(' ')
    } else if needs_escape {
      buf.write_char('\\')
      buf.write_char(c)
    } else {
      buf.write_char(c)
    }
    idx = idx + 1
  }
  buf.to_string()
}

///|
fn css_theme_color_expr(name : String, alpha : Double) -> String {
  if alpha >= 0.9999 {
    "var(--color-\{name})"
  } else {
    let pct = (alpha * 1000.0).round() / 10.0
    "color-mix(in srgb, var(--color-\{name}) \{pct}%, transparent)"
  }
}

///|
fn css_decl_lines(
  decl : TwDecl,
  design : DesignSystemSpec,
  imp : String,
) -> Array[String] {
  match decl {
    DefaultFlexRow => ["flex-direction: row;"]
    SetDisplay(d) => ["display: \{d.name()}\{imp};"]
    SetPosition(p) => ["position: \{p.name()}\{imp};"]
    SetZIndex(z) => ["z-index: \{z}\{imp};"]
    SetOverflow(m) => ["overflow: \{m.name()}\{imp};"]
    SetOverflowX(m) => ["overflow-x: \{m.name()}\{imp};"]
    SetOverflowY(m) => ["overflow-y: \{m.name()}\{imp};"]
    SetVisibilityHidden(h) => {
      let kw = if h { "hidden" } else { "visible" }
      ["visibility: \{kw}\{imp};"]
    }
    SetFlexDir(d) => ["flex-direction: \{d.name()}\{imp};"]
    SetFlexWrap(w) => ["flex-wrap: \{w.name()}\{imp};"]
    SetFlexGrow(g) => ["flex-grow: \{g}\{imp};"]
    SetFlexShrink(s) => ["flex-shrink: \{s}\{imp};"]
    SetFlexBasis(b) => ["flex-basis: \{b.to_css()}\{imp};"]
    SetAlignItems(a) => ["align-items: \{a.name()}\{imp};"]
    SetAlignSelf(a) => ["align-self: \{a.name()}\{imp};"]
    SetAlignContent(a) => ["align-content: \{a.name()}\{imp};"]
    SetJustifyContent(j) => ["justify-content: \{j.name()}\{imp};"]
    SetWidth(l) => ["width: \{l.to_css()}\{imp};"]
    SetHeight(l) => ["height: \{l.to_css()}\{imp};"]
    SetMinWidth(l) => ["min-width: \{l.to_css()}\{imp};"]
    SetMaxWidth(l) => ["max-width: \{l.to_css()}\{imp};"]
    SetMinHeight(l) => ["min-height: \{l.to_css()}\{imp};"]
    SetMaxHeight(l) => ["max-height: \{l.to_css()}\{imp};"]
    SetAspectRatio(r) =>
      match r {
        Some(v) => ["aspect-ratio: \{v}\{imp};"]
        None => ["aspect-ratio: auto\{imp};"]
      }
    SetGridCols(c) =>
      match c {
        Some(n) =>
          ["grid-template-columns: repeat(\{n}, minmax(0, 1fr))\{imp};"]
        None => ["grid-template-columns: none\{imp};"]
      }
    SetGridRows(r) =>
      match r {
        Some(n) => ["grid-template-rows: repeat(\{n}, minmax(0, 1fr))\{imp};"]
        None => ["grid-template-rows: none\{imp};"]
      }
    SetColSpan(s) =>
      match s {
        Some(-1) => ["grid-column: 1 / -1\{imp};"]
        Some(n) => ["grid-column: span \{n} / span \{n}\{imp};"]
        None => ["grid-column: auto\{imp};"]
      }
    SetRowSpan(s) =>
      match s {
        Some(-1) => ["grid-row: 1 / -1\{imp};"]
        Some(n) => ["grid-row: span \{n} / span \{n}\{imp};"]
        None => ["grid-row: auto\{imp};"]
      }
    SetGridColStart(s) =>
      match s {
        Some(n) => ["grid-column-start: \{n}\{imp};"]
        None => ["grid-column-start: auto\{imp};"]
      }
    SetGridRowStart(s) =>
      match s {
        Some(n) => ["grid-row-start: \{n}\{imp};"]
        None => ["grid-row-start: auto\{imp};"]
      }
    SetGridColEnd(s) =>
      match s {
        Some(n) if n > 0 => ["grid-column-end: \{n}\{imp};"]
        _ => ["grid-column-end: auto\{imp};"]
      }
    SetGridRowEnd(s) =>
      match s {
        Some(n) if n > 0 => ["grid-row-end: \{n}\{imp};"]
        _ => ["grid-row-end: auto\{imp};"]
      }
    SetGridAutoFlow(f) => ["grid-auto-flow: \{f.name()}\{imp};"]
    SetGridColTracks(ts) => {
      let joined = ts.map(fn(t) { t.to_css() }).join(" ")
      ["grid-template-columns: \{joined}\{imp};"]
    }
    SetGridRowTracks(ts) => {
      let joined = ts.map(fn(t) { t.to_css() }).join(" ")
      ["grid-template-rows: \{joined}\{imp};"]
    }
    SetMarginTop(l) => ["margin-top: \{l.to_css()}\{imp};"]
    SetMarginRight(l) => ["margin-right: \{l.to_css()}\{imp};"]
    SetMarginBottom(l) => ["margin-bottom: \{l.to_css()}\{imp};"]
    SetMarginLeft(l) => ["margin-left: \{l.to_css()}\{imp};"]
    SetMarginStart(l) => ["margin-inline-start: \{l.to_css()}\{imp};"]
    SetMarginEnd(l) => ["margin-inline-end: \{l.to_css()}\{imp};"]
    SetPaddingTop(l) => ["padding-top: \{l.to_css()}\{imp};"]
    SetPaddingRight(l) => ["padding-right: \{l.to_css()}\{imp};"]
    SetPaddingBottom(l) => ["padding-bottom: \{l.to_css()}\{imp};"]
    SetPaddingLeft(l) => ["padding-left: \{l.to_css()}\{imp};"]
    SetPaddingStart(l) => ["padding-inline-start: \{l.to_css()}\{imp};"]
    SetPaddingEnd(l) => ["padding-inline-end: \{l.to_css()}\{imp};"]
    SetRowGap(l) => ["row-gap: \{l.to_css()}\{imp};"]
    SetColumnGap(l) => ["column-gap: \{l.to_css()}\{imp};"]
    SetTop(l) => ["top: \{l.to_css()}\{imp};"]
    SetRight(l) => ["right: \{l.to_css()}\{imp};"]
    SetBottom(l) => ["bottom: \{l.to_css()}\{imp};"]
    SetLeft(l) => ["left: \{l.to_css()}\{imp};"]
    SetInsetStart(l) => ["inset-inline-start: \{l.to_css()}\{imp};"]
    SetInsetEnd(l) => ["inset-inline-end: \{l.to_css()}\{imp};"]
    SetBgColor(c) => ["background-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetBgCurrent(_) => ["background-color: currentColor\{imp};"]
    SetBgTheme(name, a) =>
      ["background-color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetTextColor(opt) =>
      match opt {
        Some(c) => ["color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
        None => ["color: currentColor\{imp};"]
      }
    SetTextTheme(name, a) => ["color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetFontSize(fs) => ["font-size: \{fs}px\{imp};"]
    SetDefaultLineHeightPoints(lh) => ["line-height: \{lh}px;"]
    SetLineHeightMult(m) => ["line-height: \{m}\{imp};"]
    SetLineHeightPoints(p) => ["line-height: \{p}px\{imp};"]
    SetLineHeightEm(e) => ["line-height: \{e}em\{imp};"]
    SetFontFamily(opt) =>
      match opt {
        Some(f) => ["font-family: \{f}\{imp};"]
        None => ["font-family: inherit\{imp};"]
      }
    SetFontWeight(w) => ["font-weight: \{w}\{imp};"]
    SetItalic(b) => {
      let kw = if b { "italic" } else { "normal" }
      ["font-style: \{kw}\{imp};"]
    }
    SetLetterSpacing(ls) => ["letter-spacing: \{ls}px\{imp};"]
    SetTextAlign(a) => ["text-align: \{a.name()}\{imp};"]
    SetTextDecoration(td) => ["text-decoration-line: \{td.name()}\{imp};"]
    SetTextTransform(tt) => ["text-transform: \{tt.name()}\{imp};"]
    SetTruncate(_) =>
      ["overflow: hidden\{imp};", "text-overflow: ellipsis\{imp};"]
    SetEllipsize(em) => ["text-overflow: \{em.name()}\{imp};"]
    SetWhiteSpace(ws) => ["white-space: \{ws.name()}\{imp};"]
    SetNumberOfLines(n) =>
      if n <= 0 {
        ["-webkit-line-clamp: none\{imp};"]
      } else {
        ["-webkit-line-clamp: \{n}\{imp};"]
      }
    SetOpacity(o) => ["opacity: \{o}\{imp};"]
    SetCornerRadius(mask, r) => {
      let rv = if design.tokens.corner_curve == Square { 0.0 } else { r }
      match mask {
        All => ["border-radius: \{rv}px\{imp};"]
        Top =>
          [
            "border-top-left-radius: \{rv}px\{imp};",
            "border-top-right-radius: \{rv}px\{imp};",
          ]
        Right =>
          [
            "border-top-right-radius: \{rv}px\{imp};",
            "border-bottom-right-radius: \{rv}px\{imp};",
          ]
        Bottom =>
          [
            "border-bottom-right-radius: \{rv}px\{imp};",
            "border-bottom-left-radius: \{rv}px\{imp};",
          ]
        Left =>
          [
            "border-top-left-radius: \{rv}px\{imp};",
            "border-bottom-left-radius: \{rv}px\{imp};",
          ]
        TopLeft => ["border-top-left-radius: \{rv}px\{imp};"]
        TopRight => ["border-top-right-radius: \{rv}px\{imp};"]
        BottomRight => ["border-bottom-right-radius: \{rv}px\{imp};"]
        BottomLeft => ["border-bottom-left-radius: \{rv}px\{imp};"]
      }
    }
    SetCornerCurve(c) => ["/* corner-curve: \{c.name()} */"]
    SetBorderWidth(side, w) =>
      match side {
        All => ["border-width: \{w}px\{imp};"]
        Horizontal =>
          [
            "border-left-width: \{w}px\{imp};",
            "border-right-width: \{w}px\{imp};",
          ]
        Vertical =>
          [
            "border-top-width: \{w}px\{imp};",
            "border-bottom-width: \{w}px\{imp};",
          ]
        Top => ["border-top-width: \{w}px\{imp};"]
        Right => ["border-right-width: \{w}px\{imp};"]
        Bottom => ["border-bottom-width: \{w}px\{imp};"]
        Left => ["border-left-width: \{w}px\{imp};"]
        Start => ["border-inline-start-width: \{w}px\{imp};"]
        End => ["border-inline-end-width: \{w}px\{imp};"]
      }
    SetBorderColor(side, c) => {
      let cs = @tokens.rgba_u32_to_css(c)
      match side {
        All => ["border-color: \{cs}\{imp};"]
        Horizontal =>
          [
            "border-left-color: \{cs}\{imp};",
            "border-right-color: \{cs}\{imp};",
          ]
        Vertical =>
          [
            "border-top-color: \{cs}\{imp};",
            "border-bottom-color: \{cs}\{imp};",
          ]
        Top => ["border-top-color: \{cs}\{imp};"]
        Right => ["border-right-color: \{cs}\{imp};"]
        Bottom => ["border-bottom-color: \{cs}\{imp};"]
        Left => ["border-left-color: \{cs}\{imp};"]
        Start => ["border-inline-start-color: \{cs}\{imp};"]
        End => ["border-inline-end-color: \{cs}\{imp};"]
      }
    }
    SetBorderCurrent(_, _) => ["border-color: currentColor\{imp};"]
    SetBorderTheme(side, name, a) => {
      let cs = css_theme_color_expr(name, a)
      match side {
        All => ["border-color: \{cs}\{imp};"]
        Horizontal =>
          [
            "border-left-color: \{cs}\{imp};",
            "border-right-color: \{cs}\{imp};",
          ]
        Vertical =>
          [
            "border-top-color: \{cs}\{imp};",
            "border-bottom-color: \{cs}\{imp};",
          ]
        Top => ["border-top-color: \{cs}\{imp};"]
        Right => ["border-right-color: \{cs}\{imp};"]
        Bottom => ["border-bottom-color: \{cs}\{imp};"]
        Left => ["border-left-color: \{cs}\{imp};"]
        Start => ["border-inline-start-color: \{cs}\{imp};"]
        End => ["border-inline-end-color: \{cs}\{imp};"]
      }
    }
    SetBorderStyle(st) => ["border-style: \{st.name()}\{imp};"]
    SetOutlineWidth(w) => ["outline-width: \{w}px\{imp};"]
    SetOutlineOffset(o) => ["outline-offset: \{o}px\{imp};"]
    SetOutlineColor(c) =>
      ["outline-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetOutlineCurrent(_) => ["outline-color: currentColor\{imp};"]
    SetOutlineStyle(st) => ["outline-style: \{st.name()}\{imp};"]
    SetShadow(layers) =>
      ["box-shadow: \{@tokens.box_shadows_to_css(layers)}\{imp};"]
    SetShadowColor(c) =>
      ["--tw-shadow-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetRingWidth(w) =>
      ["box-shadow: 0 0 0 \{w}px var(--tw-ring-color, currentColor)\{imp};"]
    SetRingInset(_) => ["--tw-ring-inset: inset;"]
    SetRingColor(c) => ["--tw-ring-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetRingCurrent(_) => ["--tw-ring-color: currentColor\{imp};"]
    SetRingTheme(name, a) =>
      ["--tw-ring-color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetRingOffset(w) => ["--tw-ring-offset-width: \{w}px\{imp};"]
    SetRingOffsetColor(c) =>
      ["--tw-ring-offset-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetGradientKind(opt) =>
      match opt {
        Some(Linear(a)) =>
          [
            "background-image: linear-gradient(\{a}deg, var(--tw-gradient-from, transparent), var(--tw-gradient-to, transparent))\{imp};",
          ]
        Some(Radial) =>
          [
            "background-image: radial-gradient(var(--tw-gradient-from, transparent), var(--tw-gradient-to, transparent))\{imp};",
          ]
        Some(Conic) =>
          [
            "background-image: conic-gradient(var(--tw-gradient-from, transparent), var(--tw-gradient-to, transparent))\{imp};",
          ]
        None => ["background-image: none\{imp};"]
      }
    SetGradientFrom(c, _) =>
      ["--tw-gradient-from: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetGradientVia(c, _) =>
      ["--tw-gradient-via: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetGradientTo(c, _) =>
      ["--tw-gradient-to: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetBackdropBlur(r) => ["backdrop-filter: blur(\{r}px)\{imp};"]
    SetBlur(r) => ["filter: blur(\{r}px)\{imp};"]
    SetFilterBrightness(v) => ["filter: brightness(\{v})\{imp};"]
    SetFilterContrast(v) => ["filter: contrast(\{v})\{imp};"]
    SetFilterGrayscale(v) => ["filter: grayscale(\{v})\{imp};"]
    SetFilterSaturate(v) => ["filter: saturate(\{v})\{imp};"]
    SetFilterSepia(v) => ["filter: sepia(\{v})\{imp};"]
    SetFilterHueRotate(v) => ["filter: hue-rotate(\{v}deg)\{imp};"]
    SetFilterInvert(v) => ["filter: invert(\{v})\{imp};"]
    SetCursor(c) => ["cursor: \{c.name()}\{imp};"]
    SetPointerEvents(pe) => ["pointer-events: \{pe.name()}\{imp};"]
    SetUserSelect(us) => {
      let kw = match us {
        Some(true) => "text"
        Some(false) => "none"
        None => "auto"
      }
      ["user-select: \{kw}\{imp};"]
    }
    SetTransformOp(op) => ["transform: \{op.to_css()}\{imp};"]
    SetTransformOrigin(orig) => ["transform-origin: \{orig}\{imp};"]
    SetTransformNone => ["transform: none\{imp};"]
    SetTransition(dur, del, _) =>
      [
        "transition-duration: \{dur}ms\{imp};",
        "transition-delay: \{del}ms\{imp};",
      ]
    SetContainer(cname) =>
      if cname.length() > 0 {
        [
          "container-type: inline-size\{imp};",
          "container-name: \{cname}\{imp};",
        ]
      } else {
        ["container-type: inline-size\{imp};"]
      }
    _ => []
  }
}

///|
fn write_state_pseudos(buf : StringBuilder, states : UInt32) -> Unit {
  if (states & TW_STATE_CHECKED) != 0U {
    buf.write_string(":checked")
  }
  if (states & TW_STATE_INDETERMINATE) != 0U {
    buf.write_string(":indeterminate")
  }
  if (states & TW_STATE_SELECTED) != 0U {
    buf.write_string("[data-selected]")
  }
  if (states & TW_STATE_FOCUS_WITHIN) != 0U {
    buf.write_string(":focus-within")
  }
  if (states & TW_STATE_HOVERED) != 0U {
    buf.write_string(":hover")
  }
  if (states & TW_STATE_FOCUSED) != 0U {
    buf.write_string(":focus")
  }
  if (states & TW_STATE_FOCUS_VISIBLE) != 0U {
    buf.write_string(":focus-visible")
  }
  if (states & TW_STATE_PRESSED) != 0U {
    buf.write_string(":active")
  }
  if (states & TW_STATE_DISABLED) != 0U {
    buf.write_string(":disabled")
  }
  if (states & TW_STATE_EXPANDED) != 0U {
    buf.write_string("[aria-expanded=\"true\"]")
  }
  if (states & TW_STATE_ARIA_PRESSED) != 0U {
    buf.write_string("[aria-pressed=\"true\"]")
  }
  if (states & TW_STATE_BUSY) != 0U {
    buf.write_string("[aria-busy=\"true\"]")
  }
  if (states & TW_STATE_INVALID) != 0U {
    buf.write_string(":invalid")
  }
  if (states & TW_STATE_OPEN) != 0U {
    buf.write_string(":is([open], :popover-open, [data-open])")
  }
}

///|
fn build_selector(base : String, cond : VariantCondition) -> String {
  let buf = StringBuilder()
  if cond.dark is Some(true) {
    buf.write_string(".dark ")
  } else if cond.dark is Some(false) {
    buf.write_string(":root:not(.dark) ")
  }
  match cond.rtl {
    Some(true) => buf.write_string("[dir=\"rtl\"] ")
    Some(false) => buf.write_string("[dir=\"ltr\"] ")
    None => ()
  }
  match cond.group {
    Some((gname, gstates)) => {
      let gsel = if gname.length() > 0 {
        ".group\\/" + css_escape_class(gname)
      } else {
        ".group"
      }
      buf.write_string(gsel)
      write_state_pseudos(buf, gstates)
      buf.write_string(" ")
    }
    None => ()
  }
  for pair in cond.group_selectors {
    let (gname, sel) = pair
    let gsel = if gname.length() > 0 {
      ".group\\/" + css_escape_class(gname)
    } else {
      ".group"
    }
    buf.write_string(gsel)
    buf.write_string(":is(")
    buf.write_string(sel)
    buf.write_string(") ")
  }
  match cond.peer {
    Some((pname, pstates)) => {
      let psel = if pname.length() > 0 {
        ".peer\\/" + css_escape_class(pname)
      } else {
        ".peer"
      }
      buf.write_string(psel)
      write_state_pseudos(buf, pstates)
      buf.write_string(" ~ ")
    }
    None => ()
  }
  for pair in cond.peer_selectors {
    let (pname, sel) = pair
    let psel = if pname.length() > 0 {
      ".peer\\/" + css_escape_class(pname)
    } else {
      ".peer"
    }
    buf.write_string(psel)
    buf.write_string(":is(")
    buf.write_string(sel)
    buf.write_string(") ~ ")
  }
  buf.write_string(base)
  write_state_pseudos(buf, cond.states)
  if (cond.not_states & TW_STATE_DISABLED) != 0U &&
    (cond.states & TW_STATE_INTERACTION) == 0U {
    buf.write_string(":enabled")
  }
  if (cond.position & TW_POS_FIRST) != 0U {
    buf.write_string(":first-child")
  }
  if (cond.position & TW_POS_LAST) != 0U {
    buf.write_string(":last-child")
  }
  if (cond.position & TW_POS_ONLY) != 0U {
    buf.write_string(":only-child")
  }
  if (cond.position & TW_POS_ODD) != 0U {
    buf.write_string(":nth-child(odd)")
  }
  if (cond.position & TW_POS_EVEN) != 0U {
    buf.write_string(":nth-child(even)")
  }
  for pair in cond.data_attrs {
    let (k, exp) = pair
    match exp {
      Some(v) => buf.write_string("[data-\{k}=\"\{v}\"]")
      None => buf.write_string("[data-\{k}]")
    }
  }
  for pair in cond.aria_attrs {
    let (k, exp) = pair
    match exp {
      Some(v) => buf.write_string("[aria-\{k}=\"\{v}\"]")
      None => buf.write_string("[aria-\{k}]")
    }
  }
  buf.to_string()
}

///|
fn render_rule_css(
  rule : CompiledRule,
  sel_base : String,
  design : DesignSystemSpec,
) -> String? {
  let imp = if rule.important { " !important" } else { "" }
  let props : Array[String] = []
  for d in rule.decls {
    for line in css_decl_lines(d, design, imp) {
      props.push(line)
    }
  }
  if props.length() == 0 {
    return None
  }
  let selector = build_selector(sel_base, rule.cond)
  let mut block = "\{selector} { " + props.join(" ") + " }"
  for cq in rule.cond.container_queries {
    let name_part = if cq.name.length() > 0 { cq.name + " " } else { "" }
    match cq.min_width {
      Some(w) =>
        block = "@container \{name_part}(min-width: \{w}px) { \{block} }"
      None => ()
    }
    match cq.max_width {
      Some(w) =>
        block = "@container \{name_part}(max-width: \{w}px) { \{block} }"
      None => ()
    }
  }
  match rule.cond.container_min_width {
    Some(w) => block = "@container (min-width: \{w}px) { \{block} }"
    None => ()
  }
  match rule.cond.container_max_width {
    Some(w) => block = "@container (max-width: \{w}px) { \{block} }"
    None => ()
  }
  match rule.cond.min_width {
    Some(w) => block = "@media (min-width: \{w}px) { \{block} }"
    None => ()
  }
  match rule.cond.max_width {
    Some(w) => block = "@media (max-width: \{w}px) { \{block} }"
    None => ()
  }
  match rule.cond.landscape {
    Some(true) => block = "@media (orientation: landscape) { \{block} }"
    Some(false) => block = "@media (orientation: portrait) { \{block} }"
    None => ()
  }
  match rule.cond.reduce_motion {
    Some(true) => block = "@media (prefers-reduced-motion: reduce) { \{block} }"
    Some(false) =>
      block = "@media (prefers-reduced-motion: no-preference) { \{block} }"
    None => ()
  }
  Some(block)
}

///|
/// Emit standard Tailwind v4 CSS rules (with escaped utility class selectors) for all rules in `self`.
pub fn CompiledClassList::to_css_rules(
  self : CompiledClassList,
  design~ : DesignSystemSpec = default_design_system(),
) -> Array[String] {
  let out : Array[String] = []
  for rule in self.rules {
    let sel_base = "." + css_escape_class(rule.raw_token)
    match render_rule_css(rule, sel_base, design) {
      Some(block) => out.push(block)
      None => ()
    }
  }
  out
}

///|
/// Emit a CSS stylesheet targeting a custom `selector_class` for all rules in `self`.
pub fn CompiledClassList::to_css_for_selector(
  self : CompiledClassList,
  selector_class : StringView,
  design~ : DesignSystemSpec = default_design_system(),
) -> String {
  let raw_sel = selector_class.to_owned()
  let sel_base = if raw_sel.has_prefix(".") { raw_sel } else { "." + raw_sel }
  let out = StringBuilder()
  for rule in self.rules {
    match render_rule_css(rule, sel_base, design) {
      Some(block) => {
        out.write_string(block)
        out.write_string("\n")
      }
      None => ()
    }
  }
  out.to_string()
}

///|
/// Deduplicated Tailwind v4 stylesheet collector emitting deterministic cascade-ordered CSS rules.
pub struct TailwindSheet {
  compiler : TailwindCompiler
  seen : Map[String, CompiledRule]
  tokens : Array[String]
}

///|
/// Construct an empty `TailwindSheet` configured with `design`.
pub fn TailwindSheet::new(
  design~ : DesignSystemSpec = default_design_system(),
) -> TailwindSheet {
  { compiler: TailwindCompiler::new(design~), seen: Map([]), tokens: [], }
}

///|
/// Add all rules from a `CompiledClassList` into this sheet, deduplicating by raw utility token.
pub fn TailwindSheet::add_compiled(
  self : TailwindSheet,
  compiled : CompiledClassList,
) -> Unit {
  for rule in compiled.rules {
    if !self.seen.contains(rule.raw_token) {
      self.seen[rule.raw_token] = rule
      self.tokens.push(rule.raw_token)
    }
  }
}

///|
/// Compile and add all utility tokens from `classes` into this sheet, deduplicating by raw utility token.
pub fn TailwindSheet::add_classes(
  self : TailwindSheet,
  classes : StringView,
) -> Unit {
  let compiled = self.compiler.compile(classes)
  self.add_compiled(compiled)
}

///|
/// Return the number of unique compiled utility rules currently collected in this sheet.
pub fn TailwindSheet::rule_count(self : TailwindSheet) -> Int32 {
  self.seen.length()
}

///|
/// Remove all collected rules from this sheet.
pub fn TailwindSheet::clear(self : TailwindSheet) -> Unit {
  self.seen.clear()
  self.tokens.clear()
}

///|
/// Emit a deterministic, cascade-sorted CSS stylesheet for all collected utility classes.
/// When `include_theme_vars` is `true`, prepends the design system's CSS custom-properties block.
pub fn TailwindSheet::to_css(
  self : TailwindSheet,
  include_theme_vars~ : Bool = false,
) -> String {
  let rules : Array[CompiledRule] = []
  for tok in self.tokens {
    match self.seen.get(tok) {
      Some(r) => rules.push(r)
      None => ()
    }
  }
  // Deterministic cascade sort: non-important before important, then VariantRank, then token lexicographic
  rules.sort_by(fn(a, b) {
    if a.important != b.important {
      if a.important {
        1
      } else {
        -1
      }
    } else {
      let rc = a.rank.compare(b.rank)
      if rc != 0 {
        rc
      } else {
        a.raw_token.compare(b.raw_token)
      }
    }
  })
  let design = self.compiler.design()
  let out = StringBuilder()
  if include_theme_vars {
    out.write_string(design.to_css_variables_stylesheet())
    out.write_string("\n")
  }
  for rule in rules {
    let sel_base = "." + css_escape_class(rule.raw_token)
    match render_rule_css(rule, sel_base, design) {
      Some(block) => {
        out.write_string(block)
        out.write_string("\n")
      }
      None => ()
    }
  }
  out.to_string()
}
