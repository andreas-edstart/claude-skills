---
name: cleanup
description: Free disk space by removing scratch worktrees, worktrees whose PRs are merged or closed, and worktrees with no commits of their own. Use when the disk fills, a build dies on "No space left on device", or when asked to clean up worktrees.
---

# Cleanup

1. Run `git fetch --prune origin`, then list the worktrees (`git worktree list --porcelain`) and every PR's state (`gh pr list --state all --json number,state,headRefName`), matched on the branch name.
2. Remove:
   - scratch worktrees a session made for itself, such as a detached checkout made to run a proving test
   - worktrees whose branch has PRs and all of them are merged or closed
   - worktrees whose branch has no commit of its own, uncommitted changes or not: its tip is already on master (`git merge-base --is-ancestor <branch> origin/master`)
3. Keep everything else: the main checkout, a branch with an open PR, a branch with no PR that has commits not on master (live local work, pushed or not), a detached worktree with commits on no branch, and these, which I've asked to keep:
   - `custody-manual`
   Never cut on creation date. That once removed `custody-manual`, and it had to be recreated.
4. Before removing a worktree, check nothing is using it, as its own step: no process with its working directory in it (`lsof -d cwd -Fn | grep -F <dir>`) and none with it in its command line (`pgrep -fl <dir>`). A Claude session shows only in the first: its working directory isn't in its command line. Keep a worktree in use, and say which session or process holds it.
5. Back up what git won't keep:
   - uncommitted changes, untracked files included: `git add -A -N && git diff HEAD --binary > /Users/me/work/platform/worktrees/backups/<worktree>.patch`
   - its `tasks/` folder, which the global gitignore leaves out of that diff: `cp -R tasks /Users/me/work/platform/worktrees/backups/<worktree>-tasks`
6. Remove with `rm -rf <dir>`, then `git worktree prune`. `git worktree remove --force` fails on build output. Leave branches and the shared Gradle caches alone.
7. If a disk-full crash left a kept worktree's Gradle broken, run `./gradlew --stop` there and delete `servers/.gradle` and `servers/buildSrc/.gradle`.
8. Report what was removed (with each PR's state), what was kept and why, which backups were written, and free space before and after.
