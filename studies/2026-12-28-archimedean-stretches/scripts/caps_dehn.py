"""Dehn invariant of the cap solids: exact controls of  D(P (+) K) = D(P) + D(K)  (README, Proposition 3) with the Dehn
engine of studies/2026-12-22-dehn-table (copied unchanged to scripts/dehn_engine/), 29 Dec 2026.

Purpose: Proposition 3 gives the Dehn invariant of every cap solid from the table of the solids: three caps (K a flat
triangle, D(K) = 0): D = D(P); four caps (K a regular tetrahedron of edge e): D = D(P) + 6e (x) arccos(1/3).  This script
is the exact computational control of that statement on cap solids at their true size, the exact value for the
rhombicosidodecahedron (the stretch study had it numerically only), and the numerical screen for the two snubs.
 part 1 (sympy, exact): each case computes D(S) from the corners of S alone and compares it with D(P) + D(K).
 part 2 (numbers only, 80 digits): for the snub cube and snub dodecahedron all edges are equal, so D = e (x) (sum of the
   dihedral angles) and D = 0 iff that sum is a rational multiple of pi; PSLQ looks for such a relation for the solid
   (three caps) and for the sum plus 6 arccos(1/3) (four caps).  "No relation" is numerical evidence, not a proof.
usage: python caps_dehn.py OUTDIR [case numbers ...]
"""
import sys, os, json, itertools, time
import sympy as sp
import numpy as np
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, 'dehn_engine'))
sys.path.insert(0, HERE)
import dehn_engine as DE

OUT = sys.argv[1]
ONLY = [int(x) for x in sys.argv[2:]]
s2, s3, s5 = sp.sqrt(2), sp.sqrt(3), sp.sqrt(5)
phi = (1 + s5) / 2
R = sp.Rational
log = open(os.path.join(OUT, 'caps_dehn.log'), 'a' if ONLY else 'w')


def say(*a):
    s = ' '.join(str(x) for x in a)
    print(s, flush=True)
    log.write(s + '\n')
    log.flush()


def cyc(v):
    return [(v[0], v[1], v[2]), (v[1], v[2], v[0]), (v[2], v[0], v[1])]


def signs(v):
    return list({tuple(x * s for x, s in zip(v, sg)) for sg in itertools.product([1, -1], repeat=3)})


def sc(K, t):
    return [tuple(sp.expand(t * x) for x in v) for v in K]


def corners(pts):
    """corners of the hull of exact points: proposed by a float hull, points inside a segment of two others dropped;
    the engine then proves the face structure exactly (a wrong corner list fails its asserts)."""
    pts = list(dict.fromkeys(tuple(sp.expand(x) for x in v) for v in pts))
    X = np.array([[float(x) for x in v] for v in pts])
    idx = sorted(ConvexHull(X).vertices)
    keep = []
    for i in idx:
        mid = False
        for a, b in itertools.combinations([j for j in idx if j != i], 2):
            u, w = X[a] - X[i], X[b] - X[i]
            if np.linalg.norm(np.cross(u, w)) < 1e-9 and u @ w < -1e-9:
                mid = True
                break
        if not mid:
            keep.append(i)
    return [pts[i] for i in keep]


def msum(P, K):
    return corners([tuple(p[k] + q[k] for k in range(3)) for p in P for q in K])


T = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]            # edge 2 sqrt2
Tm = [tuple(-x for x in v) for v in T]
TW = [tuple(sp.Rational(3 * v[k] - 2 * sum(v), 3) for k in range(3)) for v in T]  # T mirrored in the plane x + y + z = 0 (twin)
TRI = [(2, -1, -1), (-1, 2, -1), (-1, -1, 2)]                       # side 3 sqrt2, perpendicular to (1, 1, 1)
C = list(itertools.product([1, -1], repeat=3))                       # edge 2
O = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]  # edge sqrt2
TO = list({w for v in itertools.permutations((0, 1, 2)) for w in signs(v)})   # edge sqrt2
TT = [tuple(a * b for a, b in zip(v, sg)) for v in set(itertools.permutations((3, 1, 1)))
      for sg in itertools.product([1, -1], repeat=3) if sg.count(-1) % 2 == 0]  # edge 2 sqrt2
ICO = list({w for v in signs((0, 1, phi)) for w in cyc(v)})         # edge 2
DOD = C + list({w for v in signs((0, 1 / phi, phi)) for w in cyc(v)})  # edge 2/phi
RID = list({w for b in [(1, 1, phi ** 3), (phi ** 2, phi, 2 * phi), (2 + phi, 0, phi ** 2)] for v in signs(b) for w in cyc(v)})  # edge 2

# (name, P, K at its true size, kind, must_be_zero or None)
cases = [
    ('tetrahedron + 4 caps, K turned the other way (= cuboctahedron, #49)', T, Tm, 4, False),
    ('octahedron + 4 caps (= truncated tetrahedron, #49)', O, sc(T, R(1, 2)), 4, False),
    ('truncated tetrahedron + 4 caps, K turned like the tetrahedron it was cut from (corners towards the triangles)', TT, T, 4, True),
    ('truncated tetrahedron + 4 caps, K turned the other way (corners towards the hexagons; = truncated octahedron)', TT, Tm, 4, True),
    ('truncated tetrahedron + 4 caps, K in twin position (C3v), corner up', TT, TW, 4, True),
    ('truncated tetrahedron + 4 caps, K in twin position (C3v), corner down', TT, [tuple(-x for x in v) for v in TW], 4, True),
    ('CONTROL must be nonzero: truncated tetrahedron + tetrahedron of side 3e/2 (not a cap)', TT, sc(T, R(3, 2)), 4, False),
    ('cube + 3 caps, triangle perpendicular to a 3-fold axis (C3v)', C, sc(TRI, s2 / 3), 3, True),
    ('cube + 4 caps, K inscribed (Td)', C, sc(T, 1 / s2), 4, False),
    ('truncated octahedron + 3 caps, triangle perpendicular to a 3-fold axis (C3v)', TO, sc(TRI, R(1, 3)), 3, True),
    ('truncated octahedron + 4 caps, K inscribed (Td)', TO, sc(T, R(1, 2)), 4, False),
    ('dodecahedron + 3 caps, #49 position', DOD, sc(TRI, s2 / (3 * phi)), 3, False),
    ('icosahedron + 4 caps, K inscribed (#49 position)', ICO, sc(T, 1 / s2), 4, False),
]
out = []
ok_all = True
if not ONLY or 0 in ONLY:
    t0 = time.time()
    dR, kinds = DE.Poly('RID', [tuple(sp.expand(x) for x in v) for v in RID]).dehn()
    st = sorted({k[3] for k in kinds})
    nz = not DE.dvec_is_zero(dR)
    say(f'{"PASS" if nz and st == ["certified"] else "FAIL"} rhombicosidodecahedron (edge 2), exact: D = {dR}; angle relations {st}; nonzero {nz}  [{time.time() - t0:.0f} s]')
    ok_all &= nz and st == ['certified']
    out.append(dict(case='rhombicosidodecahedron, edge 2', D={k: str(v) for k, v in dR.items()}, nonzero=bool(nz), status=st))
for ci, (name, P, K, kind, zero) in enumerate(cases, 1):
    if ONLY and ci not in ONLY:
        continue
    t0 = time.time()
    P = [tuple(sp.sympify(x) for x in v) for v in P]
    K = [tuple(sp.sympify(x) for x in v) for v in K]
    dP, _ = DE.Poly('P', P).dehn()
    dK = DE.Poly('K', K).dehn()[0] if kind == 4 else {}
    S = msum(P, K)
    dS, kinds = DE.Poly('S', S).dehn()
    st = sorted({k[3] for k in kinds})
    want = DE.dvec_add((1, dP), (1, dK))
    eq = DE.dvec_eq(dS, want)
    z = DE.dvec_is_zero(dS)
    # an angle outside span{pi, T, A, B} is taken as a new basis angle (a definition, not a guess); every relation used must be
    # certified.  Equalities and zeros are then exact whether or not the new angle is independent of the others.
    ok = eq and 'NOT-CERTIFIED' not in st and (zero is None or z == zero)
    ok_all &= ok
    say(f'{"PASS" if ok else "FAIL"} {ci}. {name}: {len(S)} corners; D(P) = {dP}; D(K) = {dK}; D(S) = {dS}; '
        f'D(S) = D(P) + D(K): {eq}; zero: {z} (expected {zero}); angle relations {st}  [{time.time() - t0:.0f} s]')
    out.append(dict(case=name, corners=len(S), DP={k: str(v) for k, v in dP.items()}, DK={k: str(v) for k, v in dK.items()},
                    DS={k: str(v) for k, v in dS.items()}, additive=bool(eq), zero=bool(z), expected_zero=zero, status=st))
if not ONLY or 99 in ONLY:
    # part 2: the snubs, numbers only
    import mpmath as mp
    from nf import dot
    import geom
    mp.mp.dps = 90
    Sd = geom.solids()
    for name in ('snub cube', 'snub dodecahedron'):
        sol = Sd[name]
        H = geom.check_solid(name, sol)
        tot = mp.mpf(0)
        for i, j, f1, f2 in H['edges']:
            n1, n2 = H['normals'][f1], H['normals'][f2]
            d = dot(n1, n2)
            c2 = d * d / (dot(n1, n1) * dot(n2, n2))
            tot += mp.acos(-d.sign() * mp.sqrt(c2.val()))
        mp.mp.dps = 80
        r3 = mp.pslq([tot, mp.pi], maxcoeff=10 ** 6, maxsteps=10 ** 6)
        r4 = mp.pslq([tot + 6 * mp.acos(mp.mpf(1) / 3), mp.pi], maxcoeff=10 ** 6, maxsteps=10 ** 6)
        mp.mp.dps = 90
        okn = r3 is None and r4 is None
        ok_all &= okn
        say(f'{"PASS" if okn else "FAIL"} {name} (numbers only): sum of the {len(H["edges"])} dihedral angles = {mp.nstr(tot, 30)}; relation with pi '
            f'(coefficients up to 10^6): {r3}; sum + 6 arccos(1/3): {r4}  -> three caps and four caps not Dehn-zero numerically')
        out.append(dict(case=name + ' (numerical)', angle_sum=mp.nstr(tot, 40), relation_three_caps=r3, relation_four_caps=r4))
fn = os.path.join(OUT, 'caps_dehn.json')
old = json.load(open(fn)) if ONLY and os.path.exists(fn) else []
json.dump(old + out, open(fn, 'w'), indent=1)
say('new basis angles met:', DE.NEWLOG)
say('FINAL ok' if ok_all else 'FINAL FAIL')
