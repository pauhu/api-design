#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Proves lint.log reports no error. Does not prove the server matches the document.
cd "$(dirname "$0")/.." || exit 1
f=lint.log
[ -f "$f" ] || { echo "FAIL: $f is missing"; exit 1; }
if grep -E 'error|FAIL' "$f" >/dev/null; then echo "FAIL: $f has a failing line"; exit 1; fi
echo "PASS: $f"
