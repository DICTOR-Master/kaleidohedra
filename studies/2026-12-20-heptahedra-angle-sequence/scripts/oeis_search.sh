#!/bin/bash
# OEIS search on the exact terms (20 Dec 2026; with Claude (Anthropic)). PURPOSE: is any reading, start, or reduced form (divided
# by the gcd of the terms) already in the OEIS? Generic client name, no personal data. Usage: bash oeis_search.sh angle_seq.json
python3 - "$1" <<'PY' | while read -r tag q; do
import json, sys
from math import gcd
from functools import reduce
d = json.load(open(sys.argv[1]))
for nm, v in d.items():
    for rd in ('R1', 'R2'):
        a = v[rd]; g = reduce(gcd, a)
        for st in (0, 1, 2):
            print(f"{nm}:{rd}:start{st}", ','.join(map(str, a[st:st + 8])))
            print(f"{nm}:{rd}:start{st}:div{g}", ','.join(str(x // g) for x in a[st:st + 8]))
PY
  r=$(curl -s -A "seq-lookup" "https://oeis.org/search?q=$q&fmt=json" | python3 -c "import sys,json
d=json.load(sys.stdin); print('no match' if not d else ' '.join('A%06d'%x['number'] for x in d[:5]))")
  echo "$tag $q -> $r"; sleep 1
done
