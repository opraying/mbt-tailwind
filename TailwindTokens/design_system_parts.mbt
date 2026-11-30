/// - **Overlay**: builder-values — Default consumer-neutral component-part Tailwind class recipes.

///|
/// Return the default component-part Tailwind v4 class recipe map.
pub fn default_design_parts() -> Map[String, String] {
  Map([
    // Select
    (
      "select.trigger", "h-(--control-h-sm) min-w-[140] px-2.5 flex-row items-center justify-between gap-2 rounded-(--radius-control) corner-continuous bg-surface border-(length:--border-w-control) border-line hover:bg-elevated focus:border-accent",
    ),
    ("select.triggerText", "text-xs text-label"),
    ("select.triggerTextPlaceholder", "text-xs text-muted"),
    (
      "select.panel", "w-[200] flex-col gap-1 p-1 rounded-(--radius-panel) corner-continuous bg-surface border-(length:--border-w-card) border-line shadow-(--shadow-card)",
    ),
    (
      "select.option", "w-full h-(--control-h-sm) px-2 flex-row items-center rounded-(--radius-control) bg-transparent hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent selected:bg-selection disabled:opacity-40",
    ),
    ("select.optionText", "text-xs text-label"),
    ("select.optionTextSelected", "text-xs font-bold text-label"),

    // Card
    (
      "card.root", "w-full flex-col gap-2 rounded-(--radius-card) corner-continuous bg-surface border-(length:--border-w-card) border-line p-(--card-pad) shadow-(--shadow-card)",
    ),
    ("card.header", "w-full flex-col gap-1"),
    ("card.title", "text-lg font-semibold text-label"),
    ("card.description", "text-xs text-muted"),
    ("card.content", "w-full flex-col gap-2"),
    ("card.footer", "w-full flex-row items-center gap-2 pt-1"),

    // Button
    (
      "button.root.primary.sm", "h-(--control-h-sm) px-2.5 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-accent hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-40",
    ),
    (
      "button.root.secondary.sm", "h-(--control-h-sm) px-2.5 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-elevated border-(length:--border-w-control) border-line hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection disabled:opacity-40",
    ),
    (
      "button.root.ghost.sm", "h-(--control-h-sm) px-2.5 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-transparent hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection disabled:opacity-40",
    ),
    (
      "button.root.danger.sm", "h-(--control-h-sm) px-2.5 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-danger hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-40",
    ),
    (
      "button.root.destructive.sm", "h-(--control-h-sm) px-2.5 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-danger hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-40",
    ),
    (
      "button.root.outline.sm", "h-(--control-h-sm) px-2.5 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-surface border-(length:--border-w-control) border-line hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection disabled:opacity-40",
    ),
    (
      "button.root.primary.md", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-accent text-on-accent font-medium hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-50",
    ),
    (
      "button.root.secondary.md", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-elevated text-secondary-foreground border-(length:--border-w-control) border-line font-medium hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection disabled:opacity-50",
    ),
    (
      "button.root.ghost.md", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-transparent text-label font-medium hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection disabled:opacity-50",
    ),
    (
      "button.root.danger.md", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-danger text-destructive-foreground font-medium hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-50",
    ),
    (
      "button.root.destructive.md", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-danger text-destructive-foreground font-medium hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-50",
    ),
    (
      "button.root.outline.md", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-surface border-(length:--border-w-control) border-line hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection disabled:opacity-50",
    ),
    (
      "button.root", "h-(--control-h-md) px-3 shrink-0 flex-row items-center justify-center gap-2 rounded-(--radius-control) corner-continuous bg-accent text-on-accent font-medium hover:opacity-90 focus-visible:ring-2 focus-visible:ring-ring active:opacity-75 disabled:opacity-50",
    ),
    ("button.label.primary", "text-xs font-bold text-on-accent"),
    ("button.label.secondary", "text-xs font-medium text-label"),
    ("button.label.ghost", "text-xs font-medium text-label"),
    ("button.label.danger", "text-xs font-bold text-destructive-foreground"),
    (
      "button.label.destructive", "text-xs font-bold text-destructive-foreground",
    ),
    ("button.label.outline", "text-xs font-medium text-label"),
    ("button.label", "text-xs font-bold text-on-accent"),

    // Switch & Checkbox
    ("switch.root", "flex-row items-center gap-2"),
    (
      "switch.control", "shrink-0 flex-row items-center cursor-pointer disabled:opacity-40",
    ),
    (
      "switch.track", "w-[36] h-[20] relative shrink-0 rounded-full border-(length:--border-w-control) border-line bg-elevated checked:bg-accent checked:border-accent hover:opacity-90 focus-visible:ring-2 focus-visible:ring-accent active:opacity-80 disabled:opacity-40",
    ),
    (
      "switch.thumb", "absolute w-[14] h-[14] top-[2] left-[2] rounded-full bg-surface shadow-xs transition-transform checked:translate-x-[16]",
    ),
    ("checkbox.root", "flex-row items-center gap-2"),
    (
      "checkbox.control", "shrink-0 flex-row items-center cursor-pointer disabled:opacity-40",
    ),
    (
      "checkbox.indicator", "w-[16] h-[16] shrink-0 items-center justify-center rounded-[4] border-(length:--border-w-control) border-line bg-surface checked:bg-accent checked:border-accent hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent disabled:opacity-40",
    ),
    ("checkbox.mark", "text-[11px] font-bold text-on-accent"),

    // Slider & Stepper
    (
      "slider.root", "relative h-[24] w-[180] shrink-0 flex-row items-center rounded-full focus-visible:ring-2 focus-visible:ring-accent disabled:opacity-40",
    ),
    (
      "slider.track", "w-full h-[6] flex-row items-center rounded-full bg-elevated border-(length:--border-w-control) border-line overflow-visible",
    ),
    ("slider.indicator", "flex-1 h-full relative flex-row items-center"),
    ("slider.range", "h-full rounded-full bg-accent"),
    (
      "slider.thumb", "w-[16] h-[16] rounded-full bg-surface border-[2] border-accent shadow-sm",
    ),
    ("stepper.root", "flex-row items-center gap-2"),
    (
      "stepper.control", "inline-flex flex-row items-center rounded-(--radius-control) corner-continuous border-(length:--border-w-control) border-line bg-surface overflow-hidden",
    ),
    (
      "stepper.button", "w-[28] h-(--control-h-sm) shrink-0 flex-row items-center justify-center bg-elevated hover:bg-hover active:bg-selection disabled:opacity-40",
    ),
    (
      "stepper.valueBox", "min-w-[40] h-(--control-h-sm) px-2 border-x border-line bg-surface flex-row items-center justify-center",
    ),
    ("stepper.valueText", "text-xs font-mono font-bold text-label"),

    // Separator & Badge & Progress
    ("separator.root", "h-[1] w-full shrink-0 bg-line"),
    ("separator.vertical", "w-[1] h-full shrink-0 bg-line"),
    (
      "badge.root", "h-[20] px-2.5 flex-row items-center justify-center rounded-full border border-line bg-elevated",
    ),
    (
      "badge.root.neutral", "h-[20] px-2.5 flex-row items-center justify-center rounded-full border border-line bg-elevated",
    ),
    (
      "badge.root.secondary", "h-[20] px-2.5 flex-row items-center justify-center rounded-full border border-line bg-elevated",
    ),
    (
      "badge.root.outline", "h-[20] px-2.5 flex-row items-center justify-center rounded-full border border-line bg-surface",
    ),
    (
      "badge.root.accent", "h-[20] px-2.5 flex-row items-center justify-center rounded-full bg-accent",
    ),
    (
      "badge.root.danger", "h-[20] px-2.5 flex-row items-center justify-center rounded-full bg-danger",
    ),
    (
      "badge.root.destructive", "h-[20] px-2.5 flex-row items-center justify-center rounded-full bg-danger",
    ),
    ("badge.label", "text-xs font-medium text-label"),
    ("badge.label.accent", "text-xs font-bold text-on-accent"),
    ("badge.label.danger", "text-xs font-bold text-destructive-foreground"),
    ("progress.root", "w-full flex-col gap-1"),
    (
      "progress.track", "w-full h-[6] flex-row overflow-hidden rounded-full bg-elevated border border-line",
    ),
    ("progress.indicator", "h-full rounded-full bg-accent"),
    ("progress.label", "text-xs text-muted"),

    // Radio & Chip & Input & Search
    ("radio.root", "flex-col gap-2"),
    ("radio.option", "flex-row items-center gap-2"),
    (
      "radio.control", "w-[16] h-[16] shrink-0 items-center justify-center rounded-full border-[2] border-line bg-surface checked:border-accent hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent disabled:opacity-40",
    ),
    (
      "chip.root", "h-(--control-h-sm) px-3 shrink-0 flex-row items-center justify-center rounded-full border-(length:--border-w-control) border-line bg-elevated hover:bg-hover focus-visible:ring-2 focus-visible:ring-accent active:bg-selection checked:bg-accent checked:border-accent disabled:opacity-40",
    ),
    ("chip.label", "text-xs font-medium text-label"),
    ("chip.labelOn", "text-xs font-bold text-on-accent"),
    (
      "input.root", "flex h-(--control-h-md) w-full rounded-(--radius-control) border-(length:--border-w-control) border-input bg-surface px-3 text-sm text-label focus:outline-none focus:ring-2 focus:ring-ring disabled:opacity-50",
    ),
    (
      "search.field", "flex-1 h-(--control-h-sm) min-w-0 px-2.5 flex-row items-center rounded-(--radius-control) corner-continuous bg-canvas border-(length:--border-w-control) border-line text-xs text-label focus:border-accent",
    ),
    (
      "tabs.track", "flex-row items-center gap-1 p-1 rounded-(--radius-control) border-(length:--border-w-control) border-line bg-elevated",
    ),
    (
      "tab.root", "h-(--control-h-sm) px-3 flex-row items-center justify-center rounded-(--radius-control) bg-transparent hover:bg-surface focus-visible:ring-2 focus-visible:ring-accent active:bg-surface selected:bg-accent disabled:opacity-40",
    ),
    (
      "tab.label", "text-xs font-medium text-label selected:font-bold selected:text-on-accent",
    ),
    (
      "dialog.panel", "min-w-[320] max-w-[480] flex-col gap-3 p-(--card-pad) rounded-(--radius-card) corner-continuous bg-surface border-(length:--border-w-card) border-line shadow-(--shadow-card)",
    ),
    ("dialog.backdrop", "bg-[#00000066]"),
  ])
}
