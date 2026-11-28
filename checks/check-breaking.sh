#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks breaking.log rows: each flagged change names its change, flag and version action. An empty log means no flagged change recorded. Does not prove a client is unaffected by an unlisted change.
# Line format (tab separated): <change>  <flag>  <version action>
. "$(dirname "$0")/lib/common.sh"
f=breaking.log
[ -f "$f" ] || fail "$f is missing"
[ "$(log_lines "$f")" -gt 0 ] || skip "$f has no flagged change recorded"
awk -F'\t' "$AWK_FUNCS"'
/^#/ || /^[ \t\r]*$/ { next }
{ if (NF < 3) { printf "FAIL: %s line %d has fewer than 3 fields\n", FILENAME, NR; exit 1 }
  for (k = 1; k <= 3; k++) if (!nb($k)) { printf "FAIL: %s line %d has a blank field %d\n", FILENAME, NR, k; exit 1 } }' "$f" || exit 1
pass "$f"
