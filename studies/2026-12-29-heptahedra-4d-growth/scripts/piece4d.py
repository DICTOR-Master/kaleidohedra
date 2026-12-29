# piece4d.py (29 Dec 2026): the 4D piece of DICTO's growth and the law of its cut. Exact (Fractions, Q(sqrt5)).
# PURPOSE: Question 1 of the tie "heptahedra growth in four dimensions": which cut of the 4-simplex at its outer corners fills
# space (the 4D analogue of #126 Proposition 4, "the cuts must sum to one").
# usage: python piece4d.py out.json
import sys, json, itertools
from fractions import Fraction as Fr
from math import comb
from q5 import *

out = {}
# ---- A1. the piece = half tesseract {s in [0,1]^4, sum s <= 2}: faces by brute force -------------------------------------
def rank(rows):
    A = [list(map(Fr, r)) for r in rows]; rk = 0
    for c in range(len(A[0]) if A else 0):
        p = next((r for r in range(rk, len(A)) if A[r][c] != 0), None)
        if p is None: continue
        A[rk], A[p] = A[p], A[rk]
        for r in range(len(A)):
            if r != rk and A[r][c] != 0:
                f = A[r][c] / A[rk][c]; A[r] = [x - f * y for x, y in zip(A[r], A[rk])]
        rk += 1
    return rk
def adim(P):
    P = list(P)
    return rank([[x - y for x, y in zip(p, P[0])] for p in P[1:]]) if len(P) > 1 else 0
def faces_of(verts, cons):
    """cons: list of (normal, bound) meaning normal.x <= bound. Returns {dim: set of frozenset(vertices)}."""
    tight = [frozenset(v for v in verts if sum(a * b for a, b in zip(n, v)) == bd) for n, bd in cons]
    F = {}
    seen = set()
    frontier = {frozenset(verts)}
    while frontier:
        new = set()
        for f in frontier:
            for t in tight:
                g = f & t
                if g and g not in seen: seen.add(g); new.add(g)
        frontier = new
    for g in seen: F.setdefault(adim(g), set()).add(g)
    return F
def piece_cons(dim, bound):
    cons = []
    for i in range(dim):
        e = [0] * dim; e[i] = 1; cons.append((tuple(e), 1)); e2 = [0] * dim; e2[i] = -1; cons.append((tuple(e2), 0))
    cons.append((tuple([1] * dim), bound)); return cons
def piece_verts(dim, bound):
    """vertices of {s in [0,1]^dim, sum <= bound}: all 4-subsets of constraints solved exactly would be general; here the
    vertices are 0/1 points of weight <= bound and, when bound is not an integer, the points on cube edges with sum = bound."""
    V = set()
    for u in itertools.product([0, 1], repeat=dim):
        if sum(u) <= bound: V.add(tuple(map(Fr, u)))
        for i in range(dim):
            if u[i] == 0 and sum(u) < bound < sum(u) + 1:
                w = list(map(Fr, u)); w[i] = Fr(bound) - sum(u); V.add(tuple(w))
    return sorted(V)
def describe(dim, bound):
    V = piece_verts(dim, bound); F = faces_of(V, piece_cons(dim, bound))
    fv = [len(F.get(k, ())) for k in range(dim)]
    facets = []
    for f in F[dim - 1]:
        sub = [g for k in range(dim - 2, -1, -1) for g in F.get(k, ()) if g < f]
        nv = len(f); n2 = len([g for g in F[dim - 2] if g < f])
        sizes = sorted(len(g) for g in F[dim - 2] if g < f)
        facets.append((nv, n2, tuple(sizes)))
    return V, F, fv, sorted(facets)
V4, F4, fv4, fac4 = describe(4, 2)
assert fv4[0] - fv4[1] + fv4[2] - fv4[3] == 0                      # Euler, 4D
out['piece4d'] = {'f_vector(V,E,F,C)': fv4, 'facets(vertices, faces, sides of faces)': [list(map(str, f)) for f in fac4]}
assert fv4 == [11, 28, 26, 9]
# facets: 4 tetrahedra (4 vertices), 1 octahedron (6 vertices, 8 triangles), 4 heptahedra (7 vertices: 3 four-sided + 4 triangles)
assert sorted(f[0] for f in fac4) == [4, 4, 4, 4, 6, 7, 7, 7, 7]
assert [f for f in fac4 if f[0] == 7][0] == (7, 7, (3, 3, 3, 3, 4, 4, 4))
V3, F3, fv3, fac3 = describe(3, Fr(3, 2))
assert fv3 == [10, 15, 7] and sorted(f[0] for f in fac3) == [3, 3, 3, 5, 5, 5, 6]     # the 3D piece, control
out['piece3d_control'] = {'f_vector': fv3}
# volume: {[0,1]^d, sum <= t} = (1/d!) sum_k (-1)^k C(d,k) (t-k)_+^d
def slab_vol(d, t):
    f = 1
    for i in range(2, d + 1): f *= i
    return sum((-1) ** k * comb(d, k) * max(Fr(t) - k, 0) ** d for k in range(d + 1)) / f
assert slab_vol(4, 2) == Fr(1, 2) and slab_vol(3, Fr(3, 2)) == Fr(1, 2)
simplex_vol = Fr(2 ** 4, 24)                                         # simplex 0, 2 e_i
out['volume'] = {'piece/parallelotope': '1/2', 'piece/simplex': str(slab_vol(4, 2) / simplex_vol),
                 'control: cut 1/3 in 4D, piece/parallelotope (edges = 2/3 of the simplex edges)': str(slab_vol(4, Fr(3, 2)))}
assert slab_vol(4, 2) / simplex_vol == Fr(3, 4)
assert slab_vol(4, Fr(3, 2)) != Fr(1, 2)                              # control: the third cut does not halve its parallelotope

# ---- A2. Dehn-Hadwiger invariant of the cut simplex, by direct enumeration of its 2-faces ---------------------------------
# barycentric coordinates lam_1..lam_4 (lam_0 = 1 - sum). Facets: lam_k >= 0 (k = 0..4), lam_k <= 1 - c_k (k = 1..4).
def cut_piece_brackets(cuts):
    cons = []   # (type, k, vector a, bound b):  a.lam <= b
    for k in range(1, 5):
        e = [0] * 4; e[k - 1] = -1; cons.append(('lo', k, tuple(e), Fr(0)))
        e = [0] * 4; e[k - 1] = 1; cons.append(('hi', k, tuple(e), 1 - Fr(cuts[k - 1])))
    cons.append(('lo', 0, (1, 1, 1, 1), Fr(1)))
    verts = set()
    for S in itertools.combinations(range(len(cons)), 4):
        A = [[Fr(x) for x in cons[i][2]] + [cons[i][3]] for i in S]
        if rank([r[:4] for r in A]) < 4: continue
        M = [[Q5(x) for x in r[:4]] for r in A]; B = [[Q5(r[4])] for r in A]
        x = tuple(row[0].a for row in solve(M, B))
        if all(sum(a * b for a, b in zip(c[2], x)) <= c[3] for c in cons): verts.add(x)
    verts = sorted(verts)
    def area2d(P, drop):
        keep = [i for i in range(4) if i not in drop]
        Q = sorted(set((p[keep[0]], p[keep[1]]) for p in P))
        if len(Q) < 3: return Fr(0)
        cx = sum(q[0] for q in Q) / len(Q); cy = sum(q[1] for q in Q) / len(Q)
        import math
        Q.sort(key=lambda q: math.atan2(float(q[1] - cy), float(q[0] - cx)))   # ordering only; the area is exact
        a = Fr(0)
        for i in range(len(Q)):
            x1, y1 = Q[i]; x2, y2 = Q[(i + 1) % len(Q)]; a += x1 * y2 - x2 * y1
        return abs(a) / 2
    br = {}
    for i, j in itertools.combinations(range(len(cons)), 2):
        ti, ki, ai, bi = cons[i]; tj, kj, aj, bj = cons[j]
        if ki == kj: continue                                           # parallel facets
        f = [v for v in verts if sum(a * b for a, b in zip(ai, v)) == bi and sum(a * b for a, b in zip(aj, v)) == bj]
        if len(f) < 3 or adim(f) != 2: continue
        # the face is parallel to the 2-face lam_ki = lam_kj = 0 of the simplex: area ratio is affine, read in two free coordinates
        pair = tuple(sorted((ki, kj)))
        idx = [k for k in range(1, 5) if k not in pair]                # free barycentric coordinates among lam_1..lam_4
        drop = [k - 1 for k in range(1, 5) if k not in idx[:2]]
        tri = [tuple(Fr(int(m == k)) for m in range(1, 5)) for k in range(0, 5) if k not in pair]   # corners of that 2-face
        r = area2d(f, drop) / area2d(tri, drop)
        sgn = 1 if ti == tj else -1                                     # angle theta (same type) or pi - theta (mixed)
        br[pair] = br.get(pair, Fr(0)) + sgn * r
    return verts, br
res = {}
for cuts in [(Fr(1, 2),) * 4, (Fr(1, 3),) * 4, (Fr(1, 4),) * 4, (Fr(1, 2), Fr(1, 4), Fr(1, 4), Fr(1, 8)), (Fr(2, 3), Fr(1, 3), Fr(1, 3), Fr(1, 3))]:
    verts, br = cut_piece_brackets(cuts)
    want = 1 - sum(c * c for c in cuts)
    assert len(br) == 10 and all(v == want for v in br.values()), (cuts, br)
    res[str([str(c) for c in cuts])] = {'vertices': len(verts), 'coefficient of every A_ij (x) theta_ij': str(want)}
out['dehn_hadwiger_of_cut_simplex'] = res
out['dehn_hadwiger_note'] = ('D(piece) = (1 - c1^2 - c2^2 - c3^2 - c4^2) D(T), checked 2-face by 2-face for five sets of cuts; '
                             'zero for (1/2,1/2,1/2,1/2); 5/9 D(T) for thirds (control)')
# uniqueness on a grid: disjoint corners (ci + cj <= 1), sum of squares = 1
N = 60; sols = set()
for c in itertools.combinations_with_replacement(range(N + 1), 4):
    if c[2] + c[3] <= N and sum(x * x for x in c) == N * N: sols.add(c)   # sorted ascending: the two largest decide disjointness
out['grid_solutions_sum_squares_one (cuts as 60ths, sorted)'] = sorted(sols)
assert sorted(sols) == [(0, 0, 0, 60), (30, 30, 30, 30)]

# ---- A3. every dimension: the cut 1 - 2/d and the inclusion-exclusion over overlapping corners ----------------------------
dims = {}
for d in range(3, 13):
    c = 1 - Fr(2, d)
    tot = sum((-1) ** k * comb(d, k) * max(1 - Fr(2 * k, d), 0) ** (d - 2) for k in range(d + 1))
    dims[d] = str(tot); assert tot == 0
    if d <= 4: assert 1 - d * c ** (d - 2) == 0
out['every_dimension: sum_k (-1)^k C(d,k) (1-2k/d)_+^(d-2), d = 3..12'] = dims

# ---- A4. the cone simplices of the six regular 4-polytopes: dihedral angles and the Dehn-Hadwiger invariant ---------------
def simplex_angles(P):
    """P: 5 points. Returns for each pair of facets (i, j): cos(2 theta_ij) in Q(sqrt5), rational-angle flag, area^2 of the 2-face."""
    M = [list(vsub(P[k], P[0])) for k in range(1, 5)]                  # rows e_k
    Minv = inverse(M)                                                   # columns of Minv = gradients of lam_k
    g = {k: tuple(Minv[r][k - 1] for r in range(4)) for k in range(1, 5)}
    g[0] = tuple(-(g[1][r] + g[2][r] + g[3][r] + g[4][r]) for r in range(4))
    res = []
    for i, j in itertools.combinations(range(5), 2):
        gij = dot(g[i], g[j]); c2 = 2 * gij * gij / (dot(g[i], g[i]) * dot(g[j], g[j])) - 1
        tri = [P[k] for k in range(5) if k not in (i, j)]
        u = vsub(tri[1], tri[0]); w = vsub(tri[2], tri[0])
        a2 = (dot(u, u) * dot(w, w) - dot(u, w) * dot(u, w)) * Fr(1, 4)
        res.append({'facets': (i, j), 'cos2theta': c2, 'acute': gij.sign() < 0, 'rational': cos_is_rational_angle(c2), 'area2': a2})
    return res
V = v600(); adj, cells = cells600(V)
def cen(ps):
    t = ps[0]
    for p in ps[1:]: t = vadd(t, p)
    return vscale(Fr(1, len(ps)), t)
O = qv(0, 0, 0, 0)
simp = {}
simp['5-cell (centre, cell)'] = [O] + v5()[:4]
simp['16-cell (centre, cell)'] = [O] + [qv(1, 0, 0, 0), qv(0, 1, 0, 0), qv(0, 0, 1, 0), qv(0, 0, 0, 1)]
simp['600-cell (centre, cell)'] = [O] + [V[i] for i in cells[0]]
simp['tesseract (centre, cell centre, face centre, edge)'] = [O, qv(1, 0, 0, 0), qv(1, 1, 0, 0), qv(1, 1, 1, 1), qv(1, 1, 1, -1)]
simp['24-cell (centre, cell centre, triangle)'] = [O, qv(1, 0, 0, 0), qv(1, 1, 0, 0), qv(1, 0, 1, 0), qv(1, 0, 0, 1)]
# 120-cell (Red Queen) as the dual: vertices = sums of the 4 corners of the 600-cell's cells
v0, a0 = cells[0][0], cells[0][1]
star = [c for c in cells if v0 in c]; assert len(star) == 20
w = lambda c: vadd(vadd(V[c[0]], V[c[1]]), vadd(V[c[2]], V[c[3]]))
Ccell = cen([w(c) for c in star])
ring = [c for c in star if a0 in c]; assert len(ring) == 5
Fcen = cen([w(c) for c in ring])
c1 = ring[0]; c2 = next(c for c in ring[1:] if len(set(c) & set(c1)) == 3)
simp['120-cell (centre, cell centre, face centre, edge)'] = [O, Ccell, Fcen, w(c1), w(c2)]
angs = {}
for name, P in simp.items():
    A = simplex_angles(P)
    irr = [x for x in A if not x['rational']]
    rec = {'two-faces': 10, 'rational angles': 10 - len(irr),
           'irrational': [{'facets': x['facets'], 'cos(2 theta)': repr(x['cos2theta']), 'area^2': repr(x['area2'])} for x in irr]}
    if irr:
        # all irrational angles equal with equal areas: D(T) = (number) * A (x) theta, non-zero
        same = all(x['cos2theta'] == irr[0]['cos2theta'] and x['area2'] == irr[0]['area2'] and x['acute'] == irr[0]['acute'] for x in irr)
        rec['D(T)'] = 'NOT zero' if same else 'irrational angles of several kinds: not decided here'
        rec['irrational angle = half the dihedral angle of the polytope, cos(dihedral)'] = repr(irr[0]['cos2theta'])
    else:
        rec['D(T)'] = 'zero (every dihedral angle a rational multiple of pi)'
    angs[name] = rec
out['cone_simplices'] = angs
assert angs['5-cell (centre, cell)']['D(T)'] == 'NOT zero' and angs['600-cell (centre, cell)']['D(T)'] == 'NOT zero'
assert angs['5-cell (centre, cell)']['irrational'][0]['cos(2 theta)'] == '1/4'
for k in ['16-cell (centre, cell)', 'tesseract (centre, cell centre, face centre, edge)', '24-cell (centre, cell centre, triangle)',
          '120-cell (centre, cell centre, face centre, edge)']:
    assert angs[k]['D(T)'].startswith('zero'), k
ok = (fv4 == [11, 28, 26, 9] and fv3 == [10, 15, 7] and slab_vol(4, 2) / simplex_vol == Fr(3, 4)
      and all(v['coefficient of every A_ij (x) theta_ij'] == str(1 - sum(Fr(c) ** 2 for c in eval(k))) for k, v in res.items())
      and sorted(sols) == [(0, 0, 0, 60), (30, 30, 30, 30)] and all(v == '0' for v in dims.values())
      and [k for k, v in angs.items() if v['D(T)'] == 'NOT zero'] == ['5-cell (centre, cell)', '600-cell (centre, cell)']
      and sum(v['D(T)'].startswith('zero') for v in angs.values()) == 4)
out['FINAL'] = 'ok' if ok else 'FAIL'
json.dump(out, open(sys.argv[1], 'w'), indent=1, default=str)
print(json.dumps(out, indent=1, default=str)); print('FINAL ok' if ok else 'FINAL FAIL: a check of piece4d.py did not hold')
