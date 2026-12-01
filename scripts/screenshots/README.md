# Website screenshots

The walkthrough uses the PNGs in `packages/website/src/assets/screenshots`.
Each state has two files, such as `03-press-link-button-light.png` and
`03-press-link-button-dark.png`. Both share a number so they sort together.
[`order.txt`](order.txt) defines the sequence, starting with connecting a bridge.
The website shows both appearances, and the repository README uses the light variants.

| Number | State |
| --- | --- |
| 01 | Find **Connect First Hue Bridge** in Tuna |
| 02 | Select **Demo Hue Bridge** and choose **Continue** |
| 03 | Wait for the physical link button after submitting the bridge’s IPv4 address |
| 04 | Confirm the bridge connected |
| 05 | Select **Bedroom** with **Turn On** |
| 06 | Select **Living Room** with **Turn Off** |
| 07 | Open **Enter Hue Bridge IP Address**, which asks for the bridge’s local IPv4 address |
| 08 | Select offline **Kitchen** with **Check Connection** |
| 09 | Open **Manage Hue Bridges** |
| 10 | Confirm disconnecting **Demo Hue Bridge** |

The manual setup FAQ shows captures 07, 03, and 04 in that order. The link-button
prompt and confirmation are shared with the automatic setup walkthrough.

## Run the screenshot workflow

See the [screenshot skill](../../.agents/skills/tuna-hue-screenshots/SKILL.md) for
proof runs and publishing and the [recording skill](../../.agents/skills/tuna-hue-recording/SKILL.md)
for repro videos.

## Prepare the guest once

See [Tart guest setup](../../.agents/skills/tuna-hue-screenshots/references/vm-setup.md) when provisioning or rebuilding the prepared VM.
