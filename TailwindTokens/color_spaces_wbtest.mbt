///|
test "named_css_colors table is strictly UTF-16 lexicographically sorted" {
  for i in 1..<named_css_colors.length() {
    let prev = named_css_colors[i - 1].0
    let cur = named_css_colors[i].0
    if str_cmp_lex(prev, cur) >= 0 {
      fail("named_css_colors out of order at \{i}: '\{prev}' >= '\{cur}'")
    }
  }
}

///|
test "parse_color_fn_parts edge cases and CSS Color 4 parsers" {
  assert_eq(
    parse_color_fn_parts("oklch(0.5 0.2 120)", "oklch("),
    Some(("0.5", "0.2", "120", 255)),
  )
  assert_eq(
    parse_color_fn_parts("oklch(0.5 0.2 120 / 50%)", "oklch("),
    Some(("0.5", "0.2", "120", 128)),
  )
  assert_eq(parse_color_fn_parts("oklch(0.5 0.2 120 / bad)", "oklch("), None)
  assert_eq(parse_color_fn_parts("oklch(0.5 0.2 120", "oklch("), None)
  assert_eq(parse_color_fn_parts("OKLCH(0.5 0.2 120)", "oklch("), None)
  assert_eq(parse_color_fn_parts("oklch(0.5 0.2)", "oklch("), None)
  assert_eq(parse_color_fn_parts("oklch(0.5 0.2 120 0.5 1)", "oklch("), None)
  assert_true(parse_oklch_fn("oklch(62.8% 0.258 29.23)") is Some(_))
  assert_true(parse_oklab_fn("oklab(0.6 -0.1 0.1 / 0.5)") is Some(_))
  assert_true(parse_lab_fn("lab(50% 40 30)") is Some(_))
  assert_true(parse_lch_fn("lch(50% 40 120deg / 50%)") is Some(_))
  assert_true(parse_hwb_fn("hwb(120 10% 20% / 0.8)") is Some(_))
  assert_eq(parse_hwb_fn("hwb(120 60% 60%)"), Some(0x808080FFU))
}

///|
test "cache_key is independent of Map insertion order" {
  let m1 : Map[String, UInt32] = Map([])
  m1["alpha"] = 0x112233FFU
  m1["beta"] = 0x445566FFU
  m1["gamma"] = 0x778899FFU
  let m2 : Map[String, UInt32] = Map([])
  m2["gamma"] = 0x778899FFU
  m2["alpha"] = 0x112233FFU
  m2["beta"] = 0x445566FFU
  let d1 = default_design_system().extend_spec(name="ord", tokens_patch={
    ..DesignTokensPatch::empty(),
    light: Some(m1),
  })
  let d2 = default_design_system().extend_spec(name="ord", tokens_patch={
    ..DesignTokensPatch::empty(),
    light: Some(m2),
  })
  assert_eq(d1.cache_key(), d2.cache_key())
  let m3 : Map[String, UInt32] = Map([])
  m3["alpha"] = 0x112233FFU
  m3["beta"] = 0x445566FEU
  m3["gamma"] = 0x778899FFU
  let d3 = default_design_system().extend_spec(name="ord", tokens_patch={
    ..DesignTokensPatch::empty(),
    light: Some(m3),
  })
  assert_not_eq(d1.cache_key(), d3.cache_key())
}
