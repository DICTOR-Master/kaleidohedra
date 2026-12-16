"""DICTO 16 Dec 2026 ("the star then becomes a tetrahedron star no?"): are the six V-grooves of the TT star (setting 2) exactly six small
regular tetrahedra of the core's edge, so that filling them completes the regular tetrahedron? Exact corners; overlap by LP (float).
For each core edge between two hexagons (P, Q): tetrahedron P, Q, M + 2u +- sqrt2 w (M midpoint, u outward unit normal of the edge's
bisecting plane through the core centre, w along u x PQ): the regular tetrahedron with edge PQ = 2 sqrt2 on that side. Coordinates of
R, S are integers here. With Claude (Anthropic)."""
import itertools, numpy as np
from fractions import Fraction as Fr
from scipy.optimize import linprog
exec(open('render_tt_star.py').read().split('vTT = vol(TT)')[0])
F = facets(TT); hexes = [set(Q) for Q in F.values() if len(Q) == 6]
edges = [tuple(sorted(e)) for h1, h2 in itertools.combinations(hexes, 2) for e in [h1 & h2] if len(e) == 2]
star = [TT] + [limb(i, 2) for i in range(4)]; hull = sorted(set(p for P in star for p in P))
Hh = facets(hull); tets = []
for P, Q in edges:
    M = tuple((P[k] + Q[k]) / 2 for k in range(3)); d = sub(Q, P)
    # outward direction from the core centre (origin) perpendicular to PQ
    u = tuple(M[k] - dot(M, d) / dot(d, d) * d[k] for k in range(3))
    w = cross(u, d)
    nu = dot(u, u); nw = dot(w, w)
    # |u| and |w| are sqrt-type: scale so that R - M = 2 u/|u| +- sqrt2 w/|w|: here check numerically then snap to integers
    uf = np.array(u, float) / np.sqrt(float(nu)); wf = np.array(w, float) / np.sqrt(float(nw)); Mf = np.array(M, float)
    R, S = [tuple(Fr(round(x)) for x in Mf + 2 * uf + s * np.sqrt(2) * wf) for s in (1, -1)]
    T = [P, Q, R, S]
    assert all(dot(sub(a, b), sub(a, b)) == 8 for a, b in itertools.combinations(T, 2)), 'not regular'
    tets.append(T)
inhull = all(dot(n, p) <= dd for T in tets for p in T for (n, dd) in Hh)
Hs = [[(np.array(n, float), float(dd)) for (n, dd) in facets(X)] for X in star + tets]; over = []
for i, j in itertools.combinations(range(len(Hs)), 2):
    A = np.array([list(n) + [np.linalg.norm(n)] for n, dd in Hs[i] + Hs[j]]); b = np.array([dd for n, dd in Hs[i] + Hs[j]])
    r = linprog([0, 0, 0, -1], A_ub=A, b_ub=b, bounds=[(None, None)] * 3 + [(0, None)])
    if r.success and r.x[3] > 1e-9: over.append((i, j))
vs = sum(vol(X) for X in star); vt = [vol(T) for T in tets]; vh = vol(hull)
ok = len(tets) == 6 and inhull and not over and vs + sum(vt) == vh
print(f'grooves: {len(tets)} regular tetrahedra of edge 2 sqrt2 (volume {vt[0]} each), all inside the hull {inhull}, overlaps {over or "none"}; star {vs} + {sum(vt)} = {vs + sum(vt)}, hull (regular tetrahedron, edge 10 sqrt2) {vh}')
print('FINAL ok: the six grooves are exactly six small regular tetrahedra; filling all gives the regular tetrahedron' if ok else 'FINAL FAIL')
