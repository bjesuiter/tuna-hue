# Prepare the guest once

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
7. Install [ClickLight 0.17.0](https://github.com/aurorascharff/ClickLight/releases/tag/v0.17.0)
   and [KeyCastr 0.11.1](https://github.com/keycastr/keycastr/releases/tag/v0.11.1)
   in `/Applications`. Launch both apps and grant ClickLight **Accessibility**
   and KeyCastr **Input Monitoring** in Privacy & Security. Relaunch both apps
   after granting access. Set ClickLight's ring size to 85 and duration to 1.2
   seconds. Set KeyCastr to **All Keys** with font size 33 and mouse events
   set to **None**. Turn off automatic update checks and KeyCastr's
   **Show preferences at launch**. Quit both apps before shutting down the
   template. Launch them manually for [recording](../../tuna-hue-recording/SKILL.md).
8. Shut down the prepared VM. Future runs clone that image. If you prepared it
   under a different name, set `TUNA_HUE_SCREENSHOT_VM` to its versioned local
   name or an OCI reference pinned by digest. Set `TUNA_HUE_SCREENSHOT_USER`
   if the guest account is other than `admin`. Optional overrides
   `TUNA_HUE_SCREENSHOT_HOST_KEYS` and `TART_BIN` select the host's known-hosts
   file and Tart executable.

## Verify guest setup

Use the proof mode to inspect the window captures from a fresh clone. Compare
`tart list --format json` before and after to verify clone cleanup.

For the failure case, set `TUNA_HUE_SCREENSHOT_HOST_KEYS` to a nonexistent
file. With a prepared VM present, the run should fail after cloning, report the
host-key check, remove its clone and leave the original PNGs byte-for-byte
identical. Use `shasum -a 256 packages/website/src/assets/screenshots/*.png` to
compare the original files before and after.
