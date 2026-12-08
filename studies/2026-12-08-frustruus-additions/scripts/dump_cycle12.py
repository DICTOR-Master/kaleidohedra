# Frustruus additions (DICTO 8 Dec 2026), step 0: dump the twelve stations of the golden cycle of #35 exactly (Q(sqrt5)).
# Run from inside study 2026-10-16-progenitors (it re-uses that study's own construction scripts, unchanged).
# I ⊂ Cleo star ⊂ D′ ⊂ ID ⊂ O ⊂ rTI ⊂ TI ⊂ H ⊂ jtI ⊂ RT ⊂ M ⊂ I·φ³. The Cleo star is stored as I plus its 20 spike tips (2/3 of the
# way from the centre... exactly: tip = (2/3)·(sum of the face's three corners), as progenitors_exact.py builds it).
# Output: ../2026-12-08-frustruus-additions/data/cycle12.json (each number as [a, b] strings for a + b√5). With Claude (Anthropic).
import builtins, os, json, sys
_open, _chdir = builtins.open, os.chdir
fix = lambda p: os.path.expanduser(p).replace('/kaleidohedra/', '/k-research/') if isinstance(p, str) else p
builtins.open = lambda p, *a, **k: _open(fix(p), *a, **k)
os.chdir = lambda p: _chdir(fix(p))
sys.path.insert(0, fix('~/k-research/studies/2026-10-15-icosa-star-hollow/scripts'))
exec(open('scripts/core_hull_in_cycle.py').read().split("S = dict(C)")[0])
from fractions import Fraction as Fr
S = dict(C)
I = S['I']; Dd = true_corners(st['dodecahedron'])
Dp = [[x * Q(Fr(2, 3)) for x in v] for v in Dd]
tri = [[I[i] for i in idx] for idx in planes(I)]
tips = [[(t[0][k] + t[1][k] + t[2][k]) * Q(Fr(2, 3)) for k in range(3)] for t in tri]
key = lambda V: frozenset(tuple((x.a, x.b) for x in v) for v in V)
assert key(tips) == key(Dp), 'Cleo tips are not (2/3)·D'
RT = S['RT']; IP = S['I·φ³']
sq = lambda v: dot(v, v); RI2 = max((sq(v) for v in RT), key=lambda q: q.f())
fc = [[sum((IP[i][k] for i in idx), Q(0)) / len(idx) for k in range(3)] for idx in planes(IP)]
M = [v for v in RT if sq(v) == RI2] + fc
enc = lambda V: [[[str(x.a), str(x.b)] for x in v] for v in V]
out = {'order': ['I', 'Cleo', 'Dp', 'ID', 'O', 'rTI', 'TI', 'H', 'jtI', 'RT', 'M', 'Ip3'],
       'I': enc(I), 'Cleo_tips': enc(tips), 'Cleo_faces': [[[str(x.a), str(x.b)] for x in v] for t in tri for v in t],
       'Dp': enc(Dp), 'ID': enc(S['ID']), 'O': enc(S['O']), 'rTI': enc(core), 'TI': enc(S['TI']), 'H': enc(S['H']),
       'jtI': enc(hull), 'RT': enc(RT), 'M': enc(true_corners(M)), 'Ip3': enc(IP)}
dst = '../2026-12-08-frustruus-additions/data/cycle12.json'
json.dump(out, _open(dst, 'w'))
print({k: len(v) for k, v in out.items() if k != 'order'})
print('FINAL ok' if len(out['I']) == 12 and len(out['Ip3']) == 12 and len(out['Cleo_tips']) == 20 else 'FINAL FAIL')
