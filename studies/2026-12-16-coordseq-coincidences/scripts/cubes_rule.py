"""Test of the cube pattern seen in the pilot (16 Dec 2026): (a) an atom is a corner of a cube of edge a (the cubic-diamond cell) only
if the stacking has two neighbouring c letters within reach; (b) the number of such cubes at an atom is fixed by the five letters
k-2..k+2 around its bilayer (and its lower/upper place). Every stacking of period <= PMAX. Reports key conflicts for (b), and for (a)
every atom with cubes whose window has no 'cc', and every window with 'cc' and no cubes. With Claude (Anthropic)."""
import os, itertools, numpy as np
from collections import defaultdict
src = open('atom_cubes.py').read()
exec(src.split('NB = int')[0]); NB = int(os.environ.get('NB', '8')); PMAX = int(os.environ.get('PMAX', '10')); A = 4 / 3 ** .5
exec('def canon' + open('shape_vs_count.py').read().split('def canon')[1].split('words = set()')[0])
def ncubes(st, k, u):
    S = shells(st, k, u, NB); P = np.array([pos(v) for sh in S for v in sh]); O = P[0]
    key = {tuple(np.round(q, 5)) for q in P}; V = P[1:] - O; W = V[abs(np.linalg.norm(V, axis=1) - A) < 1e-5]; n = 0
    for x, y, z in itertools.combinations(W, 3):
        if abs(x @ y) < 1e-6 and abs(x @ z) < 1e-6 and abs(y @ z) < 1e-6 and all(tuple(np.round(O + c, 5)) in key for c in (x + y, x + z, y + z, x + y + z)): n += 1
    return n
words = set()
for p in range(2, PMAX + 1):
    for w in itertools.product('ABC', repeat=p):
        w = ''.join(w)
        if all(w[i] != w[(i + 1) % p] for i in range(p)): words.add(canon(w))
tab = defaultdict(set); bad_a = []
for st in sorted(words, key=lambda x: (len(x), x)):
    lab = hc(st)
    for k in range(len(st)):
        win = ''.join(lab[(k + j) % len(st)] for j in range(-2, 3))
        for u in (0, 1):
            n = ncubes(st, k, u); tab[(win, u)].add(n)
            if n and 'cc' not in win: bad_a.append((st, k, u, win, n))
    print(st, lab, 'done', flush=True)
conf = {k: v for k, v in tab.items() if len(v) > 1}
nocube_cc = sorted(k for k, v in tab.items() if 'cc' in k[0] and v == {0})
print(len(words), 'stackings;', len(tab), 'windows; window conflicts for (b):', conf)
print('(a) atoms with cubes but no cc in the window:', bad_a[:20], len(bad_a))
print('windows with cc but no cubes:', nocube_cc)
for (w, u), v in sorted(tab.items()): print(f'   {w} {"upper" if u else "lower"}: {sorted(v)}')
print('FINAL ok' if not conf and not bad_a else 'FINAL: pattern fails, see above')
