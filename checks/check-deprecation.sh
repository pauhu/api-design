#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each deprecated operation carries a sunset date in its specification. Does not prove the caller moved.
cd "$(dirname "$0")/.." || exit 1
d=openapi
[ -d "$d" ] || { echo "FAIL: $d is missing"; exit 1; }
find "$d" -type f ! -name .gitkeep | while IFS= read -r f; do
  if grep -qE 'deprecated"?: *true' "$f" && ! grep -qi 'sunset' "$f"; then echo "FAIL: $f deprecates an operation with no sunset date"; exit 1; fi
done || exit 1
echo "PASS: $d"
