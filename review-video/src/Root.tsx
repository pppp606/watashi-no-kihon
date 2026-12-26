import React from "react";
import { Composition, Series } from "remotion";
import example from "../examples/watashi-no-run-1.json";
import type { Review, Scene } from "./types";
import { Cause, Checks, Diff, Effect, Findings, Flow, Problem, Timeline, Title } from "./scenes/All";

const frames = (r: Review, s: Scene) => Math.round((r.seconds[s.type] ?? 6) * r.fps);

const Render: React.FC<{ s: Scene }> = ({ s }) => {
  switch (s.type) {
    case "title": return <Title s={s} />;
    case "problem": return <Problem s={s} />;
    case "cause": return <Cause s={s} />;
    case "diff": return <Diff s={s} />;
    case "flow": return <Flow s={s} />;
    case "findings": return <Findings s={s} />;
    case "checks": return <Checks s={s} />;
    case "timeline": return <Timeline s={s} />;
    case "effect": return <Effect s={s} />;
  }
};

const Video: React.FC<Review> = (r) => (
  <Series>
    {r.scenes.map((s, i) => (
      <Series.Sequence key={i} durationInFrames={frames(r, s)}><Render s={s} /></Series.Sequence>
    ))}
  </Series>
);

/** 中身は --props=<レビューの JSON> で渡す（渡さなければ examples の例） */
export const Root: React.FC = () => (
  <Composition id="PRReview" component={Video} width={1920} height={1080} fps={30}
    defaultProps={example as Review} durationInFrames={1}
    calculateMetadata={({ props }) => ({ fps: props.fps, durationInFrames: props.scenes.reduce((a, s) => a + frames(props, s), 0) })} />
);
