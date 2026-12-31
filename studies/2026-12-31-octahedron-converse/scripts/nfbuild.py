"""Build, EXACTLY, the number field L and the tetrahedron data that nfcorner.py needs, for the octahedra Oct(T) of
Goldberg's tetrahedra at algebraic parameters a (family 3 exceptional parameters and controls), and for tetrahedra
given by dihedral angles k pi / N (the 8-V controls of cyccorner.py).

Output (JSON, ~/octconv/nf/NAME.json): a monic integer polynomial P, an isolating rational interval of the chosen real
root gamma, and, as polynomials in gamma (reduced mod P), for the four outer unit normals nu_1..nu_4 of T:
g_ij = nu_i . nu_j (= -cos alpha_ij = cos of the octahedron angle at the edge between faces i, j), s_ij = sin alpha_ij > 0,
and sqrt(D) > 0 with D = det G[1..3].  These are all nfcorner.py needs (frame of cyccorner.py).

Method.  The field is built as a tower inside PARI: start from Q(a) (the factor of the eliminant of the defining relation
that has exactly one root, by a Sturm count, in the rigorous enclosure of fam3exc.py), then adjoin square roots one at a
time: sqrt(3), sqrt(g_ij^2) (g_ij^2 = (m_i . m_j)^2 / (|m_i|^2 |m_j|^2) from the exact area vectors m_i), sqrt(1 - g_ij^2),
sqrt(D).  A square root is adjoined only if nfroots finds none in the current field (rnfequation; then polredbest, with
the change of variable checked exactly).  The real embedding is carried through the tower: the new root is chosen
among the real roots of the new polynomial (each isolated by a rational interval with Sturm count 1) as one whose image
of the old generator lies (ball arithmetic) inside the old isolating interval; every square root is then given the
positive sign by an exact ball sign.  Finally, for family 3, the defining relation (a sum of octahedron angles = 7 pi/6)
is checked EXACTLY in L by composing rotations, which certifies that a is the exceptional parameter.

Usage: python3 nfbuild.py NAME [NAME ...]   (NAME in CASES below, or 'all')"""
import sys, os, json, time, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from fractions import Fraction
import cypari2
from flint import fmpq_poly, fmpz_poly, arb, ctx
from nffield import Root, fq, pev

PARI = cypari2.Pari()
PARI.allocatemem(2 * 10 ** 9)
PARI('default(realprecision, 200)')
X, Y = PARI('x'), PARI('y')
OUTDIR = os.path.expanduser('~/octconv/nf')

def frac_list(pol):
    pol = PARI.lift(pol)
    if pol == 0: return []
    return [Fraction(str(c)) for c in PARI.Vecrev(pol)]

def to_fmpq(pol): return fmpq_poly([fq(c) for c in frac_list(pol)])

def isolate(P):
    """isolating rational intervals [lo, hi] (Sturm count exactly 1) for every real root of P (PARI pol in y)"""
    out = []
    if PARI.poldegree(P) == 1:
        r = Fraction(str(-PARI.polcoef(P, 0) / PARI.polcoef(P, 1)))
        return [(r - Fraction(1, 10 ** 30), r + Fraction(1, 10 ** 30))]
    rts = PARI.polrootsreal(P, precision=800)
    for rho in rts:
        n = int(PARI.truncate(rho * PARI('10^120')))
        for w in (1, 10 ** 10, 10 ** 30, 10 ** 60):
            lo, hi = Fraction(n - w, 10 ** 120), Fraction(n + w, 10 ** 120)
            if int(PARI.polsturm(P, PARI('[%s, %s]' % (lo, hi)))) == 1 and PARI.subst(P, Y, PARI(str(lo))) != 0 \
                    and PARI.subst(P, Y, PARI(str(hi))) != 0:
                out.append((lo, hi)); break
        else: raise RuntimeError('could not isolate a real root')
    assert len(out) == int(PARI.polsturm(P)), 'real root count mismatch'
    return out

def coeffs(P): return [int(str(c)) for c in PARI.Vecrev(P)]

def ball_in(pol, root, prec):
    t = root.ball(prec); old = ctx.prec; ctx.prec = prec
    b = pev(to_fmpq(pol), t); ctx.prec = old
    return b

def inside(pol, root, lo, hi):
    """is the image of pol (at root) certainly inside (lo, hi)?  True / False (certainly not) by precision doubling"""
    prec = 128
    while prec < 1 << 16:
        b = ball_in(pol, root, prec)
        old = ctx.prec; ctx.prec = prec + 64; L, H = arb(fq(lo)), arb(fq(hi)); ctx.prec = old
        if b > L and b < H: return True
        if b < L or b > H: return False
        prec *= 2
    raise RuntimeError('inside: undecided')

class Tower:
    def __init__(s, P, root):
        s.P, s.root, s.E = P, root, {}
        s.log = []
    def M(s, e): return PARI.Mod(e, s.P)
    def sign(s, e):
        e = PARI.lift(PARI.Mod(e, s.P))
        if e == 0: return 0
        prec = 128
        while True:
            b = ball_in(e, s.root, prec)
            if b > 0: return 1
            if b < 0: return -1
            prec *= 2
    def f(s, e): return float(ball_in(PARI.lift(PARI.Mod(e, s.P)), s.root, 128).mid())
    def deg(s): return int(PARI.poldegree(s.P))
    def sqrt(s, q, label):
        """a positive square root of q (q > 0 at the embedding, or q = 0) in the field, adjoining it if needed"""
        q = s.M(q); qp = PARI.lift(q)
        sg = s.sign(qp); assert sg >= 0, 'sqrt of a negative number: ' + label
        if sg == 0: return s.M(0)
        rts = PARI.nfroots(s.P, X ** 2 - qp)
        if len(rts) > 0:
            r = s.M(PARI.lift(rts[0]))
            assert r * r == q
            if s.sign(r) < 0: r = -r
            s.log.append('%s: already in the field (degree %d)' % (label, s.deg()))
            return r
        R = PARI.rnfequation(s.P, X ** 2 - qp, 1)
        P2, al, k = R[0], PARI.lift(R[1]), R[2]
        beta = X - k * al
        assert PARI.Mod(beta ** 2 - PARI.subst(qp, Y, al), P2) == 0
        red = PARI.polredbest(P2, 1); P3, t = red[0], PARI.lift(red[1])
        assert PARI.Mod(PARI.subst(P2, X, t), P3) == 0
        al3 = PARI.lift(PARI.Mod(PARI.subst(al, X, t), P3)); be3 = PARI.lift(PARI.Mod(PARI.subst(beta, X, t), P3))
        P3y, al3y, be3y = PARI.subst(P3, X, Y), PARI.subst(al3, X, Y), PARI.subst(be3, X, Y)
        old = s.root; cand = []
        for lo, hi in isolate(P3y):
            r = Root(coeffs(P3y), lo, hi)
            if inside(al3y, r, old.lo, old.hi): cand.append(r)
        assert cand, 'no real root restricting to the chosen embedding'
        for nm in list(s.E):
            s.E[nm] = PARI.Mod(PARI.subst(PARI.lift(s.E[nm]), Y, al3y), P3y)
        s.P, s.root = P3y, cand[0]
        b = s.M(be3y); assert b * b == PARI.Mod(PARI.subst(qp, Y, al3y), P3y)
        if s.sign(b) < 0: b = -b
        s.log.append('%s: adjoined, degree now %d (%d real embeddings restrict correctly)' % (label, s.deg(), len(cand)))
        return b

# ---------------------------------------------------------------- tetrahedra
FAM = {
    'goldberg1': lambda a, r3: [(0, 0, 0), (1, 0, a), (PARI('1/2'), r3 / 2, 2 * a), (0, 0, 3 * a)],
    'goldberg3': lambda a, r3: [(0, 0, 0), (1, 0, a), (0, 0, 3 * a), (PARI('3/4'), r3 / 4, 3 * a / 2)],
}
def vsub(u, v): return tuple(x - y for x, y in zip(u, v))
def vdot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def vcross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])

def finish(T, info):
    """from E['m*'] (area vectors) or E['g*'] given: g, s, sqrtD; returns the JSON dict"""
    pairs = [(i, j) for i in range(4) for j in range(i + 1, 4)]
    if 'g01' not in T.E:
        for i, j in pairs:
            m = lambda k: tuple(T.E['m%d_%d' % (k, c)] for c in range(3))
            d = vdot(m(i), m(j)); c2 = d * d / (vdot(m(i), m(i)) * vdot(m(j), m(j)))
            r = T.sqrt(c2, 'sqrt(g%d%d^2)' % (i + 1, j + 1))
            d = vdot(m(i), m(j))
            T.E['g%d%d' % (i, j)] = r if T.sign(d) >= 0 else -r
        for i, j in pairs:
            g = T.E['g%d%d' % (i, j)]
            T.E['s%d%d' % (i, j)] = T.sqrt(1 - g * g, 'sin alpha_%d%d' % (i + 1, j + 1))
    g = lambda i, j: T.M(1) if i == j else T.E['g%d%d' % (min(i, j), max(i, j))]
    D = (g(0, 0) * (g(1, 1) * g(2, 2) - g(1, 2) * g(2, 1)) - g(0, 1) * (g(1, 0) * g(2, 2) - g(1, 2) * g(2, 0))
         + g(0, 2) * (g(1, 0) * g(2, 1) - g(1, 1) * g(2, 0)))
    T.E['sqrtD'] = T.sqrt(D, 'sqrt(D)')
    for i, j in pairs:
        s_ = T.E['s%d%d' % (i, j)]; gg = T.E['g%d%d' % (i, j)]
        assert s_ * s_ + gg * gg == T.M(1) and T.sign(s_) > 0
    info['field_degree'] = T.deg(); info['tower'] = T.log
    info['P'] = coeffs(T.P); info['root'] = [str(T.root.lo), str(T.root.hi)]
    info['el'] = {nm: [str(c) for c in frac_list(v)] for nm, v in T.E.items() if nm[0] in 'gs' or nm in ('a', 'r3')}
    info['angles_deg'] = {'%d%d' % (i + 1, j + 1): math.degrees(math.acos(max(-1, min(1, T.f(T.E['g%d%d' % (i, j)])))))
                          for i, j in pairs}
    return info

def base_from_minpoly(f, lo, hi):
    """Q(a), a the unique root of f (PARI pol in variable a) in [lo, hi] (Sturm count 1)"""
    A = PARI('a')
    assert int(PARI.polsturm(f, PARI('[%s, %s]' % (lo, hi)))) == 1, 'interval does not isolate one root of f'
    n = int(PARI.poldegree(f, A)); lc = PARI.pollead(f, A)
    g = lc ** (n - 1) * PARI.subst(f, A, Y / lc)
    g = PARI.subst(g, Y, Y)
    assert PARI.pollead(g) == 1 and all(PARI.denominator(c) == 1 for c in PARI.Vec(g))
    if n == 1:
        P, aexpr = g, Y / lc
    else:
        red = PARI.polredbest(PARI.subst(g, Y, X), 1); P = PARI.subst(red[0], X, Y)
        t = PARI.subst(PARI.lift(red[1]), X, Y)
        assert PARI.Mod(PARI.subst(g, Y, t), P) == 0
        aexpr = t / lc
    cand = []
    for l, h in isolate(P):
        r = Root(coeffs(P), l, h)
        if inside(PARI.lift(PARI.Mod(aexpr, P)), r, lo, hi): cand.append(r)
    assert cand
    T = Tower(P, cand[0]); T.E['a'] = T.M(aexpr)
    T.log.append('Q(a): degree %d' % T.deg())
    return T

def build_family(fam, f, lo, hi, rel=None):
    T = base_from_minpoly(f, lo, hi)
    T.E['r3'] = T.sqrt(3, 'sqrt3')
    a, r3 = T.E['a'], T.E['r3']
    V = [tuple(T.M(c) for c in v) for v in FAM[fam](a, r3)]
    cen = tuple(sum(v[c] for v in V) / 4 for c in range(3))
    for i in range(4):
        q = [V[j] for j in range(4) if j != i]
        m = tuple(c / 2 for c in vcross(vsub(q[1], q[0]), vsub(q[2], q[0])))
        if T.sign(vdot(m, vsub(q[0], cen))) < 0: m = tuple(-c for c in m)
        for c in range(3): T.E['m%d_%d' % (i, c)] = m[c]
    assert all(sum(T.E['m%d_%d' % (i, c)] for i in range(4)) == T.M(0) for c in range(3))
    info = finish(T, dict(family=fam, minpoly_a=str(f), a_interval=[str(lo), str(hi)]))
    if rel: info['relation'] = check_relation(T, rel)
    return info

def check_relation(T, rel):
    """family 3: identify theta and chi among the octahedron angles, check their defining cosines exactly, then check
    the relation (sum of angles = 7 pi/6) exactly by composing rotations"""
    a, r3 = T.E['a'], T.E['r3']; af = T.f(a)
    th = math.acos(-math.sqrt(3) * af / math.sqrt(4 * af * af + 1)); ch = math.acos(-af / math.sqrt(4 * af * af + 1))
    pairs = [(i, j) for i in range(4) for j in range(i + 1, 4)]
    def find(val):
        c = [p for p in pairs if abs(math.acos(max(-1, min(1, T.f(T.E['g%d%d' % p])))) - val) < 1e-9]
        assert len(c) >= 1; return c[0]
    pt, pc = find(th), find(ch)
    ct, st = T.E['g%d%d' % pt], T.E['s%d%d' % pt]; cc, sc = T.E['g%d%d' % pc], T.E['s%d%d' % pc]
    assert ct * ct * (4 * a * a + 1) == 3 * a * a and T.sign(ct) < 0
    assert cc * cc * (4 * a * a + 1) == a * a and T.sign(cc) < 0
    rot = {'th': (ct, st), 'ch': (cc, sc), '2pi-2th': (ct * ct - st * st, -2 * st * ct), 'pi-ch': (-cc, sc)}
    z = (T.M(1), T.M(0))
    for nm in rel:
        c, s_ = rot[nm]; z = (z[0] * c - z[1] * s_, z[0] * s_ + z[1] * c)
    ok = (z[0] == -r3 / 2) and (z[1] == T.M(PARI('-1/2')))
    assert ok, 'relation does NOT hold exactly'
    return 'EXACT: (cos, sin) of %s = (-sqrt3/2, -1/2), i.e. the sum is 7pi/6 mod 2pi; float sum %.12f deg' % (
        '+'.join(rel), sum({'th': th, 'ch': ch, '2pi-2th': 2 * math.pi - 2 * th, 'pi-ch': math.pi - ch}[n] for n in rel) * 180 / math.pi)

def build_gram(N, tup):
    """tetrahedron with dihedral angles pi k / N, tup = (a12, a34, a13, a24, a14, a23) as in cyccorner.py"""
    M = 4 * N
    P = PARI("Polrev(%s, y)" % [int(c) for c in fmpz_poly.cos_minpoly(M).coeffs()])
    roots = isolate(P); lo, hi = max(roots)          # 2 cos(pi / 2N) is the largest conjugate
    T = Tower(P, Root(coeffs(P), lo, hi))
    Tc = [T.M(2), T.M(Y)]
    for j in range(1, M + 1): Tc.append(T.M(Y) * Tc[j] - Tc[j - 1])
    tj = lambda j: Tc[abs(j) % M]
    kcos = lambda k: tj(2 * k) / 2; ksin = lambda k: tj(N - 2 * k) / 2
    a12, a34, a13, a24, a14, a23 = tup
    for (i, j), t in {(0, 1): a12, (2, 3): a34, (0, 2): a13, (1, 3): a24, (0, 3): a14, (1, 2): a23}.items():
        T.E['g%d%d' % (i, j)] = -kcos(t); T.E['s%d%d' % (i, j)] = ksin(t)
    T.log.append('K = Q(2cos(pi/%d)): degree %d' % (2 * N, T.deg()))
    return finish(T, dict(gram=[N, list(tup)]))

# ---------------------------------------------------------------- exceptional parameters of family 3
REL = {   # relation (octahedron angles summing to 7 pi / 6) and the centre of fam3exc.py's rigorous enclosure of a
    'g3r1': (('th', 'th'), '0.15658560865650771890156722796440821650010662783771170305124'),
    'g3r2': (('2pi-2th', '2pi-2th'), '0.49415480059230259568594369783492831412986215667326991921801'),
    'g3r3': (('2pi-2th', 'ch'), '0.58488970945476890530584087974300696830434642468316764461820'),
    'g3r4': (('2pi-2th', 'pi-ch'), '0.25773733567039612654041350076486972883238283528715849389797'),
    'g3r5': (('ch', 'ch'), '0.30250016685302780455874916336064834744406022821356346991226'),
    'g3r6': (('2pi-2th',) * 3, '1.4572989898125475491923557188268551723708300238737222371475'),
    'g3r7': (('2pi-2th', '2pi-2th', 'pi-ch'), '1.2053370904195095864711091613083039171845781555044938041428'),
    'g3r8': (('2pi-2th', 'pi-ch', 'pi-ch'), '0.89509562094761446004006272128214410969737464962770001847197'),
    'g3r9': (('pi-ch',) * 3, '0.46887771368764605853018816534180498241757519719786019137711'),
}

def relation_minpoly(rel, lo, hi):
    """eliminate S = sqrt(4a^2+1), p = sqrt(a^2+1), q = sqrt(3a^2+1), r = sqrt3 from the relation
    prod exp(i angle) = exp(7 pi i / 6), with exp(i th) = (-r a + i p)/S, exp(i ch) = (-a + i q)/S; return the
    irreducible factor (over Q) of the imaginary-part eliminant with exactly one root in [lo, hi]"""
    a, S, p, q, r = [PARI(v) for v in ('a', 'S', 'p', 'q', 'r')]
    fac = {'th': ((-r * a, p), 1), '2pi-2th': ((r * r * a * a - p * p, 2 * r * a * p), 2),
           'ch': ((-a, q), 1), 'pi-ch': ((a, q), 1)}
    re, im, k = PARI(1), PARI(0), 0
    for nm in rel:
        (u, v), dk = fac[nm]; re, im = re * u - im * v, re * v + im * u; k += dk
    out = []
    for E in (im + S ** k / 2, re + S ** k * r / 2):
        for var, rl in ((p, p * p - a * a - 1), (q, q * q - 3 * a * a - 1), (r, r * r - 3), (S, S * S - 4 * a * a - 1)):
            E = PARI.polresultant(E, rl, var)
        out.append(E)
    Rim, Rre = out
    F = PARI.factor(Rim)[0]
    hits = [f for f in F if PARI.poldegree(f, a) > 0 and int(PARI.polsturm(f, PARI('[%s, %s]' % (lo, hi)))) == 1]
    assert len(hits) == 1, 'factor selection ambiguous: %d' % len(hits)
    f = hits[0]
    return f, PARI.poldegree(Rim, a)

CASES = {}
for nm, (rel, c) in REL.items():
    CASES[nm] = ('rel', rel, c)
CASES['ctl_g3_24'] = ('fam', 'goldberg3', '24*a^2-1', '0.2041241452319315081831070062254909493304956233880558440360', ('th', 'ch'))
CASES['ctl_g1_half'] = ('fam', 'goldberg1', '2*a-1', '0.5', None)
CASES['ctl_V60'] = ('gram', 12, (6, 6, 6, 4, 3, 3))
CASES['ctl_V90'] = ('gram', 12, (6, 6, 4, 4, 4, 4))

def interval(cstr, w=Fraction(1, 10 ** 40)):
    c = Fraction(cstr); return c - w, c + w

def build(nm):
    t0 = time.time(); kind = CASES[nm]
    if kind[0] == 'rel':
        rel, c = kind[1], kind[2]; lo, hi = interval(c)
        f, dR = relation_minpoly(rel, lo, hi)
        info = build_family('goldberg3', f, lo, hi, rel)
        info['eliminant_degree'] = int(dR)
    elif kind[0] == 'fam':
        lo, hi = interval(kind[3]); info = build_family(kind[1], PARI(kind[2]), lo, hi, kind[4])
    else:
        info = build_gram(kind[1], kind[2])
    info['name'] = nm; info['seconds'] = round(time.time() - t0, 1)
    os.makedirs(OUTDIR, exist_ok=True)
    with open(os.path.join(OUTDIR, nm + '.json'), 'w') as fh: json.dump(info, fh, indent=1)
    print('== %s  (%.1fs)' % (nm, time.time() - t0))
    for k in ('family', 'gram', 'minpoly_a', 'a_interval', 'eliminant_degree', 'relation', 'field_degree'):
        if k in info: print('   %s: %s' % (k, info[k]))
    for l in info['tower']: print('   tower:', l)
    print('   octahedron angles (deg) by T face pair:', {k: round(v, 6) for k, v in info['angles_deg'].items()}, flush=True)

if __name__ == '__main__':
    names = sys.argv[1:]
    if names == ['all']: names = list(CASES)
    for nm in names: build(nm)
