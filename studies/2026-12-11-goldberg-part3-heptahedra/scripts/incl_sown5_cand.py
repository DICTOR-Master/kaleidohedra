"""7-V own type 5 (0,1): the candidate members. The resultant chain gave h1, h2 in (b1, b2) (h_01_01.txt, h_01_02.txt) with gcd 1,
and Res_b2(h1, h2) = e(b1) of degree 2356 (incl_sown5_pts.py). Here: e's factors over Q in full (Singular); the real roots of each
(python-flint, certified balls); at each real b1 in a window round the convex region, the common real roots b2 of h1(b1, .) and
h2(b1, .) (mpmath, 80 digits); keep the pairs where the pentagon is convex (incl_cad2.convex_at). Survey step: any candidate left goes
to the exact member test; none left means no tilted type-5 member in (0,1) (to be stated exactly before any claim). With Claude
(Anthropic). Usage: incl_sown5_cand.py h1 h2"""
import sys, os, glob, subprocess, time
import mpmath as mp, flint, sympy as sp
mp.mp.dps = 80
flint.ctx.prec = 400
SING = glob.glob(os.path.join(sys.prefix, 'lib/python3*/site-packages/sage_wheels/bin/Singular'))[0]
t0 = time.time(); pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
H = [open(f).read().strip() for f in sys.argv[1:3]]
script = ('ring R = 0, (b1, b2), dp;\npoly h1 = ' + H[0].replace('**', '^') + ';\npoly h2 = ' + H[1].replace('**', '^') + ';\n'
          'poly e = resultant(h1, h2, b2); list f = factorize(e); int i; link l = ":w fac01.txt";\n'
          'for (i = 2; i <= size(f[1]); i++) { write(l, string(f[1][i])); }\nclose(l); quit;\n')
subprocess.run([SING, '-q', '--no-tty'], input=script, capture_output=True, text=True)
B1, B2 = sp.symbols('b1 b2')
facs = [sp.Poly(sp.sympify(L.replace('^', '**')), B1) for L in open('fac01.txt').read().split('\n') if L.strip()]
pr(f'{len(facs)} factors, degrees', [f.degree() for f in facs])
sys.argv = [sys.argv[0], '5']
import incl_cad2 as C
h = [sp.Poly(sp.sympify(x), B1, B2) for x in H]
hb2 = [sp.Poly(x.as_expr().subs({B1: C.b1, B2: C.b2}), C.b1, C.b2) for x in h]
cands, nreal = [], 0
def polish(c, z):                 # Newton steps on the polynomial with coefficients c (highest first), mpmath precision
    z = mp.mpc(z)
    for _ in range(200):
        f = mp.polyval(c, z); df = mp.polyval(c, z, derivative=True)[1]
        if df == 0: break
        dz = f / df; z -= dz
        if abs(dz) < mp.mpf(10) ** -70: break
    return z
def allroots(c):                 # flint isolation; near-repeated roots -> companion-matrix eigenvalues (mpmath), then Newton polish
    while len(c) > 1 and c[0] == 0: c = c[1:]
    if len(c) < 2: return []
    try:
        return [acbmid(z) for z in flint.acb_poly([flint.acb(mp.nstr(x, 90)) for x in reversed(c)]).roots(maxprec=8000)]
    except ValueError:
        n = len(c) - 1; M = mp.zeros(n)
        for j in range(n): M[0, j] = -c[j + 1] / c[0]
        for i in range(1, n): M[i, i - 1] = 1
        return list(mp.eig(M, left=False, right=False))
def acbmid(z): return mp.mpc(mp.mpf(z.real.mid().str(60, radius=False)), mp.mpf(z.imag.mid().str(60, radius=False)))
for f in facs:
    fp = flint.fmpz_poly([int(c) for c in reversed(f.all_coeffs())])
    for z, m in fp.complex_roots():
        if not z.imag.contains(0): continue
        nreal += 1; fc = [mp.mpf(int(c)) for c in f.all_coeffs()]; u = polish(fc, acbmid(z)).real
        if not (-1 < u < 2): continue
        rts = []
        for P in h:
            c = [sum(mp.mpf(int(a)) * u**i for (i, j), a in zip(P.monoms(), P.coeffs()) if j == d) for d in range(P.degree(B2), -1, -1)]
            R = [polish(c, z) for z in allroots(c)]
            rts.append([x.real for x in R if abs(x.imag) < mp.mpf(10)**-20])
        for v in rts[0]:
            if any(abs(v - w) < mp.mpf(10)**-25 for w in rts[1]):
                cv = C.convex_at(sp.Float(str(u), 60), sp.Float(str(v), 60))
                cands.append((mp.nstr(u, 25), mp.nstr(v, 25), cv)); pr('  common root', mp.nstr(u, 20), mp.nstr(v, 20), 'convex' if cv else 'not convex')
pr(f'real roots of e: {nreal}; common real (b1, b2) with b1 in (-1, 2): {len(cands)}; convex: {sum(1 for c in cands if c[2])}')
print('CONVEX CANDIDATES:', [c[:2] for c in cands if c[2]] or 'none')
print('run complete (read by hand)')
