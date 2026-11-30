#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/../.."
signing=()
if [[ -n "${TUNA_DEVELOPMENT_TEAM:-}" ]]; then
  signing+=(DEVELOPMENT_TEAM="$TUNA_DEVELOPMENT_TEAM")
fi
if [[ -n "${TUNA_CODE_SIGN_IDENTITY:-}" ]]; then
  signing+=(CODE_SIGN_IDENTITY="$TUNA_CODE_SIGN_IDENTITY")
fi

exec TunaExtensions/scripts/run-xcodebuild build \
  -project scripts/screenshots/HueExtensionVM.xcodeproj \
  -scheme HueExtensionVM -configuration Release \
  -destination 'platform=macOS,arch=arm64' -derivedDataPath build/hue-screenshot-vm \
  -onlyUsePackageVersionsFromResolvedFile \
  "${signing[@]}"
