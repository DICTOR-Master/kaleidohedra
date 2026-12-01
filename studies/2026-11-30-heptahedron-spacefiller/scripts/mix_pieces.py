# Mixing heptahedra from different solids (1 Dec 2026, DICTO "try mixing pieces from different solids"; with Claude (Anthropic)).
# For the 53 distinct pieces (piece_reps.pkl from piece_table.py, kept corner first): the 7 faces of each cut piece; two faces of
# pieces from different solids can be glued when they have the same shape up to scale (the pieces are defined up to scale) and up to
# reflection (every piece tiles with its mirror image). For each such pair (and each matching of the polygons' vertices), piece B is
# scaled, placed on the other side of piece A's face, and the union is kept if it is convex (hull volume = sum of volumes) and B does
# not overlap A. Reported: the convex two-piece solids, their face counts (faces that become coplanar merge), and which faces merge.
import pickle, itertools, numpy as np
from scipy.spatial import ConvexHull
REP = pickle.load(open('/tmp/piece_reps.pkl', 'rb'))
cut = lambda T: np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def faces(V):
    h = ConvexHull(V); F = {}
    for s, e in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(e, 8)), set()).update(s)
    out = []
    for e, idx in F.items():
        n = np.array(e[:3]); P = V[list(idx)]; c = P.mean(0); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        order = np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in P])
        out.append((n, P[order]))                      # counter-clockwise seen from outside
    return out
def sig(P):                                            # side lengths normalised by the longest, cyclic
    L = [np.linalg.norm(P[(i + 1) % len(P)] - P[i]) for i in range(len(P))]; m = max(L)
    return [x / m for x in L], m
def similar_maps(P, Q):
    """vertex matchings i -> Q[(k - i) % n] (orientation reversed, so B lies on the other side) or with reflection, with scale"""
    n = len(P); out = []
    if len(Q) != n: return out
    for refl in (False, True):
        Qo = Q if refl else Q[::-1]
        for k in range(n):
            Qs = np.roll(Qo, -k, axis=0)
            dp = np.linalg.norm(P[:, None] - P[None], axis=2); dq = np.linalg.norm(Qs[:, None] - Qs[None], axis=2)
            s = dp.max() / dq.max()
            if np.allclose(dp, s * dq, atol=1e-7): out.append((Qs, s, refl))
    return out
def kabsch(A, B):                                      # rotation/reflection + translation taking B onto A (allow det -1)
    ca, cb = A.mean(0), B.mean(0); H = (B - cb).T @ (A - ca); U, S, Vt = np.linalg.svd(H); Rm = Vt.T @ U.T
    return Rm, ca - cb @ Rm.T
pieces = {k: (v[0], v[1], v[2], cut(v[3])) for k, v in REP.items()}
F = {k: faces(p[3]) for k, p in pieces.items()}
found = {}; tried = 0
for (ka, A), (kb, B) in itertools.combinations_with_replacement(sorted(pieces.items()), 2):
    if (A[0], A[1]) == (B[0], B[1]): continue          # pieces of the same solid are not "mixing"
    VA, VB = A[3], B[3]
    for nA, PA in F[ka]:
        for nB, PB in F[kb]:
            if len(PA) != len(PB): continue
            for Qs, s, refl in similar_maps(PA, PB):
                tried += 1
                VBs = VB * s; Qss = Qs * s
                Rm, t = kabsch(PA, Qss)
                VBp = VBs @ Rm.T + t
                if not np.allclose(Qss @ Rm.T + t, PA, atol=1e-6): continue
                if (VBp.mean(0) - PA.mean(0)) @ nA <= 1e-9: continue                         # B must lie outside A's face
                U = np.vstack([VA, VBp]); hU = ConvexHull(U)
                vol = ConvexHull(VA).volume + ConvexHull(VBp).volume
                if abs(hU.volume - vol) > 1e-6 * vol: continue                                 # not convex (or overlapping)
                fac = {}
                for sm, e in zip(hU.simplices, hU.equations): fac.setdefault(tuple(np.round(e, 6)), set()).update(sm)
                kinds = sorted(len(v) for v in fac.values()); verts = len(set(map(tuple, np.round(U[hU.vertices], 6))))
                key = (tuple(kinds), verts, round(hU.volume / max(np.linalg.norm(U[:, None] - U[None], axis=2).ravel()) ** 3, 5))
                found.setdefault(key, []).append((f"{A[0]} {A[1]} ({A[2]})", f"{B[0]} {B[1]} ({B[2]})", len(PA), 'mirror' if refl else ''))
                W = U[hU.vertices]; E = sorted({round(float(np.linalg.norm(W[a] - W[b])), 5) for a, b in itertools.combinations(range(len(W)), 2)})
                DIH = []
                for (e1, i1), (e2, i2) in itertools.combinations(fac.items(), 2):
                    if len(i1 & i2) >= 2: DIH.append(round(float(np.degrees(np.arccos(-np.dot(e1[:3], e2[:3])))), 3))
                found[key][-1] += (E[:4], sorted(set(DIH)))
                if len(found[key]) == 1: pickle.dump({'A': VA, 'B': VBp, 'names': (A[1], B[1])}, open('/tmp/mixed_M.pkl', 'wb'))
print(f"face pairs tried (with matchings): {tried}; convex two-piece solids from different solids: {sum(len(v) for v in found.values())}, {len(found)} distinct shapes")
for key, lst in sorted(found.items(), key=lambda x: (len(x[0][0]), x[0][1])):
    kinds = {k: key[0].count(k) for k in sorted(set(key[0]))}
    print(f"  {len(key[0])} faces {kinds}, {key[1]} vertices: {lst[0][0]} + {lst[0][1]} on a {lst[0][2]}-gon {lst[0][3]}" + (f"  (+{len(lst) - 1} more)" if len(lst) > 1 else ""))
    print(f"     shortest distances {lst[0][4]}, dihedral angles {lst[0][5]}")
print("FINAL ok" if tried > 0 else "FINAL FAIL")
