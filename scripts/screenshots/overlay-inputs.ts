import { mkdtempSync, rmSync, symlinkSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";

type Input =
  | { at: number; click: [number, number] }
  | { at: number; label: string };

function isInput(value: unknown): value is Input {
  if (typeof value !== "object" || value === null || !("at" in value)) return false;
  if (typeof value.at !== "number" || !Number.isFinite(value.at) || value.at < 0) return false;
  if ("click" in value) {
    return !("label" in value) && Array.isArray(value.click) && value.click.length === 2 &&
      value.click.every((n) => typeof n === "number" && Number.isFinite(n) && n >= 0);
  }
  return "label" in value && typeof value.label === "string" &&
    value.label.trim().length > 0 && !/[\r\n]/.test(value.label);
}

function run(command: string[]) {
  const result = Bun.spawnSync(command, { stdout: "pipe", stderr: "inherit" });
  if (!result.success) throw new Error(`${command[0]} failed (exit ${result.exitCode})`);
  return result.stdout.toString();
}

const [source, events, output, ...extra] = Bun.argv.slice(2);
if (!source || !events || !output || extra.length || resolve(source) === resolve(output)) {
  throw new Error("Usage: bun scripts/screenshots/overlay-inputs.ts INPUT.mp4|CAPTURE.json EVENTS.json OUTPUT.mp4");
}

async function prepareCapture(source: string, temp: string) {
  const capture = await Bun.file(source).json();
  const frames = capture?.data?.frames;
  const durationMs = capture?.data?.stats?.samplingDurationMs;
  if (!capture?.success || !Array.isArray(frames) || !frames.length ||
    !Number.isFinite(durationMs) || durationMs <= 0) {
    throw new Error("Expected successful Peekaboo capture JSON with frames and samplingDurationMs.");
  }

  const entries = ["ffconcat version 1.0"];
  for (const [index, frame] of frames.entries()) {
    const start = frame?.timestampMs;
    const end = frames[index + 1]?.timestampMs ?? durationMs;
    if (typeof frame?.file !== "string" || !/^keep-\d+\.png$/.test(frame.file) ||
      !Number.isFinite(start) || !Number.isFinite(end) || start < 0 ||
      (index === 0 && start !== 0) || end <= start) {
      throw new Error(`Invalid Peekaboo frame at index ${index}.`);
    }

    const name = `capture-${index}.png`;
    symlinkSync(resolve(dirname(source), frame.file), join(temp, name));
    entries.push(`file ${name}`, `duration ${(end - start) / 1000}`);
  }
  // The concat demuxer needs a following frame to honor the last duration.
  entries.push(`file capture-${frames.length - 1}.png`);
  const manifest = join(temp, "capture.ffconcat");
  await Bun.write(manifest, entries.join("\n") + "\n");
  return { manifest, seconds: durationMs / 1000 };
}

const inputs: unknown = await Bun.file(events).json();
if (!Array.isArray(inputs) || inputs.length === 0 || !inputs.every(isInput)) {
  throw new Error("Expected a non-empty array of {at, click: [x, y]} or {at, label} entries.");
}

const temp = mkdtempSync(join(tmpdir(), "hue-input-overlays-"));
try {
  const capture = source.endsWith(".json") ? await prepareCapture(source, temp) : null;
  const command = ["ffmpeg", "-hide_banner", "-loglevel", "error", "-n"];
  command.push(...(capture ? ["-f", "concat", "-i", capture.manifest] : ["-i", source]));
  const filters = capture ? ["[0:v]fps=24[v0]"] : [];
  const font = process.env.HUE_RECORDING_FONT ?? "/System/Library/Fonts/Supplemental/Arial.ttf";

  for (const [index, input] of inputs.entries()) {
    const asset = join(temp, `overlay-${index}.png`);
    const click = "click" in input;
    if (click) {
      run(["magick", "-size", "48x48", "xc:none", "-fill", "none", "-stroke", "#10151d",
        "-strokewidth", "6", "-draw", "circle 24,24 24,5", "-stroke", "#ffba52",
        "-strokewidth", "3", "-draw", "circle 24,24 24,5", asset]);
    } else {
      run(["magick", "-background", "#10151d", "-fill", "white", "-font", font,
        "-pointsize", "26", `label:  ${input.label.replaceAll("%", "%%")}  `,
        "-bordercolor", "#10151d", "-border", "6x7", asset]);
    }

    command.push("-i", asset);
    const x = click ? Math.round(input.click[0]) - 24 : "(main_w-overlay_w)/2";
    const y = click ? Math.round(input.click[1]) - 24 : "main_h-overlay_h-24";
    const end = input.at + (click ? 0.6 : 1.4);
    const previous = index === 0 && !capture ? "[0:v]" : `[v${index}]`;
    filters.push(`${previous}[${index + 1}:v]overlay=x=${x}:y=${y}:enable='between(t,${input.at},${end})'[v${index + 1}]`);
  }

  run([...command, "-filter_complex", filters.join(";"), "-map", `[v${inputs.length}]`,
    "-map", "0:a?", ...(capture ? ["-t", String(capture.seconds)] : []),
    "-c:v", "libx264", "-pix_fmt", "yuv420p", "-movflags", "+faststart", output]);
} finally {
  rmSync(temp, { recursive: true, force: true });
}
