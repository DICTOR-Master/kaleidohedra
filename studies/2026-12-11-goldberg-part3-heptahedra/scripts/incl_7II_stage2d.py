"""Inclined 7-II off the glide axes, stage 2d: the exceptional members of target type 2. For one labelling, the polynomials in the
member parameters alone where stage 2c's generic argument can fail: (a) factors of Res_q(F1, F2) (after the shared factor) free of q, r;
(b) the square factors of the discriminants of the factors quadratic in r; (c) the denominators of r0 and q0 of the linear factors and the
leading coefficients in q of F1, F2. For each such phi: does phi = 0 meet the open convex region of the normal form? Exact test of a
sample: phi restricted to random rational lines through convex members, exact real roots, convexity at the root (exact algebraic). A
phi that meets it goes to an exact member test on its zero set (stage 2e). With Claude (Anthropic). Usage: incl_7II_stage2d.py LAB N"""
import sys, time, random, sympy as sp, flint
import incl_exact as X
from incl_7II_stage2 import raw2, labq, convex, area2, a2, b1, b2, l
q, r = X.q, X.r; R_ = sp.Rational
lab = tuple(int(x) for x in sys.argv[1].split(",")); N = int(sys.argv[2]) if len(sys.argv) > 2 else 0; t0 = time.time()
Q = labq(raw2(a2, b1, b2, l), lab)
F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q)) if sp.expand(f) != 0]
g = sp.gcd(F[0], F[1])
if g.has(q) or g.has(r): F = [sp.cancel(f / g) for f in F]
V = ('q', 'r', 'a2', 'b1', 'b2', 'l'); ctx = flint.fmpz_mpoly_ctx.get(V, 'lex'); SY = [q, r, a2, b1, b2, l]; loc = dict(zip(V, SY))
def conv(f):
    f = sp.together(f).as_numer_denom()[0]; P = sp.Poly(sp.expand(f), *SY)
    return ctx.from_dict({tuple(int(e) for e in m): int(c) for m, c in zip(P.monoms(), P.coeffs())})
back = lambda h: sp.sympify(str(h).replace('^', '**'), locals=loc)
PHI = {}
def add(h, why):
    for f, _ in sp.factor_list(sp.expand(h))[1]:
        if f.has(q) or f.has(r) or not f.free_symbols: continue
        k = sp.srepr(sp.Poly(f, a2, b1, b2, l).monic().as_expr()); PHI.setdefault(k, (f, set()))[1].add(why)
Rf = conv(F[0]).resultant(conv(F[1]), 'q')
for h, e in Rf.factor()[1]:
    hs = back(h)
    if not hs.has(r): add(hs, 'Res factor'); continue
    d = sp.degree(hs, r)
    if d == 2:
        D = back(h.discriminant('r')); add(D, 'discriminant')
    add(sp.Poly(hs, r).LC(), 'leading coeff in r')
for f in F: add(sp.Poly(f, q).LC(), 'leading coeff in q')
print(f'lab {lab}: {len(PHI)} exceptional polynomials ({time.time()-t0:.0f} s)', flush=True)
rnd = random.Random(7); mem = []
while len(mem) < N:
    m = (R_(rnd.randint(1, 60), 20), R_(rnd.randint(-40, 40), 20), R_(rnd.randint(1, 100), 20), R_(rnd.randint(1, 19), 20))
    P = raw2(*m)
    if convex(P) and area2(P) > 0: mem.append(m)
tt = sp.Symbol('tt'); meets = 0
for k, (f, why) in PHI.items():
    hit = None
    for m in mem:
        d = (R_(rnd.randint(-9, 9), 7), R_(rnd.randint(-9, 9), 7), R_(rnd.randint(-9, 9), 7), R_(rnd.randint(-9, 9), 7))
        sub = {a2: m[0] + tt*d[0], b1: m[1] + tt*d[1], b2: m[2] + tt*d[2], l: m[3] + tt*d[3]}
        pl = sp.Poly(sp.expand(f.subs(sub)), tt)
        if pl.degree() < 1: continue
        for x in pl.real_roots():
            xv = sp.N(x, 50); mv = [sp.N(v.subs(tt, xv), 50) for v in sub.values()]
            if convex(raw2(*mv)) and area2(raw2(*mv)) > 0: hit = [sp.N(v, 8) for v in mv]; break
        if hit: break
    meets += bool(hit)
    print(f'  phi (degree {sp.Poly(f, a2, b1, b2, l).total_degree()}, {", ".join(sorted(why))}): ' + (f'MEETS the convex region, e.g. {hit}' if hit else f'no convex point on {N} lines') + f'  {str(f)[:120]}', flush=True)
print(f'FINAL ok (lab {lab}: {len(PHI)} polynomials, {meets} meet the convex region; {time.time()-t0:.0f} s)')
