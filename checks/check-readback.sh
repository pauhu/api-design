#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Compares each file named in served.sha256 with its recorded hash and requires every openapi/ file to be listed. Does NOT fetch the served copy: the recorded hash is only as served as whoever wrote it.
# Line format: <64 lowercase hex>  <repo-relative path>
. "$(dirname "$0")/lib/common.sh"
f=served.sha256
[ -f "$f" ] || fail "$f is missing"
specs=$(record_files openapi)
n=$(log_lines "$f")
if [ "$n" -eq 0 ]; then
  [ -z "$specs" ] || fail "$f has no entry but openapi/ holds files"
  skip "$f has no entries and openapi/ holds no specification"
fi
listed=$(mktemp) || exit 1
trap 'rm -f "$listed"' EXIT
while IFS= read -r line; do
  case $line in '#'*) continue ;; esac
  [ -n "$(printf '%s' "$line" | tr -d ' \t\r')" ] || continue
  h=$(printf '%s\n' "$line" | awk '{print $1}')
  p=$(printf '%s\n' "$line" | sed 's/^[^ \t]*[ \t][ \t]*\*\{0,1\}//; s/[ \t\r]*$//')
  is_hash "$h" || fail "$f: hash is not 64 lowercase hex: $line"
  [ -n "$p" ] || fail "$f: no path for hash $h"
  r=$(resolve_in_repo "$p") || fail "$f: $p is not a file inside the repository"
  a=$(sha256_of "$r")
  [ "$a" = "$h" ] || fail "$p differs from its recorded hash"
  printf '%s\n' "${r#"$ROOT"/}" >> "$listed"
done < "$f"
for s in $specs; do
  r=$(resolve_in_repo "$s") || fail "$s is not a file inside the repository"
  grep -qxF -- "${r#"$ROOT"/}" "$listed" || fail "$s has no entry in $f"
done
pass "$f (local files match recorded hashes; served copy not fetched)"
