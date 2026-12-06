# The pentagonal hexecontahedron cut into DICTO Heptahedra (DICTO 6 Dec 2026: the first of the "Catalan heptahedra (study)", "a good test
# case", the hardest Catalan). With Claude (Anthropic).
# Construction (#126, as for the truncated icosahedron and the Penta-die): the solid cut from its centre O into the 300 tetrahedra
# (O, F, a, b), F the point where the face touches the insphere and ab one of its edges; each cut at its three outer corners by a third,
# O kept. The solid is chiral: we take the hand of the snub dodecahedron's published coordinates (pdh_common.snub_dodecahedron).
# EXACT (in K = Q(xi), pdh_common.K): the snub dodecahedron and the polar solid, faces, insphere points, the face mirror, all 60 faces
# congruent by the 60 rotations, the kinds by squared edge lengths, mirrors between kinds, every self-isometry of each piece (complete
# search over corner permutations keeping all squared distances; orientation of each), volume ratios.
# DOUBLE: each piece's 7 faces, orbits under the rotations, the 450 face contacts and their classes, and a numeric control of #126
# Corollary 2 (negative control cut 2/5). Writes data/pdh_heptahedra.json. Run from the study folder: python3 scripts/pdh_hepta.py
import json, sys, itertools, numpy as np, sympy as sp
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from pdh_common import (K, xi, S5, PHI, XI, vsub, vadd, vdot, vcross, vscale, d2, vf, icosahedral_rotations, apply, snub_dodecahedron,
                        faces_of, ph_float, tets_ph, cut)
OK = []
def check(name, cond):
    OK.append(bool(cond)); print(('ok   ' if cond else 'FAIL ') + name, flush=True)
Z = K([0]); ONE = K([1])
# ---- the field
x = sp.symbols('x'); m = x**6 + 4*x**5 + 4*x**4 - 3*x**3 - 6*x**2 + 1
fl = sp.factor_list(m)
check(f'm(x) = x^6 + 4x^5 + 4x^4 - 3x^3 - 6x^2 + 1 irreducible over Q (factor_list: {fl})', len(fl[1]) == 1 and fl[1][0][1] == 1)
check('m = (u - phi^2)(u - phi\'^2) with u = x^3 + 2x^2 (so xi is a root)', sp.expand((x**3 + 2*x**2)**2 - 3*(x**3 + 2*x**2) + 1 - m) == 0)
check('in K: (2 xi^3 + 4 xi^2 - 3)^2 = 5 and xi^3 + 2 xi^2 = phi^2 (phi = (1 + sqrt 5)/2)', S5 * S5 == 5 and xi * xi * xi + 2 * xi * xi == PHI * PHI)
check(f'xi = {XI:.11f} (real root, published value 0.94315125924)', abs(XI - 0.94315125924) < 1e-11 and abs(XI**3 + 2*XI**2 - ((1 + 5**.5)/2)**2) < 1e-14)
# ---- the 60 rotations and the snub dodecahedron
G = icosahedral_rotations()
def ortho(M): return all(sum((M[k][i] * M[k][j] for k in range(3)), Z) == (1 if i == j else 0) for i in range(3) for j in range(3))
det3 = lambda a, b, c: vdot(a, vcross(b, c))
check('60 rotations, exact: orthogonal, determinant 1', len(G) == 60 and all(ortho(M) and det3(*[tuple(M[i][j] for i in range(3)) for j in range(3)]) == 1 for M in G))
SX = snub_dodecahedron(); Sf = np.array([vf(v) for v in SX]); SF = faces_of(Sf)
R2 = vdot(SX[0], SX[0])
check('snub dodecahedron: 60 corners, all at one distance from O (exact)', len(SX) == 60 and all(vdot(v, v) == R2 for v in SX))
E = {frozenset((f[k], f[(k + 1) % len(f)])) for f in SF for k in range(len(f))}
e2 = 4 * xi * xi * (1 - xi)
check('92 faces (80 triangles, 12 pentagons), 150 edges, every edge squared = 4 xi^2 (1 - xi) exactly (edge 2 xi sqrt(1 - xi), as published)',
      len(SF) == 92 and sum(len(f) == 3 for f in SF) == 80 and len(E) == 150 and all(d2(SX[a], SX[b]) == e2 for a, b in map(tuple, E)))
check('snub faces planar (exact)', all(det3(vsub(SX[f[1]], SX[f[0]]), vsub(SX[f[2]], SX[f[0]]), vsub(SX[q], SX[f[0]])) == 0 for f in SF for q in f[3:]))
# ---- the polar solid: face planes v . X = R2 (v a snub corner, the face's insphere point); corners from the snub faces
def pole(f):
    v1, v2, v3 = (SX[i] for i in f[:3]); n = vadd(vadd(vcross(v2, v3), vcross(v3, v1)), vcross(v1, v2)); return vscale(R2 / det3(v1, v2, v3), n)
WX = [pole(f) for f in SF]
check('each pole lies on all its snub face\'s corner planes (pentagons: 5, exact)', all(vdot(SX[i], w) == R2 for f, w in zip(SF, WX) for i in f))
W, PF, Fp = ph_float()
Wraw = np.array([vf(w) for w in WX])
short_raw = None
# match the exact corners to the double ones (same order as ph_float): ph_float scales by its short edge
srt = sorted(set(round(np.linalg.norm(Wraw[a] - Wraw[b]), 9) for a in range(92) for b in range(a)))
idx = []
for w in W:
    best = None
    for s in srt[:3]:
        d = np.linalg.norm(Wraw - w * s, axis=1); j = int(np.argmin(d))
        if d[j] < 1e-8: best = j; short_raw = s; break
    idx.append(best)
check('92 polar corners, matched one to one with the double solid (short edge 1)', None not in idx and len(set(idx)) == 92)
PX = [WX[j] for j in idx]                                   # exact corners in ph_float's order
FX = []                                                     # exact insphere points per face (the snub corner of that face)
for f in PF:
    c = [i for i in range(60) if all(vdot(SX[i], PX[k]) == R2 for k in f)]
    FX.append(SX[c[0]] if len(c) == 1 else None)
check('every face of the polar solid: 5 corners on the plane v . X = |v|^2 of exactly one snub corner v (exact)', None not in FX and len({tuple(x.c for x in v) for v in FX}) == 60)
check('so each face touches the sphere |X|^2 = |v|^2 at F = v: the insphere, touching every face (exact; OF is perpendicular to every face edge)',
      all(vdot(F, vsub(PX[f[k]], PX[f[(k + 1) % 5]])) == 0 for f, F in zip(PF, FX) for k in range(5)))
deg = [sum(i in f for f in PF) for i in range(92)]
check('12 corners of degree 5, 80 of degree 3', sorted(deg).count(5) == 12 and sorted(deg).count(3) == 80)
long2 = d2(PX[PF[0][0]], PX[PF[0][1]]); short2 = d2(PX[PF[0][1]], PX[PF[0][2]])
check('every face A B C D E (from the apex A, counter-clockwise from outside): AB = EA long, BC = CD = DE short (exact), apex of degree 5',
      all(d2(PX[f[0]], PX[f[1]]) == long2 and d2(PX[f[4]], PX[f[0]]) == long2 and all(d2(PX[f[k]], PX[f[k + 1]]) == short2 for k in (1, 2, 3)) and deg[f[0]] == 5 for f in PF))
ratio = long2 / short2
short_raw = float(short2) ** .5                             # the short edge in the raw scale (for values at short edge 1)
print(f'  long^2 / short^2 = {ratio} (in K); long / short = {float(ratio) ** .5:.12f}')
RA2 = vdot(PX[PF[0][0]], PX[PF[0][0]]); RB2 = vdot(PX[PF[0][1]], PX[PF[0][1]])
check('the 12 five-fold corners at one distance from O, the 80 others at another (exact)', all(vdot(PX[i], PX[i]) == (RA2 if deg[i] == 5 else RB2) for i in range(92)))
# the face's mirror: the plane through O, the apex A and the midpoint of CD
mid = lambda a, b: tuple((p + q) / 2 for p, q in zip(a, b))
def refl(n):
    nn = vdot(n, n); return lambda v: tuple(v[c] - 2 * vdot(v, n) / nn * n[c] for c in range(3))
mir_ok = True; onmirror = True
for f, F in zip(PF, FX):
    A, B, C, D, Ee = (PX[i] for i in f); n = vcross(A, mid(C, D)); s = refl(n)
    mir_ok &= all(a == b for a, b in zip(s(B), Ee)) and all(a == b for a, b in zip(s(C), D)) and all(a == b for a, b in zip(s(A), A))
    onmirror &= all(c.iszero() for c in vcross(vsub(F, A), vsub(mid(C, D), A))) and vdot(F, n) == 0
check('every face has a mirror line, through the apex A and the midpoint of CD: the reflection in the plane (O, A, mid CD) swaps B, E and C, D (exact)', mir_ok)
check('the insphere point F of every face lies on its mirror line (A, F, mid CD collinear; exact)', onmirror)
off = max(np.linalg.norm(Fp[i] - W[f].mean(0)) for i, f in enumerate(PF))
print(f'  (the insphere point is not the corner mean: they differ by {off:.6f} at short edge 1)')
# all faces congruent by the rotations; one corner of each face on a three-fold axis
key = lambda v: tuple(x.c for x in v); PK = {key(v): i for i, v in enumerate(PX)}
cong = all(any(all(PK.get(key(apply(g, PX[k]))) == f2[j] for j, k in enumerate(PF[0])) for g in G) for f2 in PF)
check('the 60 rotations carry face 0 onto every face, apex onto apex, corner by corner (exact): one face up to rotation', cong)
fixed = [sum(1 for g in G if key(apply(g, PX[i])) == key(PX[i])) for i in range(92)]
three = [i for i in range(92) if fixed[i] == 3]
pos3 = {f.index(next(i for i in f if i in three)) for f in PF if any(i in three for i in f)}
check(f'20 corners on three-fold axes; every face has exactly one, always at position {"ABCDE"[min(pos3)]} (the hand of this solid)',
      len(three) == 20 and all(sum(i in three for i in f) == 1 for f in PF) and len(pos3) == 1)
HAND = "ABCDE"[min(pos3)]
# ---- the 300 tetrahedra and their kinds
LAB = ['L', 'S1', 'S2', 'S3', "L'"]                      # on AB, BC, CD, DE, EA (long, short, short, short, long)
TT = []
for fi, f in enumerate(PF):
    for k in range(5): TT.append(dict(lab=LAB[k], face=fi, T=(tuple(Z for _ in range(3)), FX[fi], PX[f[k]], PX[f[(k + 1) % 5]])))
inv = lambda T: tuple(d2(T[i], T[j]) for i, j in ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)))
kinds = {}
for t in TT:
    I = inv(t['T']); hit = None
    for k, J in kinds.items():
        if all(a == b for a, b in zip(I, J)) or all(a == b for a, b in zip(I, (J[0], J[2], J[1], J[4], J[3], J[5]))): hit = k; break
    if hit is None: hit = len(kinds); kinds[hit] = I
    t['kind'] = hit
by = {}
for t in TT: by.setdefault(t['kind'], set()).add(t['lab'])
check(f'exactly 2 kinds of tetrahedron up to congruence with mirrors (O fixed, outer corners in any order): S on the three short edges '
      f'(S1, S2, S3: one kind, B, C, D, E all at one distance from O and from F), L on the two long edges (L, L\') ({by})',
      len(kinds) == 2 and sorted(sorted(v) for v in by.values()) == [["L", "L'"], ['S1', 'S2', 'S3']])
KN = {k: ('S' if 'S1' in v else 'L') for k, v in by.items()}
for k, I in kinds.items(): print(f'  kind {KN[k]}: squared OF, Oa, Ob, Fa, Fb, ab as floats = {[round(float(v), 9) for v in I]}')
# ---- heptahedra (exact corners): mirrors between and within kinds; every self-isometry
def cutx(T): return [T[0]] + [tuple(Fr(2, 3) * T[i][c] + Fr(1, 3) * T[j][c] for c in range(3)) for i in (1, 2, 3) for j in range(4) if j != i]
def same_set(Aa, Bb): return len(Aa) == len(Bb) and {key(a) for a in Aa} == {key(b) for b in Bb}
fm = True
for fi, f in enumerate(PF):
    A, _, C, D, _ = (PX[i] for i in f); s = refl(vcross(A, mid(C, D)))
    H = {t['lab']: cutx(t['T']) for t in TT if t['face'] == fi}
    fm &= same_set([s(v) for v in H['S2']], H['S2']) and same_set([s(v) for v in H['S1']], H['S3']) and same_set([s(v) for v in H['L']], H["L'"])
check('in every face the face mirror maps S2 onto itself, S1 onto S3, L onto L\' (exact, all ten corners)', fm)
def self_isometries(P):
    """All permutations of the corners keeping every squared distance (exact), each with the orientation of the isometry it gives."""
    n = len(P); D = [[d2(P[i], P[j]).c for j in range(n)] for i in range(n)]; out = []
    def go(perm):
        i = len(perm)
        if i == n: out.append(list(perm)); return
        for j in range(n):
            if j in perm or D[j][j] != D[i][i]: continue
            if all(D[perm[k]][j] == D[k][i] for k in range(i)): go(perm + [j])
    go([])
    base = next(c for c in itertools.combinations(range(n), 4) if not det3(*[vsub(P[c[q]], P[c[0]]) for q in (1, 2, 3)]).iszero())
    sg = lambda c: np.sign(float(det3(*[vsub(P[c[q]], P[c[0]]) for q in (1, 2, 3)])))
    return [(p, 'proper' if sg([p[c] for c in base]) == sg(base) else 'improper') for p in out]
chir = {}
for lab in ('S1', 'S2', 'S3', 'L', "L'"):
    t = next(t for t in TT if t['lab'] == lab and t['face'] == 0)
    iso = self_isometries(cutx(t['T'])); isoT = self_isometries(list(t['T']))
    chir[lab] = dict(heptahedron=[o for _, o in iso], tetrahedron=[o for _, o in isoT])
    print(f'  {lab}: self-isometries of the heptahedron {chir[lab]["heptahedron"]}, of the tetrahedron {chir[lab]["tetrahedron"]}')
check('S (in each of its places S1, S2, S3): the identity and one improper isometry (the mirror through O, F and the midpoint of ab): achiral',
      all(sorted(chir[l]['heptahedron']) == ['improper', 'proper'] for l in ('S1', 'S2', 'S3')))
check('L and L\': only the identity (no improper isometry, complete search over corner permutations): chiral; L\' is the mirror image of L '
      '(the face mirror), so L and L\' are not directly congruent', chir['L']['heptahedron'] == ['proper'] and chir["L'"]['heptahedron'] == ['proper'])
check('the kinds are pairwise not congruent (squared-distance multisets of the ten corners differ)',
      len({tuple(sorted(d2(P[i], P[j]).c for i in range(10) for j in range(i))) for P in [cutx(next(t for t in TT if t['lab'] == l)['T']) for l in ('S1', 'L')]}) == 2)
# ---- volumes (exact, raw scale) and their ratios to the solid
vol = {}
for t in TT:
    _, F, a, b = t['T']; v = det3(F, a, b) / 6; vol.setdefault(t['lab'], []).append(v if float(v) > 0 else -v)
check('all tetrahedra of a place have one volume, S1 = S2 = S3 and L = L\' (exact)', all(all(x == s[0] for x in s) for s in vol.values())
      and vol['S1'][0] == vol['S2'][0] == vol['S3'][0] and vol['L'][0] == vol["L'"][0])
VS, VL = vol['S1'][0], vol['L'][0]
VPH = sum((vol[l][0] * 60 for l in vol), Z)
hull = ConvexHull(Wraw).volume
check(f'300 tetrahedra sum to the solid\'s volume (exact sum vs the convex hull in double: {float(VPH):.9f} vs {hull:.9f})', abs(float(VPH) - hull) < 1e-9 * hull)
vs = {l: float(vol[l + '1' if l == 'S' else l][0]) / short_raw ** 3 for l in ('S', 'L')}; VPH1 = float(VPH) / short_raw ** 3
print(f'  exact ratios: 180 V_S / V_solid and 120 V_L / V_solid = {float(180 * VS / VPH):.12f}, {float(120 * VL / VPH):.12f} (in K: V_L / V_S = {VL / VS})')
print(f'  at short edge 1: solid volume {VPH1:.10f}; tetrahedra S {vs["S"]:.10f}, L {vs["L"]:.10f}; heptahedra 8/9 of these: '
      f'S {8 * vs["S"] / 9:.10f}, L {8 * vs["L"] / 9:.10f}; inradius {float(R2) ** .5 / short_raw:.10f}')
# ---- double: faces of each piece, the rotations, orbits, contacts
TP = tets_ph()
check('double tetrahedra (pdh_common.tets_ph) agree with the exact ones', all(np.allclose(T, np.array([vf(v) for v in t['T']]) / short_raw) and l == t['lab'] for (l, _, T), t in zip(TP, TT)))
Tf = [T for _, _, T in TP]; H7 = [cut(T) for T in Tf]
def faces_list(P):
    h = ConvexHull(P); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    return [sorted(v) for v in pl.values()]
check('every piece: 7 faces, 3 triangles, 3 pentagons, 1 hexagon', all(sorted(len(f) for f in faces_list(P)) == [3, 3, 3, 5, 5, 5, 6] for P in H7))
Gf = [np.array([[float(M[i][j]) for j in range(3)] for i in range(3)]) for M in G]
pk = lambda P: tuple(sorted(tuple(np.round(p, 6) + 0.0) for p in P))
at = {pk(P): i for i, P in enumerate(H7)}
seen = set(); orb = []
for i in range(300):
    if i in seen: continue
    o = {at[pk([g @ p for p in H7[i]])] for g in Gf}; seen |= o; orb.append(sorted(o))
check(f'orbits of the 300 pieces under the 60 rotations: {sorted(len(o) for o in orb)}, one per place S1, S2, S3, L, L\'',
      sorted(len(o) for o in orb) == [60] * 5 and all(len({TT[i]['lab'] for i in o}) == 1 for o in orb))
fk = lambda P, f: tuple(sorted(tuple(np.round(P[i], 6) + 0.0) for i in f))
seenF = {}; contacts = []
for i, P in enumerate(H7):
    for f in faces_list(P):
        k = fk(P, f)
        if k in seenF: contacts.append((seenF[k], (i, k, P[f])))
        else: seenF[k] = (i, k, P[f])
def where(c): return 'spoke' if TT[c[0][0]]['face'] == TT[c[1][0]]['face'] else 'edge'
def ctype(c): return '-'.join(sorted([TT[c[0][0]]['lab'], TT[c[1][0]]['lab']])) + ' ' + where(c)
types = {}
for c in contacts: types[ctype(c)] = types.get(ctype(c), 0) + 1
check(f'450 face contacts, all pentagon on pentagon (300 spoke, 150 edge): {types}',
      len(contacts) == 450 and all(len(c[0][1]) == 5 for c in contacts) and sum(v for k, v in types.items() if k.endswith('spoke')) == 300)
cidx = {tuple(sorted((c[0][1], c[1][1]))): n for n, c in enumerate(contacts)}
par = list(range(len(contacts)))
def find(i):
    while par[i] != i: par[i] = par[par[i]]; i = par[i]
    return i
for n, c in enumerate(contacts):
    for g in Gf:
        img = tuple(sorted(tuple(sorted(tuple(np.round(g @ p, 6) + 0.0) for p in c[s][2])) for s in (0, 1)))
        par[find(cidx[img])] = find(n)
roots = {}
for n in range(len(contacts)): roots.setdefault(find(n), []).append(n)
cls = sorted((ctype(contacts[v[0]]), len(v)) for v in roots.values())
check(f'contact classes up to the rotations (the solid has no other symmetry): {cls}', len(cls) == len(types))
# which contact faces are mirror-symmetric pentagons (|Oa| = |Ob| on the edge face)
symf = {}
for t in TT[:5]:
    _, F, a, b = t['T']; symf[t['lab']] = dict(spoke_Fa=False, edge_ab=vdot(a, a) == vdot(b, b), spoke_bF=False)
print(f'  mirror-symmetric contact pentagons (edge face with |Oa| = |Ob|, exact): {[l for l, v in symf.items() if v["edge_ab"]]}')
# ---- #126 Corollary 2, numeric control
rng = np.random.default_rng(1)
def tiling_control(T, r):
    a = np.array([(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]); c = T[0] + a.sum(0) / 2
    P = cut(T, r); Qp = 2 * c - P; EP = ConvexHull(P).equations; EQ = ConvexHull(Qp).equations
    lo, hi = P.min(0), P.max(0); X = lo + (hi - lo) * rng.random((4000, 3))
    count = np.zeros(len(X), int); margin = np.full(len(X), np.inf)
    for i, j, k in itertools.product(range(-6, 7), repeat=3):      # 2 x 13^3 tiles (the pieces are long needles)
        s = i * a[0] + j * a[1] + k * a[2]
        for Eq in (EP, EQ):
            val = (X - s) @ Eq[:, :3].T + Eq[:, 3]; mm = val.max(1)
            count += mm < 0; margin = np.minimum(margin, np.abs(mm))
    keep = margin > 1e-9
    return int((count[keep] == 1).sum()), int(keep.sum()), int((count[keep] == 0).sum())
for lab in ('S1', 'L'):
    T = Tf[[t['lab'] for t in TT].index(lab)]
    one, n, _ = tiling_control(T, 1 / 3); _, _, gaps = tiling_control(T, 2 / 5)
    check(f'#126 tiling control, kind {lab}: {one}/{n} random points in exactly one tile; negative control (cut 2/5): {gaps} points in no tile', one == n and gaps > 0)
json.dump({'note': 'Pentagonal hexecontahedron (hand of the published snub dodecahedron coordinates), short edge 1, cut into #126 heptahedra '
                   '(study 2026-12-06-pentagonal-hexecontahedron-heptahedra). Exact values live in Q(xi); here doubles.',
           'xi': XI, 'hand': f'in every face A B C D E (counter-clockwise from outside, from the apex), the corner on a three-fold axis is {HAND}',
           'long_over_short': float(ratio) ** .5, 'inradius': float(R2) ** .5 / short_raw, 'volume': VPH1,
           'corners': W.tolist(), 'faces_from_apex': [list(map(int, f)) for f in PF], 'insphere_points': Fp.tolist(),
           'types': {l: {'tetrahedron': Tf[[t['lab'] for t in TT].index(l)].tolist(), 'heptahedron': H7[[t['lab'] for t in TT].index(l)].tolist(),
                         'tetrahedron_volume': float(vol[l][0]) / short_raw ** 3, 'heptahedron_volume': 8 / 9 * float(vol[l][0]) / short_raw ** 3}
                     for l in LAB},
           'chirality': chir, 'contacts': types, 'classes_rotations': cls}, open('data/pdh_heptahedra.json', 'w'), indent=1)
print('FINAL ok' if all(OK) else f'FINAL FAIL ({OK.count(False)} checks failed)')
