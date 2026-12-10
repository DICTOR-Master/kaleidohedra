# Survey for the Lean roadmap L2.3 (DICTO 11 Dec 2026): for each of the ten convex golden shells, every edge angle of both solids
# grouped by its class (square class of tan²θ in K = Q(√5); rational multiples of π apart), with the class's edge count and
# whether its net coefficient vanishes. A class with nonzero net coefficient that no other edge angle shares is the easiest to
# isolate in Lean (DehnNonzero.tmul_sum_ne_zero_of_isolated). Exact, as dehn.py. With Claude (Anthropic).
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from frust_lib import *  # noqa
from dehn_lib import *   # noqa
HERE = os.path.dirname(os.path.abspath(__file__))
Dg = json.load(open(os.path.join(HERE, '..', 'data', 'cycle12.json')))
keys = ['I', 'Dp', 'ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M', 'Ip3']
EL = {k: edge_list(hull(dec(Dg[k]))) for k in keys}
C, Lg = Classes(), Lengths()
def neg(el): return [(-w, q, c2, s) for w, q, c2, s in el]
rows = []
for a, b in zip(keys, keys[1:]):
    el = EL[b] + neg(EL[a])
    cnt = {}
    for w, q, c2, s in el:
        t = C.add(c2, s)
        k = 'Qpi' if t is None else str(t[0]) if t[0] != 'flag' else 'flag'
        cnt[k] = cnt.get(k, 0) + 1
    D = dehn_full(el, C, Lg)
    nz = sorted(str(k) for k in D)
    rows.append(dict(pair=f'{a} ⊂ {b}', classes_present=cnt, nonzero=nz))
    print(f'{a} ⊂ {b}: present {cnt}; nonzero {nz}', flush=True)
for a, b in zip(keys, keys[1:]):
    el = EL[b] + neg(EL[a]); ang = {}
    for w, q, c2, s in el:
        t = C.add(c2, s)
        if t is None or t[0] in ('flag', 0): continue
        key = (t[0], repr(c2), s, str(t[1]))
        ang[key] = ang.get(key, 0) + 1
    print(f'  {a} ⊂ {b}: Kummer-class angles', sorted(ang.items()), flush=True)
reps = [str(r) for r in C.reps]
print('class representatives tan²θ:', reps)
json.dump(dict(rows=rows, reps=reps), open(os.path.join(HERE, '..', 'data', 'survey_l23.json'), 'w'), indent=1, ensure_ascii=False)
ok = len(rows) == 10 and all(r['nonzero'] for r in rows)   # Theorem 5: every shell has D != 0
print('FINAL ok' if ok else 'FINAL FAIL: a shell with D = 0 or a missing shell')
