# Where the merges of the member's whole shells come from (shells.py dump of the merged classes). 23 Dec 2026; with Claude (Anthropic).
# PURPOSE: split X(n) - 12 (the 12 are the point-point coincidences, structure.py) by source: rays of ONE cone (its special plane, a
# rational plane through the axis that is not a mirror plane) or rays of DIFFERENT cones; and by face kind (regular / irregular face).
# Usage: merges.py TAG
import sys, os, json
from collections import Counter
HERE = os.path.dirname(os.path.abspath(__file__))
TAG = sys.argv[1]
r = json.load(open(os.path.join(HERE, f'../results/shells_{TAG}.json')))['shells']
rows = []
for s in r:
    mc = s['member'].get('merged_classes')
    c = Counter()
    for cl in mc:
        rays = cl['rays']
        if all(x['kind'] == 'V' for x in rays): c['point-point'] += len(rays) - 1 + cl['axis']; continue
        cones = {tuple(x['cone']) for x in rays}
        fk = ''.join(sorted({'R' if x['cone'][0] < 122 else 'P' for x in rays}))   # R: cone of a regular face, P: of an irregular face
        src = 'one cone' if len(cones) == 1 else 'different cones'
        c[(src, fk)] += len(rays) - 1 + cl['axis']
    rows.append((s['n'], s['member']['X'], dict(c)))
    print(s['n'], s['member']['X'], {str(k): v for k, v in c.items()})
tot = Counter()
for n, X, c in rows:
    for k, v in c.items(): tot[k] += v
print('sums over the shells:', {str(k): v for k, v in tot.items()})
ok = all(sum(c.values()) == X for n, X, c in rows)
print("FINAL ok" if ok else "FINAL FAIL")
