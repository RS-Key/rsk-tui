<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Working on rsk-tui

This is a Rust terminal client. It talks to HID and PC/SC directly. Use the simulated provider for normal development.

## Find the owner of the change

- `src/main.rs` owns the command line and terminal lifecycle. `tests/cli.rs` exercises the installed command contract.
- `src/model.rs` describes typed snapshots. `app.rs` and `input.rs` route state and keys. `ui.rs` and `theme.rs` render them.
- `src/actions.rs` dispatches device work. `src/device.rs` owns selection, transports and the mock provider. Keep hardware I/O out of rendering.
- Keep module tests in sibling `*_tests.rs` files. Use the demo for screenshots, JSON and share display tests.

## Before editing

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the closest test. Trace the public call
to its implementation and its callers. Reproduce a defect with the smallest failing
test. Check the actual assertion. A missing dependency or a timeout in setup does
not demonstrate the reported behavior.

Keep the diff focused. Use the existing types for state and errors. Keep presentation
strings out of control flow. Every new dependency needs a reason, a license check
and a review of its install or build hooks. Preserve attribution and SPDX headers.

## Contracts to protect

- Status values from the device are untrusted. Sanitize them at the terminal boundary and measure display width in terminal cells. Never branch on translated or rendered text.
- Preserve the distinction between absent, ambiguous and unavailable devices. Never guess which HID or PC/SC endpoint to use for a write.
- Keep typed confirmations and staged PINs scoped to one action. Verify cancellation and early returns clear sensitive buffers and do not send a command.
- Restore the terminal on every exit. Keep `--json` to a single object and the human demo banner out of it. Check `--demo --once` independently.
- Never run the hardware self-test as part of a check. Exercise export and restore only with test doubles. Keep the two patched crates and share encoder pinned together.

## Run before handoff

From the repository root in the environment described in CONTRIBUTING.md, run

```sh
cargo fmt --all -- --check
cargo clippy --locked --all-targets -- -D warnings
cargo test --locked
cargo build --locked --release
cargo run --locked --release -- --demo --json
```

For a public change, update the README example, tests and [changelog](CHANGELOG.md)
together. Change the version in Cargo.toml and the root lockfile entry. Inspect the built package in a fresh directory.
Report the command, version, result and any checks you could not run. Distinguish a
unit test from a live emulator run and from a test on a specific OS.

Use disposable data. Keep PINs, recovery material, machine names, local paths and raw
device reports out of issues, fixtures and logs. A test failure is never permission
to retry a destructive device command. Leave publication, tagging, hardware writes
and release signing to the maintainer.
