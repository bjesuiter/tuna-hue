#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/../.."

case "${1:-}" in
  dev)
    scheme=HueExtensionDev
    arch=$(uname -m)
    derived_data=build/hue-local-dev
    ;;
  vm)
    scheme=HueExtensionVM
    arch=arm64
    derived_data=build/hue-screenshot-vm
    ;;
  *)
    printf 'Usage: %s dev|vm\n' "$0" >&2
    exit 64
    ;;
esac

set --
if [[ -n "${TUNA_DEVELOPMENT_TEAM:-}" ]]; then
  set -- "$@" DEVELOPMENT_TEAM="$TUNA_DEVELOPMENT_TEAM"
fi
if [[ -n "${TUNA_CODE_SIGN_IDENTITY:-}" ]]; then
  set -- "$@" CODE_SIGN_IDENTITY="$TUNA_CODE_SIGN_IDENTITY"
fi

exec TunaExtensions/scripts/run-xcodebuild build \
  -project scripts/local-extension/TunaHueLocalDev.xcodeproj \
  -scheme "$scheme" -configuration Release \
  -destination "platform=macOS,arch=$arch" -derivedDataPath "$derived_data" \
  -onlyUsePackageVersionsFromResolvedFile \
  "$@"
