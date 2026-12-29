"""The angle bound for Minkowski sums, and what it settles (29 Dec 2026).  Exact.

Purpose: replace the "almost every direction" verdicts of the sphere-cell step by statements on whole cells, independent of
accidental angle relations, and extend the space-filling exclusions to caps in every position.

LEMMA (angle bound).  Let P be a convex polytope such that at every corner v the outward normals of the faces at v have
pairwise non-negative dot products.  Put  theta*(P) = pi - max over corners v and face pairs at v of angle(n_f, n_g)
(for corners of degree 3 this is the smallest dihedral angle at v).  Then for EVERY convex polytope K (a segment, a
triangle, a tetrahedron, any position, any size) every dihedral angle of P + K is >= theta*(P).  Moreover, if the
normal arc of an edge d of P is cut by the normal fan of K into two or more pieces, P + K has an edge parallel to d with
dihedral angle >= (pi + theta_d)/2.
Proof.  The normal arc of an edge of P + K (its outward normals, a great-circle arc of length pi minus the dihedral angle)
is an edge of the common refinement of the two normal fans: a piece of the normal arc of an edge of P (length < pi - theta_d)
or a piece of an arc of K lying in one normal cone N_v of a corner v of P.  For two unit vectors x, y in N_v, write them as
positive combinations of the face normals a_i at v: x.y >= min a_i.a_j (because all a_i.a_j >= 0 and a combination of unit
vectors has length <= the sum of its weights), so angle(x, y) <= max angle(a_i, a_j) = pi - theta*(v).  Splitting an arc of
length pi - theta_d into pieces leaves one piece of length <= (pi - theta_d)/2.  QED.

COROLLARY (no tiling).  At a general point of an edge of a tile the tiles there are wedges along that edge, or one
half-space plus wedges (tiling.py).  If theta*(P) > pi/2, every dihedral angle of S = P + K exceeds pi/2: beside a face
theta + theta' = pi is impossible, two wedges give < 2 pi and four give > 2 pi, so exactly three wedges meet, and every
dihedral angle of S is <= 2 pi - 2 theta*(P).
 (a) theta*(P) > 2 pi/3: no angle is small enough: S fills space in no arrangement, for every K.
 (b) theta*(P) > 3 pi/5 and some normal arc of P is cut by the fan of K: the angle >= (pi + theta*)/2 exceeds 2 pi - 2 theta*:
     S fills space in no arrangement.
Which arcs are cut: for a stretch (K = segment u) an arc is cut iff its two faces have opposite signs n.u, i.e. iff S has
a belt parallelogram.  For a triangle K (three caps) iff a corner +-m of the fan of K (m the normal of the triangle) or a
crossing with one of the three half-circles of K lies inside the arc.

This script: (1) theta*(P) and the hypothesis for all 18 solids, exactly; (2) the truncated octahedron in every stretch
direction: every direction with no cut arc lies on two face-normal circles (proof in the README), so it is one of the finitely
many u = n_f x n_g; all are tested exactly; (3) the truncated octahedron with three caps in EVERY position: the same argument
on the half-circles of K (length pi, longer than any normal cone of the truncated octahedron, 70.53 degrees) puts every
edge direction of K on some n_f x n_g; every equilateral triangle with its three edge directions in that set is built and
tested exactly; the positions with no cut arc are classified and given the edge-angle test; (4) a numerical cross-check of
the lemma against every dihedral angle stored in stretches.json, caps.json and stretch_cells.json.
usage: python angle_lemma.py RESULTS_DIR
"""
import sys, os, json, itertools, math
from fractions import Fraction as Fr
import mpmath as mp
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom
import caps as C


def angle_test(angles):
    """the edge-angle test of tiling.py (same search; copied because tiling.py writes its log on import)."""
    th = [float(a) for a in angles]
    n = len(th)
    order_ = sorted(range(n), key=lambda i: -th[i])

    def dfs(start, rem, cur):
        if abs(rem) < 1e-9:
            return list(cur)
        for oi in range(start, n):
            i = order_[oi]
            if th[i] <= rem + 1e-9:
                cur.append(i)
                r = dfs(oi, rem - th[i], cur)
                cur.pop()
                if r is not None:
                    return r
        return None
    res = []
    for i in range(n):
        found = None
        for target in (2 * math.pi, math.pi):
            r = dfs(0, target - th[i], [])
            if r is not None:
                tot = angles[i] + sum(angles[k] for k in r)
                assert abs(tot - (2 * mp.pi if target > 4 else mp.pi)) < mp.mpf(10) ** -40
                found = [round(math.degrees(th[k]), 4) for k in r]
                break
        res.append(found)
    return res, None

R = sys.argv[1]
LOG = open(os.path.join(R, 'angle_lemma.log'), 'w')
CH = []
OUT = {}


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    LOG.write(s + '\n')
    LOG.flush()


def check(label, ok):
    CH.append((label, bool(ok)))
    say(('PASS ' if ok else 'FAIL ') + label)
    return ok


mp.mp.dps = 60
S = geom.solids()
by_abbr = {S[n]['abbr']: n for n in S}


# ---- (1) theta* for all solids --------------------------------------------------------------------------------------
def theta_star(sol):
    H = sol['hull']
    F = sol['field']
    faces_at = {}
    for k, f in enumerate(H['faces']):
        for i in f:
            faces_at.setdefault(i, []).append(k)
    hyp = True
    cmin = None  # smallest cos(angle between normals at a corner), as (exact cos^2, sign)
    for v, fs in faces_at.items():
        for a, b in itertools.combinations(fs, 2):
            n1, n2 = H['normals'][a], H['normals'][b]
            d = dot(n1, n2)
            if d.sign() < 0:
                hyp = False
                continue
            c2 = d * d / (dot(n1, n1) * dot(n2, n2))
            if cmin is None or (c2 - cmin).sign() < 0:
                cmin = c2
    return hyp, cmin  # theta* = pi - arccos(sqrt(cmin))


def gt_108(F, c2):
    """theta* > 3pi/5  <=>  c > (sqrt5 - 1)/4  <=>  c^2 > (3 - sqrt5)/8 (c > 0), exact in F."""
    x = c2 * 8 - 3          # need x > -sqrt5
    if x.sign() >= 0:
        return True
    return (x * x - 5).sign() < 0


table = []
for name in C.ORDER:
    sol = S[name]
    geom.check_solid(name, sol)
    hyp, c2 = theta_star(sol)
    F = sol['field']
    if not hyp:  # some normals at a corner at more than 90 degrees: theta* < 90 (reported, not used)
        row = dict(solid=name, abbr=sol['abbr'], hypothesis=False, theta_star_deg=None, theta_star_cos2=None, gt90=False, gt108=False, gt120=False)
        table.append(row)
        say(f'{name:28s} hypothesis False (two face normals at a corner make an obtuse angle): lemma not used')
        continue
    th = math.degrees(math.pi - math.acos(math.sqrt(float(c2))))
    row = dict(solid=name, abbr=sol['abbr'], hypothesis=hyp, theta_star_deg=round(th, 4), theta_star_cos2=repr(c2),
               gt90=hyp and not c2.is_zero(), gt108=hyp and gt_108(F, c2), gt120=hyp and (c2 * 4 - 1).sign() > 0)
    table.append(row)
    say(f'{name:28s} hypothesis {hyp!s:5s} theta* = {th:8.4f} deg (cos^2 of the widest normal angle {c2!r}); > 90: {row["gt90"]}, > 108: {row["gt108"]}, > 120: {row["gt120"]}')
OUT['theta_star'] = table
t = {r['abbr']: r for r in table}
check('truncated cuboctahedron and truncated icosidodecahedron: hypothesis holds and theta* > 2pi/3 (125.26 and 142.62 deg): '
      'every P + K, every K, fills space in no arrangement', t['TCO']['gt120'] and t['TID']['gt120'])
check('truncated octahedron: hypothesis holds, 3pi/5 < theta* = 109.47 deg <= 2pi/3: excluded wherever an arc is cut',
      t['TO']['gt108'] and not t['TO']['gt120'])
check('cube (theta* = 90 deg) and truncated tetrahedron (70.53 deg): the lemma does not apply (as expected)',
      not t['C']['gt90'] and not t['TT']['gt90'])

# ---- shared: the truncated octahedron and its normal fan --------------------------------------------------------------
sol = S['truncated octahedron']
H = sol['hull']
F = sol['field']
G = geom.sym_group(sol)
NRM = H['normals']
ARCS = [(NRM[f1], NRM[f2]) for _, _, f1, f2 in H['edges']]


def in_arc_interior(p, n1, n2):
    """p on the great circle of n1, n2 and strictly inside the short arc n1 -> n2 (exact)."""
    w = cross(n1, n2)
    if not dot(p, w).is_zero():
        return False
    return dot(cross(n1, p), w).sign() > 0 and dot(cross(p, n2), w).sign() > 0


def prim(v):
    """integer vector, primitive, as a tuple of ints (field Q)."""
    xs = [x.c[0] for x in v]
    den = 1
    for x in xs:
        den = den * x.denominator // math.gcd(den, x.denominator)
    ys = [int(x * den) for x in xs]
    g = 0
    for y in ys:
        g = math.gcd(g, abs(y))
    return tuple(y // g for y in ys)


def line_key(v):
    p = prim(v)
    for x in p:
        if x != 0:
            return p if x > 0 else tuple(-y for y in p)


Dset = {}
for a, b in itertools.combinations(NRM, 2):
    w = cross(a, b)
    if not vzero(w):
        Dset[line_key(w)] = w
say(f'truncated octahedron: {len(NRM)} face normals, {len(ARCS)} normal arcs, {len(Dset)} lines n_f x n_g: {sorted(Dset)}')

# ---- (2) stretches of the truncated octahedron: directions with no cut arc ----------------------------------------------
q = F.c
nocut = []
for key, u in Dset.items():
    cut = any(dot(n1, u).sign() * dot(n2, u).sign() < 0 for n1, n2 in ARCS)
    if not cut:
        nocut.append(key)
edge_dirs = set(line_key(vsub(sol['verts'][j], sol['verts'][i])) for i, j, _, _ in H['edges'])
say(f'stretch directions with no cut arc: {sorted(nocut)}; edge directions of the truncated octahedron: {sorted(edge_dirs)}')
check('truncated octahedron stretches: the directions with no belt parallelogram are exactly the 6 edge directions (2-fold axes); '
      'every other stretch, in every direction, fills space in no arrangement (lemma (b)); the edge directions give the '
      'elongated truncated octahedron, a parallelohedron', set(nocut) == edge_dirs)
OUT['TO_stretch_nocut'] = sorted(nocut)

# ---- (3) three caps on the truncated octahedron, every position -------------------------------------------------------
lines = list(Dset.values())
tris = []
for a, b in itertools.combinations(lines, 2):
    ab = dot(a, b)
    if ab.is_zero() or not (ab * ab * 4 - dot(a, a) * dot(b, b)).is_zero():
        continue  # not at 60 / 120 degrees
    r2 = dot(a, a) / dot(b, b)
    r = None
    num, den = r2.c[0].numerator, r2.c[0].denominator
    if math.isqrt(num) ** 2 == num and math.isqrt(den) ** 2 == den:
        r = q(Fr(math.isqrt(num), math.isqrt(den)))
    if r is None:
        continue  # |a|/|b| irrational: then a/|a| -+ b/|b| is not a rational line, so not in the set (all lines are rational)
    bb = vscale_b = tuple(x * r for x in b)          # same length as a
    if ab.sign() < 0:
        bb = tuple(-x for x in bb)                    # a, bb at 60 degrees
    c = vsub(bb, a)                                   # third side direction of the triangle 0, a, bb
    if line_key(c) not in Dset:
        continue
    for s in (1, -1):
        K = [tuple(q(0) for _ in range(3)), tuple(x * s for x in a), tuple(x * s for x in bb)]
        cen = tuple(sum((p[i] for p in K), q(0)) / 3 for i in range(3))
        tris.append([vsub(p, cen) for p in K])
say(f'equilateral triangles with all three edge directions among the lines n_f x n_g: {len(tris)} (both orientations)')


def tri_cut(K):
    """does the normal fan of the flat triangle K cut a normal arc of P?"""
    m = cross(vsub(K[1], K[0]), vsub(K[2], K[0]))
    for n1, n2 in ARCS:
        if in_arc_interior(m, n1, n2) or in_arc_interior(vneg(m), n1, n2):
            return True
    for i in range(3):
        k = vsub(K[(i + 1) % 3], K[i])
        o = vsub(vsub(K[i], K[(i + 2) % 3]), tuple(x * (dot(vsub(K[i], K[(i + 2) % 3]), k) / dot(k, k)) for x in k))  # outward in-plane normal of side k
        for n1, n2 in ARCS:
            d = cross(n1, n2)           # edge direction of P (normal of the arc's circle)
            w = cross(d, k)
            if vzero(w):
                continue                # same circle: overlap, a cut only through +-m (tested above)
            for p in (w, vneg(w)):
                if in_arc_interior(p, n1, n2) and dot(p, o).sign() >= 0:
                    return True
    return False


surv = [K for K in tris if not tri_cut(K)]
# classes of the surviving positions under Sym(P) (K up to translation)
reps = []
for K in surv:
    keys = set(vkey(p) for p in K)
    if not any(set(vkey(matvec(g, p)) for p in Kr) == keys for Kr in reps for g in G):
        reps.append(K)
say(f'positions with no cut arc: {len(surv)} triangles, {len(reps)} class(es) under the symmetry group')
sol['G'] = G
sol['_lines'] = C.group_parts(G, F)[0]
res3 = []
for K in reps:
    r = C.cap('truncated octahedron', sol, dict(kind='triangle', k=1, K=K, how='no cut arc'))
    ang = [mp.mpf(d['theta']) for d in r['dihedrals']]
    comp, _ = angle_test(ang)
    passes = all(x is not None for x in comp)
    res3.append(dict(K=[[repr(x) for x in p] for p in K], V=r['V'], E=r['E'], F=r['F'], faces=r['faces_by_type'], symmetry=r['symmetry'],
                     position=r['position'], dihedrals_deg=[round(d['deg'], 4) for d in r['dihedrals']], edge_angle_test_pass=passes))
    say(f'  survivor: {r["symmetry"]} V={r["V"]} E={r["E"]} F={r["F"]} {r["faces_by_type"]} edges {r["edges_by_kind"]} '
        f'angles {[round(d["deg"], 2) for d in r["dihedrals"]]} edge-angle test pass: {passes}; position {r["position"]}')
caps_rows = json.load(open(os.path.join(R, 'caps.json')))
row75 = [x for x in caps_rows if x['abbr'] == 'TO' and x['caps'] == 3 and x['V'] == 24 and x['F'] == 14]
check('truncated octahedron with three caps, EVERY position: the only class with no cut arc is the symmetric C3v position with '
      'the triangle sides along edges of P (24 corners, 14 faces; the lead of the caps step); all other positions fill space in no arrangement',
      len(reps) == 1 and res3[0]['V'] == 24 and res3[0]['F'] == 14 and len(row75) == 1 and res3[0]['symmetry'] == row75[0]['symmetry'])
OUT['TO_three_caps_nocut'] = res3

# ---- (4) numerical cross-check against the stored solids -----------------------------------------------------------------
TH = {'TO': 109.4712206, 'TCO': 125.2643897, 'TID': 142.6226318}
bad = []
n = 0
for x in json.load(open(os.path.join(R, 'stretches.json'))):
    ab = x.get('abbr') or S[x['solid']]['abbr']
    if ab in TH:
        for d in x.get('dihedrals', []):
            n += 1
            if d['deg'] < TH[ab] - 1e-6:
                bad.append((x['solid'], d['deg']))
for x in caps_rows:
    if x['abbr'] in TH:
        degs = [d['deg'] for d in x['dihedrals']]
        n += len(degs)
        bad += [(x['label'] if 'label' in x else x['solid'], g) for g in degs if g < TH[x['abbr']] - 1e-6]
        if x['abbr'] == 'TO' and x['caps'] == 3:
            cut = max(degs) > 2 * 180 - 2 * TH['TO'] + 1e-6
            if not cut and not (x['V'] == 24 and x['F'] == 14):
                bad.append(('TO three caps without an angle above 141.06 but not the survivor', x['position']))
for x in json.load(open(os.path.join(R, 'stretch_cells.json'))):
    if x['abbr'] in TH:
        cl = x['cells_list'] if isinstance(x['cells_list'], list) else eval(x['cells_list'])
        for c in cl:
            degs = (c.get('edge_angle') or {}).get('angles_deg_at_sample', [])
            n += len(degs)
            bad += [(x['abbr'], 'cell', g) for g in degs if g < TH[x['abbr']] - 1e-4]
            if x['abbr'] == 'TO' and degs and c['belt'] > 0 and max(degs) <= 2 * 180 - 2 * TH['TO']:
                bad.append(('TO cell with a belt but no angle above 141.06', c['sample_exact']))
check(f'numerical cross-check: {n} stored dihedral angles of stretches, caps and sphere cells of TO, TCO, TID are all >= theta*, and every '
      f'stored TO solid with a cut arc has an angle > 141.06 deg ({len(bad)} exceptions)', not bad)
json.dump(OUT, open(os.path.join(R, 'angle_lemma.json'), 'w'), indent=1)
say(f'{sum(o for _, o in CH)}/{len(CH)} checks')
say('FINAL ok' if all(o for _, o in CH) else 'FINAL FAIL')
