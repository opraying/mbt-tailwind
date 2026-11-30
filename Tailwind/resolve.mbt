/// - **Overlay**: builder-values — `CompiledClassList::apply_with_props`, `apply`, and `resolve` cascade evaluator.

///|
priv struct AccumParts {
  mut borders : BorderSides?
  mut corners : CornerRadiiSpec?
  mut shadows : Array[BoxShadowSpec]?
  mut shadow_color : UInt32?
  mut ring_width : Double?
  mut ring_inset : Bool
  mut ring_color : UInt32?
  mut ring_offset : Double?
  mut ring_offset_color : UInt32?
  mut gradient_kind : GradientKindSpec?
  mut gradient_cleared : Bool
  mut from_color : (UInt32, Double)?
  mut via_color : (UInt32, Double)?
  mut to_color : (UInt32, Double)?
  mut filter : FilterSpec?
  mut backdrop_filter : FilterSpec?
  transforms : Array[TransformOp]
  mut transforms_cleared : Bool
}

///|
fn AccumParts::empty() -> AccumParts {
  {
    borders: None,
    corners: None,
    shadows: None,
    shadow_color: None,
    ring_width: None,
    ring_inset: false,
    ring_color: None,
    ring_offset: None,
    ring_offset_color: None,
    gradient_kind: None,
    gradient_cleared: false,
    from_color: None,
    via_color: None,
    to_color: None,
    filter: None,
    backdrop_filter: None,
    transforms: [],
    transforms_cleared: false,
  }
}

///|
fn ensure_filter(parts : AccumParts) -> FilterSpec {
  match parts.filter {
    Some(f) => f
    None => {
      let f = FilterSpec::default()
      parts.filter = Some(f)
      f
    }
  }
}

///|
fn ensure_backdrop_filter(parts : AccumParts) -> FilterSpec {
  match parts.backdrop_filter {
    Some(f) => f
    None => {
      let f = FilterSpec::default()
      parts.backdrop_filter = Some(f)
      f
    }
  }
}

///|
fn apply_border_width_side(
  bs : BorderSides,
  side : BorderSideMask,
  w : Double,
  rtl : Bool,
) -> Unit {
  let val = w.max(0.0)
  match side {
    All => {
      bs.top_width = val
      bs.right_width = val
      bs.bottom_width = val
      bs.left_width = val
    }
    Horizontal => {
      bs.left_width = val
      bs.right_width = val
    }
    Vertical => {
      bs.top_width = val
      bs.bottom_width = val
    }
    Top => bs.top_width = val
    Right => bs.right_width = val
    Bottom => bs.bottom_width = val
    Left => bs.left_width = val
    Start => if rtl { bs.right_width = val } else { bs.left_width = val }
    End => if rtl { bs.left_width = val } else { bs.right_width = val }
  }
}

///|
fn apply_border_color_side(
  bs : BorderSides,
  side : BorderSideMask,
  col : UInt32,
  rtl : Bool,
) -> Unit {
  match side {
    All => {
      bs.top_color = col
      bs.right_color = col
      bs.bottom_color = col
      bs.left_color = col
    }
    Horizontal => {
      bs.left_color = col
      bs.right_color = col
    }
    Vertical => {
      bs.top_color = col
      bs.bottom_color = col
    }
    Top => bs.top_color = col
    Right => bs.right_color = col
    Bottom => bs.bottom_color = col
    Left => bs.left_color = col
    Start => if rtl { bs.right_color = col } else { bs.left_color = col }
    End => if rtl { bs.left_color = col } else { bs.right_color = col }
  }
}

///|
fn apply_corner_radius(
  cr : CornerRadiiSpec,
  mask : CornerMask,
  r : Double,
) -> Unit {
  let v = r.max(0.0)
  match mask {
    All => {
      cr.tl = v
      cr.tr = v
      cr.br = v
      cr.bl = v
    }
    Top => {
      cr.tl = v
      cr.tr = v
    }
    Right => {
      cr.tr = v
      cr.br = v
    }
    Bottom => {
      cr.br = v
      cr.bl = v
    }
    Left => {
      cr.tl = v
      cr.bl = v
    }
    TopLeft => cr.tl = v
    TopRight => cr.tr = v
    BottomRight => cr.br = v
    BottomLeft => cr.bl = v
  }
}

///|
fn apply_one_decl(
  decl : TwDecl,
  ctx : TwContext,
  design : DesignSystemSpec,
  style : ResolvedStyle,
  props : ClassProps,
  parts : AccumParts,
  current : UInt32,
) -> Unit {
  match decl {
    DefaultFlexRow => ()
    SetDisplay(d) => style.display = Some(d)
    SetPosition(p) => style.position = Some(p)
    SetZIndex(z) => style.z_index = z
    SetOverflow(mode) => {
      style.overflow_x = Some(mode)
      style.overflow_y = Some(mode)
      style.overflow_hidden = mode.clips_content()
    }
    SetOverflowX(mode) => {
      style.overflow_x = Some(mode)
      let y_clips = match style.overflow_y {
        Some(ym) => ym.clips_content()
        None => false
      }
      style.overflow_hidden = mode.clips_content() || y_clips
    }
    SetOverflowY(mode) => {
      style.overflow_y = Some(mode)
      let x_clips = match style.overflow_x {
        Some(xm) => xm.clips_content()
        None => false
      }
      style.overflow_hidden = mode.clips_content() || x_clips
    }
    SetVisibilityHidden(h) => style.hidden = h
    SetFlexDir(d) => style.flex_direction = Some(d)
    SetFlexWrap(w) => style.flex_wrap = Some(w)
    SetFlexGrow(g) => style.flex_grow = Some(g)
    SetFlexShrink(s) => style.flex_shrink = Some(s)
    SetFlexBasis(b) => style.flex_basis = Some(b)
    SetAlignItems(a) => style.align_items = Some(a)
    SetAlignSelf(a) => style.align_self = Some(a)
    SetAlignContent(a) => style.align_content = Some(a)
    SetJustifyContent(j) => style.justify_content = Some(j)
    SetWidth(l) => style.width = Some(l)
    SetHeight(l) => style.height = Some(l)
    SetMinWidth(l) => style.min_width = Some(l)
    SetMaxWidth(l) => style.max_width = Some(l)
    SetMinHeight(l) => style.min_height = Some(l)
    SetMaxHeight(l) => style.max_height = Some(l)
    SetAspectRatio(r) => style.aspect_ratio = r
    SetGridCols(c) => style.grid_cols = c
    SetGridRows(r) => style.grid_rows = r
    SetColSpan(s) => style.col_span = s
    SetRowSpan(s) => style.row_span = s
    SetGridColStart(s) => style.grid_col_start = s
    SetGridRowStart(s) => style.grid_row_start = s
    SetGridColEnd(s) => style.grid_col_end = s
    SetGridRowEnd(s) => style.grid_row_end = s
    SetGridAutoFlow(f) => style.grid_auto_flow = Some(f)
    SetGridColTracks(ts) => {
      style.grid_col_tracks = Some(ts)
      style.grid_cols = None
    }
    SetGridRowTracks(ts) => {
      style.grid_row_tracks = Some(ts)
      style.grid_rows = None
    }
    SetMarginTop(l) => style.margin_top = Some(l)
    SetMarginRight(l) => style.margin_right = Some(l)
    SetMarginBottom(l) => style.margin_bottom = Some(l)
    SetMarginLeft(l) => style.margin_left = Some(l)
    SetMarginStart(l) => style.margin_start = Some(l)
    SetMarginEnd(l) => style.margin_end = Some(l)
    SetPaddingTop(l) => style.padding_top = Some(l)
    SetPaddingRight(l) => style.padding_right = Some(l)
    SetPaddingBottom(l) => style.padding_bottom = Some(l)
    SetPaddingLeft(l) => style.padding_left = Some(l)
    SetPaddingStart(l) => style.padding_start = Some(l)
    SetPaddingEnd(l) => style.padding_end = Some(l)
    SetRowGap(l) => style.row_gap = Some(l)
    SetColumnGap(l) => style.column_gap = Some(l)
    SetTop(l) => style.top = Some(l)
    SetRight(l) => style.right = Some(l)
    SetBottom(l) => style.bottom = Some(l)
    SetLeft(l) => style.left = Some(l)
    SetInsetStart(l) => style.inset_start = Some(l)
    SetInsetEnd(l) => style.inset_end = Some(l)
    SetBgColor(c) => style.background_color = RgbaColor::from_u32(c)
    SetBgCurrent(a) =>
      style.background_color = RgbaColor::from_u32(
        @tokens.rgba_u32_with_alpha(current, a),
      )
    SetBgTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x00000000U),
        a,
      )
      style.background_color = RgbaColor::from_u32(c)
    }
    SetTextColor(opt) =>
      style.text_color = match opt {
        Some(c) => Some(RgbaColor::from_u32(c))
        None => None
      }
    SetTextTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x000000FFU),
        a,
      )
      style.text_color = Some(RgbaColor::from_u32(c))
    }
    SetFontSize(fs) => style.font_size = Some(fs)
    SetDefaultLineHeightPoints(_) => ()
    SetLineHeightMult(m) => {
      style.line_height = Some(m)
      style.line_height_points = None
      style.line_height_em = None
    }
    SetLineHeightPoints(p) => {
      style.line_height = None
      style.line_height_points = Some(p)
      style.line_height_em = None
    }
    SetLineHeightEm(em) => {
      style.line_height = None
      style.line_height_points = None
      style.line_height_em = Some(em)
    }
    SetFontFamily(f) =>
      style.font_family = match f {
        Some(raw) => Some(@tokens.normalize_font_family_stack(raw))
        None => None
      }
    SetFontWeight(w) => style.font_weight = Some(w)
    SetItalic(b) => style.italic = Some(b)
    SetLetterSpacing(ls) => style.letter_spacing = Some(ls)
    SetTextAlign(a) => style.text_align = Some(a)
    SetTextDecoration(td) => style.text_decoration = Some(td)
    SetTextTransform(tt) => style.text_transform = Some(tt)
    SetTruncate(b) => style.truncate = b
    SetEllipsize(em) => style.ellipsize = Some(em)
    SetWhiteSpace(ws) => style.white_space = Some(ws)
    SetNumberOfLines(n) => style.number_of_lines = Some(n)
    SetOpacity(o) => style.opacity = o
    SetCornerRadius(mask, r) => {
      let cr = match parts.corners {
        Some(existing) => existing
        None => {
          let fresh = CornerRadiiSpec::zero(curve=design.tokens.corner_curve)
          parts.corners = Some(fresh)
          fresh
        }
      }
      apply_corner_radius(cr, mask, r)
    }
    SetCornerCurve(curve) => {
      let cr = match parts.corners {
        Some(existing) => existing
        None => {
          let fresh = CornerRadiiSpec::zero(curve~)
          parts.corners = Some(fresh)
          fresh
        }
      }
      cr.curve = curve
    }
    SetBorderWidth(side, w) => {
      let bs = match parts.borders {
        Some(existing) => existing
        None => {
          let fresh = {
            ..BorderSides::none(),
            top_color: current,
            right_color: current,
            bottom_color: current,
            left_color: current,
          }
          parts.borders = Some(fresh)
          fresh
        }
      }
      apply_border_width_side(bs, side, w, ctx.rtl)
    }
    SetBorderColor(side, c) => {
      let bs = match parts.borders {
        Some(existing) => existing
        None => {
          let fresh = BorderSides::none()
          parts.borders = Some(fresh)
          fresh
        }
      }
      apply_border_color_side(bs, side, c, ctx.rtl)
    }
    SetBorderCurrent(side, a) => {
      let bs = match parts.borders {
        Some(existing) => existing
        None => {
          let fresh = BorderSides::none()
          parts.borders = Some(fresh)
          fresh
        }
      }
      apply_border_color_side(
        bs,
        side,
        @tokens.rgba_u32_with_alpha(current, a),
        ctx.rtl,
      )
    }
    SetBorderTheme(side, name, a) => {
      let bs = match parts.borders {
        Some(existing) => existing
        None => {
          let fresh = BorderSides::none()
          parts.borders = Some(fresh)
          fresh
        }
      }
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x000000FFU),
        a,
      )
      apply_border_color_side(bs, side, c, ctx.rtl)
    }
    SetBorderStyle(st) => {
      let bs = match parts.borders {
        Some(existing) => existing
        None => {
          let fresh = {
            ..BorderSides::none(),
            top_color: current,
            right_color: current,
            bottom_color: current,
            left_color: current,
          }
          parts.borders = Some(fresh)
          fresh
        }
      }
      bs.style = st
    }
    SetOutlineWidth(w) => style.outline_width = w
    SetOutlineOffset(o) => style.outline_offset = o
    SetOutlineColor(c) => style.outline_color = RgbaColor::from_u32(c)
    SetOutlineCurrent(a) =>
      style.outline_color = RgbaColor::from_u32(
        @tokens.rgba_u32_with_alpha(current, a),
      )
    SetOutlineStyle(st) =>
      style.outline = Some({
        width: style.outline_width,
        offset: style.outline_offset,
        color: style.outline_color.to_u32(),
        style: st,
      })
    SetShadow(layers) => parts.shadows = Some(layers.copy())
    SetShadowColor(c) => parts.shadow_color = Some(c)
    SetRingWidth(w) => parts.ring_width = Some(w)
    SetRingInset(b) => parts.ring_inset = b
    SetRingColor(c) => parts.ring_color = Some(c)
    SetRingCurrent(a) =>
      parts.ring_color = Some(@tokens.rgba_u32_with_alpha(current, a))
    SetRingTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x2563EBFFU),
        a,
      )
      parts.ring_color = Some(c)
    }
    SetRingOffset(w) => parts.ring_offset = Some(w)
    SetRingOffsetColor(c) => parts.ring_offset_color = Some(c)
    SetGradientKind(opt) =>
      match opt {
        Some(k) => {
          parts.gradient_kind = Some(k)
          parts.gradient_cleared = false
        }
        None => {
          parts.gradient_kind = None
          parts.gradient_cleared = true
        }
      }
    SetGradientFrom(c, pos) => parts.from_color = Some((c, pos.unwrap_or(0.0)))
    SetGradientVia(c, pos) => parts.via_color = Some((c, pos.unwrap_or(0.5)))
    SetGradientTo(c, pos) => parts.to_color = Some((c, pos.unwrap_or(1.0)))
    SetBackdropBlur(r) => {
      style.backdrop_blur = Some(r)
      ensure_backdrop_filter(parts).blur_px = if r > 0.0 {
        Some(r)
      } else {
        None
      }
    }
    SetBlur(r) => {
      props.blur_radius = Some(r)
      ensure_filter(parts).blur_px = if r > 0.0 { Some(r) } else { None }
    }
    SetFilterBrightness(v) => ensure_filter(parts).brightness = Some(v)
    SetFilterContrast(v) => ensure_filter(parts).contrast = Some(v)
    SetFilterGrayscale(v) => ensure_filter(parts).grayscale = Some(v)
    SetFilterSaturate(v) => ensure_filter(parts).saturate = Some(v)
    SetFilterSepia(v) => ensure_filter(parts).sepia = Some(v)
    SetFilterHueRotate(v) => ensure_filter(parts).hue_rotate_deg = Some(v)
    SetFilterInvert(v) => ensure_filter(parts).invert = Some(v)
    SetCursor(c) => style.cursor = Some(c)
    SetPointerEvents(pe) => style.pointer_events = Some(pe)
    SetUserSelect(us) => {
      props.user_select = us
      style.user_select = us
    }
    SetTransformOp(op) => {
      parts.transforms_cleared = false
      parts.transforms.push(op)
    }
    SetTransformOrigin(orig) => style.transform_origin = Some(orig)
    SetTransformNone => {
      parts.transforms.clear()
      parts.transforms_cleared = true
    }
    SetTransition(dur, del, spring) =>
      style.transition = if dur > 0.0 || del > 0.0 {
        Some(TransitionSpec::new(duration_ms=dur, delay_ms=del, spring~))
      } else {
        None
      }
    SetSpaceX(l) => props.space_x = Some(l)
    SetSpaceY(l) => props.space_y = Some(l)
    SetSpaceReverse(rx, ry) => {
      if rx {
        props.space_reverse_x = true
      }
      if ry {
        props.space_reverse_y = true
      }
    }
    SetDivideX(w) => props.divide_x = Some(w)
    SetDivideY(w) => props.divide_y = Some(w)
    SetDivideColor(c) => props.divide_color = Some(c)
    SetContainer(cname) => {
      style.is_container = true
      if cname.length() > 0 {
        style.container_name = Some(cname)
      }
    }
  }
}

///|
/// Apply all matching rules in `self` onto `style` and `props` using `ctx` and `design`.
pub fn CompiledClassList::apply_with_props(
  self : CompiledClassList,
  ctx : TwContext,
  design : DesignSystemSpec,
  style : ResolvedStyle,
  props : ClassProps,
) -> Unit {
  let mut current = ctx.current_color
  // Pass 0: resolve effective text color for `currentColor` references
  for rule in self.rules {
    if !rule.cond.matches(ctx) {
      continue
    }
    for decl in rule.decls {
      match decl {
        SetTextColor(Some(c)) => current = c
        SetTextTheme(name, a) =>
          match design.resolve_color(name, dark=ctx.dark) {
            Some(c) => current = @tokens.rgba_u32_with_alpha(c, a)
            None => ()
          }
        _ => ()
      }
    }
  }
  // Pass 1: low-rank defaults (`flex` -> Row, `text-*` -> paired line-height)
  for rule in self.rules {
    if !rule.cond.matches(ctx) {
      continue
    }
    for decl in rule.decls {
      match decl {
        DefaultFlexRow => style.flex_direction = Some(FlexDirection::Row)
        SetDefaultLineHeightPoints(lh) => {
          style.line_height = None
          style.line_height_points = Some(lh)
          style.line_height_em = None
        }
        _ => ()
      }
    }
  }
  // Pass 2: ordered cascade rules
  let parts = AccumParts::empty()
  for rule in self.rules {
    if !rule.cond.matches(ctx) {
      continue
    }
    for decl in rule.decls {
      apply_one_decl(decl, ctx, design, style, props, parts, current)
    }
  }
  // Finalize accumulated parts onto `style`
  match parts.corners {
    Some(cr) => {
      style.corner_radii = Some(cr)
      style.border_radius = cr.tl.max(cr.tr).max(cr.br).max(cr.bl)
    }
    None => ()
  }
  match parts.borders {
    Some(bs) => {
      style.border_sides = Some(bs)
      style.border_width = bs.top_width
        .max(bs.right_width)
        .max(bs.bottom_width)
        .max(bs.left_width)
      style.border_color = RgbaColor::from_u32(bs.top_color)
    }
    None => ()
  }
  if parts.shadows is Some(_) || parts.ring_width is Some(_) {
    let layers : Array[BoxShadowSpec] = []
    let ring_w = parts.ring_width.unwrap_or(0.0)
    let ring_off = parts.ring_offset.unwrap_or(0.0)
    if ring_w > 0.0 {
      if ring_off > 0.0 {
        layers.push(
          BoxShadowSpec::new(
            spread=ring_off,
            color=parts.ring_offset_color.unwrap_or(0xFFFFFFFFU),
            inset=parts.ring_inset,
          ),
        )
      }
      layers.push(
        BoxShadowSpec::new(
          spread=ring_w + ring_off,
          color=parts.ring_color.unwrap_or(current),
          inset=parts.ring_inset,
        ),
      )
    }
    match parts.shadows {
      Some(sh) =>
        for l in sh {
          let col = match parts.shadow_color {
            Some(sc) => sc
            None => l.color
          }
          layers.push({ ..l, color: col, })
        }
      None => ()
    }
    style.box_shadows = layers
    style.box_shadow = Some(@tokens.box_shadows_to_css(layers))
  }
  if parts.gradient_cleared {
    style.gradient = None
    style.background_image = None
  } else {
    match parts.gradient_kind {
      Some(kind) => {
        let stops : Array[GradientStop] = []
        match parts.from_color {
          Some((c, p)) => stops.push(GradientStop::new(c, p))
          None => stops.push(GradientStop::new(0x00000000U, 0.0))
        }
        match parts.via_color {
          Some((c, p)) => stops.push(GradientStop::new(c, p))
          None => ()
        }
        match parts.to_color {
          Some((c, p)) => stops.push(GradientStop::new(c, p))
          None => stops.push(GradientStop::new(0x00000000U, 1.0))
        }
        let g : GradientSpec = { kind, stops, }
        style.gradient = Some(g)
        style.background_image = Some(g.to_css())
      }
      None => ()
    }
  }
  match parts.filter {
    Some(f) if !f.is_empty() => {
      style.filter = Some(f)
      style.filter_css = Some(f.to_css())
    }
    _ => ()
  }
  match parts.backdrop_filter {
    Some(bf) if !bf.is_empty() => {
      style.backdrop_filter = Some(bf)
      style.backdrop_filter_css = Some(bf.to_css())
    }
    _ => ()
  }
  if parts.transforms_cleared {
    style.transforms = []
  } else if parts.transforms.length() > 0 {
    style.transforms = parts.transforms
  }
  if style.outline_width > 0.0 && style.outline is None {
    style.outline = Some({
      width: style.outline_width,
      offset: style.outline_offset,
      color: style.outline_color.to_u32(),
      style: BorderLineStyle::Solid,
    })
  }
  if style.font_family is None {
    match design.tokens.fonts.get("sans") {
      Some(def_font) => {
        let norm = @tokens.normalize_font_family_stack(def_font)
        if norm != "" && norm != "sans" {
          style.font_family = Some(norm)
        }
      }
      None => ()
    }
  }
  match props.space_x {
    Some(l) if !(l is Auto) =>
      if style.column_gap is None {
        style.column_gap = Some(l)
      }
    _ => ()
  }
  match props.space_y {
    Some(l) if !(l is Auto) =>
      if style.row_gap is None {
        style.row_gap = Some(l)
      }
    _ => ()
  }
}

///|
/// Apply all matching rules in `self` onto `style` for `ctx` and `design`.
pub fn CompiledClassList::apply(
  self : CompiledClassList,
  ctx : TwContext,
  style : ResolvedStyle,
  design~ : DesignSystemSpec = default_design_system(),
) -> Unit {
  self.apply_with_props(ctx, design, style, ClassProps::default())
}

///|
/// Resolve all matching rules in `self` into a fresh `ResolvedStyle` for `ctx` and `design`.
pub fn CompiledClassList::resolve(
  self : CompiledClassList,
  ctx : TwContext,
  design~ : DesignSystemSpec = default_design_system(),
) -> ResolvedStyle {
  let style = ResolvedStyle::default()
  self.apply(ctx, style, design~)
  style
}
