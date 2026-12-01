# Does the mixed solid (triakis tetrahedron piece + tetrahedron piece) tile space? (1 Dec 2026, DICTO "yes test the tiling and
# render it"; with Claude (Anthropic)). Necessary: Dehn invariant zero (it is: a union of two space-fillers). Tests: (1) by
# translations alone it tiles iff it is a parallelohedron: centrally symmetric with centrally symmetric faces (Minkowski-Venkov);
# (2) two copies (either handedness) glued face to face on congruent faces: is the pair convex and a parallelohedron? Then the pair,
# hence the solid, tiles. Negative results say only that these kinds of tiling do not exist.
import pickle, itertools, numpy as np
from scipy.spatial import ConvexHull
D = pickle.load(open('/tmp/mixed_M.pkl', 'rb')); A, B = D['A'], D['B']
U = np.vstack([A, B]); h = ConvexHull(U); M = np.unique(np.round(U[h.vertices], 9), axis=0)
def faces(V):
    h = ConvexHull(V); F = {}
    for s, e in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(e, 7)), set()).update(s)
    out = []
    for e, idx in F.items():
        n = np.array(e[:3]); P = V[list(idx)]; c = P.mean(0); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        out.append((n, P[np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in P])]))
    return out
def csym(P):
    c = P.mean(0); Q = 2 * c - P
    return all(np.min(np.linalg.norm(P - q, axis=1)) < 1e-6 for q in Q)
def parallelohedron(V):
    return csym(V) and all(csym(P) for _, P in faces(V))
print(f"mixed solid: {len(M)} vertices, faces {sorted(len(P) for _, P in faces(M))}, volume {ConvexHull(M).volume:.6f}")
print(f"(1) parallelohedron (tiles by translations alone): {parallelohedron(M)}")
def kabsch(Pa, Pb):
    ca, cb = Pa.mean(0), Pb.mean(0); H = (Pb - cb).T @ (Pa - ca); Us, S, Vt = np.linalg.svd(H); R = Vt.T @ Us.T
    return R, ca - cb @ R.T
FM = faces(M); vol = ConvexHull(M).volume; pairs = 0; convex_pairs = []; tiling = []
for (nA, PA), (nB, PB) in itertools.product(FM, FM):
    if len(PA) != len(PB): continue
    n = len(PA)
    for refl in (False, True):
        Qo = PB if refl else PB[::-1]
        for k in range(n):
            Qs = np.roll(Qo, -k, axis=0)
            if not np.allclose(np.linalg.norm(PA[:, None] - PA[None], axis=2), np.linalg.norm(Qs[:, None] - Qs[None], axis=2), atol=1e-7): continue
            R, t = kabsch(PA, Qs); M2 = M @ R.T + t
            if not np.allclose(Qs @ R.T + t, PA, atol=1e-6) or (M2.mean(0) - PA.mean(0)) @ nA <= 1e-9: continue
            pairs += 1
            W = np.vstack([M, M2]); hw = ConvexHull(W)
            if abs(hw.volume - 2 * vol) < 1e-6 * vol:
                Wv = np.unique(np.round(W[hw.vertices], 9), axis=0); convex_pairs.append((len(PA), len(Wv)))
                if parallelohedron(Wv): tiling.append((len(PA), len(Wv)))
print(f"(2) glued pairs tried: {pairs}; convex pairs: {len(convex_pairs)} {convex_pairs}; parallelohedra among them: {len(tiling)} {tiling}")
verdict = "TILES (a pair is a parallelohedron)" if tiling else "no tiling of these two kinds (translations alone; a convex pair tiling by translations) - question open beyond"
print("verdict:", verdict)
print("FINAL ok" if pairs > 0 else "FINAL FAIL (no gluings tried)")
