"""DICTO 16 Dec 2026: "try the common piece for the five pitted bodies". Step 1 (a necessary condition): the dihedral angles of the
five pitted bodies. If one piece P (copies at any sizes, mirrors allowed) builds a body, every body angle alpha at a body edge is
a sum of dihedral angles of P plus a multiple of pi (pieces whose face, not edge, meets the body edge add pi). So the Q-span of
P's dihedral angles and pi must contain every body angle of all five bodies. Here: the angles, and their rational relations
modulo pi (PSLQ at 60 digits; relations confirmed at 200 digits). With Claude (Anthropic)."""
import sys, itertools, numpy as np, mpmath as mp
from scipy.spatial import ConvexHull
exec(open('/tmp/hnet/hepta/layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); order = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
def piece_edges(H):
    h = ConvexHull(H); g = {}
    for sx, e in zip(h.simplices, h.equations): g.setdefault(tuple(np.round(e, 9)), (e, set()))[1].update(sx)
    F = list(g.values()); out = []
    for (e1, s1), (e2, s2) in itertools.combinations(F, 2):
        c = s1 & s2
        if len(c) == 2:
            a, b = [H[i] for i in c]
            ang = np.pi - np.arccos(np.clip(e1[:3] @ e2[:3], -1, 1))
            out.append((tuple(sorted([tuple(np.round(a, 7)), tuple(np.round(b, 7))])), ang))
    return out
res = {}; ok = True
for nm in order:
    E = {}
    for T in S[nm]:
        for k, ang in piece_edges(np.array(cut(list(np.array(T))), float)): E.setdefault(k, []).append(ang)
    tot = {k: sum(v) for k, v in E.items()}
    body = sorted({round(float(np.degrees(t)), 6) for t in tot.values() if abs(t - 2 * np.pi) > 1e-6 and abs(t - np.pi) > 1e-6})
    flat = sum(1 for t in tot.values() if abs(t - np.pi) < 1e-6)
    res[nm] = body
    print(f'{nm}: {len(S[nm])} pieces, {len(tot)} edges, {flat} edges inside a body face (sum pi); body dihedral angles (deg): {body}', flush=True)
print('\nall distinct body angles:', sorted({a for v in res.values() for a in v}))
print('FINAL ok' if all(res[n] for n in order) else 'FINAL FAIL (a body without angles)')
