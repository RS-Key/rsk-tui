<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Contributing to rsk-tui

Install the native libraries in [README.md](README.md) and a current stable
Rust toolchain with the rustfmt and clippy components. Run from this directory.
No Nix shell, sibling checkout or device is required.

```sh
cargo fmt --all -- --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo build --locked --release
cargo run --locked --release -- --demo --json
```

The first build fetches pinned dependencies. For an offline rebuild, run
`cargo fetch --locked` in advance, then set `CARGO_NET_OFFLINE=true`.
Keep `Cargo.lock` with the executable. Install with
`cargo install --path . --locked` to check the packaged command.

## Dependencies and compatibility

The SLIP-39 crate and the patched p256 and crypto-bigint crates come from
[one RS-Key revision](https://github.com/TheMaxMur/RS-Key/tree/2d0f490faaf8400d262d667bef9ac0a3675c9033). Their licenses and notices stay
with their sources. Check `cargo tree --locked -d` and
`cargo metadata --locked --format-version 1` when changing the revision.
Verify both patch entries resolve to the intended Git source. Review share
compatibility with the CLI and run the mock export tests before changing a pin.

## Review a change

Exercise a typed state transition first. Test cancellation, refusal and an
ambiguous transport. Check rendering at a narrow width, including device text
with control characters. For flags or output, test exit status, stdout and
stderr in `tests/cli.rs`. Parse JSON with an independent reader.

Change the version in Cargo.toml for a new build and refresh the root package
entry in Cargo.lock. Keep patch releases compatible. Record public changes and
migration guidance in [CHANGELOG.md](CHANGELOG.md). State which operating systems
and providers you tested. Keep test data synthetic.

## Pre-commit checks

Install [Betterleaks 2.0.3](https://github.com/betterleaks/betterleaks/releases/tag/v2.0.3)
on your PATH and enable the [hook](.githooks/pre-commit) once per clone.

```sh
git config --local core.hooksPath .githooks
git hook run pre-commit
```

The hook scans the staged snapshot for secrets, redacts findings and
checks the diff for whitespace errors. Unstaged edits stay out of the checks.

Run `cargo fetch --locked` once. The hook checks formatting, runs Clippy
on all targets and runs the tests offline. No hardware is required.
