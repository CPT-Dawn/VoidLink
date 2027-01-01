# VoidLink

A keyboard-first Bluetooth manager for Linux terminals: a `ratatui` TUI over BlueZ, through `bluer`.

- **Two sides, two channels.** The UI thread, run by the main loop in `src/main.rs`, owns the `App` state (`src/app.rs`). The Bluetooth worker (`src/bluetooth/worker.rs`) owns the `bluer` session and adapter. They share no state and no locks: the UI sends `BtCommand`, the worker answers with `BtEvent`.
- A new Bluetooth operation is a variant of `BtCommand` or `BtEvent` in `src/bluetooth/types.rs`, handled in the worker. What crosses the channel is plain data (`DeviceInfo`, `AdapterInfo`), never a D-Bus handle.
- The screen is redrawn only when state changed, by a dirty flag.
- `src/ui/mod.rs` draws by calling one file per part, and every colour comes from `src/theme.rs`.
- The default config is `default_config.toml`, built into the binary. The user's is `~/.config/voidlink/config.toml`, read in `src/config.rs`.

## Releases

Nothing to do. `security-release.yml` releases security fixes the same day and everything else weekly, and merging the release PR (`release-pr.yml` keeps it current) releases that day. A major version waits for the owner to merge that PR: never merge it for them. Never bump the version on `main` yourself: an untagged version there is released at once. CONTRIBUTING.md, Releases, has the undo, the dry run and the way to release by hand. `.github/scripts/test_release_scripts.sh` and `test_release_config.sh` test the release scripts. All but `release_config.sh`, `start_installed.sh` and `test_release_config.sh` are identical in every CPT-Dawn app repo: put what is particular to this one in `release_config.sh`, and change a shared script in all of them.

AUR `voidlink-git` is separate: run `aur-git.yml` (`publish=true`) only when `packaging/aur/voidlink-git/PKGBUILD` changes. Its pkgver follows `main` on its own.

## Agent skills

### Issue tracker

Issues live in GitHub Issues on `CPT-Dawn/VoidLink`, managed via the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context, with no glossary and no decision records yet. `docs/agents/domain.md` says where they go once there are some.

<!-- gantry:begin: gantry init writes this section; edit outside it -->
## Gantry

- Agent-first: agents write, review, land and maintain the code here. The owner decides what the product does and does not read the code, so what no check proves, nobody has checked. A rule that matters is a check whose failure says the fix, and prose holds only what a check can't.
- The next agent starts cold and copies the code it finds. Keep one way to do each thing: a change moves every caller, deletes the path it replaces, and corrects the docs and comments that describe it. Keep an old path only for released builds, saved data or outside users that need it, and say which.
- Tests: take the expected value from the spec, never from what the code returns, and see each new test fail without its change. Loosening, skipping or deleting a check to get to green needs a reason from the spec, in the commit.
- Gate: `cargo fmt --check && cargo clippy --locked --all-targets -- -D warnings && cargo clippy --locked --all-targets --features demo -- -D warnings && cargo test --locked --features demo`
- Verify: `cargo fmt --check && cargo clippy --locked --all-targets -- -D warnings && cargo clippy --locked --all-targets --features demo -- -D warnings && cargo test --locked --features demo`
- Work is done when the gate passes. The verify is the full run: once, after review, before the push.
- Hooks: Gantry's hooks watch every tool call. A command they refuse says why: do what it says, never work around it.
- Lab: this repo declares no stacks or devices, so it takes no devlab lease.
<!-- gantry:end -->
