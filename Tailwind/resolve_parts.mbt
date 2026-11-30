/// - **Overlay**: builder-values — `CompiledClassList::apply_with_props`, `apply`, and `resolve` cascade evaluator.

///|
priv struct AccumParts {
  mut borders : BorderSides?
  mut corners : CornerRadiiSpec?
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
