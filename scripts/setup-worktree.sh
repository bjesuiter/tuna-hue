#!/usr/bin/env bash
set -euo pipefail

root=$(git rev-parse --show-toplevel)
cd "$root"

git_dir=$(git rev-parse --absolute-git-dir)
common_dir=$(git rev-parse --path-format=absolute --git-common-dir)
if [[ "$git_dir" == "$common_dir" ]]; then
  exit 0
fi

entry=$(git ls-tree HEAD -- TunaExtensions)
if [[ "$entry" != "160000 "* ]]; then
  exit 0
fi

if outer_branch=$(git symbolic-ref --quiet --short HEAD); then
  inner_branch="worktree/$outer_branch"
else
  inner_branch="worktree-detached/${root##*/}"
fi

if [[ ! -e TunaExtensions/.git ]]; then
  if [[ -n "$(git diff --cached --name-only -- TunaExtensions)" ]]; then
    echo "TunaExtensions has a staged pin change. Inspect it before initializing the submodule." >&2
    exit 1
  fi
  git submodule update --init --checkout -- TunaExtensions
fi

if [[ "$(git -C TunaExtensions rev-parse --show-superproject-working-tree)" != "$root" ]]; then
  echo "TunaExtensions is not the submodule checkout for $root." >&2
  exit 1
fi

if current_branch=$(git -C TunaExtensions symbolic-ref --quiet --short HEAD); then
  if [[ "$current_branch" == "$inner_branch" ]]; then
    exit 0
  fi
  echo "TunaExtensions already has branch $current_branch checked out. Expected $inner_branch." >&2
  exit 1
fi

pin=$(git rev-parse HEAD:TunaExtensions)
inner_head=$(git -C TunaExtensions rev-parse HEAD)
inner_status=$(git -C TunaExtensions status --porcelain)
if [[ "$inner_head" != "$pin" || -n "$inner_status" ]]; then
  echo "TunaExtensions has local work or differs from the outer pin. Inspect it before creating $inner_branch." >&2
  exit 1
fi

git -C TunaExtensions switch --create "$inner_branch" "$pin"
