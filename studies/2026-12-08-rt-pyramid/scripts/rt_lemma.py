#!/usr/bin/env python3
# DICTO · dictospheres.com — Gap B: the facts behind "the RT centre pyramid does not tile space" (DICTO 8 Dec 2026). With Claude (Anthropic).
# Exact in Z[phi] (geom.py of study 2026-11-21-rt-pyramids-sat; the RT with corners in the module of the six 5-fold vectors).
# Theorem (README): the RT centre pyramid does not tile space (any tiling by congruent copies, mirror copies allowed; periodic or not;
# edge to edge NOT assumed). Proof: (1) dihedral angles 72 (base edges), 72 (lateral edges to 5-fold corners), 120 (lateral edges to
# 3-fold corners): round a generic point of an edge the other pieces fill 288 or 240 degrees with lune tips (72 or 120) and half-planes (180);
# the only fillings are tips alone, so no edge point lies inside a face of another piece and every piece there has an edge on the same line.
# (2) Edge to edge is forced: the piece q beside face f of p at edge e = [X, Y] has an edge on line XY; if it ran past X (or stopped short at
# Z inside e), the other edge of f at X (of q's face at Z) would enter the inside of q's face (of f): excluded by (1). So q has the edge
# [X, Y]. (3) Face to face: q's face in the half-plane of f leaves X and Y in the same directions as f (else again an edge inside a face),
# so it is f (both triangles, or both rhombi, of the same shape). (4) The side triangle is scalene, so the piece across a side face has its apex
# at the same point and is the mirror image in that face; that plane is a mirror of the RT, so the neighbour is another pyramid of the same
# RT; the 30 pyramids are joined through side faces, so every apex carries a whole RT, and the tiling is a tiling by translates of one RT,
# impossible by the same angle count (144 + 144 a + 180 b = 360 has no solution).
# Checked here exactly: the three dihedral angles; the angle arithmetic; the side triangle's three squared edge lengths are distinct; every side
# plane is a mirror of the RT's corner set; the 30 pyramids are connected through shared side triangles; the RT dihedral is 144.
# Controls (must PASS): the cube centre pyramid (C6) and the RD centre pyramid, which DO tile space, fail hypothesis (1) (180 is a sum of their
# angles: 4 x 45, 3 x 60), so the argument does not apply to them; the regular-tetrahedron check of the angle routine (70.53: cos = 1/3).
import sys, os, itertools
import numpy as np
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-11-21-rt-pyramids-sat/scripts'))
from geom import kind_data, to3, zf, zdot, zcross, zmul, zsign
def Z(a, b=0): return np.array([a, b], dtype=np.int64)
def eq(x, y): return bool(np.all(x == y))
def faces(V):
    Vf = zf(V); b = Vf[1:] - Vf[1:].mean(0); n = np.cross(b[0], b[1]); u = b[0] / np.linalg.norm(b[0]); w = np.cross(n / np.linalg.norm(n), u)
    o = [1 + i for i in np.argsort(np.arctan2(b @ w, b @ u))]
    F = [[0, o[k], o[(k + 1) % 4]] for k in range(4)] + [o]; S = V.sum(0); N = []
    for f in F:
        nn = zcross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])
        if zsign(zdot(nn, 5 * V[f[0]] - S)) < 0: nn = -nn
        N.append(nn)
    return F, N
def angle_class(n1, n2):
    """interior dihedral from outward normals: returns cos^2 as float and the exact class among 45, 60, 72, 90, 120 (or None)"""
    d = zdot(n1, n2); a = zdot(n1, n1); b = zdot(n2, n2); lhs = zmul(Z(4), zmul(d, d)); ab = zmul(a, b)
    # cos(theta) = -d / sqrt(ab); classes by cos^2 (4 cos^2 = 2 for 45, 1 for 60 and 120, 2 - phi for 72, 0 for 90) and the sign of -d
    s = -zsign(d)
    for name, c4, sg in (('45', Z(2), 1), ('60', Z(1), 1), ('72', Z(2, -1), 1), ('90', Z(0), 0), ('120', Z(1), -1), ('144', Z(1, 1), -1),
                         ('70.53', None, 1)):
        if c4 is None:
            if eq(zmul(Z(9), zmul(d, d)), ab) and s == sg: return name
            continue
        if eq(lhs, zmul(c4, ab)) and (s == sg): return name
    return None
def angles_of(kind):
    E, T = kind_data(kind); V = to3(T[0], E); F, N = faces(V); out = {}
    for fi, fj in itertools.combinations(range(5), 2):
        sh = set(F[fi]) & set(F[fj])
        if len(sh) == 2:
            i, j = sorted(sh); out[(i, j)] = angle_class(N[fi], N[fj])
    return V, F, N, out, E, T
def fillings(angles):
    """for each edge angle a: can 360 - a be written as a sum of piece angles and at least one 180 (an edge point inside a face)?"""
    vals = sorted({int(round(float(x))) for x in angles}); bad = []
    for a in vals:
        for faces_ in (1, 2):
            rest = 360 - a - 180 * faces_
            if rest < 0: continue
            if rest == 0 or any(sum(c) == rest for r in range(1, 6) for c in itertools.combinations_with_replacement(vals, r)): bad.append((a, faces_))
    return bad
ok = True
V, F, N, ang, E, T = angles_of('RT')
print('RT pyramid dihedral angles by edge (apex = corner 0):', ang)
lat = {e: a for e, a in ang.items() if 0 in e}; base = {e: a for e, a in ang.items() if 0 not in e}
ok &= sorted(base.values()) == ['72'] * 4 and sorted(lat.values()) == ['120', '120', '72', '72']
bad = fillings(['72', '120'])
print('RT: an edge point inside a face would need 360 = own angle + 180 (or 360) + piece angles; possible cases:', bad or 'none')
ok &= not bad
# side triangle scalene
for f in F[:4]:
    L = [zdot(V[f[a]] - V[f[b]], V[f[a]] - V[f[b]]) for a, b in ((0, 1), (0, 2), (1, 2))]
    ok &= all(not eq(L[x], L[y]) for x, y in ((0, 1), (0, 2), (1, 2)))
print('side triangles scalene (squared edge lengths, a + b phi):', [tuple(map(int, l)) for l in L], ok)
# mirrors: every side plane of every pyramid maps the RT's corner set to itself
corners = {tuple(map(tuple, to3(t, E)[r])) for t in T for r in range(1, 5)}
mir = True
for t in T:
    Vt = to3(t, E); Ft, Nt = faces(Vt)
    for fi in range(4):
        n = Nt[fi]; nn = zdot(n, n)
        for c in corners:
            c = np.array(c); x = np.array([zmul(nn, c[k]) for k in range(3)]) - np.array([zmul(zmul(Z(2), zdot(n, c)), n[k]) for k in range(3)])
            # x = nn * (reflection of c); compare with nn * corner for some corner
            if not any(eq(x, np.array([zmul(nn, np.array(d)[k]) for k in range(3)])) for d in corners): mir = False; break
print('every side plane (through the apex) is a mirror of the RT corner set:', mir); ok &= mir and len(corners) == 32
# connectivity of the 30 pyramids through shared side triangles
tri = {}
for k, t in enumerate(T):
    Vt = to3(t, E); Ft, _ = faces(Vt)
    for f in Ft[:4]: tri.setdefault(frozenset(tuple(map(tuple, Vt[r])) for r in f), []).append(k)
adj = {k: set() for k in range(30)}
for ks in tri.values():
    assert len(ks) == 2; adj[ks[0]].add(ks[1]); adj[ks[1]].add(ks[0])
seen = {0}; fr = [0]
while fr: fr = [m for k in fr for m in adj[k] if m not in seen and not seen.add(m)]
print('30 pyramids, each side triangle shared by exactly two; connected through side triangles:', len(seen) == 30); ok &= len(seen) == 30
# RT dihedral 144 = twice the base-edge angle; 144 a + 180 b = 360 has no solution with a >= 1
rt = [(a, b) for a in range(0, 3) for b in range(0, 2) if 144 + 144 * a + 180 * b == 360]
print('RT dihedral = 2 x 72 = 144; 360 = 144 + 144 a + 180 b:', rt or 'no solution'); ok &= not rt
# controls
for kind in ('C6', 'RD'):
    _, _, _, a2, _, _ = angles_of(kind); vals = sorted(set(a2.values()))
    b2 = fillings(vals)
    print(f'control {kind} pyramid: dihedral angles {vals}; an edge point can lie inside a face: {bool(b2)} {b2[:3]} (must be True: it tiles)')
    ok &= bool(b2) and None not in vals
E3 = np.array([[[1, 0], [1, 0], [1, 0]], [[1, 0], [-1, 0], [-1, 0]], [[-1, 0], [1, 0], [-1, 0]], [[-1, 0], [-1, 0], [1, 0]]], dtype=np.int64)
n1 = zcross(E3[1] - E3[0], E3[2] - E3[0]); n2 = zcross(E3[3] - E3[0], E3[1] - E3[0])
cen = E3.sum(0)
if zsign(zdot(n1, 4 * E3[0] - cen)) < 0: n1 = -n1
if zsign(zdot(n2, 4 * E3[0] - cen)) < 0: n2 = -n2
tet = angle_class(n1, n2); print('control regular tetrahedron dihedral (cos = 1/3):', tet); ok &= tet == '70.53'
print('FINAL ok' if ok else 'FINAL FAIL')
