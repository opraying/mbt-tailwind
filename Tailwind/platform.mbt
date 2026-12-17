///|
/// Where `TwContext::default()` reads the platform the platform variants
/// test. Tailwind has no platform detection of its own: the UI layer that owns
/// platform identity (`opraying/ui-core/UiPlatform`) registers itself here,
/// so `ios:` / `desktop:` agree with `UiPlatform.os()` / `is_desktop()`.
let platform_source : Ref[(() -> (String, Bool))?] = { val: None, }

///|
/// Platform names the platform variants accept. They sort after the form
/// variants (`desktop:` / `mobile:`), so `ios:` overrides `mobile:`.
pub let platform_variant_names : ReadOnlyArray[String] = [
  "android", "ios", "linux", "macos", "web", "windows",
]

///|
/// Register the platform source: `(os name, is_desktop)`, read each time a
/// default `TwContext` is built (so a host refining the platform later, e.g.
/// Mac Catalyst, takes effect on the next style pass).
pub fn set_platform_source(source : () -> (String, Bool)) -> Unit {
  platform_source.val = Some(source)
}

///|
/// Drop the registered platform source (unknown OS, desktop form).
pub fn clear_platform_source() -> Unit {
  platform_source.val = None
}

///|
/// The current `(os name, is_desktop)`; `("", true)` without a source.
pub fn current_platform() -> (String, Bool) {
  match platform_source.val {
    Some(f) => f()
    None => ("", true)
  }
}
