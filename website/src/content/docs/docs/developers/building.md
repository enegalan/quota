---
title: Building from source
description: Toolchain, make targets, tests and how releases are cut.
sidebar:
  order: 1
---

Quota is a Swift package (not an Xcode project) for macOS 14+, written in Swift 6 with SwiftUI.

## Requirements

- Xcode 27 or later (Swift 6.3 toolchain)
- Homebrew, for the formatting and linting tools

## Quick start

```sh
git clone https://github.com/enegalan/quota.git
cd quota
make bootstrap   # install swiftformat, swiftlint and prettier, once
make run         # build, bundle and launch
```

## Make targets

| Target                   | What it does                                                                   |
| ------------------------ | ------------------------------------------------------------------------------ |
| `make bootstrap`         | Install swiftformat, swiftlint and prettier                                    |
| `make format`            | Format Swift and documentation                                                 |
| `make format-check`      | Fail if anything is unformatted                                                |
| `make lint`              | Format check plus `swiftlint --strict`                                         |
| `make test`              | Run the test suites. No network access is required or used                     |
| `make build`             | Compile without running                                                        |
| `make bundle`            | Assemble `.build/Quota.app` (set `SIGNING_IDENTITY` for a distributable build) |
| `make run`               | Bundle, then launch                                                            |
| `make integrations`      | Build every provider integration as its own package                            |
| `make integration-tests` | Run the integrations' own test suites                                          |
| `make verify`            | Everything CI runs: lint, tests, integration tests, integrations, bundle       |
| `make clean`             | Remove build products                                                          |

Run `make verify` before opening a pull request. CI runs the same checks on macOS, with the network blocked during tests.

## The bundle

`make bundle` builds the app, then packs each `Integrations/<id>/` as `Contents/Resources/Providers/<id>.tar.gz`, with its `logo.png`, and signs the app (ad-hoc by default).

## Releases

A tag is the release. Pushing `vX.Y.Z` builds the app for arm64 and x86_64, checks that the tag matches `CFBundleShortVersionString`, and attaches `Quota-X.Y.Z-<arch>.zip` plus a `.sha256` to the GitHub Release.

1. Add the `## [X.Y.Z] - YYYY-MM-DD` entry to `CHANGELOG.md`.
2. Bump the version in `App/Info.plist`.
3. `make verify`
4. Commit `chore(release): X.Y.Z`, tag `vX.Y.Z`, push both.

## The website

This site lives in `website/` (Astro + Starlight):

```sh
cd website
npm install
npm run dev
```
