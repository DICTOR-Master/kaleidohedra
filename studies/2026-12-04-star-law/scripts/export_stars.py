# Export the cube-honeycomb and permutahedron-honeycomb vertex stars for a rotatable render (DICTO 4 Dec). With Claude (Anthropic).
import json, sys
sys.argv = [sys.argv[0]]
src = open('star_law.py').read(); exec(src[:src.index('OK = True')])
import numpy as np
def seg_tri_dist(p, A, B, C):  # distance from point p to triangle ABC (floats)
    p, A, B, C = map(np.array, (p, A, B, C))
    ab, ac, ap = B - A, C - A, p - A
    n = np.cross(ab, ac); n = n / np.linalg.norm(n); q = p - (ap @ n) * n
    def inside(q):
        c1 = np.cross(B - A, q - A) @ n; c2 = np.cross(C - B, q - B) @ n; c3 = np.cross(A - C, q - C) @ n
        return (c1 >= 0 and c2 >= 0 and c3 >= 0) or (c1 <= 0 and c2 <= 0 and c3 <= 0)
    if inside(q): return abs(ap @ n)
    def segd(X, Y):
        t = np.clip((p - X) @ (Y - X) / ((Y - X) @ (Y - X)), 0, 1); return np.linalg.norm(p - (X + t * (Y - X)))
    return min(segd(A, B), segd(B, C), segd(C, A))
out = []
for name, v, label in (('cubic', V(0, 0, 0), 'Cube star (vertex of the cube grid)'), ('bitruncated cubic', V(0, 1, 2), 'Permutahedron star (vertex of the permutahedron tiling)')):
    cells = honeycomb(name); T = tets(cells, v, Fr(30)); C = star(T, v)
    corners = []; d_out = []; rmax = 0
    for pts, Z, others, fin in C:
        P = [[float(x - y) for x, y in zip(p, v)] for p in pts]
        corners.append(P)
        d_out.append(seg_tri_dist([0, 0, 0], P[1], P[2], P[3])); rmax = max(rmax, max(np.linalg.norm(q) for q in P))
    out.append({'name': name, 'label': label, 'corners': corners, 'e0': min(d_out), 'e1': rmax})
    print(name, len(corners), 'corners; echo', round(min(d_out), 6), 'to', round(rmax, 6))
json.dump(out, open('../data/stars_cube_perm.json', 'w'))
print('FINAL ok' if [len(o['corners']) for o in out] == [48, 24] else 'FINAL FAIL')
