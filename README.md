# homebrew-tap

Max's public Homebrew tap. It installs builds of Max's public apps (first
setapp-cli), so they install, upgrade and uninstall like any other formula.
Each app's repo builds and publishes its own releases; the tap only points at
them.

| Formula      | What it is                                       |
| ------------ | ------------------------------------------------ |
| `setapp-cli` | Install and manage Setapp apps from the terminal |

## Install on a Mac

```sh
brew install maximlevey/tap/setapp-cli
```

That taps this repo and installs the formula. Homebrew only loads formulae
from taps you trust; naming the formula in full trusts just that formula. To
trust the whole tap instead, run `brew trust maximlevey/tap`.

After that, `brew update` and `brew upgrade` pick up new releases, and
`brew bundle` works with `brew "maximlevey/tap/setapp-cli", trusted: true`.

## How a release reaches Homebrew

1. The app's repo tags a release, builds it in CI and attaches the build
   (a `.tar.gz`) to its GitHub release.
2. Its release workflow points the formula at the new build: it clones this
   repo with its `HOMEBREW_TAP_TOKEN`, rewrites the formula's `url` and
   `sha256`, and pushes the commit (`<formula> <version>`) to `main`.
3. `brew update` and `brew upgrade` see the new version.

To move a formula by hand instead, run the **Bump** workflow from the Actions
tab, or locally with `just bump <formula> <version> <url> <sha256>`. Bump
opens a pull request named `<formula> <version>`; **Test** installs and tests
the formula on macOS, and once it and **Lint** pass, the **Merge** workflow
merges it. Merge only touches `bump/*` branches in this repo, never a pull
request from a fork. An app's release workflow can also start Bump with a
`bump` repository dispatch carrying the formula, version, asset URL and
SHA-256.

## Secrets

`HOMEBREW_TAP_TOKEN` is a fine-grained personal access token. This repo and
each app repo have their own:

| Where       | Token access                                   | Used for                       |
| ----------- | ---------------------------------------------- | ------------------------------ |
| this repo   | `maximlevey/homebrew-tap`: contents and PRs RW | opening and merging bumps      |
| an app repo | `maximlevey/homebrew-tap`: contents RW         | pushing its formula on release |

This repo's lives in 1Password (Homelab vault), in the `homebrew-tap` item:
the `tap token` section (field `credential`). Each app repo keeps its own tap
token in its own item (`setapp-cli`), loaded through the repository variable
`OP_REF_HOMEBREW_TAP_TOKEN`. The one Actions secret is
`OP_SERVICE_ACCOUNT_TOKEN`; the workflows load the tokens with
`1password/load-secrets-action`. The references are written in this repo's
workflows because Homebrew's tap-syntax actionlint rejects repository
variables. There is no repository-secret fallback: without
`OP_SERVICE_ACCOUNT_TOKEN` the workflows fail. The step sets
`export-env: true`, which the action needs to pass the values to later steps.

A pull request opened with the built-in `GITHUB_TOKEN` would not start the
Test workflow, which is why Bump uses a personal token. Pull requests from
forks never get these secrets. Never commit a token or a build: the
pre-commit hook refuses them and Lint scans the history with gitleaks.

## What an app's build should do

- Name the asset `<formula>-<version>-macos-arm64.tar.gz` (setapp-cli's is
  `setapp-cli-v<version>-macos-universal.tar.gz`), with the binary at the top
  of the archive.
- Answer `--version` with the version: the formula's test checks it.
- Sign with the same identity every release, so macOS permissions (such as
  Full Disk Access) carry over an upgrade.
- Keep state and logins outside the install (for example
  `~/.local/state/<app>`): Homebrew replaces the install on every upgrade.

## Before an app's first release

A formula for an app that hasn't released yet carries an all-zero `sha256`
and a `v0.1.0` URL that doesn't exist, so **Test** fails on it. That is
expected. The first release rewrites both and the check goes green.

## Layout

| Path                  | What                                                          |
| --------------------- | ------------------------------------------------------------- |
| `Formula/`            | one formula per app                                           |
| `Casks/`              | casks, if an app ever ships as a `.app`                       |
| `.resources/`         | lint and bump scripts, the formula template, the Brewfile     |
| `.github/`            | Test, Lint, Bump and Merge workflows, Renovate, the hook      |

## Working on the tap

```sh
just setup          # tools and git hooks
just new <name>     # a formula from the template
just audit <name>   # brew audit --strict
just test <name>    # install from this checkout and run the test
just lint           # or just fix
```
