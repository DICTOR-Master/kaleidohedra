"""Structure of the distance counts of the five Johnson deltahedra (reads results/terms.json, exact whole numbers only).
(1) quasi-polynomial search: degree <= 2, period 1..12, each residue class fitted exactly (Fractions) on its first three terms
    from n0, checked in sample to NFIT and on the held-out terms NFIT+1..NMAX;
(2) the decompositions of README section 2: J17 = N + A, J51 = R + A - E, J13 = M - delta, J84 = orbits - delta,
    J12 one rational form;
(3) orbit counts of the corners under the symmetry group of the solid (J13), n <= NORB.
Usage: python3 analysis.py <deltahedra study dir> <terms.json> <out.json>
Study 2027-01-01-heptahedra-distance-formulas (DICTO; with Claude, Anthropic)."""
import sys, json, time
from fractions import Fraction as Fr
from math import isqrt
STUDY, TERMS, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
sys.path.insert(0, STUDY + '/scripts')
sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from terms_lib import shell_u_list
T0 = time.time()
D = json.load(open(TERMS))
NMAX = D['_nmax']
NFIT, NORB = 60, 30
CHECKS = []


def check(name, ok, must=True):
    good = bool(ok) == must
    CHECKS.append(dict(name=name, outcome=bool(ok), must_pass=must, as_expected=good))
    print(('ok   ' if good else 'FAIL ') + name + ('' if must else '  [control: fails as it must]' if good else '  [control did not fail]'), flush=True)


def qp_search(seq, n0=1, pmax=12):
    """best quasi-polynomial (deg <= 2, period p): returns list of (p, in-sample misses, held-out misses, held-out range)"""
    res = []
    for p in range(1, pmax + 1):
        polys, okfit = {}, True
        for r in range(p):
            ns = [n for n in range(n0, NFIT + 1) if n % p == r][:3]
            if len(ns) < 3:
                okfit = False
                break
            # Lagrange through three points, exact
            polys[r] = [(x, Fr(seq[x])) for x in ns]
        if not okfit:
            continue

        def ev(n):
            pts = polys[n % p]
            s = Fr(0)
            for i, (xi, yi) in enumerate(pts):
                t = yi
                for j, (xj, _) in enumerate(pts):
                    if j != i:
                        t *= Fr(n - xj, xi - xj)
                s += t
            return s
        used = {x for r in polys for x, _ in polys[r]}
        ins = sum(1 for n in range(n0, NFIT + 1) if n not in used and ev(n) != seq[n])
        nin = sum(1 for n in range(n0, NFIT + 1) if n not in used)
        out = sum(1 for n in range(NFIT + 1, NMAX + 1) if ev(n) != seq[n])
        res.append(dict(period=p, in_sample_checks=nin, in_sample_misses=ins, held_out=[NFIT + 1, NMAX], held_out_misses=out))
    return res


R = {}
NAMES = [k for k in D if not k.startswith('_')]
J12, J13, J84, J51, J17 = NAMES
S = {nm: D[nm]['distances'] for nm in NAMES}
U = [shell_u_list(n) for n in range(NMAX + 1)]

# ---- proved closed forms (README section 2)
A = lambda n: (9 * n * n + 26 * n + 12 + n % 2) // 4 if n >= 1 else 3      # mirror orbits with the special coordinate >= 1
M = lambda n: (9 * n * n + 38 * n + 24 + n % 2) // 4                     # mirror orbits of one cone (24 Dec study)
# direct recounts of A and M from the corner sets (mirror u2 <-> u3, special coordinate u1)
orbA = lambda n: len({(u[0], min(u[1], u[2]), max(u[1], u[2])) for u in U[n] if u[0] >= 1})
orbM = lambda n: len({(u[0], min(u[1], u[2]), max(u[1], u[2])) for u in U[n]})
check('4 A(n) = 9n^2+26n+12+[n odd] exactly, A = orbits of u2<->u3 on cone corners with u1 >= 1, n = 0..%d' % NMAX,
      all(4 * orbA(n) == 9 * n * n + 26 * n + 12 + n % 2 for n in range(NMAX + 1)))
check('4 M(n) = 9n^2+38n+24+[n odd] exactly, M = orbits of u2<->u3 on all cone corners, n = 0..%d' % NMAX,
      all(4 * orbM(n) == 9 * n * n + 38 * n + 24 + n % 2 for n in range(NMAX + 1)))
check('control: 4 A(n) = 9n^2+26n+12 (without [n odd])', all(4 * orbA(n) == 9 * n * n + 26 * n + 12 for n in range(NMAX + 1)), must=False)

# N(n): distinct (Q, s) over the cone's corners (= dist of the icosahedron build, 24 Dec study)
N = [len({(u[0] ** 2 + u[1] ** 2 + u[2] ** 2, sum(u)) for u in U[n]}) for n in range(NMAX + 1)]
I24 = [3, 8, 14, 20, 29, 40, 47, 60, 77, 85, 102, 126, 131, 151, 184, 189, 212, 254, 254, 283, 333]
check('N(n) equals the icosahedron distance terms of the 24 Dec study (n = 0..20)', N[:21] == I24)
# J17 = N + A
check('J17: dist = N(n) + A(n), n = 0..%d' % NMAX, all(S[J17][n] == N[n] + A(n) for n in range(NMAX + 1)))
check('J17 control: dist = N(n) + M(n)', all(S[J17][n] == N[n] + M(n) for n in range(NMAX + 1)), must=False)
# J51: rational class values 6Q + s^2; E = R + A - dist
Rr = [len({6 * (u[0] ** 2 + u[1] ** 2 + u[2] ** 2) + sum(u) ** 2 for u in U[n]}) for n in range(NMAX + 1)]
# class-2 values with u3 >= 1 (u1 here, by the symmetry of the corner set): pairs (6Q + s^2, u1 s)
P51 = [len({(6 * (u[0] ** 2 + u[1] ** 2 + u[2] ** 2) + sum(u) ** 2, u[0] * sum(u)) for u in U[n] if u[0] >= 1}) for n in range(NMAX + 1)]
check('J51: dist = R(n) + P(n) (rational values + values with non-zero sqrt6 part), n = 0..%d' % NMAX, all(S[J51][n] == Rr[n] + P51[n] for n in range(NMAX + 1)))
E51 = [A(n) - P51[n] for n in range(NMAX + 1)]
L51 = [N[n] - Rr[n] for n in range(NMAX + 1)]
check('J51: E(n) = A(n) - P(n) >= 0 and N(n) - R(n) >= 0 for all n', all(e >= 0 for e in E51) and all(x >= 0 for x in L51))
Rdict = dict(J51_rational_R=Rr, J51_P=P51, J51_E=E51, N_minus_R=L51)
nz = [n for n in range(NMAX + 1) if E51[n] or L51[n]]
print('J51: n with E or N-R nonzero (first 30):', nz[:30], flush=True)
print('   n mod 3 of those:', sorted({n % 3 for n in nz}), flush=True)
print('   E:', E51[:40], '\n   N-R:', L51[:40], flush=True)
check('J51 = J17 - E(n) - (N(n) - R(n)) (so Observation 7 of the paper: they agree exactly where E = N - R = 0)',
      all(S[J51][n] == S[J17][n] - E51[n] - L51[n] for n in range(NMAX + 1)))
# J13: delta = M - dist
d13 = [M(n) - S[J13][n] for n in range(NMAX + 1)]
check('J13: delta(n) = M(n) - dist >= 0 for all n', all(x >= 0 for x in d13))
print('J13 delta:', d13, flush=True)
# J12: single rational form 2u1^2 + u2^2 - u2u3 + u3^2 (times 8)
c12 = [len({2 * u[0] ** 2 + u[1] ** 2 - u[1] * u[2] + u[2] ** 2 for u in U[n]}) for n in range(NMAX + 1)]
check('J12: dist = distinct values of 2u1^2 + u2^2 - u2u3 + u3^2 on the cone corners, n = 0..%d' % NMAX, c12 == S[J12])
import math
Rdict['J12_ratio_sqrtlog_over_n2'] = [round(S[J12][n] * math.sqrt(math.log(n)) / n ** 2, 3) for n in (10, 20, 40, 80, 150) if n <= NMAX]
Rdict['J12_ratio_over_n2'] = [round(S[J12][n] / n ** 2, 3) for n in (10, 20, 40, 80, 150) if n <= NMAX]
print('J12 dist/n^2 (display only):', Rdict['J12_ratio_over_n2'], ' * sqrt(log n):', Rdict['J12_ratio_sqrtlog_over_n2'], flush=True)

# ---- orbits of the corners under the symmetry group (J13): the upper bound dist <= orbits, and orbits = M(n)
import solids as SOL
from geometry import symmetry_group
G = json.load(open(STUDY + '/results/geometry.json'))
O10 = [(0, 0, 0), (2, 0, 0), (0, 2, 0), (0, 0, 2), (2, 1, 0), (2, 0, 1), (1, 2, 0), (0, 2, 1), (1, 0, 2), (0, 1, 2)]
orb = {}
for nm, mk in ((J13, SOL.pentagonal_bipyramid),):
    sd = mk()
    perms, _ = symmetry_group(sd['F'], sd['V'])
    faces = [tuple(sorted(f)) for f in G[nm]['faces']]
    oc = []
    for n in range(NORB + 1):
        pts = set()
        for f in faces:
            for u in U[n]:
                pts.add(frozenset((f[i], u[i]) for i in range(3) if u[i]))
        canon = set()
        for p in pts:
            canon.add(min(tuple(sorted((g[v], x) for v, x in p)) for g in perms))
        oc.append(len(canon))
    orb[nm] = oc
    dl = [oc[n] - S[nm][n] for n in range(NORB + 1)]
    print(nm, 'orbits:', oc, '\n   orbits - dist:', dl, flush=True)
    check(nm + ': dist <= orbits of corners under the symmetry group, n <= %d' % NORB, all(x >= 0 for x in dl))
    Rdict[nm + '_orbits'] = oc
check('J13: orbits = M(n) (the cone mirror orbits), n <= %d' % NORB, orb[J13] == [M(n) for n in range(NORB + 1)])
# J84: dist = |K u K'|, K = {(Q, s, u3)}, K' = {(Q, s, s - u3)}; both of size M(n); I(n) = |K n K'|
I84, I84triv = [], []
for n in range(NMAX + 1):
    K = {(u[0] ** 2 + u[1] ** 2 + u[2] ** 2, sum(u), u[2]) for u in U[n]}
    K2 = {(q, s, s - t) for q, s, t in K}
    I84.append(len(K & K2))
    # trivial part: realised by a corner with u1 u2 = 0 (a wall point and its image under a permutation)
    Kw = {(u[0] ** 2 + u[1] ** 2 + u[2] ** 2, sum(u), u[2]) for u in U[n] if u[0] * u[1] == 0}
    I84triv.append(len(Kw & K2))
check('J84: dist = 2 M(n) - I(n), I(n) = |K n K\'|, n = 0..%d' % NMAX, all(S[J84][n] == 2 * M(n) - I84[n] for n in range(NMAX + 1)))
check('J84 control: dist = 2 M(n)', all(S[J84][n] == 2 * M(n) for n in range(NMAX + 1)), must=False)
Rdict['J84_I'] = I84
Rdict['J84_I_trivial'] = I84triv
print('J84 I(n):', I84[:41], '\n   trivial part:', I84triv[:41], '\n   I(n)/n at n = 50, 100, 150 (display):', [round(I84[n] / n, 2) for n in (50, 100, 150) if n <= NMAX], flush=True)
# J51 / J17 (README 2.4): E = N - R = 0 for n not 2 mod 3 (proved), and the explicit collision for n = 3k+2, k >= 1
check('J51: E(n) = N(n) - R(n) = 0 for every n not 2 mod 3, n <= %d (so J51 = J17 there)' % NMAX,
      all(E51[n] == 0 and L51[n] == 0 for n in range(NMAX + 1) if n % 3 != 2))
wit = True
for n in range(5, NMAX + 1, 3):
    k = (n - 2) // 3
    u, v = (0, 2 * (k - 1), 2 * (2 * k + 3)), (4, 2 * k, 2 * (2 * k + 2))
    q = lambda w: w[0] ** 2 + w[1] ** 2 + w[2] ** 2
    wit &= (u in set(U[n])) and (v in set(U[n])) and sum(u) == 2 * n and sum(v) == 2 * n + 4 and 6 * q(u) + sum(u) ** 2 == 6 * q(v) + sum(v) ** 2
check('J51: witness u = 2(0, k-1, 2k+3), v = 2(2, k, 2k+2): corners of levels 2n, 2n+4 with 6Q + s^2 equal, n = 3k+2 = 5..%d' % NMAX, wit)
check('J51: J51(n) < J17(n) for every n = 2 mod 3, 5 <= n <= %d' % NMAX, all(S[J51][n] < S[J17][n] for n in range(5, NMAX + 1, 3)))
check('J13: delta(n) = 0 for every odd n <= %d (observed; not proved)' % NMAX, all(d13[n] == 0 for n in range(1, NMAX + 1, 2)))
# ---- quasi-polynomial search on all five sequences and on the correction terms
QP = {}
for nm in NAMES:
    QP[nm] = qp_search(S[nm])
    best = min(QP[nm], key=lambda r: (r['held_out_misses'], r['in_sample_misses']))
    print('QP %s: best period %d: in-sample misses %d of %d, held-out misses %d of %d' % (nm, best['period'], best['in_sample_misses'], best['in_sample_checks'], best['held_out_misses'], NMAX - NFIT), flush=True)
for key, seq in (('J13 delta', d13), ('J51 E', E51), ('J51 N-R', L51), ('N (icosahedron)', N), ('J51 R', Rr), ('J84 I', I84)):
    QP[key] = qp_search(seq)
    best = min(QP[key], key=lambda r: (r['held_out_misses'], r['in_sample_misses']))
    print('QP %s: best period %d: in-sample misses %d of %d, held-out misses %d of %d' % (key, best['period'], best['in_sample_misses'], best['in_sample_checks'], best['held_out_misses'], NMAX - NFIT), flush=True)
check('control: the search finds A(n) (period 2) with no misses', any(r['held_out_misses'] == 0 and r['in_sample_misses'] == 0 for r in qp_search([A(n) for n in range(NMAX + 1)])))

out = dict(N_icosahedron=N, J13_delta=d13, series=Rdict, qp_search=QP, _checks=CHECKS)
out['_final'] = 'ok' if all(c['as_expected'] for c in CHECKS) else 'FAIL'
json.dump(out, open(OUT, 'w'), indent=1)
print('%d checks; %.1f s; FINAL %s' % (len(CHECKS), time.time() - T0, out['_final']))
