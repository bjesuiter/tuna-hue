#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
framework="$repo_dir/build/hue-local-dev/Build/Products/Release/TunaHueDev.framework"
tuna_dir="$HOME/Library/Application Support/Tuna"
dev_dir="$tuna_dir/ExtensionsDev"
destination="$dev_dir/TunaHueDev.framework"

if [[ ! -d "$framework" ]]; then
  printf 'TunaHueDev.framework is missing. Run bun run build:plugin first.\n' >&2
  exit 1
fi

mkdir -p "$dev_dir"
staging="$(mktemp -d "$tuna_dir/.hue-dev-install.XXXXXXXX")"
previous="$staging/previous.framework"

cleanup() {
  if [[ -e "$previous" && ! -e "$destination" ]] && ! mv "$previous" "$destination"; then
    printf 'Previous framework saved at %s\n' "$previous" >&2
    return
  fi
  rm -rf -- "$staging"
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
ditto "$framework" "$staging/TunaHueDev.framework"
/usr/bin/codesign --verify --strict "$staging/TunaHueDev.framework"

osascript <<'APPLESCRIPT'
if application id "com.brnbw.Tuna" is running then
  with timeout of 15 seconds
    tell application id "com.brnbw.Tuna" to quit
  end timeout
  repeat 50 times
    if not (application id "com.brnbw.Tuna" is running) then return
    delay 0.2
  end repeat
  error "Tuna did not quit. Quit it manually and reopen it to load the installed extension."
end if
APPLESCRIPT

if [[ -e "$destination" ]]; then
  mv "$destination" "$previous"
fi
mv "$staging/TunaHueDev.framework" "$destination"

open -b com.brnbw.Tuna
printf 'Installed TunaHueDev.framework and reopened Tuna.\n'
