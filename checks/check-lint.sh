#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# Checks lint.log records: every openapi/ file has a PASS row whose hash equals the file today, and no row fails. It does not run the linter and does not prove the server matches the document.
# Line format (tab separated): <UTC time>  <path>  <sha256 of the file linted>  PASS|FAIL
. "$(dirname "$0")/lib/common.sh"
f=lint.log
[ -f "$f" ] || fail "$f is missing"
specs=$(record_files openapi)
n=$(log_lines "$f")
if [ "$n" -eq 0 ]; then
  [ -z "$specs" ] || fail "$f is empty but openapi/ holds files"
  skip "$f has no records and openapi/ holds no specification"
fi
cur=$(mktemp) || exit 1
trap 'rm -f "$cur"' EXIT
for s in $specs; do
  r=$(resolve_in_repo "$s") || fail "$s is not a file inside the repository"
  printf '%s\t%s\n' "${r#"$ROOT"/}" "$(sha256_of "$r")" >> "$cur"
done
awk -F'\t' "$AWK_FUNCS"'
FILENAME == ARGV[1] { cur[$1] = $2; next }
/^#/ || /^[ \t\r]*$/ { next }
{
  if (NF != 4 || !ists($1) || !nb($2) || !ishash($3) || ($4 != "PASS" && $4 != "FAIL")) { printf "FAIL: %s line %d is not <UTC time> <path> <sha256> PASS|FAIL\n", FILENAME, FNR; bad = 1; exit 1 }
  if ($4 == "FAIL") { printf "FAIL: %s line %d records a lint failure for %s\n", FILENAME, FNR, $2; bad = 1; exit 1 }
  if (($2 in cur) && cur[$2] == $3) ok[$2] = 1
}
END { if (bad) exit 1; for (p in cur) if (!(p in ok)) { printf "FAIL: no PASS row in %s matches the current hash of %s\n", FILENAME, p; bad = 1; exit 1 } }' "$cur" "$f" || exit 1
pass "$f (every specification has a PASS row for its current hash; linter not run)"
