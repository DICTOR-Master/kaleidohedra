# HexOct and the DICTO heptahedra, Q1 and Q2 (DICTO 10 Dec 2026: "HexOct and Heptahedra seem to overlap ... discuss and reason
# before code" -> "now as a small study alongside L1"). With Claude (Anthropic). Pilot, float geometry from the exact HexOct tiles.
# Q1: at lambda = 3/8 is each c-tile piece a cube with its body diagonal along the stacking axis (so two octahedron heptahedra,
#     cut by the horizontal plane through its centre)?  Q2: what are the h-tile's two pieces (twisted cube)?
import sys, os, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-10-29-hexoct-cover/scripts'))
from tiles import tile
D = (2/3) ** .5
def cart(p): return np.array([float(p[0]) + float(p[1]) / 2, float(p[1]) * 3 ** .5 / 2, float(p[2]) * D])
def faces(P):
    h = ConvexHull(P); F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    return h, F
def describe(name, P):
    P = np.unique(np.round(P, 9), axis=0); h, F = faces(P)
    sizes = sorted(len(v) for v in F.values())
    print(f"  {name}: {len(h.vertices)} corners, {len(F)} faces {sizes}, volume {h.volume:.6f}, heights {sorted(set(np.round(P[h.vertices][:,2],4)))}")
    return P[h.vertices], h, F
def is_cube(P):
    if len(P) != 8: return None
    d = sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(P, 2))
    e = d[0]; ok = np.allclose(d[:12], e) and np.allclose(d[12:24], e * 2 ** .5) and np.allclose(d[24:], e * 3 ** .5)
    if not ok: return None
    c = P.mean(0); far = max(P, key=lambda q: abs(q[2] - c[2])); diag = (far - c) / np.linalg.norm(far - c)
    return e, abs(diag[2])
for t, w, L in (('c', 'ABC', 1), ('h', 'AB', 0)):
    pieces = tile(w, L, Fr(3, 8))[0]
    print(f"{t}-tile at 3/8: {len(pieces)} pieces {[p[0] for p in pieces]}")
    allP = []
    for k, (kind, up, site, X, _) in enumerate(pieces):
        P = np.array([cart(p) for p in X]); allP.append(P)
        V, h, F = describe(f"piece {k} ({kind})", P)
        cu = is_cube(V)
        if cu: print(f"    CUBE edge {cu[0]:.6f} (1/sqrt2 = {2**-.5:.6f}); |cos(body diagonal, stacking axis)| = {cu[1]:.6f}")
        # cut by the horizontal plane through its centre: does it give two halves with a hexagon?
        c = V.mean(0)[2]; sec = [q for q in V if abs(q[2] - c) < 1e-9]
        print(f"    centre height {c:.4f}; corners on the horizontal mid-plane: {len(sec)}")
    describe(f"{t}-tile (union)", np.vstack(allP))
