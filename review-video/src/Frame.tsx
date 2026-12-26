import React from "react";
import { AbsoluteFill, interpolate, useCurrentFrame, useVideoConfig } from "remotion";
import { C, FONT } from "./theme";
import { Rise } from "./anim";

/** どの場面にも共通の枠：白地、左上に見出し、場面の終わりで薄くなる */
export const Frame: React.FC<{ heading?: string; children: React.ReactNode }> = ({ heading, children }) => {
  const f = useCurrentFrame();
  const { durationInFrames } = useVideoConfig();
  const out = interpolate(f, [durationInFrames - 10, durationInFrames], [1, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp" });
  return (
    <AbsoluteFill style={{ background: C.paper, color: C.ink, fontFamily: FONT, padding: "90px 120px", opacity: out }}>
      {heading && (
        <Rise>
          <div style={{ fontSize: 56, fontWeight: 700, letterSpacing: 1, marginBottom: 48, borderLeft: `8px solid ${C.ink}`, paddingLeft: 28 }}>{heading}</div>
        </Rise>
      )}
      <div style={{ flex: 1, display: "flex", flexDirection: "column" }}>{children}</div>
    </AbsoluteFill>
  );
};
