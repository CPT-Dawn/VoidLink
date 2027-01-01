# Contributing

Thanks for helping. Bug reports, fixes and ideas are all welcome; for a larger change, open an issue first so we can agree on the shape.

## Setup

You need Rust 1.88 or newer, `pkg-config` and the D-Bus headers (`libdbus-1-dev`, `dbus-devel` or `dbus`).

```sh
git clone https://github.com/CPT-Dawn/VoidLink
cd VoidLink
cargo build
```

## Run without Bluetooth hardware

The `demo` feature swaps BlueZ for a scripted fake adapter with invented devices:

```sh
VOIDLINK_DEMO=1 cargo run --features demo
```

Against real hardware, `cargo run` needs BlueZ with `bluetooth.service` running.

## Checks

CI runs these on every push and pull request; run them before you open one:

```sh
cargo fmt --check
cargo clippy --locked --all-targets -- -D warnings
cargo clippy --locked --all-targets --features demo -- -D warnings
cargo test --locked --features demo
```

CI also builds with Rust 1.88 (`cargo check --locked`) to hold the minimum supported version.

## Releases

Releases go out by themselves. [`security-release.yml`](.github/workflows/security-release.yml) runs after every audit of `main`, daily at least, and releases the first of these that applies:

| What | When | What is in it |
| --- | --- | --- |
| The last release has a known vulnerability, and `main` has the fix | The same day | The last release with only the vulnerable crates updated |
| The last release is tagged, but GitHub or the AUR doesn't have it | In the next run | The same commit again |
| `main` has a version that isn't tagged | At once. The owner merged the release pull request | `main` as it is |
| Something else that ships has changed | Once the last release is a week old | All of `main` |

Ordinary changes wait for a week so that AUR users get one update with all of them instead of one per merge. Changes to CI, docs and dev-dependencies never cause a release. `UNSHIPPED` in [`release_config.sh`](.github/scripts/release_config.sh) lists those paths.

Every release goes through the same steps, one release at a time:

1. The release is one commit with the new version and its [CHANGELOG.md](CHANGELOG.md) section. What you write under Unreleased becomes the section.
2. That exact commit has to pass the tests, and its packages have to install on a clean Arch system and start there, against a stand-in for BlueZ. If one of these fails, nothing is published and an issue asks for the owner. The next daily run tries again.
3. Then [`release.yml`](.github/workflows/release.yml) tags the commit, publishes the tarballs with a build attestation, and updates the `voidlink` and `voidlink-bin` AUR packages.
4. [`bring_back.sh`](.github/scripts/bring_back.sh) merges the tag into `main`.

When a run dies between two of these steps, the next one picks up there.

The version follows the commits since the last release: a breaking change (`feat!:` or a `BREAKING CHANGE:` footer) makes it a major one, a `feat:` a minor one, anything else a patch.

The install check lists a device from a stand-in BlueZ. It can't show that pairing or connecting works with real Bluetooth hardware.

### The release pull request

[`release-pr.yml`](.github/workflows/release-pr.yml) keeps a pull request open that shows the next ordinary release. Nobody has to merge it. Merging it releases that version the same day. If a security release or an undo takes that version number first, the pull request is opened again with the next one.

A major version goes out only that way. An issue assigned to the owner links the pull request, and merging it is the whole approval. Until then security fixes still go out, and everything else waits.

### Security fixes

Only RustSec vulnerabilities in crates the packages contain count, and `deny.toml` can ignore one with a reason. The release takes the last one, changes those crates in `Cargo.lock` to what `main` uses, and bumps the patch version. The commit also takes `main`'s workflow files, because GitHub won't let a workflow push older ones. When the fix needs more than `Cargo.lock`, all of `main` is released that day instead. Each crate that can be fixed is, whatever the others need, and the release notes name what stays open.

### When it stops

An issue named "A release needs you" says why and what to do, and closes once the last release is on GitHub and in the AUR. It opens when a release fails, after three automatic releases in a week, when `main`'s dependencies have a vulnerability the last release doesn't, or when someone changed the release pull request by hand.

```sh
gh workflow disable security-release.yml                     # stop every automatic release (enable turns it back on)
gh workflow run security-release.yml -f undo=v1.1.0          # ship that version again as the newest
gh workflow run security-release.yml -f now=true             # release main without waiting for the week to end
gh workflow run security-release.yml -f now=true -f dry_run=true   # build, test and install it, publish nothing
```

When an undo fails before it has published anything, an issue named "An undo needs you" says so. Nothing tries an undo again by itself and nothing closes that issue, so run the command again and close it.

An undo also pauses automatic releases, security fixes included, until the release pull request is merged after it. Revert or pin what was bad on `main` before that.

### By hand

Disable `security-release.yml` first, or it releases the new version as soon as `main` has it. Then bump `Cargo.toml`, run `cargo update -p voidlink`, turn the Unreleased section into `## [X.Y.Z] - <date>` with its link at the bottom, and commit `chore(release): vX.Y.Z`. When CI is green:

```sh
git tag -s vX.Y.Z -m "VoidLink X.Y.Z"
git push origin vX.Y.Z
```

Pushing the tag starts `release.yml`, which takes the notes from the changelog. To publish a tag's AUR packages again, run `gh workflow run release.yml -f tag=vX.Y.Z -f pkgrel=2`.

The `voidlink-git` AUR package follows `main` by itself. Run [`aur-git.yml`](.github/workflows/aur-git.yml) with `publish=true` only when its PKGBUILD changes.

## Re-recording the demo

The README demo comes from [`demo/voidlink.tape`](demo/voidlink.tape), recorded with [VHS](https://github.com/charmbracelet/vhs) and the demo adapter, so it shows no real devices or paths.

```sh
cargo build --release --features demo --target-dir target/demo
vhs demo/voidlink.tape
ffmpeg -i assets/demo.mp4 -vf "fps=25,scale='min(2560,iw)':-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=256:stats_mode=diff[p];[b][p]paletteuse=dither=none:diff_mode=rectangle" -loop 0 assets/demo.gif
```

## Pull requests

1. Branch from `main`.
2. Use [conventional commits](https://www.conventionalcommits.org/) (`fix(ui): …`, `feat: …`).
3. For anything a user would notice, add an entry under `## [Unreleased]` at the top of [CHANGELOG.md](CHANGELOG.md), creating the heading if it isn't there.
4. Open the PR and describe what changed and how you checked it.

[Architecture](docs/architecture.md) explains how the code is laid out.
