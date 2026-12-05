#!/usr/bin/env python3
"""The Penta-die cut into DICTO Heptahedra (5 Dec 2026, DICTO's construction of #126 applied to the Penta-die).
With Claude (Anthropic).

The Penta-die (DICTO's name; the first certified closing die of O in rTI, study 2026-12-04-gap-R14-L4): the 12 face
directions of the dodecahedron orbit at support number 1 and the 60-face orbit of un((1 - s) D + s I), D = (0, phi, 1),
I = (1, phi^2, 0), at support number `dep`. Representative member as in that study's render_closing_die.py:
s = (411/625 + 3289/5000)/2, dep = 1.001814023056679. Double precision.

#126 convention (app hepta.js heptaTetrahedra 'D'; paper #126 Section 8): cut the solid from its centre O into the
tetrahedra (O, F, a, b), F the face centre and ab an edge of the face; cut the three outer corners F, a, b of each by the
plane parallel to the opposite face a third of the way along its edges, keeping O (heptaPiece). Face centre here: the mean
of the face's corners (as in hepta.js), which lies on every mirror of the face.

Checks: die type (72 pentagons, 110 corners, 80 of degree 3, 30 of degree 4); face stabilisers; tetrahedron kinds up to
direct congruence and up to mirror (O fixed, outer corners in any order); each heptahedron 7 faces (3 triangles,
3 pentagons, 1 hexagon), volume 8/9 of its tetrahedron; chirality of each tetrahedron and heptahedron (improper
self-congruence search); the #126 tiling (piece + point reflection, lattice of the edges (2/3)(Xi - O)) rebuilt for every
kind and checked for cover and overlap at random points (numeric control).
-> data/penta_die_heptahedra.json
"""
import json, itertools, sys, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull

phi = (1 + 5 ** .5) / 2
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)
# ---- the group Ih in the dice frame (as in the gap-R14-L4 study's screen.py)
def rotm(axis, ang):
    a = un(axis); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K
def closure(gens):
    G = [np.eye(3)]; k = 0
    while k < len(G):
        for g in gens:
            h = g @ G[k]
            if not any(np.abs(h - x).max() < 1e-9 for x in G): G.append(h)
        k += 1
    return G
P3 = np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0.]])
IH = closure([P3, rotm((0, 0, 1), np.pi), -np.eye(3), rotm((0, phi, 1), 2 * np.pi / 5)])
assert len(IH) == 120
def orbit(v):
    out = []
    for g in IH:
        w = g @ un(v)
        if not any(np.abs(w - x).max() < 1e-9 for x in out): out.append(w)
    return np.array(out)
Dax, Iax = un((0, phi, 1)), un((1, phi ** 2, 0))
s = (411 / 625 + 3289 / 5000) / 2; dep = 1.001814023056679
U = np.vstack([orbit(Dax), orbit(un((1 - s) * Dax + s * Iax))]); DD = np.r_[np.ones(12), dep * np.ones(60)]
assert len(U) == 72
hs = HalfspaceIntersection(np.hstack([U, -DD[:, None]]), np.zeros(3))
Vraw = hs.intersections
V = []
for p in Vraw:
    if not any(np.linalg.norm(p - q) < 1e-9 for q in V): V.append(p)
V = np.array(V)
F = []
for i in range(72):
    on = np.where(np.abs(V @ U[i] - DD[i]) < 1e-9)[0]
    c = V[on].mean(0); e1 = un(V[on[0]] - c); e2 = np.cross(U[i], e1)
    F.append([int(j) for j in on[np.argsort(np.arctan2((V[on] - c) @ e2, (V[on] - c) @ e1))]])
deg = np.bincount([j for f in F for j in f], minlength=len(V))
die_ok = len(V) == 110 and all(len(f) == 5 for f in F) and sorted(np.bincount(deg)[3:5]) == [30, 80]
print(f"Penta-die: {len(F)} faces {sorted(set(len(f) for f in F))}-gons, {len(V)} corners, degrees {dict(zip(*np.unique(deg, return_counts=True)))}")

# ---- face stabilisers and face centres
stab = []
for i, f in enumerate(F):
    S = set(map(tuple, np.round(V[f], 8)))
    G = [g for g in IH if np.abs(g @ U[i] - U[i]).max() < 1e-9 and set(map(tuple, np.round(V[f] @ g.T, 8))) == S]
    stab.append(G)
c_on_mirror = True
for i in range(12, 72):
    G = stab[i]; assert len(G) == 2
    g = [h for h in G if np.abs(h - np.eye(3)).max() > 1e-9][0]
    assert abs(np.linalg.det(g) + 1) < 1e-9 and abs(np.trace(g) - 1) < 1e-9          # a reflection
    c = V[F[i]].mean(0); c_on_mirror &= np.linalg.norm(g @ c - c) < 1e-12
    if i == 12:
        # the mirror normal: eigenvector of g with eigenvalue -1
        w, X = np.linalg.eigh((g + g.T) / 2); mn = X[:, np.argmin(w)]
        on_mirror = [int(j) for j in F[i] if abs(V[j] @ mn) < 1e-9]
        print(f"irregular face 12: stabiliser order 2 (identity + reflection, mirror normal {np.round(mn, 6)}); corners on the mirror: {len(on_mirror)}")
print("stabiliser orders: regular", sorted(set(len(stab[i]) for i in range(12))), "irregular", sorted(set(len(stab[i]) for i in range(12, 72))),
      "| vertex-mean centre on the mirror:", c_on_mirror)
stab_ok = all(len(stab[i]) == 10 for i in range(12)) and all(len(stab[i]) == 2 for i in range(12, 72)) and c_on_mirror

# ---- tetrahedra (O, Fc, a, b)
O = np.zeros(3); TET = []
for i, f in enumerate(F):
    c = V[f].mean(0)
    for k in range(5):
        TET.append((i, np.array([O, c, V[f[k]], V[f[(k + 1) % 5]]])))
assert len(TET) == 360
def keys(T, nd=8):
    """direct key and mirror key of a tetrahedron with O = T[0] fixed and the outer corners in any order"""
    kd, km = [], []
    for p in itertools.permutations((1, 2, 3)):
        X = T[list(p)]
        L = tuple(np.round([np.linalg.norm(X[0]), np.linalg.norm(X[1]), np.linalg.norm(X[2]),
                            np.linalg.norm(X[0] - X[1]), np.linalg.norm(X[1] - X[2]), np.linalg.norm(X[0] - X[2])], nd))
        sg = int(np.sign(np.linalg.det(X - T[0])))
        kd.append((L, sg)); km.append(L)
    return min(kd), min(km)
cls_d, cls_m = {}, {}
for i, T in TET:
    kd, km = keys(T)
    cls_d.setdefault(kd, []).append(i); cls_m.setdefault(km, []).append(i)
print(f"tetrahedron kinds: {len(cls_m)} up to mirror, {len(cls_d)} up to direct congruence")

def piece(T):
    P = [T[0]] + [2 / 3 * T[i] + 1 / 3 * T[j] for i in (1, 2, 3) for j in range(4) if j != i]
    return np.array(P)
def faces(P):
    hull = ConvexHull(P); out = {}
    for eq, simp in zip(hull.equations, hull.simplices):
        out.setdefault(tuple(np.round(eq, 7)), set()).update(simp)
    res = []
    for key, idx in out.items():
        idx = list(idx); n = np.array(key[:3]); c = P[idx].mean(0); u = un(P[idx[0]] - c); w = np.cross(n, u)
        idx.sort(key=lambda j: np.arctan2((P[j] - c) @ w, (P[j] - c) @ u)); res.append((n, key[3], idx))
    return res, hull.volume
def improper_self(P, tol=1e-7):
    """search for an improper isometry mapping the point set P onto itself (P chiral iff none)"""
    n = len(P); c = P.mean(0); Q = P - c
    D0 = np.round(np.linalg.norm(Q[:, None] - Q[None], axis=2), 6)
    base = None
    for a, b, d in itertools.permutations(range(n), 3):
        M = np.array([Q[a], Q[b], Q[d]])
        if abs(np.linalg.det(M)) > 1e-3: base = (a, b, d, M); break
    a, b, d, M = base
    sig = lambda i: tuple(sorted(D0[i]))
    for a2, b2, d2 in itertools.permutations(range(n), 3):
        if sig(a2) != sig(a) or sig(b2) != sig(b) or sig(d2) != sig(d): continue
        M2 = np.array([Q[a2], Q[b2], Q[d2]])
        R = np.linalg.solve(M, M2).T          # R @ M[k] = M2[k]
        if np.abs(R @ R.T - np.eye(3)).max() > 1e-6 or np.linalg.det(R) > 0: continue
        Y = Q @ R.T
        if all(np.min(np.linalg.norm(Q - y, axis=1)) < tol for y in Y): return R
    return None

def shape(P, idx):
    pts = P[idx]; n = len(idx)
    L = [float(np.linalg.norm(pts[(k + 1) % n] - pts[k])) for k in range(n)]
    A = [float(np.degrees(np.arccos(np.clip(un(pts[k - 1] - pts[k]) @ un(pts[(k + 1) % n] - pts[k]), -1, 1)))) for k in range(n)]
    return dict(corners=n, edges=[round(x, 6) for x in L], angles_deg=[round(x, 4) for x in A])

# name the kinds: regular faces R; irregular: S (the triangle on the edge the mirror bisects), A/A' (next to it),
# B/B' (at the corner on the mirror); direct kinds of a mirror pair get suffixes +/-
kinds = []
for km, faces_i in cls_m.items():
    members = [(i, T) for i, T in TET if keys(T)[1] == km]
    T0 = members[0][1]; P = piece(T0)
    fs, vol = faces(P)
    tv = abs(np.linalg.det(T0[1:] - T0[0])) / 6
    tet_mirror = improper_self(T0) is not None
    pc_mirror = improper_self(P) is not None
    dk = sorted({keys(T)[0] for _, T in members})
    kinds.append(dict(km=km, members=members, T0=T0, P=P, fs=fs, vol=vol, tv=tv, tet_achiral=tet_mirror,
                      piece_achiral=pc_mirror, n_direct=len(dk), regular=members[0][0] < 12))
# label irregular kinds by position of the triangle relative to the corner on the mirror (face 12)
def label(k):
    if k["regular"]: return "R"
    i = 12; f = F[i]; w, X = np.linalg.eigh(np.eye(3)); g = [h for h in stab[i] if np.abs(h - np.eye(3)).max() > 1e-9][0]
    w, X = np.linalg.eigh((g + g.T) / 2); mn = X[:, np.argmin(w)]
    apex = [k2 for k2 in range(5) if abs(V[f[k2]] @ mn) < 1e-9][0]
    for t in range(5):
        T = TET[5 * i + t][1]
        if keys(T)[1] == k["km"]:
            dist = min((t - apex) % 5, (apex - t - 1) % 5)    # triangle t = (f[t], f[t+1])
            return {0: "B", 1: "A", 2: "S"}[dist]
for k in kinds: k["name"] = label(k)
kinds.sort(key=lambda k: "RSAB".index(k["name"]))

ok = die_ok and stab_ok
out = dict(note="Penta-die heptahedra, double precision; representative member s = (411/625+3289/5000)/2, depth 1.001814023056679",
           die=dict(vertices=V.tolist(), faces=F), kinds=[])
for k in kinds:
    cnt = [len(f[2]) for f in k["fs"]]
    seven = sorted(cnt) == [3, 3, 3, 5, 5, 5, 6]
    planar = all(np.linalg.svd(k["P"][f[2]] - k["P"][f[2]].mean(0))[1][2] < 1e-12 for f in k["fs"])
    vr = k["vol"] / k["tv"]
    ok &= seven and planar and abs(vr - 8 / 9) < 1e-9
    nmem = len(k["members"])
    print(f"kind {k['name']}: {nmem} tetrahedra, {k['n_direct']} direct kind(s); tetrahedron achiral {k['tet_achiral']}; heptahedron faces {sorted(cnt)} planar {planar}; "
          f"volume {k['vol']:.10f} = {vr:.12f} x tetrahedron {k['tv']:.10f}; heptahedron achiral {k['piece_achiral']}")
    # consistency: a chiral piece must split into 2 direct kinds of equal size; an achiral one into 1
    ok &= (k["n_direct"] == (1 if k["piece_achiral"] else 2)) and (k["tet_achiral"] == k["piece_achiral"])
    tri = [shape(k["P"], f[2]) for f in k["fs"]]
    out["kinds"].append(dict(name=k["name"], tetrahedra=nmem, direct_kinds=k["n_direct"], tetrahedron_OFab=k["T0"].tolist(),
                             tetrahedron_volume=k["tv"], heptahedron_vertices=k["P"].tolist(),
                             heptahedron_faces=[[int(j) for j in f[2]] for f in k["fs"]], face_shapes=tri, heptahedron_volume=k["vol"],
                             tetrahedron_achiral=k["tet_achiral"], heptahedron_achiral=k["piece_achiral"]))
tot = sum(len(k["members"]) for k in kinds)
vol_die = ConvexHull(V).volume; vol_tets = sum(abs(np.linalg.det(T[1:] - T[0])) / 6 for _, T in TET)
print(f"total tetrahedra {tot}; their volume {vol_tets:.12f} vs die {vol_die:.12f}")
ok &= tot == 360 and abs(vol_tets - vol_die) < 1e-9
expected_counts = {"R": 60, "S": 60, "A": 120, "B": 120}
ok &= {k["name"]: len(k["members"]) for k in kinds} == expected_counts

# ---- the #126 tiling rebuilt for every kind (numeric control): piece + point reflection through the parallelepiped centre,
# translated by i a1 + j a2 + k a3, ai = (2/3)(Xi - O); random points in a box: each must lie in exactly one tile (away from
# boundaries); negative control: cut 2/5 instead of 1/3 must leave gaps or overlaps.
rng = np.random.default_rng(126)
def tile_check(T, cut=1 / 3, npts=4000):
    P = np.array([T[0]] + [(1 - cut) * T[i] + cut * T[j] for i in (1, 2, 3) for j in range(4) if j != i])
    a = np.array([2 / 3 * (T[i] - T[0]) for i in (1, 2, 3)]); cen = T[0] + a.sum(0) / 2; Q = 2 * cen - P
    hP, hQ = ConvexHull(P).equations, ConvexHull(Q).equations
    lo, hi = P.min(0), P.max(0); pts = lo + rng.random((npts, 3)) * (hi - lo)
    counts = np.zeros(npts, int); edge = np.zeros(npts, bool)
    for ijk in itertools.product(range(-6, 7), repeat=3):
        t = np.array(ijk) @ a
        for h in (hP, hQ):
            m = (pts - t) @ h[:, :3].T + h[:, 3]
            counts += (m.max(1) < -1e-9); edge |= np.abs(m.max(1)) <= 1e-9
    good = ~edge
    return int((counts[good] == 1).sum()), int(good.sum()), int((counts[good] == 0).sum()), int((counts[good] > 1).sum()), \
        abs(ConvexHull(P).volume + ConvexHull(Q).volume - abs(np.linalg.det(a)))
for k in kinds:
    one, n, gap, over, dv = tile_check(k["T0"])
    print(f"tiling {k['name']}: {one}/{n} sample points in exactly one tile (gaps {gap}, overlaps {over}); piece + reflection - cell volume {dv:.1e}")
    ok &= one == n and dv < 1e-9
    out["kinds"][[x["name"] for x in out["kinds"]].index(k["name"])]["tiling_control"] = dict(points=n, exactly_one=one)
one, n, gap, over, dv = tile_check(kinds[1]["T0"], cut=2 / 5)
print(f"negative control (cut 2/5, kind {kinds[1]['name']}): {one}/{n} in exactly one tile, gaps {gap}, overlaps {over}")
ok &= (gap + over) > 0
json.dump(out, open("data/penta_die_heptahedra.json", "w"), indent=1)
print("FINAL ok" if ok else "FINAL FAIL")
