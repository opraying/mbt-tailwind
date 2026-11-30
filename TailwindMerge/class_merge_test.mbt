///|
test "later utility drops the same group and a narrower spacing group" {
  assert_eq(@TailwindMerge.cn_merge("px-2 py-1 px-4"), "py-1 px-4")
  assert_eq(@TailwindMerge.cn_merge("px-4 p-2"), "p-2")
  assert_eq(@TailwindMerge.cn_merge("p-2 px-4"), "p-2 px-4")
  assert_eq(
    @TailwindMerge.cn_merge("bg-red-500 hover:bg-blue-500 bg-white"),
    "hover:bg-blue-500 bg-white",
  )
  assert_eq(@TailwindMerge.cn_merge("p-2 sm:p-4 p-3"), "sm:p-4 p-3")
  assert_eq(@TailwindMerge.cn_merge("sm:px-4 sm:p-2"), "sm:p-2")
}

///|
test "leading and trailing important tokens block later plain utilities" {
  assert_eq(@TailwindMerge.cn_merge("!p-2 p-4"), "!p-2")
  assert_eq(@TailwindMerge.cn_merge("p-2 !p-4"), "!p-4")
  assert_eq(@TailwindMerge.cn_merge("p-2! p-4"), "p-2!")
  assert_eq(@TailwindMerge.cn_merge("p-2 p-4!"), "p-4!")
  assert_eq(@TailwindMerge.cn_merge("!p-2 p-4!"), "p-4!")
}

///|
test "empty, whitespace, and cn_merge_all" {
  assert_eq(@TailwindMerge.cn_merge(""), "")
  assert_eq(@TailwindMerge.cn_merge("   "), "")
  assert_eq(@TailwindMerge.cn_merge("  p-2   px-4 "), "p-2 px-4")
  assert_eq(
    @TailwindMerge.cn_merge_all(["px-2 py-1 bg-red-500", "px-4", "bg-blue-600"]),
    "py-1 px-4 bg-blue-600",
  )
  assert_eq(@TailwindMerge.cn_merge_all([]), "")
}

///|
test "corner and side radii stay apart; a wider one supersedes" {
  assert_eq(
    @TailwindMerge.cn_merge("rounded-tl-3xl rounded-br-3xl"),
    "rounded-tl-3xl rounded-br-3xl",
  )
  assert_eq(
    @TailwindMerge.cn_merge("rounded-tl-lg rounded-tl-xl"),
    "rounded-tl-xl",
  )
  assert_eq(
    @TailwindMerge.cn_merge("rounded-tl-lg rounded-t-xl"),
    "rounded-t-xl",
  )
  assert_eq(@TailwindMerge.cn_merge("rounded-tl-lg rounded-xl"), "rounded-xl")
  assert_eq(
    @TailwindMerge.cn_merge("rounded-xl rounded-tl-lg"),
    "rounded-xl rounded-tl-lg",
  )
}

///|
test "border width, style, and side colors are separate groups" {
  assert_eq(
    @TailwindMerge.cn_merge("border-4 border-dashed border-indigo-500"),
    "border-4 border-dashed border-indigo-500",
  )
  assert_eq(
    @TailwindMerge.cn_merge("border-dashed border-dotted"),
    "border-dotted",
  )
  assert_eq(
    @TailwindMerge.cn_merge(
      "border-t-8 border-l-2 border-t-rose-500 border-l-emerald-500",
    ),
    "border-t-8 border-l-2 border-t-rose-500 border-l-emerald-500",
  )
  assert_eq(
    @TailwindMerge.cn_merge("border-t-rose-500 border-red-500"),
    "border-red-500",
  )
  assert_eq(@TailwindMerge.cn_merge("border-t border-t-4"), "border-t-4")
}

///|
test "shadow, ring, gap, size, text, font, bg, and bracketed variants" {
  assert_eq(
    @TailwindMerge.cn_merge("shadow-lg shadow-indigo-500"),
    "shadow-lg shadow-indigo-500",
  )
  assert_eq(@TailwindMerge.cn_merge("shadow-lg shadow-sm"), "shadow-sm")
  assert_eq(
    @TailwindMerge.cn_merge("inset-0 inset-shadow-sm"),
    "inset-0 inset-shadow-sm",
  )
  assert_eq(
    @TailwindMerge.cn_merge("bg-white bg-linear-to-r"),
    "bg-white bg-linear-to-r",
  )
  assert_eq(@TailwindMerge.cn_merge("gap-x-2 gap-y-4 gap-3"), "gap-3")
  assert_eq(@TailwindMerge.cn_merge("w-4 h-8 size-10"), "size-10")
  assert_eq(@TailwindMerge.cn_merge("size-10 w-4"), "w-4")
  assert_eq(
    @TailwindMerge.cn_merge("text-sm text-center text-red-500 text-lg"),
    "text-center text-red-500 text-lg",
  )
  assert_eq(
    @TailwindMerge.cn_merge("font-bold font-mono font-medium"),
    "font-mono font-medium",
  )
  assert_eq(
    @TailwindMerge.cn_merge("ring-2 ring-blue-500 ring-inset ring-4"),
    "ring-blue-500 ring-inset ring-4",
  )
  assert_eq(@TailwindMerge.cn_merge("dark:md:p-2 dark:md:p-4"), "dark:md:p-4")
  assert_eq(
    @TailwindMerge.cn_merge(
      "data-[state:open]:bg-red-500 data-[state:open]:bg-blue-500",
    ),
    "data-[state:open]:bg-blue-500",
  )
  assert_eq(
    @TailwindMerge.cn_merge(
      "group-hover/card:bg-red-500 group-hover/card:bg-blue-500",
    ),
    "group-hover/card:bg-blue-500",
  )
  assert_eq(
    @TailwindMerge.cn_merge("animate-spin p-2 animate-pulse"),
    "p-2 animate-pulse",
  )
  assert_eq(@TailwindMerge.cn_merge("glass glass-clear"), "glass-clear")
  assert_eq(@TailwindMerge.cn_merge("flex hidden"), "hidden")
}
