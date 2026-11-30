/// - **Overlay**: builder-values — Bounded-LRU `TailwindCompiler` and shared `compile_tw_classes` entrypoint.

///|
const DEFAULT_CACHE_MAX : Int32 = 4096

///|
/// Bounded-LRU Tailwind v4 compiler parameterized by a `DesignSystemSpec`.
pub struct TailwindCompiler {
  mut design : DesignSystemSpec
  max_entries : Int32
  cache : Map[String, CompiledClassList]
  order : Array[String]
  mut hit_count : Int64
  mut miss_count : Int64
}

///|
/// Construct a `TailwindCompiler` with an optional `design` and `max_entries` LRU capacity (default 4096).
pub fn TailwindCompiler::new(
  design~ : DesignSystemSpec = default_design_system(),
  max_entries~ : Int32 = DEFAULT_CACHE_MAX,
) -> TailwindCompiler {
  let cap = if max_entries > 0 { max_entries } else { DEFAULT_CACHE_MAX }
  {
    design,
    max_entries: cap,
    cache: Map([]),
    order: [],
    hit_count: 0L,
    miss_count: 0L,
  }
}

///|
/// Return the currently configured `DesignSystemSpec`.
pub fn TailwindCompiler::design(self : TailwindCompiler) -> DesignSystemSpec {
  self.design
}

///|
/// Update the compiler's `DesignSystemSpec`, invalidating the cache when it changes.
pub fn TailwindCompiler::set_design(
  self : TailwindCompiler,
  design : DesignSystemSpec,
) -> Unit {
  if self.design != design {
    self.design = design
    self.cache.clear()
    self.order.clear()
  }
}

///|
/// Clear all cached compilations without resetting cumulative hit/miss counters.
pub fn TailwindCompiler::clear_cache(self : TailwindCompiler) -> Unit {
  self.cache.clear()
  self.order.clear()
}

///|
/// Return the number of entries currently stored in the bounded LRU cache.
pub fn TailwindCompiler::cache_len(self : TailwindCompiler) -> Int32 {
  self.cache.length()
}

///|
/// Return the cumulative number of LRU cache hits.
pub fn TailwindCompiler::hits(self : TailwindCompiler) -> Int64 {
  self.hit_count
}

///|
/// Return the cumulative number of LRU cache misses.
pub fn TailwindCompiler::misses(self : TailwindCompiler) -> Int64 {
  self.miss_count
}

///|
fn touch_lru(order : Array[String], key : String) -> Unit {
  let n = order.length()
  if n == 0 || order[n - 1] == key {
    return
  }
  let mut i = n - 2
  while i >= 0 {
    if order[i] == key {
      ignore(order.remove(i))
      order.push(key)
      return
    }
    i = i - 1
  }
  order.push(key)
}

///|
/// Compile a Tailwind v4 class string using this compiler's bounded LRU cache.
pub fn TailwindCompiler::compile(
  self : TailwindCompiler,
  cls : StringView,
) -> CompiledClassList {
  let key = cls.to_owned()
  match self.cache.get(key) {
    Some(hit) => {
      self.hit_count = self.hit_count + 1L
      touch_lru(self.order, key)
      hit
    }
    None => {
      self.miss_count = self.miss_count + 1L
      let compiled = parse_tw_classes(key, design=self.design)
      if self.cache.length() >= self.max_entries && self.order.length() > 0 {
        let oldest = self.order.remove(0)
        ignore(self.cache.remove(oldest))
      }
      self.cache[key] = compiled
      self.order.push(key)
      compiled
    }
  }
}

///|
/// Compile and immediately evaluate a class string into a `ResolvedStyle` for `ctx`.
pub fn TailwindCompiler::resolve(
  self : TailwindCompiler,
  cls : StringView,
  ctx : TwContext,
) -> ResolvedStyle {
  self.compile(cls).resolve(ctx, design=self.design)
}

///|
let global_tw_cache : Map[String, CompiledClassList] = Map([])

///|
let global_tw_order : Array[String] = []

///|
/// Compile a Tailwind v4 class string against `design` using a shared bounded LRU cache (4096 entries).
pub fn compile_tw_classes(
  cls : StringView,
  design~ : DesignSystemSpec = default_design_system(),
) -> CompiledClassList {
  let cls_str = cls.to_owned()
  let cache_key = design.cache_key() + "||" + cls_str
  match global_tw_cache.get(cache_key) {
    Some(hit) => {
      touch_lru(global_tw_order, cache_key)
      hit
    }
    None => {
      let compiled = parse_tw_classes(cls_str, design~)
      if global_tw_cache.length() >= DEFAULT_CACHE_MAX &&
        global_tw_order.length() > 0 {
        let oldest = global_tw_order.remove(0)
        ignore(global_tw_cache.remove(oldest))
      }
      global_tw_cache[cache_key] = compiled
      global_tw_order.push(cache_key)
      compiled
    }
  }
}
