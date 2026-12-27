"""One construction behind 12-VI, 13-II, 14-IV, 14-V (and 13-IV as a half): Goldberg 1979/1981 "two layers of hexagonal prisms" whose
interface is corrugated (Figs. 1, 2, 4 of 1979; 12-VI of 1981). A layer of regular hexagonal prisms (centres on the triangular lattice
L) meets the next layer shifted by s. The interface is a surface z = h(x, y), L-periodic, planar on each region of the overlay of the
two hexagon tilings, concave over each lower hexagon (top cap of a convex lower cell) and convex over each upper hexagon (bottom cap of
a convex upper cell). Such h is found by a linear programme (regions planar; strict concavity/convexity across every overlay edge;
margin 1). The cell: the hexagonal prism between the interface below (shift s_b) and above (shift s_t); here the ends are taken as the
top interface and the mirror image (or a rotated copy) of it. Controls: s at a hexagon corner (1/3 of a lattice step) must give the
bee-cell caps (three rhombi; the double bee-cell 12-VI: 12 faces, 24 edges, vertices 6, 8 as in Part VII). Targets (1979 table):
14-IV parallel ridges 2 rectangles, 4 rhombs, 8 hexagons, 36 edges, 24 corners of degree 3; 14-V crossed ridges: printed faces 6
hexagons, 4 pentagons, 4 rhombs. Floats with an LP; counts of faces/edges/corners are read from the hull with merged coplanar facets.
With Claude (Anthropic)."""
import numpy as np, itertools
cr2 = lambda u, v: u[0] * v[1] - u[1] * v[0]
from scipy.optimize import linprog
from scipy.spatial import ConvexHull
a1, a2 = np.array([1.0, 0]), np.array([0.5, np.sqrt(3) / 2]); Rh = 1 / np.sqrt(3)
HEX = np.array([[Rh * np.cos(np.radians(30 + 60 * k)), Rh * np.sin(np.radians(30 + 60 * k))] for k in range(6)])
def clip(poly, clipper):           # Sutherland-Hodgman, both convex CCW
    out = list(poly)
    for i in range(len(clipper)):
        A, B = clipper[i], clipper[(i + 1) % len(clipper)]; inp = out; out = []
        side = lambda P: (B[0] - A[0]) * (P[1] - A[1]) - (B[1] - A[1]) * (P[0] - A[0])
        for j in range(len(inp)):
            P, Q = inp[j], inp[(j + 1) % len(inp)]; sp, sq = side(P), side(Q)
            if sp >= -1e-12: out.append(P)
            if (sp >= -1e-12) != (sq >= -1e-12):
                t = sp / (sp - sq); out.append(P + t * (Q - P))
        if not out: return []
    # drop duplicates
    res = []
    for p in out:
        if not res or np.linalg.norm(p - res[-1]) > 1e-9: res.append(p)
    if len(res) > 1 and np.linalg.norm(res[0] - res[-1]) < 1e-9: res.pop()
    return res if len(res) >= 3 else []
def regions(s):
    R = []
    for i, j in itertools.product(range(-2, 3), repeat=2):
        c = i * a1 + j * a2 + s
        pc = clip(HEX, HEX + c)
        if pc and abs(ConvexHull(np.array(pc)).volume) > 1e-9: R.append((np.array(pc), c))
    return R
def interface(s):
    """heights at the overlay vertices of the central hexagon H0, L-periodic; returns region list with plane (alpha, beta)"""
    R = regions(s); nR = len(R)
    pts = []; key = {}
    def canon(p):                  # representative mod L: coordinates in the lattice basis, reduced to [0,1)
        M = np.array([a1, a2]).T; u = np.linalg.solve(M, p); u = u - np.floor(u + 1e-9); return tuple(np.round(u, 7))
    for poly, _ in R:
        for p in poly:
            k = canon(p)
            if k not in key: key[k] = len(key)
    nz = len(key); nv = nz + 3 * nR          # variables: z per class, then (alpha, bx, by) per region
    Aeq, beq = [], []
    for r, (poly, _) in enumerate(R):
        for p in poly:
            row = np.zeros(nv); row[key[canon(p)]] = 1; row[nz + 3 * r] = -1; row[nz + 3 * r + 1] = -p[0]; row[nz + 3 * r + 2] = -p[1]
            Aeq.append(row); beq.append(0)
    row = np.zeros(nv); row[0] = 1; Aeq.append(row); beq.append(0)     # gauge
    # neighbours: regions sharing an edge, inside H0 (edge from an upper wall: lower cap concave) or across H0's boundary via a
    # lattice translate (edge on a lower wall, inside an upper hexagon: upper cap convex)
    Aub, bub = [], []
    def plane_row(r, x, t=np.zeros(2), sign=1):
        row = np.zeros(nv); row[nz + 3 * r] = sign; row[nz + 3 * r + 1] = sign * (x - t)[0]; row[nz + 3 * r + 2] = sign * (x - t)[1]; return row
    cents = [poly.mean(0) for poly, _ in R]
    def edges(poly): return [(poly[i], poly[(i + 1) % len(poly)]) for i in range(len(poly))]
    on_H0_boundary = lambda P, Q: any(abs(cr2(HEX[(k + 1) % 6] - HEX[k], P - HEX[k])) < 1e-9 and abs(cr2(HEX[(k + 1) % 6] - HEX[k], Q - HEX[k])) < 1e-9 for k in range(6))
    for r1, (p1, _) in enumerate(R):
        for P, Q in edges(p1):
            mid = (P + Q) / 2
            if on_H0_boundary(P, Q):
                # region across: find r2 and translate t with mid on its boundary after translation by t (neighbour hexagon H0 + t)
                for t in [i * a1 + j * a2 for i, j in itertools.product(range(-1, 2), repeat=2) if (i, j) != (0, 0)]:
                    for r2, (p2, _) in enumerate(R):
                        q2 = p2 + t
                        if any(np.linalg.norm(mid - (A + B) / 2) < 1e-9 for A, B in edges(q2)):
                            x = cents[r2] + t       # convex across a lower wall: plane of r1 BELOW the surface at x
                            Aub.append(plane_row(r1, x) - plane_row(r2, x, t)); bub.append(-1)
            else:
                for r2, (p2, _) in enumerate(R):
                    if r2 != r1 and any(np.linalg.norm(mid - (A + B) / 2) < 1e-9 for A, B in edges(p2)):
                        x = cents[r2]              # concave inside H0: plane of r1 ABOVE the surface at x
                        Aub.append(plane_row(r2, x) - plane_row(r1, x)); bub.append(-1)
    res = linprog(np.zeros(nv), A_ub=np.array(Aub), b_ub=np.array(bub), A_eq=np.array(Aeq), b_eq=np.array(beq), bounds=[(None, None)] * nv, method='highs')
    if not res.success: return None, R
    z = res.x
    return [(poly, z[nz + 3 * r: nz + 3 * r + 3]) for r, (poly, _) in enumerate(R)], R
def cap_points(I, sign=1, rot=0.0, H=0.0):
    c, s_ = np.cos(rot), np.sin(rot); P = []
    for poly, (al, bx, by) in I:
        for p in poly:
            z = al + bx * p[0] + by * p[1]; q = np.array([c * p[0] - s_ * p[1], s_ * p[0] + c * p[1]]); P.append((q[0], q[1], sign * (z + H)))
    return P
def counts(P):
    P = np.unique(np.round(np.array(P), 7), axis=0); h = ConvexHull(P); F = {}
    for eq, sm in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 5)), set()).update(sm)
    verts = set(i for f in F.values() for i in f)
    E = set()
    fl = list(F.values())
    for i, j in itertools.combinations(sorted(verts), 2):
        if sum(1 for f in fl if i in f and j in f) >= 2: E.add((i, j))
    deg = {v: sum(1 for e in E if v in e) for v in verts}
    sizes = sorted((len(f) for f in fl), reverse=True)
    return dict(faces=len(fl), sizes=sizes, edges=len(E), corners=len(verts), degrees=sorted(set(deg.values())), deg_counts={d: list(deg.values()).count(d) for d in set(deg.values())})
if __name__ == '__main__':
    H = 3.0
    for name, s_top, how in [('control: bee-cell shift (to a corner)', (a1 + a2) / 3, 'mirror'), ('14-IV: Fejes Toth shift (half a lattice step)', a1 / 2, 'mirror'),
                             ('14-V: crossed ridges', a1 / 2, 'rot60'), ('13-II: bee-cell top, Fejes Toth bottom', None, 'mixed')]:
        if how == 'mixed':
            It, _ = interface((a1 + a2) / 3); Ib, _ = interface(a1 / 2)
            if It is None or Ib is None: print(name, 'no interface'); continue
            P = cap_points(It, 1, 0, H) + cap_points(Ib, -1, 0, H)
        else:
            I, R = interface(s_top)
            if I is None: print(name, ': no convex interface found'); continue
            P = cap_points(I, 1, 0, H) + cap_points(I, -1, np.radians(60) if how == 'rot60' else 0, H)
        print(f'{name}: regions per cap {len(interface(s_top)[1]) if s_top is not None else "-"}; cell', counts(P))
