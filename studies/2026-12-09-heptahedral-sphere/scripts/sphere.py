# DICTO · dictospheres.com — the heptahedral sphere (DICTO 9 Dec 2026: "would be a useful neutral piece", "generic base piece perhaps").
# Class-I geodesic icosahedron P_f (f = 1, 2, 3, 4; Buckminster Fuller; Goldberg; Caspar and Klug), each triangle coned from the centre O,
# each cone tetrahedron cut as in #126 (O kept, the three outer corners cut at a third). The cut corners gather at each vertex X of P_f
# into the star S(X) = h_X(St(X)) (#126 Proposition 10). Two ways to give the outside flat faces:
#   S (star fill): put back every star; the outside is P_f itself (20 f^2 flat triangles).
#   H (pit fill): fill only the pits, the dents of the body below its convex hull (#126's definition of a pit); each pit piece is the
#     convex hull of a = 2X/3 and the ring b_i = (2X + B_i)/3 (B_i the neighbours of X); the outside is the hull of the body.
# Per f and fill: pieces, kinds (Gram key at 50 digits; equal on orbits of I_h by symmetry; distinct kinds separated by the printed gap),
# chirality (transposition test on the Gram matrix, as rt_hepta_chirality.py; achiral ones explained by a reflection of I_h fixing the
# face), hands, filler kinds (pairwise-distance multisets; equal on vertex orbits by symmetry), volumes (pieces sum to the outside's
# volume), in/circumradius, sphericity. Controls: cube 1 kind achiral, RD 1 kind chiral (as rt_hepta_kinds/chirality.py); f = 1 against
# #126's icosahedron build (20 pieces, 1 kind with a mirror plane, body hull the truncated icosahedron, pit depth R/(3 sqrt5), body 94.71%
# of its hull); the body alone not flat; a wrong pit piece (hull with the tip X) breaks the volume sum. With Claude (Anthropic).
import json, os, pickle, itertools
import numpy as np
from scipy.spatial import ConvexHull
from common import *

OUT = os.path.join(STUDY, 'logs'); DATA = os.path.join(STUDY, 'renders', 'data'); os.makedirs(DATA, exist_ok=True)
G = group(); ok = True
def check(name, cond, extra=''):
    global ok; ok &= bool(cond); print(('  ok   ' if cond else '  FAIL ') + name, extra)

# --- controls of the kind and hand tests (rt_hepta_kinds.py, rt_hepta_chirality.py)
def zono_tets(Z):
    out = []
    for i, j in itertools.combinations(range(len(Z)), 2):
        n = np.cross(Z[i], Z[j])
        for sg in (1, -1):
            c = sum(sg * np.sign(n @ Z[k]) * Z[k] / 2 for k in range(len(Z)) if k not in (i, j)); gi, gj = Z[i] / 2, Z[j] / 2
            V = [c + gi + gj, c + gi - gj, c - gi - gj, c - gi + gj]
            out += [(c, V[k], V[(k + 1) % 4]) for k in range(4)]
    return [tuple(tuple(mp.mpf(int(round(2 * x))) / 2 for x in v) for v in t) for t in out]
for nm, Z, kinds, hand in (('cube', np.eye(3), 1, 'achiral'), ('RD', np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float), 1, 'chiral')):
    tt = zono_tets(Z); K = {hepta_key(*t) for t in tt}; hd = hepta_hand(*tt[0])[0]
    check(f'control {nm}: {len(tt)} pieces, {len(K)} kind, {"achiral" if hd < 1e-40 else "chiral"}', len(K) == kinds and (hd < 1e-40) == (hand == 'achiral'))

res = {}
for f in (1, 2, 3, 4):
    print(f'=== f = {f}')
    P, T, bary, R = geodesic(f); Pf = np.array([fl(p) for p in P]); nV = len(P)
    # faces: kinds, chirality, hands
    flab, freps, fstab = orbits(G, Pf, T)
    keys = [hepta_key(*(P[i] for i in t)) for t in T]
    check('hepta key constant on each face orbit (symmetry)', all(keys[n] == keys[freps[flab[n]]] for n in range(len(T))))
    korder = sorted(set(keys)); klab = [korder.index(k) for k in keys]
    gap = min((max(abs(a - b) for a, b in zip(k1, k2)) for k1, k2 in itertools.combinations(korder, 2)), default=None)
    kinds = []
    for kk in range(len(korder)):
        ns = [n for n in range(len(T)) if klab[n] == kk]; r = ns[0]
        defect, _ = hepta_hand(*(P[i] for i in T[r]))
        refl = any(np.linalg.det(g) < 0 for g in fstab[flab[r]])
        achiral = defect < mp.mpf(10) ** -40
        check(f'kind {kk + 1}: transposition test agrees with a reflection of I_h fixing the face', achiral == refl, f'defect {mp.nstr(defect, 3)}')
        hands = [hepta_hand(*(P[i] for i in T[n]))[1] for n in ns]
        tri = sorted(float(mp.sqrt(d2(P[T[r][a]], P[T[r][b]]))) for a, b in ((0, 1), (1, 2), (0, 2)))
        kinds.append({'count': len(ns), 'achiral': achiral, 'right': hands.count(1), 'left': hands.count(-1), 'orbits': len({flab[n] for n in ns}),
                      'face_edges': [round(x / float(R), 6) for x in tri]})
    print('  heptahedra', len(T), 'kinds', len(korder), [(k['count'], k['orbits'], 'achiral' if k['achiral'] else f"chiral {k['right']}R+{k['left']}L") for k in kinds],
          'smallest gap between kind keys (1e-30 units):', gap)
    # vertices: rings, stars, pits
    nb = {x: [] for x in range(nV)}
    for t in T:
        for a in range(3): nb[t[a]].append(t)
    vitems = [(x,) for x in range(nV)]; vlab, vreps, vstab = orbits(G, Pf, vitems)
    O = (mp.mpf(0),) * 3; tetvol = [abs(det3(*(P[i] for i in t))) / 6 for t in T]
    volP = sum(tetvol); hull_P = ConvexHull(Pf)
    def ring(x): return sorted({b for t in nb[x] for b in t if b != x})
    def distset(pts): return tuple(sorted(int(mp.nint(mp.sqrt(d2(p, q)) * mp.mpf(10) ** 30)) for p, q in itertools.combinations(pts, 2)))
    stars, pits = [], []; sinv, pinv = [], []
    for x in range(nV):
        X = P[x]; a = mul(mp.mpf(2) / 3, X); B = ring(x); b = {j: mul(mp.mpf(1) / 3, add(mul(2, X), P[j])) for j in B}
        sV = [X, a] + [b[j] for j in B]; ix = {j: 2 + n for n, j in enumerate(B)}
        sF = []
        for t in nb[x]:
            k = t.index(x); o = [t[(k + 1) % 3], t[(k + 2) % 3]]       # (x, o0, o1) outward
            sF += [[0, ix[o[0]], ix[o[1]]], [1, ix[o[1]], ix[o[0]]]]
        sVf = np.array([fl(p) for p in sV]); svol = sum(np.linalg.det(sVf[fc]) for fc in sF) / 6
        stars.append((sVf, sF, svol)); sinv.append((len(B), distset(sV)))
        pV = [a] + [b[j] for j in B]; pVf = np.array([fl(p) for p in pV]); pF, pvol = merged_faces(pVf)
        apex_faces = [fc for fc in pF if 0 in fc[2]]
        pits.append((pVf, [fc[2] for fc in pF], pvol, len(apex_faces) == len(B))); pinv.append((len(B), distset(pV)))
    check('every star has volume (1/27) of its tetrahedra', all(abs(stars[x][2] - float(sum(tetvol[n] for n, t in enumerate(T) if x in t)) / 27) < 1e-12 for x in range(nV)))
    check('every pit piece: its faces through a = 2X/3 are exactly the k body walls', all(p[3] for p in pits))
    check('star and pit invariants constant on vertex orbits (symmetry)', all(sinv[x] == sinv[vreps[vlab[x]]] and pinv[x] == pinv[vreps[vlab[x]]] for x in range(nV)))
    sk = sorted(set(sinv)); pk = sorted(set(pinv)); srefl = [any(np.linalg.det(g) < 0 for g in vstab[o]) for o in range(len(vreps))]
    check('star kinds = vertex orbits; every vertex lies on a mirror of I_h (stars and pits achiral)', len(sk) == len(vreps) == len(pk) and all(srefl))
    def first(lst, k): return next(x for x in range(nV) if lst[x] == k)
    fill = {'S': [{'degree': k[0], 'count': sinv.count(k), 'convex': bool(abs(ConvexHull(stars[first(sinv, k)][0]).volume - stars[first(sinv, k)][2]) < 1e-12)} for k in sk],
            'H': [{'degree': k[0], 'count': pinv.count(k), 'faces': sorted(len(fc) for fc in pits[first(pinv, k)][1])} for k in pk]}
    print('  fillers S', fill['S']); print('  fillers H', fill['H'])
    # heptahedra volumes and meshes
    hv = []; hmesh = []
    for n, t in enumerate(T):
        V, F = hepta(np.zeros(3), *(Pf[i] for i in t)); vol = ConvexHull(V).volume; hv.append(vol); hmesh.append((V, F, klab[n]))
    check('every heptahedron has 8/9 of its tetrahedron', all(abs(hv[n] - 8 / 9 * float(tetvol[n])) < 1e-12 for n in range(len(T))))
    # S: outside = P_f
    mfP, _ = merged_faces(Pf)
    inS = min(abs(det3(*(P[i] for i in t))) / mp.sqrt(dot(*(2 * [cross(sub(P[t[1]], P[t[0]]), sub(P[t[2]], P[t[0]]))]))) for t in T)
    sumS = sum(hv) + sum(s[2] for s in stars)
    check('S: outside = P_f, flat triangles, none coplanar with a neighbour', len(mfP) == len(T) and all(len(m[2]) == 3 for m in mfP))
    check('S: heptahedra + stars = volume of P_f', abs(sumS - float(volP)) < 1e-10, f'{sumS:.12f} vs {float(volP):.12f}')
    # H: outside = hull of the body
    Q = list({tuple(round(float(c), 9) + 0.0 for c in q): q for q in (mul(mp.mpf(1) / 3, add(mul(2, P[i]), P[j])) for t in T for i in t for j in t if i != j)}.values())
    check('H: the hull corners are the 60 f^2 points (2A + B)/3', len(Q) == 60 * f * f)
    Qf = np.array([fl(q) for q in Q]); mfQ, volH = merged_faces(Qf)
    inHs = []
    for n_, h_, on in mfQ:
        A_, B_, C_ = (Q[on[i]] for i in (0, len(on) // 3, 2 * len(on) // 3)); nn = cross(sub(B_, A_), sub(C_, A_))
        inHs.append(abs(dot(nn, A_)) / mp.sqrt(dot(nn, nn)))
    inH = min(inHs); circH = max(mp.sqrt(dot(q, q)) for q in Q)
    sizes = {}
    for _, _, on in mfQ: sizes[len(on)] = sizes.get(len(on), 0) + 1
    # exact planarity of the merged H faces at 50 digits
    planar = all(abs(det3(sub(Q[on[1]], Q[on[0]]), sub(Q[on[2]], Q[on[0]]), sub(Q[i], Q[on[0]]))) < mp.mpf(10) ** -40 for _, _, on in mfQ for i in on)
    check('H: every outside face of the hull is planar at 50 digits', planar, f'face sizes {dict(sorted(sizes.items()))}')
    sumH = sum(hv) + sum(p[2] for p in pits)
    check('H: heptahedra + pit pieces = volume of the hull of the body', abs(sumH - volH) < 1e-10, f'{sumH:.12f} vs {volH:.12f}')
    wrong = sum(hv) + sum(ConvexHull(np.vstack([s[0][0], p[0]])).volume for s, p in zip(stars, pits))
    check('negative control: pit pieces taken with the tip X do not fit (volume sum off)', abs(wrong - volH) > 1e-4)
    body = sum(hv); check('negative control: the body alone is not its hull (pits present)', volH - body > 1e-4, f'body = {body / volH:.6f} of its hull')
    def spher(Vx):
        H = ConvexHull(Vx); return float(np.pi ** (1 / 3) * (6 * H.volume) ** (2 / 3) / H.area)
    r = {'f': f, 'heptahedra': len(T), 'hepta_kinds': kinds, 'vertices': nV, 'vertex_orbits': len(vreps), 'fill': fill,
         'S': {'pieces': len(T) + nV, 'kinds': len(korder) + len(sk), 'outside_faces': {3: len(mfP)}, 'in_circ': float(inS / R), 'sphericity': spher(Pf),
               'vol_over_ball': float(volP / (4 * mp.pi / 3 * R ** 3))},
         'H': {'pieces': len(T) + nV, 'kinds': len(korder) + len(pk), 'outside_faces': dict(sorted(sizes.items())), 'in_circ': float(inH / circH),
               'sphericity': spher(Qf), 'vol_over_ball': float(volH / (4 * np.pi / 3 * float(circH) ** 3))},
         'body_over_hull': body / volH, 'R': float(R), 'circH_over_R': float(circH / R), 'inS_over_R': float(inS / R), 'inH_over_R': float(inH / R)}
    print('  S:', r['S']); print('  H:', r['H']); print('  body/hull', round(body / volH, 6))
    if f == 1:
        check('#126 control: 20 heptahedra, 1 kind, with a mirror plane', len(T) == 20 and len(korder) == 1 and kinds[0]['achiral'])
        hexes = [m for m in mfQ if len(m[2]) == 6]; pents = [m for m in mfQ if len(m[2]) == 5]
        el = {round(float(mp.sqrt(d2(Q[m[2][i]], Q[m[2][(i + 1) % len(m[2])]]))), 12) for m in mfQ for i in range(len(m[2]))}
        check('#126 control: body hull = truncated icosahedron (20 hexagons, 12 pentagons, one edge length)', len(hexes) == 20 and len(pents) == 12 and len(el) == 1)
        X = P[0]; u = mul(1 / mp.sqrt(dot(X, X)), X); ringX = ring(0); pl = dot(mul(mp.mpf(1) / 3, add(mul(2, X), P[ringX[0]])), u)
        depth = pl - dot(mul(mp.mpf(2) / 3, X), u)
        check('#126 control: pit depth R/(3 sqrt5)', abs(depth - R / (3 * mp.sqrt(5))) < mp.mpf(10) ** -40, mp.nstr(depth / R, 12))
        check('#126 control: body fills 94.71% of its hull', round(100 * body / volH, 2) == 94.71, f'{100 * body / volH:.4f}%')
    res[f] = r
    pickle.dump({'f': f, 'P': Pf, 'T': T, 'hepta': hmesh, 'stars': [(s[0], s[1]) for s in stars], 'pits': [(p[0], p[1]) for p in pits],
                 'slab': [sk.index(s) for s in sinv], 'plab': [pk.index(s) for s in pinv], 'nk': len(korder), 'R': float(R),
                 'ext_S': (Pf, [list(t) for t in T]), 'ext_H': (Qf, [m[2] for m in mfQ])}, open(os.path.join(DATA, f'f{f}.pkl'), 'wb'))
json.dump(res, open(os.path.join(OUT, 'sphere_results.json'), 'w'), indent=1, default=str)
print('FINAL ok' if ok else 'FINAL FAIL')
