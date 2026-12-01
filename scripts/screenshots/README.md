# Website screenshots

The walkthrough uses the PNGs in `packages/website/src/assets/screenshots`.
Each state has two files, such as `03-press-link-button-light.png` and
`03-press-link-button-dark.png`. Both share a number so they sort together.
[`order.txt`](order.txt) defines the sequence, starting with connecting a bridge.
The walkthrough and repository README display the light variants.

After publishing the website PNGs, `bun run screenshots` mirrors the six light
walkthrough captures into `media/screenshots/hue/` in the inner `TunaExtensions`
repo for the store listing. Run `bun run sync-screenshots` from the outer repo to sync existing
captures. Commit the copied PNGs in the inner repo so the store uploader can
pick them up.

| Number | State |
| --- | --- |
| 01 | Find **Connect First Hue Bridge** in Tuna |
| 02 | Select **Demo Hue Bridge** and choose **Continue** |
| 03 | Wait for the physical link button |
| 04 | Confirm the bridge connected |
| 05 | Select **Bedroom** with **Turn On** |
| 06 | Select **Living Room** with **Turn Off** |
| 07 | Open the blank manual connection form |
| 08 | Select offline **Kitchen** with **Check Connection** |
| 09 | Open **Manage Hue Bridges** |
| 10 | Confirm disconnecting **Demo Hue Bridge** |

## Regenerate the screenshots

On an Apple Silicon Mac with Tart 2.42.0, Bun and Xcode, run this from the
repository root after preparing the guest below.

```sh
bun run screenshots
```

The command builds the outer repo's `HueExtensionVM` target in the
[`TunaHueLocalDev` project](../local-extension/TunaHueLocalDev.xcodeproj/project.pbxproj) once. It uses
the pinned inner `TunaExtensions` repo's Swift sources, icon, Info.plist
and TunaKit lockfile. The target compiles the outer repo's
`HueVMNetwork.swift` for the loopback discovery endpoint and guest test CA.
The store build uses the inner repo's production network configuration.
Run `bun run screenshots:build` to build the VM framework on its own.

The runner captures all ten states
in light appearance, then repeats in a fresh clone in dark appearance. Each
clone starts with an unpaired mock bridge and verifies the selected appearance
in System Settings before launching Tuna. After removing the clones, the
command checks all 20 filenames and PNG dimensions before atomically
exchanging the screenshot directory.

Use `bun run screenshots:proof` to stage both launcher captures, or
`bun run screenshots:proof --all` to stage all 20 raw captures for inspection.

Run `bun run screenshots:proof --fresh-scope` to test whether a newly loaded
Hue catalog appears in global search using its declared default. This checks
one light guest without applying the scope override used for screenshots.
Tuna 0.113 and 0.114 seed the catalog as None on first launch, so the probe
currently fails on those versions.

## Record repro videos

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

## Prepare the guest once

1. Start with this pinned vanilla [Tart macOS Tahoe image](https://tart.run/quick-start/).
   Keep the prepared local VM as a frozen versioned image.

   ```sh
   export TART_NO_AUTO_PRUNE=1
   tart clone ghcr.io/cirruslabs/macos-tahoe-vanilla@sha256:eeec54bfe1f076e27786c5d92b89187a05b1d109b5071eb2dcdf02d596e34640 tuna-hue-screenshots-v1
   tart set tuna-hue-screenshots-v1 --display 1600x1000pt --no-display-refit
   tart run tuna-hue-screenshots-v1
   ```

2. Use a dedicated account. Enable automatic login to its desktop and disable
   the screen saver, display sleep and lock on idle. Use English (US), the US
   input source, Light appearance, a fixed wallpaper and the base
   image's system fonts. Verify one display at 1600 × 1000 logical points at
   2×. Run Tart with a Retina main display on the host. Keep these settings,
   installed apps and the guest OS build fixed, and disable automatic macOS updates.
3. Download [Tuna](https://tunaformac.com/download/latest) and confirm the
   signed app is **0.113**, build **2364**, before copying it to
   `/Applications/Tuna.app`. Save this release archive for future guest rebuilds.
   The ZIP SHA-256 is
   `bf134fadc58006c08db32ae89fc66e0a462a2663e74014cefcbe71a14373182f`.
   Complete onboarding, turn off automatic updates and choose the Default
   theme with animations disabled. Update the baked release only when
   explicitly requested. The script opens the search through
   [Tuna's URL scheme](https://tunaformac.com/docs/url-schemes).

   ```sh
   /usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' Tuna.app/Contents/Info.plist
   /usr/libexec/PlistBuddy -c 'Print CFBundleVersion' Tuna.app/Contents/Info.plist
   codesign --verify --deep --strict Tuna.app
   ```

   Leave Tuna quit with empty Hue pairing state. Keep Tuna's ExtensionsDev
   folder free of the Hue extension. The runner installs it and starts fresh
   mock bridge state on every clone.
4. Install signed [Peekaboo 4.9.9](https://github.com/openclaw/Peekaboo/releases/tag/v4.9.9)
   using the matching app and CLI archives. Put the app in `/Applications` and
   the CLI with its companion files on the guest's PATH. Install `jq`. Open the
   Peekaboo app, complete onboarding and add it to the guest account's Login
   Items. In System Settings under Privacy & Security, grant the app
   **Accessibility** and **Screen & System Audio Recording**. Relaunch it,
   then check the app's Bridge socket. The grant must apply to the Bridge host
   that performs the capture and input.

   ```sh
   socket="$HOME/Library/Application Support/Peekaboo/bridge.sock"
   peekaboo permissions status --bridge-socket "$socket" --json
   peekaboo see --bridge-socket "$socket" --mode screen --no-elements --path /tmp/peekaboo-check.png
   ```

5. In the guest, enable Remote Login and add the host's SSH public key to the
   guest account's `~/.ssh/authorized_keys`. Read the guest's public host key
   from `/etc/ssh/ssh_host_ed25519_key.pub` at its trusted console. On the host,
   store the key as a known-hosts line with the alias
   `tuna-hue-screenshots` followed by the key type and key data in
   `~/.local/state/tuna-hue-screenshots/known_hosts`. The command verifies the
   guest key even when the clone receives a different IP. It uses the private
   key at `~/.local/state/tuna-hue-screenshots/id_ed25519` if present and falls
   back to the host's SSH agent or default SSH identity. To use another key,
   set `TUNA_HUE_SCREENSHOT_SSH_KEY` to its path.
6. Verify the dedicated guest account can run the mock with noninteractive
   `sudo` to bind guest loopback port 443. The runner copies Bun from the host
   and uses the guest's OpenSSL to generate a fresh certificate.
7. Shut down the prepared VM. Future runs clone that image. If you prepared it
   under a different name, set `TUNA_HUE_SCREENSHOT_VM` to its versioned local
   name or an OCI reference pinned by digest. Set `TUNA_HUE_SCREENSHOT_USER`
   if the guest account is other than `admin`. Optional overrides
   `TUNA_HUE_SCREENSHOT_HOST_KEYS` and `TART_BIN` select the host's known-hosts
   file and Tart executable.

## Mock bridge for smoke tests

The mock is the [`@tuna-hue/hue-mock` workspace](../../packages/hue-mock/package.json).
Run these commands from the repo root on a machine with Bun and OpenSSL.

```sh
bun --filter @tuna-hue/hue-mock smoke-test
bun --filter @tuna-hue/hue-mock start
```

The smoke test starts its own server on an available loopback port and checks
HTTPS, discovery, pairing, authentication, and a power update.

To run the mock in a guest without the repo, copy
[`server.ts`](../../packages/hue-mock/server.ts) into the guest.
The server listens on `127.0.0.1:443`, the port the extension uses. If the
guest restricts that port, run `sudo "$(command -v bun)" server.ts`.

```sh
bun server.ts
```

For interactive testing, install the VM framework in the guest's
`ExtensionsDev` folder, quit Tuna, and launch it with the mock CA path.
The VM build discovers the direct mock server at
`https://127.0.0.1/__mock/discovery`.

```sh
open -a Tuna \
  --env "TUNA_HUE_DISCOVERY_CA_PEM=$bridge_ca"
```

Set `bridge_ca` to the CA PEM path printed by the mock. After choosing
**Continue** in Tuna, simulate the physical link button.

```sh
curl --fail --cacert "$bridge_ca" -X POST https://127.0.0.1/__mock/link-button
```

For manual pairing, enter address `127.0.0.1`, bridge ID `001788fffe000001`
and application key `tuna-hue-demo-key`. The server starts with **Bedroom**
off, **Living Room** on, and **Kitchen** offline. It generates a new CA on
every restart, so relaunch Tuna with the new CA path. On a persistent guest,
disconnect the mock before stopping it.

### Named mock URL with Portless

In the guest, start the mock on a high port and leave it running. Portless
needs Node.js 24 or later.

```sh
MOCK_HUE_PORT=18443 bun server.ts
```

In a second guest terminal, use the certificate and private key **paths**
printed by the mock. Portless serves that certificate on port 443 so Tuna can
verify the same bridge ID and CA it uses for a direct connection.

```sh
export PORTLESS_STATE_DIR="$HOME/.local/state/tuna-hue-portless"
npx --yes portless@0.18.1 proxy start --cert "$bridge_cert" --key "$bridge_key"
npx --yes portless@0.18.1 alias hue-bridge 18443 --upstream https
curl --fail --cacert "$bridge_ca" https://hue-bridge.localhost/api/config
```

Set `bridge_cert`, `bridge_key`, and `bridge_ca` to the printed bridge
certificate, private key file, and CA PEM paths. Launch Tuna with the CA path
as above. In the manual pairing form, use `hue-bridge.localhost` as the bridge
address and enter the same bridge ID and application key. Portless may request administrator access to bind
port 443 and sync the name for macOS's resolver.

Stop the proxy with `npx --yes portless@0.18.1 proxy stop` from the same
terminal, then stop the mock. Restart both together when the mock generates a
fresh certificate.

## Verification

Use the proof mode to inspect the window captures from a fresh clone. Compare
`tart list --format json` before and after to verify clone cleanup.

For the failure case, set `TUNA_HUE_SCREENSHOT_HOST_KEYS` to a nonexistent
file. With a prepared VM present, the run should fail after cloning, report the
host-key check, remove its clone and leave the original PNGs byte-for-byte
identical. Use `shasum -a 256 packages/website/src/assets/screenshots/*.png` to
compare the original files before and after.
