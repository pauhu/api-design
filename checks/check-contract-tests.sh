#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves examples-run.log reports no failing case and each contract test names an operation. Does not prove every operation is covered.
cd "$(dirname "$0")/.." || exit 1
[ -f examples-run.log ] || { echo "FAIL: examples-run.log is missing"; exit 1; }
if grep -E 'FAIL' examples-run.log >/dev/null; then echo "FAIL: examples-run.log has a failing case"; exit 1; fi
d=contract-tests
[ -d "$d" ] || { echo "FAIL: $d is missing"; exit 1; }
find "$d" -type f ! -name .gitkeep | while IFS= read -r f; do
  grep -qE 'operation' "$f" || { echo "FAIL: $f names no operation"; exit 1; }
done || exit 1
echo "PASS: examples-run.log and $d"
