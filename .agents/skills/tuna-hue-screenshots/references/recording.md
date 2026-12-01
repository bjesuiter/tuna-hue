# Record repro videos

Record the actual flow in a disposable clone of the prepared macOS guest.
Use Peekaboo for continuous capture and add click rings and keyboard badges
from the scripted inputs. This lets viewers see which action caused each
change, including accessibility clicks that leave the pointer stationary.

1. In the guest, run a capture probe against the same Peekaboo Bridge and
   capture mode that will record the demo:

   ```sh
   socket="$HOME/Library/Application Support/Peekaboo/bridge.sock"
   peekaboo capture live --bridge-socket "$socket" --mode screen \
     --capture-engine cg --duration 3s --json > capture-check.json
   jq -e '.success and (.data.frames | length > 0)' capture-check.json
   ```

   Inspect the frames listed in `.data.frames[].path`. In the prepared guest,
   approve any macOS screen recording prompt for Peekaboo, then repeat the
   probe in a fresh clone. If Peekaboo reports **Screen Recording permission
   is required**, check **Screen & System Audio Recording** for the capture
   host in the guest and relaunch it. The probe passes when the frames show
   the intended UI without a permission prompt.
2. Start the same capture with enough time for the repro, `--threshold 0`,
   and output redirected to `capture.json`. Drive the repro from a second
   guest session while the capture runs. Type the query and perform the
   clicks. Log the actions you want viewers to see using short labels such
   as `⌘F`, `Type: Hue`, and `Return`. Keep credentials and unrelated input
   out of the recording and labels. Leave a short pause after the final result.
3. Copy `capture.json` and the PNGs listed in `.data.frames[].path` into one
   folder on the host. Create an event JSON file with timestamps in seconds
   from the first captured frame. Use the frame timestamps in `capture.json`
   to align the events with the visible actions. Click coordinates are pixels
   within the captured frame, measured from its top left:

   ```json
   [
     { "at": 1.2, "label": "⌘F" },
     { "at": 2.0, "label": "Type: Hue" },
     { "at": 4.5, "click": [920, 284] }
   ]
   ```

   Run the compositor from the outer repo root with FFmpeg and ImageMagick
   on the host's PATH:

   ```sh
   bun scripts/screenshots/overlay-inputs.ts capture.json inputs.json repro.mp4
   ```

   The compositor uses the frame timestamps to preserve pauses between
   Peekaboo's adaptive samples. It also accepts an existing MP4 as input.
   Watch the exported H.264 MP4 once to verify that each overlay lines up
   with the action and that the result is readable before sharing it.
