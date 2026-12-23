import fs from "node:fs";
import path from "node:path";

import { bundle } from "@remotion/bundler";
import { selectComposition, renderMedia } from "@remotion/renderer";

const inputFile = process.env.INPUT_FILE || "/app/input/sample.json";
const outputFile = process.env.OUTPUT_FILE || "/app/output/demo.mp4";

async function main() {
  const inputProps = JSON.parse(fs.readFileSync(inputFile, "utf8"));

  if (
    !inputProps.title ||
    !Array.isArray(inputProps.scenes) ||
    !Number.isFinite(inputProps.duration_seconds) ||
    inputProps.duration_seconds < 1 ||
    inputProps.duration_seconds > 60
  ) {
    throw new Error("Invalid video input");
  }

  for (const scene of inputProps.scenes) {
    if (
      !Number.isFinite(scene.start) ||
      !Number.isFinite(scene.duration) ||
      scene.start < 0 ||
      scene.duration <= 0 ||
      scene.start + scene.duration > inputProps.duration_seconds ||
      typeof scene.voiceover !== "string" ||
      typeof scene.on_screen_text !== "string"
    ) {
      throw new Error("Invalid scene");
    }
  }

  const serveUrl = await bundle({
    entryPoint: path.resolve("/app/src/index.ts"),
    webpackOverride: (config) => config,
  });

  const composition = await selectComposition({
    serveUrl,
    id: "StudioVideo",
    inputProps,
  });

  fs.mkdirSync(path.dirname(outputFile), {
    recursive: true,
  });

  console.log("Rendering:", inputProps.title);
  console.log("Frames:", composition.durationInFrames);

  await renderMedia({
    composition,
    serveUrl,
    codec: "h264",
    outputLocation: outputFile,
    inputProps,
    concurrency: 1,
    chromiumOptions: {
      disableWebSecurity: false,
    },
  });

  console.log("Render completed:", outputFile);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
