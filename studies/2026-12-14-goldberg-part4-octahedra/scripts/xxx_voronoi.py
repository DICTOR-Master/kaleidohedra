"""Part IV (16 Dec 2026): 8-XXX, third reading, from Goldberg's drawing (p334): the piece 3113-(12) has THREE hexagons, so each piece
meets all three others (one cut face each): the four pieces meet at the centre like the cells of four points. Construction: a
symmetry group G of order 4 of the regular hexagonal prism (D2 with the horizontal 2-fold axes through vertices, D2 through edge
midpoints (same up to turning), C2v, C2h); one point p; piece = prism points nearer p than its three images (Voronoi cell of the orbit,
cut by the prism). The pieces are carried onto each other by G, so they are congruent and fill the prism. Scan p on a grid, heights
h = 0.5 .. 1.5 (edge 1). Float survey. With Claude (Anthropic)."""
import numpy as np
exec(open('xxx_halves.py').read().split('found = {}')[0])
def rotz(t): c, s = np.cos(t), np.sin(t); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
def rotax(u): u = np.array(u, float) / np.linalg.norm(u); return 2 * np.outer(u, u) - np.eye(3)
Cz = rotz(np.pi); Mz = np.diag([1, 1, -1.])
GROUPS = {'D2 (axes through vertices)': [Cz, rotax([1, 0, 0]), rotax([0, 1, 0])],
          'C2v (mirrors through vertices)': [Cz, np.diag([1, -1, 1.]), np.diag([-1, 1, 1.])],
          'C2h': [Cz, Mz, -np.eye(3)],
          'D2 mixed: C2 about x + mirror z + ...': [rotax([1, 0, 0]), Mz, rotax([1, 0, 0]) @ Mz]}
found = {}
for h in (0.5, 0.75, 1.0, 1.5):
    C = np.array([(np.cos(k * np.pi / 3), np.sin(k * np.pi / 3), z) for k in range(6) for z in (h, -h)]); H0 = ConvexHull(C).equations
    for gname, G in GROUPS.items():
        for x in np.linspace(-0.9, 0.9, 13):
            for y in np.linspace(-0.85, 0.85, 13):
                for z in np.linspace(-0.9 * h, 0.9 * h, 9):
                    p = np.array([x, y, z]); cuts = []
                    ok = True
                    for g in G:
                        q = g @ p
                        if np.linalg.norm(q - p) < 1e-3: ok = False; break
                        n = (p - q) / np.linalg.norm(p - q); cuts.append((1, n, (p + q) / 2))   # keep n.(x - m) >= 0: nearer p
                    if not ok: continue
                    R = region_off(H0, cuts)
                    if R is None: continue
                    g_ = sig(R); s = f'F{g_[1]} E{g_[2]} {g_[0]}'
                    key = (h, gname, s)
                    if key not in found: found[key] = tuple(np.round(p, 3))
for (h, g, s), p in sorted(found.items()):
    if s.startswith('F8') or '3113' in s: print(f'h {h}, {g}: {s} at p = {p}{"   <- Goldberg 8-XXX" if s.endswith("3113-(12)") else ""}')
print('all octahedra kinds found:', sorted({s for (h, g, s) in found if s.startswith('F8')}))
print('survey report (no claim)')
