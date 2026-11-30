///|
/// Reproducible benchmark suite for `opraying/tailwind` (`Tailwind`, `TailwindMerge`, `TailwindTokens`).
/// Every workload prints a deterministic checksum so correctness is verified on every run.

///|
fn bench_corpus() -> Array[String] {
  [
    "p-4", "flex p-4", "flex flex-col gap-3", "flex items-center justify-between gap-x-4 gap-y-2",
    "flex-col flex", "flex flex-row flex-wrap justify-center items-start", "self-start shrink-0",
    "w-64 h-12 px-4 py-2.5 m-2", "min-w-0 max-w-md flex-1 shrink-0", "w-1/2 h-full min-h-10 max-h-96",
    "-mt-2 ml-4 mr-2", "size-8", "w-[180px] h-[32px]", "inset-0", "text-xs", "text-sm font-medium",
    "text-base leading-6", "text-lg font-bold tracking-tight", "text-xl font-semibold",
    "text-2xl leading-8 font-mono italic underline", "text-center uppercase truncate",
    "text-5xl", "bg-blue-600 text-white border border-slate-200 rounded-lg", "border-t-2 border-b border-dashed rounded-t-xl",
    "bg-red-500/50 text-slate-900 border-2 border-blue-500 rounded-full", "bg-[#1e293b] text-[#f8fafc] rounded-[10px]",
    "bg-white text-slate-700 border border-slate-300 rounded-md", "grid grid-cols-2 gap-3",
    "shadow-sm", "shadow-lg", "shadow-[4px_4px_0px_0px_#000000]", "ring-2 ring-blue-500 ring-offset-2",
    "bg-linear-to-r from-indigo-500 to-cyan-500", "opacity-80 backdrop-blur-md cursor-pointer",
    "bg-radial from-blue-500 to-transparent", "shadow-md opacity-50", "hover:bg-blue-700",
    "focus-visible:ring-2", "dark:bg-slate-900", "md:w-96", "disabled:opacity-50",
    "checked:bg-blue-600", "hover:bg-blue-700 focus-visible:ring-2 dark:bg-slate-900 md:w-96",
    "@container/card group/card peer/input @md/card:w-96 group-hover/card:underline peer-checked/input:bg-blue-600 p-2! -translate-x-1/2",
  ]
}

///|
fn bench_cold_compile(rounds : Int32) -> Int64 {
  let corpus = bench_corpus()
  let design = @tw.default_design_system()
  let mut acc = 0L
  for _ in 0..<rounds {
    for cls in corpus {
      let c = @tw.parse_tw_classes(cls, design~)
      acc = acc + c.rules.length().to_int64() + c.deps.to_int64()
    }
  }
  acc
}

///|
fn bench_warm_lru_lookup(iters : Int32) -> Int64 {
  let corpus = bench_corpus()
  let compiler = @tw.TailwindCompiler::new()
  for cls in corpus {
    ignore(compiler.compile(cls))
  }
  let n = corpus.length()
  let mut acc = 0L
  for i in 0..<iters {
    let c = compiler.compile(corpus[i % n])
    acc = acc + c.rules.length().to_int64()
  }
  acc + compiler.hits()
}

///|
fn bench_cn_merge(iters : Int32) -> Int64 {
  let inputs : Array[String] = [
    "px-2 py-1 px-4 bg-red-500 hover:bg-blue-500 bg-white rounded-tl-lg rounded-xl",
    "border-t-8 border-l-2 border-t-rose-500 border-red-500 gap-x-2 gap-y-4 gap-3",
    "p-2! p-4 size-10 w-4 text-sm text-center text-red-500 text-lg font-bold font-mono",
    "dark:md:p-2 dark:md:p-4 group-hover/card:bg-red-500 group-hover/card:bg-blue-500",
  ]
  let n = inputs.length()
  let mut acc = 0L
  for i in 0..<iters {
    let merged = @merge.cn_merge(inputs[i % n])
    acc = acc + merged.length().to_int64()
  }
  acc
}

///|
fn bench_restyle_1k_nodes(frames : Int32) -> Int64 {
  let corpus = bench_corpus()
  let compiler = @tw.TailwindCompiler::new()
  let nodes : Array[@tw.CompiledClassList] = []
  let n = corpus.length()
  for i in 0..<1000 {
    nodes.push(compiler.compile(corpus[i % n]))
  }
  let design = @tw.default_design_system()
  let mut prev = @tw.TwContext::default()
  let mut acc = 0L
  for f in 0..<frames {
    let next : @tw.TwContext = {
      ..@tw.TwContext::default(),
      dark: f % 2 == 1,
      window_width: if f % 3 == 0 {
        1024.0
      } else {
        640.0
      },
      states: if f % 4 == 0 {
        @tw.TW_STATE_HOVERED
      } else {
        0U
      },
    }
    let dirty = @tw.TwContext::diff_deps(prev, next)
    for node in nodes {
      if (node.deps & dirty) != 0U {
        let s = node.resolve(next, design~)
        acc = acc +
          (s.background_color.to_u32() & 0xFFU).to_int64() +
          s.z_index.to_int64()
      }
    }
    prev = next
  }
  acc
}

///|
fn bench_sheet_css_gen(rounds : Int32) -> Int64 {
  let corpus = bench_corpus()
  let mut acc = 0L
  for _ in 0..<rounds {
    let sheet = @tw.TailwindSheet::new()
    for cls in corpus {
      sheet.add_classes(cls)
    }
    let css = sheet.to_css()
    acc = acc + css.length().to_int64() + sheet.rule_count().to_int64()
  }
  acc
}

///|
fn all_benches() -> Array[String] {
  [
    "cold_compile_corpus_x200", "warm_lru_lookup_50k", "cn_merge_10k", "restyle_1k_nodes_x20",
    "sheet_css_gen_x200",
  ]
}

///|
fn run_one(name : String) -> Int64 {
  match name {
    "cold_compile_corpus_x200" => bench_cold_compile(200)
    "warm_lru_lookup_50k" => bench_warm_lru_lookup(50000)
    "cn_merge_10k" => bench_cn_merge(10000)
    "restyle_1k_nodes_x20" => bench_restyle_1k_nodes(20)
    "sheet_css_gen_x200" => bench_sheet_css_gen(200)
    _ => abort("unknown bench: \{name}")
  }
}

///|
fn main {
  let raw_args = @env.args()
  let start = if raw_args.length() >= 2 && raw_args[1].has_suffix(".js") {
    2
  } else {
    1
  }
  let argc = raw_args.length() - start
  if argc >= 1 && raw_args[start] == "--list" {
    for b in all_benches() {
      println(b)
    }
    return
  }
  if argc < 1 {
    for b in all_benches() {
      let cs = run_one(b)
      println("\{b}\tchecksum=\{cs}")
    }
    return
  }
  let name = raw_args[start]
  let reps = if argc >= 2 {
    let mut r = 0
    for ch in raw_args[start + 1] {
      r = r * 10 + (ch.to_int() - 48)
    }
    if r > 0 {
      r
    } else {
      1
    }
  } else {
    1
  }
  let mut checksum = 0L
  for _ in 0..<reps {
    checksum = checksum + run_one(name)
  }
  println("\{name}\tchecksum=\{checksum}")
}
