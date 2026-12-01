---
name: tuna-hue-screenshots
description: Capture, verify, or publish Tuna Hue screenshots in the Tart VM or record repro videos with click and keyboard overlays. Use for the screenshot proof, fresh-scope probe, or mock-bridge UI captures in this repo.
---

# Tuna Hue screenshots

Run commands from the outer `tuna-hue` repo root on an Apple Silicon Mac with
Tart 2.42.0, Bun, and Xcode. Use the existing prepared guest
(`tuna-hue-screenshots-v1` by default). Read [VM setup](references/vm-setup.md)
only when provisioning or rebuilding the guest or diagnosing a guest problem.

## Choose a run

- `bun run screenshots:proof` stages the launcher screenshots in light and dark.
- `bun run screenshots:proof --all` stages all 20 walkthrough PNGs for inspection.
- `bun run screenshots:proof --fresh-scope` checks whether a clean guest finds
  Hue in global search without forcing the scope. Tuna 0.113 and 0.114 have
  reproduced the failure.
- `bun run screenshots` publishes the validated website PNGs and syncs six
  light captures to `media/screenshots/hue/` in the inner `TunaExtensions`
  repo. Use this when asked to update the screenshots.
- `bun run screenshots:build` builds the `HueExtensionVM` framework by itself.
  This target uses the pinned inner extension sources and the outer VM network
  configuration for the mock bridge.

Inspect the staged captures against the [screenshot inventory](../../../scripts/screenshots/README.md)
and confirm that Tart cleaned up the disposable clones. To mirror existing
website captures, run `bun run sync-screenshots`. Store media goes in the
inner repo's commit. Follow the outer repo's submodule-pin instructions when
committing it.

For a repro video, read [recording](references/recording.md). For an interactive
Mock Hue Bridge or standalone smoke test, read [mock bridge](references/mock-bridge.md).
