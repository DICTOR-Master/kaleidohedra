"""Independent exact check of the periodic tiling of cap solid row 50 reported by tile_search_tetoct.py (index 60).

Does NOT import any study script.  Exact rational arithmetic throughout (fractions.Fraction).

Definition followed (README, section "Caps", "Definition used (#49 5, quoted)"):
  "n caps on a solid P of edge e is S = hull(P + k1, ..., P + kn) = P (+) K, K the ... regular tetrahedron (four caps) of side e
   with corners ki."
Row 50 (results/caps.json): P = truncated tetrahedron, corners = permutations of (3,1,1) with an even number of minus signs
(geom.py), K = (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1) (stored in caps.json row 50), so e = 2 sqrt2.

Steps
 1. U_def = hull(P + K) built here from those corners (own exact hull); compared with caps.json row 50 corners.
 2. The claim's reference placement U_claim (tile_search_tetoct.py docstring: 0 <= x+y-z, x-y+z, -x+y+z <= 6, 2 <= x+y+z <= 8)
    is shown congruent to U_def (U_claim = -U_def/2 + (2,2,2), honeycomb edge sqrt2); each listed piece is sign*U_claim + t,
    an isometric image of U_claim (sign -1 = point reflection = mirror image; U is achiral, so it is also a proper motion,
    which is exhibited).
 3. Honeycomb cells (tetrahedra in the unit cubes, octahedra at odd-sum integer points) contained in each copy, found by
    vertex containment; their volumes sum to vol(U), so each copy is exactly a union of cells.  Cells reduced mod the period
    lattice L by exact coordinates in the basis of L; every one of the 3n cell classes of R^3/L must be hit exactly once.
 4. Faces, corners, edges, volume of U; convexity (U is a hull by definition; the face planes are checked to be facets).
 5. Controls that must fail: a perturbed translation; index 40 with the first four pieces.
Usage: python check_tiling_row50.py RESULTS
"""
import sys, os, json, itertools
from fractions import Fraction as Fr

OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
LOG = open(os.path.join(OUT, 'check_tiling_row50.log'), 'w')
REC = {}


def say(s):
    print(s)
    LOG.write(s + '\n')
    LOG.flush()


def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def mul(c, a): return tuple(c * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def det3(c1, c2, c3): return dot(c1, cross(c2, c3))


def hull(pts):
    """exact convex hull of points in Q^3: corners, facets (outward normal n, offset d with n.x <= d, corner indices in cyclic order)"""
    pts = sorted(set(tuple(Fr(x) for x in p) for p in pts))
    facets = {}
    for i, j, k in itertools.combinations(range(len(pts)), 3):
        n = cross(sub(pts[j], pts[i]), sub(pts[k], pts[i]))
        if n == (0, 0, 0):
            continue
        d = dot(n, pts[i])
        s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s):
            pass
        elif all(x >= 0 for x in s):
            n, d = mul(-1, n), -d
        else:
            continue
        g = max(abs(x) for x in n)
        key = (tuple(x / g for x in n), d / g)
        facets[key] = None
    # corners = points that are not in the relative interior of anything: extreme points
    on = {key: [i for i, p in enumerate(pts) if dot(key[0], p) == key[1]] for key in facets}
    corners = [i for i in range(len(pts)) if sum(1 for key in on if i in on[key]) >= 3]
    # (a point on >= 3 facets with independent normals is a corner; checked below via the cyclic order)
    faces = []
    for (n, d), idx in on.items():
        idx = [i for i in idx if i in corners]
        c = mul(Fr(1, len(idx)), tuple(sum(pts[i][t] for i in idx) for t in range(3)))
        a0 = sub(pts[idx[0]], c)
        b0 = cross(n, a0)

        def ang(i):  # exact cyclic order: upper half-plane first, then by a monotone function of the angle
            v = sub(pts[i], c)
            x, y = dot(v, a0), dot(v, b0)
            if y > 0 or (y == 0 and x > 0):
                return (0, -x / (abs(x) + abs(y)))
            return (1, x / (abs(x) + abs(y)))
        idx.sort(key=ang)
        faces.append((n, d, idx))
    return [pts[i] for i in range(len(pts))], corners, faces


def volume(pts, faces):
    o = pts[faces[0][2][0]]
    v = Fr(0)
    for n, d, idx in faces:
        for a, b in zip(idx[1:-1], idx[2:]):
            v += abs(det3(sub(pts[idx[0]], o), sub(pts[a], o), sub(pts[b], o)))
    return v / 6


def ineq_vertices(H):
    """vertices of {x : n.x <= d for (n, d) in H}"""
    vs = set()
    for (n1, d1), (n2, d2), (n3, d3) in itertools.combinations(H, 3):
        D = det3(n1, n2, n3)
        if D == 0:
            continue
        # Cramer on rows n1, n2, n3
        cols = list(zip(n1, n2, n3))
        rhs = (d1, d2, d3)
        x = []
        for t in range(3):
            M = [list(r) for r in (n1, n2, n3)]
            for r in range(3):
                M[r][t] = rhs[r]
            x.append(Fr(det3(*[tuple(M[r][c] for r in range(3)) for c in range(3)]), 1) / D)
        p = tuple(Fr(v) for v in x)
        if all(dot(n, p) <= d for n, d in H):
            vs.add(p)
    return vs


OK = True


def check(label, ok):
    global OK
    say(('  ok    ' if ok else '  FAIL  ') + label)
    REC.setdefault('checks', []).append([label, bool(ok)])
    if not ok:
        OK = False


# ---------------- 1. U from the definition ------------------------------------------------------------------------------
P = []
for v in itertools.permutations((3, 1, 1)):
    for sg in itertools.product((1, -1), repeat=3):
        if sg.count(-1) % 2 == 0:
            P.append(tuple(Fr(a * b) for a, b in zip(v, sg)))
P = sorted(set(P))
K = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
say('1. U_def = hull(P + K), P = truncated tetrahedron (perms of (3,1,1), even minus signs), K = regular tetrahedron of the same edge')
check(f'P has 12 corners: {len(P)}', len(P) == 12)
pts, cor, faces = hull([add(p, k) for p in P for k in K])
U_def = sorted(pts[i] for i in cor)
caps = json.load(open(os.path.join(OUT, 'caps.json')))
r50 = caps[50]
check(f'caps.json row 50 is the truncated tetrahedron with 4 caps, K as here: {r50["solid"]}, {r50["caps"]} caps',
      r50['solid'] == 'truncated tetrahedron' and r50['caps'] == 4 and [[Fr(x) for x in k] for k in r50['K']] == [list(map(Fr, k)) for k in K])
check('corners of U_def = corners stored in caps.json row 50 (integers, exact)',
      U_def == sorted(tuple(Fr(int(x)) for x in c) for c in r50['corners_float']))

# ---------------- 4. what U is -------------------------------------------------------------------------------------------
U_def_pts = U_def
_, cor2, faces = hull(U_def_pts)
nverts = len(cor2)
edges = set()
for n, d, idx in faces:
    for a, b in zip(idx, idx[1:] + idx[:1]):
        edges.add(frozenset((a, b)))
say(f'4. U_def: corners {nverts}, edges {len(edges)}, faces {len(faces)}, Euler {nverts - len(edges) + len(faces)}')
check('V, E, F = 12, 18, 8', (nverts, len(edges), len(faces)) == (12, 18, 8))
fdesc = []
for n, d, idx in faces:
    sides = [dot(sub(U_def_pts[b], U_def_pts[a]), sub(U_def_pts[b], U_def_pts[a])) for a, b in zip(idx, idx[1:] + idx[:1])]
    fdesc.append((len(idx), sides, n, d))
tri = [f for f in fdesc if f[0] == 3]
hexa = [f for f in fdesc if f[0] == 6]
check(f'4 triangles with squared sides 8 (side e = 2 sqrt2): {[f[1] for f in tri]}', len(tri) == 4 and all(f[1] == [8, 8, 8] for f in tri))
check(f'4 hexagons with squared sides alternating 32, 8 (2e, e): {[f[1] for f in hexa]}',
      len(hexa) == 4 and all(sorted(f[1]) == [8, 8, 8, 32, 32, 32] and all(f[1][i] != f[1][(i + 1) % 6] for i in range(6)) for f in hexa))
# convexity: every face plane leaves all corners on one side, and the facet list is complete (hull of corners = these faces)
check('convex: every face plane has all 12 corners on its inner side (U is the convex hull of its corners)',
      all(all(dot(n, p) <= d for p in U_def_pts) for _, _, n, d in fdesc))
volU_def = volume(U_def_pts, faces)
# big tetrahedron of edge 4e minus 4 corner tetrahedra of edge e: (64 - 4) * e^3/(6 sqrt2), e = 2 sqrt2 -> e^3/(6 sqrt2) = 8/3
check(f'volume of U_def = {volU_def} = 60 tetrahedra of edge e (each 8/3) = tetrahedron of edge 4e minus 4 of edge e', volU_def == 160)
REC['U'] = dict(convex=True, corners=[list(map(str, p)) for p in U_def_pts], V=nverts, E=len(edges), F=len(faces),
                faces=[dict(sides_sq=list(map(str, f[1])), normal=list(map(str, f[2])), offset=str(f[3])) for f in fdesc],
                volume_at_edge_2sqrt2=str(volU_def), volume_in_unit_tetrahedra=60, scale='e = 2 sqrt2 (caps.json); honeycomb copies at e = sqrt2')

# ---------------- 2. the claim's placement and the copies ---------------------------------------------------------------
say('2. reference placement of the claim (tile_search_tetoct.py docstring inequalities), honeycomb edge sqrt2')
Hc = [((1, 1, -1), 6), ((-1, -1, 1), 0), ((1, -1, 1), 6), ((-1, 1, -1), 0), ((-1, 1, 1), 6), ((1, -1, -1), 0),
      ((1, 1, 1), 8), ((-1, -1, -1), -2)]
U0 = sorted(ineq_vertices(Hc))
target = sorted(add(mul(Fr(-1, 2), p), (2, 2, 2)) for p in U_def_pts)
check(f'U_claim corners = -U_def/2 + (2,2,2) exactly ({len(U0)} corners): U_claim is congruent to U_def scaled to e = sqrt2', U0 == target)
# U achiral: some signed permutation (det +1) maps -U0 onto a translate of U0, so mirror copies are proper motions too
def signed_perms():
    for pm in itertools.permutations(range(3)):
        for sg in itertools.product((1, -1), repeat=3):
            M = [[0] * 3 for _ in range(3)]
            for r in range(3):
                M[r][pm[r]] = sg[r]
            yield M


def app(M, v): return tuple(sum(M[r][c] * v[c] for c in range(3)) for r in range(3))
def mdet(M): return det3(*[tuple(M[r][c] for r in range(3)) for c in range(3)])


negU0 = sorted(mul(-1, p) for p in U0)
proper = None
for M in signed_perms():
    if mdet(M) != 1:
        continue
    img = sorted(app(M, p) for p in U0)
    s = sub(negU0[0], img[0])
    if sorted(add(q, s) for q in img) == negU0:
        proper = (M, s)
        break
check(f'U is achiral: -U_claim = R U_claim + s with R a rotation (det +1) {proper[0] if proper else None}, s = {tuple(map(str, proper[1])) if proper else None}',
      proper is not None)

claim = json.load(open(os.path.join(OUT, 'tile_search_tetoct.json')))['found'][0]
H_w = claim['H']           # columns in FCC coordinates
pieces = [(sg, tuple(t)) for sg, t in claim['pieces']]
B = [(1, 1, 0), (1, 0, 1), (0, 1, 1)]   # FCC basis (columns), as the claim states


def w2v(w): return tuple(sum(w[i] * B[i][t] for i in range(3)) for t in range(3))


def fcc(v): return all(isinstance(x, int) for x in v) and sum(v) % 2 == 0


# ---------------- honeycomb cells ----------------------------------------------------------------------------------------
def cells_in(corners, H):
    """honeycomb cells inside the convex solid {n.x <= d}: tetrahedra (FCC corners of each unit cube), octahedra (odd-sum point +- unit vectors)"""
    lo = [min(p[t] for p in corners) for t in range(3)]
    hi = [max(p[t] for p in corners) for t in range(3)]
    rng = [range(int(lo[t]) - 1, int(hi[t]) + 2) for t in range(3)]
    inside = lambda p: all(dot(n, p) <= d for n, d in H)
    out = []
    for i, j, k in itertools.product(*rng):
        cube = [(i + a, j + b, k + c) for a, b, c in itertools.product((0, 1), repeat=3) if (i + a + j + b + k + c) % 2 == 0]
        if all(inside(p) for p in cube):
            out.append(('T', tuple(Fr(2 * x + 1, 2) for x in (i, j, k)), Fr(1, 3)))
        if (i + j + k) % 2 == 1:
            octa = [(i + s * (t == 0), j + s * (t == 1), k + s * (t == 2)) for t in range(3) for s in (1, -1)]
            if all(inside(p) for p in octa):
                out.append(('O', (Fr(i), Fr(j), Fr(k)), Fr(4, 3)))
    return out


def facets_of(corners):
    _, _, fs = hull(corners)
    return [(n, d) for n, d, _ in fs]


def run(label, Hw, pieces, expect_tiling):
    say(f'  -- {label}: period columns (FCC coords) {Hw}, {len(pieces)} pieces')
    Lc = [w2v(h) for h in Hw]
    D = det3(*Lc)
    n = abs(D) // 2               # FCC has 2 units of volume per lattice point (det B = -2)
    ok = all(fcc(v) for v in Lc) and all(fcc(t) for _, t in pieces)
    res = dict(label=label, period_vectors=[list(v) for v in Lc], det=D, index=n, pieces=[[s, list(t)] for s, t in pieces])
    counts = {}
    vol_ok = True
    for sg, t in pieces:
        cs = [add(mul(sg, p), t) for p in U0]
        Hp = facets_of(cs)
        cl = cells_in(cs, Hp)
        if sum(c[2] for c in cl) != 20 or len(cl) != 30:
            vol_ok = False
        for kind, c, _ in cl:
            # reduce the cell centre mod L: coordinates in the basis of L, fractional parts
            lam = [det3(*[c if j == i else Lc[j] for j in range(3)]) / D for i in range(3)]
            fr = tuple(x - (x.numerator // x.denominator) for x in lam)
            counts[(kind, fr)] = counts.get((kind, fr), 0) + 1
    # all cell classes of R^3/L: a fundamental domain holds n octahedra and 2n tetrahedra; enumerate them independently
    allc = set()
    lo = [min(0, *(v[t] for v in Lc)) for t in range(3)]
    span = [sum(abs(v[t]) for v in Lc) for t in range(3)]
    for i, j, k in itertools.product(*[range(lo[t] - 1, lo[t] + span[t] + 2) for t in range(3)]):
        for kind, c in (('T', (Fr(2 * i + 1, 2), Fr(2 * j + 1, 2), Fr(2 * k + 1, 2))), ('O', (Fr(i), Fr(j), Fr(k)))):
            if kind == 'O' and (i + j + k) % 2 == 0:
                continue
            lam = [det3(*[c if jj == ii else Lc[jj] for jj in range(3)]) / D for ii in range(3)]
            allc.add((kind, tuple(x - (x.numerator // x.denominator) for x in lam)))
    nT = sum(1 for c in allc if c[0] == 'T')
    nO = sum(1 for c in allc if c[0] == 'O')
    mult = sorted(set(counts.values()))
    missing = len(allc - set(counts))
    extra = len(set(counts) - allc)
    tiling = ok and vol_ok and nT == 2 * n and nO == n and missing == 0 and extra == 0 and mult == [1]
    say(f'     det L = {D}, index n = {n}; periods and translations in FCC: {ok}; each copy = 30 cells of total volume 20 = vol(U): {vol_ok}')
    say(f'     cell classes of R^3/L: {nT} tetrahedra (2n = {2 * n}), {nO} octahedra (n = {n}); hit by the copies: {len(counts)} classes, '
        f'multiplicities {mult}, missed {missing}, outside {extra}')
    res.update(classes_T=nT, classes_O=nO, hit=len(counts), multiplicities=mult, missed=missing, tiling=tiling)
    check(f'{label}: ' + ('exact tiling (every cell class covered exactly once)' if tiling else 'NOT a tiling'), tiling == expect_tiling)
    return res


say('3. exact cover over one period cell')
check(f'pieces: {len(pieces)} = 3 copies of U and 3 of -U', sorted(s for s, _ in pieces) == [-1, -1, -1, 1, 1, 1])
REC['claim'] = run('claimed tiling, index 60', H_w, pieces, True)

say('5. controls (must fail)')
pert = list(pieces)
pert[1] = (pert[1][0], add(pert[1][1], (1, 1, 0)))
REC['control_perturbed'] = run('control A: piece 2 shifted by (1,1,0)', H_w, pert, False)
H40 = [H_w[0], H_w[1], [1, 1, 2]]
REC['control_index40'] = run('control B: index 40, first four pieces, third period column (1,1,2)', H40, pieces[:4], False)
REC['verdict'] = 'tiling confirmed' if OK else 'FAILED'
json.dump(REC, open(os.path.join(OUT, 'check_tiling_row50.json'), 'w'), indent=1, default=str)
say('FINAL ' + ('ok: tiling confirmed' if OK else 'FAILED'))
