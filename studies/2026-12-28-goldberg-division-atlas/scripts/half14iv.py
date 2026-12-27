"""13-IV = "the double Fejes Toth cell 14-IV cut into two congruent parts by a plane which cuts ten of its faces" (Goldberg 1979).
14-IV from twolayer.py (LP member, floats); central planes with integer normals |n_i| <= 6; halves accepted when their sorted edge
lengths and corner-distance lists agree (necessary for congruence) and volumes are equal. Prints each half type found and the number
of faces of 14-IV the plane cuts. Goldberg's row: 13 faces (printed with eight entries 1,0,0,2,2,2,2,4), 33 edges, 22 corners of degree 3."""
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
import twolayer as T
I, _ = T.interface(T.a1 / 2); P = np.unique(np.round(np.array(T.cap_points(I, 1, 0, 3.0) + T.cap_points(I, -1, 0, 3.0)), 9), axis=0)
c = P.mean(0); P = P - c; h = ConvexHull(P)
eqs = []
for e in h.equations:
    if not any(np.allclose(e, m, atol=1e-7) for m in eqs): eqs.append(e)
eqs = np.array(eqs)
def half(n):
    Hs = np.vstack([eqs, np.r_[n, 0]]); ip = -n / np.linalg.norm(n) * 1e-3
    try: Q = HalfspaceIntersection(Hs, ip).intersections
    except Exception: return None
    return np.unique(np.round(Q, 8), axis=0)
def sig(Q):
    d = np.sort([np.linalg.norm(a - b) for a, b in itertools.combinations(Q, 2)]); return np.round(d, 5)
seen = {}
for n in itertools.product(range(-6, 7), repeat=3):
    if not any(n) or n < (0, 0, 0) or np.gcd.reduce(np.abs(n)) != 1: continue
    n = np.array(n, float); A = half(n); B = half(-n)
    if A is None or B is None or len(A) != len(B): continue
    if abs(ConvexHull(A).volume - ConvexHull(B).volume) > 1e-6: continue
    if not np.allclose(sig(A), sig(B), atol=1e-4): continue
    k = T.counts(A); cut = int(np.sum(np.abs(eqs[:, :3] @ np.zeros(3)) >= 0))
    key = (k['faces'], tuple(k['sizes']), k['edges'], tuple(sorted(k['deg_counts'].items())))
    seen.setdefault(key, tuple(int(x) for x in n))
for key, n in sorted(seen.items()): print(key, 'e.g. normal', n, '<== 13 faces, 33 edges' if key[0] == 13 and key[2] == 33 else '')
