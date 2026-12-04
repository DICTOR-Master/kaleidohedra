# Plan B (DICTO 5 Dec 2026, "1 ok"): solids made of 2 and 3 copies of the TRD trapezoid pyramid Z and its mirror image, joined
# along whole matching faces in every possible way (any congruent face pair, every matching of corners), keeping the CONVEX
# results, sorted by congruence (mirror images counted as one shape, chirality noted). With Claude (Anthropic).
# This is a SCREEN in double precision (tolerance 1e-9): the shapes it finds are made exact afterwards before any claim.
# Interiors disjoint by the separating-axis test for convex polyhedra; convex = hull volume equals the summed volume.
# Usage: z_glue.py OUT.json
import sys, json, itertools, os
import numpy as np
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
OUT = sys.argv[1]; TOL = 1e-9
spec = kinds.trdp()
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
Z = next(np.array(T, float) for T, l in zip(spec['templates'], spec['labels']) if l == 'Z') @ A.T
Z = Z - Z.mean(0); ZM = Z * np.array([-1, 1, 1])
FACES = [[1, 2, 3, 4], [0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1]]          # base (ordered by kinds.order_face) and the four sides
def outward(V, f):
    """face f ordered so its normal (right-hand rule) points out of V"""
    n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])
    return f if n @ (V[f[0]] - V.mean(0)) > 0 else f[::-1]
FZ = [outward(Z, f) for f in FACES]; FM = [outward(ZM, f) for f in FACES]
PROTO = [(Z, FZ, 'Z'), (ZM, FM, 'M')]
VOL = abs(np.linalg.det(np.array([Z[2] - Z[1], Z[3] - Z[1], Z[0] - Z[1]]))) / 6 + abs(np.linalg.det(np.array([Z[3] - Z[1], Z[4] - Z[1], Z[0] - Z[1]]))) / 6
def frame(p0, p1, p2):
    e1 = p1 - p0; e1 = e1 / np.linalg.norm(e1); n = np.cross(p1 - p0, p2 - p0); n = n / np.linalg.norm(n); return np.array([e1, np.cross(n, e1), n])
def glue_maps(Vt, ft, Vs, fs):
    """proper rigid maps x -> R x + t taking face fs of Vs onto face ft of Vt with opposite orientation (the moved piece on the far side)"""
    out = []
    if len(ft) != len(fs): return out
    P = Vt[ft]; m = len(fs)
    for sh in range(m):
        Qc = Vs[list(reversed([fs[(sh + k) % m] for k in range(m)]))]          # reversed cycle: outward normals opposite
        if not all(abs(np.linalg.norm(Qc[(k + 1) % m] - Qc[k]) - np.linalg.norm(P[(k + 1) % m] - P[k])) < TOL for k in range(m)): continue
        Ft = frame(P[0], P[1], P[2]); Fs = frame(Qc[0], Qc[1], Qc[2])
        R = Ft.T @ Fs; t = P[0] - R @ Qc[0]
        if np.linalg.det(R) < 0: continue
        if np.allclose(Qc @ R.T + t, P, atol=1e-7): out.append((R, t))
    return out
def edges(V, F):
    return [V[f[(k + 1) % len(f)]] - V[f[k]] for f in F for k in range(len(f))]
def normals(V, F):
    return [np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]) for f in F]
def disjoint(a, b):
    (Va, Fa), (Vb, Fb) = a, b
    axes = normals(Va, Fa) + normals(Vb, Fb) + [np.cross(u, v) for u in edges(Va, Fa) for v in edges(Vb, Fb)]
    for ax in axes:
        n = np.linalg.norm(ax)
        if n < 1e-12: continue
        ax = ax / n; pa = Va @ ax; pb = Vb @ ax
        if pa.max() <= pb.min() + TOL or pb.max() <= pa.min() + TOL: return True
    return False
def hullinfo(pts):
    h = ConvexHull(pts); fs = {}
    for eq, s in zip(h.equations, h.simplices): fs.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    corners = sorted(set(i for f in fs.values() for i in f if not straight(pts, i, fs)))
    return h.volume, fs, corners
def straight(pts, i, fs): return False
def merged_faces(pts):
    h = ConvexHull(pts); fs = {}
    for eq, s in zip(h.equations, h.simplices): fs.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    out = []
    for key, idx in fs.items():
        idx = list(idx); n = np.array(key[:3]); c = pts[idx].mean(0); u = pts[idx[0]] - c; w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2((pts[i] - c) @ w, (pts[i] - c) @ u))
        cor = [idx[k] for k in range(len(idx)) if np.linalg.norm(np.cross(pts[idx[k]] - pts[idx[k - 1]], pts[idx[(k + 1) % len(idx)]] - pts[idx[k]])) > 1e-9]
        out.append(cor)
    return h.volume, out
def corners_of(pts):
    vol, F = merged_faces(pts); ids = sorted(set(i for f in F for i in f))
    U = []
    for i in ids:
        if not any(np.linalg.norm(pts[i] - q) < 1e-7 for q in U): U.append(pts[i])
    return vol, F, np.array(U)
def congruent(X, Y):
    if len(X) != len(Y): return None
    dx = np.sort([np.linalg.norm(p - q) for p, q in itertools.combinations(X, 2)]); dy = np.sort([np.linalg.norm(p - q) for p, q in itertools.combinations(Y, 2)])
    if not np.allclose(dx, dy, atol=1e-7): return None
    i0 = 0; tri = next(t for t in itertools.combinations(range(1, len(X)), 3) if abs(np.linalg.det(np.array([X[k] - X[i0] for k in t]))) > 1e-6)
    MX = np.array([X[k] - X[i0] for k in tri])
    for j0 in range(len(Y)):
        for jt in itertools.permutations([j for j in range(len(Y)) if j != j0], 3):
            if any(abs(np.linalg.norm(Y[jt[k]] - Y[j0]) - np.linalg.norm(X[tri[k]] - X[i0])) > 1e-7 for k in range(3)): continue
            MY = np.array([Y[k] - Y[j0] for k in jt]); T = np.linalg.solve(MX, MY).T
            if not np.allclose(T.T @ T, np.eye(3), atol=1e-7): continue
            img = (X - X[i0]) @ T.T + Y[j0]
            if all(min(np.linalg.norm(Y - p, axis=1)) < 1e-7 for p in img): return 'direct' if np.linalg.det(T) > 0 else 'mirror'
    return None
# ---- 2 copies: Z fixed, the second (Z or its mirror) glued on every face pair, every corner matching
two = []
for fi, ft in enumerate(FZ):
    for Vs, Fs, lab in PROTO:
        for fj, fs in enumerate(Fs):
            for R, t in glue_maps(Z, ft, Vs, fs):
                W = Vs @ R.T + t
                if disjoint((Z, FZ), (W, Fs)): two.append(([(Z, FZ, 'Z'), (W, Fs, lab)], f'Z{fi}-{lab}{fj}'))
print('2-copy joins (disjoint interiors):', len(two))
# ---- 3 copies: a third copy glued on any face of either piece of every 2-copy join (convex or not)
three = []
for pcs, tag in two:
    for pi, (Vt, Ft, _) in enumerate(pcs):
        for fi, ft in enumerate(Ft):
            for Vs, Fs, lab in PROTO:
                for fj, fs in enumerate(Fs):
                    for R, t in glue_maps(Vt, ft, Vs, fs):
                        W = Vs @ R.T + t
                        if all(disjoint((V, F), (W, Fs)) for V, F, _ in pcs): three.append((pcs + [(W, Fs, lab)], tag + f'|p{pi}f{fi}-{lab}{fj}'))
print('3-copy joins (disjoint interiors):', len(three))
classes = []
for n, joins in ((2, two), (3, three)):
    for pcs, tag in joins:
        pts = np.vstack([V for V, F, _ in pcs]); vol, F, U = corners_of(pts)
        if abs(vol - n * VOL) > 1e-7: continue                                # not convex
        for cl in classes:
            if cl['n'] == n and len(cl['U']) == len(U):
                c = congruent(cl['U'], U)
                if c: cl['count'] += 1; cl['chirality'].add(c); break
        else:
            classes.append({'n': n, 'U': U, 'faces': sorted(len(f) for f in F), 'count': 1, 'chirality': {'direct'}, 'tag': tag,
                            'labels': ''.join(sorted(l for _, _, l in pcs)), 'pieces': [V.tolist() for V, _, _ in pcs]})
# compare with plan A's classes (prisms from the tiling)
for cl in classes:
    cl['achiral'] = congruent(cl['U'], cl['U'] * np.array([-1, 1, 1])) is not None
print('convex shapes (congruence classes, mirror images together):', len(classes))
for k, cl in enumerate(classes):
    print(f"shape {k}: {cl['n']} copies ({cl['labels']}), faces {len(cl['faces'])} {cl['faces']}, corners {len(cl['U'])}, joins {cl['count']}, "
          f"achiral {cl['achiral']}, first join {cl['tag']}")
# controls: positive = plan A's oblique prism (2 copies, 5 faces) must be among the shapes; negative = a deliberately overlapping pair is
# not 'disjoint'
pos = any(cl['n'] == 2 and cl['faces'] == [3, 3, 4, 4, 4] for cl in classes)
neg = not disjoint((Z, FZ), (Z + 0.01, FZ))
print('control: plan A prism found:', pos, '| overlapping pair rejected:', neg)
json.dump({'note': 'double-precision screen; exact check to follow', 'classes': [dict(cl, U=cl['U'].tolist(), chirality=sorted(cl['chirality'])) for cl in classes]},
          open(OUT, 'w'), indent=1)
print('FINAL ok' if pos and neg else 'FINAL FAIL (control)')
