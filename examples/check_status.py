# SPDX-License-Identifier: AGPL-3.0-only
# Copyright (C) 2026 RS-Key contributors
"""Validate a demo status without querying attached keys."""

import json
import subprocess

status = subprocess.check_output(["rsk-tui", "--demo", "--json"], text=True)
snapshot = json.loads(status)
if snapshot["demo"] is not True:
    raise RuntimeError("Expected the simulated provider")
print(snapshot["transport"]["hid"], snapshot["transport"]["pcsc"])
