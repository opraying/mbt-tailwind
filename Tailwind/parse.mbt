/// - **Overlay**: builder-values — Tailwind v4 token parser, keyword utilities, and deterministic cascade sorter (`parse_tw_classes`).

///|
fn parse_keyword_utility(u : String) -> Array[TwDecl]? {
  match u {
    "flex" => Some([SetDisplay(Display::Flex), DefaultFlexRow])
    "inline-flex" => Some([SetDisplay(Display::InlineFlex), DefaultFlexRow])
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
    "visible" => Some([SetVisibilityHidden(false)])
    "invisible" | "collapse" => Some([SetVisibilityHidden(true)])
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
    "underline" => Some([SetTextDecoration(TextDecoration::underline())])
    "line-through" => Some([SetTextDecoration(TextDecoration::line_through())])
    "no-underline" => Some([SetTextDecoration(TextDecoration::none())])
    "uppercase" => Some([SetTextTransform(TextTransform::Uppercase)])
    "lowercase" => Some([SetTextTransform(TextTransform::Lowercase)])
    "capitalize" => Some([SetTextTransform(TextTransform::Capitalize)])
    "normal-case" => Some([SetTextTransform(TextTransform::None_)])
    "text-left" | "text-start" => Some([SetTextAlign(TextAlign::Start)])
    "text-center" => Some([SetTextAlign(TextAlign::Center)])
    "text-right" | "text-end" => Some([SetTextAlign(TextAlign::End)])
    "text-justify" => Some([SetTextAlign(TextAlign::Justify)])
    "text-ellipsis" => Some([SetEllipsize(EllipsizeMode::Tail)])
    "text-clip" => Some([SetEllipsize(EllipsizeMode::Clip)])
    "truncate" =>
      Some([
        SetTruncate(true),
        SetNumberOfLines(1),
        SetEllipsize(EllipsizeMode::Tail),
        SetWhiteSpace(WhiteSpace::Nowrap),
        SetOverflow(OverflowMode::Hidden),
      ])
    "whitespace-nowrap" | "text-nowrap" =>
      Some([SetWhiteSpace(WhiteSpace::Nowrap)])
    "whitespace-normal" | "text-wrap" =>
      Some([SetWhiteSpace(WhiteSpace::Normal)])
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
    "outline-solid" => Some([SetOutlineStyle(BorderLineStyle::Solid)])
    "outline-dashed" => Some([SetOutlineStyle(BorderLineStyle::Dashed)])
    "outline-dotted" => Some([SetOutlineStyle(BorderLineStyle::Dotted)])
    "outline-double" => Some([SetOutlineStyle(BorderLineStyle::Double)])
    "outline-none" | "outline-hidden" =>
      Some([SetOutlineStyle(BorderLineStyle::None)])
    "ring-inset" => Some([SetRingInset(true)])
    "shadow-none" => Some([SetShadow([])])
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
    "transition-none" => Some([SetTransition(0.0, 0.0, None)])
    "pointer-events-none" => Some([SetPointerEvents(PointerEvents::None_)])
    "pointer-events-auto" => Some([SetPointerEvents(PointerEvents::Auto)])
    "select-none" => Some([SetUserSelect(Some(false))])
    "select-text" => Some([SetUserSelect(Some(true))])
    "select-auto" => Some([SetUserSelect(None)])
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
fn parse_bare_utility(design : DesignSystemSpec, u : String) -> Array[TwDecl]? {
  let def_bw = design.tokens.border_widths.get("default").unwrap_or(1.0)
  let def_r = design.tokens.radii.get("sm").unwrap_or(4.0)
  match u {
    "border" => Some([SetBorderWidth(All, def_bw)])
    "border-t" => Some([SetBorderWidth(Top, def_bw)])
    "border-r" => Some([SetBorderWidth(Right, def_bw)])
    "border-b" => Some([SetBorderWidth(Bottom, def_bw)])
    "border-l" => Some([SetBorderWidth(Left, def_bw)])
    "border-x" => Some([SetBorderWidth(Horizontal, def_bw)])
    "border-y" => Some([SetBorderWidth(Vertical, def_bw)])
    "outline" =>
      Some([SetOutlineWidth(1.0), SetOutlineStyle(BorderLineStyle::Solid)])
    "ring" => Some([SetRingWidth(3.0)])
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
    "backdrop-blur" => Some([SetBackdropBlur(8.0)])
    "blur" => Some([SetBlur(8.0)])
    "divide-x" => Some([SetDivideX(1.0)])
    "divide-y" => Some([SetDivideY(1.0)])
    "transition"
    | "transition-all"
    | "transition-colors"
    | "transition-opacity"
    | "transition-shadow"
    | "transition-transform" =>
      Some([
        SetTransition(
          design.tokens.durations.get("normal").unwrap_or(150.0),
          0.0,
          None,
        ),
      ])
    _ => None
  }
}

///|
fn parse_size_val(design : DesignSystemSpec, v : String) -> CssLength? {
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
    "prose" => Some(CssLength::Points(65.0 * 8.0))
    _ =>
      match @tokens.container_px(v) {
        Some(cw) => Some(CssLength::Points(cw))
        None => parse_length_val(design, v, false, true, true)
      }
  }
}

///|
fn parse_line_height_decl(design : DesignSystemSpec, v : String) -> TwDecl? {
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
      let t = raw.trim().to_owned()
      match t.strip_suffix("%") {
        Some(p) =>
          return parse_double_opt(p.to_owned()).map(fn(pct) {
            SetLineHeightEm(pct / 100.0)
          })
        None => ()
      }
      match t.strip_suffix("em") {
        Some(e) if !t.has_suffix("rem") =>
          return parse_double_opt(e.to_owned()).map(fn(em) {
            SetLineHeightEm(em)
          })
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
fn parse_text_utility(design : DesignSystemSpec, v : String) -> Array[TwDecl]? {
  let (base, lh_opt) = match v.split_once("/") {
    Some((b, l)) => {
      let bs = b.to_owned()
      if design.tokens.text_scale.contains(bs) ||
        (bs.has_prefix("[") && !bs.has_prefix("[#")) ||
        bs.has_prefix("(length:") {
        (bs, Some(l.to_owned()))
      } else {
        (v, None)
      }
    }
    None => (v, None)
  }
  match design.tokens.text_scale.get(base) {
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
        return parse_css_length_px(strip_hint(raw, "length")).map(fn(fs) {
          [SetFontSize(fs)]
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
    None => None
  }
}

///|
fn parse_border_utility(
  design : DesignSystemSpec,
  side : BorderSideMask,
  v : String,
) -> Array[TwDecl]? {
  match parse_border_width_px(design, v) {
    Some(w) => return Some([SetBorderWidth(side, w)])
    None => ()
  }
  match parse_color_token(design, v) {
    Some(Static(c)) => Some([SetBorderColor(side, c)])
    Some(Current(a)) => Some([SetBorderCurrent(side, a)])
    Some(Theme(name, a)) => Some([SetBorderTheme(side, name, a)])
    None => None
  }
}

///|
fn parse_utility_decls(
  design : DesignSystemSpec,
  utility : String,
) -> Array[TwDecl]? {
  match parse_keyword_utility(utility) {
    Some(d) => return Some(d)
    None => ()
  }
  match parse_bare_utility(design, utility) {
    Some(d) => return Some(d)
    None => ()
  }
  let (neg, u) = match utility.strip_prefix("-") {
    Some(rest) => (true, rest.to_owned())
    None => (false, utility)
  }
  match parse_spacing_inset_transform(design, u, neg) {
    Some(d) => return Some(d)
    None => ()
  }
  if neg {
    return None
  }
  match parse_sizing_flex_grid_typo(design, u) {
    Some(d) => return Some(d)
    None => ()
  }
  parse_visual_effects_utility(design, u)
}

///|
priv enum ParsedToken {
  Rule(CompiledRule)
  Group(String)
  Peer(String)
}

///|
fn parse_single_token(
  design : DesignSystemSpec,
  token : String,
) -> ParsedToken? {
  let parts = split_variants(token)
  if parts.length() == 0 {
    return None
  }
  let mut utility = parts[parts.length() - 1]
  let mut important = false
  if utility.has_prefix("!") && utility.length() > 1 {
    utility = utility.clamped_view(start=1).to_owned()
    important = true
  } else if utility.has_suffix("!") && utility.length() > 1 {
    utility = utility.clamped_view(end=utility.length() - 1).to_owned()
    important = true
  }
  if parts.length() == 1 && !important {
    if utility == "group" {
      return Some(Group(""))
    }
    match utility.strip_prefix("group/") {
      Some(gname) if gname.length() > 0 => return Some(Group(gname.to_owned()))
      _ => ()
    }
    if utility == "peer" {
      return Some(Peer(""))
    }
    match utility.strip_prefix("peer/") {
      Some(pname) if pname.length() > 0 => return Some(Peer(pname.to_owned()))
      _ => ()
    }
  }
  let cond = VariantCondition::default()
  let rank = VariantRank::empty()
  let mut i = 0
  while i < parts.length() - 1 {
    match parse_variant(parts[i], cond) {
      Some(rk) => rank.add(rk)
      None => return None
    }
    i = i + 1
  }
  if (cond.states & TW_STATE_INTERACTION) != 0U {
    cond.not_states = cond.not_states | TW_STATE_DISABLED
  }
  parse_utility_decls(design, utility).map(fn(decls) {
    Rule({ cond, rank, important, decls, raw_token: token, })
  })
}

///|
fn decl_deps(d : TwDecl) -> UInt32 {
  match d {
    SetBgTheme(_, _)
    | SetTextTheme(_, _)
    | SetBorderTheme(_, _, _)
    | SetRingTheme(_, _) => TW_DEP_DARK | TW_DEP_THEME
    SetBgCurrent(_)
    | SetBorderCurrent(_, _)
    | SetOutlineCurrent(_)
    | SetRingCurrent(_) => TW_DEP_CURRENT_COLOR
    _ => 0U
  }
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
  for tok in tw_split_ws(cls.to_owned()) {
    match parse_single_token(design, tok) {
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
            DefaultFlexRow => has_display_flex = true
            SetContainer(cname) => containers.push(cname)
            _ => ()
          }
        }
        rules.push(r)
      }
      None => unknown.push(tok)
    }
  }
  // Stable insertion sort by Tailwind v4 cascade: non-important before important, then VariantRank
  let n = rules.length()
  let mut i = 1
  while i < n {
    let cur = rules[i]
    let mut j = i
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
    i = i + 1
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
  }
}
