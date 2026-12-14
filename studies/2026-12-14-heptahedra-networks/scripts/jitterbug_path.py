"""Seams along the jitterbug (14 Dec 2026; with Claude (Anthropic)). Stages up to scale: corners (0, ±1, ±t) and cyclic shifts, 20 triangles
(8 equilateral, 12 isosceles); t = 1 the cuboctahedron (squares split), t = phi the icosahedron. Faces from the hull at t = 1.3 (fixed for
t > 1). For each wall: Z' = i(t) X + j(t) Y + k(t) Z exactly (lattice points continue iff i, j, k are whole numbers), and the bend cos(t). Prints the wall kinds, p, q as functions of t, and the t in
[1, phi] where p, q are whole numbers. FINAL ok iff 30 walls, t = 1 seamless and t = phi all seams (as jitterbug.py, seams_exact.py)."""
import itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull
t = sp.symbols('t', positive=True); f = (1 + sp.sqrt(5)) / 2
base = [(0, a, b * t) for a in (1, -1) for b in (1, -1)]
cyc = lambda v: [v, (v[2], v[0], v[1]), (v[1], v[2], v[0])]
V = [sp.Matrix(w) for v in base for w in cyc(v)]
num = np.array([[float(x.subs(t, 1.3)) for x in v] for v in V]); h = ConvexHull(num)
faces = sorted({tuple(sorted(s)) for s in h.simplices}); assert len(faces) == 20
kinds = {}; nw = 0; at1 = []; atphi = []; exprs = set()
for F, G in itertools.combinations(faces, 2):
    sh = sorted(set(F) & set(G))
    if len(sh) != 2: continue
    nw += 1; X, Y = V[sh[0]], V[sh[1]]; Z = V[(set(F) - set(sh)).pop()]; Z2 = V[(set(G) - set(sh)).pop()]
    c = sp.Matrix.hstack(X, Y, Z).LUsolve(Z2).applyfunc(sp.simplify)     # Z' = iX + jY + kZ
    key = f"(i, j, k) = ({c[0]}, {c[1]}, {c[2]})"
    if key not in kinds: print('  REP', key, 'X', list(X), 'Y', list(Y), 'Z', list(Z), "Z'", list(Z2))
    kinds[key] = kinds.get(key, 0) + 1; exprs |= set(c)
    at1.append(all(sp.simplify(x.subs(t, 1)).is_integer for x in c))
    atphi.append(all(sp.nsimplify(sp.simplify(x.subs(t, f))).is_integer for x in c))
for k, v in kinds.items(): print(f"  {v} walls: {k}")
whole = set()
for expr in exprs:
    if expr.free_symbols:
        for n in range(-4, 5):
            for r in sp.solve(sp.Eq(expr, n), t):
                if r.is_real and 1 - 1e-12 <= float(r) <= float(f) + 1e-12: whole.add((str(expr), n, sp.nsimplify(r)))
print('stages t in [1, phi] where a coefficient is a whole number:', sorted(whole, key=lambda x: float(x[2])))
print(f"walls {nw}; seamless at t = 1: {all(at1)}; seams everywhere at t = phi: {not any(atphi)}")
print('FINAL ok' if nw == 30 and all(at1) and not any(atphi) else 'FINAL FAIL')
