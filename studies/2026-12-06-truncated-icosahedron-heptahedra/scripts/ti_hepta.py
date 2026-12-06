# The truncated icosahedron cut into DICTO Heptahedra (DICTO 6 Dec 2026: "Can we start to build a truncated icosahedron on the research
# branch ... it may become the first of several constructions in its group"). With Claude (Anthropic).
# Construction (#126, as for the Penta-die): the solid (edge 1) cut from its centre O into the tetrahedra (O, F, a, b), F the mean of a
# face's corners and ab one of its edges (pentagon 5, hexagon 6); each cut at its three outer corners by a third, O kept.
# EXACT (sympy, in Q(sqrt 5)): corners, faces regular and planar, the 180 tetrahedra, their kinds by the six squared edge lengths
# (O fixed), each kind's mirror (an improper symmetry of the piece, so achiral), the edge types under the hexagon pieces, all volumes.
# DOUBLE: the symmetry group Ih (orbits of the 180 pieces), the 270 face contacts and their classes, each piece's 7 faces, and a
# numeric control of #126 Corollary 2 (piece + point reflection tile space; negative control cut 2/5).
# Writes data/ti_heptahedra.json. Run from the study folder (venv with sympy): python3 scripts/ti_hepta.py
import json, sys, itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull
sys.path.insert(0, __file__.rsplit('/', 1)[0])
from ti_common import truncated_icosahedron, cut, phi as PHI
OK = []
def check(name, cond):
    OK.append(bool(cond)); print(('ok   ' if cond else 'FAIL ') + name, flush=True)
z = lambda e: sp.expand(e) == 0
# ---- exact corners, in the same order as ti_common (float sort of the halved even permutations)
p = (1 + sp.sqrt(5)) / 2
def even_perms_exact(base):
    out = {}
    for signs in itertools.product((1, -1), repeat=3):
        q = [s * b for s, b in zip(signs, base)]
        for e in ((0, 1, 2), (1, 2, 0), (2, 0, 1)):
            w = tuple(q[i] for i in e); out[tuple(round(float(x), 12) for x in w)] = w
    return [out[k] for k in sorted(out)]
VX = [tuple(sp.Rational(1, 2) * sp.sympify(x) for x in v) for v in even_perms_exact((0, 1, 3 * p)) + even_perms_exact((1, 2 + p, 2 * p)) + even_perms_exact((p, 2, 2 * p + 1))]
V, F = truncated_icosahedron()
check('60 corners, exact and double lists agree', len(VX) == 60 and np.allclose(np.array([[float(x) for x in v] for v in VX]), V))
d2 = lambda a, b: sp.expand(sum((x - y) ** 2 for x, y in zip(a, b)))
R2 = d2(VX[0], (0, 0, 0))
check(f'all corners at the same distance from O, R^2 = {R2}', all(z(d2(v, (0, 0, 0)) - R2) for v in VX))
pent = [f for f in F if len(f) == 5]; hexa = [f for f in F if len(f) == 6]
check('32 faces: 12 pentagons, 20 hexagons', len(F) == 32 and len(pent) == 12 and len(hexa) == 20)
mean = lambda P: tuple(sum(c) / len(P) for c in zip(*P))
cross = lambda a, b: (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
reg = True
for f in F:
    P = [VX[i] for i in f]; c = mean(P); n = cross(sub(P[1], P[0]), sub(P[2], P[0]))
    reg &= all(z(d2(P[k], P[(k + 1) % len(P)]) - 1) for k in range(len(P)))        # every edge 1
    reg &= all(z(dot(n, sub(q, P[0]))) for q in P)                                  # planar
    reg &= all(z(d2(q, c) - d2(P[0], c)) for q in P)                                # corners on a circle round the corner mean
check('every face regular (edges exactly 1, planar, corners on a circle round the corner mean)', reg)
# ---- the 180 tetrahedra (O, F, a, b)
faceOfEdge = {}
for fi, f in enumerate(F):
    for k in range(len(f)): faceOfEdge.setdefault(frozenset((f[k], f[(k + 1) % len(f)])), []).append(fi)
check('90 edges, each on two faces (60 pentagon-hexagon, 30 hexagon-hexagon)', len(faceOfEdge) == 90 and all(len(v) == 2 for v in faceOfEdge.values())
      and sum(1 for v in faceOfEdge.values() if sorted(len(F[i]) for i in v) == [5, 6]) == 60)
O = (0, 0, 0); TT = []
for fi, f in enumerate(F):
    Fc = mean([VX[i] for i in f])
    for k in range(len(f)):
        a, b = f[k], f[(k + 1) % len(f)]; other = [g for g in faceOfEdge[frozenset((a, b))] if g != fi][0]
        TT.append(dict(face=fi, n=len(f), edge=(a, b), across=len(F[other]), T=(O, Fc, VX[a], VX[b])))
check('180 tetrahedra (60 from pentagons, 120 from hexagons)', len(TT) == 180 and sum(t['n'] == 5 for t in TT) == 60)
inv = lambda T: tuple(d2(T[i], T[j]) for i, j in ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)))   # OF, Oa, Ob, Fa, Fb, ab (squared)
kinds = {}
for t in TT:
    I = inv(t['T']); hit = None
    for k, J in kinds.items():
        if all(z(x - y) for x, y in zip(I, J)) or all(z(x - y) for x, y in zip(I, (J[0], J[2], J[1], J[4], J[3], J[5]))): hit = k; break
    if hit is None: hit = f'K{len(kinds)}'; kinds[hit] = I
    t['kind'] = hit
names = {t['kind']: ('P' if t['n'] == 5 else 'H') for t in TT}
check('exactly 2 kinds of tetrahedron (O fixed, outer corners in any order): one from the pentagons, one from the hexagons',
      len(kinds) == 2 and all(names[t['kind']] == ('P' if t['n'] == 5 else 'H') for t in TT))
for k, I in kinds.items(): print(f'  kind {names[k]}: squared OF, Oa, Ob, Fa, Fb, ab = {[sp.nsimplify(x) for x in I]}')
for t in TT: t['kind'] = names[t['kind']]
check('hexagon pieces: 60 over a hexagon-hexagon edge, 60 over a pentagon-hexagon edge (one shape, two places)',
      sum(t['kind'] == 'H' and t['across'] == 6 for t in TT) == 60 and sum(t['kind'] == 'H' and t['across'] == 5 for t in TT) == 60)
# ---- heptahedra (exact corners) and their mirrors
def cutx(T): return [T[0]] + [tuple(sp.Rational(2, 3) * T[x][c] + sp.Rational(1, 3) * T[y][c] for c in range(3)) for x in (1, 2, 3) for y in range(4) if y != x]
def refl(n):
    nn = dot(n, n); return lambda x: tuple(sp.expand(x[c] - 2 * dot(x, n) / nn * n[c]) for c in range(3))
def same_set(A, B): return all(any(all(z(a[c] - b[c]) for c in range(3)) for b in B) for a in A) and len(A) == len(B)
mir = {'P': True, 'H': True}; mirTI = True
fkey = lambda v: tuple(round(float(x), 9) for x in v); VK = {fkey(v): v for v in VX}
for t in TT:
    O_, Fc, a, b = t['T']; s = refl(sub(a, b))
    mir[t['kind']] &= z(dot(Fc, sub(a, b))) and same_set([s(v) for v in cutx(t['T'])], cutx(t['T']))
    imgs = [s(v) for v in VX]; mirTI &= all(fkey(w) in VK and all(z(w[c] - VK[fkey(w)][c]) for c in range(3)) for w in imgs)
check('every piece has a mirror (the plane through O, F and the midpoint of ab maps the heptahedron onto itself, exactly): '
      'both kinds achiral', mir['P'] and mir['H'])
check('each of those 180 mirrors is a mirror of the truncated icosahedron (exact)', mirTI)
# ---- volumes (exact)
det3 = lambda a, b, c: dot(a, cross(b, c))
vol = {}
for t in TT:
    _, Fc, a, b = t['T']; v = sp.expand(det3(Fc, a, b) / 6); v = v if float(v) > 0 else -v
    vol.setdefault(t['kind'], []).append(v)
VP, VH = [vol[k][0] for k in ('P', 'H')]
check('all tetrahedra of a kind have one volume (exact)', all(z(x - s[0]) for s in vol.values() for x in s))
VTI = sp.Rational(1, 4) * (125 + 43 * sp.sqrt(5))
check(f'60 V_P + 120 V_H = truncated icosahedron volume (125 + 43 sqrt 5)/4 exactly; V_P = {VP}, V_H = {VH}', z(60 * VP + 120 * VH - VTI))
print(f'  heptahedron volumes (8/9 of the tetrahedron): P {sp.nsimplify(sp.Rational(8, 9) * VP)} = {float(8 * VP / 9):.12f}, '
      f'H {sp.nsimplify(sp.Rational(8, 9) * VH)} = {float(8 * VH / 9):.12f}')
# ---- double: faces of each piece, the group Ih, orbits, contacts
Tf = [np.array([[float(x) for x in v] for v in t['T']]) for t in TT]
H7 = [cut(T) for T in Tf]
def face_sizes(P):
    h = ConvexHull(P); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    return sorted(len(v) for v in pl.values())
check('every piece: 7 faces, 3 triangles, 3 pentagons, 1 hexagon', all(face_sizes(P) == [3, 3, 3, 5, 5, 5, 6] for P in H7))
def rot(ax, th):
    x, y, zz = np.array(ax) / np.linalg.norm(ax); c, s = np.cos(th), np.sin(th); C = 1 - c
    return np.array([[c + x * x * C, x * y * C - zz * s, x * zz * C + y * s], [y * x * C + zz * s, c + y * y * C, y * zz * C - x * s], [zz * x * C - y * s, zz * y * C + x * s, c + zz * zz * C]])
gens = [rot([0, 1, PHI], 2 * np.pi / 5), rot([1, 1, 1], 2 * np.pi / 3), -np.eye(3)]
G = [np.eye(3)]
for M in G:
    for g in gens:
        N = g @ M
        if not any(np.allclose(N, X) for X in G): G.append(N)
VKf = {tuple(np.round(v, 7)) for v in V}
check('Ih: 120 orthogonal maps, each carrying the corners onto themselves', len(G) == 120 and all({tuple(np.round(g @ v, 7)) for v in V} == VKf for g in G))
key = lambda P: tuple(sorted(tuple(np.round(p, 6) + 0.0) for p in P))
at = {key(P): i for i, P in enumerate(H7)}
def orbits(Gs):
    seen = set(); out = []
    for i in range(180):
        if i in seen: continue
        orb = {at[key([g @ p for p in H7[i]])] for g in Gs}; seen |= orb; out.append(sorted(orb))
    return out
orbI = orbits(G); orbR = orbits([g for g in G if np.linalg.det(g) > 0])
lab = lambda t: 'P' if t['kind'] == 'P' else ('Hp' if t['across'] == 5 else 'Hh')
check(f'orbits of the 180 pieces under Ih: {sorted(len(o) for o in orbI)}; under its 60 rotations: {sorted(len(o) for o in orbR)} '
      '(P, H on a pentagon edge, H on a hexagon edge)', sorted(len(o) for o in orbI) == [60, 60, 60] and sorted(len(o) for o in orbR) == [60, 60, 60]
      and all(len({lab(TT[i]) for i in o}) == 1 for o in orbI))
# contacts: two pieces sharing a face polygon
def faces_list(P):
    h = ConvexHull(P); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    return [sorted(v) for v in pl.values()]
fk = lambda P, f: tuple(sorted(tuple(np.round(P[i], 6) + 0.0) for i in f))
seenF = {}; contacts = []
for i, P in enumerate(H7):
    for f in faces_list(P):
        k = fk(P, f)
        if k in seenF: contacts.append((seenF[k], (i, k, P[f])))
        else: seenF[k] = (i, k, P[f])
def where(c):
    (i, k, _), (j, _, _) = c; return 'spoke' if TT[i]['face'] == TT[j]['face'] else 'edge'
def ctype(c): return '-'.join(sorted([lab(TT[c[0][0]]), lab(TT[c[1][0]])])) + ' ' + where(c)
types = {}
for c in contacts: types[ctype(c)] = types.get(ctype(c), 0) + 1
check(f'270 face contacts, all pentagon on pentagon: {types}', len(contacts) == 270 and all(len(c[0][1]) == 5 for c in contacts)
      and types == {'P-P spoke': 60, 'Hp-P edge': 60, 'Hh-Hp spoke': 120, 'Hh-Hh edge': 30})
cidx = {tuple(sorted((c[0][1], c[1][1]))): n for n, c in enumerate(contacts)}
def classes(Gs):
    par = list(range(len(contacts)))
    def find(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for n, c in enumerate(contacts):
        for g in Gs:
            img = tuple(sorted(tuple(sorted(tuple(np.round(g @ p, 6) + 0.0) for p in c[s][2])) for s in (0, 1)))
            par[find(cidx[img])] = find(n)
    roots = {}
    for n in range(len(contacts)): roots.setdefault(find(n), []).append(n)
    return sorted((ctype(contacts[v[0]]), len(v)) for v in roots.values())
cI = classes(G); cR = classes([g for g in G if np.linalg.det(g) > 0])
check(f'contact classes up to Ih: {cI}', len(cI) == 4)
check(f'contact classes up to the rotations: {cR} (the H-H spoke contacts split into two mirror-image classes)',
      len(cR) == 5 and sorted(n for t, n in cR if t == 'Hh-Hp spoke') == [60, 60])
# ---- #126 Corollary 2, numeric control: the piece and its point reflection, translated by the lattice of ai = (2/3)(Xi - O), tile
rng = np.random.default_rng(1)
def tiling_control(T, r):
    a = np.array([(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]); c = T[0] + a.sum(0) / 2
    P = cut(T, r); Q = 2 * c - P; EP = ConvexHull(P).equations; EQ = ConvexHull(Q).equations
    lo, hi = P.min(0), P.max(0); X = lo + (hi - lo) * rng.random((4000, 3))
    count = np.zeros(len(X), int); margin = np.full(len(X), np.inf)
    for i, j, k in itertools.product(range(-3, 4), repeat=3):
        s = i * a[0] + j * a[1] + k * a[2]
        for E in (EP, EQ):
            val = (X - s) @ E[:, :3].T + E[:, 3]; m = val.max(1)
            count += m < 0; margin = np.minimum(margin, np.abs(m))
    keep = margin > 1e-9
    return int((count[keep] == 1).sum()), int(keep.sum()), int((count[keep] == 0).sum())
for kname in ('P', 'H'):
    T = Tf[[t['kind'] for t in TT].index(kname)]
    one, n, _ = tiling_control(T, 1 / 3); _, _, gaps = tiling_control(T, 2 / 5)
    check(f'#126 tiling control, kind {kname}: {one}/{n} random points in exactly one tile; negative control (cut 2/5): {gaps} points in no tile', one == n and gaps > 0)
# ---- data
json.dump({'note': 'Truncated icosahedron, edge 1, cut into #126 heptahedra (study 2026-12-06-truncated-icosahedron-heptahedra). Exact values as sympy strings.',
           'corners': [[str(x) for x in v] for v in VX], 'corners_float': V.tolist(), 'faces': [list(map(int, f)) for f in F],
           'kinds': {k: {'count': sum(t['kind'] == k for t in TT), 'squared_lengths_OF_Oa_Ob_Fa_Fb_ab': [str(sp.nsimplify(x)) for x in kinds[[q for q in kinds if names[q] == k][0]]],
                         'tetrahedron': Tf[[t['kind'] for t in TT].index(k)].tolist(), 'heptahedron': H7[[t['kind'] for t in TT].index(k)].tolist(),
                         'tetrahedron_volume': str(VP if k == 'P' else VH), 'heptahedron_volume': str(sp.nsimplify(sp.Rational(8, 9) * (VP if k == 'P' else VH))),
                         'chirality': 'achiral (mirror through O, F and the midpoint of ab; a mirror of the solid)'} for k in ('P', 'H')},
           'hexagon_places': {'over a pentagon-hexagon edge': 60, 'over a hexagon-hexagon edge': 60},
           'contacts': types, 'classes_Ih': cI, 'classes_rotations': cR}, open('data/ti_heptahedra.json', 'w'), indent=1)
print('FINAL ok' if all(OK) else f'FINAL FAIL ({OK.count(False)} checks failed)')
