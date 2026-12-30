# T3 tie (30 Dec 2026; with Claude (Anthropic)): corner-cut family, T and I. CASE A: members whose two moving angles psi and beta are
# BOTH rational multiples of pi. Complete answer by Mann's theorem on vanishing sums of roots of unity.
#
# From t3_cornercut_TI.py: cos beta = -(Ac cos psi + Bs sin psi), T: Ac = 1/2, Bs = sqrt2/2; I: Ac = (1 - sqrt5)/4, Bs = 1/2.
# With x = e^{i psi}, y = e^{i beta} this is a sum of 8 roots-of-unity terms with rational coefficients:
#   T: 2y + 2/y + x - z8 x - z8^3 x + 1/x + z8/x + z8^3/x = 0          (z8 = e^{i pi/4}; i sqrt2 = z8 + z8^3)
#   I: 2y + 2/y - z5 x - z5^-1 x - z5/x - z5^-1/x - i x + i/x = 0     (z5 = e^{2 pi i/5}; sqrt5 = 1 + 2(z5 + z5^-1))
# MANN (1965, Theorem 1; also Conway-Jones 1976): if sum_{j<=k} a_j w_j = 0 (a_j rational, w_j roots of unity) and no proper sub-sum
# vanishes, then every ratio w_i/w_j is an m-th root of unity, m = product of the primes <= k.
# Any solution splits the 8 terms into blocks (merge equal roots; split into minimal vanishing sub-sums; terms whose merged
# coefficient is 0 form a block of equal roots). In each block of size s every ratio of two terms lies in mu_{m(s)}, and the block
# sums to 0. So for each set partition (no singletons) we get relations x^a y^b in mu_M. Rank 2: the orders of x and y are bounded:
# all such solutions are L-th roots of unity for one computed L, and we test every L-th root x exactly. Rank 1 or 0: the block sums
# do not depend on the free parameter; we test them exactly (polynomial remainder by the cyclotomic polynomial).
# Output: results/t3_mann_TI.out. Run: python t3_mann_TI.py
import sys, time, math, itertools
from functools import reduce
import sympy as sp
import mpmath as mp
mp.mp.dps = 60
T0 = time.time(); FAILS = []
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)
def lcm(a, b): return a * b // math.gcd(a, b)
def mann_m(s): return reduce(lambda a, b: a * b, [p for p in sp.primerange(2, s + 1)], 1)
X = sp.Symbol('X')
CYC = {}
def is_zero_cyc(terms, n):
    """terms: [(rational a, exponent e)] meaning sum a zeta_n^e; exact test via remainder mod Phi_n."""
    if n not in CYC: CYC[n] = sp.Poly(sp.cyclotomic_poly(n, X), X, domain='QQ')
    p = sp.Poly(sum(sp.Rational(a) * X ** (e % n) for a, e in terms), X, domain='QQ')
    return p.rem(CYC[n]).is_zero

# term: (coefficient, exponent k of zeta_N, ex, ey)  meaning coef * zeta_N^k * x^ex * y^ey
SYS = {
  'T': dict(N=8, terms=[(2, 0, 0, 1), (2, 0, 0, -1), (1, 0, 1, 0), (-1, 1, 1, 0), (-1, 3, 1, 0), (1, 0, -1, 0), (1, 1, -1, 0), (1, 3, -1, 0)],
            Ac=mp.mpf(1) / 2, Bs=mp.sqrt(2) / 2, q=3,
            # psi range [psi_sq, pi]: psi_sq = 144.7356... deg (t3_cornercut_TI.out)
            psi_lo=mp.pi - mp.acos(mp.sqrt(mp.mpf(2) / 3))),
  'I': dict(N=20, terms=[(2, 0, 0, 1), (2, 0, 0, -1), (-1, 4, 1, 0), (-1, 16, 1, 0), (-1, 4, -1, 0), (-1, 16, -1, 0), (-1, 5, 1, 0), (1, 5, -1, 0)],
            Ac=(1 - mp.sqrt(5)) / 4, Bs=mp.mpf(1) / 2, q=5, psi_lo=None),
}

def set_partitions(items):
    if not items: yield []; return
    first, rest = items[0], items[1:]
    for p in set_partitions(rest):
        for i in range(len(p)):
            yield p[:i] + [[first] + p[i]] + p[i + 1:]
        yield [[first]] + p

for key, sy in SYS.items():
    print(f"=== {key} ===")
    N, TM = sy['N'], sy['terms']
    # sanity: the sum equals 4 cos beta + 4 (Ac cos psi + Bs sin psi) at random psi, beta
    for psi, beta in [(mp.mpf('2.1'), mp.mpf('0.7')), (mp.mpf('2.9'), mp.mpf('1.3'))]:
        x, y, z = mp.expj(psi), mp.expj(beta), mp.expj(2 * mp.pi / N)
        sm = sum(a * z ** k * x ** ex * y ** ey for a, k, ex, ey in TM)
        tgt = 4 * mp.cos(beta) + 4 * (sy['Ac'] * mp.cos(psi) + sy['Bs'] * mp.sin(psi))
        chk(f"{key}: the 8-term sum = 4 cos beta + 4(Ac cos psi + Bs sin psi) at psi = {psi}", abs(sm - tgt) < mp.mpf(10) ** -50)
    nparts = 0; rank2 = 0; Lx = 1; Ly = 1; families = []; low = {0: 0, 1: 0}
    for P in set_partitions(list(range(8))):
        if any(len(b) == 1 for b in P): continue
        nparts += 1
        rel = []; dead = False
        for b in P:
            m = mann_m(len(b)); M = lcm(m, N)
            a0, k0, x0, y0 = TM[b[0]]
            for j in b[1:]:
                a, k, ex, ey = TM[j]; v = (ex - x0, ey - y0)
                if v == (0, 0):
                    # constant ratio zeta_N^(k - k0) must lie in mu_m
                    if m % (N // math.gcd(N, (k - k0) % N)) != 0: dead = True
                else:
                    rel.append((v, M))
        if dead: continue
        vecs = [v for v, _ in rel]
        rk = sp.Matrix(vecs).rank() if vecs else 0
        if rk == 2:
            rank2 += 1
            bx = 0; by = 0
            for (v1, M1), (v2, M2) in itertools.combinations(rel, 2):
                d = v1[0] * v2[1] - v1[1] * v2[0]
                if d == 0: continue
                B = abs(d) * lcm(M1, M2); bx = math.gcd(bx, B); by = math.gcd(by, B)
            Lx = lcm(Lx, bx); Ly = lcm(Ly, by)
            continue
        low[min(rk, 1)] += 1
        # rank 0 or 1: block sums must vanish for some value of the torsion parameter tau = x^w1 y^w2
        if rk == 0:
            ok = all(is_zero_cyc([(TM[j][0], TM[j][1]) for j in b], N) for b in P)
            if ok: families.append((P, 'rank0'))
            continue
        w = next(v for v in vecs if v != (0, 0)); g = math.gcd(*w); w = (w[0] // g, w[1] // g)
        G = 0
        for v, M in rel:
            kv = v[0] // w[0] if w[0] else v[1] // w[1]
            assert (kv * w[0], kv * w[1]) == v
            G = math.gcd(G, abs(kv) * M)
        n = lcm(N, G)
        for s in range(G):           # tau = zeta_G^s = zeta_n^(s n/G)
            good = True
            for b in P:
                a0, k0, x0, y0 = TM[b[0]]
                tl = []
                for j in b:
                    a, k, ex, ey = TM[j]; v = (ex - x0, ey - y0)
                    kv = 0 if v == (0, 0) else (v[0] // w[0] if w[0] else v[1] // w[1])
                    tl.append((a, (k - k0) * (n // N) + kv * s * (n // G)))
                if not is_zero_cyc(tl, n): good = False; break
            if good: families.append((P, ('rank1', w, s, G)))
    print(f"  set partitions without singletons that pass the constant-ratio test: {nparts} examined; rank 2: {rank2}; rank 1: {low[1]}; rank 0: {low[0]}")
    chk(f"{key}: no partition of rank 0 or 1 has all block sums zero (no one-parameter family of torsion solutions)", not families, families[:3])
    L = lcm(Lx, Ly)
    print(f"  rank-2 partitions: x and y are L-th roots of unity, L = lcm(order bounds) = {L} (x bound {Lx}, y bound {Ly})")
    # finite check: every x = e^{2 pi i j / L}; cos beta determined; is y = e^{i beta} an L-th root of unity? exact confirmation of hits
    sols = []
    for j in range(L):
        psi = 2 * mp.pi * j / L
        cb = -(sy['Ac'] * mp.cos(psi) + sy['Bs'] * mp.sin(psi))
        if abs(cb) > 1 + mp.mpf(10) ** -40: continue
        cb = max(min(cb, mp.mpf(1)), mp.mpf(-1))
        beta = mp.acos(cb)
        for bsign in (1, -1):
            u = bsign * beta * L / (2 * mp.pi); r = mp.nint(u)
            if abs(u - r) < mp.mpf(10) ** -30:
                kk = int(r) % L
                # exact: substitute x = zeta_L^j, y = zeta_L^kk into the 8-term sum, in Q(zeta_n), n = lcm(L, N)
                n = lcm(L, N)
                tl = [(a, k * (n // N) + (ex * j + ey * kk) * (n // L)) for a, k, ex, ey in TM]
                if is_zero_cyc(tl, n): sols.append((sp.Rational(2 * j, L), sp.Rational(2 * kk, L)))
                else: print(f"  near hit not exact: j={j} k={kk}")
            elif abs(u - r) < mp.mpf(10) ** -20:
                print(f"  WARNING unresolved closeness at j={j}")
    sols = sorted(set(sols))
    print(f"  all (psi/pi, beta/pi) with x, y L-th roots of unity solving the equation ({len(sols)}):")
    for p, b in sols: print(f"    psi = {p} pi, beta = {b} pi  ({float(p)*180:.4f}, {float(b)*180:.4f} deg)")
    # restrict to the family: psi in [psi_sq, pi] and beta in (0, pi) the actual angle (beta/pi in (0,1))
    if key == 'T': lo, hi = sy['psi_lo'], mp.pi       # psi from 144.74 deg (square end) to 180 deg (DICTO end)
    else:
        # I: psi from 180 deg (DICTO end) to psi_sq = alpha_sq + delta/2 = 142.62 + 69.09 = 211.72 deg (square end); alpha_sq = the TI
        # hexagon-pentagon angle, delta/2 = the tetrahedron's angle at an outer edge. (t3_cornercut_TI.out prints arccos(cos psi) = 360 - 211.72.)
        lo, hi = mp.pi, mp.acos(-mp.sqrt((5 + 2 * mp.sqrt(5)) / 15)) + mp.acos(-mp.sqrt(5) / 3) / 2
    fam = [(p, b) for p, b in sols if lo - mp.mpf(10) ** -30 <= p * mp.pi <= hi + mp.mpf(10) ** -30 and 0 < b < 1]
    print(f"  psi range of the family [{mp.nstr(mp.degrees(lo), 12)}, {mp.nstr(mp.degrees(hi), 12)}] deg")
    print(f"  in the family: {[(str(p), str(b)) for p, b in fam]}")
    chk(f"{key}: CASE A members of the family = the DICTO end only (psi = pi, beta = pi - 2pi/{sy['q']})",
        fam == [(sp.Integer(1), 1 - sp.Rational(2, sy['q']))])
# CONTROL (must find a family): 2y + 2/y - 2x - 2/x = 0 has the one-parameter family y = x; the same partition test must report it.
ctl = [(2, 0, 0, 1), (2, 0, 0, -1), (-2, 0, 1, 0), (-2, 0, -1, 0)]
found = False
for P in set_partitions(list(range(4))):
    if any(len(b) == 1 for b in P): continue
    vecs = [(ctl[j][2] - ctl[b[0]][2], ctl[j][3] - ctl[b[0]][3]) for b in P for j in b[1:]]
    if sp.Matrix(vecs).rank() == 1:
        w = next(v for v in vecs if v != (0, 0)); g = math.gcd(*w); w = (w[0] // g, w[1] // g)
        for s in range(2):
            if all(is_zero_cyc([(ctl[j][0], ((ctl[j][2] - ctl[b[0]][2]) // w[0] if w[0] else (ctl[j][3] - ctl[b[0]][3]) // w[1]) * s) for j in b], 2) for b in P):
                found = True
chk("CONTROL: the test reports the family y = x of 2y + 2/y - 2x - 2/x = 0 (must be found)", found)
print(f"\nFINAL {'ok' if not FAILS else 'FAIL ' + str(FAILS)}  ({time.time() - T0:.0f} s)")
