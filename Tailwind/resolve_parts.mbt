/// - **Overlay**: builder-values — `CompiledClassList::apply_with_props`, `apply`, and `resolve` cascade evaluator.

///|
priv struct AccumParts {
  mut borders : BorderSides?
  mut corners : CornerRadiiSpec?
  mut outline_touched : Bool
  mut outline_width : Double?
  mut outline_offset : Double?
  mut outline_color : UInt32?
  mut outline_style : BorderLineStyle?
  mut shadows : Array[BoxShadowSpec]?
  mut shadow_color : UInt32?
  mut inset_shadows : Array[BoxShadowSpec]?
  mut inset_shadow_color : UInt32?
  mut ring_width : Double?
  mut ring_inset : Bool
  mut ring_color : UInt32?
  mut ring_offset : Double?
  mut ring_offset_color : UInt32?
  mut inset_ring_width : Double?
  mut inset_ring_color : UInt32?
  mut gradient_kind : GradientKindSpec?
  mut gradient_override : GradientSpec?
  mut gradient_cleared : Bool
  mut from_color : UInt32?
  mut from_pos : Double?
  mut via_color : UInt32?
  mut via_pos : Double?
  mut to_color : UInt32?
  mut to_pos : Double?
  mut filter : FilterSpec?
  mut backdrop_filter : FilterSpec?
  transforms : Array[TransformOp]
  mut transforms_cleared : Bool
  mut trans_dur : Double?
  mut trans_del : Double?
  mut trans_spring : (Double, Double, Double)?
  mut trans_cleared : Bool
}

///|
fn AccumParts::empty() -> AccumParts {
  {
    borders: None,
    corners: None,
    outline_touched: false,
    outline_width: None,
    outline_offset: None,
    outline_color: None,
    outline_style: None,
    shadows: None,
    shadow_color: None,
    inset_shadows: None,
    inset_shadow_color: None,
    ring_width: None,
    ring_inset: false,
    ring_color: None,
    ring_offset: None,
    ring_offset_color: None,
    inset_ring_width: None,
    inset_ring_color: None,
    gradient_kind: None,
    gradient_override: None,
    gradient_cleared: false,
    from_color: None,
    from_pos: None,
    via_color: None,
    via_pos: None,
    to_color: None,
    to_pos: None,
    filter: None,
    backdrop_filter: None,
    transforms: [],
    transforms_cleared: false,
    trans_dur: None,
    trans_del: None,
    trans_spring: None,
    trans_cleared: false,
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
  rtl : Bool,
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
    Start =>
      if rtl {
        cr.tr = v
        cr.br = v
      } else {
        cr.tl = v
        cr.bl = v
      }
    End =>
      if rtl {
        cr.tl = v
        cr.bl = v
      } else {
        cr.tr = v
        cr.br = v
      }
    StartStart => if rtl { cr.tr = v } else { cr.tl = v }
    StartEnd => if rtl { cr.tl = v } else { cr.tr = v }
    EndStart => if rtl { cr.br = v } else { cr.bl = v }
    EndEnd => if rtl { cr.bl = v } else { cr.br = v }
  }
}

///|
fn apply_parts_decl(
  decl : TwDecl,
  ctx : TwContext,
  design : DesignSystemSpec,
  style : ResolvedStyle,
  props : ClassProps,
  parts : AccumParts,
  current : UInt32,
) -> Unit {
  match decl {
    SetCornerRadius(mask, r) => {
      let cr = match parts.corners {
        Some(existing) => existing
        None => {
          let fresh = CornerRadiiSpec::zero(curve=design.tokens.corner_curve)
          parts.corners = Some(fresh)
          fresh
        }
      }
      apply_corner_radius(cr, mask, r, ctx.rtl)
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
    SetOutlineWidth(w) => {
      parts.outline_touched = true
      parts.outline_width = Some(w)
      if w <= 0.0 {
        parts.outline_style = Some(BorderLineStyle::None)
      } else if parts.outline_style == Some(BorderLineStyle::None) {
        parts.outline_style = Some(BorderLineStyle::Solid)
      }
    }
    SetOutlineOffset(o) => {
      parts.outline_touched = true
      parts.outline_offset = Some(o)
    }
    SetOutlineColor(c) => {
      parts.outline_touched = true
      parts.outline_color = Some(c)
    }
    SetOutlineCurrent(a) => {
      parts.outline_touched = true
      parts.outline_color = Some(@tokens.rgba_u32_with_alpha(current, a))
    }
    SetOutlineTheme(name, a) => {
      parts.outline_touched = true
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x000000FFU),
        a,
      )
      parts.outline_color = Some(c)
    }
    SetOutlineStyle(st) => {
      parts.outline_touched = true
      parts.outline_style = Some(st)
      if st == BorderLineStyle::None {
        parts.outline_width = Some(0.0)
      }
    }
    SetShadow(layers) => parts.shadows = Some(layers.copy())
    SetShadowColor(c) => parts.shadow_color = Some(c)
    SetInsetShadow(layers) => parts.inset_shadows = Some(layers.copy())
    SetInsetShadowColor(c) => parts.inset_shadow_color = Some(c)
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
    SetInsetRingWidth(w) => parts.inset_ring_width = Some(w)
    SetInsetRingColor(c) => parts.inset_ring_color = Some(c)
    SetInsetRingCurrent(a) =>
      parts.inset_ring_color = Some(@tokens.rgba_u32_with_alpha(current, a))
    SetInsetRingTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x2563EBFFU),
        a,
      )
      parts.inset_ring_color = Some(c)
    }
    SetGradientKind(opt) =>
      match opt {
        Some(k) => {
          parts.gradient_kind = Some(k)
          parts.gradient_override = None
          parts.gradient_cleared = false
        }
        None => {
          parts.gradient_kind = None
          parts.gradient_override = None
          parts.gradient_cleared = true
        }
      }
    SetGradientSpec(g) => {
      parts.gradient_override = Some(g)
      parts.gradient_cleared = false
    }
    SetGradientCss(raw, _) =>
      match
        @tokens.parse_css_gradient_spec(
          raw,
          design~,
          dark=ctx.dark,
          current_color=current,
        ) {
        Some(g) => {
          parts.gradient_override = Some(g)
          parts.gradient_cleared = false
        }
        None => ()
      }
    SetGradientFrom(c, pos) => {
      parts.from_color = Some(c)
      match pos {
        Some(p) => parts.from_pos = Some(p)
        None => ()
      }
    }
    SetGradientFromTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x000000FFU),
        a,
      )
      parts.from_color = Some(c)
    }
    SetGradientFromCurrent(a) =>
      parts.from_color = Some(@tokens.rgba_u32_with_alpha(current, a))
    SetGradientVia(c, pos) => {
      parts.via_color = Some(c)
      match pos {
        Some(p) => parts.via_pos = Some(p)
        None => ()
      }
    }
    SetGradientViaTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x000000FFU),
        a,
      )
      parts.via_color = Some(c)
    }
    SetGradientViaCurrent(a) =>
      parts.via_color = Some(@tokens.rgba_u32_with_alpha(current, a))
    SetGradientTo(c, pos) => {
      parts.to_color = Some(c)
      match pos {
        Some(p) => parts.to_pos = Some(p)
        None => ()
      }
    }
    SetGradientToTheme(name, a) => {
      let c = @tokens.rgba_u32_with_alpha(
        design.resolve_color(name, dark=ctx.dark).unwrap_or(0x000000FFU),
        a,
      )
      parts.to_color = Some(c)
    }
    SetGradientToCurrent(a) =>
      parts.to_color = Some(@tokens.rgba_u32_with_alpha(current, a))
    SetGradientFromPos(p) => parts.from_pos = Some(p)
    SetGradientViaPos(p) => parts.via_pos = Some(p)
    SetGradientToPos(p) => parts.to_pos = Some(p)
    SetDropShadow(ds) =>
      ensure_filter(parts).drop_shadow = if ds == "none" {
        None
      } else {
        Some(ds)
      }
    SetBackdropBlur(r) => {
      style.backdrop_blur = Some(r)
      ensure_backdrop_filter(parts).blur_px = if r > 0.0 {
        Some(r)
      } else {
        None
      }
    }
    SetBackdropBrightness(v) =>
      ensure_backdrop_filter(parts).brightness = Some(v)
    SetBackdropContrast(v) => ensure_backdrop_filter(parts).contrast = Some(v)
    SetBackdropGrayscale(v) => ensure_backdrop_filter(parts).grayscale = Some(v)
    SetBackdropHueRotate(v) =>
      ensure_backdrop_filter(parts).hue_rotate_deg = Some(v)
    SetBackdropInvert(v) => ensure_backdrop_filter(parts).invert = Some(v)
    SetBackdropOpacity(v) => ensure_backdrop_filter(parts).opacity = Some(v)
    SetBackdropSaturate(v) => ensure_backdrop_filter(parts).saturate = Some(v)
    SetBackdropSepia(v) => ensure_backdrop_filter(parts).sepia = Some(v)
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
    SetTransformOp(op) => {
      parts.transforms_cleared = false
      parts.transforms.push(op)
    }
    SetTransformNone => {
      parts.transforms.clear()
      parts.transforms_cleared = true
    }
    SetTransition(dur, del, spring) =>
      if dur == 0.0 && del == 0.0 && spring is None {
        parts.trans_cleared = true
        parts.trans_dur = None
        parts.trans_del = None
        parts.trans_spring = None
      } else {
        parts.trans_cleared = false
        parts.trans_dur = Some(dur)
        if del > 0.0 {
          parts.trans_del = Some(del)
        }
        if spring is Some(_) {
          parts.trans_spring = spring
        }
      }
    SetTransitionDuration(dur) => {
      parts.trans_cleared = false
      parts.trans_dur = Some(dur)
    }
    SetTransitionDelay(del) => {
      parts.trans_cleared = false
      parts.trans_del = Some(del)
    }
    _ => ()
  }
}
