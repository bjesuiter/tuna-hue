# TunaExtensions submodule workflow

## Identify the checkout

Run these checks from the active outer `tuna-hue` checkout. Each outer worktree has its own inner working directory and can have its own inner Git directory. Before coordinating two threads, compare their actual paths and Git directories.

```sh
git rev-parse --show-toplevel
git status --short --branch
git rev-parse HEAD:TunaExtensions
git submodule status -- TunaExtensions
# After the submodule is initialized
git -C TunaExtensions rev-parse --show-toplevel --absolute-git-dir HEAD
git -C TunaExtensions status --short --branch
```

T3 runs branch setup before installing dependencies. For a worktree created outside T3, run `bash scripts/setup-worktree.sh` from that worktree. It creates `worktree/<outer-branch>` in the inner checkout at the outer pin. For a detached outer worktree it uses `worktree-detached/<worktree-directory>`. The helper preserves an existing task branch, including any commits beyond the pin.

Use separate outer worktrees for independent edits. When two threads share an inner checkout, inspect the combined diff and coordinate staging there. For distinct inner checkouts, identify the exact source SHA. Fetch from the checkout path for unpublished work or from the fork for published work.

After an outer pull or merge, compare the recorded pin with inner `HEAD`. For a clean checkout that only needs the recorded revision, use `git submodule update --init --checkout -- TunaExtensions`. Checkout mode can detach inner `HEAD`. For an active task branch, keep the branch and integrate the intended base explicitly. If a merge reports a gitlink conflict, inspect both candidate SHAs and their inner history before choosing or merging them. Stage the tested result with `git add -- TunaExtensions`.

## Inner branches and remotes

- **`main`** is a local mirror of `tunaformac/TunaExtensions` `main`. On a clean inner `main`, pull that repository's `main` explicitly with `--ff-only` and verify that local `HEAD` equals the fetched tip. A checkout can lack an `upstream` remote, so the upstream URL is also a valid fetch source. If local `main` is ahead or diverged, preserve it and report the mismatch. Never push to `refs/heads/main` in the inner repo, including on the fork.
- **Update branch.** The user chooses its name and creates it when ready to commit extension updates. It is the integration branch for Hue changes and the fork's head branch for PRs into upstream `main`. If there is no designated update branch when integration is requested, ask for its name. For authorized pushes, name the destination branch explicitly.
- **Worktree branch.** Commit each task on its own inner branch. If the task advances the inner revision, commit the corresponding outer pin. Inspect the staged change with `git diff --cached --submodule=log -- TunaExtensions`. Publish a task branch when needed to make an outer topic branch's pins available to others.

## Integrate a worktree into outer main

1. Inspect both branches and the outer diff. For outer-only work, integrate it while preserving the current outer main pin.
2. For inner changes, record the worktree branch's tested tip and confirm the outer topic pin matches it. Fetch the latest designated update branch into a clean inner checkout. Merge the recorded tip into that update branch. Resolve conflicts in the inner repo and run the relevant extension checks on the combined revision.
3. Push the update branch to the fork with an explicit destination. If the push is rejected because the remote moved, fetch and integrate the new tip before retrying. Record the published update head.
4. Integrate the outer topic into the latest outer `main` with that exact update head as the final gitlink. Resolve any pin conflict to that tested integration SHA. Verify `git rev-parse HEAD:TunaExtensions` matches it and matches the inner checkout used to test the combined result.
5. Before pushing outer `main`, verify the fork URL in `.gitmodules` provides every new gitlink in the outgoing history, including intermediate topic pins introduced by a merge. A freshly fetched fork branch containing a pin or an explicit fetch of that SHA in an empty checkout can verify availability. `git push --recurse-submodules=check` is an additional check across configured remotes. Report the published update head and resulting outer commit separately.

## Rebase, upstream merge, and cleanup

- Before rebasing or deleting a published inner branch, check whether outer history pins commits it is the only ref preserving. Keep a durable fork branch or tag for any snapshots that must remain reproducible.
- After an upstream squash merge, verify the upstream result before moving the pin. Fast-forward local inner `main` from upstream. If a new upstream SHA needs to be pinned and is missing from the configured fork, publish it on a non-`main` branch or tag with authorization, then verify availability.
- Before removing an outer worktree, use the `jb-worktree` completion checks and inspect **both** checkouts. Confirm the outer changes are integrated and the inner commits are reachable from surviving refs. Inspect ignored files as well as tracked and untracked changes, and preserve local configuration that is still needed. Git may require `git worktree remove --force` for a worktree containing a submodule. Use it only for requested cleanup after those checks pass. Verify the worktree is gone before settling the T3 thread.
