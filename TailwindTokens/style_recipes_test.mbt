///|
test "BoxShadowSpec token paints with a color variable and survives JSON" {
  let layer = @TailwindTokens.BoxShadowSpec::new(
    dy=4.0,
    color=0x11223344U,
    token="primary-edge; }",
  )
  assert_eq(layer.token, "primary-edge")
  assert_eq(layer.to_css(), "0px 4px 0px 0px var(--color-primary-edge)")
  let spec = @TailwindTokens.joyful_tactile_design_system()
  let back = @TailwindTokens.DesignSystemSpec::from_json_str(
    spec.to_json().stringify(),
  ).unwrap()
  assert_eq(
    back.tokens.shadows.get("control"),
    spec.tokens.shadows.get("control"),
  )
  assert_eq(back.tokens.vars, spec.tokens.vars)
  assert_eq(back.tokens.numbers.get("press-y"), Some(4.0))
  let control = spec.tokens.shadows.get("control").unwrap()
  let light = spec.resolve_shadow_layers(control)
  let dark = spec.resolve_shadow_layers(control, dark=true)
  assert_eq(light[0].token, "")
  assert_eq(Some(light[0].color), spec.resolve_color("edge"))
  assert_eq(Some(dark[0].color), spec.resolve_color("edge", dark=true))
  assert_true(light[0].color != dark[0].color)
}

///|
test "ThemeShape surface styles generate hard-edge shadows and press offsets" {
  let tactile = @TailwindTokens.ThemeShape::new(surface=Tactile, depth=4.0)
  let ts = tactile.shadows()
  assert_eq(
    ts.get("control"),
    Some([
      @TailwindTokens.BoxShadowSpec::new(
        dy=4.0,
        color=0x1B1B1F66U,
        token="edge",
      ),
    ]),
  )
  assert_eq(ts.get("control-hover").unwrap()[0].dy, 6.0)
  assert_eq(ts.get("control-pressed"), Some([]))
  assert_eq(tactile.press_numbers().get("press-y"), Some(4.0))
  assert_eq(tactile.press_numbers().get("lift-y"), Some(-2.0))
  let pixel = @TailwindTokens.ThemeShape::new(surface=Pixel, depth=3.0)
  let card = pixel.shadows().get("card").unwrap()
  assert_eq(card.length(), 2)
  for l in card {
    assert_eq(l.blur, 0.0)
    assert_eq(l.dx, l.dy)
  }
  assert_eq(card[0].token, "edge")
  assert_eq(card[1].token, "edge-accent")
  assert_eq(pixel.press_numbers().get("press-x"), Some(3.0))
  assert_eq(pixel.style_vars().get("label-case"), Some("uppercase"))
  // Soft keeps the blurred ladder and adds the hover / pressed role tokens.
  let soft = @TailwindTokens.ThemeShape::new().shadows()
  assert_true(soft.get("card").unwrap()[0].blur > 0.0)
  assert_true(soft.contains("control-hover") && soft.contains("card-hover"))
  assert_eq(@TailwindTokens.SurfaceStyle::parse(" Pixel "), Pixel)
  assert_eq(@TailwindTokens.SurfaceTexture::parse("crt").name(), "scanlines")
}

///|
test "style vars are sanitized and exported to CSS, JSON, and MoonBit source" {
  let spec = @TailwindTokens.vaporwave_pixel_design_system()
  assert_eq(spec.name, "vaporwave-pixel")
  assert_eq(spec.resolve_var("--label-case"), Some("uppercase"))
  let css = spec.to_css_variables_stylesheet()
  assert_true(css.contains("--texture-image: repeating-linear-gradient("))
  assert_true(css.contains("--press-x: 3px;"))
  assert_true(css.contains("var(--color-edge-accent)"))
  let v4 = spec.to_tailwind_v4_theme_css()
  assert_true(v4.contains("--ease-stage: steps(6, end);"))
  assert_true(v4.contains("--duration-curtain: 300ms;"))
  let src = spec.to_moonbit_source()
  assert_true(src.contains("token=\"edge-accent\""))
  assert_true(src.contains("vars: Some(vars)"))
  let hostile = spec.extend_spec(tokens_patch={
    ..@TailwindTokens.DesignTokensPatch::empty(),
    vars: Some(Map([("x; } body { color", "red; } html { display: none }")])),
  })
  let out = StringBuilder()
  hostile.write_vars_css(out)
  let text = out.to_string()
  assert_true(text.contains("--xbodycolor: red  html  display: none;"))
  assert_true(!text.contains("}") && !text.contains("{"))
}

///|
test "built-in style recipes are readable in both appearances" {
  let recipes = @TailwindTokens.style_recipes()
  assert_eq(recipes.map(fn(r) { r.id }), ["joyful-tactile", "vaporwave-pixel"])
  for r in recipes {
    for seed in [r.light_seed, r.dark_seed] {
      let scheme = @TailwindTokens.apply_contrast_target(
        @ColorsDesign.generate_surface_scheme(seed),
        r.target,
      )
      for e in @TailwindTokens.audit_for_target(scheme, r.target) {
        if !e.passed {
          fail("\{r.id} dark=\{seed.is_dark}: \{e.pair} misses the target")
        }
      }
      // Every solid fill keeps WCAG AA with its on-color.
      for
        pair in [
          (scheme.accent, scheme.on_accent),
          (scheme.success, scheme.on_success),
          (scheme.warning, scheme.on_warning),
          (scheme.danger, scheme.on_danger),
          (scheme.info, scheme.on_info),
        ] {
        assert_true(
          @ColorsDesign.wcag_contrast(pair.1.to_rgba(), pair.0.to_rgba()) >= 4.5,
        )
      }
    }
    let spec = r.design_system()
    for k in ["edge", "edge-accent", "primary-edge", "secondary-edge"] {
      assert_true(spec.resolve_color(k) is Some(_))
      assert_true(spec.resolve_color(k, dark=true) is Some(_))
    }
    assert_eq(spec.tokens.durations.get("curtain"), r.durations.get("curtain"))
    // The app-shell variant carries the same shape, press, and edge tokens.
    let shell = r.semantic_design_system()
    assert_eq(shell.tokens.shadows.get("card"), spec.tokens.shadows.get("card"))
    assert_eq(shell.tokens.vars, spec.tokens.vars)
    assert_eq(shell.resolve_color("edge"), spec.resolve_color("edge"))
    assert_true(shell.resolve_color("accent") is Some(_))
  }
  let joyful = @TailwindTokens.joyful_tactile_design_system()
  assert_eq(joyful.tokens.corner_curve, Continuous)
  assert_true(joyful.tokens.radii.get("control").unwrap() >= 12.0)
  assert_eq(joyful.tokens.border_widths.get("default"), Some(2.0))
  let pixel = @TailwindTokens.vaporwave_pixel_design_system()
  assert_eq(pixel.tokens.corner_curve, Square)
  assert_eq(pixel.tokens.radii.get("card"), Some(0.0))
  // Dark neon clash: the accent casts cyan, the info fill casts magenta.
  assert_eq(
    pixel.resolve_color("primary-edge", dark=true),
    pixel.resolve_color("info", dark=true),
  )
  // Bouncy toy springs are underdamped; arcade springs are critically damped.
  let (k, c, m) = joyful.tokens.springs.get("bouncy").unwrap()
  assert_true(@TailwindTokens.spring_damping_ratio(k, c, m) < 0.7)
  let (k2, c2, m2) = pixel.tokens.springs.get("snappy").unwrap()
  assert_true(@TailwindTokens.spring_damping_ratio(k2, c2, m2) >= 0.99)
}
