"""Part IV, the divisions of the 16-faced space-filler 16-I (17 Dec 2026): Goldberg 1981 (octahedra), Section 5. 16-I: a regular
tetrahedron with a corner tetrahedron of a third of the edges removed at each corner and replaced by a shallow tetrahedron of a
quarter of its height (the cell of the diamond crystal). (a) Four congruent nine-faced parts "by planes from the center of the solid
and normal to the edges of the original tetrahedron"; each into three congruent parts by planes through its axis at 120 degrees:
seven-faced 7-XXXVI (52-36, 13 edges) if the planes contain edges, else eight-faced 8-XXXII (143-36, 15 edges). (b) Two congruent
11-faced parts by the perpendicular bisector plane of the common perpendicular of two opposite edges; each into two congruent
eight-faced parts "in two different ways": 8-XXXIII (224-36, 15 edges) and 8-XXXIV (125-44, 14 edges). Table: 8-XXXVI (2024-28,
16 edges), also 1/4 of 16-I.

EXACT (Fractions): tetrahedron (3,3,3), (3,-3,-3), (-3,3,-3), (-3,-3,3); truncation corners = the points at a third of the edges,
e.g. (3,1,1); cap apices (2,2,2) etc. (the corner tetrahedron's height in x+y+z is 4, a quarter is 1); 16-I = their hull (formula
checked: 4 hexagons, 12 triangles). (a) part = points nearest the corner direction c (c.p >= c'.p for the other three: three planes
normal to edges), the 3-fold rotation (y, z, x) about c = (1,1,1); wedges between half-planes from the axis through d(t) and its
images, d(t) = (1,-1,0) + t (1,1,-2), t over every breakpoint (a half-plane through a corner) and between. (b) half x >= 0, its
2-fold rotation (x, -y, -z); planes through the x-axis with normal (0, 1, s), s over every breakpoint and between. Every part:
volume (exact) and congruence by the named rotation. FINAL ok only if 52-26 (Goldberg prints 52-36 for 7-XXXVI, impossible with 13 edges: 7 faces
and 13 edges give 8 vertices, degree sum 26), 143-36, 224-36 and 125-44 all appear;
2024-28 (8-XXXVI) reported either way. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as R
from exact_parts import polytope, faces, volume, signature, dot

def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hull_H(pts):
    out = []
    for a, b, c in itertools.combinations(pts, 3):
        n = cross([b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)])
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(R(x) / g for x in n), R(d) / g)
        if key not in out: out.append(key)
    return out

C = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]
pts = []
for i, a in enumerate(C):
    for j, b in enumerate(C):
        if i != j: pts.append(tuple(R(a[k]) + R(b[k] - a[k], 3) for k in range(3)))
    pts.append(tuple(R(2 * a[k], 3) for k in range(3)))
H16 = hull_H(pts); V16 = polytope(H16); F16 = faces(V16, H16); vol16 = volume(V16, F16)
s16 = signature(V16, F16)
print(f'16-I: {s16}; faces by size {sorted(len(f) for f in F16)}; volume {vol16}')
ok16 = sorted(len(f) for f in F16) == [3] * 12 + [6] * 4
found = {}

# (a) nine-faced quarter and its thirds
c = (R(1), R(1), R(1)); others = [(R(1), R(-1), R(-1)), (R(-1), R(1), R(-1)), (R(-1), R(-1), R(1))]
H9 = H16 + [(tuple(o[k] - c[k] for k in range(3)), R(0)) for o in others]
V9 = polytope(H9); F9 = faces(V9, H9); vol9 = volume(V9, F9)
print(f'nine-faced part: {signature(V9, F9)}; volume x 4 = 16-I: {vol9 * 4 == vol16}')
rot3 = lambda v: (v[1], v[2], v[0])
u, w = (R(1), R(-1), R(0)), (R(1), R(1), R(-2))
def wedge(t):
    d = tuple(u[k] + t * w[k] for k in range(3)); d2 = rot3(d)
    n1 = cross(c, d); n2 = cross(d2, c)          # p in the wedge: (c x d).p >= 0 and (d2 x c).p >= 0
    if dot(n1, d2) < 0: n1, n2 = tuple(-x for x in n1), tuple(-x for x in n2)
    return [(tuple(-x for x in n1), R(0)), (tuple(-x for x in n2), R(0))]
def tval(p):   # the t of the half-plane from the axis through p (projective parameter; None on the axis)
    q = tuple(p[k] - dot(p, c) / 3 for k in range(3)); a, b = dot(q, u) / dot(u, u), dot(q, w) / dot(w, w)
    return None if a == 0 else b / a
bk = sorted({t for t in (tval(p) for p in V9) if t is not None})
ts = []
for i, b in enumerate(bk): ts += [(bk[i - 1] + b) / 2 if i else b - 1, b]
ts.append(bk[-1] + 1)
for t in ts:
    H = H9 + wedge(t); V = polytope(H); F = faces(V, H)
    if volume(V, F) * 3 != vol9: continue
    s = signature(V, F); found.setdefault(s, set()).add(('a', str(t)))
    print(f'(a) third of the nine-faced part, t = {t}: {s}')

# (b) eleven-faced half and its halves
H11 = H16 + [((R(-1), R(0), R(0)), R(0))]
V11 = polytope(H11); F11 = faces(V11, H11); vol11 = volume(V11, F11)
print(f'eleven-faced half: {signature(V11, F11)}; volume x 2 = 16-I: {vol11 * 2 == vol16}')
bks = sorted({-p[1] / p[2] for p in V11 if p[2] != 0})
ss = []
for i, b in enumerate(bks): ss += [(bks[i - 1] + b) / 2 if i else b - 1, b]
ss.append(bks[-1] + 1)
for sv in ss:
    n = (R(0), R(1), sv)
    H1 = H11 + [(n, R(0))]; H2 = H11 + [(tuple(-x for x in n), R(0))]
    V1, V2 = polytope(H1), polytope(H2); F1 = faces(V1, H1)
    if volume(V1, F1) * 2 != vol11 or {(v[0], -v[1], -v[2]) for v in V2} != set(V1): continue
    s = signature(V1, F1); found.setdefault(s, set()).add(('b', str(sv)))
    print(f'(b) half of the eleven-faced part, normal (0, 1, {sv}): {s}')

gold = {'52-26': '7-XXXVI (printed 52-36; 13 edges force vertex formula 26)', '143-36': '8-XXXII', '224-36': '8-XXXIII', '125-44': '8-XXXIV', '2024-28': '8-XXXVI'}
hit = {g: [s for s in found if s.endswith(' ' + g)] for g in gold}
for g, name in gold.items(): print(f'{name} ({g}): {"found " + str(hit[g]) if hit[g] else "NOT found"}')
okall = ok16 and all(hit[g] for g in ('52-26', '143-36', '224-36', '125-44'))

# (c) search for 8-XXXVI (2024-28, "1/4 of 16-faced space-filler, 1/2 of 11-faced space-filler"): every central plane of 16-I
# through two of {corners, edge midpoints, face centres}; halves congruent by a symmetry of 16-I (Td: permutations with an even
# number of sign changes); for each 11-faced half, every central plane through two such points of the half (through its centre of
# mass is not required) splitting it into two parts of equal volume congruent by a symmetry of 16-I or of the half (the elements
# of Td fixing the half). Reported only; does not change FINAL.
TD = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3) if s[0] * s[1] * s[2] == 1]
act = lambda g, v: tuple(g[1][i] * v[g[0][i]] for i in range(3))
def cand(V, F):
    E = {frozenset((p, q)) for f in F for p, q in itertools.combinations(f, 2) if sum(1 for g in F if {p, q} <= g) == 2}
    return list(V) + [tuple((p[i] + q[i]) / 2 for i in range(3)) for p, q in (tuple(e) for e in E)] + \
        [tuple(sum(v[i] for v in f) / len(f) for i in range(3)) for f in F]
def planes_through(o, P):
    out = set()
    for a, b in itertools.combinations(P, 2):
        n = cross([a[i] - o[i] for i in range(3)], [b[i] - o[i] for i in range(3)])
        if not any(n): continue
        g = next(x for x in n if x != 0); n = tuple(x / g for x in n); out.add((n, dot(n, o)))
    return sorted(out)
o0 = (R(0), R(0), R(0)); res = {}
for n, d in planes_through(o0, cand(V16, F16)):
    Ha = H16 + [(n, d)]; Hb = H16 + [(tuple(-x for x in n), -d)]
    Va, Vb = polytope(Ha), polytope(Hb); Fa = faces(Va, Ha)
    if len(Fa) != 11 or volume(Va, Fa) * 2 != vol16 or not any({act(g, v) for v in Vb} == set(Va) for g in TD): continue
    stab = [g for g in TD if {act(g, v) for v in Va} == set(Va)]
    cen = tuple(sum(v[i] for v in Va) / len(Va) for i in range(3))
    for m, e in planes_through(cen, cand(Va, Fa)):
        H1 = Ha + [(m, e)]; H2 = Ha + [(tuple(-x for x in m), -e)]
        V1, V2 = polytope(H1), polytope(H2)
        if len(V1) < 4 or len(V2) < 4: continue
        F1 = faces(V1, H1)
        if len(F1) != 8 or volume(V1, F1) * 2 != volume(Va, Fa): continue
        if any({act(g, v) for v in V2} == set(V1) for g in TD):
            res.setdefault(signature(V1, F1), set()).add((tuple(str(x) for x in n), tuple(str(x) for x in m), str(e)))
for s_, L in sorted(res.items()): print(f'(c) 8-faced halves of an 11-faced half: {s_}: {len(L)}, e.g. {sorted(L)[:2]}')
print('8-XXXVI (2024-28) in (c):', any(s_.endswith(' 2024-28') for s_ in res))


print('FINAL ok (16-I divisions exact)' if okall else 'FINAL FAIL')
