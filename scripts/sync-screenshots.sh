#!/bin/bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_dir="$repo_dir/packages/website/src/assets/screenshots"
extension_repo="$repo_dir/TunaExtensions"
destination="$extension_repo/media/screenshots/hue"

if [[ ! -e "$extension_repo/.git" || ! -d "$extension_repo/HueExtension" ]]; then
  echo "Check out the TunaExtensions submodule with HueExtension before syncing screenshots." >&2
  exit 1
fi

screenshots=(
  01-find-hue-command-light.png
  02-choose-bridge-light.png
  03-press-link-button-light.png
  04-bridge-connected-light.png
  05-turn-on-light.png
  06-turn-off-light.png
)
staging="$(mktemp -d)"
trap 'rm -rf -- "$staging"' EXIT
for screenshot in "${screenshots[@]}"; do
  cp "$source_dir/$screenshot" "$staging/"
done

mkdir -p "$destination"
rsync -r --checksum --delete --include='/*.png' --exclude='*' "$staging/" "$destination/"
printf 'Synced %s screenshots to TunaExtensions/media/screenshots/hue\n' "${#screenshots[@]}"
