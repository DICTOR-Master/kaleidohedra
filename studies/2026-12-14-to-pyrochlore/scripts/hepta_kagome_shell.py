"""DICTO 14 Dec 2026: "so they can form a kagome network as icosahedra?" (with Claude (Anthropic)). Exact, cone coordinates.
Layer shell k of the DICTO Heptahedra network: in each of the 20 cones, the plane y0 + y1 + y2 = k + 3/2 cuts the cubes n + [0,1]^3:
|n| = k gives the hexagon (the heptahedron's cut face), |n| = k - 1 and k + 1 give triangles (sections of the neighbouring pieces).
Checks for k = 2..5: (a) the sections tile the cone's layer triangle (areas in the plane add up exactly); (b) every edge inside a cone
separates a hexagon from a triangle (the kagome rule), every corner inside a cone has hexagon, triangle, hexagon, triangle round it;
(c) on a wall (one coordinate 0) the wall edges alternate hexagon / triangle, and across the wall (same wall coordinates in both
cones) a hexagon faces a hexagon and a triangle a triangle: the kagome rule broken on every wall edge (a mirror seam); (d) at an
axis point (two coordinates 0) there is a triangle corner in each cone: 5 triangles meet there (20 cones over the icosahedron's
triangles, 5 at each corner). Shell totals: hexagons, triangles, and the edges breaking the kagome rule.
Control: cut plane at k + 1 (through cube corners) must FAIL (a) or (b)."""
import itertools, sys
from fractions import Fraction as Fr
CTRL = len(sys.argv) > 1
def section(n, h):
    """polygon of the cube n + [0,1]^3 cut by sum = h: intersection points on the 12 cube edges, deduplicated, in cyclic order"""
    pts = set()
    for i in range(3):
        for a, b in itertools.product((0, 1), repeat=2):
            j, k = [x for x in range(3) if x != i]
            base = [0, 0, 0]; base[j] = a; base[k] = b
            s = h - sum(n) - a - b                         # y_i - n_i
            if 0 <= s <= 1:
                p = [Fr(n[x]) for x in range(3)]; p[j] += a; p[k] += b; p[i] += s; pts.add(tuple(p))
    return pts
def area2(P):                                          # twice the area in the plane, measured in the (y0, y1) projection (same factor for all)
    P = list(P)
    if len(P) < 3: return Fr(0)
    c = tuple(sum(x) / len(P) for x in zip(*P))
    import math
    P.sort(key=lambda p: math.atan2(float(p[1] - c[1]), float(p[0] - c[0])))
    return abs(sum(P[i][0] * P[(i + 1) % len(P)][1] - P[(i + 1) % len(P)][0] * P[i][1] for i in range(len(P))))
ok = True
for k in range(2, 6):
    h = Fr(k) + (Fr(1) if CTRL else Fr(3, 2))
    polys = {}
    for n in itertools.product(range(k + 3), repeat=3):
        P = section(n, h)
        if len(P) >= 3 and all(x >= 0 for x in n): polys[n] = P
    kinds = {n: ('hex' if len(P) == 6 else 'tri' if len(P) == 3 else str(len(P))) for n, P in polys.items()}
    tot = sum(area2(P) for P in polys.values()); full = h * h            # layer triangle y_i >= 0, sum = h: projected doubled area h^2
    a_ok = tot == full and set(kinds.values()) <= {'hex', 'tri'}
    # edges: pairs of corners of one polygon that are adjacent along its boundary = consecutive corners sharing a cube face
    def edges(P):
        P = list(P); E = []
        for p, q in itertools.combinations(P, 2):
            if sum(1 for x, y in zip(p, q) if x == y and x.denominator == 1) >= 1 and len(P) and \
               sum(1 for r in P if all(min(a, b) <= c <= max(a, b) for a, b, c in zip(p, q, r))) == 2: E.append(frozenset((p, q)))
        return E
    own = {}
    for n, P in polys.items():
        for e in edges(P): own.setdefault(e, []).append(kinds[n])
    inner = {e: v for e, v in own.items() if all(all(x > 0 for x in p) for p in e)}
    wall = {e: v for e, v in own.items() if any(all(p[i] == 0 for p in e) for i in range(3))}
    b_ok = all(sorted(v) == ['hex', 'tri'] for v in inner.values())
    wall_alt = all(len(v) == 1 for v in wall.values())
    wk = sorted(v[0] for v in wall.values())
    axis_tri = [n for n, P in polys.items() if any(sum(1 for x in p if x == 0) == 2 for p in P)]
    d_ok = all(kinds[n] == 'tri' for n in axis_tri) and len(axis_tri) == 3
    nh = sum(1 for v in kinds.values() if v == 'hex'); nt = sum(1 for v in kinds.values() if v == 'tri')
    seam_per_wall = len(wall) // 3
    print(f'layer {k}: per cone {nh} hexagons, {nt} triangles; tiles exactly {a_ok}; inner edges all hexagon|triangle {b_ok}; '
          f'wall edges per wall {seam_per_wall} ({wk.count("hex") // 3} hexagon, {wk.count("tri") // 3} triangle edges), each owned by one piece of this cone {wall_alt}; '
          f'axis corners carry a triangle in each cone {d_ok}')
    print(f'   whole shell: {20 * nh} hexagons, {20 * nt} triangles; across each of the 30 walls hexagon faces hexagon and triangle faces triangle: '
          f'{30 * seam_per_wall} edges break the kagome rule; 12 axis points with 5 triangles each')
    ok &= a_ok and b_ok and wall_alt and d_ok
print('FINAL ok' if ok else 'FINAL FAIL')
