import React from "react";
import { Composition } from "remotion";
import { StudioVideo } from "./Video";

const defaultProps = {
  title: "OpenSource Content Studio",
  duration_seconds: 10,
  scenes: [
    {
      start: 0,
      duration: 10,
      voiceover: "Welcome to OpenSource Content Studio",
      on_screen_text: "OpenSource Content Studio",
      visual_description: "Introduction",
    },
  ],
};

export const RemotionRoot: React.FC = () => {
  return (
    <Composition
      id="StudioVideo"
      component={StudioVideo}
      fps={30}
      width={720}
      height={1280}
      durationInFrames={300}
      defaultProps={defaultProps}
      calculateMetadata={({ props }) => {
        const seconds = Math.max(
          1,
          Math.min(60, Number(props.duration_seconds) || 10),
        );

        return {
          durationInFrames: Math.ceil(seconds * 30),
        };
      }}
    />
  );
};
