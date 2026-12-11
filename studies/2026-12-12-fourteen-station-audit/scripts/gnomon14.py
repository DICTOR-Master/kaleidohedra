# #54 Proposition 1 with the fourteen stations (12 Dec 2026): the windows S_j ⊂ s·X ⊂ S_j+1 (1 < s < phi^3) for the cycle's
# own solids, rerun with the Keystone (KS, between D′ and ID) and the Dancing Sun (DS, between OG and rTI) as stations and as
# candidates X. Method and code of studies/2026-11-21-gaps-batch-b/scripts/gnomon_open.py (part a), unchanged where every
# solid is in Q(sqrt5) (exact); where DS takes part (its corners lie in Q(sqrt2, sqrt3, sqrt5)) the same functions run on
# 70-digit numbers with comparisons at 1e-45 (DS rebuilt exactly as in audit14.py, then evaluated). The star test uses one face
# cone of I: every station is invariant under the rotations of I (DS is chiral: its corner set is a rotation orbit), and the
# rotations are transitive on the faces. With Claude (Anthropic).
import json, os, sys, itertools
from fractions import Fraction as Fr
import numpy as np, sympy as sp, mpmath as mp
from scipy.spatial import ConvexHull
GO = '~/k-research/studies/2026-11-21-gaps-batch-b/scripts/gnomon_open.py'
__file__ = GO
exec(open(GO).read().split('def part_a')[0])
ST = '~/k-research/studies/'
mp.mp.dps = 70
TOL = mp.mpf('1e-45')
R5 = mp.sqrt(5)
class MP:
    __slots__ = ('v',)
    def __init__(s, x):
        if isinstance(x, MP): s.v = x.v
        elif isinstance(x, Q5): s.v = mp.mpf(x.a.numerator) / x.a.denominator + mp.mpf(x.b.numerator) / x.b.denominator * R5
        elif isinstance(x, Fr): s.v = mp.mpf(x.numerator) / x.denominator
        else: s.v = mp.mpf(x)
    def __add__(s, o): return MP(s.v + MP(o).v)
    __radd__ = __add__
    def __sub__(s, o): return MP(s.v - MP(o).v)
    def __rsub__(s, o): return MP(MP(o).v - s.v)
    def __neg__(s): return MP(-s.v)
    def __mul__(s, o): return MP(s.v * MP(o).v)
    __rmul__ = __mul__
    def __truediv__(s, o): return MP(s.v / MP(o).v)
    def __rtruediv__(s, o): return MP(MP(o).v / s.v)
    def __lt__(s, o): return s.v < MP(o).v - TOL
    def __le__(s, o): return s.v <= MP(o).v + TOL
    def __gt__(s, o): return s.v > MP(o).v + TOL
    def __ge__(s, o): return s.v >= MP(o).v - TOL
    def __eq__(s, o): return abs(s.v - MP(o).v) <= TOL
    def __hash__(s): return hash(round(float(s.v), 7))
    def __float__(s): return float(s.v)
    def __repr__(s): return mp.nstr(s.v, 30)

# an exact Q5 meeting a 70-digit MP hands the operation to MP (only in the DS path)
for _op in ('__add__', '__radd__', '__sub__', '__rsub__', '__mul__', '__rmul__', '__truediv__', '__lt__', '__le__', '__gt__', '__ge__', '__eq__'):
    def _mk(op, orig):
        def f(s, o):
            if isinstance(o, MP): return getattr(MP(s), op)(o)
            return orig(s, o)
        return f
    setattr(Q5, _op, _mk(_op, getattr(Q5, _op)))
Q5.__hash__ = lambda s: hash((s.a, s.b))
raw = json.load(open(ST + '2026-10-25-gnomon-shapes/stations-exact.json'))
S = {k: [tuple(Q5(Fr(c[0]), Fr(c[1])) for c in p) for p in v] for k, v in raw.items()}
S['KS'] = [tuple(Q5(Fr(c[0]), Fr(c[1])) for c in p) for p in json.load(open(ST + '2026-12-10-loose-step-dprime-id/data_keystone_exact.json'))['KS']]
# DS exact (sympy), as in audit14.py
src = open(os.path.join(os.path.dirname(os.path.abspath(sys.argv[0])), 'audit14.py')).read()
ds_code = src[src.index('# (1b) DS exact'):src.index("print('DS corners'")]
r5 = sp.sqrt(5); phi = (1 + r5) / 2
ex = lambda c: sp.Rational(c[0]) + sp.Rational(c[1]) * r5
EX = {'OG': [sp.Matrix([ex(c) for c in v]) for v in raw['OG']]}
fl = lambda x: mp.mpf(str(sp.N(x, 80)))
g = dict(globals()); exec(ds_code, g)
DSx = g['DS']
DSm = [tuple(MP(fl(x)) for x in p) for p in DSx]
names = ["I", "Cleo star", "D′", "KS", "ID", "OG", "DS", "rTI", "TI", "H", "jtI", "RT", "M", "I·φ³"]
NT = len(names) - 1   # steps per turn
ptsQ = {n: S[n] for n in names if n in S}
ptsQ["Cleo star"] = S["I"] + S["Cleo star tips"]
ptsM = {n: [tuple(MP(x) for x in p) for p in v] for n, v in ptsQ.items()}
ptsM['DS'] = DSm
tipsQ = S["Cleo star tips"]; tipsM = [tuple(MP(x) for x in p) for p in tipsQ]
FQ, FM = {}, {}
for n in names:
    if n != 'DS': FQ[n], hull = facets(ptsQ[n])
    FM[n], hull = facets(ptsM[n])
    if n not in ('Cleo star',): assert len(hull.vertices) == len(ptsM[n]), n
print('facets:', {n: len(FM[n]) for n in names}, flush=True)
nest = []
for j in range(len(names) - 1):
    lo, up = names[j], names[j + 1]
    nest.append(all(dot(u, p) <= c for u, c in FM[up] for p in ptsM[lo]))
check('every nesting S_j ⊂ hull(S_j+1) holds (13 steps)', all(nest), str(nest))
PHI3M = MP(PHI3)
chain = [(n, 0) for n in names] + [(n, 1) for n in names[1:]]
res = []
for i, X in enumerate(names):
    if X == 'Cleo star': continue
    for j in range(i, i + NT):
        (Lo, mlo), (Up, mup) = chain[j], chain[j + 1]
        useM = 'DS' in (X, Lo, Up)
        pts, F, tips, one, P3 = (ptsM, FM, tipsM, MP(1), PHI3M) if useM else (ptsQ, FQ, tipsQ, Q5(1), PHI3)
        PL = pts[Lo] if mlo == 0 else scale(P3, pts[Lo])
        FU = F[Up] if mup == 0 else [(tuple(x / P3 for x in u), c) for u, c in F[Up]]
        lo = maxq([h(PL, u) / c for u, c in F[X]])
        hi = minq([c / h(pts[X], u) for u, c in FU])
        star = (Up == 'Cleo star')
        if star:
            hi2 = star_hi(pts[X], F[X], pts['I'], tips, P3 if mup else one)
            hi = hi2 if hi2 < hi else hi
        lo_eff = lo if lo > one else one
        hi_eff = hi if hi < P3 else P3
        if lo_eff < hi_eff: nonempty = True
        elif lo_eff == hi_eff: nonempty = (one < lo_eff and lo_eff < P3)
        else: nonempty = False
        res.append(dict(X=X, gap=f"{Lo}{'·φ³' if mlo else ''} → {Up}{'·φ³' if mup else ''}", lo=repr(lo), hi=repr(hi),
                        lo_f=float(lo), hi_f=float(hi), window=nonempty, exact=not useM, touching=bool(lo == hi),
                        steps=(j + 1) - i if nonempty else None))
wins = [r for r in res if r['window']]
check(f'windows computed for 13 convex solids × 13 gaps', len(res) == 13 * 13)
print('\nWINDOWS (14 stations):', len(wins))
for r in wins:
    print(f"  {r['X']:6s} in {r['gap']:22s} s in [{r['lo_f']:.10f}, {r['hi_f']:.10f}]  {'touching both' if r['touching'] else ''}"
          f"  {'exact Q(sqrt5)' if r['exact'] else '70 digits'}  ({r['steps']} steps)")
old = json.load(open(ST + '2026-11-21-gaps-batch-b/data/gnomon_open.json'))
oldw = old['a']['nonempty'] if 'a' in old else old.get('nonempty', [])
oldset = {(r['X'], r['gap']) for r in oldw}; newset = {(r['X'], r['gap']) for r in wins}
print('\n12-station windows:', len(oldset), '; kept with the same gap:', len(oldset & newset))
print('  gone:', sorted(oldset - newset)); print('  new:', sorted(newset - oldset))
json.dump(dict(windows=res, nonempty=wins), open(os.path.join(os.path.dirname(os.path.abspath(sys.argv[0])), '..', 'data', 'gnomon14.json'), 'w'), indent=1, default=str)
print('FINAL ok' if all(c[0] == 'PASS' for c in checks) else 'FINAL FAIL')
