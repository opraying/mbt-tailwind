/// - **Overlay**: builder-values — Consumer-neutral `ResolvedStyle` container covering layout, typography, colors, borders, shadows, filters, transforms, and interactivity.

///|
/// Consumer-neutral resolved style produced by evaluating a `CompiledClassList` against a `TwContext`.
#derive(Eq, Debug)
pub(all) struct ResolvedStyle {
  // Layout & Positioning
  mut display : Display?
  mut position : Position?
  mut z_index : Int32
  mut width : CssLength?
  mut height : CssLength?
  mut min_width : CssLength?
  mut max_width : CssLength?
  mut min_height : CssLength?
  mut max_height : CssLength?
  mut aspect_ratio : Double?
  mut margin_top : CssLength?
  mut margin_right : CssLength?
  mut margin_bottom : CssLength?
  mut margin_left : CssLength?
  mut margin_start : CssLength?
  mut margin_end : CssLength?
  mut padding_top : CssLength?
  mut padding_right : CssLength?
  mut padding_bottom : CssLength?
  mut padding_left : CssLength?
  mut padding_start : CssLength?
  mut padding_end : CssLength?
  mut row_gap : CssLength?
  mut column_gap : CssLength?
  mut top : CssLength?
  mut right : CssLength?
  mut bottom : CssLength?
  mut left : CssLength?
  mut inset_start : CssLength?
  mut inset_end : CssLength?
  // Flex & Grid
  mut flex_direction : FlexDirection?
  mut flex_wrap : FlexWrap?
  mut flex_grow : Double?
  mut flex_shrink : Double?
  mut flex_basis : CssLength?
  mut align_items : AlignItems?
  mut align_self : AlignSelf?
  mut align_content : AlignContent?
  mut justify_content : JustifyContent?
  mut grid_cols : Int32?
  mut grid_rows : Int32?
  mut col_span : Int32?
  mut row_span : Int32?
  mut grid_col_start : Int32?
  mut grid_row_start : Int32?
  mut grid_col_end : Int32?
  mut grid_row_end : Int32?
  mut grid_auto_flow : GridAutoFlowSpec?
  mut grid_col_tracks : Array[GridTrackSpec]?
  mut grid_row_tracks : Array[GridTrackSpec]?
  // Typography
  mut text_color : RgbaColor?
  mut font_size : Double?
  mut font_weight : Int32?
  mut font_family : String?
  mut italic : Bool?
  mut line_height : Double?
  mut line_height_points : Double?
  mut line_height_em : Double?
  mut letter_spacing : Double?
  mut text_align : TextAlign?
  mut text_decoration : TextDecoration?
  mut text_transform : TextTransform?
  mut truncate : Bool
  mut ellipsize : EllipsizeMode?
  mut white_space : WhiteSpace?
  mut number_of_lines : Int32?
  // Background & Gradients
  mut background_color : RgbaColor
  mut gradient : GradientSpec?
  mut background_image : String?
  // Borders, Radii, Outlines
  mut border_sides : BorderSides?
  mut border_width : Double
  mut border_color : RgbaColor
  mut corner_radii : CornerRadiiSpec?
  mut border_radius : Double
  mut outline : OutlineSpec?
  mut outline_width : Double
  mut outline_offset : Double
  mut outline_color : RgbaColor
  // Shadows, Filters, Opacity
  mut box_shadows : Array[BoxShadowSpec]
  mut box_shadow : String?
  mut filter : FilterSpec?
  mut filter_css : String?
  mut backdrop_filter : FilterSpec?
  mut backdrop_filter_css : String?
  mut backdrop_blur : Double?
  mut opacity : Double
  // Transforms & Transitions
  mut transforms : Array[TransformOp]
  mut transform_origin : String?
  mut transition : TransitionSpec?
  // Overflow & Interactivity & Container
  mut overflow_x : OverflowMode?
  mut overflow_y : OverflowMode?
  mut overflow_hidden : Bool
  mut hidden : Bool
  mut cursor : CursorStyleSpec?
  mut pointer_events : PointerEvents?
  mut user_select : Bool?
  mut is_container : Bool
  mut container_name : String?
}

///|
/// Construct a default unstyled `ResolvedStyle`.
pub fn ResolvedStyle::default() -> ResolvedStyle {
  {
    display: None,
    position: None,
    z_index: 0,
    width: None,
    height: None,
    min_width: None,
    max_width: None,
    min_height: None,
    max_height: None,
    aspect_ratio: None,
    margin_top: None,
    margin_right: None,
    margin_bottom: None,
    margin_left: None,
    margin_start: None,
    margin_end: None,
    padding_top: None,
    padding_right: None,
    padding_bottom: None,
    padding_left: None,
    padding_start: None,
    padding_end: None,
    row_gap: None,
    column_gap: None,
    top: None,
    right: None,
    bottom: None,
    left: None,
    inset_start: None,
    inset_end: None,
    flex_direction: None,
    flex_wrap: None,
    flex_grow: None,
    flex_shrink: None,
    flex_basis: None,
    align_items: None,
    align_self: None,
    align_content: None,
    justify_content: None,
    grid_cols: None,
    grid_rows: None,
    col_span: None,
    row_span: None,
    grid_col_start: None,
    grid_row_start: None,
    grid_col_end: None,
    grid_row_end: None,
    grid_auto_flow: None,
    grid_col_tracks: None,
    grid_row_tracks: None,
    text_color: None,
    font_size: None,
    font_weight: None,
    font_family: None,
    italic: None,
    line_height: None,
    line_height_points: None,
    line_height_em: None,
    letter_spacing: None,
    text_align: None,
    text_decoration: None,
    text_transform: None,
    truncate: false,
    ellipsize: None,
    white_space: None,
    number_of_lines: None,
    background_color: RgbaColor::transparent(),
    gradient: None,
    background_image: None,
    border_sides: None,
    border_width: 0.0,
    border_color: RgbaColor::black(),
    corner_radii: None,
    border_radius: 0.0,
    outline: None,
    outline_width: 0.0,
    outline_offset: 0.0,
    outline_color: RgbaColor::black(),
    box_shadows: [],
    box_shadow: None,
    filter: None,
    filter_css: None,
    backdrop_filter: None,
    backdrop_filter_css: None,
    backdrop_blur: None,
    opacity: 1.0,
    transforms: [],
    transform_origin: None,
    transition: None,
    overflow_x: None,
    overflow_y: None,
    overflow_hidden: false,
    hidden: false,
    cursor: None,
    pointer_events: None,
    user_select: None,
    is_container: false,
    container_name: None,
  }
}

///|
/// Return the resolved line-height in pixels using `font_size` (or `16.0` when unset)
/// for multiplier and `em` line-heights.
pub fn ResolvedStyle::resolved_line_height_points(
  self : ResolvedStyle,
  fallback_font_size~ : Double = 16.0,
) -> Double? {
  let size = match self.font_size {
    Some(s) if s > 0.0 => s
    _ => if fallback_font_size > 0.0 { fallback_font_size } else { 16.0 }
  }
  match self.line_height_points {
    Some(p) => Some(p)
    None =>
      match self.line_height_em {
        Some(em) => Some(em * size)
        None =>
          match self.line_height {
            Some(m) => Some(m * size)
            None => None
          }
      }
  }
}
