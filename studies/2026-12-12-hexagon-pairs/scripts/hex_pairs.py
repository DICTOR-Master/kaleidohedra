# DICTO 12 Dec 2026: "2 adjacent heptahedra sharing a hexagon of contact, one point up, one point down". Pilot (float, 1e-9):
# for each of the five DICTO Heptahedra, every congruent copy that shares the whole hexagon from the other side (point down);
# classes up to the piece's own symmetry; per class: mirror or direct copy, convex union?, the sum of the two dihedral angles at
# each hexagon edge (180 = the two faces merge flat), centrally symmetric? With Claude (Anthropic).
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
src = open(sys.argv[1]).read()
exec(src.split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); order = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
def kabsch(A, B):  # proper or improper orthogonal R with R A_i = B_i (A, B centred), or None
    M = B.T @ A; U, s, Vt = np.linalg.svd(M); R = U @ Vt
    if np.allclose((R @ A.T).T, B, atol=1e-8): return R
    D = np.diag([1, 1, -1]); R2 = U @ D @ Vt
    return R2 if np.allclose((R2 @ A.T).T, B, atol=1e-8) else None
def dihedral_at(P, a, b, hexn):  # interior dihedral of hull(P) along edge ab, between the hexagon face and the other face
    h = ConvexHull(P); best = []
    for e in h.equations:
        n = e[:3]
        if abs(P[a] @ n + e[3]) < 1e-8 and abs(P[b] @ n + e[3]) < 1e-8 and not np.allclose(n, hexn, atol=1e-6): best.append(n)
    n2 = best[0]; return np.degrees(np.pi - np.arccos(np.clip(hexn @ n2, -1, 1)))
def sig(V):
    d = sorted(np.round([np.linalg.norm(p - q) for p, q in itertools.combinations(V, 2)], 6)); return tuple(d)
out = []
for nm in order:
    T = np.array(S[nm][0]); P = cut(list(T)); apex = P[0]
    # hexagon = the six cut points lying in the outer face plane of T (opposite the apex)
    n = np.cross(T[2] - T[1], T[3] - T[1]); n /= np.linalg.norm(n)
    if (apex - T[1]) @ n > 0: n = -n
    H = [i for i in range(1, 10) if abs((P[i] - T[1]) @ n) < 1e-9]; assert len(H) == 6, (nm, H)
    c = P[H].mean(0); Hc = P[H] - c
    vol = ConvexHull(P).volume; classes = {}
    u0 = Hc[0] / np.linalg.norm(Hc[0]); w0 = np.cross(n, u0); Bm = np.c_[u0, w0, n]
    h2 = np.c_[Hc @ u0, Hc @ w0]
    for perm in itertools.permutations(range(6)):
        M, *_ = np.linalg.lstsq(h2, h2[list(perm)], rcond=None); M = M.T
        if not (np.allclose(M @ M.T, np.eye(2), atol=1e-9) and np.allclose((M @ h2.T).T, h2[list(perm)], atol=1e-9)): continue
        R = Bm @ np.block([[M, np.zeros((2, 1))], [np.zeros((1, 2)), -np.ones((1, 1))]]) @ Bm.T  # in-plane map, n -> -n (point down)
        Q = (R @ (P - c).T).T + c
        U = np.vstack([P, Q]); hu = ConvexHull(U); convex = abs(hu.volume - 2 * vol) < 1e-7
        k = sig(U)
        if k in classes: continue
        # dihedral sums at the six hexagon edges
        sums = []
        ordr = [H[i] for i in np.argsort([np.arctan2(h @ w0, h @ u0) for h in Hc])]
        for i in range(6):
            a, b = ordr[i], ordr[(i + 1) % 6]
            dP = dihedral_at(P, a, b, n)
            qa = np.argmin(np.linalg.norm(Q - P[a], axis=1)); qb = np.argmin(np.linalg.norm(Q - P[b], axis=1))
            dQ = dihedral_at(Q, qa, qb, -n)
            sums.append(round(float(dP + dQ), 4))
        cs = all(np.min(np.linalg.norm(U - (2 * U.mean(0) - p), axis=1)) < 1e-7 for p in U)
        classes[k] = dict(piece=nm, det=int(round(np.linalg.det(R))), convex=bool(convex), sums=sums, central=bool(cs),
                          hull_vs_union=round(hu.volume / (2 * vol), 6), rot_deg=round(float(np.degrees(np.arctan2(M[1, 0], M[0, 0]))), 3), inplane='reflection' if np.linalg.det(M) < 0 else 'rotation')
    for v in classes.values():
        out.append(v)
        kind = ('mirror copy' if v['det'] < 0 else 'direct copy') + (f", in-plane turn {v['rot_deg']} deg" if v['inplane'] == 'rotation' else ', in-plane line reflection')
        print(f"{v['piece']}: {kind}; convex {v['convex']} (hull/union {v['hull_vs_union']}); centrally symmetric {v['central']}; dihedral sums at the 6 hexagon edges {v['sums']}")
import json; json.dump(out, open(sys.argv[2], 'w'), indent=1)
ok = len({v['piece'] for v in out}) == 5 and any(v['central'] and v['convex'] for v in out)
print('classes', len(out)); print('FINAL ok' if ok else 'FINAL fail')
