///|
fn platform_ctx(os : String, desktop : Bool) -> @Tailwind.TwContext {
  { ..@Tailwind.TwContext::default(), platform: os, desktop, }
}

///|
test "platform variants resolve against the context platform" {
  let c = @Tailwind.compile_tw_classes(
    "p-1 ios:p-2 android:p-3 macos:p-4 windows:p-5 linux:p-6 web:p-7",
  )
  assert_eq(c.unknown.length(), 0)
  let pad = fn(os) { c.resolve(platform_ctx(os, true)).padding_top }
  assert_eq(pad(""), Some(@Tailwind.CssLength::Points(4.0)))
  assert_eq(pad("ios"), Some(@Tailwind.CssLength::Points(8.0)))
  assert_eq(pad("android"), Some(@Tailwind.CssLength::Points(12.0)))
  assert_eq(pad("macos"), Some(@Tailwind.CssLength::Points(16.0)))
  assert_eq(pad("windows"), Some(@Tailwind.CssLength::Points(20.0)))
  assert_eq(pad("linux"), Some(@Tailwind.CssLength::Points(24.0)))
  assert_eq(pad("web"), Some(@Tailwind.CssLength::Points(28.0)))
}

///|
test "desktop / mobile variants and stacking with other variants" {
  let c = @Tailwind.compile_tw_classes(
    "gap-1 mobile:gap-2 desktop:gap-3 ios:dark:gap-4",
  )
  assert_eq(c.unknown.length(), 0)
  let gap = fn(ctx : @Tailwind.TwContext) { c.resolve(ctx).row_gap }
  assert_eq(
    gap(platform_ctx("macos", true)),
    Some(@Tailwind.CssLength::Points(12.0)),
  )
  assert_eq(
    gap(platform_ctx("android", false)),
    Some(@Tailwind.CssLength::Points(8.0)),
  )
  assert_eq(
    gap(platform_ctx("ios", false)),
    Some(@Tailwind.CssLength::Points(8.0)),
  )
  assert_eq(
    gap({ ..platform_ctx("ios", false), dark: true, }),
    Some(@Tailwind.CssLength::Points(16.0)),
  )
}

///|
test "platform variants report TW_DEP_PLATFORM and diff on platform change" {
  let base = platform_ctx("ios", false)
  assert_eq(
    @Tailwind.TwContext::diff_deps(base, platform_ctx("android", false)),
    @Tailwind.TW_DEP_PLATFORM,
  )
  assert_eq(
    @Tailwind.TwContext::diff_deps(base, platform_ctx("ios", true)),
    @Tailwind.TW_DEP_PLATFORM,
  )
  assert_eq(@Tailwind.TwContext::diff_deps(base, base), 0U)
}

///|
test "default context reads the registered platform source" {
  @Tailwind.set_platform_source(fn() { ("android", false) })
  let ctx = @Tailwind.TwContext::default()
  @Tailwind.clear_platform_source()
  assert_eq(ctx.platform, "android")
  assert_false(ctx.desktop)
  let after = @Tailwind.TwContext::default()
  assert_eq(after.platform, "")
  assert_true(after.desktop)
}

///|
test "stylesheet keeps web: rules, drops other platforms, maps desktop/mobile to pointer media" {
  let sheet = @Tailwind.TailwindSheet::new()
  sheet.add_classes("web:p-2 ios:p-3 desktop:p-4 mobile:p-5")
  let css = sheet.to_css()
  assert_true(css.contains(".web\\:p-2"), msg=css)
  assert_false(css.contains("ios\\:p-3"), msg=css)
  assert_true(
    css.contains("@media (hover: hover) and (pointer: fine) { .desktop\\:p-4"),
    msg=css,
  )
  assert_true(
    css.contains(
      "@media not all and (hover: hover) and (pointer: fine) { .mobile\\:p-5",
    ),
    msg=css,
  )
}
