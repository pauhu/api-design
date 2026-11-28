#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# For every deprecated: true in a specification, requires x-sunset (a real date) and x-replacement among the same object's keys. YAML is read by indentation; JSON needs python3. Does not prove the caller moved or that response headers are sent.
. "$(dirname "$0")/lib/common.sh"
d=openapi
[ -d "$d" ] || fail "$d is missing"
files=$(record_files "$d")
[ -n "$files" ] || skip "$d holds no specification"
n=0
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  case $f in
    *.json)
      command -v python3 >/dev/null 2>&1 || fail "$f: python3 is needed to read JSON"
      python3 -I - "$r" <<'PY' || exit 1
import json, re, sys
p = sys.argv[1]
def real(s):
    import datetime
    if not isinstance(s, str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", s): return False
    try: datetime.date.fromisoformat(s); return True
    except ValueError: return False
def walk(o, path):
    bad = 0
    if isinstance(o, dict):
        if o.get("deprecated") is True:
            if not real(o.get("x-sunset")):
                print("FAIL: %s: deprecated at %s has no valid x-sunset date" % (p, path)); bad = 1
            elif not (isinstance(o.get("x-replacement"), str) and o["x-replacement"].strip()):
                print("FAIL: %s: deprecated at %s has no x-replacement" % (p, path)); bad = 1
        for k, v in o.items(): bad |= walk(v, path + "/" + k)
    elif isinstance(o, list):
        for i, v in enumerate(o): bad |= walk(v, path + "/" + str(i))
    return bad
try: doc = json.load(open(p))
except Exception as e:
    print("FAIL: %s is not valid JSON" % p); sys.exit(1)
sys.exit(walk(doc, ""))
PY
      ;;
    *)
      awk "$AWK_FUNCS"'
      function ind(s) { match(s, /^ */); return RLENGTH }
      /^[ \t\r]*(#|$)/ { next }
      { l = $0; sub(/\r$/, "", l); if (l ~ /^ *- /) sub(/- /, "  ", l); n++; L[n] = l; I[n] = ind(l) }
      END {
        for (k = 1; k <= n; k++) {
          t = L[k]; sub(/^ */, "", t)
          if (t !~ /^"?deprecated"?: *"?true"? *(#.*)?$/) continue
          s = k; while (s > 1 && I[s - 1] >= I[k]) s--
          e = k; while (e < n && I[e + 1] >= I[k]) e++
          sun = ""; rep = ""
          for (j = s; j <= e; j++) if (I[j] == I[k]) {
            u = L[j]; sub(/^ */, "", u)
            if (u ~ /^"?x-sunset"?: */) { v = u; sub(/^"?x-sunset"?: */, "", v); sub(/ *#.*$/, "", v); gsub(/["\047]/, "", v); sun = trim(v) }
            if (u ~ /^"?x-replacement"?: */) { v = u; sub(/^"?x-replacement"?: */, "", v); sub(/ *#.*$/, "", v); gsub(/["\047]/, "", v); rep = trim(v) }
          }
          if (!isdate(sun)) { printf "FAIL: %s: deprecated near entry %d has no valid x-sunset date\n", FILENAME, k; exit 1 }
          if (!nb(rep)) { printf "FAIL: %s: deprecated near entry %d has no x-replacement\n", FILENAME, k; exit 1 }
        }
      }' "$r" || exit 1
      ;;
  esac
  n=$((n + 1))
done
pass "$d ($n file(s); every deprecated object carries x-sunset and x-replacement)"
