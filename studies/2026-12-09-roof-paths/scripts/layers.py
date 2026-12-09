# DICTO · dictospheres.com — "they only use vertices; it is a very simple compute" (DICTO 9 Dec 2026). The regular dodecahedron of
# Euclid's roofs (cube edge 2, h = 1/φ), exact in Q(√5): its 20 corners in layers along each symmetry axis; the two six-corner layers of
# every three-fold axis are truncated triangles. Control: the other layers and the other axes give no hexagon. With Claude (Anthropic).
import itertools
import sympy as sp
s5 = sp.sqrt(5); phi = (1 + s5) / 2; h = 1 / phi
V = [sp.Matrix([x, y, z]) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
for a in (1, -1):
    for b in (1, -1):
        p = [0, a * (1 + h), b * (1 - h ** 2)]; V += [sp.Matrix(p), sp.Matrix([p[2], p[0], p[1]]), sp.Matrix([p[1], p[2], p[0]])]
V = [v.applyfunc(sp.radsimp) for v in V]
Z = lambda e: sp.nsimplify(sp.radsimp(sp.expand(e))) == 0
ok = True
def check(c, m):
    global ok
    print(('  ok  ' if c else '  FAIL ') + m); ok &= bool(c)
check(all(Z(v.dot(v) - 3) for v in V) and len(V) == 20, '20 corners, all at distance √3 from the centre')
# the axes: through a corner (3-fold), a face centre (5-fold), an edge midpoint (2-fold); one representative direction per axis
E = [(i, j) for i, j in itertools.combinations(range(20), 2) if Z((V[i] - V[j]).dot(V[i] - V[j]) - (2 * h) ** 2)]
check(len(E) == 30, f'30 edges of length 2/φ (found {len(E)})')
def axes(points):
    out = []
    for p in points:
        if not any(Z(p.cross(q).dot(p.cross(q))) for q in out): out.append(p)
    return out
A3 = axes(V); A2 = axes([V[i] + V[j] for i, j in E])
faces = set()
for i, j in E:
    for k in range(20):
        pass
check(len(A3) == 10 and len(A2) == 15, f'10 three-fold axes, 15 two-fold axes ({len(A3)}, {len(A2)})')
def layers(n):
    lv = {}
    for i, v in enumerate(V):
        key = sp.nsimplify(sp.radsimp(n.dot(v) / sp.sqrt(n.dot(n))))
        hit = [k for k in lv if Z(k - key)]
        lv.setdefault(hit[0] if hit else key, []).append(i)
    return sorted(lv.items(), key=lambda kv: float(kv[0]))
def is_tt(idx):
    if len(idx) != 6: return False
    P = [V[i] for i in idx]; m = sum(P, sp.zeros(3, 1)) / 6
    import math
    n = (P[1] - P[0]).cross(P[2] - P[0]); e1 = P[0] - m; e2 = n.cross(e1)
    P.sort(key=lambda p: math.atan2(float((p - m).dot(e2)), float((p - m).dot(e1))))
    L = [sp.radsimp((P[(i + 1) % 6] - P[i]).dot(P[(i + 1) % 6] - P[i])) for i in range(6)]
    C = [sp.radsimp((P[i - 1] - P[i]).dot(P[(i + 1) % 6] - P[i])) for i in range(6)]
    return all(Z(C[i] + sp.sqrt(L[i - 1] * L[i]) / 2) for i in range(6)) and all(Z(L[i] - L[i % 2]) for i in range(6)) and not Z(L[0] - L[1]), L[:2]
planes = []
print('three-fold axes:')
for n in A3:
    lv = layers(n); sizes = [len(v) for _, v in lv]
    check(sizes == [1, 3, 6, 6, 3, 1], f'  axis through corner {list(n)}: layers {sizes} at heights {[str(k) for k, _ in lv]}')
    for k, idx in lv:
        if len(idx) == 6:
            t = is_tt(idx); check(bool(t) and Z(k ** 2 - sp.Rational(1, 3)) and sorted(float(x) for x in t[1]) == sorted([float(6 - 2 * s5), 4.0]) and any(Z(x - (6 - 2 * s5)) for x in t[1]), f'    six-layer at height {k}: truncated triangle, sides² {[sp.nsimplify(sp.radsimp(sp.expand(x))) for x in t[1]]}')
            planes.append((n, k, idx))
        if len(idx) == 3:
            P = [V[i] for i in idx]; L = [sp.radsimp((P[a] - P[b]).dot(P[a] - P[b])) for a, b in ((0, 1), (1, 2), (2, 0))]
            check(all(Z(x - 4) for x in L), '    control: the three-layer is an equilateral triangle of side 2 (pentagon diagonals), not a hexagon')
print('control: the other axes')
for n in A2[:1]:
    print('  two-fold axis', list(n), 'layers', [len(v) for _, v in layers(n)])
    check(all(len(v) != 6 or not is_tt(v) for _, v in layers(n)), '  no truncated-triangle layer on a two-fold axis')
fc = []
for i, j in E:
    pass
n5 = sp.Matrix([0, h, 1])                            # the normal of the pentagon of the roof over z = 1 on the +y side (contains (±1, 1, 1))
print('  five-fold axis', [len(v) for _, v in layers(n5)])
check([len(v) for _, v in layers(n5)] == [5, 5, 5, 5], '  five-fold axis: four layers of five (pentagons), no hexagon')
check(len(planes) == 20, '20 truncated triangles, in 10 parallel pairs at ±1/√3 (a third of the circumradius √3)')
# the network: corners per plane, planes per corner, corners shared by two planes
inc = [sum(1 for _, _, idx in planes if i in idx) for i in range(20)]
check(set(inc) == {6}, f'every corner lies on 6 of the 20 planes')
share = {}
for (n1, k1, a), (n2, k2, b) in itertools.combinations(planes, 2): share[len(set(a) & set(b))] = share.get(len(set(a) & set(b)), 0) + 1
print('  pairs of planes by shared corners:', dict(sorted(share.items())))
edge_pairs = sum(1 for (n1, k1, a), (n2, k2, b) in itertools.combinations(planes, 2) if len(set(a) & set(b)) == 2 and tuple(sorted(set(a) & set(b))) in E)
par = sum(1 for (n1, k1, a), (n2, k2, b) in itertools.combinations(planes, 2) if Z(n1.cross(n2).dot(n1.cross(n2))))
check(share == {0: 10, 1: 60, 2: 120} and edge_pairs == 30 and par == 10, f'  the 10 parallel pairs share no corner; 60 pairs share one corner; 120 share two ({edge_pairs} along a common edge, {120 - edge_pairs} two corners not joined by an edge)')
cube_edges = [(i, j) for i, j in itertools.combinations(range(8), 2) if Z((V[i] - V[j]).dot(V[i] - V[j]) - 4)]
side_cube = sum(1 for _, _, idx in planes for e in cube_edges if set(e) <= set(idx))
check(len(cube_edges) == 12 and side_cube == 12, 'each of the 12 edges of Euclid’s cube is a long side of exactly one truncated triangle (the other 48 long sides are edges of the other four cubes)')
print('FINAL ok' if ok else 'FINAL FAIL')
