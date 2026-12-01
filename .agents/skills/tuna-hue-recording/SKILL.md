---
name: tuna-hue-recording
description: Record and export Tuna Hue repro videos in the Tart screenshot VM with ClickLight click rings and KeyCastr keystrokes.
---

# Record repro videos

Use a disposable clone of the prepared macOS guest. ClickLight displays mouse
clicks and KeyCastr displays typed keys and shortcuts. Their permissions and
display settings are saved in the [VM template](../tuna-hue-screenshots/references/vm-setup.md).

1. Launch both apps in the guest before recording.

   ```sh
   open /Applications/ClickLight.app
   open /Applications/KeyCastr.app
   ```

2. Start a full-screen capture in the guest. Adjust the duration to leave a
   short pause after the final result.

   ```sh
   socket="$HOME/Library/Application Support/Peekaboo/bridge.sock"
   peekaboo capture live --bridge-socket "$socket" --mode screen \
     --capture-engine sckit --duration 35s --idle-fps 5 --active-fps 15 \
     --heartbeat 200ms --threshold 0 --resolution-cap 1600 \
     --path "$PWD/frames" --json > capture.json
   jq -e '.success and (.data.frames | length > 0)' capture.json
   ```

   Drive the repro from a second guest session after the first frame appears.
   Use actual pointer clicks and keystrokes, such as Peekaboo's
   `click --foreground --at` and `press --foreground`. Keep credentials out
   of the capture. If a permission prompt appears, resolve it in the prepared
   template and retry in a fresh clone.

3. Copy `capture.json` and the `frames/` directory to the same folder on the
   host. Run the following in that folder with jq and FFmpeg. The frame
   timestamps preserve the timing of the overlays and pauses.

   ```sh
   jq -r '
     .data.frames as $frames |
     .data.stats.samplingDurationMs as $duration |
     "ffconcat version 1.0",
     (range(0; $frames | length) as $i |
       "file frames/\($frames[$i].file)",
       "duration \((($frames[$i + 1].timestampMs // $duration) - $frames[$i].timestampMs) / 1000)"),
     "file frames/\($frames[-1].file)"
   ' capture.json > capture.ffconcat
   ffmpeg -f concat -safe 0 -i capture.ffconcat -vf fps=30 \
     -c:v libx264 -pix_fmt yuv420p -movflags +faststart repro.mp4
   ```

   Watch the exported video and check that the click rings and keystrokes are
   visible at the relevant actions.
