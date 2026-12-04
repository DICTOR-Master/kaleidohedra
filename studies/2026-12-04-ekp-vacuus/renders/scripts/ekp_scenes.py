# DICTO · dictospheres.com — scenes for the EKP-Vacuus figure (study 2026-12-04-ekp-vacuus): in the EKP cell (#8) the
# dodecahedron with its twelve pits ending at the cell's twelve icosahedron nodes is the Vacuus-Solid (dodecahedron, 5 - 2 sqrt5)
# (#123), and its polar twin in the unit sphere, the Vacuus-Polaris, is the cell's great stellated dodecahedron: both on the same
# 32 nodes. Geometry: ../../data/geometry.json, written by scripts/ekp_vacuus.py from the exact Q(sqrt5) points (job ekpvac,
# FINAL ok, 38 of 38 checks); re-checked here in floats (equal edges, nodes shared). House three.js renderer (render3d.py copied
# unchanged from study 2026-12-04-star-law, which copied it from the #118 v2 gold standard). Colours: dodecahedron violet
# #8a5cc4, icosahedron blue #3a70cd (element colours; the great stellated dodecahedron is the icosahedron with 20 spikes, #8),
# cube green #488e48 (edges only).  With Claude (Anthropic).
import os, sys, json
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'html'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, HERE)
from render3d import write
G = json.load(open(os.path.join(HERE, '..', '..', 'data', 'geometry.json')))
D, I, CUBE = np.array(G['D']), np.array(G['I']), np.array(G['cube'])
V = np.vstack([D, I])                                     # 32 nodes: 0-19 dodecahedron corners, 20-31 icosahedron corners
VIO, BLU, GRN, EDGE = '#8a5cc4', '#3a70cd', '#488e48', '#2b261e'
phi = (1 + 5 ** 0.5) / 2
def edges_of(tris):
    E = set()
    for t in tris:
        for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): E.add(tuple(sorted((a, b))))
    return sorted(E)
X, S = G['excavated_walls'], G['gsd_triangles']
EX, ES = edges_of(X), edges_of(S)
lx = {round(float(np.linalg.norm(V[a] - V[b])), 9) for a, b in EX}
assert len(EX) == 90 and lx == {round(2 / phi, 9)}, lx                         # excavated dodecahedron: 90 equal edges 2/phi
assert len(ES) == 90 and {a for e in ES for a in e} == set(range(32))         # GSD surface: 60 legs + 30 icosahedron edges, 32 nodes
assert {a for e in EX for a in e} == set(range(32))                            # the same 32 nodes
ce = [(a, b) for a in range(8) for b in range(a + 1, 8) if abs(np.linalg.norm(CUBE[a] - CUBE[b]) - 2) < 1e-9]; assert len(ce) == 12
def mesh(tris, col, alpha=1.0, edges=None, rad=0.0045):
    return {'v': np.round(V, 9).tolist(), 't': [list(t) for t in tris], 'c': [col] * len(tris), 'a': alpha,
            'tubes': [[a, b, EDGE, None] for a, b in (edges or [])], 'rad': rad, 'balls': []}
cube = {'v': np.round(CUBE, 9).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [[a, b, GRN, None] for a, b in ce], 'rad': 0.003, 'balls': []}
# orient the triangles outward (renderer is double-sided, flat shading; kept for normals)
def outward(tris):
    out = []
    for t in tris:
        a, b, c = V[t[0]], V[t[1]], V[t[2]]; n = np.cross(b - a, c - a)
        out.append(list(t) if n @ (a + b + c) > 0 else [t[0], t[2], t[1]])
    return out
X, S = outward(X), outward(S)
DIR = np.array([0.36, 0.30, 0.88]); DIR /= np.linalg.norm(DIR)
x = np.cross([0, 1, 0], DIR); x /= np.linalg.norm(x); y = np.cross(DIR, x)
E = float(max(np.abs(np.vstack([V, CUBE]) @ x).max(), np.abs(np.vstack([V, CUBE]) @ y).max()) * 1.08)
scenes = [{'E': E, 'dir': DIR.tolist(), 'parts': [mesh(X, VIO, 1.0, EX), cube]},
          {'E': E, 'dir': DIR.tolist(), 'parts': [mesh(S, BLU, 1.0, ES), cube]},
          {'E': E, 'dir': DIR.tolist(), 'parts': [mesh(S, BLU, 1.0, ES), mesh(X, VIO, 0.30, EX), cube]}]
write(os.path.join(OUT, 'ekp_vacuus.html'), scenes)
print('scenes 3; nodes 32; excavated 60 walls / 90 edges; GSD 60 triangles / 90 edges; camera', np.round(DIR, 4).tolist())
ok = os.path.exists(os.path.join(OUT, 'ekp_vacuus.html')) and len(scenes) == 3
print('FINAL ok' if ok else 'FINAL FAIL (scenes not written)')
