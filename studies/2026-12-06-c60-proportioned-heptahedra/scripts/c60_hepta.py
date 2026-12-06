# The C60-proportioned pentakis dodecahedron and its 60 #126 heptahedra (6 Dec 2026). With Claude (Anthropic).
# DICTO 6 Dec (studies/2026-12-06-atomic-correlation, last section): build from the pentakis dodecahedron with its pyramid apex at the
# distance a from the centre where the 60 heptahedra, one per face, as atoms (at the centres of their hexagon faces) give the real C60
# bond ratio 6-5 / 6-6 = 1.45 / 1.39. That study found a / inradius = 1.324781 by bisection in double. Here:
#  1. the same formula, bisection to 1e-12 (exact comparisons in Q(sqrt 5) at rational t), and the closed form t = (3 - phi) 139/145;
#  2. the solid at that t, exact in Q(sqrt 5); convexity (exact); the 60 tetrahedra (O, A, a, b) and the #126 cut;
#  3. kinds (exact), every self-isometry of the piece (complete search over corner permutations, exact) and so its chirality;
#  4. volumes (exact); orbits, contacts and classes; the C60 atoms and bonds carried by the contacts; the #126 tiling control.
# Writes data/c60_heptahedra.json; ends FINAL ok only if every check passes.
import sys, json, itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from c60_common import (Q5, PHI, S5, RATIO, T_C60, vsub, vadd, vdot, vcross, vscale, d2, det3, vf, dodecahedron_exact, face_centre,
                        pentakis_exact, tets_exact, cut_exact, tets_pk, cut)
OK = []
def check(msg, ok):
    OK.append(bool(ok)); print(('ok   ' if ok else 'FAIL ') + msg, flush=True)

V, F = dodecahedron_exact()
C = [face_centre(V, f) for f in F]
r2 = vdot(C[0], C[0])                                  # inradius^2 (edge 1)
check(f'dodecahedron, edge 1: 20 corners, 12 faces, inradius^2 = {r2} (= (25 + 11 sqrt5)/40: {r2 == (25 + 11 * S5) / 40})', r2 == (25 + 11 * S5) / 40)
# neighbouring faces f, g and their common edge (a, b)
g = next(j for j in range(1, 12) if len(set(F[0]) & set(F[j])) == 2)

def atoms_and_bonds(t):
    """Atoms at the hexagon-face centres of the 60 heptahedra (= the centroid of the outer triangle (A, a, b)); returns the squared 6-5
    bond (two pieces of one face, sharing the corner b) and the squared 6-6 bond (pieces of faces 0 and g across their common edge)."""
    W, _, tris = pentakis_exact(t)
    cen = [vscale(Q5(Fr(1, 3)), tuple(sum((W[i][x] for i in r['idx']), Q5()) for x in range(3))) for r in tris]
    b65 = d2(cen[0], cen[1])                           # face 0, edges k = 0 and 1 (they share corner F[0][1])
    e = set(F[0]) & set(F[g])
    i0 = next(n for n, r in enumerate(tris) if r['face'] == 0 and set(r['idx'][1:]) == e)
    i1 = next(n for n, r in enumerate(tris) if r['face'] == g and set(r['idx'][1:]) == e)
    return b65, d2(cen[i0], cen[i1]), cen, tris, W

# ---- 1. the apex: bisection with the formula, exact comparisons; then the closed form
def ratio2(t): b65, b66, *_ = atoms_and_bonds(t); return b65 / b66
target2 = Q5(RATIO * RATIO)
lo, hi = Fr(1), Fr(3, 2)                               # ratio2 falls with t (checked at the ends)
check('ratio 6-5/6-6 above the C60 value at t = 1 and below it at t = 3/2', ratio2(Q5(lo)) > target2 and ratio2(Q5(hi)) < target2)
steps = 0
while hi - lo > Fr(1, 10 ** 13):
    m = (lo + hi) / 2
    if ratio2(Q5(m)) > target2: lo = m
    else: hi = m
    steps += 1
t_bis = (lo + hi) / 2
print(f'  bisection ({steps} steps, exact comparisons): t = a / inradius in [{float(lo):.15f}, {float(hi):.15f}]')
b65_1, b66_1, *_ = atoms_and_bonds(Q5(1))
check(f'at t = 1 (the dodecahedron): squared 6-5 bond {b65_1}, squared 6-6 bond {b66_1}, ratio^2 = (3 - phi)^2 exactly', b65_1 / b66_1 == (3 - PHI) * (3 - PHI))
# the 6-5 bond is (v_i - v_i+2)/3 (the apex cancels), the 6-6 bond is (P_f - P_g)/3 = t (c_f - c_g)/3: check at three other t
check('the 6-5 bond does not depend on t and the 6-6 bond is t times its value at t = 1 (exact, at t = 6/5, 4/3, 7/5)',
      all(atoms_and_bonds(Q5(t))[0] == b65_1 and atoms_and_bonds(Q5(t))[1] == Q5(t * t) * b66_1 for t in (Fr(6, 5), Fr(4, 3), Fr(7, 5))))
T = T_C60
b65, b66, cen, tris, W = atoms_and_bonds(T)
check(f'closed form t = (3 - phi) * 139/145 = {T} = {float(T):.15f}: ratio^2 = (145/139)^2 exactly', b65 / b66 == target2)
check(f'closed form inside the bisection interval (|t - t_bis| = {abs(float(T) - float(t_bis)):.1e} < 1e-12)', Q5(lo) < T < Q5(hi) and abs(float(T) - float(t_bis)) < 1e-12)
check('equal bonds (ratio 1) exactly at t = 3 - phi', atoms_and_bonds(3 - PHI)[0] == atoms_and_bonds(3 - PHI)[1])
# ---- 2. the solid: convexity (exact): the neighbouring apex P_g lies below the plane (P_f, a, b), for t = T; coplanar at t = 3 - phi
def fold(t):
    Wt, _, _ = pentakis_exact(t); a, b = sorted(set(F[0]) & set(F[g])); Pf, Pg = Wt[20], Wt[20 + g]
    n = vcross(vsub(Wt[a], Pf), vsub(Wt[b], Pf)); s = vdot(n, Pf).sign()
    return vdot(n, vsub(Pg, Pf)) * Q5(s)
check('convex at t (the neighbouring apex strictly inside the plane of each triangle; exact sign; all 60 triangles by symmetry, checked for '
      'every triangle and every apex in double below)', fold(T).sign() < 0)
check('at t = 3 - phi (equal bonds) neighbouring triangles are coplanar: the rhombic triacontahedron (exact)', fold(3 - PHI) == 0)
Wf = np.array([vf(w) for w in W]); hull = ConvexHull(Wf)
check(f'convex hull in double: 32 corners, {len(hull.simplices)} triangles (60)', len(hull.vertices) == 32 and len(hull.simplices) == 60)
L2 = {d2(W[i], W[j]) for r in tris for i, j in [(r['idx'][0], r['idx'][1]), (r['idx'][1], r['idx'][2]), (r['idx'][2], r['idx'][0])]}
lat2 = d2(W[20], W[F[0][0]])
check(f'two edge lengths: dodecahedron edges 1 and apex edges {float(lat2) ** .5:.12f} (squared {lat2})', L2 == {Q5(1), lat2})
apex = float(T) * float(r2) ** .5
print(f'  apex distance a = {apex:.15f} at dodecahedron edge 1 (inradius {float(r2) ** .5:.15f}; dodecahedron circumradius {float(d2(V[0], (Q5(), Q5(), Q5()))) ** .5:.15f})')
# ---- 3. the pieces: kinds, self-isometries, chirality
TT = tets_exact(T)
qk = lambda q: (q.a, q.b)
inv = lambda Tt: tuple(sorted((qk(d2(Tt[0], Tt[i])), tuple(sorted(qk(d2(Tt[i], Tt[j])) for j in (1, 2, 3) if j != i))) for i in (1, 2, 3)))
check('60 tetrahedra, one kind (squared lengths, centre fixed, outer corners in any order, exact)', len(TT) == 60 and len({inv(t['T']) for t in TT}) == 1)
O, A, a, b = TT[0]['T']
check('|Oa| = |Ob| and |Aa| = |Ab| (exact)', d2(O, a) == d2(O, b) and d2(A, a) == d2(A, b))
def self_isometries(P):
    """All permutations of the corners keeping every squared distance (complete backtracking search), with the orientation of each."""
    n = len(P); D = [[d2(P[i], P[j]) for j in range(n)] for i in range(n)]; out = []
    def rec(m):
        if len(m) == n:
            # orientation from three independent edge vectors at corner 0
            idx = next(c for c in itertools.combinations(range(1, n), 3) if det3(*[vsub(P[k], P[0]) for k in c]) != 0)
            s1 = det3(*[vsub(P[k], P[0]) for k in idx]).sign(); s2 = det3(*[vsub(P[m[k]], P[m[0]]) for k in idx]).sign()
            out.append('proper' if s1 == s2 else 'improper'); return
        i = len(m)
        for j in range(n):
            if j not in m and all(D[i][k] == D[j][m[k]] for k in range(i)): rec(m + [j])
    rec([]); return out
H = cut_exact(TT[0]['T'])
symH, symT = self_isometries(H), self_isometries(TT[0]['T'])
check(f'self-isometries of the heptahedron: {symH}; of its tetrahedron: {symT}: one improper (the mirror through O, A and the midpoint of ab), achiral',
      sorted(symH) == ['improper', 'proper'] and sorted(symT) == ['improper', 'proper'])
mid = vscale(Q5(Fr(1, 2)), vadd(a, b)); nrm = vcross(A, mid)        # normal of the plane (O, A, mid ab)
refl = lambda p: vsub(p, vscale(Q5(2) * vdot(p, nrm) / vdot(nrm, nrm), nrm))
key = lambda P: sorted(tuple((x.a, x.b) for x in p) for p in P)
check('the reflection in the plane (O, A, midpoint of ab) maps the piece onto itself (exact); this plane is a mirror of the dodecahedron '
      '(it holds the five-fold axis through A and the two-fold axis through mid ab), so the piece is achiral for every apex height',
      key([refl(p) for p in H]) == key(H) and key([refl(p) for p in V]) == key(V))
# ---- volumes
vol = [det3(t['T'][1], t['T'][2], t['T'][3]) / 6 for t in TT]; vol = [v if v.sign() > 0 else -v for v in vol]
check('all 60 tetrahedra have one volume (exact)', all(v == vol[0] for v in vol))
VS = vol[0] * 60
check(f'60 tetrahedra sum to the solid\'s volume (exact {float(VS):.12f} vs convex hull in double {hull.volume:.12f})', abs(float(VS) - hull.volume) < 1e-10)
Hf = cut(tets_pk()[0])
check(f'heptahedron volume 8/9 of the tetrahedron ({ConvexHull(Hf).volume:.12f} vs {8 / 9 * float(vol[0]):.12f})', abs(ConvexHull(Hf).volume - 8 / 9 * float(vol[0])) < 1e-12)
# ---- 4. double: faces of each piece, rotations, orbits, contacts
Tf = tets_pk(); H7 = [cut(Tt) for Tt in Tf]
check('double tetrahedra agree with the exact ones', all(np.allclose(Tf[i], np.array([vf(v) for v in TT[i]['T']])) for i in range(60)))
def faces_list(P):
    h = ConvexHull(P); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    return [sorted(v) for v in pl.values()]
check('every piece: 7 faces, 3 triangles, 3 pentagons, 1 hexagon', all(sorted(len(f) for f in faces_list(P)) == [3, 3, 3, 5, 5, 5, 6] for P in H7))
# the 120 symmetries of the dodecahedron: corner permutations keeping distances that are linear maps (found from the corners, double)
Vd = np.array([vf(v) for v in V]); G = []
base3 = [0, 1, 2]
basis = Vd[[F[0][0], F[0][1], F[0][2]]]
for i, j, k in itertools.permutations(range(20), 3):
    M = np.linalg.solve(basis, Vd[[i, j, k]]).T
    if np.allclose(M @ M.T, np.eye(3), atol=1e-9) and all(np.min(np.linalg.norm(Vd - M @ v, axis=1)) < 1e-9 for v in Vd):
        if not any(np.allclose(M, X) for X in G): G.append(M)
Grot = [M for M in G if np.linalg.det(M) > 0]
check(f'symmetries of the dodecahedron: {len(G)}, rotations {len(Grot)}', len(G) == 120 and len(Grot) == 60)
pk = lambda P: tuple(sorted(tuple(np.round(p, 6) + 0.0) for p in P))
at = {pk(P): i for i, P in enumerate(H7)}
check('the solid\'s symmetries are those of the dodecahedron (each carries the 32 corners onto themselves)',
      all(np.min(np.linalg.norm(Wf - M @ w, axis=1)) < 1e-9 for M in G for w in Wf))
orbR = {at[pk([M @ p for p in H7[0]])] for M in Grot}
check(f'the 60 pieces form one orbit under the 60 rotations ({len(orbR)}): one place, each piece fixed only by the identity rotation', len(orbR) == 60)
fk = lambda P, f: tuple(sorted(tuple(np.round(P[i], 6) + 0.0) for i in f))
seenF = {}; contacts = []
for i, P in enumerate(H7):
    for f in faces_list(P):
        k = fk(P, f)
        if k in seenF: contacts.append((seenF[k], (i, k, P[f])))
        else: seenF[k] = (i, k, P[f])
where = lambda c: 'spoke' if TT[c[0][0]]['face'] == TT[c[1][0]]['face'] else 'edge'
types = {}
for c in contacts: types[where(c)] = types.get(where(c), 0) + 1
check(f'90 face contacts, all pentagon on pentagon: {types} (60 round the faces, 30 across the dodecahedron edges)',
      len(contacts) == 90 and all(len(c[0][1]) == 5 for c in contacts) and types == {'spoke': 60, 'edge': 30})
def classes(Gr):
    cidx = {tuple(sorted((c[0][1], c[1][1]))): n for n, c in enumerate(contacts)}; par = list(range(len(contacts)))
    def find(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for n, c in enumerate(contacts):
        for M in Gr:
            img = tuple(sorted(tuple(sorted(tuple(np.round(M @ p, 6) + 0.0) for p in c[s][2])) for s in (0, 1)))
            par[find(cidx[img])] = find(n)
    roots = {}
    for n in range(len(contacts)): roots.setdefault(find(n), []).append(n)
    return sorted((where(contacts[v[0]]), len(v)) for v in roots.values())
clsR, clsG = classes(Grot), classes(G)
check(f'contact classes up to the rotations: {clsR}; up to all 120 symmetries: {clsG}', clsR == [('edge', 30), ('spoke', 60)] and clsG == clsR)
# the C60 cage the pieces carry: one atom per piece, one bond per contact
cenf = np.array([vf(c) for c in cen])
bl = {w: sorted({round(float(np.linalg.norm(cenf[c[0][0]] - cenf[c[1][0]])), 12) for c in contacts if where(c) == w}) for w in ('spoke', 'edge')}
check(f'one bond per contact: spoke contacts = the 60 6-5 bonds (length {bl["spoke"]}), edge contacts = the 30 6-6 bonds (length {bl["edge"]}); '
      f'ratio {bl["spoke"][0] / bl["edge"][0]:.12f} = 145/139 = {145 / 139:.12f}',
      len(bl['spoke']) == 1 and len(bl['edge']) == 1 and abs(bl['spoke'][0] / bl['edge'][0] - 145 / 139) < 1e-12
      and abs(bl['spoke'][0] ** 2 - float(b65)) < 1e-12 and abs(bl['edge'][0] ** 2 - float(b66)) < 1e-12)
cage = {}
for c in contacts: cage.setdefault(c[0][0], set()).add(c[1][0]); cage.setdefault(c[1][0], set()).add(c[0][0])
nE = len(contacts); nV = 60
# five-rings: the five pieces of each dodecahedron face joined in a cycle by spoke (6-5) contacts
spk = {}
for c in contacts:
    if where(c) == 'spoke': spk.setdefault(c[0][0], set()).add(c[1][0]); spk.setdefault(c[1][0], set()).add(c[0][0])
rings = all(len(spk[i]) == 2 and all(TT[j]['face'] == TT[i]['face'] for j in spk[i]) for i in range(60))
nF = nE - nV + 2
check(f'the cage: every atom has 3 bonds (two 6-5, one 6-6); the 6-5 bonds close into 12 five-rings (one per dodecahedron face); Euler gives '
      f'{nF} faces = 12 pentagons + {nF - 12} others (C60: 20 hexagons)', all(len(v) == 3 for v in cage.values()) and len(cage) == 60 and rings and nF - 12 == 20)
# the pentagon pieces' contact faces: is the edge face (O, a, b) symmetric, are spoke and edge faces congruent?
print(f'  the edge face (O, a, b) is a mirror-symmetric pentagon (|Oa| = |Ob|); spoke face (O, A, a) has |OA|^2 = {float(d2(O, A)):.12f}, '
      f'|Oa|^2 = {float(d2(O, a)):.12f} (not equal: {d2(O, A) != d2(O, a)}), so spoke and edge faces are not congruent')
check('spoke and edge contact faces are not congruent (|OA| differs from |Oa| and |Ob|, exact)', d2(O, A) != d2(O, a))
# ---- #126 Corollary 2, numeric control (as pdh_hepta.py)
rng = np.random.default_rng(1)
def tiling_control(Tt, r):
    av = np.array([(2 / 3) * (Tt[i] - Tt[0]) for i in (1, 2, 3)]); c = Tt[0] + av.sum(0) / 2
    P = cut(Tt, r); Qp = 2 * c - P; EP = ConvexHull(P).equations; EQ = ConvexHull(Qp).equations
    lo_, hi_ = P.min(0), P.max(0); X = lo_ + (hi_ - lo_) * rng.random((4000, 3))
    count = np.zeros(len(X), int); margin = np.full(len(X), np.inf)
    for i, j, k in itertools.product(range(-6, 7), repeat=3):
        s = i * av[0] + j * av[1] + k * av[2]
        for Eq in (EP, EQ):
            val = (X - s) @ Eq[:, :3].T + Eq[:, 3]; mm = val.max(1)
            count += mm < 0; margin = np.minimum(margin, np.abs(mm))
    keep = margin > 1e-9
    return int((count[keep] == 1).sum()), int(keep.sum()), int((count[keep] == 0).sum())
one, n, _ = tiling_control(Tf[0], 1 / 3); _, _, gaps = tiling_control(Tf[0], 2 / 5)
check(f'#126 tiling control: {one}/{n} random points in exactly one tile; negative control (cut 2/5): {gaps} points in no tile', one == n and gaps > 0)
json.dump({'note': 'C60-proportioned pentakis dodecahedron (dodecahedron edge 1, corners (+-1,+-1,+-1), (0,+-1/phi,+-phi) cyclic, scaled by phi/2), '
                   'apex P = t * face centre, t = (3 - phi) 139/145; cut into 60 #126 heptahedra (study 2026-12-06-c60-proportioned-heptahedra). '
                   'Exact values in Q(sqrt 5); here doubles.',
           't': float(T), 't_exact': repr(T), 't_bisection_interval': [float(lo), float(hi)], 'apex_distance': apex, 'inradius': float(r2) ** .5,
           'apex_edge': float(lat2) ** .5, 'volume': float(VS), 'bond_65': float(b65) ** .5, 'bond_66': float(b66) ** .5,
           'corners': Wf.tolist(), 'dodecahedron_faces': F, 'tetrahedron': Tf[0].tolist(), 'heptahedron': H7[0].tolist(),
           'tetrahedron_volume': float(vol[0]), 'heptahedron_volume': 8 / 9 * float(vol[0]), 'self_isometries': symH,
           'contacts': types, 'classes_rotations': clsR, 'atoms': cenf.tolist()}, open('data/c60_heptahedra.json', 'w'), indent=1)
print('FINAL ok' if all(OK) else f'FINAL FAIL ({OK.count(False)} checks failed)')
