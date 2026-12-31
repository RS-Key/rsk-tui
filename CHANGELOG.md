<!-- SPDX-License-Identifier: AGPL-3.0-only -->
<!-- Copyright (C) 2026 RS-Key contributors -->

# Changelog

## Unreleased

### 0.4.0

- Update RS-Key firmware to 0.5.3 before using this dashboard's vendor
  operations. For RS-Key 0.5.2, keep rsk-tui 0.3.29. The dashboard now
  sends and authenticates command `0x52` and reports a version mismatch
  if the key rejects the command. No operation retries with `0x41`.

### 0.3.29

- Fetch the share encoder and both patched dependencies from `RS-Key/RS-Key` at the same commit.

### 0.3.28

- Build the dashboard from a standalone checkout. The share encoder and the two patched crates use one pinned RS-Key revision.
- Kept the interactive dashboard, demo provider and one-shot JSON interface.
