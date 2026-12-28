"""Part VII (28 Dec): which plane through an axis of the truncated octahedron gives Goldberg's 12-VIII row (1981 table: faces by
sides 8,7,6,5,4,3 = 1,0,4,1,5,1; 30 edges)? Column order checked on 12-VII (0,0,4,0,8,0 -> 4 hexagons + 8 quadrilaterals = 28 edges, as
printed) and 12-VII-0 (12 quadrilaterals = 24 edges). Planes through the centre containing a 4-fold, 3-fold or 2-fold axis, turned
about it in 0.25 deg steps; also all planes through the centre (sphere grid). Control: the plane x = 0 gives 1 octagon, 4 hexagons,
the square x = 2 and 4 triangles (10 faces)."""
import numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
H0 = [(e, 2.0) for e in np.vstack([np.eye(3), -np.eye(3)])] + [(np.array([a, b, c], float), 3.0) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
def half(n):
    H = H0 + [(np.asarray(n, float), 0.0)]
    A = np.array([h[0] for h in H]); b = np.array([h[1] for h in H])
    V = HalfspaceIntersection(np.c_[A, -b], -0.3 * np.asarray(n) / np.linalg.norm(n) * 0.5).intersections
    V = np.unique(np.round(V, 9), axis=0)
    cnt = {}
    for a, bb in zip(A, b):
        on = V[np.abs(V @ a - bb) < 1e-7]
        if len(on) >= 3:
            r = np.linalg.matrix_rank(on - on[0], tol=1e-7)
            if r == 2: cnt[len(on)] = cnt.get(len(on), 0) + 1
    return cnt
want = {8: 1, 6: 4, 5: 1, 4: 5, 3: 1}
def row(c): return tuple(c.get(k, 0) for k in (8, 7, 6, 5, 4, 3))
ctl = row(half((1, 0, 0))); ctl_ok = ctl == (1, 0, 4, 0, 1, 4)   # x = 0 splits the squares y, z = +-2 through two corners into triangles
print('control x=0:', ctl, 'expect (1,0,4,0,1,4): 1 octagon, 4 hexagons, square x=2, 4 triangles:', ctl_ok)
HITS = {}
for name, ax in (('4-fold', (0, 0, 1)), ('3-fold', (1, 1, 1)), ('2-fold', (1, 1, 0))):
    ax = np.array(ax, float); ax /= np.linalg.norm(ax); u = np.cross(ax, [0.3, 0.7, 0.1]); u /= np.linalg.norm(u); w = np.cross(ax, u)
    hits = []; seen = {}
    for t in np.arange(0, 180, 0.25):
        n = np.cos(np.radians(t)) * u + np.sin(np.radians(t)) * w
        r = row(half(n)); seen[r] = seen.get(r, 0) + 1
        if r == row(want): hits.append(t)
    HITS[name] = len(hits)
    print(f'{name}: rows seen {sorted(seen.items(), key=lambda x: -x[1])[:6]}; Goldberg row at {len(hits)} of 720 angles' + (f' ({hits[0]:.2f}..{hits[-1]:.2f})' if hits else ''), flush=True)
# all planes through the centre
cnt = 0; tot = 0; axes_hit = []
for th in np.radians(np.arange(1, 90, 2)):
    for ph in np.radians(np.arange(0, 90, 2)):
        n = (np.sin(th) * np.cos(ph), np.sin(th) * np.sin(ph), np.cos(th)); tot += 1
        if row(half(n)) == row(want): cnt += 1
print(f'all planes through the centre (one octant grid): Goldberg row for {cnt} of {tot} normals')
ok = ctl_ok and HITS['4-fold'] > 0 and HITS['3-fold'] == 0 and HITS['2-fold'] == 0
print('FINAL ok' if ok else 'FINAL FAIL')
