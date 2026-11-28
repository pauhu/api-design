#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks the recorded evidence, not the tests themselves: every file in contract-tests/ names operations, and examples-run.log has a PASS row for each of them with no FAIL row. It cannot prove the tests ran or cover every operation.
# Test file line:  operation: <METHOD> <path>        Log line (tab separated): <UTC time>  <operation>  <case>  PASS|FAIL  <sha256 of the test file naming the operation>
. "$(dirname "$0")/lib/common.sh"
d=contract-tests
l=examples-run.log
[ -f "$l" ] || fail "$l is missing"
[ -d "$d" ] || fail "$d is missing"
files=$(record_files "$d")
ln=$(log_lines "$l")
if [ -z "$files" ]; then
  [ "$ln" -eq 0 ] || fail "$l has records but $d holds no test"
  skip "$d holds no test and $l has no records"
fi
[ "$ln" -gt 0 ] || fail "$d holds tests but $l is empty"
ops=$(mktemp) || exit 1
trap 'rm -f "$ops"' EXIT
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  h=$(sha256_of "$r")
  awk -v h="$h" '/^#/ { next } /^operation:[ \t]*[^ \t]/ { v = $0; sub(/^operation:[ \t]*/, "", v); sub(/[ \t\r]+$/, "", v); print v "\t" h; n++ } END { exit !n }' "$r" >> "$ops" || fail "$f names no operation (line: operation: <METHOD> <path>)"
done
awk -F'\t' "$AWK_FUNCS"'
FILENAME == ARGV[1] { want[$1] = 1; cur[$1 SUBSEP $2] = 1; next }
/^#/ || /^[ \t\r]*$/ { next }
{
  if (NF != 5 || !ists($1) || !nb($2) || !nb($3) || ($4 != "PASS" && $4 != "FAIL") || !ishash($5)) { printf "FAIL: %s line %d is not <UTC time> <operation> <case> PASS|FAIL <sha256>\n", FILENAME, FNR; bad = 1; exit 1 }
  if ($4 == "FAIL") { printf "FAIL: %s line %d records a failing case\n", FILENAME, FNR; bad = 1; exit 1 }
  if (!(($2 SUBSEP $5) in cur)) { printf "FAIL: %s line %d is stale: no current test file for %s has that sha256\n", FILENAME, FNR, $2; bad = 1; exit 1 }
  ok[$2] = 1
}
END { if (bad) exit 1; for (o in want) if (!(o in ok)) { printf "FAIL: operation %s has no PASS row in %s\n", o, FILENAME; exit 1 } }' "$ops" "$l" || exit 1
pass "$l (every named operation has a recorded PASS; execution not verified)"
