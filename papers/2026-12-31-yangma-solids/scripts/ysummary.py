# Summary of the tiling searches (tile_results.json) by kind and size.
import json
from collections import Counter
R = {r['name']: r for r in json.load(open('tile_results.json'))}
N = {o['name']: o for o in json.load(open('new_solids.json'))}
def cls(r):
    f = 'Y' if r.get('fills') == 'yes' and r.get('fills_exact') else ('N' if str(r.get('fills', '')).startswith('no') else ('T' if 'timeout' in str(r.get('fills')) else '?'))
    g = 'Y' if r.get('ftf') == 'yes' and r.get('ftf_exact') else ('N' if str(r.get('ftf', '')).startswith('no') else ('T' if 'timeout' in str(r.get('ftf')) else '?'))
    if r.get('ftf') == 'yes' and not r.get('ftf_exact'): g = 'F!'
    if r.get('fills') == 'yes' and not r.get('fills_exact'): f = 'F!'
    return f + g
for k in ('yangma', 'bienao', 'control'):
    c = Counter(); bysize = {}
    for nm, r in R.items():
        kind = 'control' if nm.startswith('control') else N[nm]['kind']
        if kind != k: continue
        cl = cls(r); c[cl] += 1
        n = 0 if kind == 'control' else N[nm]['n']
        bysize.setdefault(n, Counter())[cl] += 1
        if kind != 'bienao' or cl[0] != 'Y': print(nm, cl, r.get('fills'), r.get('fills_period'), '|', r.get('ftf'), r.get('ftf_period'), r.get('error', ''))
    print(k, dict(c)); print('  by size', {n: dict(v) for n, v in sorted(bysize.items())})
