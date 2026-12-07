# Table of equal-edged Hybrid-Vacuus members (DICTO 7 Dec 2026: "start tabling all potential members for classification").
# With Claude (Anthropic). Float. A member: a hull (uniform polyhedron, edge e) with ONE kind of face dented by the inverted pyramid of
# equilateral triangles on it (tetrahedron on a triangle, square pyramid on a square, pentagonal pyramid on a pentagon; hexagons cannot:
# their circumradius equals the edge). Valid iff every tip lies inside the hull short of the centre's side (depth < face distance) and no
# two dents overlap. Control: the icosidodecahedron with pentagons dented must give #62's 12-dented icosahedron (valid).
import itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
phi = (1 + 5 ** .5) / 2
def perms_signs(v, even=False):
    out = set()
    for p in itertools.permutations(v):
        for s in itertools.product((1, -1), repeat=3):
            out.add(tuple(round(a * b, 9) for a, b in zip(p, s)))
    return np.array(sorted(out))
def cyc(v):
    out = set()
    for k in range(3):
        w = v[k:] + v[:k]
        for s in itertools.product((1, -1), repeat=3): out.add(tuple(round(a * b, 9) for a, b in zip(w, s)))
    return np.array(sorted(out))
S = {'tetrahedron': np.array([[1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1]], float), 'cube': perms_signs([1, 1, 1]), 'octahedron': perms_signs([1, 0, 0]),
     'dodecahedron': np.vstack([perms_signs([1, 1, 1]), cyc([0, 1 / phi, phi])]), 'icosahedron': cyc([0, 1, phi]),
     'cuboctahedron': perms_signs([1, 1, 0]), 'icosidodecahedron': np.vstack([cyc([0, 0, phi]), cyc([.5, phi / 2, phi * phi / 2])]),
     'truncated octahedron': perms_signs([0, 1, 2]), 'rhombicuboctahedron': perms_signs([1, 1, 1 + 2 ** .5]),
     'truncated tetrahedron': np.array([p for p in perms_signs([3, 1, 1]) if np.prod(np.sign(p)) > 0], float)}
def faces(V):
    H = ConvexHull(V); fs = {}
    for eq, s in zip(np.round(H.equations, 7), H.simplices): fs.setdefault(tuple(eq), set()).update(s)
    out = []
    for eq, f in fs.items():
        f = list(f); n = np.array(eq[:3]); c = V[f].mean(0); u = V[f[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        out.append((n, -eq[3], V[sorted(f, key=lambda i: np.arctan2((V[i] - c) @ w, (V[i] - c) @ u))]))
    return out
def depth_overlap(A, B):
    E = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); nn = np.linalg.norm(E[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[E[:, :3], nn], b_ub=-E[:, 3], bounds=[(None, None)] * 3 + [(0, None)]); return r.x[3] if r.success else 0
rows = []
for name, V in S.items():
    F = faces(V); e = min(np.linalg.norm(a - b) for a, b in itertools.combinations(V, 2))
    for k in sorted({len(f) for _, _, f in F}):
        Fk = [(n, h, f) for n, h, f in F if len(f) == k]; R = np.linalg.norm(Fk[0][2][0] - Fk[0][2].mean(0))
        if R >= e - 1e-9: rows.append((name, k, len(Fk), 'impossible (face circumradius >= edge)')); continue
        hd = (e * e - R * R) ** .5; pits = [np.vstack([f, f.mean(0) - hd * n]) for n, h, f in Fk]
        inside = hd < Fk[0][1] - 1e-9
        ov = max((depth_overlap(p, q) for p, q in itertools.combinations(pits, 2)), default=0)
        rows.append((name, k, len(Fk), ('VALID' if inside and ov < 1e-7 else 'invalid') + f' (dent depth/face distance {hd / Fk[0][1]:.4f}, overlap {ov:.1e})'))
for r in rows: print(f'{r[0]:22s} {r[1]}-gon faces x{r[2]:2d}: {r[3]}')
ctrl = [r for r in rows if r[0] == 'icosidodecahedron' and r[1] == 5][0][3].startswith('VALID')
print('control (12-dented icosahedron valid):', ctrl); print('FINAL ok' if ctrl else 'FINAL FAIL')
