# Sonar spectrum of the heptahedra builds: the harmonics c_k of the limit angular measure, every degree k (1 January 2027).
# Purpose: closed formula for c_k at every k for the builds of the tetrahedron, cube, octahedron, icosahedron and
# dodecahedron; rigorous balls for every admissible k <= KMAX; silent degrees; asymptotics c_k ~ -A(k)/k^2.
#
# The limit measure (derivation in ../README.md):
#   T, O, C (regular sectors, N = 3, 4, 6, beta = pi/N): density sec^2(psi)/(2 N tan beta) on each sector,
#   psi measured from the sector's bisector.  Closed form (Fejer-kernel sum, proved by hand, checked here):
#     c_k = (-1)^(k/N) cot(beta) F_k(beta),   F_k(b) = int_0^b cos(k psi) sec^2(psi) dpsi,
#     k = 2m:    (-1)^m F_2m(b)   = tan b - 2 m b - 2 sum_{i=1}^{m-1} (m - i)(-1)^i sin(2 i b)/i
#     k = 2m+1:  (-1)^m F_2m+1(b) = (2m+1) artanh(sin b) + 4 sum_{i=1}^{m} (m - i + 1)(-1)^i sin((2i-1) b)/(2i-1)
#   I, D (middle cones + axis cones): T mu = (9/2) sum_middle arg_*(unif. on projected triangle)
#                                           + (9/pi^2) sum_axis arg_*(unif. on projected segment).
#   A triangle is the signed fan of its edges.  One segment [a, b], k = 2m (formula of the dodecahedron study):
#     I_m(a, b) = int_0^1 (w/conj w)^m du = alpha + beta Log(conj a / conj b),  w = u a + (1 - u) b.
# All values in arb balls (python-flint); angles measured from the projection of a corner next to the axis
# (T, O: a corner of an axis face; C: a face centre; I: a neighbour of the axis corner; D: the study's z-map).
# Usage: spec.py KMAX OUT.json [SOLIDS, default TOCID]   (balls are taken to k = max(KMAX, K0) for each solid)
import sys, json, itertools, math
from math import comb
import flint
from flint import arb, acb, ctx
ctx.prec = 1200
PI = arb.pi(); PHIb = (1 + arb(5).sqrt()) / 2

# ---------------------------------------------------------------- regular sectors: closed form
def F_closed(k, b):
    if k % 2 == 0:
        m = k // 2
        v = b.tan() - 2 * m * b - 2 * sum((arb(m - i) * (-1) ** i * (2 * i * b).sin() / i for i in range(1, m)), arb(0))
        return (-1) ** m * v
    m = (k - 1) // 2
    v = (2 * m + 1) * b.sin().atanh() + 4 * sum((arb(m - i + 1) * (-1) ** i * ((2 * i - 1) * b).sin() / (2 * i - 1) for i in range(1, m + 1)), arb(0))
    return (-1) ** m * v
def c_regular(N, k):
    b = PI / N
    return (-1) ** (k // N) * F_closed(k, b) / b.tan()

# ---------------------------------------------------------------- segment pieces
def seg(a, b, m):
    d = a - b; db = d.conjugate(); lam = d / db; c = b - lam * b.conjugate()
    ab, bb = a.conjugate(), b.conjugate(); ia, ib = 1 / ab, 1 / bb
    lp = [acb(1)]
    for _ in range(m): lp.append(lp[-1] * lam)
    al = lp[m]; cj = c; pa, pb = acb(1), acb(1)
    for j in range(2, m + 1):
        cj *= c; pa *= ia; pb *= ib                      # c^j, conj(a)^(1-j), conj(b)^(1-j)
        al += comb(m, j) * lp[m - j] * cj * (pa - pb) / ((1 - j) * db)
    be = m * lp[m - 1] * c / db
    return al + be * (ab / bb).log()
def ck_pieces(P, k):
    m = k // 2
    return sum((w * seg(a, b, m) for w, a, b in P), acb(0))

def sarg(p):
    # argument in balls, safe near the negative real axis
    return (-p).arg() + PI if float(p.real.mid()) < 0 else p.arg()
def ends(P):
    # jumps of the density f and of f', f'' at the ends of every piece; f = w h sec^2(psi) / L on the segment
    E = []; V = arb(0)
    def g2(t): return 2 + 8 * t * t + 6 * t * t * t * t
    for w, a, b in P:
        if w.contains(0) and abs(float(w.mid())) < 1e-100: continue          # fan edge on a line through the centre: no mass
        d = b - a; L = abs(d); dh = d / L
        F = a - (a * dh.conjugate()).real * dh; h = abs(F); e0 = F / h
        for p, sgn_end in ((a, None), (b, None)):
            s = (p * e0.conjugate()).imag; t = s / h
            f = w * h * (1 + t * t) / L
            E.append([p, s, f, 2 * f * t, 2 * f * (1 + 3 * t * t)])
        lo, hi = (E[-2], E[-1]) if E[-2][1] < E[-1][1] else (E[-1], E[-2])
        lo.append(1); hi.append(-1)
        tl, th_ = lo[1] / h, hi[1] / h
        var = (g2(th_) - 2) + (g2(tl) - 2) if (tl < 0 and th_ > 0) else abs(g2(th_) - g2(tl))
        V += abs(w) * h / L * var         # int |f'''| over the piece
    groups = {}
    for p, s, f, f1, f2, sg in E:
        th = sarg(p); key = round(float(th.mid()) % 6.283185307179586, 9) % round(6.283185307179586, 9)
        g = groups.setdefault(key, [th, arb(0), arb(0), arb(0)])
        g[1] += sg * f; g[2] += sg * f1; g[3] += sg * f2
    return list(groups.values()), V
def asym(G, k):
    A = sum((acb(0, k * th).exp() * d1 for th, d0, d1, d2 in G), acb(0))
    B = sum((acb(0, k * th).exp() * d2 for th, d0, d1, d2 in G), acb(0))
    return A, B   # c_k = -A/k^2 - i B/k^3 + O(k^-4) when the density is continuous

# ---------------------------------------------------------------- geometry (exact coordinates -> balls)
def planeframe(A, u1, u2, origin):
    n1 = sum(x * x for x in u1).sqrt(); n2 = sum(x * x for x in u2).sqrt()
    def P(X): return acb(sum(x * y for x, y in zip(X, u1)) / n1, sum(x * y for x, y in zip(X, u2)) / n2)
    z0 = P(origin); r = z0.conjugate() / abs(z0)
    return lambda X: P(X) * r
def vec(*xs): return [arb(x) if not isinstance(x, arb) else x for x in xs]
def dot(X, Y): return sum(x * y for x, y in zip(X, Y))

def pieces_T():
    V = [vec(1, 1, 1), vec(1, -1, -1), vec(-1, 1, -1), vec(-1, -1, 1)]; A = V[0]
    P = planeframe(A, vec(1, -1, 0), vec(1, 1, -2), V[1])
    return [(arb(1) / 3, P(V[i]), P(V[j])) for i, j in ((1, 2), (2, 3), (3, 1))]
def pieces_O():
    A = vec(1, 0, 0); P = planeframe(A, vec(0, 1, 0), vec(0, 0, 1), vec(0, 1, 0))
    R = [vec(0, 1, 0), vec(0, 0, 1), vec(0, -1, 0), vec(0, 0, -1)]
    return [(arb(1) / 4, P(R[i]), P(R[(i + 1) % 4])) for i in range(4)]
def pieces_C():
    A = vec(1, 1, 1); P = planeframe(A, vec(1, -1, 0), vec(1, 1, -2), vec(1, 0, 0))
    R = [vec(*[s * (i == j) for j in range(3)]) for i in range(3) for s in (1, -1)]
    Z = sorted((P(v) for v in R), key=lambda z: math.atan2(float(z.imag.mid()), float(z.real.mid())) % 6.283185307179586)
    return [(arb(1) / 6, Z[i], Z[(i + 1) % 6]) for i in range(6)]
def ico_vertices():
    V = []
    for s1, s2 in itertools.product((1, -1), repeat=2):
        V += [vec(0, s1, s2 * PHIb), vec(s1, s2 * PHIb, 0), vec(s2 * PHIb, 0, s1)]
    return V
def pieces_I():
    V = ico_vertices(); A = vec(PHIb, 0, 1); mA = [-x for x in A]
    def close(X, Y): return all(abs(float((x - y).mid())) < 1e-30 for x, y in zip(X, Y))
    def d2(X, Y): return float(sum((x - y) * (x - y) for x, y in zip(X, Y)).mid())
    F = [f for f in itertools.combinations(range(12), 3) if all(abs(d2(V[i], V[j]) - 4) < 1e-9 for i, j in itertools.combinations(f, 2))]
    assert len(F) == 20
    P = planeframe(A, vec(-1, 0, PHIb), vec(0, 1, 0), vec(1, PHIb, 0))
    T = 45 + 90 / PI ** 2; Pc = []
    nax = nmid = 0
    for f in F:
        vs = [V[i] for i in f]
        ax = [i for i in range(3) if close(vs[i], A) or close(vs[i], mA)]
        if ax:
            o = [vs[i] for i in range(3) if i not in ax]; Pc.append((9 / PI ** 2 / T, P(o[0]), P(o[1]))); nax += 1
        else:
            z = [P(v) for v in vs]; w = [(z[i].conjugate() * z[(i + 1) % 3]).imag for i in range(3)]; tot = w[0] + w[1] + w[2]
            for i in range(3): Pc.append((arb(9) / 2 / T * w[i] / tot, z[i], z[(i + 1) % 3]))
            nmid += 1
    assert (nax, nmid) == (10, 10)
    return Pc
def pieces_D():
    sys.path.insert(0, __file__.rsplit('/', 1)[0] + '/../../2027-01-01-dodecahedron-sonar/scripts')
    from dgeo import ZC, AXIS
    OM = acb(arb(-1) / 2, arb(3).sqrt() / 2)
    def zb(g): return acb(arb(g[0][0]) + PHIb * g[0][1]) + OM * (arb(g[1][0]) + PHIb * g[1][1])
    T = 216 + 108 / PI ** 2; Pc = []
    for ci in range(60):
        z = [zb(g) for g in ZC[ci]]
        if AXIS[ci]:
            nz = [zb(g) for g in ZC[ci] if g != ((0, 0), (0, 0))]
            assert len(nz) == 2; Pc.append((9 / PI ** 2 / T, nz[0], nz[1]))
        else:
            w = [(z[i].conjugate() * z[(i + 1) % 3]).imag for i in range(3)]; tot = w[0] + w[1] + w[2]
            for i in range(3): Pc.append((arb(9) / 2 / T * w[i] / tot, z[i], z[(i + 1) % 3]))
    return Pc

SOLIDS = dict(T=(3, pieces_T), O=(4, pieces_O), C=(6, pieces_C), I=(10, pieces_I), D=(6, pieces_D))
def main():
    KMAX = int(sys.argv[1]); OUT = sys.argv[2]; ONLY = sys.argv[3] if len(sys.argv) > 3 else 'TOCID'
    res = {}
    for name, (N, mk) in SOLIDS.items():
        if name not in ONLY: continue
        P = mk(); G, Vb = ends(P)
        tot = sum((w for w, a, b in P), arb(0))
        maxjump = max(abs(float(g[1].mid())) for g in G)
        print('%s: %d segment pieces, total mass %s, %d end angles, max |jump of f| %.1e (continuous density)' % (name, len(P), tot.str(10), len(G), maxjump), flush=True)
        degs = sorted(round(float(g[0].mid()) * 180 / 3.141592653589793 % 360, 6) for g in G)
        lattice = all(abs(d * N / 360 - round(d * N / 360)) < 1e-9 for d in degs)
        for g in sorted(G, key=lambda g: float(g[0].mid()) % 6.283185307179586)[:4]:
            print('    angle %s deg: jump f1 %s, jump f2 %s' % ((g[0] * 180 / PI).str(12), g[2].str(15), g[3].str(15)), flush=True)
        print('  end angles (deg): %s ; all multiples of 360/N: %s ; int |f3| <= %s' % (degs, lattice, Vb.str(10)), flush=True)
        # tail: A(k) = A_lat + (off-lattice part, |.| <= off); |B(k)| <= Bb; sign(c_k) = sign(-A_lat) for k > K0
        onlat = [abs(float(g[0].mid()) * N / (2 * 3.141592653589793) - round(float(g[0].mid()) * N / (2 * 3.141592653589793))) < 1e-9 for g in G]
        A_lat = sum((g[2] for g, o in zip(G, onlat) if o), arb(0)); off = sum((abs(g[2]) for g, o in zip(G, onlat) if not o), arb(0))
        Bb = sum((abs(g[3]) for g in G), arb(0)); K0 = (Bb + Vb) / (abs(A_lat) - off)
        kmax = max(KMAX, int(float(K0.upper())) + 1)
        res_tail = dict(A_lattice=A_lat.str(20), off_lattice_jump_f1_bound=off.str(5), B_bound=Bb.str(20), V=Vb.str(20),
                        sign_fixed_for_k_greater_than=K0.str(10), sign_of_c_k_beyond='+' if -A_lat > 0 else '-', balls_checked_to=kmax)
        print('  tail (proved): c_k = -A(k)/k^2 + R, A(k) = %s + (off-lattice <= %s), |R| <= (%s + %s)/k^3: sign(c_k) = %s for k > %s; balls to k = %d'
              % (A_lat.str(12), off.str(3), Bb.str(8), Vb.str(8), res_tail['sign_of_c_k_beyond'], K0.str(8), kmax), flush=True)
        rows = []
        for k in range(N, kmax + 1, N):
            reg = c_regular(N, k) if name in 'TOC' else None
            gen = ck_pieces(P, k) if k % 2 == 0 else None
            val = reg if reg is not None else gen.real
            if reg is not None and gen is not None:
                assert (reg - gen.real).contains(0) and gen.imag.contains(0), (name, k)
            A, B = asym(G, k)
            approx = -A.real / k ** 2 + B.imag / k ** 3
            excl = not val.contains(0)
            rows.append(dict(k=k, c_k=val.str(30, radius=True), excludes_0=excl, sign=(1 if val > 0 else -1) if excl else 0,
                             general_matches_regular=(reg is not None and gen is not None) or None,
                             A_k=A.real.str(15), k2_c_k=(val * k * k).str(12), two_term=approx.str(12)))
            if k <= 60 or k % 60 == 0:
                print('  k=%3d  c_k = %s   k^2 c_k = %s   -A(k) = %s   two-term asym. %s' % (k, val.str(22), (val * k * k).str(8), (-A.real).str(8), approx.str(8)), flush=True)
        sil = [r['k'] for r in rows if not r['excludes_0']]
        print('  silent-degree candidates (ball contains 0), k <= %d: %s' % (kmax, sil), flush=True)
        res[name] = dict(axis_order=N, pieces=len(P), rows=rows, balls_containing_0=sil, tail_general=res_tail, Vbound=Vb.str(20),
                         end_angles=[[g[0].str(20), g[2].str(15), g[3].str(15)] for g in G])
    # rigorous tail bound for T, O, C: |c_k - 2 sec^2(beta)/k^2| <= (8 tan b + 6 tan^3 b)/k^3
    for name, N in (('T', 3), ('O', 4), ('C', 6)):
        if name not in ONLY: continue
        b = PI / N; t = b.tan(); V = 8 * t + 6 * t ** 3; lead = 2 / b.cos() ** 2
        K0 = V / lead
        res[name]['tail'] = dict(lead=lead.str(20), V=V.str(20), positive_for_k_greater_than=K0.str(10))
        print('%s: c_k = 2 sec^2(pi/%d)/k^2 + R, |R| <= %s/k^3 ; c_k > 0 for k > %s' % (name, N, V.str(10), K0.str(8)))
    json.dump(res, open(OUT, 'w'), indent=1)
    print('FINAL done')
if __name__ == "__main__":
    main()
