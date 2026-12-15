"""DICTO 16 Dec 2026: "is it possible to build a shape using all five DICTO Heptahedra and only those five?" (sense 2: a closed
solid, sizes free). Step 1: which faces of the five pieces are SIMILAR (equal angles, proportional sides), so that two kinds,
each scaled, can share a whole face; and the dihedral angle at every edge of each piece. With Claude (Anthropic)."""
import sys, itertools, numpy as np
sys.path.insert(0, '/tmp/hnet/hepta')
from scipy.spatial import ConvexHull
exec(open('/tmp/hnet/hepta/layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); order = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
def faces(V):
    h = ConvexHull(V); g = {}
    for s, e in zip(h.simplices, h.equations): g.setdefault(tuple(np.round(e, 9)), set()).update(s)
    out = []
    for e, vs in g.items():
        P = V[list(vs)]; c = P.mean(0); n = np.array(e[:3]); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        idx = np.array(list(vs))[np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in P])]
        out.append((n, idx))
    return out
def sig(V, idx):
    P = V[idx]; k = len(P); s = []
    for i in range(k):
        a, b, d = P[i - 1], P[i], P[(i + 1) % k]
        ang = np.degrees(np.arccos(np.clip((a - b) @ (d - b) / np.linalg.norm(a - b) / np.linalg.norm(d - b), -1, 1)))
        s.append((float(np.linalg.norm(d - b)), float(ang)))
    L = max(x for x, _ in s); return [(x / L, a) for x, a in s]      # sides scaled to longest = 1 (similarity)
def canon(sg):
    n = len(sg); best = None
    for seq in (sg, [(sg[(i - 1) % n][0], sg[i][1]) for i in range(n)][::-1]):
        for r in range(n):
            c = tuple((round(x, 7), round(a, 5)) for x, a in (seq[r:] + seq[:r])); best = c if best is None or c < best else best
    return best
pieces = {}
for nm in order:
    H = np.array(cut(list(np.array(S[nm][0]))), float); pieces[nm] = H
cls = {}
for nm, H in pieces.items():
    F = faces(H)
    print(f'== {nm}: {len(H)} vertices, {len(F)} faces')
    for n, idx in F:
        c = canon(sig(H, idx)); cls.setdefault(c, []).append(nm)
        print(f'   {len(idx)}-gon angles {[round(a, 3) for _, a in sig(H, idx)]} sides {[round(x, 4) for x, _ in sig(H, idx)]}')
    # dihedral angles (interior) at each edge
    dih = set()
    for (n1, i1), (n2, i2) in itertools.combinations(F, 2):
        if len(set(i1) & set(i2)) == 2: dih.add(round(180 - float(np.degrees(np.arccos(np.clip(n1 @ n2, -1, 1)))), 4))
    print(f'   dihedral angles: {sorted(dih)}')
print('\nface shapes up to similarity shared by different pieces:')
k = 0
for c, v in cls.items():
    if len(set(v)) > 1: k += 1; print(f'   {len(c)}-gon {[a for _, a in c]}: {sorted(set(v))}')
print(f'{len(cls)} face shapes up to similarity; {k} shared between different pieces')
print('FINAL ok' if len(pieces) == 5 and all(len(faces(H)) == 7 for H in pieces.values()) else 'FINAL FAIL (a piece does not have 7 faces)')
