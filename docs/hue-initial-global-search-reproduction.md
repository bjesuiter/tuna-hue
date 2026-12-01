# Hue Groups starts outside global search

On the first load of a development installation of Hue Control, Tuna saved
**Hue Groups → In global search** as **None**. The extension declares
`initialGlobalScope: .all` for the `hue.groups` source.

## Reproduce

1. Use a macOS VM where Tuna has never loaded Hue Control. With Tuna quit,
   install the `TunaHue.framework` built by the `HueExtensionVM` target into
   Tuna’s `ExtensionsDev` folder.
2. Launch Tuna and search for `Hue` in Fuzzy Mode before changing any source
   settings.
3. Check **Settings → Sources → Hue Groups → In global search**.

**Expected** — The initial scope is **All**, and **Connect First Hue Bridge**
appears in global search before pairing.

**Observed** — The initial scope is **None**, and **Connect First Hue Bridge**
does not appear. This reproduced in separate VM clones on Tuna **0.113**
(build **2364**) and **0.114** (build **2377**). The Store installation path
was outside this test.

## Automated check

From the root of this repo, with the [prepared screenshot VM](../scripts/screenshots/README.md#prepare-the-guest-once):

```sh
bun run screenshots:proof --fresh-scope
```

The runner checks that the guest has no saved Hue scope before launching Tuna,
then searches for the command without seeding a scope override. The checked-in
runner pins Tuna 0.113. The 0.114 observation came from a separate disposable
clone running the same launcher check with that version.

[Observation on the Hue Control PR](https://github.com/tunaformac/TunaExtensions/pull/13#issuecomment-7306871948)
