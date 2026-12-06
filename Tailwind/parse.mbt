/// - **Overlay**: builder-values — Tailwind v4 token parser, keyword utilities, and deterministic cascade sorter (`parse_tw_classes`).

///|
fn parse_keyword_utility(u : StringView) -> Array[TwDecl]? {
  match u {
    "flex" => Some([SetDisplay(Display::Flex)])
    "inline-flex" => Some([SetDisplay(Display::InlineFlex)])
    "block" => Some([SetDisplay(Display::Block)])
    "inline-block" => Some([SetDisplay(Display::InlineBlock)])
    "inline" => Some([SetDisplay(Display::Inline)])
    "grid" => Some([SetDisplay(Display::Grid)])
    "inline-grid" => Some([SetDisplay(Display::InlineGrid)])
    "contents" => Some([SetDisplay(Display::Contents)])
    "flow-root" => Some([SetDisplay(Display::FlowRoot)])
    "table" => Some([SetDisplay(Display::Table)])
    "table-row" => Some([SetDisplay(Display::TableRow)])
    "table-cell" => Some([SetDisplay(Display::TableCell)])
    "hidden" => Some([SetDisplay(Display::NoneDisplay)])
    "static" => Some([SetPosition(Position::Static)])
    "relative" => Some([SetPosition(Position::Relative)])
    "absolute" => Some([SetPosition(Position::Absolute)])
    "fixed" => Some([SetPosition(Position::Fixed)])
    "sticky" => Some([SetPosition(Position::Sticky)])
    "box-border" => Some([SetBoxSizing(BoxSizing::BorderBox)])
    "box-content" => Some([SetBoxSizing(BoxSizing::ContentBox)])
    "order-first" => Some([SetOrder(-9999)])
    "order-last" => Some([SetOrder(9999)])
    "order-none" => Some([SetOrder(0)])
    "visible" => Some([SetVisibilityHidden(false)])
    "invisible" | "collapse" => Some([SetVisibilityHidden(true)])
    "isolate" => Some([SetIsolation("isolate")])
    "isolation-auto" => Some([SetIsolation("auto")])
    "appearance-none" => Some([SetAppearance("none")])
    "appearance-auto" => Some([SetAppearance("auto")])
    "resize" => Some([SetResize("both")])
    "resize-none" => Some([SetResize("none")])
    "resize-x" => Some([SetResize("horizontal")])
    "resize-y" => Some([SetResize("vertical")])
    "overflow-visible" => Some([SetOverflow(OverflowMode::Visible)])
    "overflow-hidden" => Some([SetOverflow(OverflowMode::Hidden)])
    "overflow-clip" => Some([SetOverflow(OverflowMode::Clip)])
    "overflow-scroll" => Some([SetOverflow(OverflowMode::Scroll)])
    "overflow-auto" => Some([SetOverflow(OverflowMode::Auto)])
    "overflow-x-visible" => Some([SetOverflowX(OverflowMode::Visible)])
    "overflow-x-hidden" => Some([SetOverflowX(OverflowMode::Hidden)])
    "overflow-x-clip" => Some([SetOverflowX(OverflowMode::Clip)])
    "overflow-x-scroll" => Some([SetOverflowX(OverflowMode::Scroll)])
    "overflow-x-auto" => Some([SetOverflowX(OverflowMode::Auto)])
    "overflow-y-visible" => Some([SetOverflowY(OverflowMode::Visible)])
    "overflow-y-hidden" => Some([SetOverflowY(OverflowMode::Hidden)])
    "overflow-y-clip" => Some([SetOverflowY(OverflowMode::Clip)])
    "overflow-y-scroll" => Some([SetOverflowY(OverflowMode::Scroll)])
    "overflow-y-auto" => Some([SetOverflowY(OverflowMode::Auto)])
    "corner-squircle" | "corner-continuous" =>
      Some([SetCornerCurve(CornerCurve::Continuous)])
    "corner-round" => Some([SetCornerCurve(CornerCurve::Circular)])
    "corner-bevel" => Some([SetCornerCurve(CornerCurve::Bevel)])
    "corner-square" => Some([SetCornerCurve(CornerCurve::Square)])
    "flex-row" => Some([SetFlexDir(FlexDirection::Row)])
    "flex-row-reverse" => Some([SetFlexDir(FlexDirection::RowReverse)])
    "flex-col" => Some([SetFlexDir(FlexDirection::Column)])
    "flex-col-reverse" => Some([SetFlexDir(FlexDirection::ColumnReverse)])
    "flex-wrap" => Some([SetFlexWrap(FlexWrap::Wrap)])
    "flex-wrap-reverse" => Some([SetFlexWrap(FlexWrap::WrapReverse)])
    "flex-nowrap" => Some([SetFlexWrap(FlexWrap::NoWrap)])
    "flex-1" =>
      Some([
        SetFlexGrow(1.0),
        SetFlexShrink(1.0),
        SetFlexBasis(CssLength::Percent(0.0)),
      ])
    "flex-auto" =>
      Some([SetFlexGrow(1.0), SetFlexShrink(1.0), SetFlexBasis(CssLength::Auto)])
    "flex-initial" =>
      Some([SetFlexGrow(0.0), SetFlexShrink(1.0), SetFlexBasis(CssLength::Auto)])
    "flex-none" =>
      Some([SetFlexGrow(0.0), SetFlexShrink(0.0), SetFlexBasis(CssLength::Auto)])
    "grow" => Some([SetFlexGrow(1.0)])
    "shrink" => Some([SetFlexShrink(1.0)])
    "justify-start" => Some([SetJustifyContent(JustifyContent::FlexStart)])
    "justify-end" => Some([SetJustifyContent(JustifyContent::FlexEnd)])
    "justify-center" => Some([SetJustifyContent(JustifyContent::Center)])
    "justify-between" => Some([SetJustifyContent(JustifyContent::SpaceBetween)])
    "justify-around" => Some([SetJustifyContent(JustifyContent::SpaceAround)])
    "justify-evenly" => Some([SetJustifyContent(JustifyContent::SpaceEvenly)])
    "justify-stretch" => Some([SetJustifyContent(JustifyContent::Stretch)])
    "justify-normal" => Some([SetJustifyContent(JustifyContent::Normal)])
    "items-start" => Some([SetAlignItems(AlignItems::FlexStart)])
    "items-end" => Some([SetAlignItems(AlignItems::FlexEnd)])
    "items-center" => Some([SetAlignItems(AlignItems::Center)])
    "items-baseline" => Some([SetAlignItems(AlignItems::Baseline)])
    "items-stretch" => Some([SetAlignItems(AlignItems::Stretch)])
    "self-auto" => Some([SetAlignSelf(AlignSelf::Auto)])
    "self-start" => Some([SetAlignSelf(AlignSelf::FlexStart)])
    "self-end" => Some([SetAlignSelf(AlignSelf::FlexEnd)])
    "self-center" => Some([SetAlignSelf(AlignSelf::Center)])
    "self-stretch" => Some([SetAlignSelf(AlignSelf::Stretch)])
    "self-baseline" => Some([SetAlignSelf(AlignSelf::Baseline)])
    "content-start" => Some([SetAlignContent(AlignContent::FlexStart)])
    "content-end" => Some([SetAlignContent(AlignContent::FlexEnd)])
    "content-center" => Some([SetAlignContent(AlignContent::Center)])
    "content-between" => Some([SetAlignContent(AlignContent::SpaceBetween)])
    "content-around" => Some([SetAlignContent(AlignContent::SpaceAround)])
    "content-evenly" => Some([SetAlignContent(AlignContent::SpaceEvenly)])
    "content-stretch" | "content-normal" =>
      Some([SetAlignContent(AlignContent::Stretch)])
    "grid-cols-none" => Some([SetGridCols(None)])
    "grid-rows-none" => Some([SetGridRows(None)])
    "grid-cols-subgrid" => Some([SetGridColsSubgrid])
    "grid-rows-subgrid" => Some([SetGridRowsSubgrid])
    "grid-flow-row" => Some([SetGridAutoFlow(GridAutoFlowSpec::Row)])
    "grid-flow-col" => Some([SetGridAutoFlow(GridAutoFlowSpec::Column)])
    "grid-flow-row-dense" => Some([SetGridAutoFlow(GridAutoFlowSpec::RowDense)])
    "grid-flow-col-dense" =>
      Some([SetGridAutoFlow(GridAutoFlowSpec::ColumnDense)])
    "col-span-full" => Some([SetColSpan(Some(-1))])
    "row-span-full" => Some([SetRowSpan(Some(-1))])
    "col-end-auto" => Some([SetGridColEnd(Some(0))])
    "row-end-auto" => Some([SetGridRowEnd(Some(0))])
    "aspect-auto" => Some([SetAspectRatio(None)])
    "italic" => Some([SetItalic(true)])
    "not-italic" => Some([SetItalic(false)])
    "normal-nums" => Some([SetFontVariantNumeric("normal")])
    "ordinal" => Some([SetFontVariantNumeric("ordinal")])
    "slashed-zero" => Some([SetFontVariantNumeric("slashed-zero")])
    "lining-nums" => Some([SetFontVariantNumeric("lining-nums")])
    "oldstyle-nums" => Some([SetFontVariantNumeric("oldstyle-nums")])
    "proportional-nums" => Some([SetFontVariantNumeric("proportional-nums")])
    "tabular-nums" => Some([SetFontVariantNumeric("tabular-nums")])
    "diagonal-fractions" => Some([SetFontVariantNumeric("diagonal-fractions")])
    "stacked-fractions" => Some([SetFontVariantNumeric("stacked-fractions")])
    "underline" => Some([SetTextDecoration(TextDecoration::underline())])
    "overline" => Some([SetTextDecoration(TextDecoration::overline())])
    "line-through" => Some([SetTextDecoration(TextDecoration::line_through())])
    "no-underline" => Some([SetTextDecoration(TextDecoration::none())])
    "uppercase" => Some([SetTextTransform(TextTransform::Uppercase)])
    "lowercase" => Some([SetTextTransform(TextTransform::Lowercase)])
    "capitalize" => Some([SetTextTransform(TextTransform::Capitalize)])
    "normal-case" => Some([SetTextTransform(TextTransform::None_)])
    "text-left" => Some([SetTextAlign(TextAlign::Left)])
    "text-start" => Some([SetTextAlign(TextAlign::Start)])
    "text-center" => Some([SetTextAlign(TextAlign::Center)])
    "text-right" => Some([SetTextAlign(TextAlign::Right)])
    "text-end" => Some([SetTextAlign(TextAlign::End)])
    "text-justify" => Some([SetTextAlign(TextAlign::Justify)])
    "text-ellipsis" => Some([SetEllipsize(EllipsizeMode::Tail)])
    "text-clip" => Some([SetEllipsize(EllipsizeMode::Clip)])
    "text-wrap" => Some([SetTextWrap("wrap")])
    "text-nowrap" => Some([SetTextWrap("nowrap")])
    "text-balance" => Some([SetTextWrap("balance")])
    "text-pretty" => Some([SetTextWrap("pretty")])
    "break-normal" => Some([SetOverflowWrap("normal"), SetWordBreak("normal")])
    "break-words" | "wrap-break-word" => Some([SetOverflowWrap("break-word")])
    "wrap-anywhere" => Some([SetOverflowWrap("anywhere")])
    "wrap-normal" => Some([SetOverflowWrap("normal")])
    "break-all" => Some([SetWordBreak("break-all")])
    "break-keep" => Some([SetWordBreak("keep-all")])
    "truncate" =>
      Some([
        SetTruncate(true),
        SetNumberOfLines(1),
        SetEllipsize(EllipsizeMode::Tail),
        SetWhiteSpace(WhiteSpace::Nowrap),
        SetOverflow(OverflowMode::Hidden),
      ])
    "whitespace-nowrap" => Some([SetWhiteSpace(WhiteSpace::Nowrap)])
    "whitespace-normal" => Some([SetWhiteSpace(WhiteSpace::Normal)])
    "whitespace-pre" => Some([SetWhiteSpace(WhiteSpace::Pre)])
    "whitespace-pre-line" => Some([SetWhiteSpace(WhiteSpace::PreLine)])
    "whitespace-pre-wrap" => Some([SetWhiteSpace(WhiteSpace::PreWrap)])
    "line-clamp-none" => Some([SetNumberOfLines(0)])
    "border-solid" => Some([SetBorderStyle(BorderLineStyle::Solid)])
    "border-dashed" => Some([SetBorderStyle(BorderLineStyle::Dashed)])
    "border-dotted" => Some([SetBorderStyle(BorderLineStyle::Dotted)])
    "border-double" => Some([SetBorderStyle(BorderLineStyle::Double)])
    "border-none" | "border-hidden" =>
      Some([SetBorderStyle(BorderLineStyle::None)])
    "divide-solid" => Some([SetDivideStyle(BorderLineStyle::Solid)])
    "divide-dashed" => Some([SetDivideStyle(BorderLineStyle::Dashed)])
    "divide-dotted" => Some([SetDivideStyle(BorderLineStyle::Dotted)])
    "divide-double" => Some([SetDivideStyle(BorderLineStyle::Double)])
    "divide-none" => Some([SetDivideStyle(BorderLineStyle::None)])
    "divide-x-reverse" => Some([SetDivideReverse(true, false)])
    "divide-y-reverse" => Some([SetDivideReverse(false, true)])
    "outline-solid" => Some([SetOutlineStyle(BorderLineStyle::Solid)])
    "outline-dashed" => Some([SetOutlineStyle(BorderLineStyle::Dashed)])
    "outline-dotted" => Some([SetOutlineStyle(BorderLineStyle::Dotted)])
    "outline-double" => Some([SetOutlineStyle(BorderLineStyle::Double)])
    "outline-none" | "outline-hidden" =>
      Some([SetOutlineStyle(BorderLineStyle::None)])
    "ring-inset" => Some([SetRingInset(true)])
    "shadow-none" => Some([SetShadow([])])
    "inset-shadow-none" => Some([SetInsetShadow([])])
    "bg-none" => Some([SetGradientKind(None)])
    "bg-linear-to-t" | "bg-gradient-to-t" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(0.0)))])
    "bg-linear-to-tr" | "bg-gradient-to-tr" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(45.0)))])
    "bg-linear-to-r" | "bg-gradient-to-r" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(90.0)))])
    "bg-linear-to-br" | "bg-gradient-to-br" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(135.0)))])
    "bg-linear-to-b" | "bg-gradient-to-b" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(180.0)))])
    "bg-linear-to-bl" | "bg-gradient-to-bl" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(225.0)))])
    "bg-linear-to-l" | "bg-gradient-to-l" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(270.0)))])
    "bg-linear-to-tl" | "bg-gradient-to-tl" =>
      Some([SetGradientKind(Some(GradientKindSpec::Linear(315.0)))])
    "bg-radial" => Some([SetGradientKind(Some(GradientKindSpec::Radial))])
    "bg-conic" => Some([SetGradientKind(Some(GradientKindSpec::Conic))])
    "grayscale" => Some([SetFilterGrayscale(1.0)])
    "sepia" => Some([SetFilterSepia(1.0)])
    "invert" => Some([SetFilterInvert(1.0)])
    "transform-none" => Some([SetTransformNone])
    "transition-none" =>
      Some([SetTransitionProperty("none"), SetTransition(0.0, 0.0, None)])
    "pointer-events-none" => Some([SetPointerEvents(PointerEvents::None_)])
    "pointer-events-auto" => Some([SetPointerEvents(PointerEvents::Auto)])
    "select-none" => Some([SetUserSelectMode(UserSelect::None_)])
    "select-text" => Some([SetUserSelectMode(UserSelect::Text)])
    "select-auto" => Some([SetUserSelectMode(UserSelect::Auto)])
    "select-all" => Some([SetUserSelectMode(UserSelect::All)])
    "space-x-reverse" => Some([SetSpaceReverse(true, false)])
    "space-y-reverse" => Some([SetSpaceReverse(false, true)])
    "@container" => Some([SetContainer("")])
    _ =>
      match u.strip_prefix("@container/") {
        Some(cname) if cname.length() > 0 =>
          Some([SetContainer(cname.to_owned())])
        _ => None
      }
  }
}

///|
fn parse_bare_utility(
  design : DesignSystemSpec,
  u : StringView,
) -> Array[TwDecl]? {
  let def_bw = design.tokens.border_widths.get("default").unwrap_or(1.0)
  let def_r = design.tokens.radii.get("sm").unwrap_or(4.0)
  let def_dur = design.tokens.durations.get("normal").unwrap_or(150.0)
  match u {
    "border" => Some([SetBorderWidth(All, def_bw)])
    "border-t" => Some([SetBorderWidth(Top, def_bw)])
    "border-r" => Some([SetBorderWidth(Right, def_bw)])
    "border-b" => Some([SetBorderWidth(Bottom, def_bw)])
    "border-l" => Some([SetBorderWidth(Left, def_bw)])
    "border-x" => Some([SetBorderWidth(Horizontal, def_bw)])
    "border-y" => Some([SetBorderWidth(Vertical, def_bw)])
    "border-s" => Some([SetBorderWidth(Start, def_bw)])
    "border-e" => Some([SetBorderWidth(End, def_bw)])
    "outline" =>
      Some([SetOutlineWidth(1.0), SetOutlineStyle(BorderLineStyle::Solid)])
    "ring" => Some([SetRingWidth(1.0)])
    "inset-ring" => Some([SetInsetRingWidth(1.0)])
    "shadow" => Some([SetShadow(design.resolve_shadow("").unwrap_or([]))])
    "rounded" => Some([SetCornerRadius(All, def_r)])
    "rounded-t" => Some([SetCornerRadius(Top, def_r)])
    "rounded-r" => Some([SetCornerRadius(Right, def_r)])
    "rounded-b" => Some([SetCornerRadius(Bottom, def_r)])
    "rounded-l" => Some([SetCornerRadius(Left, def_r)])
    "rounded-tl" => Some([SetCornerRadius(TopLeft, def_r)])
    "rounded-tr" => Some([SetCornerRadius(TopRight, def_r)])
    "rounded-br" => Some([SetCornerRadius(BottomRight, def_r)])
    "rounded-bl" => Some([SetCornerRadius(BottomLeft, def_r)])
    "rounded-s" => Some([SetCornerRadius(Start, def_r)])
    "rounded-e" => Some([SetCornerRadius(End, def_r)])
    "rounded-ss" => Some([SetCornerRadius(StartStart, def_r)])
    "rounded-se" => Some([SetCornerRadius(StartEnd, def_r)])
    "rounded-es" => Some([SetCornerRadius(EndStart, def_r)])
    "rounded-ee" => Some([SetCornerRadius(EndEnd, def_r)])
    "backdrop-blur" => Some([SetBackdropBlur(8.0)])
    "blur" => Some([SetBlur(8.0)])
    "divide-x" => Some([SetDivideX(1.0)])
    "divide-y" => Some([SetDivideY(1.0)])
    "transition" =>
      Some([
        SetTransitionProperty(
          "color, background-color, border-color, outline-color, text-decoration-color, fill, stroke, opacity, box-shadow, transform, translate, scale, rotate, filter, backdrop-filter",
        ),
        SetTransition(def_dur, 0.0, None),
      ])
    "transition-all" =>
      Some([SetTransitionProperty("all"), SetTransition(def_dur, 0.0, None)])
    "transition-colors" =>
      Some([
        SetTransitionProperty(
          "color, background-color, border-color, outline-color, text-decoration-color, fill, stroke",
        ),
        SetTransition(def_dur, 0.0, None),
      ])
    "transition-opacity" =>
      Some([SetTransitionProperty("opacity"), SetTransition(def_dur, 0.0, None)])
    "transition-shadow" =>
      Some([
        SetTransitionProperty("box-shadow"),
        SetTransition(def_dur, 0.0, None),
      ])
    "transition-transform" =>
      Some([
        SetTransitionProperty("transform, translate, scale, rotate"),
        SetTransition(def_dur, 0.0, None),
      ])
    _ => None
  }
}

///|
fn parse_size_val(design : DesignSystemSpec, v : StringView) -> CssLength? {
  match v {
    "fit" => Some(CssLength::FitContent)
    "min" => Some(CssLength::MinContent)
    "max" => Some(CssLength::MaxContent)
    "screen" => Some(CssLength::Screen)
    "svw" => Some(CssLength::Svw)
    "svh" => Some(CssLength::Svh)
    "lvw" => Some(CssLength::Lvw)
    "lvh" => Some(CssLength::Lvh)
    "dvw" => Some(CssLength::Dvw)
    "dvh" => Some(CssLength::Dvh)
    "prose" => Some(CssLength::Ch(65.0))
    _ =>
      match @tokens.container_px(v) {
        Some(cw) => Some(CssLength::Points(cw))
        None => parse_length_val(design, v, false, true, true)
      }
  }
}

///|
fn parse_line_height_decl(design : DesignSystemSpec, v : StringView) -> TwDecl? {
  match @tokens.leading_multiple(v) {
    Some(m) => return Some(SetLineHeightMult(m))
    None => ()
  }
  match parse_bare_nonneg_num(v) {
    Some(n) => return Some(SetLineHeightPoints(n * design.tokens.spacing_unit))
    None => ()
  }
  match unwrap_bracket(v) {
    Some(raw) => {
      let t = raw.trim()
      match t.strip_suffix("%") {
        Some(p) =>
          return parse_double_opt(p).map(fn(pct) {
            SetLineHeightEm(pct / 100.0)
          })
        None => ()
      }
      match t.strip_suffix("em") {
        Some(e) if !t.has_suffix("rem") =>
          return parse_double_opt(e).map(fn(em) { SetLineHeightEm(em) })
        _ => ()
      }
      match parse_css_length_px(t) {
        Some(px) => return Some(SetLineHeightPoints(px))
        None => ()
      }
      match parse_double_opt(t) {
        Some(m) => return Some(SetLineHeightMult(m))
        None => ()
      }
    }
    None => ()
  }
  None
}

///|
fn find_top_level_slash(s : StringView) -> Int32 {
  let len = s.length()
  let mut depth = 0
  let mut i = 0
  while i < len {
    let cu = s.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 47 && depth == 0 {
      return i
    }
    i = i + 1
  }
  -1
}

///|
fn parse_text_utility(
  design : DesignSystemSpec,
  v : StringView,
) -> Array[TwDecl]? {
  let slash = find_top_level_slash(v)
  let (base, lh_opt) : (StringView, StringView?) = if slash >= 0 {
    let b = v.clamped_view(end=slash)
    let l = v.clamped_view(start=slash + 1)
    let is_bracket_or_len = b.has_prefix("(length:") ||
      (
        b.has_prefix("[") &&
        !b.has_prefix("[#") &&
        !b.has_prefix("[rgb") &&
        !b.has_prefix("[hsl") &&
        !b.has_prefix("[oklch") &&
        !b.has_prefix("[color:")
      )
    if is_bracket_or_len ||
      (!b.has_prefix("[") && design.tokens.text_scale.contains(b.to_owned())) {
      (b, Some(l))
    } else {
      (v, None)
    }
  } else {
    (v, None)
  }
  if !base.has_prefix("[") && !base.has_prefix("(") {
    match design.tokens.text_scale.get(base.to_owned()) {
      Some(entry) => {
        let decls : Array[TwDecl] = [SetFontSize(entry.font_size)]
        match lh_opt {
          Some(lh_str) =>
            match parse_line_height_decl(design, lh_str) {
              Some(lh_decl) => decls.push(lh_decl)
              None => return None
            }
          None => decls.push(SetDefaultLineHeightPoints(entry.line_height))
        }
        return Some(decls)
      }
      None => ()
    }
  }
  match unwrap_paren_var(base) {
    Some((hint, var_name)) =>
      if hint is Some("length") {
        return design.resolve_number(var_name).map(fn(fs) { [SetFontSize(fs)] })
      }
    None => ()
  }
  match unwrap_bracket(base) {
    Some(raw) => {
      if raw.has_prefix("length:") {
        return parse_css_length_px(strip_hint_view(raw, "length")).map(fn(fs) {
          let decls : Array[TwDecl] = [SetFontSize(fs)]
          match lh_opt {
            Some(lh_str) =>
              match parse_line_height_decl(design, lh_str) {
                Some(d) => decls.push(d)
                None => ()
              }
            None => ()
          }
          decls
        })
      }
      if !raw.has_prefix("color:") {
        match parse_css_length_px(raw) {
          Some(fs) => {
            let decls : Array[TwDecl] = [SetFontSize(fs)]
            match lh_opt {
              Some(lh_str) =>
                match parse_line_height_decl(design, lh_str) {
                  Some(d) => decls.push(d)
                  None => return None
                }
              None => ()
            }
            return Some(decls)
          }
          None => ()
        }
      }
    }
    None => ()
  }
  match parse_color_token(design, v) {
    Some(Static(c)) => Some([SetTextColor(Some(c))])
    Some(Current(_)) => Some([SetTextColor(None)])
    Some(Theme(name, alpha)) => Some([SetTextTheme(name, alpha)])
    Some(CssVar(var_name, alpha)) =>
      Some([SetCssProp("color", css_var_color_expr(var_name, alpha))])
    None => None
  }
}

///|
fn parse_border_utility(
  design : DesignSystemSpec,
  side : BorderSideMask,
  v : StringView,
) -> Array[TwDecl]? {
  match parse_border_width_px(design, v) {
    Some(w) => return Some([SetBorderWidth(side, w)])
    None => ()
  }
  match parse_color_token(design, v) {
    Some(Static(c)) => Some([SetBorderColor(side, c)])
    Some(Current(a)) => Some([SetBorderCurrent(side, a)])
    Some(Theme(name, a)) => Some([SetBorderTheme(side, name, a)])
    Some(CssVar(var_name, a)) => {
      let prop = match side {
        All => "border-color"
        Horizontal => "border-inline-color"
        Vertical => "border-block-color"
        Top => "border-top-color"
        Right => "border-right-color"
        Bottom => "border-bottom-color"
        Left => "border-left-color"
        Start => "border-inline-start-color"
        End => "border-inline-end-color"
      }
      Some([SetCssProp(prop, css_var_color_expr(var_name, a))])
    }
    None => None
  }
}

///|
fn parse_arbitrary_css_prop(u : StringView) -> Array[TwDecl]? {
  let ulen = u.length()
  if ulen < 5 || u.unsafe_get(0) != 91 || u.unsafe_get(ulen - 1) != 93 {
    return None
  }
  match unwrap_bracket(u) {
    Some(raw) =>
      match raw.split_once(":") {
        Some((prop_v, val_v)) => {
          let prop = prop_v.trim()
          let val = val_v.trim()
          if prop.length() > 0 && val.length() > 0 {
            Some([SetCssProp(prop.to_owned(), val.to_owned())])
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
fn parse_utility_decls(
  design : DesignSystemSpec,
  utility_view : StringView,
) -> Array[TwDecl]? {
  if utility_view.length() == 0 {
    return None
  }
  if utility_view.unsafe_get(0) == 91 {
    return parse_arbitrary_css_prop(utility_view)
  }
  match parse_keyword_utility(utility_view) {
    Some(d) => return Some(d)
    None => ()
  }
  match parse_bare_utility(design, utility_view) {
    Some(d) => return Some(d)
    None => ()
  }
  let (neg, u) = if utility_view.unsafe_get(0) == 45 {
    (true, utility_view.clamped_view(start=1).to_owned())
  } else {
    (false, utility_view.to_owned())
  }
  match parse_spacing_inset_transform(design, u, neg) {
    Some(d) => return Some(d)
    None => ()
  }
  if neg {
    return parse_v4_utilities(design, u, true)
  }
  match parse_sizing_flex_grid_typo(design, u) {
    Some(d) => return Some(d)
    None => ()
  }
  if u.unsafe_get(0) == 98 &&
    (
      u.has_prefix("bg-linear") ||
      u.has_prefix("bg-gradient-") ||
      u.has_prefix("bg-radial") ||
      u.has_prefix("bg-conic")
    ) {
    match parse_gradient_v4(u, false) {
      Some(d) => return Some(d)
      None => ()
    }
  }
  match parse_visual_effects_utility(design, u) {
    Some(d) => return Some(d)
    None => ()
  }
  parse_v4_utilities(design, u, false)
}

///|
priv enum ParsedToken {
  Rule(CompiledRule)
  Group(String)
  Peer(String)
}

///|
fn find_top_level_colons(tok : StringView) -> Array[Int32] {
  let positions : Array[Int32] = []
  let len = tok.length()
  let mut depth = 0
  let mut i = 0
  while i < len {
    let cu = tok.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 58 && depth == 0 {
      positions.push(i)
    }
    i = i + 1
  }
  positions
}

///|
fn parse_single_token_view(
  design : DesignSystemSpec,
  token_view : StringView,
) -> ParsedToken? {
  let len = token_view.length()
  if len == 0 {
    return None
  }
  // Fast scan for top-level ':' (avoids Array allocation on plain tokens)
  let mut has_colon = false
  let mut depth = 0
  let mut i = 0
  while i < len {
    let cu = token_view.unsafe_get(i)
    if cu == 91 || cu == 40 {
      depth = depth + 1
    } else if cu == 93 || cu == 41 {
      if depth > 0 {
        depth = depth - 1
      }
    } else if cu == 58 && depth == 0 {
      has_colon = true
      break
    }
    i = i + 1
  }
  if !has_colon {
    let mut u_view = token_view
    let mut important = false
    if len > 1 && token_view.unsafe_get(0) == 33 {
      u_view = token_view.clamped_view(start=1)
      important = true
    } else if len > 1 && token_view.unsafe_get(len - 1) == 33 {
      u_view = token_view.clamped_view(end=len - 1)
      important = true
    }
    if !important {
      if u_view == "group" {
        return Some(Group(""))
      }
      if u_view.has_prefix("group/") && u_view.length() > 6 {
        return Some(Group(u_view.clamped_view(start=6).to_owned()))
      }
      if u_view == "peer" {
        return Some(Peer(""))
      }
      if u_view.has_prefix("peer/") && u_view.length() > 5 {
        return Some(Peer(u_view.clamped_view(start=5).to_owned()))
      }
    }
    return parse_utility_decls(design, u_view).map(fn(decls) {
      Rule({
        cond: VariantCondition::default(),
        rank: VariantRank::empty(),
        important,
        decls,
        raw_token: token_view.to_owned(),
      })
    })
  }
  let colons = find_top_level_colons(token_view)
  let last_colon = colons[colons.length() - 1]
  let mut u_view = token_view.clamped_view(start=last_colon + 1)
  if u_view.length() == 0 {
    return None
  }
  let mut important = false
  let ulen = u_view.length()
  if ulen > 1 && u_view.unsafe_get(0) == 33 {
    u_view = u_view.clamped_view(start=1)
    important = true
  } else if ulen > 1 && u_view.unsafe_get(ulen - 1) == 33 {
    u_view = u_view.clamped_view(end=ulen - 1)
    important = true
  }
  let cond = VariantCondition::default()
  let rank = VariantRank::empty()
  let mut seg_start = 0
  for cpos in colons {
    let seg = token_view.clamped_view(start=seg_start, end=cpos)
    match parse_variant(seg, cond) {
      Some(rk) => rank.add(rk)
      None => return None
    }
    seg_start = cpos + 1
  }
  if (cond.states & TW_STATE_INTERACTION) != 0U {
    cond.not_states = cond.not_states | TW_STATE_DISABLED
  }
  parse_utility_decls(design, u_view).map(fn(decls) {
    Rule({ cond, rank, important, decls, raw_token: token_view.to_owned(), })
  })
}

///|
fn decl_deps(d : TwDecl) -> UInt32 {
  match d {
    SetBgTheme(_, _)
    | SetTextTheme(_, _)
    | SetBorderTheme(_, _, _)
    | SetRingTheme(_, _)
    | SetInsetRingTheme(_, _)
    | SetTextDecorationColorTheme(_, _) => TW_DEP_DARK | TW_DEP_THEME
    SetBgCurrent(_)
    | SetBorderCurrent(_, _)
    | SetOutlineCurrent(_)
    | SetRingCurrent(_)
    | SetInsetRingCurrent(_)
    | SetTextDecorationColorCurrent(_) => TW_DEP_CURRENT_COLOR
    _ => 0U
  }
}

///|
fn is_ws_cu(cu : UInt16) -> Bool {
  cu == 32 || cu == 9 || cu == 10 || cu == 13
}

///|
/// Parse a Tailwind v4 class string against `design` without caching, returning
/// cascade-ordered `CompiledClassList`.
pub fn parse_tw_classes(
  cls : StringView,
  design~ : DesignSystemSpec = default_design_system(),
) -> CompiledClassList {
  let rules : Array[CompiledRule] = []
  let groups : Array[String] = []
  let peers : Array[String] = []
  let containers : Array[String] = []
  let unknown : Array[String] = []
  let mut deps = 0U
  let mut tracked = 0U
  let mut has_display_flex = false
  let mut has_text_color = false
  let mut has_default_leading = false
  let mut has_parts = false
  let len = cls.length()
  let mut i = 0
  while i < len {
    while i < len && is_ws_cu(cls.unsafe_get(i)) {
      i = i + 1
    }
    if i >= len {
      break
    }
    let start = i
    while i < len && !is_ws_cu(cls.unsafe_get(i)) {
      i = i + 1
    }
    let tok_view = cls.clamped_view(start~, end=i)
    match parse_single_token_view(design, tok_view) {
      Some(Group(g)) => {
        tracked = tracked |
          TW_STATE_PRESSED |
          TW_STATE_HOVERED |
          TW_STATE_FOCUS_WITHIN
        groups.push(g)
      }
      Some(Peer(p)) => {
        tracked = tracked |
          TW_STATE_PRESSED |
          TW_STATE_HOVERED |
          TW_STATE_FOCUSED |
          TW_STATE_CHECKED |
          TW_STATE_DISABLED
        peers.push(p)
      }
      Some(Rule(r)) => {
        deps = deps | r.cond.deps()
        tracked = tracked | (r.cond.states & (TW_STATE_DISABLED ^ 0xFFFFFFFFU))
        for d in r.decls {
          deps = deps | decl_deps(d)
          match d {
            SetDisplay(Display::Flex) | SetDisplay(Display::InlineFlex) =>
              has_display_flex = true
            SetContainer(cname) => containers.push(cname)
            SetTextColor(Some(_)) | SetTextTheme(_, _) => has_text_color = true
            SetDefaultLineHeightPoints(_) => has_default_leading = true
            SetCornerRadius(_, _)
            | SetCornerCurve(_)
            | SetBorderWidth(_, _)
            | SetBorderColor(_, _)
            | SetBorderCurrent(_, _)
            | SetBorderTheme(_, _, _)
            | SetBorderStyle(_)
            | SetShadow(_)
            | SetShadowColor(_)
            | SetInsetShadow(_)
            | SetInsetShadowColor(_)
            | SetRingWidth(_)
            | SetRingInset(_)
            | SetRingColor(_)
            | SetRingCurrent(_)
            | SetRingTheme(_, _)
            | SetRingOffset(_)
            | SetRingOffsetColor(_)
            | SetInsetRingWidth(_)
            | SetInsetRingColor(_)
            | SetInsetRingCurrent(_)
            | SetInsetRingTheme(_, _)
            | SetGradientKind(_)
            | SetGradientFrom(_, _)
            | SetGradientVia(_, _)
            | SetGradientTo(_, _)
            | SetGradientFromPos(_)
            | SetGradientViaPos(_)
            | SetGradientToPos(_)
            | SetDropShadow(_)
            | SetBackdropBlur(_)
            | SetBackdropBrightness(_)
            | SetBackdropContrast(_)
            | SetBackdropGrayscale(_)
            | SetBackdropHueRotate(_)
            | SetBackdropInvert(_)
            | SetBackdropOpacity(_)
            | SetBackdropSaturate(_)
            | SetBackdropSepia(_)
            | SetBlur(_)
            | SetFilterBrightness(_)
            | SetFilterContrast(_)
            | SetFilterGrayscale(_)
            | SetFilterSaturate(_)
            | SetFilterSepia(_)
            | SetFilterHueRotate(_)
            | SetFilterInvert(_)
            | SetTransformOp(_)
            | SetTransformNone
            | SetTransition(_, _, _)
            | SetTransitionDuration(_)
            | SetTransitionDelay(_) => has_parts = true
            _ => ()
          }
        }
        rules.push(r)
      }
      None => unknown.push(tok_view.to_owned())
    }
  }
  // Stable insertion sort by Tailwind v4 cascade: non-important before important, then VariantRank
  let n = rules.length()
  let mut idx = 1
  while idx < n {
    let cur = rules[idx]
    let mut j = idx
    while j > 0 {
      let prev = rules[j - 1]
      let swap = if prev.important != cur.important {
        prev.important && !cur.important
      } else {
        prev.rank.compare(cur.rank) > 0
      }
      if !swap {
        break
      }
      rules[j] = prev
      j = j - 1
    }
    rules[j] = cur
    idx = idx + 1
  }
  {
    rules,
    deps,
    tracked_states: tracked,
    groups,
    peers,
    containers,
    unknown,
    has_display_flex,
    has_text_color,
    has_default_leading,
    has_parts,
  }
}
