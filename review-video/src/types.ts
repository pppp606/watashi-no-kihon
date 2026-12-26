export type Scene =
  | { type: "title"; repo: string; number: number; title: string; branch: string; stats: string }
  | { type: "problem"; heading: string; lines: string[]; bars: { label: string; yen: number; kind: string }[]; legend: Record<string, string>; highlight: string; total: string }
  | { type: "cause"; heading: string; steps: { title: string; note: string }[] }
  | { type: "timeline"; heading: string; columns: string[]; lanes: { label: string; cells: { text: string; llm?: boolean; local?: boolean }[] }[]; note?: string }
  | { type: "effect"; heading: string; items: { label: string; before: string; after: string }[]; note?: string }
  | { type: "diff"; heading: string; file: string; lines: string[] }
  | { type: "flow"; heading: string; before: string[]; after: string[] }
  | { type: "findings"; heading: string; items: { level: string; title: string; detail: string }[] }
  | { type: "checks"; heading: string; done: string[]; todo: string[] };

export type Review = { fps: number; seconds: Record<string, number>; scenes: Scene[] };
