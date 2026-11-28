#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves each published specification matches its served hash. Does not prove the file describes what the business needs.
cd "$(dirname "$0")/.." || exit 1
f=served.sha256
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
while read -r h p; do
  [ -n "$h" ] || continue
  [ -n "$p" ] && [ -f "$p" ] || { echo "FAIL: no file for $p"; exit 1; }
  a=$(sha256sum "$p" | awk '{print $1}')
  [ "$a" = "$h" ] || { echo "FAIL: $p differs from its served hash"; exit 1; }
done < "$f"
echo "PASS: $f"
