#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each flagged change names its change, flag and version action. Does not prove a client is unaffected by an unlisted change.
cd "$(dirname "$0")/.." || exit 1
f=breaking.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
awk -F'\t' -v n=3 '
/^[[:space:]]*$/ { next }
{
  for (k = 1; k <= n; k++) if ($k ~ /^[[:space:]]*$/) { printf "FAIL: %s line %d has a blank field %d\n", FILENAME, NR, k; exit 1 }
}' "$f" || exit 1
echo "PASS: $f"
