<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Working on rsk-tui

This is a Rust terminal client. It talks to HID and PC/SC directly. Use the simulated provider for normal development.

## Find the owner of the change

- `src/main.rs` owns the command line and terminal lifecycle. `tests/cli.rs` exercises the installed command contract.
- `src/model.rs` describes typed snapshots. `app.rs` and `input.rs` route state and keys. `ui.rs` and `theme.rs` render them.
- `src/actions.rs` dispatches device work. `src/device.rs` owns selection, transports and the mock provider. Keep hardware I/O out of rendering.
- Keep module tests in sibling `*_tests.rs` files. Use the demo for screenshots, JSON and share display tests.

## Working discipline

Read [CONTRIBUTING.md](CONTRIBUTING.md) and the closest test before editing.

- **Define the observable result.** Trace the public entry point to its owner
  and callers. State assumptions that affect the outcome. Resolve ambiguity
  about compatibility, data loss or permissions before changing behavior.
- **Keep the diff surgical.** Check the working tree first. Preserve unrelated
  edits. Separate refactoring from behavior changes. For a shared contract,
  check every reader and writer, including older persisted data.
- **Prove the fix.** Start with the smallest failing case through the affected
  interface. Read the assertion and confirm it fails for the reported reason.
  Keep a regression test that fails if the fix is removed. For a new guard,
  pass a deliberately bad input through the command or CI step that calls it.
- **Report evidence.** Match the relevant CI checks. Give the commands, results
  and untested cases. Distinguish a build from a runtime test. Keep changes
  local unless the maintainer explicitly requests a commit, push or release.

## Code style

- **KISS and YAGNI.** Use the smallest change that covers the whole contract,
  including errors, cancellation and cleanup. Use existing idioms. Add a
  configuration option or abstraction only when a current caller needs it.
- **DRY.** Give each shared rule, limit and status mapping one owner. Use
  domain names and units for constants. Derive expected test values
  from the contract so the same bug cannot change both sides of a test.
- **Model state explicitly.** Use typed values for decisions. Translate them
  into labels and colors at the UI boundary. Test invalid transitions and
  late replies when an operation can be cancelled or retried.
- **Make effects visible.** Keep parsing, validation and formatting free of
  writes and network calls. Name operations that change state. Preserve the
  cause of an error and test any intentional fallback.
- **Keep modules focused.** Put a new command, codec or screen beside its
  peers. Explain a constraint or design decision in at most three lines
  per comment. Move longer explanations into the relevant guide.
- **Justify dependencies.** Check the license, build hooks and lockfile impact.
  Preserve attribution and follow nearby SPDX headers for new source files.

## Contracts to protect

- Derive the frame from the typed snapshot. Keep the same action available
  at narrow widths. Exercise resize, cancellation and a late device reply
  through the simulated provider. Check terminal restoration on errors.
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
