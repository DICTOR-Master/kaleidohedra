"""Exact check (29 Dec 2026): is octahedra.py's TRD (hcp Voronoi cell) a member of Goldberg 12-VI (Lean beeCellPts L d,
Goldberg-world frame: regular hexagon of side 1, z unit)? Face shapes, edge multiset, dihedrals; explicit isometry.
Result (data/trd_vs_12vi.out, FINAL ok): yes. Scaled to hexagon side 1 the TRD is 12-VI at (L, d) = (sqrt2/2, sqrt2/4), d = L/2,
the unique such member; every face angle has cosine +-1/3 (the rhombic-dodecahedron rhomb, true bee-cell caps), every dihedral
angle 120 degrees. Run from this scripts folder with the geom python. With Claude (Anthropic)."""
import sys, io, contextlib, itertools
sys.path.insert(0, '.')
import sympy as sp
from fractions import Fraction as Fr
with contextlib.redirect_stdout(io.StringIO()):
    import octahedra as O8
from pentahedra import Piece
r3, r23 = sp.sqrt(3), sp.sqrt(sp.Rational(2, 3))
Q = lambda x: sp.Rational(x.numerator, x.denominator)
# TRD: hcp lattice coordinates, metric GHCP -> Cartesian
T = Piece(O8.TRD)
cT = lambda p: sp.Matrix([Q(p[0]) + Q(p[1]) / 2, r3 / 2 * Q(p[1]), r23 * Q(p[2])])
# 12-VI: Lean beeCellPts at (L, d) = (2, 1) for the face structure; coordinates symbolic
L, d = sp.symbols('L d', positive=True)
def bee(L_, d_):
    return [(0,0,L_+d_),(0,0,-(L_+d_)),(1,1,L_-d_),(1,1,-(L_-d_)),(-1,0,L_-d_),(-1,0,-(L_-d_)),(0,-1,L_-d_),(0,-1,-(L_-d_)),
            (0,1,L_),(0,1,-L_),(-1,-1,L_),(-1,-1,-L_),(1,0,L_),(1,0,-L_)]
B = Piece(bee(Fr(2), Fr(1)))
zmap = {3: L + d, 1: L - d, 2: L, -3: -(L + d), -1: -(L - d), -2: -L}
cB = lambda p: sp.Matrix([Q(p[0]) - Q(p[1]) / 2, r3 / 2 * Q(p[1]), zmap[int(p[2])]])
def geo(P, cart):
    X = [cart(p) for p in P.pts]
    E = sorted([sp.radsimp((X[i] - X[j]).dot(X[i] - X[j])) for i, j in P.edges], key=lambda e: float(e.subs({L: 2, d: 1})))
    faces = []
    for f in P.faces:
        idx = [k for k, p in enumerate(P.pts) if sum(a * b for a, b in zip(f['n'], p)) == f['c']]
        # cyclic order: walk along hull edges
        es = [e for e in P.edges if e[0] in idx and e[1] in idx]
        cyc = [es[0][0], es[0][1]]
        while len(cyc) < len(idx):
            nxt = [b if a == cyc[-1] else a for a, b in es if cyc[-1] in (a, b) and (b if a == cyc[-1] else a) != cyc[-2]][0]
            cyc.append(nxt)
        n = len(cyc); sides = []; cosang = []
        for k in range(n):
            a, b, c = X[cyc[k - 1]], X[cyc[k]], X[cyc[(k + 1) % n]]
            u, v = a - b, c - b
            sides.append(sp.radsimp((c - b).dot(c - b)))
            cosang.append(sp.radsimp(u.dot(v) / sp.sqrt(u.dot(u) * v.dot(v))))
        nrm = (X[cyc[1]] - X[cyc[0]]).cross(X[cyc[2]] - X[cyc[0]])
        cen = sum(X, sp.zeros(3, 1)) / len(X)
        if nrm.dot(X[cyc[0]] - cen).subs({L: 2, d: 1}) < 0: nrm = -nrm
        faces.append(dict(idx=set(idx), sides=sides, cos=cosang, n=nrm))
    dih = []
    for i, j in P.edges:
        f1, f2 = [f for f in faces if i in f['idx'] and j in f['idx']]
        dih.append(sp.radsimp(-f1['n'].dot(f2['n']) / sp.sqrt(f1['n'].dot(f1['n']) * f2['n'].dot(f2['n']))))
    return X, E, faces, dih
XT, ET, FT, DT = geo(T, cT)
# scale: TRD corner radius (non-apex vertices) -> 1 (12-VI hexagon circumradius = side = 1)
rad2 = sorted(set(sp.radsimp(x[0]**2 + x[1]**2) for x in XT)); print('TRD squared radii of vertices:', rad2)
s = 1 / sp.sqrt(max(rad2))
zs = sorted(set(sp.radsimp(s * x[2]) for x in XT), key=float); print('TRD heights after scaling (hexagon side 1):', zs)
zA, z1, z2 = zs[-1], zs[-2], zs[-3]
Lv, dv = z1, sp.radsimp(zA - z1); print('member: L =', Lv, ' d =', dv, ' check L - d == next height:', sp.simplify(Lv - dv - z2) == 0, ' d/L =', sp.radsimp(dv / Lv))
sub = {L: Lv, d: dv}
XB, EB, FB, DB = geo(B, cB)
XB = [x.subs(sub) for x in XB]
eq = lambda A, C: len(A) == len(C) and all(sp.simplify(a - c) == 0 for a, c in zip(A, C))
srt = lambda A: sorted([sp.radsimp(a) for a in A], key=float)
print('edges', len(ET), len(EB))
print('TRD edge^2 (scaled):', srt([s**2 * e for e in ET])); print('12-VI edge^2:', srt([e.subs(sub) for e in EB]))
print('edge multisets equal:', eq(srt([s**2 * e for e in ET]), srt([e.subs(sub) for e in EB])))
fs = lambda F, k, sub_={}: sorted([tuple(srt([x.subs(sub_) * (k if 0 else 1) for x in f['cos']])) for f in F], key=lambda t: [float(x) for x in t])
print('TRD face angle cosines:', sorted(set(fs(FT, 1)), key=str)); print('12-VI face angle cosines:', sorted(set(fs(FB, 1, sub)), key=str))
print('face angle multisets equal:', fs(FT, 1) == fs(FB, 1, sub) or all(eq(a, b) for a, b in zip(fs(FT, 1), fs(FB, 1, sub))))
fside = lambda F, k, sub_={}: sorted([tuple(srt([x.subs(sub_) * k for x in f['sides']])) for f in F], key=lambda t: [float(x) for x in t])
print('face side-length multisets equal:', all(eq(a, b) for a, b in zip(fside(FT, s**2), fside(FB, 1, sub))))
print('TRD dihedral cosines:', sorted(set(srt(DT)), key=float)); print('12-VI dihedral cosines:', sorted(set(srt([x.subs(sub) for x in DB])), key=float))
print('dihedral multisets equal:', eq(srt(DT), srt([x.subs(sub) for x in DB])))
# explicit isometry: rotations about z by k*30 degrees, with or without the mirror y -> -y
YT = [s * x for x in XT]; SB = set(tuple(sp.radsimp(c) for c in x) for x in XB)
found = []
for k in range(12):
    for m in (1, -1):
        th = sp.pi * k / 6; R = sp.Matrix([[sp.cos(th), -sp.sin(th), 0], [sp.sin(th), sp.cos(th), 0], [0, 0, 1]]) * sp.diag(1, m, 1)
        if set(tuple(sp.radsimp(c) for c in (R * x)) for x in YT) == SB: found.append((30 * k, 'mirror' if m < 0 else 'direct'))
print('isometries (degrees about z, kind) carrying the scaled TRD onto 12-VI(L, d):', found)
# uniqueness: the similarity class fixes the hexagon side, so (L, d) is determined: L = height of the 4-valent ring, d = apex - L
print('TRD similar to 12-VI member: ' + ('YES, unique (L, d) = (%s, %s) at hexagon side 1' % (Lv, dv) if found else 'NO'))
print('control: 12-VI at (2, 1) congruent to scaled TRD?', set(tuple(sp.radsimp(c) for c in x.subs({L: 2, d: 1})) for x in [cB(p) for p in B.pts]) == set(tuple(sp.radsimp(c) for c in x) for x in YT))
print('FINAL ok' if found else 'FINAL: not a member')
