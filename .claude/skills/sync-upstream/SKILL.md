---
name: sync-upstream
description: Update the fork from upstream and shrink rob-changes to the
  smallest set of patches. Drops each fork patch that upstream now covers,
  and replaces a partly covered patch with a new one holding only what
  upstream still lacks. Rebases feature branches onto the result. Invoke
  with /sync-upstream, or /sync-upstream continue after committing new
  patches.
---

# Sync with upstream

Read AGENTS.md for the branch layout first.

The goal is the smallest diff between `rob-changes` and `upstream/main`.
Every fork patch is either kept as it is, dropped because upstream does
the same thing, or replaced by a new patch with only the part upstream
lacks.

## Git rules

- Rebasing and cherry-picking the developer's existing commits is
  allowed.
- Never author a new commit. Leave new patches uncommitted and stop.
- Never push. Never delete a branch without asking.

## Phase 1: survey

1. If the working tree is dirty, stop and tell the developer.
2. Run `git fetch upstream`.
3. Record the old fork point: `OLD_BASE=$(git merge-base main
   rob-changes)` and `OLD_TIP=$(git rev-parse rob-changes)`.
4. Create a backup branch `backup/rob-changes-<YYYY-MM-DD>` at
   `rob-changes`.
5. List the new upstream commits with `git log --oneline
   main..upstream/main`. If there are none, say so and stop.
6. List the fork patches with `git log --reverse --no-merges --oneline
   $OLD_BASE..rob-changes`. Each non-merge commit is one patch, including
   commits that came in through a merged feature branch.

## Phase 2: classify each patch

Judge each patch against the code in `upstream/main`, not only the new
commits. Upstream can cover a fix with different code.

For each patch, spawn a general-purpose agent (one per patch, in
parallel) with the patch SHA and these steps:

1. Create a worktree at `upstream/main` under `build/sync-upstream/`.
2. Apply only the test changes from the patch. If a test file
   conflicts, keep both sides.
3. Run `make test-kit` in the worktree.
4. Read the source part of the patch and the matching upstream code.
5. Report one of:
   - `covered`: the patch's tests pass and upstream does everything the
     source changes do.
   - `partial`: name each behaviour upstream lacks, with the failing
     test or a concrete input that shows it.
   - `independent`: upstream does not touch this behaviour.
6. Remove the worktree.

Patches that only touch fork tooling (README, Makefile, `.claude/`,
AGENTS.md) are `independent` without an agent.

Show the developer a table of patch, verdict, and evidence. Wait for
approval before changing any branch.

## Phase 3: rebuild rob-changes

1. Run `git switch main` and `git merge --ff-only upstream/main`.
2. Run `git switch -C rob-changes main`.
3. Cherry-pick each `independent` patch in its original order. If a
   pick conflicts, resolve it toward upstream's code and tell the
   developer what you changed.
4. Skip each `covered` and `partial` patch.
5. For each `partial` patch, write the missing behaviour on top of
   upstream's code. Reuse upstream's helpers and names. Write the
   failing tests first, then the smallest source change that passes
   them.
6. Run `make test-kit`.
7. If step 5 wrote anything, stop. Show `git status` and propose a
   commit message per patch. The developer commits, then runs
   `/sync-upstream continue`.

## Phase 4: feature branches

Start here on `/sync-upstream continue`, reading `OLD_TIP` from the
backup branch.

1. List local branches other than `main`, `rob-changes` and `backup/*`.
2. For each branch that contains commits outside `$OLD_TIP`, run `git
   rebase --onto rob-changes $(git merge-base <branch> $OLD_TIP)
   <branch>`.
3. Report branches whose own commits are all `covered` as candidates
   for deletion.
4. Run `make test-kit` on each rebased branch.
5. Switch back to the branch that was checked out at the start.

## Report

List:

- each patch with its verdict and what happened to it
- each branch that needs a force-push (`rob-changes` and rebased
  feature branches) and that `main` needs a normal push
- the backup branch name, to delete once the developer is happy
- branches suggested for deletion
