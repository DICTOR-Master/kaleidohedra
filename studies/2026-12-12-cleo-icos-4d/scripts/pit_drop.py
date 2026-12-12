# Pilot (DICTO 12 Dec: "what would happen to the heptahedra build if you increased the scale of the pit drop ... could
# compensation be made"; "pilot"). Cleo-Icos growth: the body of 20 pieces round O has 12 pentagonal pits; the pit at corner V is
# filled exactly by the 5 pieces round the axis O V moved out by (2/3) V (study 2026-11-30-heptahedron-spacefiller). Here the drop
# is k (2/3) V. For k = 1 (control), 1.1, 1.25: overlaps between all 80 pieces, the empty part of each pit, and the gaps opened
# between neighbouring pieces (shared faces at k = 1, their separation at k). Float pilot (1e-9). With Claude (Anthropic).
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
faces = [f for f in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(ico[a] - ico[b]) - 2) < 1e-9 for a, b in itertools.combinations(f, 2))]
O = np.zeros(3)
def piece(f):
    X = [ico[i] for i in f]; pts = [O]
    for i, x in enumerate(X):
        for y in [O] + [X[j] for j in range(3) if j != i]: pts.append(x + (y - x) / 3)
    return np.array(pts)
def H(P):
    h = ConvexHull(P); return h.equations, h.volume
def inter_vol(P, Q):
    A = np.vstack([H(P)[0], H(Q)[0]]); nrm = np.linalg.norm(A[:, :3], axis=1)
    r = linprog(np.r_[0, 0, 0, -1], A_ub=np.c_[A[:, :3], nrm], b_ub=-A[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    if not r.success or r.x[3] < 1e-9: return 0.0
    hs = HalfspaceIntersection(A, r.x[:3]); return ConvexHull(hs.intersections).volume
body = [piece(f) for f in faces]
pits = {}
for v in range(12):
    star = [k for k, f in enumerate(faces) if v in f]; assert len(star) == 5
    V = ico[v]; rim = [V + (ico[j] - V) / 3 for j in range(12) if abs(np.linalg.norm(ico[j] - V) - 2) < 1e-9]
    pits[v] = (star, np.array([2 * V / 3] + rim))
def build(k):
    pcs = [('body', None, P) for P in body]
    for v, (star, _) in pits.items():
        for s in star: pcs.append(('pit', v, body[s] + k * 2 * ico[v] / 3))
    return pcs
for k in (1.0, 1.1, 1.25):
    pcs = build(k)
    ov = sum(inter_vol(a[2], b[2]) for a, b in itertools.combinations(pcs, 2) if np.linalg.norm(a[2].mean(0) - b[2].mean(0)) < 4.5)
    gaps = []
    for v, (star, pit) in pits.items():
        filled = sum(inter_vol(pit, P) for t, w, P in pcs if t == 'pit' and w == v)
        gaps.append(ConvexHull(pit).volume - filled)
    vb = ConvexHull(body[0]).volume
    print(f'k = {k}: total overlap {ov:.3e}; empty part of each pit {np.mean(gaps):.6f} (pit volume {ConvexHull(pits[0][1]).volume:.6f}, piece {vb:.6f})')
# gaps between neighbouring pit stars: pieces of two pits that share a face at k = 1, and their normal separation at k
k1 = build(1.0); shared = []
for (i, a), (j, b) in itertools.combinations(enumerate(k1), 2):
    if a[0] != 'pit' or b[0] != 'pit' or a[1] == b[1]: continue
    ea = H(a[2])[0]
    for e in ea:
        if np.all(np.abs(b[2] @ e[:3] + e[3]) < 1e-9 + 0 * b[2][:, 0]) or (np.sum(np.abs(b[2] @ e[:3] + e[3]) < 1e-9) >= 3 and np.all(b[2] @ e[:3] + e[3] > -1e-9)):
            shared.append((a[1], b[1], e[:3])); break
print('face contacts between pieces of different pits at k = 1:', len(shared))
for k in (1.1, 1.25):
    th = [abs((k - 1) * 2 / 3 * ((ico[w] - ico[v]) @ n)) for v, w, n in shared]
    print(f'k = {k}: those contacts open into slabs of thickness {min(th):.4f} to {max(th):.4f} (k - 1 times {min(th) / (k - 1):.4f} to {max(th) / (k - 1):.4f})')
