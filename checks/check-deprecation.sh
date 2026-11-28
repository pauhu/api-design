#!/usr/bin/env sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 Pauhu Ltd
# For every deprecated: true in a specification, requires x-sunset (a real date) and x-replacement in the same object. Python 3 parses the file: JSON always; YAML only when PyYAML is installed, otherwise a YAML file FAILS with "unsupported" (never a false PASS). Does not prove the caller moved or that response headers are sent.
. "$(dirname "$0")/lib/common.sh"
d=openapi
[ -d "$d" ] || fail "$d is missing"
files=$(record_files "$d")
[ -n "$files" ] || skip "$d holds no specification"
command -v python3 >/dev/null 2>&1 || fail "python3 is needed to read specifications"
n=0
for f in $files; do
  r=$(resolve_in_repo "$f") || fail "$f is not a file inside the repository"
  python3 -I - "$r" <<'PY' || exit 1
import json, re, sys, datetime
p = sys.argv[1]
def real(s):
    if not isinstance(s, str) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", s): return False
    try: datetime.date.fromisoformat(s); return True
    except ValueError: return False
def walk(o, path):
    bad = 0
    if isinstance(o, dict):
        if o.get("deprecated") is True:
            sun = o.get("x-sunset")
            if isinstance(sun, datetime.date) and not isinstance(sun, datetime.datetime): sun = sun.isoformat()
            if not real(sun):
                print("FAIL: %s: deprecated at %s has no valid x-sunset date" % (p, path)); bad = 1
            elif not (isinstance(o.get("x-replacement"), str) and o["x-replacement"].strip()):
                print("FAIL: %s: deprecated at %s has no x-replacement" % (p, path)); bad = 1
        for k, v in o.items(): bad |= walk(v, path + "/" + str(k))
    elif isinstance(o, list):
        for i, v in enumerate(o): bad |= walk(v, path + "/" + str(i))
    return bad
text = open(p, encoding="utf-8").read()
if p.lower().endswith(".json"):
    try: doc = json.loads(text)
    except Exception: print("FAIL: %s is not valid JSON" % p); sys.exit(1)
else:
    try: import yaml
    except ImportError:
        print("FAIL: %s: unsupported: install PyYAML or provide JSON" % p); sys.exit(1)
    try: doc = yaml.safe_load(text)
    except Exception: print("FAIL: %s is not valid YAML" % p); sys.exit(1)
sys.exit(walk(doc, ""))
PY
  n=$((n + 1))
done
pass "$d ($n file(s); every deprecated object carries x-sunset and x-replacement)"
