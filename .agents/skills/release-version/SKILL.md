---
name: release-version
description: >-
  Cut a semantic version release: bump version sources, update CHANGELOG,
  run project verify, commit, annotated tag, push, and watch the release
  workflow. Use when the user asks to release, cut a version, bump version,
  tag a release, ship, publish a release, or run the release-version skill.
---

# Release Version

Tag-driven release workflow for any repo. Pushing `vX.Y.Z` is the release
signal; CI/CD builds and publishes from that tag. Confirm the next version
with the user before editing anything.

## Before you start

1. Working tree clean: `git status --porcelain` must be empty.
2. On the default branch and up to date:
   `git checkout <default> && git pull --ff-only`
   (detect default with `git symbolic-ref refs/remotes/origin/HEAD` or ask).
3. Latest tag: `git describe --tags --abbrev=0` (ok if none exists yet).
4. Review outgoing commits:
   `git log $(git describe --tags --abbrev=0 2>/dev/null)..HEAD --oneline`
5. Choose next semver `X.Y.Z` and confirm with the user.

## Discover project conventions

Before editing, find how this repo versions and verifies. Prefer existing
docs (`CONTRIBUTING.md`, `RELEASE.md`, `Makefile`, CI workflows) over guesses.

| Concern                       | Look for (first match wins)                                                                                                                                                                                      |
| ----------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Version source of truth       | `App/Info.plist` (`CFBundleShortVersionString`), `package.json` `version`, `Cargo.toml` `[package].version`, `pyproject.toml` `project.version` / `tool.poetry.version`, `VERSION`, `*.podspec`, `build.gradle*` |
| Docs that mention the version | `README.md`, `docs/`, website config                                                                                                                                                                             |
| Changelog                     | `CHANGELOG.md` (Keep a Changelog), `CHANGES.md`, `HISTORY.md`                                                                                                                                                    |
| Pre-release verify            | `make verify`, `make check`, `npm test` + lint, `cargo test`, CI job that gates merges                                                                                                                           |
| Release trigger               | `.github/workflows/*release*`, tag pattern `v*`, GitLab `release:` / tag pipelines                                                                                                                               |
| Package registry              | npm publish, crates.io, Homebrew tap, GitHub Release assets                                                                                                                                                      |

If the tag must match an in-tree version (common for app bundles), keep them
in lockstep. If CI only trusts the tag, still bump every user-facing version
string the project maintains.

## 1. Update the changelog

Edit the changelog file:

- Add a section above the latest released version: `## [X.Y.Z] - YYYY-MM-DD`.
- Move items from `## [Unreleased]` into the new section; leave Unreleased empty.
- Group under `### Added`, `### Changed`, `### Fixed`, `### Removed` when that
  is the project style.
- Match wrapping/formatting so Markdown formatters (Prettier, etc.) stay happy.

If there is no changelog, ask before creating one.

## 2. Bump the version

Update every version source of truth discovered above.

Helper (optional):

```sh
# From the skill directory (resolve relative to where this SKILL.md lives):
./scripts/bump-version.sh X.Y.Z
```

The script updates known file types under the repo root. If it cannot find a
known source, it prints what it looked for and exits non-zero — then edit
manually.

Also update README / install links / docs version lines when the project
keeps them in sync.

## 3. Verify

Run the project's gate command (discovered above). Typical:

```sh
make verify
```

Do not continue if lint, tests, build, or package steps fail.

## 4. Commit

```sh
git add <files-you-changed>
git commit -m "chore(release): X.Y.Z"
```

Stage only release files. Do not mix unrelated changes.

## 5. Tag

Annotated tag matching the version exactly:

```sh
git tag -a vX.Y.Z -m "vX.Y.Z"
```

## 6. Push

```sh
git push origin <default-branch>
git push origin vX.Y.Z
```

Pushing the `v*` tag starts the release workflow when one exists.

## 7. Watch the release

GitHub:

```sh
gh run list --workflow <release-workflow> --limit 5
gh run watch
gh release view vX.Y.Z
```

GitLab: use `glab` / pipeline UI for the tag pipeline, then confirm the release
or package job artifacts.

If a job fails and the tag is correct, prefer re-running the workflow over
cutting a new tag. Fix code on the default branch only when the failure is a
real product defect.

## Guards

- Never force-push the default branch or move a tag after it was pushed.
- Never tag a commit that failed the verify gate.
- Keep tag and in-tree version strings in lockstep when CI compares them.
- One release at a time when the workflow uses a concurrency group.
- Never skip hooks or push secrets.
