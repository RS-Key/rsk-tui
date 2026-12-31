<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Changelog

## Unreleased

### 0.4.0

- The dashboard works with RS-Key 0.5.2 and 0.5.3. It reads USB
  `bcdDevice` from the selected key and uses `0x41` below `0x0C1B`
  or `0x52` starting at `0x0C1B` for requests and PIN authentication.
  If the version is missing or the key refuses the command, it reports
  the problem without trying another command.

### 0.3.29

- Fetch the share encoder and both patched dependencies from `RS-Key/RS-Key` at the same commit.

### 0.3.28

- Build the dashboard from a standalone checkout. The share encoder and the two patched crates use one pinned RS-Key revision.
- Kept the interactive dashboard, demo provider and one-shot JSON interface.
