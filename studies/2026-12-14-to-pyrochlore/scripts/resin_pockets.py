"""Resin pockets of DICTO's five-TO cluster (DICTO 14 Dec 2026: "im thinking of resin fill to see what shape would be sharing the
corners"; "compute five TO resin pockets"). Resin fills the convex hull of the cluster minus the five truncated octahedra. Exact:
hull faces by integer planes, pockets found by sampling (rational grid, 6-connected components), each pocket then rebuilt as an exact
convex polytope (hull planes + the TO faces it lies outside) and CERTIFIED: no overlap with any TO, and the pocket volumes add up exactly
to vol(hull) - 5 vol(TO). If they do not, the pockets are not convex and the script says so. Doubled coordinates, edge 2*sqrt2.
With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as F
from collections import Counter, deque
src = open('tt_corners.py').read(); exec(src[:src.index("ok = rank(")])
NB = [(4, 4, 4), (4, -4, -4), (-4, 4, -4), (-4, -4, 4)]
CEN = [(0, 0, 0)] + NB
def TOat(c): return [(n, d + sum(n[i]*c[i] for i in range(3))) for n, d in TOh]
pts = sorted({tuple(p[i] + c[i] for i in range(3)) for c in CEN for p in TOc})
# hull planes: candidate normals from scipy (float, screening only), then each verified exactly
import numpy as np
from scipy.spatial import ConvexHull
from math import gcd
hc = ConvexHull(np.array(pts, float)); HULL = set()
for simp in hc.simplices:
    a, b, c = (pts[i] for i in simp)
    u = [b[i]-a[i] for i in range(3)]; v = [c[i]-a[i] for i in range(3)]
    n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]); d = sum(n[i]*a[i] for i in range(3))
    s = [sum(n[i]*p[i] for i in range(3)) - d for p in pts]
    if all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d; s = [-x for x in s]
    assert all(x <= 0 for x in s)                                      # exact: every point on the inner side
    g = gcd(gcd(abs(n[0]), abs(n[1])), gcd(abs(n[2]), abs(d))); HULL.add((tuple(x // g for x in n), d // g))
HULL = sorted(HULL)
def inside(x, H, strict=False): return all((sum(n[i]*x[i] for i in range(3)) < d) if strict else (sum(n[i]*x[i] for i in range(3)) <= d) for n, d in H)
def volume(H):
    V = list(inter(H)); tot = F(0)
    if len(V) < 4: return F(0), V, []
    cen = tuple(sum(v[i] for v in V) / len(V) for i in range(3)); faces = []
    for n, d in H:
        on = [v for v in V if sum(n[i]*v[i] for i in range(3)) == d]
        if len(on) < 3: continue
        fc = tuple(sum(v[i] for v in on) / len(on) for i in range(3))
        # order around fc: sort by angle using two exact in-plane axes (float angle only for ordering, area exact)
        import math
        e1 = [on[0][i] - fc[i] for i in range(3)]; e2 = [n[1]*e1[2]-n[2]*e1[1], n[2]*e1[0]-n[0]*e1[2], n[0]*e1[1]-n[1]*e1[0]]
        on.sort(key=lambda v: math.atan2(float(sum((v[i]-fc[i])*e2[i] for i in range(3))), float(sum((v[i]-fc[i])*e1[i] for i in range(3)))))
        faces.append(len(on))
        for k in range(len(on)):
            a, b = on[k], on[(k + 1) % len(on)]
            m = [[a[i]-cen[i], b[i]-cen[i], fc[i]-cen[i]] for i in range(3)]
            det = (m[0][0]*(m[1][1]*m[2][2]-m[1][2]*m[2][1]) - m[0][1]*(m[1][0]*m[2][2]-m[1][2]*m[2][0]) + m[0][2]*(m[1][0]*m[2][1]-m[1][1]*m[2][0]))
            tot += abs(det) / 6
    return tot, V, faces
vH, VH, fH = volume(HULL); vT, _, fT = volume(TOh)
print('hull: faces', dict(Counter(fH)), 'volume', vH, '; TO volume', vT, '; resin volume', vH - 5*vT, flush=True)
TOS = [TOat(c) for c in CEN]
step = F(1, 2); lo = min(min(p) for p in pts); hi = max(max(p) for p in pts)
grid = [lo + step*(k + F(1, 2)) for k in range(int((hi - lo) / step))]
free = {}
for x in itertools.product(grid, repeat=3):
    if inside(x, HULL, True) and not any(inside(x, T) for T in TOS): free[x] = None
print('resin sample points:', len(free), flush=True)
comp = {}; nc = 0
for p in free:
    if p in comp: continue
    comp[p] = nc; q = deque([p])
    while q:
        u = q.popleft()
        for k in range(3):
            for sgn in (1, -1):
                w = tuple(u[i] + (sgn*step if i == k else 0) for i in range(3))
                if w in free and w not in comp: comp[w] = nc; q.append(w)
    nc += 1
groups = [[p for p in comp if comp[p] == g] for g in range(nc)]
print('pockets (sampled components):', nc, 'sizes', sorted(len(g) for g in groups), flush=True)
total = F(0); shapes = Counter(); good = True
for g in groups:
    cut = [(tuple(-x for x in n), -d) for T in TOS for n, d in T if all(sum(n[i]*p[i] for i in range(3)) > d for p in g)]
    P = HULL + cut; v, V, faces = volume(P)
    clash = any(rank(inter(P + T)) == 3 for T in TOS); good &= not clash and v > 0
    total += v; shapes[(len(V), tuple(sorted(Counter(faces).items())), v)] += 1
for (nv, fc, v), m in shapes.items(): print(f'  {m} pocket(s): {nv} corners, faces {dict(fc)} (sides: count), volume {v} = {v / vT} TO')
cert = good and total == vH - 5*vT
print('pocket volumes add up exactly to the resin volume:', total == vH - 5*vT, '; no pocket overlaps a TO:', good)
print('sampled pockets convex and certified:', cert)
# The resin is one piece (above). Split it as the honeycomb does: the other TOs of Kelvin's honeycomb, each cut by the hull.
# Honeycomb centres here: 4(a,b,c), a,b,c all even or all odd (hexagon steps (+-4,+-4,+-4), square steps (+-8,0,0)).
pieces = []
for c in itertools.product(range(-16, 17, 4), repeat=3):
    if len({(x // 4) % 2 for x in c}) != 1 or c in CEN: continue
    P = HULL + TOat(c); v, V, faces = volume(P)
    if v > 0:
        cls = 'square neighbour of the centre TO' if sorted(map(abs, c)) == [0, 0, 8] else ('hexagon neighbour of the centre TO (its free hexagons)' if all(abs(x) == 4 for x in c) else 'further out')
        pieces.append((c, v, len(V), tuple(sorted(Counter(faces).items())), cls))
tot = sum(p[1] for p in pieces)
kinds = Counter((p[4], p[2], p[3], p[1]) for p in pieces)
for (cls, nv, fc, v), m in sorted(kinds.items(), key=lambda kv: -kv[1]): print(f'  {m} x {cls}: {nv} corners, faces {dict(fc)} (sides: count), volume {v} = {v / vT} TO')
split = tot == vH - 5*vT
print('pieces from the honeycomb:', len(pieces), '; volumes add up exactly to the resin volume:', split)
# control: the pieces must not overlap each other or the five TOs (all share only boundary)
ovl = any(rank(inter(HULL + TOat(a[0]) + T)) == 3 for a in pieces for T in TOS)
print('no piece overlaps a TO of the cluster:', not ovl)
print('FINAL ok' if split and not ovl and nc == 1 else 'FINAL FAIL')
