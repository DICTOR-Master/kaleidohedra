"""Heptahedra rows of the Dehn table (DICTO, 22 Dec 2026; decision 1a, gap 2).

Purpose: the exact Dehn invariants, in the basis of dehn_engine.py, of the DICTO Heptahedra of paper #126: for each
Platonic, triangle-faced Catalan and non-snub Archimedean solid, the centre tetrahedra (kept corner = the centre)
cut at their three far corners a third of the way along the edges; plus the regular piece and the oblate Penrose
half.  Expected (Lean, DehnTable/Heptahedra.lean): every piece is a half of a parallelepiped cut through its centre,
so every invariant is zero.  Controls: (a) the uncut centre tetrahedra (nonzero where they have irrational angles);
(b) MUST FAIL: the same tetrahedra cut at a quarter instead of a third are not zero; (c) piece + its point reflection
in the centre of the parallelepiped is a parallelepiped (8 vertices, exact Dehn zero).
Pieces: the constructions of #126 (study 2026-11-30-heptahedron-spacefiller, scripts piece_table.py, archimedean11.py),
rebuilt here from exact coordinates.  Usage: python heptahedra_rows.py  (writes ../results/heptahedra-rows.*).
"""
import json, os, sys, itertools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import dehn_engine as de
from dehn_engine import sp, np, s2, s5, phi, Poly, ConvexHull

HERE = os.path.dirname(os.path.abspath(__file__))
RES = os.path.join(HERE, '..', 'results')
log = open(os.path.join(RES, 'heptahedra-rows.log'), 'w')


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    log.write(s + '\n'); log.flush()


R = sp.Rational
z = sp.Integer(0)


def signs(v):
    out = set()
    for sg in itertools.product([1, -1], repeat=3):
        out.add(tuple(sp.expand(s * x) for s, x in zip(sg, v)))
    return out


def allperm(v):
    out = set()
    for w in signs(v):
        for p in itertools.permutations(range(3)):
            out.add(tuple(w[i] for i in p))
    return sorted(out, key=str)


def evenperm(v):
    out = set()
    for w in signs(v):
        for r in range(3):
            out.add(tuple(w[(i + r) % 3] for i in range(3)))
    return sorted(out, key=str)


def evensign_perm(v):  # truncated tetrahedron: permutations with an even number of minus signs
    out = set()
    for p in itertools.permutations(v):
        for sg in itertools.product([1, -1], repeat=3):
            if sg.count(-1) % 2 == 0:
                out.add(tuple(s * x for s, x in zip(sg, p)))
    return sorted(out, key=str)


xi = s2 - 1
PLAT = {
    'tetrahedron': [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)],
    'octahedron': allperm((1, 0, 0)),
    'cube': allperm((1, 1, 1)),
    'icosahedron': evenperm((0, 1, phi)),
    'dodecahedron': allperm((1, 1, 1)) + evenperm((0, 1 / phi, phi)),
}
ARCH = {
    'truncated tetrahedron': (evensign_perm((3, 1, 1)), 12),
    'cuboctahedron': (allperm((1, 1, 0)), 12),
    'truncated cube': (allperm((xi, 1, 1)), 24),
    'truncated octahedron': (allperm((0, 1, 2)), 24),
    'rhombicuboctahedron': (allperm((1, 1, 1 + s2)), 24),
    'truncated cuboctahedron': (allperm((1, 1 + s2, 1 + 2 * s2)), 48),
    'icosidodecahedron': (allperm((0, 0, phi)) + evenperm((R(1, 2), phi / 2, phi ** 2 / 2)), 30),
    'truncated dodecahedron': (evenperm((0, 1 / phi, 2 + phi)) + evenperm((1 / phi, phi, 2 * phi)) +
                               evenperm((phi, 2, phi + 1)), 60),
    'truncated icosahedron': (evenperm((0, 1, 3 * phi)) + evenperm((1, 2 + phi, 2 * phi)) +
                              evenperm((phi, 2, phi ** 3)), 60),
    'rhombicosidodecahedron': (evenperm((1, 1, phi ** 3)) + evenperm((phi ** 2, phi, 2 * phi)) +
                               evenperm((2 + phi, 0, phi ** 2)), 60),
    'truncated icosidodecahedron': (evenperm((1 / phi, 1 / phi, 3 + phi)) + evenperm((2 / phi, phi, 1 + 2 * phi)) +
                                    evenperm((1 / phi, phi ** 2, -1 + 3 * phi)) + evenperm((2 * phi - 1, 2, 2 + phi)) +
                                    evenperm((phi, 3, 2 * phi)), 120),
}
CATALAN_OF = {'truncated tetrahedron': 'triakis tetrahedron', 'truncated cube': 'triakis octahedron',
              'truncated octahedron': 'tetrakis hexahedron', 'truncated dodecahedron': 'triakis icosahedron',
              'truncated icosahedron': 'pentakis dodecahedron', 'truncated cuboctahedron': 'disdyakis dodecahedron',
              'truncated icosidodecahedron': 'disdyakis triacontahedron'}


def nv(V):
    return [tuple(sp.nsimplify(sp.expand(x)) if not isinstance(x, sp.Basic) else sp.expand(x) for x in v) for v in V]


def fl(v):
    return np.array([float(x) for x in v])


def faces(V):
    Vf = np.array([fl(v) for v in V]); h = ConvexHull(Vf); fac = {}
    for s, e in zip(h.simplices, h.equations):
        fac.setdefault(tuple(np.round(e, 7)), set()).update(s)
    return [sorted(f) for f in fac.values()]


def edge_len(V):
    Vf = np.array([fl(v) for v in V])
    return min(np.linalg.norm(Vf[a] - Vf[b]) for a, b in itertools.combinations(range(len(V)), 2))


def cut(O, X, t):
    """tetrahedron O, X0, X1, X2 with the far corners X_i cut at fraction t of the edges"""
    V = [O]
    for i in range(3):
        for Y in [O] + [X[j] for j in range(3) if j != i]:
            V.append(tuple(sp.expand(X[i][k] + t * (Y[k] - X[i][k])) for k in range(3)))
    return V


def key(T):
    T = [fl(x) for x in T]; best = None
    for p in itertools.permutations((1, 2, 3)):
        Q = [T[0]] + [T[i] for i in p]
        e = [np.linalg.norm(Q[i] - Q[j]) for i, j in itertools.combinations(range(4), 2)]; m = max(e)
        k = tuple(round(x / m, 6) for x in e); best = k if best is None or k < best else best
    return best


def mean(pts):
    return tuple(sp.expand(sum(p[k] for p in pts) / len(pts)) for k in range(3))


# ---------------------------------------------------------------- the centre tetrahedra
TETS = []   # (group, solid, label, [O, X0, X1, X2])
CHECK = []
O3 = (z, z, z)
for nm, V in PLAT.items():
    V = nv(V); F = faces(V); L = edge_len(V)
    if nm in ('tetrahedron', 'octahedron', 'icosahedron'):
        f = F[0]; TETS.append(('Platonic', nm, 'face pyramid', [O3] + [V[i] for i in f]))
    else:
        f = F[0]; c = mean([V[i] for i in f])
        a, b = next((a, b) for a, b in itertools.combinations(f, 2) if abs(np.linalg.norm(fl(V[a]) - fl(V[b])) - L) < 1e-9)
        TETS.append(('Platonic', nm, 'face-centre split', [O3, c, V[a], V[b]]))
for nm, (V, nvert) in ARCH.items():
    V = nv(V); L = edge_len(V); F = faces(V)
    deg = [sum(1 for b in range(len(V)) if abs(np.linalg.norm(fl(V[a]) - fl(V[b])) - L) < 1e-9) for a in range(len(V))]
    CHECK.append((f'{nm}: {len(V)} vertices (want {nvert}), Euler, all edges equal, vertex degree constant',
                  len(V) == nvert and len(set(deg)) == 1 and len(V) - len(V) * deg[0] // 2 + len(F) == 2))
    seen = {}
    for f in F:
        c = mean([V[i] for i in f])
        lab = {3: 'triangle', 4: 'square', 5: 'pentagon', 6: 'hexagon', 8: 'octagon', 10: 'decagon'}[len(f)] + ' face'
        a, b = next((a, b) for a, b in itertools.combinations(f, 2) if abs(np.linalg.norm(fl(V[a]) - fl(V[b])) - L) < 1e-9)
        T = [O3, c, V[a], V[b]]; k = key(T)
        if k not in seen:
            seen[k] = 1; TETS.append(('Archimedean', nm, lab, T))
    if nm in CATALAN_OF:   # the dual: vertex c/|c|^2 for each face centre c; its triangle faces <-> degree-3 vertices
        fc = [mean([V[i] for i in f]) for f in F]
        dual = [tuple(sp.radsimp(x / sum(y * y for y in c)) for x in c) for c in fc]
        a0 = 0
        around = [j for j, f in enumerate(F) if a0 in f]
        assert len(around) == 3
        TETS.append(('Catalan', CATALAN_OF[nm], 'face pyramid', [O3] + [dual[j] for j in around]))
# the regular piece and the oblate Penrose half (#126, 39 pieces)
TETS.append(('extra', 'regular tetrahedron', 'regular piece', nv([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)])))
IV = nv(evenperm((0, 1, phi)))
trip = next(t for t in itertools.combinations(IV, 3)
            if all(abs(float(sum(p * q for p, q in zip(u, w))) + 2 / float(s5) * (1 + float(phi) ** 2) / 2) < 1e-9
                   for u, w in itertools.combinations(t, 2)))
TETS.append(('extra', 'oblate golden rhombohedron', 'oblate Penrose half', [O3] + [tuple(R(3, 2) * x for x in v) for v in trip]))

# distinct pieces (shape up to similarity, mirror included), first occurrence keeps the name
DIST = {}
for g, s, lab, T in TETS:
    DIST.setdefault(key(T), []).append((g, s, lab, T))
say(f'centre tetrahedra: {len(TETS)}, distinct pieces: {len(DIST)}')


def exact_edges(P):
    """(length, cos of the interior dihedral angle) per edge, as Poly.edge_data but with no nsimplify of the squared
    length (nsimplify may replace a nested radical by a numerically guessed form, seen on the truncated cuboctahedron)."""
    out = []
    for p, q, i, j in P.edges:
        d2 = sp.radsimp(sp.expand(sum((P.V[i][k] - P.V[j][k]) ** 2 for k in range(3))))
        L = sp.sqrt(d2)
        n1, n2 = P.N[p], P.N[q]
        dot = sp.expand(sum(n1[k] * n2[k] for k in range(3)))
        nn = sp.expand(sum(x * x for x in n1) * sum(x * x for x in n2))
        c = sp.radsimp(-dot / sp.sqrt(nn))
        c = c if c.is_Rational else sp.sqrtdenest(c)
        out.append((L, c))
    return out


def dehn_fresh(name, V):
    """Dehn invariant with a fresh basis T, A, B (+ the new angles of this one piece)."""
    de.BASIS.clear(); de.BASIS.update(BASE0); de.NAMES[:] = ['T', 'A', 'B']; de.identify.cache_clear()
    P = Poly(name, V)
    # totals WITHOUT dehn_engine.simp (its nsimplify can return a numerically guessed form for nested radicals);
    # zero is decided on the raw exact sum by its minimal polynomial
    d, cert = {}, True
    for L, c in exact_edges(P):
        coeffs, st = de.identify(sp.srepr(c))
        cert &= st in ('certified', 'new-basis-angle')
        for n, q in coeffs.items():
            d[n] = d.get(n, 0) + q * L
    d = {n: sp.expand(v) for n, v in d.items()}
    kinds = None
    new = [n for n in de.NAMES if n not in ('T', 'A', 'B')]
    return P, d, kinds, cert, new


BASE0 = dict(de.BASIS)
rows, ctrl = [], []
for k, occ in DIST.items():
    g, s, lab, T = occ[0]
    O, X = T[0], T[1:]
    name = f'{s} / {lab}'
    P, d, kinds, cert, new = dehn_fresh(name, cut(O, X, R(1, 3)))
    zero = de.dvec_is_zero(d)
    # (a) the uncut tetrahedron
    _, du, ku, cu, nu = dehn_fresh(name + ' uncut', T)
    uz = de.dvec_is_zero(du)
    # (b) MUST FAIL: cut at a quarter
    _, dq, kq, cq, nq = dehn_fresh(name + ' cut 1/4', cut(O, X, R(1, 4)))
    qz = de.dvec_is_zero(dq)
    # (c) piece + point reflection in the centre of the parallelepiped O + sum (2/3)(X_i - O) e_i
    ctr = tuple(O[i] + sum((X[j][i] - O[i]) for j in range(3)) / 3 for i in range(3))
    W = cut(O, X, R(1, 3)); W2 = [tuple(sp.expand(2 * ctr[i] - w[i]) for i in range(3)) for w in W]
    allv = []
    for w in W + W2:
        if all(any(abs(fl(w)[i] - fl(u)[i]) > 1e-9 for i in range(3)) for u in allv):
            allv.append(w)
    hull = ConvexHull(np.array([fl(w) for w in allv]))
    hv = [allv[i] for i in hull.vertices]
    par_ok = len(hv) == 8 and abs(hull.volume - 2 * ConvexHull(np.array([fl(w) for w in W])).volume) < 1e-9
    _, dp, kp, cp, npp = dehn_fresh(name + ' parallelepiped', hv)
    par_zero = de.dvec_is_zero(dp)
    others = '; '.join(f'{o[1]} / {o[2]}' for o in occ[1:])
    rows.append(dict(group=g, solid=s, label=lab, also=others, edges=len(P.edges), faces=len(P.faces),
                     dehn={n: ('0' if de.is_zero(v) else str(v)) for n, v in d.items()}, zero=zero, certified=cert, new_angles=len(new),
                     uncut_zero=uz, uncut_dehn={n: str(v) for n, v in du.items() if not de.is_zero(sp.expand(v))},
                     quarter_zero=qz, parallelepiped=par_ok, parallelepiped_zero=par_zero))
    say(f'{g:12s} {name:55s} F={len(P.faces)} E={len(P.edges)} | D = {"0" if zero else {n: float(v) for n, v in d.items()}} | certified={cert}'
        f' | uncut {"0" if uz else "nonzero"} | cut 1/4 {"0 (control FAILED)" if qz else "nonzero (control ok)"}'
        f' | piece+reflection parallelepiped={par_ok}, D={"0" if par_zero else "NONZERO"}'
        + (f' | same piece: {others}' if others else ''))

for lab, ok in CHECK:
    say(('PASS ' if ok else 'FAIL ') + lab)
allzero = all(r['zero'] and r['certified'] for r in rows)
qfail = all(not r['quarter_zero'] for r in rows if not r['uncut_zero'])
rat = [r['solid'] for r in rows if r['uncut_zero']]
par = all(r['parallelepiped'] and r['parallelepiped_zero'] for r in rows)
geo = all(ok for _, ok in CHECK)
say(f'all {len(rows)} heptahedra: D = 0 exactly: {allzero}')
say(f'MUST-FAIL control, cut at 1/4: nonzero for every piece whose uncut tetrahedron is nonzero: {qfail}'
    f' (uncut tetrahedron zero, all angles rational multiples of pi, any cut gives zero: {rat})')
say(f'piece + point reflection = parallelepiped of Dehn zero, all: {par}')
say(f'uncut centre tetrahedra with D = 0: {sum(r["uncut_zero"] for r in rows)} of {len(rows)}')
json.dump(rows, open(os.path.join(RES, 'heptahedra-rows.json'), 'w'), indent=1)
say('FINAL ' + ('ok' if allzero and qfail and par and geo else 'FAIL'))
