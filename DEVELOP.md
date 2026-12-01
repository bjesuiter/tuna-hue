# Developing Tuna Hue Control

## Install Dev

Requires macOS 15 or later, Tuna 0.113 or later with a compatible TunaKit, and Xcode. From the outer `tuna-hue` repository root, build and install **Hue Control Dev** into Tuna’s developer extensions folder.

```sh
bun run install-dev
```

The outer repo’s [TunaHueLocalDev Xcode project](scripts/local-extension/TunaHueLocalDev.xcodeproj/project.pbxproj) builds the `HueExtensionDev` target from the pinned inner `TunaExtensions` sources and uses real Hue bridges. Its bundle ID is `de.bjesuiter.tuna.hue.dev`. Dev has its own catalog IDs and bridge pairing, so you can use it alongside LocalProd or Store.

The install command restarts Tuna. To build without installing, run `bun run build:plugin`. For local Apple Development signing, set `TUNA_DEVELOPMENT_TEAM` and `TUNA_CODE_SIGN_IDENTITY` in the outer repo’s ignored `.env.local`. Use your team ID and the certificate SHA-1 from `security find-identity -v -p codesigning`. Tuna supplies the TunaKit framework at runtime. [Tuna extension development guide](https://tunaformac.com/docs/building-an-extension#step-4-run-it)

After restarting, search for **Connect First Hue Bridge (Dev)** to pair your first bridge. To edit, test, or remove a saved connection, browse **Hue Bridges Dev** and run **Manage Hue Bridges (Dev)**. The same connections appear under **Tuna Settings → Sources → Hue Control Dev → Connections**. Re-pair bridges from earlier Dev builds or enter their existing keys in Connections.

## Install LocalProd

**LocalProd** is the Release build from the inner `TunaExtensions` repo, signed with your local Apple Development identity. **Store** is the version published through the Tuna Store. Both use the bundle ID `com.brnbw.tuna.plugins.hue`.

With the signing variables set in the outer repo’s `.env.local`, run this from the outer repo root, then quit and reopen Tuna.

```sh
bun --env-file=.env.local exec 'DEV_BUNDLE_SIGN_IDENTITY="$TUNA_CODE_SIGN_IDENTITY" TunaExtensions/scripts/tuna-extension install --scheme HueExtension --release'
```

## Package a release for review

With Xcode and a compatible Tuna release installed, run `security find-identity -v -p codesigning` to find your Apple Development identity. Supply its team ID and SHA-1 from the repository root.

```sh
TUNA_DEVELOPMENT_TEAM=YOUR_TEAM_ID \
TUNA_CODE_SIGN_IDENTITY=YOUR_IDENTITY_SHA1 \
bun run package:plugin
```

The command uses the inner `TunaExtensions` repo’s packager to build the signed Release framework and writes the review archive to `TunaExtensions/dist/store/`. Set `TUNA_BINARY` if Tuna is installed outside the default search locations. Tuna’s maintainer handles store signing and publication. [Tuna distribution guide](https://tunaformac.com/docs/extension-distribution)

## Bridge integration

Tuna Hue Control uses the local Hue CLIP v2 API for rooms, zones, and their grouped lights. It reads group power and device connectivity on catalog scans. **Check Connection** refreshes the selected offline group from its bridge and updates the available actions.

TunaKit stores each bridge connection and keeps its application key in macOS Keychain. It verifies the bridge certificate against the Hue CA and bridge ID. If a saved address stops responding, the extension looks for an updated address with the same bridge ID and uses it for the current Tuna session. Edit the address in Connections to keep it across restarts. A scan can still load groups from other bridges when one bridge is unavailable. Check the **Hue Rooms and Zones** catalog diagnostics for scan status.

## Add an existing application key

Use this procedure if you need a key to enter in **Connections → Add Bridge**. Get the bridge’s local IPv4 address and full 16-character hexadecimal bridge ID from the [Hue discovery service](https://discovery.meethue.com) while on the same network.

Have the Hue root CA PEM file available for the command below. The extension verifies bridge certificates using its bundled Hue roots. [Philips Hue HTTPS guidance](https://developers.meethue.com/develop/application-design-guidance/using-https/)

To create a key, set the shell variables to your bridge details, press the physical link button, then run:

```sh
bridge_ip='192.168.1.50'
bridge_id='001788fffe000000'
hue_ca="$HOME/Downloads/hue-ca.pem"

/usr/bin/curl --silent --show-error --fail --noproxy '*' \
  --cacert "$hue_ca" --resolve "$bridge_id:443:$bridge_ip" \
  -H 'Content-Type: application/json' --data '{"devicetype":"tuna-hue#mac"}' \
  "https://$bridge_id/api"
```

Copy the returned `success.username` into the **Application Key** field and save the connection. In **Hue Bridges**, run **Verify Hue Bridge**. In the Dev build, use **Hue Bridges Dev → Verify Hue Bridge (Dev)**. Confirm the bridge shown. If the bridge reports that the link button was not pressed, press it again immediately before retrying. [Philips Hue pairing guide](https://developers.meethue.com/develop/get-started-2/)

## Marketing site

With `bgproc` installed, run `bun install` and then `bun run dev` from the
repository root. Open `http://localhost:4321/tuna-hue/`. Run
`bgproc stop -n tuna-hue-website` to stop the server. The static build command is `bun run build`,
which writes to `packages/website/dist`. Run `bun run preview` to serve that build
locally. The Astro config uses the repository GitHub Pages path.

The build renders the link preview image `og.png` from
`packages/website/og-image/og.html` with [Takumi](https://takumi.kane.tw)
(`src/pages/og.png.ts`). Open `og.html` in a browser to edit the design, and check
the result at `http://localhost:4321/tuna-hue/og.png`. Takumi supports a subset of
browser CSS and only the fonts the route passes to it (Geist and Geist Mono).

## Website screenshots

See the [screenshot inventory](scripts/screenshots/README.md) and the
[repo-local screenshot skill](.agents/skills/tuna-hue-screenshots/SKILL.md).
