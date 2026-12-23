import React from "react";
import {
  AbsoluteFill,
  interpolate,
  useCurrentFrame,
  useVideoConfig,
} from "remotion";

type Scene = {
  start: number;
  duration: number;
  voiceover: string;
  on_screen_text: string;
  visual_description: string;
};

type VideoProps = {
  title: string;
  duration_seconds: number;
  scenes: Scene[];
};

export const StudioVideo: React.FC<VideoProps> = ({ title, scenes }) => {
  const frame = useCurrentFrame();
  const { fps } = useVideoConfig();

  const currentTime = frame / fps;

  const currentScene = scenes.find(
    (scene) =>
      currentTime >= scene.start && currentTime < scene.start + scene.duration,
  );

  if (!currentScene) {
    return <AbsoluteFill style={{ backgroundColor: "#0f172a" }} />;
  }

  const sceneFrame = frame - currentScene.start * fps;

  const opacity = interpolate(sceneFrame, [0, 12], [0, 1], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  const translateY = interpolate(sceneFrame, [0, 15], [50, 0], {
    extrapolateLeft: "clamp",
    extrapolateRight: "clamp",
  });

  return (
    <AbsoluteFill
      style={{
        background: "linear-gradient(160deg, #020617, #172554, #1e40af)",
        color: "#ffffff",
        fontFamily: "Arial, sans-serif",
        padding: 64,
        justifyContent: "space-between",
      }}
    >
      <div
        style={{
          fontSize: 24,
          fontWeight: 700,
          color: "#93c5fd",
        }}
      >
        OPEN SOURCE CONTENT STUDIO
      </div>

      <div
        style={{
          opacity,
          transform: `translateY(${translateY}px)`,
        }}
      >
        <h1
          style={{
            fontSize: 54,
            lineHeight: 1.2,
            fontWeight: 800,
            overflowWrap: "anywhere",
          }}
        >
          {currentScene.on_screen_text || title}
        </h1>

        <p
          style={{
            fontSize: 31,
            lineHeight: 1.45,
            marginTop: 40,
            color: "#e2e8f0",
            overflowWrap: "anywhere",
          }}
        >
          {currentScene.voiceover}
        </p>
      </div>

      <div
        style={{
          fontSize: 22,
          color: "#94a3b8",
        }}
      >
        {Math.floor(currentTime)}s
      </div>
    </AbsoluteFill>
  );
};
