<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# rsk-tui

Inspect an RS-Key security key in a terminal. The dashboard reads FIDO HID
and smart card status directly. You can also print a single status report
for a script. No separate CLI process is required.

rsk-tui 0.4.0 supports backup, attestation and audit commands on
RS-Key 0.5.2 and 0.5.3. You can update the dashboard before the firmware.

## With Nix

The flake targets Apple silicon and Linux on x86-64 or ARM64.
Run the dashboard in demo mode without a connected device.

```sh
nix run . -- --demo --once
nix flake check
nix develop
```

The default package and app are also called `rsk-tui`. The build uses
the Rust toolchain from Fenix and the Git sources pinned in `Cargo.lock`.

## Try the dashboard

Build with a current stable Rust toolchain, Cargo and Git. On Debian or Ubuntu
install `build-essential pkg-config libudev-dev libpcsclite-dev`. For a live
device, start the PC/SC service and allow HID access for your account.
On macOS install the command line developer tools. Build from the project root.

```sh
cargo install --locked --path .
rsk-tui --demo
```

The demo uses a simulated device. Press **Tab** to change sections, **↑** and
**↓** to select an action, **Enter** to open it and **Esc** to cancel a dialog.
Press **?** for help and **q** to quit from the dashboard.

## Read a single report

```sh
rsk-tui --demo --once
rsk-tui --demo --json
python3 examples/check_status.py
```

The first command prints a human-readable report. The second emits one JSON
object. The [example](examples/check_status.py) checks the demo flag before
printing the HID and PC/SC states. It needs only Python 3.

For a real session, start one disposable [virtual key](https://docs.rskey.dev/emulator/overview.html)
with local USB attached, or connect one supported device. Use `rsk-tui --once`
to check its identity before opening the interactive dashboard with `rsk-tui`.
The status output can identify a device. Redact it before sharing.

## Troubleshooting

| Symptom | Check |
| --- | --- |
| Missing FIDO status | Verify HID permissions and the FIDO interface. An unattached USB/IP export has no local HID path |
| Missing reader | Check the PC/SC service, CCID support and the selected reader |
| Ambiguous device | Remove other keys before continuing |
| Build cannot find libudev or libpcsclite | Install development headers and check `pkg-config --modversion libudev libpcsclite` |

Treat backup words, shares and PINs as secrets. Do not record a terminal
during an export. The self-test command performs an export and restore on a
device. It is not part of the demo or build checks.

[Development](CONTRIBUTING.md) · [Security](SECURITY.md) ·
[Changes](CHANGELOG.md) · [AGPL-3.0-only](LICENSE)
