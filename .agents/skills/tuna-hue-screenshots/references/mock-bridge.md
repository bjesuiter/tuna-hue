# Mock bridge for smoke tests

The mock is the [`@tuna-hue/hue-mock` workspace](../../../../packages/hue-mock/package.json).
Run these commands from the repo root on a machine with Bun and OpenSSL.

```sh
bun --filter @tuna-hue/hue-mock smoke-test
bun --filter @tuna-hue/hue-mock start
```

The smoke test starts its own server on an available loopback port and checks
HTTPS, discovery, pairing, authentication, and a power update.

To run the mock in a guest without the repo, copy
[`server.ts`](../../../../packages/hue-mock/server.ts) into the guest.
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
