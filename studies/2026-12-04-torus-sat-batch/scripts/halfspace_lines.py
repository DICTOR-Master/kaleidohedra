#!/usr/bin/env python3
"""E320 and E121 by gluing two half-spaces (4 Dec 2026, with Claude (Anthropic)). Exact, integer/rational arithmetic.
#93 Proposition 3: in an R12 tiling of Theorem C whose z-squares are all cut along the diagonal on a line x + y = const, every plane
x + y = k (k integer, #93 units) is made of faces. Here (coordinates x2: cube corners 2Z^3, cube centres 2Z^3 + (1,1,1)) we build
such a tiling in a box, with the x- and y-squares cut by a fixed pseudo-random rule, and check exactly:
 (1) the plane x + y = 2k meets the interior of no tile (Proposition 3);
 (2) along the lines of the plane that carry edges, the wedges of the tiles on ONE side (x + y < 2k, resp. > 2k) at generic points:
     z-lines (cube edges along z): 90 + 90 on each side (sum pi); lines along (-1,1,+-1) (centre-corner segments): 60 + 60 + 60 or
     60 + 120 on a side, depending on the cut of the x- or y-square at that corner.
Consequence (by hand): keep the tiles below the plane, and above it put the tiles above the plane of a turned copy of the same
tiling, turned about the plane's normal so that one of its z-lines falls on a (-1,1,1) line of the lower side carrying 60 + 60 + 60
(or 60 + 120); two half-space tilings along a plane always make a tiling. At generic points of that line the wedges are
60 + 60 + 60 + 90 + 90 (E320) or 60 + 120 + 90 + 90 (E121): the two combinations that no tiling with all pieces parallel to one
rhombic dodecahedron's pyramids can show (there every 90 degree edge is along an axis and every other edge along a body diagonal)."""
import itertools, math, sys
from fractions import Fraction as Fr
import numpy as np
R = 3                                     # box of cubes [-2R, 2R]^3
def cut(sq):                              # x- and y-squares: a fixed rule (both diagonals occur)
    return (hash(sq) // 7) % 2
tiles = []                                # vertex lists (integer coordinates, x2)
for axis in range(3):
    u, v = [i for i in range(3) if i != axis]
    for c in itertools.product(range(-R, R), repeat=3):
        o = np.array(c) * 2; o[axis] = 2 * c[axis]
        corners = [o.copy(), o.copy(), o.copy(), o.copy()]
        corners[1][u] += 2; corners[2][u] += 2; corners[2][v] += 2; corners[3][v] += 2      # cyclic: o, o+u, o+u+v, o+v
        ctr = sum(corners) // 4; ap = [ctr.copy(), ctr.copy()]; ap[0][axis] -= 1; ap[1][axis] += 1
        if axis == 2:                     # diagonal on a line x + y = const: from o+u (x+2, y) to o+v (x, y+2)
            d = (1, 3)
        else:
            d = (0, 2) if cut(tuple(c) + (axis,)) == 0 else (1, 3)
        rest = [k for k in range(4) if k not in d]
        for k in rest: tiles.append(np.array([corners[d[0]], corners[d[1]], corners[k], ap[0], ap[1]]))
def faces(V):
    F = []
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = np.cross(V[b] - V[a], V[c] - V[a])
        if not n.any(): continue
        s = (V - V[a]) @ n
        if (s <= 0).all() or (s >= 0).all():
            if (s >= 0).all(): n = -n
            n = n // np.gcd.reduce(np.abs(n))
            if not any((n == m).all() for m, _ in F): F.append((n, int(n @ V[a])))
    return F
FT = [faces(V) for V in tiles]
K = 2                                     # the plane x + y = 2 (k = 1 in #93 units)
nrm = np.array([1, 1, 0])
# (1) no tile interior meets the plane: for each tile, max and min of x + y over its vertices do not straddle K
bad = [i for i, V in enumerate(tiles) if (V @ nrm).min() < K < (V @ nrm).max()]
inner = [i for i, V in enumerate(tiles) if np.abs(V).max() <= 2 * R - 2]
print(f'tiles {len(tiles)}; tiles whose interior meets the plane x + y = {K}: {len(bad)}')
def wedges(p_num, den, side):
    out = []
    for V, F in zip(tiles, FT):
        s = V @ nrm
        if side < 0 and s.max() > K: continue
        if side > 0 and s.min() < K: continue
        g = [den * o - int(n @ p_num) for n, o in F]
        if min(g) < 0: continue
        z = [k for k, x in enumerate(g) if x == 0]
        if len(z) == 2:
            n1, n2 = F[z[0]][0].astype(float), F[z[1]][0].astype(float)
            out.append(int(round(math.degrees(math.acos(-(n1 @ n2) / np.linalg.norm(n1) / np.linalg.norm(n2))))))
        else: out.append({0: 'I', 1: 'F'}.get(len(z), 'V'))
    return sorted(out, key=str)
found = {}
# z-lines: corners (x, y) with x + y = K, segment from z = 0 to z = 2, generic point z = 1/3 (x3 to stay integral)
for x in range(-2, 4, 2):
    y = K - x; p = np.array([3 * x, 3 * y, 1]);
    for side in (-1, 1): found.setdefault(('z-line', side), set()).add(tuple(wedges(p, 3, side)))
# centre-corner segments in the plane: corner (x, y, z) with x + y = K, centre (x -+ 1, y +- 1, z +- 1) on the plane
for x, z in itertools.product(range(-2, 4, 2), range(-2, 4, 2)):
    y = K - x; c = np.array([x, y, z])
    for dx, dz in itertools.product((1, -1), repeat=2):
        e = np.array([-dx, dx, dz]); q = 3 * c + e            # point c + e/3
        for side in (-1, 1):
            w = wedges(q, 3, side); found.setdefault(('diag-line', side), set()).add(tuple(w))
for k, v in sorted(found.items(), key=str): print(k, sorted(v, key=str))
z_ok = all(set(found[('z-line', s)]) == {(90, 90)} for s in (-1, 1))
d_types = found[('diag-line', -1)] | found[('diag-line', 1)]
ok = not bad and z_ok and (60, 60, 60) in d_types and (120, 60) in {tuple(sorted(t, key=str)) for t in d_types} | d_types
print('z-lines carry 90 + 90 on each side:', z_ok)
print('diagonal lines carry 60+60+60 on some side:', (60, 60, 60) in d_types, '; 60+120 on some side:', any(sorted(t) == [60, 120] for t in d_types))
ok = not bad and z_ok and (60, 60, 60) in d_types and any(sorted(t) == [60, 120] for t in d_types)
print('FINAL ok' if ok else 'FINAL FAIL')
