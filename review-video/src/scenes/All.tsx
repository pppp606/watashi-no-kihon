import React from "react";
import { interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { Frame } from "../Frame";
import { Rise } from "../anim";
import { C, MONO } from "../theme";
import type { Scene } from "../types";

type S<T extends Scene["type"]> = Extract<Scene, { type: T }>;

export const Title: React.FC<{ s: S<"title"> }> = ({ s }) => (
  <Frame>
    <div style={{ flex: 1, display: "flex", flexDirection: "column", justifyContent: "center" }}>
      <Rise><div style={{ fontSize: 34, color: C.secondary }}>{s.repo}　#{s.number}</div></Rise>
      <Rise delay={6}><div style={{ fontSize: 68, fontWeight: 700, lineHeight: 1.3, margin: "24px 0 40px" }}>{s.title}</div></Rise>
      <Rise delay={12}><div style={{ fontSize: 30, color: C.secondary, fontFamily: MONO }}>{s.branch}　{s.stats}</div></Rise>
    </div>
  </Frame>
);

export const Problem: React.FC<{ s: S<"problem"> }> = ({ s }) => {
  const f = useCurrentFrame();
  const { fps } = useVideoConfig();
  const max = Math.max(...s.bars.map((b) => b.yen));
  return (
    <Frame heading={s.heading}>
      {s.lines.map((l, i) => (
        <Rise key={i} delay={6 + i * 6}><div style={{ fontSize: 38, lineHeight: 1.6 }}>{l}</div></Rise>
      ))}
      <div style={{ display: "flex", alignItems: "flex-end", gap: 10, height: 330, marginTop: 40, borderBottom: `2px solid ${C.ink}` }}>
        {s.bars.map((b, i) => {
          const p = spring({ frame: f - 20 - i * 2, fps, config: { damping: 200 } });
          const hot = b.kind === s.highlight;
          return (
            <div key={i} style={{ flex: 1, display: "flex", flexDirection: "column", alignItems: "center", justifyContent: "flex-end", height: "100%" }}>
              <div style={{ width: "100%", height: `${(b.yen / max) * 100 * p}%`, background: hot ? C.ink : b.kind === "run" ? C.quiet : C.rule }} />
            </div>
          );
        })}
      </div>
      <Rise delay={50}>
        <div style={{ display: "flex", gap: 48, fontSize: 28, marginTop: 24, color: C.secondary, alignItems: "center" }}>
          {Object.entries(s.legend).map(([k, v]) => (
            <span key={k} style={{ display: "flex", alignItems: "center", gap: 12 }}>
              <span style={{ width: 28, height: 28, background: k === s.highlight ? C.ink : k === "run" ? C.quiet : C.rule, display: "inline-block" }} />{v}
            </span>
          ))}
          <span style={{ marginLeft: "auto", color: C.ink, fontWeight: 700, fontSize: 34 }}>{s.total}</span>
        </div>
      </Rise>
    </Frame>
  );
};

export const Cause: React.FC<{ s: S<"cause"> }> = ({ s }) => (
  <Frame heading={s.heading}>
    {s.steps.map((st, i) => (
      <Rise key={i} delay={10 + i * 14}>
        <div style={{ display: "flex", alignItems: "center", gap: 36, marginBottom: 28 }}>
          <div style={{ width: 64, height: 64, borderRadius: 32, border: `3px solid ${C.ink}`, display: "flex", alignItems: "center", justifyContent: "center", fontSize: 32, fontWeight: 700, flexShrink: 0 }}>{i + 1}</div>
          <div>
            <div style={{ fontSize: 40, fontWeight: 700 }}>{st.title}</div>
            <div style={{ fontSize: 30, color: C.secondary, marginTop: 10 }}>{st.note}</div>
          </div>
        </div>
      </Rise>
    ))}
  </Frame>
);

export const Diff: React.FC<{ s: S<"diff"> }> = ({ s }) => (
  <Frame heading={s.heading}>
    <Rise delay={4}><div style={{ fontFamily: MONO, fontSize: 28, color: C.secondary, marginBottom: 20 }}>{s.file}</div></Rise>
    <div style={{ border: `2px solid ${C.rule}`, borderRadius: 12, padding: "24px 0" }}>
      {s.lines.map((l, i) => {
        const kind = l[0];
        const bg = kind === "+" ? C.surface : "transparent";
        const color = kind === "-" ? C.del : C.ink;
        return (
          <Rise key={i} delay={10 + i * 4}>
            <div style={{ fontFamily: MONO, fontSize: 30, lineHeight: 1.7, padding: "0 32px", background: bg, color, textDecoration: kind === "-" ? "line-through" : undefined, whiteSpace: "pre", minHeight: "1.7em", fontWeight: kind === "+" ? 700 : 400 }}>{l}</div>
          </Rise>
        );
      })}
    </div>
  </Frame>
);

const Steps: React.FC<{ title: string; items: string[]; delay: number; strong?: boolean }> = ({ title, items, delay, strong }) => (
  <div style={{ flex: 1 }}>
    <Rise delay={delay}><div style={{ fontSize: 34, fontWeight: 700, color: strong ? C.ink : C.quiet, marginBottom: 24 }}>{title}</div></Rise>
    {items.map((t, i) => (
      <Rise key={i} delay={delay + 8 + i * 8}>
        <div style={{ fontSize: 34, padding: "18px 26px", marginBottom: 10, border: `2px solid ${strong ? C.ink : C.rule}`, borderRadius: 10, color: strong ? C.ink : C.secondary }}>
          {t}
        </div>
        {i < items.length - 1 && <div style={{ textAlign: "center", fontSize: 26, color: C.quiet, marginBottom: 10 }}>↓</div>}
      </Rise>
    ))}
  </div>
);

export const Flow: React.FC<{ s: S<"flow"> }> = ({ s }) => (
  <Frame heading={s.heading}>
    <div style={{ display: "flex", gap: 80 }}>
      <Steps title="前" items={s.before} delay={6} />
      <Steps title="後" items={s.after} delay={40} strong />
    </div>
  </Frame>
);

export const Findings: React.FC<{ s: S<"findings"> }> = ({ s }) => (
  <Frame heading={s.heading}>
    {s.items.map((it, i) => (
      <Rise key={i} delay={10 + i * 20}>
        <div style={{ display: "flex", gap: 32, marginBottom: 36, alignItems: "flex-start" }}>
          <div style={{ fontSize: 26, fontWeight: 700, border: `2px solid ${C.ink}`, background: i === 0 ? C.ink : C.paper, color: i === 0 ? C.paper : C.ink, padding: "6px 16px", borderRadius: 8, flexShrink: 0, width: 150, boxSizing: "border-box", textAlign: "center" }}>{it.level}</div>
          <div>
            <div style={{ fontSize: 38, fontWeight: 700 }}>{it.title}</div>
            <div style={{ fontSize: 29, color: C.secondary, marginTop: 8, lineHeight: 1.5 }}>{it.detail}</div>
          </div>
        </div>
      </Rise>
    ))}
  </Frame>
);

export const Checks: React.FC<{ s: S<"checks"> }> = ({ s }) => {
  const f = useCurrentFrame();
  return (
    <Frame heading={s.heading}>
      {[...s.done.map((t) => ({ t, ok: true })), ...s.todo.map((t) => ({ t, ok: false }))].map((x, i) => (
        <Rise key={i} delay={10 + i * 10}>
          <div style={{ display: "flex", gap: 28, alignItems: "center", fontSize: 38, marginBottom: 26, color: x.ok ? C.ink : C.secondary }}>
            <span style={{ width: 48, height: 48, border: `3px solid ${x.ok ? C.ink : C.quiet}`, borderRadius: 8, display: "inline-flex", alignItems: "center", justifyContent: "center", fontWeight: 700, opacity: interpolate(f, [0, 1], [1, 1]) }}>{x.ok ? "✓" : ""}</span>
            {x.t}
          </div>
        </Rise>
      ))}
    </Frame>
  );
};

export const Timeline: React.FC<{ s: S<"timeline"> }> = ({ s }) => {
  const n = s.columns.length;
  return (
    <Frame heading={s.heading}>
      <div style={{ display: "grid", gridTemplateColumns: `120px repeat(${n}, 1fr)`, columnGap: 16, rowGap: 0, alignItems: "start" }}>
        <div />
        {s.columns.map((c, i) => (
          <Rise key={i} delay={4 + i * 3}><div style={{ fontSize: 28, fontWeight: 700, textAlign: "center", paddingBottom: 18, borderBottom: `3px solid ${C.ink}` }}>{c}</div></Rise>
        ))}
        {s.lanes.map((lane, li) => (
          <React.Fragment key={li}>
            <Rise delay={20 + li * 40}><div style={{ fontSize: 34, fontWeight: 700, paddingTop: 52, color: li === 0 ? C.quiet : C.ink }}>{lane.label}</div></Rise>
            {lane.cells.map((cell, ci) => (
              <Rise key={ci} delay={24 + li * 40 + ci * 6}>
                <div style={{ display: "flex", flexDirection: "column", alignItems: "center", paddingTop: 36, minHeight: 230, opacity: li === 0 ? 0.75 : 1 }}>
                  <div style={{ width: 84, height: 84, borderRadius: 42, display: "flex", alignItems: "center", justifyContent: "center",
                    background: cell.llm ? C.ink : C.paper, color: cell.llm ? C.paper : C.quiet, border: `3px solid ${cell.llm ? C.ink : C.rule}`, fontSize: 24, fontWeight: 700 }}>
                    {cell.llm ? "LLM" : cell.local ? "端末" : ""}
                  </div>
                  <div style={{ fontSize: 26, color: C.secondary, textAlign: "center", marginTop: 16, lineHeight: 1.45 }}>{cell.text}</div>
                </div>
              </Rise>
            ))}
          </React.Fragment>
        ))}
      </div>
      {s.note && <Rise delay={110}><div style={{ fontSize: 30, marginTop: 10, display: "flex", alignItems: "center", gap: 16 }}>
        <span style={{ width: 36, height: 36, borderRadius: 18, background: C.ink, display: "inline-block" }} />{s.note}</div></Rise>}
    </Frame>
  );
};

export const Effect: React.FC<{ s: S<"effect"> }> = ({ s }) => (
  <Frame heading={s.heading}>
    {s.items.map((it, i) => (
      <Rise key={i} delay={10 + i * 18}>
        <div style={{ display: "flex", alignItems: "baseline", gap: 40, marginBottom: 44 }}>
          <div style={{ fontSize: 36, width: 520, color: C.secondary }}>{it.label}</div>
          <div style={{ fontSize: 56, color: C.quiet, textDecoration: "line-through", width: 300 }}>{it.before}</div>
          <div style={{ fontSize: 40, color: C.quiet }}>→</div>
          <div style={{ fontSize: 72, fontWeight: 700 }}>{it.after}</div>
        </div>
      </Rise>
    ))}
    {s.note && <Rise delay={70}><div style={{ fontSize: 28, color: C.secondary, marginTop: 10 }}>{s.note}</div></Rise>}
  </Frame>
);
