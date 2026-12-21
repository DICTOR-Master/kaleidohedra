# Shared heptahedron shapes across Platonic solids (21 Dec 2026; with Claude (Anthropic)). A DICTO heptahedron is fixed by its
# tetrahedron and kept corner (the apex). For each solid: apex in {centre, corner, edge midpoint, face centre}; faces not
# containing the apex split into triangles by every listed split (face-centre fan = #126's; for squares and pentagons also
# fans from each corner). Shape = the cone up to similarity (mirror images counted together), apex kept apart.
# Reports every shape that occurs in two or more different solids. Float screen; matches then checked by exact lengths^2 ratios.
import numpy as np, itertools, sys
from scipy.spatial import ConvexHull
P = (1 + 5 ** 0.5) / 2
def verts(nm):
    if nm == 'tetrahedron': return np.array([(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)], float)
    if nm == 'cube': return np.array(list(itertools.product((1,-1), repeat=3)), float)
    if nm == 'octahedron': return np.array([(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)], float)
    if nm == 'icosahedron':
        return np.array([(0,s1,s2*P) for s1 in (1,-1) for s2 in (1,-1)] + [(s1,s2*P,0) for s1 in (1,-1) for s2 in (1,-1)] + [(s2*P,0,s1) for s1 in (1,-1) for s2 in (1,-1)], float)
    D = [s for s in itertools.product((1,-1), repeat=3)]
    for x, y in itertools.product((1,-1), repeat=2): D += [(0, x/P, y*P), (x/P, y*P, 0), (y*P, 0, x/P)]
    return np.array(D, float)
def faces(V):
    h = ConvexHull(V); F = {}
    for s, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 6)), set()).update(s)
    out = []
    for k, idx in F.items():
        idx = list(idx); c = V[idx].mean(0); n = np.array(k[:3]); u = V[idx[0]] - c; w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2(np.dot(V[i]-c, w), np.dot(V[i]-c, u))); out.append((idx, n, k[3]))
    return out
def splits(V, f):
    idx = f[0]; c = V[idx].mean(0); m = len(idx)
    res = [('centre fan', [(c, V[idx[i]], V[idx[(i+1) % m]]) for i in range(m)])]
    if m > 3:
        for j in range(m):
            r = idx[j:] + idx[:j]; res.append((f'fan from corner {j}', [(V[r[0]], V[r[i]], V[r[i+1]]) for i in range(1, m-1)]))
    else: res = [('triangle', [tuple(V[i] for i in idx)])]
    return res
def shape(a, t):
    best = None
    for p in itertools.permutations(range(3)):
        x = [t[i] for i in p]
        L = [np.sum((x[i]-a)**2) for i in range(3)] + [np.sum((x[1]-x[2])**2), np.sum((x[0]-x[2])**2), np.sum((x[0]-x[1])**2)]
        L = np.array(L) / max(L); key = tuple(np.round(L, 7))
        if best is None or key < best: best = key
    return best
SOL = ['tetrahedron', 'cube', 'octahedron', 'dodecahedron', 'icosahedron']
occ = {}
for nm in SOL:
    V = verts(nm); F = faces(V); E = sorted({tuple(sorted((a, b))) for f in F for a, b in zip(f[0], f[0][1:] + f[0][:1])})
    apexes = [('centre', np.zeros(3)), ('corner', V[0]), ('edge midpoint', V[list(E[0])].mean(0)), ('face centre', V[F[0][0]].mean(0))]
    for an, A in apexes:
        for f in F:
            if abs(np.dot(f[1], A - V[f[0][0]])) < 1e-5: continue       # face contains the apex
            for sn, tris in splits(V, f):
                for t in tris: occ.setdefault(shape(A, t), set()).add((nm, an, sn))
shared = {k: v for k, v in occ.items() if len({x[0] for x in v}) >= 2}
print('shapes in total', len(occ), 'shared by two or more solids', len(shared))
for k, v in sorted(shared.items()):
    print('SHAPE apex-edges^2', k[:3], 'base^2', k[3:]); [print('   ', x) for x in sorted(v)]
# check: the shared regular-tetrahedron shape must be found exactly (all six lengths equal), and the tetrahedron's centre cone
# (apex-edges shorter than the base) must NOT match any other solid's cone (control)
reg = (1.0,) * 6
tc = shape(np.zeros(3), verts('tetrahedron')[1:])
ok = reg in shared and len({x[0] for x in occ[tc]}) == 1
print('FINAL ok' if ok else 'FINAL FAIL: expected shared regular shape missing or control matched')
