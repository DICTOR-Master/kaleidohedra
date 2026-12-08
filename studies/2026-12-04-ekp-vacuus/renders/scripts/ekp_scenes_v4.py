# DICTO · dictospheres.com — scenes for the three new #8 figures (DICTO 7 Dec 2026):
#  card A, the polar pair: (0) the Vacuus-Solid (dodecahedron, 5 - 2 sqrt5) see-through with the icosahedron core;
#          (1) the Vacuus-Solid and (2) its Vacuus-Polaris, the great stellated dodecahedron, each with the cube's insphere
#          (radius 1), the sphere in which they are polar reciprocals;
#  card B, the EKP network (#8 section 5 (b); study README part C): (3) one star (even cell) with the icosahedra of its six face
#          neighbours (odd cells); (4) a 2 x 2 x 2 block of cells, stars on the even cells, icosahedra on the odd cells.
# Geometry: ../../data/geometry.json (exact-derived, job ekpvac, FINAL ok); re-asserted here in floats: 90 equal edges of the
# excavated dodecahedron, the 32 shared nodes, C1 (each of a star's 12 roof tips is a corner of exactly one neighbouring
# icosahedron), C2 (each cube corner of the block's inner corner is a tip of the four even-cell stars there), C3 for the centre
# odd cell of panel 3 is not claimed (only six neighbours drawn). House three.js renderer (render3d.py, unchanged).
# Colours: dodecahedron violet #8a5cc4, icosahedron blue #3a70cd (the great stellated dodecahedron is the icosahedron with 20
# spikes, #8; drawn see-through in the network so the cores stay readable), cube green #488e48 (edges only), the sphere a neutral
# cream (not a solid).  With Claude (Anthropic).
import os, sys, json, itertools
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'html'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, HERE)
from render3d import write
G = json.load(open(os.path.join(HERE, '..', '..', 'data', 'geometry.json')))
D, I, CUBE = np.array(G['D']), np.array(G['I']), np.array(G['cube'])
V = np.vstack([D, I])
VIO, BLU, GRN, EDGE, CREAM = '#8a5cc4', '#3a70cd', '#488e48', '#2b261e', '#e9dfc8'
phi = (1 + 5 ** 0.5) / 2
def edges_of(tris):
    E = set()
    for t in tris:
        for a, b in ((t[0], t[1]), (t[1], t[2]), (t[2], t[0])): E.add(tuple(sorted((a, b))))
    return sorted(E)
def outward(P, tris, c=np.zeros(3)):
    out = []
    for t in tris:
        a, b, cc = P[t[0]], P[t[1]], P[t[2]]; n = np.cross(b - a, cc - a)
        out.append(list(t) if n @ ((a + b + cc) / 3 - c) > 0 else [t[0], t[2], t[1]])
    return out
X, S = outward(V, G['excavated_walls']), outward(V, G['gsd_triangles'])
EX, ES = edges_of(X), edges_of(S)
assert len(EX) == 90 and {round(float(np.linalg.norm(V[a] - V[b])), 9) for a, b in EX} == {round(2 / phi, 9)}
assert len(ES) == 90 and {a for e in ES for a in e} == set(range(32)) == {a for e in EX for a in e}
FI = [list(f) for f in G['I_faces']]; assert len(FI) == 20 and all(len(f) == 3 for f in FI) and max(max(f) for f in FI) == 11
FI = outward(I, FI); EI = edges_of(FI); assert len(EI) == 30
assert {round(float(np.linalg.norm(I[a] - I[b])), 9) for a, b in EI} == {round(2 / phi ** 2, 9)}
assert abs(np.linalg.norm(I, axis=1).max() ** 2 - (5 - 2 * 5 ** 0.5)) < 1e-12                 # R_I^2 = 5 - 2 sqrt5 < 1
ce = [(a, b) for a in range(8) for b in range(a + 1, 8) if abs(np.linalg.norm(CUBE[a] - CUBE[b]) - 2) < 1e-9]; assert len(ce) == 12
def mesh(P, tris, col, alpha=1.0, edges=None, ecol=EDGE, rad=0.0045):
    return {'v': np.round(P, 9).tolist(), 't': [list(t) for t in tris], 'c': [col] * len(tris), 'a': alpha,
            'tubes': [[a, b, ecol, None] for a, b in (edges or [])], 'rad': rad, 'balls': []}
def cube_at(o, rad=0.003):
    return {'v': np.round(CUBE + o, 9).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [[a, b, GRN, None] for a, b in ce], 'rad': rad, 'balls': []}
# the cube's insphere, radius 1 (icosphere, 4 subdivisions)
t = phi; SV = [np.array(v, float) for v in [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]]
SF = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
SV = [v / np.linalg.norm(v) for v in SV]
for _ in range(4):
    mid = {}; NF = []
    def m(a, b):
        k = tuple(sorted((a, b)))
        if k not in mid: v = SV[a] + SV[b]; SV.append(v / np.linalg.norm(v)); mid[k] = len(SV) - 1
        return mid[k]
    for a, b, c in SF:
        ab, bc, ca = m(a, b), m(b, c), m(c, a); NF += [(a, ab, ca), (b, bc, ab), (c, ca, bc), (ab, bc, ca)]
    SF = NF
SV = np.array(SV); assert np.allclose(np.linalg.norm(SV, axis=1), 1)
sphere = mesh(SV, outward(SV, SF), CREAM, 0.30, None)
DIR = np.array([0.36, 0.30, 0.88]); DIR /= np.linalg.norm(DIR)
x = np.cross([0, 1, 0], DIR); x /= np.linalg.norm(x); y = np.cross(DIR, x)
E0 = float(max(np.abs(np.vstack([V, CUBE]) @ x).max(), np.abs(np.vstack([V, CUBE]) @ y).max()) * 1.08)
scenes = [{'E': E0, 'dir': DIR.tolist(), 'parts': [mesh(I, FI, BLU, 1.0, EI), mesh(V, X, VIO, 0.30, EX), cube_at(0)]},
          {'E': E0, 'dir': DIR.tolist(), 'parts': [mesh(V, X, VIO, 1.0, EX), sphere, cube_at(0)]},
          {'E': E0, 'dir': DIR.tolist(), 'parts': [mesh(V, S, BLU, 1.0, ES), sphere, cube_at(0)]}]
# network: star at an even cell (origin), icosahedra at the six face neighbours (odd cells)
roof = [k for k in range(20) if np.isclose(np.abs(D[k]), 0).any()]; assert len(roof) == 12
nb = [s * e for e in np.eye(3) for s in (2, -2)]
hits = [sum(int(np.allclose(D[k], I[j] + o)) for o in nb for j in range(12)) for k in roof]
assert hits == [1] * 12, hits                                                                # C1
star = lambda o, a: mesh(V + o, S, BLU, a, ES)
core = lambda o: mesh(I + o, FI, BLU, 1.0, EI)
p3 = [star(np.zeros(3), 1.0)] + [core(o) for o in nb] + [cube_at(0)]
P3 = np.vstack([V] + [I + o for o in nb])
E3 = float(max(np.abs(P3 @ x).max(), np.abs(P3 @ y).max()) * 1.06)
cells = [np.array(c, float) * 2 for c in itertools.product((0, 1), repeat=3)]
even = [c for c in cells if int(round(c.sum() / 2)) % 2 == 0]; odd = [c for c in cells if int(round(c.sum() / 2)) % 2 == 1]
assert len(even) == 4 and len(odd) == 4
ctr = np.array([1.0, 1.0, 1.0])                                                              # the block's inner cube corner
assert sum(int(any(np.allclose(D[k] + c, ctr) for k in range(20))) for c in even) == 4      # C2 at the inner corner
p4 = [star(c - ctr, 0.35) for c in even] + [core(c - ctr) for c in odd] + [cube_at(c - ctr, 0.0022) for c in cells]
P4 = np.vstack([V + c - ctr for c in even] + [I + c - ctr for c in odd])
DIR4 = np.array([0.42, 0.34, 0.84]); DIR4 /= np.linalg.norm(DIR4)
x4 = np.cross([0, 1, 0], DIR4); x4 /= np.linalg.norm(x4); y4 = np.cross(DIR4, x4)
E4 = float(max(np.abs(P4 @ x4).max(), np.abs(P4 @ y4).max()) * 1.05)
scenes += [{'E': E3, 'dir': DIR.tolist(), 'parts': p3}, {'E': E4, 'dir': DIR4.tolist(), 'parts': p4}]
write(os.path.join(OUT, 'ekp_v4.html'), scenes)
print('scenes', len(scenes), '; C1 ok (12 roof tips, one icosahedron corner each); C2 ok at the block centre; R_I^2 = 5 - 2 sqrt5 < 1 (sphere)')
print('FINAL ok' if len(scenes) == 5 and os.path.exists(os.path.join(OUT, 'ekp_v4.html')) else 'FINAL FAIL')
