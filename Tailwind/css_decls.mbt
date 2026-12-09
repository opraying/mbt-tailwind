/// - **Overlay**: builder-values — Tailwind v4 CSS declaration formatter for `TwDecl` with W3C CSSOM parity.

///|
const TW_SHADOW_CHAIN : String = "var(--tw-inset-shadow, 0 0 #0000), var(--tw-inset-ring-shadow, 0 0 #0000), var(--tw-ring-offset-shadow, 0 0 #0000), var(--tw-ring-shadow, 0 0 #0000), var(--tw-shadow, 0 0 #0000)"

///|
const TW_FILTER_CHAIN : String = "var(--tw-blur, ) var(--tw-brightness, ) var(--tw-contrast, ) var(--tw-grayscale, ) var(--tw-hue-rotate, ) var(--tw-invert, ) var(--tw-saturate, ) var(--tw-sepia, ) var(--tw-drop-shadow, )"

///|
const TW_BACKDROP_FILTER_CHAIN : String = "var(--tw-backdrop-blur, ) var(--tw-backdrop-brightness, ) var(--tw-backdrop-contrast, ) var(--tw-backdrop-grayscale, ) var(--tw-backdrop-hue-rotate, ) var(--tw-backdrop-invert, ) var(--tw-backdrop-opacity, ) var(--tw-backdrop-saturate, ) var(--tw-backdrop-sepia, )"

///|
const TW_FVN_CHAIN : String = "var(--tw-ordinal, ) var(--tw-slashed-zero, ) var(--tw-numeric-figure, ) var(--tw-numeric-spacing, ) var(--tw-numeric-fraction, )"

///|
fn css_theme_color_expr(name : String, alpha : Double) -> String {
  if alpha >= 0.9999 {
    "var(--color-\{name})"
  } else {
    let pct = (alpha * 1000.0).round() / 10.0
    "color-mix(in oklab, var(--color-\{name}) \{pct}%, transparent)"
  }
}

///|
fn css_height_length(l : CssLength) -> String {
  match l {
    Screen => "100vh"
    _ => l.to_css()
  }
}

///|
fn css_shadow_layers_var(
  layers : Array[BoxShadowSpec],
  color_var : String,
  default_inset : Bool,
) -> String {
  if layers.length() == 0 {
    return if default_inset { "inset 0 0 #0000" } else { "0 0 #0000" }
  }
  let parts : Array[String] = []
  for l in layers {
    let inset_kw = if l.inset || default_inset { "inset " } else { "" }
    let rgba = l.color_css()
    // An inset layer painted by a token inside an outer shadow is a
    // highlight or indicator: recoloring the shadow leaves it alone.
    let color = if l.inset && !default_inset && l.token.length() > 0 {
      rgba
    } else {
      "var(\{color_var}, \{rgba})"
    }
    parts.push(
      "\{inset_kw}\{l.dx}px \{l.dy}px \{l.blur}px \{l.spread}px \{color}",
    )
  }
  parts.join(", ")
}

///|
fn is_child_combinator_decl(decl : TwDecl) -> Bool {
  match decl {
    SetSpaceX(_)
    | SetSpaceY(_)
    | SetSpaceReverse(_, _)
    | SetDivideX(_)
    | SetDivideY(_)
    | SetDivideColor(_)
    | SetDivideStyle(_)
    | SetDivideReverse(_, _) => true
    _ => false
  }
}

///|
fn css_decl_lines(
  decl : TwDecl,
  design : DesignSystemSpec,
  imp : String,
) -> Array[String] {
  match decl {
    SetDisplay(d) => ["display: \{d.name()}\{imp};"]
    SetPosition(p) => ["position: \{p.name()}\{imp};"]
    SetBoxSizing(bs) => ["box-sizing: \{bs.name()}\{imp};"]
    SetOrder(o) => ["order: \{o}\{imp};"]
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
    SetJustifyItems(v) => ["justify-items: \{v}\{imp};"]
    SetJustifySelf(v) => ["justify-self: \{v}\{imp};"]
    SetPlaceContent(v) => ["place-content: \{v}\{imp};"]
    SetPlaceItems(v) => ["place-items: \{v}\{imp};"]
    SetPlaceSelf(v) => ["place-self: \{v}\{imp};"]
    SetWidth(l) => ["width: \{l.to_css()}\{imp};"]
    SetHeight(l) => ["height: \{css_height_length(l)}\{imp};"]
    SetMinWidth(l) => ["min-width: \{l.to_css()}\{imp};"]
    SetMaxWidth(l) => ["max-width: \{l.to_css()}\{imp};"]
    SetMinHeight(l) => ["min-height: \{css_height_length(l)}\{imp};"]
    SetMaxHeight(l) => ["max-height: \{css_height_length(l)}\{imp};"]
    SetAspectRatio(r) =>
      match r {
        Some(v) => ["aspect-ratio: \{v}\{imp};"]
        None => ["aspect-ratio: auto\{imp};"]
      }
    SetAspectRatioFraction(a, b) => ["aspect-ratio: \{a} / \{b}\{imp};"]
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
    SetGridColsSubgrid => ["grid-template-columns: subgrid\{imp};"]
    SetGridRowsSubgrid => ["grid-template-rows: subgrid\{imp};"]
    SetGridAutoCols(v) => ["grid-auto-columns: \{v}\{imp};"]
    SetGridAutoRows(v) => ["grid-auto-rows: \{v}\{imp};"]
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
    SetSafeAreaPadding(side, on) => {
      let top_v = if on { "env(safe-area-inset-top, 0px)" } else { "0px" }
      let right_v = if on { "env(safe-area-inset-right, 0px)" } else { "0px" }
      let bottom_v = if on { "env(safe-area-inset-bottom, 0px)" } else { "0px" }
      let left_v = if on { "env(safe-area-inset-left, 0px)" } else { "0px" }
      match side {
        All =>
          [
            "padding-top: \{top_v}\{imp};",
            "padding-right: \{right_v}\{imp};",
            "padding-bottom: \{bottom_v}\{imp};",
            "padding-left: \{left_v}\{imp};",
          ]
        Horizontal =>
          ["padding-left: \{left_v}\{imp};", "padding-right: \{right_v}\{imp};"]
        Vertical =>
          ["padding-top: \{top_v}\{imp};", "padding-bottom: \{bottom_v}\{imp};"]
        Top => ["padding-top: \{top_v}\{imp};"]
        Right => ["padding-right: \{right_v}\{imp};"]
        Bottom => ["padding-bottom: \{bottom_v}\{imp};"]
        Left => ["padding-left: \{left_v}\{imp};"]
        Start => ["padding-inline-start: \{left_v}\{imp};"]
        End => ["padding-inline-end: \{right_v}\{imp};"]
      }
    }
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
    SetDefaultLineHeightPoints(lh) =>
      ["line-height: var(--tw-leading, \{lh}px)\{imp};"]
    SetLineHeightMult(m) => ["--tw-leading: \{m};", "line-height: \{m}\{imp};"]
    SetLineHeightPoints(p) =>
      ["--tw-leading: \{p}px;", "line-height: \{p}px\{imp};"]
    SetLineHeightEm(e) =>
      ["--tw-leading: \{e}em;", "line-height: \{e}em\{imp};"]
    SetFontFamily(opt) =>
      match opt {
        Some(f) => ["font-family: \{f}\{imp};"]
        None => ["font-family: inherit\{imp};"]
      }
    SetFontWeight(w) => ["font-weight: \{w}\{imp};"]
    SetFontVariantNumeric(v) =>
      match v {
        "normal" => ["font-variant-numeric: normal\{imp};"]
        "ordinal" =>
          [
            "--tw-ordinal: ordinal;",
            "font-variant-numeric: \{TW_FVN_CHAIN}\{imp};",
          ]
        "slashed-zero" =>
          [
            "--tw-slashed-zero: slashed-zero;",
            "font-variant-numeric: \{TW_FVN_CHAIN}\{imp};",
          ]
        "lining-nums" | "oldstyle-nums" =>
          [
            "--tw-numeric-figure: \{v};",
            "font-variant-numeric: \{TW_FVN_CHAIN}\{imp};",
          ]
        "proportional-nums" | "tabular-nums" =>
          [
            "--tw-numeric-spacing: \{v};",
            "font-variant-numeric: \{TW_FVN_CHAIN}\{imp};",
          ]
        "diagonal-fractions" | "stacked-fractions" =>
          [
            "--tw-numeric-fraction: \{v};",
            "font-variant-numeric: \{TW_FVN_CHAIN}\{imp};",
          ]
        _ => ["font-variant-numeric: \{v}\{imp};"]
      }
    SetItalic(b) => {
      let kw = if b { "italic" } else { "normal" }
      ["font-style: \{kw}\{imp};"]
    }
    SetLetterSpacing(ls) => ["letter-spacing: \{ls}px\{imp};"]
    SetLetterSpacingEm(em) => ["letter-spacing: \{em}em\{imp};"]
    SetTextAlign(a) => ["text-align: \{a.name()}\{imp};"]
    SetTextDecoration(td) => ["text-decoration-line: \{td.name()}\{imp};"]
    SetTextDecorationColor(c) =>
      ["text-decoration-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetTextDecorationColorCurrent(_) =>
      ["text-decoration-color: currentColor\{imp};"]
    SetTextDecorationColorTheme(name, a) =>
      ["text-decoration-color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetTextDecorationStyle(v) => ["text-decoration-style: \{v}\{imp};"]
    SetTextDecorationThickness(v) => ["text-decoration-thickness: \{v}\{imp};"]
    SetUnderlineOffset(v) => ["text-underline-offset: \{v}\{imp};"]
    SetTextIndent(l) => ["text-indent: \{l.to_css()}\{imp};"]
    SetVerticalAlign(v) => ["vertical-align: \{v}\{imp};"]
    SetOverflowWrap(v) => ["overflow-wrap: \{v}\{imp};"]
    SetWordBreak(v) => ["word-break: \{v}\{imp};"]
    SetTextWrap(v) => ["text-wrap: \{v}\{imp};"]
    SetTextTransform(tt) => ["text-transform: \{tt.name()}\{imp};"]
    SetTruncate(_) =>
      ["overflow: hidden\{imp};", "text-overflow: ellipsis\{imp};"]
    SetEllipsize(em) => ["text-overflow: \{em.name()}\{imp};"]
    SetWhiteSpace(ws) => ["white-space: \{ws.name()}\{imp};"]
    SetNumberOfLines(n) =>
      if n <= 0 {
        [
          "overflow: visible\{imp};",
          "display: block\{imp};",
          "-webkit-box-orient: horizontal\{imp};",
          "-webkit-line-clamp: unset\{imp};",
        ]
      } else {
        [
          "overflow: hidden\{imp};",
          "display: -webkit-box\{imp};",
          "-webkit-box-orient: vertical\{imp};",
          "-webkit-line-clamp: \{n}\{imp};",
        ]
      }
    SetOpacity(o) => ["opacity: \{o}\{imp};"]
    SetCornerRadius(mask, r) => {
      let rv = if design.tokens.corner_curve == Square { 0.0 } else { r }
      let rcss = if rv >= 9999.0 { "calc(infinity * 1px)" } else { "\{rv}px" }
      match mask {
        All => ["border-radius: \{rcss}\{imp};"]
        Top =>
          [
            "border-top-left-radius: \{rcss}\{imp};",
            "border-top-right-radius: \{rcss}\{imp};",
          ]
        Right =>
          [
            "border-top-right-radius: \{rcss}\{imp};",
            "border-bottom-right-radius: \{rcss}\{imp};",
          ]
        Bottom =>
          [
            "border-bottom-right-radius: \{rcss}\{imp};",
            "border-bottom-left-radius: \{rcss}\{imp};",
          ]
        Left =>
          [
            "border-top-left-radius: \{rcss}\{imp};",
            "border-bottom-left-radius: \{rcss}\{imp};",
          ]
        TopLeft => ["border-top-left-radius: \{rcss}\{imp};"]
        TopRight => ["border-top-right-radius: \{rcss}\{imp};"]
        BottomRight => ["border-bottom-right-radius: \{rcss}\{imp};"]
        BottomLeft => ["border-bottom-left-radius: \{rcss}\{imp};"]
        Start =>
          [
            "border-start-start-radius: \{rcss}\{imp};",
            "border-end-start-radius: \{rcss}\{imp};",
          ]
        End =>
          [
            "border-start-end-radius: \{rcss}\{imp};",
            "border-end-end-radius: \{rcss}\{imp};",
          ]
        StartStart => ["border-start-start-radius: \{rcss}\{imp};"]
        StartEnd => ["border-start-end-radius: \{rcss}\{imp};"]
        EndStart => ["border-end-start-radius: \{rcss}\{imp};"]
        EndEnd => ["border-end-end-radius: \{rcss}\{imp};"]
      }
    }
    SetCornerCurve(c) => ["/* corner-curve: \{c.name()} */"]
    SetBorderWidth(side, w) =>
      match side {
        All =>
          [
            "border-style: var(--tw-border-style, solid)\{imp};",
            "border-width: \{w}px\{imp};",
          ]
        Horizontal =>
          [
            "border-inline-style: var(--tw-border-style, solid)\{imp};",
            "border-left-width: \{w}px\{imp};",
            "border-right-width: \{w}px\{imp};",
          ]
        Vertical =>
          [
            "border-block-style: var(--tw-border-style, solid)\{imp};",
            "border-top-width: \{w}px\{imp};",
            "border-bottom-width: \{w}px\{imp};",
          ]
        Top =>
          [
            "border-top-style: var(--tw-border-style, solid)\{imp};",
            "border-top-width: \{w}px\{imp};",
          ]
        Right =>
          [
            "border-right-style: var(--tw-border-style, solid)\{imp};",
            "border-right-width: \{w}px\{imp};",
          ]
        Bottom =>
          [
            "border-bottom-style: var(--tw-border-style, solid)\{imp};",
            "border-bottom-width: \{w}px\{imp};",
          ]
        Left =>
          [
            "border-left-style: var(--tw-border-style, solid)\{imp};",
            "border-left-width: \{w}px\{imp};",
          ]
        Start =>
          [
            "border-inline-start-style: var(--tw-border-style, solid)\{imp};",
            "border-inline-start-width: \{w}px\{imp};",
          ]
        End =>
          [
            "border-inline-end-style: var(--tw-border-style, solid)\{imp};",
            "border-inline-end-width: \{w}px\{imp};",
          ]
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
    SetBorderStyle(st) =>
      ["--tw-border-style: \{st.name()};", "border-style: \{st.name()}\{imp};"]
    SetOutlineWidth(w) =>
      [
        "outline-style: var(--tw-outline-style, solid)\{imp};",
        "outline-width: \{w}px\{imp};",
      ]
    SetOutlineOffset(o) => ["outline-offset: \{o}px\{imp};"]
    SetOutlineColor(c) =>
      ["outline-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetOutlineCurrent(_) => ["outline-color: currentColor\{imp};"]
    SetOutlineTheme(name, a) =>
      ["outline-color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetOutlineStyle(st) =>
      [
        "--tw-outline-style: \{st.name()};",
        "outline-style: \{st.name()}\{imp};",
      ]
    SetShadow(layers) =>
      [
        "--tw-shadow: \{css_shadow_layers_var(layers, "--tw-shadow-color", false)};",
        "box-shadow: \{TW_SHADOW_CHAIN}\{imp};",
      ]
    SetShadowColor(c) =>
      ["--tw-shadow-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetInsetShadow(layers) =>
      [
        "--tw-inset-shadow: \{css_shadow_layers_var(layers, "--tw-inset-shadow-color", true)};",
        "box-shadow: \{TW_SHADOW_CHAIN}\{imp};",
      ]
    SetInsetShadowColor(c) =>
      ["--tw-inset-shadow-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetRingWidth(w) =>
      [
        "--tw-ring-shadow: var(--tw-ring-inset, ) 0 0 0 calc(\{w}px + var(--tw-ring-offset-width, 0px)) var(--tw-ring-color, currentcolor);",
        "box-shadow: \{TW_SHADOW_CHAIN}\{imp};",
      ]
    SetRingInset(_) => ["--tw-ring-inset: inset;"]
    SetRingColor(c) => ["--tw-ring-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetRingCurrent(_) => ["--tw-ring-color: currentcolor\{imp};"]
    SetRingTheme(name, a) =>
      ["--tw-ring-color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetRingOffset(w) =>
      [
        "--tw-ring-offset-width: \{w}px;",
        "--tw-ring-offset-shadow: var(--tw-ring-inset, ) 0 0 0 var(--tw-ring-offset-width) var(--tw-ring-offset-color, #fff);",
      ]
    SetRingOffsetColor(c) =>
      ["--tw-ring-offset-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetInsetRingWidth(w) =>
      [
        "--tw-inset-ring-shadow: inset 0 0 0 \{w}px var(--tw-inset-ring-color, currentcolor);",
        "box-shadow: \{TW_SHADOW_CHAIN}\{imp};",
      ]
    SetInsetRingColor(c) =>
      ["--tw-inset-ring-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetInsetRingCurrent(_) => ["--tw-inset-ring-color: currentcolor\{imp};"]
    SetInsetRingTheme(name, a) =>
      ["--tw-inset-ring-color: \{css_theme_color_expr(name, a)}\{imp};"]
    SetGradientKind(opt) =>
      match opt {
        Some(Linear(a)) =>
          [
            "--tw-gradient-position: \{a}deg;",
            "background-image: linear-gradient(var(--tw-gradient-position), var(--tw-gradient-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%)))\{imp};",
          ]
        Some(LinearIn(a, interp)) =>
          [
            "--tw-gradient-position: \{a}deg \{interp};",
            "background-image: linear-gradient(var(--tw-gradient-position), var(--tw-gradient-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%)))\{imp};",
          ]
        Some(Radial) =>
          [
            "background-image: radial-gradient(var(--tw-gradient-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%)))\{imp};",
          ]
        Some(RadialCustom(prelude)) =>
          [
            "--tw-gradient-position: \{prelude};",
            "background-image: radial-gradient(var(--tw-gradient-position), var(--tw-gradient-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%)))\{imp};",
          ]
        Some(Conic) =>
          [
            "background-image: conic-gradient(var(--tw-gradient-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%)))\{imp};",
          ]
        Some(ConicFrom(a, interp)) => {
          let pos = if interp.length() > 0 {
            "from \{a}deg \{interp}"
          } else {
            "from \{a}deg"
          }
          [
            "--tw-gradient-position: \{pos};",
            "background-image: conic-gradient(var(--tw-gradient-position), var(--tw-gradient-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%)))\{imp};",
          ]
        }
        None => ["background-image: none\{imp};"]
      }
    SetGradientSpec(g) => ["background-image: \{g.to_css()}\{imp};"]
    SetGradientCss(raw, _) => {
      let clean = match raw.strip_prefix("image:") {
        Some(rest) => rest.trim().to_owned()
        None => raw
      }
      ["background-image: \{clean}\{imp};"]
    }
    SetGradientFrom(c, _) =>
      [
        "--tw-gradient-from: \{@tokens.rgba_u32_to_css(c)};",
        "--tw-gradient-stops: var(--tw-gradient-via-stops, var(--tw-gradient-from) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%));",
      ]
    SetGradientFromTheme(name, a) =>
      [
        "--tw-gradient-from: \{css_theme_color_expr(name, a)};",
        "--tw-gradient-stops: var(--tw-gradient-via-stops, var(--tw-gradient-from) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%));",
      ]
    SetGradientFromCurrent(_) =>
      [
        "--tw-gradient-from: currentColor;", "--tw-gradient-stops: var(--tw-gradient-via-stops, var(--tw-gradient-from) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%));",
      ]
    SetGradientVia(c, _) =>
      [
        "--tw-gradient-via: \{@tokens.rgba_u32_to_css(c)};",
        "--tw-gradient-via-stops: var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-via) var(--tw-gradient-via-position, 50%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%);",
        "--tw-gradient-stops: var(--tw-gradient-via-stops);",
      ]
    SetGradientViaTheme(name, a) =>
      [
        "--tw-gradient-via: \{css_theme_color_expr(name, a)};",
        "--tw-gradient-via-stops: var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-via) var(--tw-gradient-via-position, 50%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%);",
        "--tw-gradient-stops: var(--tw-gradient-via-stops);",
      ]
    SetGradientViaCurrent(_) =>
      [
        "--tw-gradient-via: currentColor;", "--tw-gradient-via-stops: var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-via) var(--tw-gradient-via-position, 50%), var(--tw-gradient-to, transparent) var(--tw-gradient-to-position, 100%);",
        "--tw-gradient-stops: var(--tw-gradient-via-stops);",
      ]
    SetGradientTo(c, _) =>
      [
        "--tw-gradient-to: \{@tokens.rgba_u32_to_css(c)};",
        "--tw-gradient-stops: var(--tw-gradient-via-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to) var(--tw-gradient-to-position, 100%));",
      ]
    SetGradientToTheme(name, a) =>
      [
        "--tw-gradient-to: \{css_theme_color_expr(name, a)};",
        "--tw-gradient-stops: var(--tw-gradient-via-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to) var(--tw-gradient-to-position, 100%));",
      ]
    SetGradientToCurrent(_) =>
      [
        "--tw-gradient-to: currentColor;", "--tw-gradient-stops: var(--tw-gradient-via-stops, var(--tw-gradient-from, transparent) var(--tw-gradient-from-position, 0%), var(--tw-gradient-to) var(--tw-gradient-to-position, 100%));",
      ]
    SetGradientFromPos(p) => {
      let pct = p * 100.0
      ["--tw-gradient-from-position: \{pct}%;"]
    }
    SetGradientViaPos(p) => {
      let pct = p * 100.0
      ["--tw-gradient-via-position: \{pct}%;"]
    }
    SetGradientToPos(p) => {
      let pct = p * 100.0
      ["--tw-gradient-to-position: \{pct}%;"]
    }
    SetTextShadow(ts) => ["text-shadow: \{ts}\{imp};"]
    SetTextShadowColor(c) => ["--tw-text-shadow-color: \{c};"]
    SetMaskImage(m) => ["mask-image: \{m}\{imp};"]
    SetDropShadow(ds) =>
      if ds == "none" {
        ["--tw-drop-shadow:  ;", "filter: \{TW_FILTER_CHAIN}\{imp};"]
      } else {
        [
          "--tw-drop-shadow: drop-shadow(\{ds});",
          "filter: \{TW_FILTER_CHAIN}\{imp};",
        ]
      }
    SetDropShadowColor(c) => ["--tw-drop-shadow-color: \{c};"]
    SetBackdropBlur(r) =>
      if r <= 0.0 {
        ["--tw-backdrop-blur:  ;", "backdrop-filter: none\{imp};"]
      } else {
        [
          "--tw-backdrop-blur: blur(\{r}px);",
          "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
        ]
      }
    SetBackdropBrightness(v) =>
      [
        "--tw-backdrop-brightness: brightness(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropContrast(v) =>
      [
        "--tw-backdrop-contrast: contrast(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropGrayscale(v) =>
      [
        "--tw-backdrop-grayscale: grayscale(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropHueRotate(v) =>
      [
        "--tw-backdrop-hue-rotate: hue-rotate(\{v}deg);",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropInvert(v) =>
      [
        "--tw-backdrop-invert: invert(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropOpacity(v) =>
      [
        "--tw-backdrop-opacity: opacity(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropSaturate(v) =>
      [
        "--tw-backdrop-saturate: saturate(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBackdropSepia(v) =>
      [
        "--tw-backdrop-sepia: sepia(\{v});",
        "backdrop-filter: \{TW_BACKDROP_FILTER_CHAIN}\{imp};",
      ]
    SetBlur(r) =>
      if r <= 0.0 {
        ["--tw-blur:  ;", "filter: none\{imp};"]
      } else {
        ["--tw-blur: blur(\{r}px);", "filter: \{TW_FILTER_CHAIN}\{imp};"]
      }
    SetFilterBrightness(v) =>
      [
        "--tw-brightness: brightness(\{v});",
        "filter: \{TW_FILTER_CHAIN}\{imp};",
      ]
    SetFilterContrast(v) =>
      ["--tw-contrast: contrast(\{v});", "filter: \{TW_FILTER_CHAIN}\{imp};"]
    SetFilterGrayscale(v) =>
      ["--tw-grayscale: grayscale(\{v});", "filter: \{TW_FILTER_CHAIN}\{imp};"]
    SetFilterSaturate(v) =>
      ["--tw-saturate: saturate(\{v});", "filter: \{TW_FILTER_CHAIN}\{imp};"]
    SetFilterSepia(v) =>
      ["--tw-sepia: sepia(\{v});", "filter: \{TW_FILTER_CHAIN}\{imp};"]
    SetFilterHueRotate(v) =>
      [
        "--tw-hue-rotate: hue-rotate(\{v}deg);",
        "filter: \{TW_FILTER_CHAIN}\{imp};",
      ]
    SetFilterInvert(v) =>
      ["--tw-invert: invert(\{v});", "filter: \{TW_FILTER_CHAIN}\{imp};"]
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
    SetUserSelectMode(mode) => ["user-select: \{mode.name()}\{imp};"]
    SetTransformOp(op) =>
      match op {
        TranslateX(v) =>
          [
            "--tw-translate-x: \{v}px;",
            "translate: var(--tw-translate-x, 0) var(--tw-translate-y, 0)\{imp};",
          ]
        TranslateY(v) =>
          [
            "--tw-translate-y: \{v}px;",
            "translate: var(--tw-translate-x, 0) var(--tw-translate-y, 0)\{imp};",
          ]
        TranslateZ(v) =>
          [
            "--tw-translate-z: \{v}px;",
            "translate: var(--tw-translate-x, 0) var(--tw-translate-y, 0) var(--tw-translate-z, 0)\{imp};",
          ]
        TranslateXPercent(pct) =>
          [
            "--tw-translate-x: \{pct}%;",
            "translate: var(--tw-translate-x, 0) var(--tw-translate-y, 0)\{imp};",
          ]
        TranslateYPercent(pct) =>
          [
            "--tw-translate-y: \{pct}%;",
            "translate: var(--tw-translate-x, 0) var(--tw-translate-y, 0)\{imp};",
          ]
        ScaleX(s) => {
          let pct = s * 100.0
          [
            "--tw-scale-x: \{pct}%;",
            "scale: var(--tw-scale-x, 1) var(--tw-scale-y, 1)\{imp};",
          ]
        }
        ScaleY(s) => {
          let pct = s * 100.0
          [
            "--tw-scale-y: \{pct}%;",
            "scale: var(--tw-scale-x, 1) var(--tw-scale-y, 1)\{imp};",
          ]
        }
        ScaleZ(s) => {
          let pct = s * 100.0
          [
            "--tw-scale-z: \{pct}%;",
            "scale: var(--tw-scale-x, 1) var(--tw-scale-y, 1) var(--tw-scale-z, 1)\{imp};",
          ]
        }
        RotateDeg(a) => ["rotate: \{a}deg\{imp};"]
        RotateX(a) =>
          [
            "--tw-rotate-x: rotateX(\{a}deg);",
            "transform: var(--tw-rotate-x, ) var(--tw-rotate-y, ) var(--tw-rotate-z, ) var(--tw-skew-x, ) var(--tw-skew-y, )\{imp};",
          ]
        RotateY(a) =>
          [
            "--tw-rotate-y: rotateY(\{a}deg);",
            "transform: var(--tw-rotate-x, ) var(--tw-rotate-y, ) var(--tw-rotate-z, ) var(--tw-skew-x, ) var(--tw-skew-y, )\{imp};",
          ]
        RotateZ(a) =>
          [
            "--tw-rotate-z: rotateZ(\{a}deg);",
            "transform: var(--tw-rotate-x, ) var(--tw-rotate-y, ) var(--tw-rotate-z, ) var(--tw-skew-x, ) var(--tw-skew-y, )\{imp};",
          ]
        SkewX(a) =>
          [
            "--tw-skew-x: skewX(\{a}deg);",
            "transform: var(--tw-rotate-x, ) var(--tw-rotate-y, ) var(--tw-rotate-z, ) var(--tw-skew-x, ) var(--tw-skew-y, )\{imp};",
          ]
        SkewY(a) =>
          [
            "--tw-skew-y: skewY(\{a}deg);",
            "transform: var(--tw-rotate-x, ) var(--tw-rotate-y, ) var(--tw-rotate-z, ) var(--tw-skew-x, ) var(--tw-skew-y, )\{imp};",
          ]
        Perspective(p) => ["perspective: \{p}px\{imp};"]
      }
    SetTransformOrigin(orig) => ["transform-origin: \{orig}\{imp};"]
    SetTransformNone => ["transform: none\{imp};"]
    SetTransition(_, del, Some((stiffness, damping, mass))) => {
      // `ease-spring-*`: the token's physics become a sampled `linear()`
      // easing that runs for the spring's own settle time.
      let tf = @tokens.spring_linear_easing_css(stiffness, damping, mass)
      let dur = @tokens.spring_settle_ms(stiffness, damping, mass).round()
      let out = [
        "--tw-ease: \{tf};",
        "--tw-duration: \{dur}ms;",
        "transition-timing-function: \{tf}\{imp};",
        "transition-duration: \{dur}ms\{imp};",
      ]
      if del > 0.0 {
        out.push("transition-delay: \{del}ms\{imp};")
      }
      out
    }
    SetTransition(dur, del, None) =>
      if dur == 0.0 && del == 0.0 {
        []
      } else if del > 0.0 {
        [
          "transition-timing-function: var(--tw-ease, cubic-bezier(0.4, 0, 0.2, 1))\{imp};",
          "transition-duration: var(--tw-duration, \{dur}ms)\{imp};",
          "transition-delay: \{del}ms\{imp};",
        ]
      } else {
        [
          "transition-timing-function: var(--tw-ease, cubic-bezier(0.4, 0, 0.2, 1))\{imp};",
          "transition-duration: var(--tw-duration, \{dur}ms)\{imp};",
        ]
      }
    SetTransitionProperty(prop) => ["transition-property: \{prop}\{imp};"]
    SetTransitionDuration(dur) =>
      ["--tw-duration: \{dur}ms;", "transition-duration: \{dur}ms\{imp};"]
    SetTransitionDelay(del) => ["transition-delay: \{del}ms\{imp};"]
    SetTransitionTiming(tf) =>
      ["--tw-ease: \{tf};", "transition-timing-function: \{tf}\{imp};"]
    SetAnimation(anim) => ["animation: \{anim}\{imp};"]
    SetFill(v) => ["fill: \{v}\{imp};"]
    SetStroke(v) => ["stroke: \{v}\{imp};"]
    SetStrokeWidth(v) => ["stroke-width: \{v}\{imp};"]
    SetObjectFit(v) => ["object-fit: \{v}\{imp};"]
    SetObjectPosition(v) => ["object-position: \{v}\{imp};"]
    SetMixBlendMode(v) => ["mix-blend-mode: \{v}\{imp};"]
    SetIsolation(v) => ["isolation: \{v}\{imp};"]
    SetAccentColor(v) => ["accent-color: \{v}\{imp};"]
    SetCaretColor(v) => ["caret-color: \{v}\{imp};"]
    SetAppearance(v) => ["appearance: \{v}\{imp};"]
    SetResize(v) => ["resize: \{v}\{imp};"]
    SetWillChange(v) => ["will-change: \{v}\{imp};"]
    SetCssProp(k, v) => ["\{k}: \{v}\{imp};"]
    SetSpaceX(l) => {
      let lv = l.to_css()
      [
        "--tw-space-x-reverse: 0;",
        "margin-inline-start: calc(\{lv} * var(--tw-space-x-reverse))\{imp};",
        "margin-inline-end: calc(\{lv} * calc(1 - var(--tw-space-x-reverse)))\{imp};",
      ]
    }
    SetSpaceY(l) => {
      let lv = l.to_css()
      [
        "--tw-space-y-reverse: 0;",
        "margin-block-start: calc(\{lv} * var(--tw-space-y-reverse))\{imp};",
        "margin-block-end: calc(\{lv} * calc(1 - var(--tw-space-y-reverse)))\{imp};",
      ]
    }
    SetSpaceReverse(rx, ry) => {
      let out : Array[String] = []
      if rx {
        out.push("--tw-space-x-reverse: 1;")
      }
      if ry {
        out.push("--tw-space-y-reverse: 1;")
      }
      out
    }
    SetDivideX(w) =>
      [
        "--tw-divide-x-reverse: 0;",
        "border-inline-style: var(--tw-border-style, solid)\{imp};",
        "border-inline-start-width: calc(\{w}px * var(--tw-divide-x-reverse))\{imp};",
        "border-inline-end-width: calc(\{w}px * calc(1 - var(--tw-divide-x-reverse)))\{imp};",
      ]
    SetDivideY(w) =>
      [
        "--tw-divide-y-reverse: 0;",
        "border-top-style: var(--tw-border-style, solid)\{imp};",
        "border-bottom-style: var(--tw-border-style, solid)\{imp};",
        "border-top-width: calc(\{w}px * var(--tw-divide-y-reverse))\{imp};",
        "border-bottom-width: calc(\{w}px * calc(1 - var(--tw-divide-y-reverse)))\{imp};",
      ]
    SetDivideColor(c) => ["border-color: \{@tokens.rgba_u32_to_css(c)}\{imp};"]
    SetDivideStyle(st) =>
      ["--tw-border-style: \{st.name()};", "border-style: \{st.name()}\{imp};"]
    SetDivideReverse(rx, ry) => {
      let out : Array[String] = []
      if rx {
        out.push("--tw-divide-x-reverse: 1;")
      }
      if ry {
        out.push("--tw-divide-y-reverse: 1;")
      }
      out
    }
    SetContainer(cname) =>
      if cname.length() > 0 {
        [
          "container-type: inline-size\{imp};",
          "container-name: \{cname}\{imp};",
        ]
      } else {
        ["container-type: inline-size\{imp};"]
      }
  }
}
