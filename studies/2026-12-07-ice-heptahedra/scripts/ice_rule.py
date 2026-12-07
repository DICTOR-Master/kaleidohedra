# The contact rule of the ice oxygen cells (DICTO 7 Dec 2026, layer-lock thread). With Claude (Anthropic). Float.
# Claim: across a VERTICAL bond (the two atoms of one column) the cells share their first letter: (x, y) | (x, z);
# across a SIDEWAYS bond (upper atom of layer i to lower atom of layer i+1) the letters SWAP: (x, y) | (y, x).
# Check on every bond of a 40-layer random stacking; then count which of the 7 shape-allowed illegal contacts the rule forbids.
import itertools, random, numpy as np
src = open('ice_selfkey.py').read(); exec(src.split('obs = set()')[0])
bad = 0; seen = {'vertical': set(), 'sideways': set()}
for i in range(6, 34):
    for k in (0, 1):
        j = idx[(i, k, 0, 0)]; A = ctype(i, k)
        for t in np.argsort(np.linalg.norm(P - P[j], axis=1))[1:5]:
            li, lk, m, n = lab[t]; B = ctype(li, lk)
            kind = 'vertical' if li == i else 'sideways'; seen[kind].add(tuple(sorted((A, B))))
            ok = (A[0] == B[0]) if kind == 'vertical' else (A == B[::-1])
            bad += not ok
print('bonds violating the rule:', bad)
print('vertical-bond contacts seen:', sorted(seen['vertical'])); print('sideways-bond contacts seen:', sorted(seen['sideways']))
illegal = [('cc', 'hc'), ('cc', 'hh'), ('ch', 'hh'), ('hc', 'hc'), ('hc', 'hh')]
for A, B in illegal:
    v = A[0] == B[0]; s = A == B[::-1]
    print(f'{A}|{B}: allowed across a vertical bond {v}, across a sideways bond {s} ->', 'FORBIDDEN by the rule' if not (v or s) else 'allowed by the rule?!')
print('FINAL ok' if bad == 0 else 'FINAL FAIL (rule violated)')
