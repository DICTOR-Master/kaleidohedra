"""Lean gaps Parts III-VI (29 Dec 2026): horizontal projection of an R3 cell vs the type-4 pentagon. With Claude (Anthropic)."""
import sys; sys.path.insert(0, '.')
import sympy as sp
from gen_reg13 import poly_at
from c13_14viii import pentagon
for a, D in [(sp.Rational(5, 24), sp.Rational(1, 10)), (sp.Rational(1, 6), sp.Rational(1, 4))]:
    vs, inc, fac = poly_at(a, D)
    P = sorted(set((v[0], v[1]) for v in vs))
    def cr(o, p, q): return (p[0]-o[0])*(q[1]-o[1]) - (p[1]-o[1])*(q[0]-o[0])
    lo, hi = [], []
    for p in P:
        while len(lo) >= 2 and cr(lo[-2], lo[-1], p) <= 0: lo.pop()
        lo.append(p)
    for p in reversed(P):
        while len(hi) >= 2 and cr(hi[-2], hi[-1], p) <= 0: hi.pop()
        hi.append(p)
    hull = lo[:-1] + hi[:-1]
    PV, PE = pentagon(a)
    print(f'a = {a}, D = {D}: projection of the cell has {len(hull)} corners {hull}; pentagon corners {sorted(PV)}; same set: {set(hull) == set(PV)}')
