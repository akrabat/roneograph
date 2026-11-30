# Roneograph fork

This repository is a fork. Keep its diff from upstream as small as
possible.

## Branches and remotes

- `upstream` is the original project. `origin` is the fork.
- `main` mirrors `upstream/main` and has no fork commits.
- `rob-changes` is `main` plus the fork's patches. It is the base for
  all fork work.
- Feature branches start from `rob-changes` and merge back into it.
- When upstream changes, run `/sync-upstream`. It drops fork patches
  that upstream now covers.

## Tests

- `make test-kit` runs the ScannerKit tests.
- `make test` also builds the app.
