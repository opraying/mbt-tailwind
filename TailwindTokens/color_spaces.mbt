/// - **Overlay**: builder-values — CSS Color 4 parsers now live in `opraying/colors/Colors`.

///|
fn parse_double_opt_c(s : String) -> Double? {
  let t = s.trim().to_owned()
  if t.length() == 0 {
    return None
  }
  Some(@string.parse_double(t)) catch {
    _ => None
  }
}
