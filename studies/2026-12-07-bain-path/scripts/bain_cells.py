# The Bain path (DICTO 7 Dec 2026: "the RD hemis reforming into truncated octahedrons with odd hexagons"). With Claude (Anthropic). Float.
# Body-centred tetragonal lattice: box a x a x c with an atom at the centre; c/a = sqrt2 is fcc (cell: rhombic dodecahedron), c/a = 1 is
# bcc (cell: truncated octahedron). Volume per atom held fixed. For c/a along the path: the Voronoi cell's faces (sizes), whether its
# hexagons are regular, and where the face structure changes. Controls: the two ends must give RD (12 rhombi) and TO (6 squares + 8 regular hexagons).
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
def cell(r):
    a = (2 / r) ** (1 / 3); c = r * a                                   # volume per atom a^2 c / 2 = 1
    pts = []
    for i, j, k in itertools.product(range(-2, 3), repeat=3):
        pts.append(np.array([i * a, j * a, k * c])); pts.append(np.array([(i + .5) * a, (j + .5) * a, (k + .5) * c]))
    P = np.array([p for p in pts if np.linalg.norm(p) > 1e-9]); nn = np.linalg.norm(P, axis=1); N = P / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; U = np.unique(np.round(V, 9), axis=0); faces = []
    for n, h in zip(N, d):
        on = U[np.abs(U @ n - h) < 1e-8]
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u)
        on = on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))]
        L = [np.linalg.norm(on[k] - on[(k + 1) % len(on)]) for k in range(len(on))]
        faces.append((len(on), max(L) / min(L)))
    return len(U), faces
def describe(r):
    nv, F = cell(r); kinds = {}
    for s, q in F: kinds.setdefault(s, []).append(q)
    txt = ', '.join(f'{len(v)} x {s}-gon' for s, v in sorted(kinds.items()))
    hexes = kinds.get(6, []); irr = max(hexes) if hexes else None
    return nv, txt, irr
ends = []
for r in [1.0, 1.05, 1.1, 1.15, 1.2, 1.25, 1.3, 1.35, 1.4, 2 ** .5]:
    nv, txt, irr = describe(r)
    print(f'c/a = {r:.4f}: {nv} corners; faces {txt}' + (f'; hexagon edge ratio long/short {irr:.4f}' if irr else ''))
    if r in (1.0, 2 ** .5): ends.append((nv, txt, irr))
okTO = ends[0][1] == '6 x 4-gon, 8 x 6-gon' and abs(ends[0][2] - 1) < 1e-6
okRD = ends[1][1] == '12 x 4-gon'
print('control TO at c/a = 1:', okTO, '| control RD at c/a = sqrt2:', okRD)
print('FINAL ok' if okTO and okRD else 'FINAL FAIL (controls)')
