# Real closed form of the limit Fourier coefficients c_k (k = 6, 12, 18, 24), from the exact data of limit_ck.py.
# Purpose: write c_k as an explicit finite combination of 1, ln 2, ln 3, ln 5, ln phi, pi and arguments of numbers of
# Q(sqrt5, sqrt-3), with coefficients in Q(sqrt5) or sqrt3 Q(sqrt5), exactly; then re-evaluate it in rigorous balls
# and compare with the ball of limit_ck.py.
#   beta Log r = Re(beta) ln|r| - Im(beta) Arg r + i(...);  c_k is real (mirror symmetry), so the imaginary parts cancel
#   (checked in balls).  ln|r| = (1/2) ln N(r), N(r) = r conj(r) in Q(sqrt5), factored as 2^a 3^b sqrt5^c phi^d.
# Usage: limit_form.py OUT.json
import sys, json
from fractions import Fraction as Fr
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0])
from limit_ck import *
import sympy
OUT = sys.argv[1]
SQ5 = (Fr(-1), Fr(2))
def kpow(x, e):
    r = (Fr(1), Fr(0))
    if e < 0: x, e = kinv(x), -e
    for _ in range(e): r = kmul(r, x)
    return r
def klog_decomp(N):
    n = Fr(knorm(N)); fa = {}
    for part, sgn in ((n.numerator, 1), (n.denominator, -1)):
        for p, e in sympy.factorint(abs(part)).items(): fa[p] = fa.get(p, 0) + sgn * e
    if any(p not in (2, 3, 5) for p in fa): return None
    a, b, c = fa.get(2, 0) // 2, fa.get(3, 0) // 2, fa.get(5, 0)
    U = kmul(N, kinv(kmul(kmul(kpow((Fr(2), Fr(0)), a), kpow((Fr(3), Fr(0)), b)), kpow(SQ5, c))))
    for d in range(-80, 81):
        if kpow((Fr(0), Fr(1)), d) == U: return dict(ln2=Fr(a), ln3=Fr(b), ln5=Fr(c, 2), lnphi=Fr(d))
    return None
def kstr(x): return '(%s + %s phi)' % (x[0], x[1])
def root_of_unity_arg(r):
    q = lmul(r, linv(lbar(r)))
    for j in range(1, 61):
        if lpow(q, j) == LONE:
            s = int((lball(r).log().imag * j / arb.pi()).mid().floor() + arb(1) / 2) if False else None
            v = lball(r).log().imag * j / arb.pi(); s = round(float(v.mid()))
            assert (v - s).contains(0) and abs(float((v - s).mid())) < 1e-50
            return Fr(s, j)
    return None
out = {}; ARGS = {}
for k in (6, 12, 18, 24):
    Amid, Bmid, Aax, Bax = coefficient(k // 2)
    forms = {}
    for name, A, B in (('M', Amid, Bmid), ('X', Aax, Bax)):
        assert A[1] == K0                                   # algebraic part real (in K)
        terms = {'1': A[0]}; sqrt3_terms = {}               # basis -> coefficient in K ; sqrt3_terms: coefficient times sqrt3
        def addt(dct, b, c):
            dct[b] = kadd(dct.get(b, K0), c)
        for rk, be in B.items():
            if be == LZERO: continue
            r = unkey(rk); p, q = be
            re = ksub(p, kmul((Fr(1, 2), Fr(0)), q))      # Re beta, in K
            imh = kmul((Fr(1, 2), Fr(0)), q)               # Im beta = sqrt3 * imh
            N = lmul(r, lbar(r)); assert N[1] == K0; N = N[0]
            dec = klog_decomp(N)
            if dec is None: addt(terms, 'ln|%s|' % lstr(r), re)
            else:
                for bb, e in dec.items():
                    if e: addt(terms, bb, kmul(re, (e / 2, Fr(0))))     # ln|r| = (1/2) ln N
            ra = root_of_unity_arg(r)
            if ra is None: ARGS["Arg(%s)" % lstr(r)] = r; addt(sqrt3_terms, "Arg(%s)" % lstr(r), kmul(imh, (Fr(-1), Fr(0))))
            else: addt(sqrt3_terms, 'pi', kmul(imh, (-ra, Fr(0))))
        terms = {b: c for b, c in terms.items() if c != K0}; sqrt3_terms = {b: c for b, c in sqrt3_terms.items() if c != K0}
        # ball value of the real form
        def basis_ball(b):
            if b == '1': return arb(1)
            if b == 'ln2': return arb(2).log()
            if b == 'ln3': return arb(3).log()
            if b == 'ln5': return arb(5).log()
            if b == 'lnphi': return PHI.log()
            if b == 'pi': return arb.pi()
            if b.startswith('Arg('):
                return lball(ARGS[b]).log().imag
            return None
        val = arb(0); unresolved = []
        for b, c in terms.items():
            bb = basis_ball(b)
            if bb is None: unresolved.append(b); continue
            val += kball(c) * bb
        for b, c in sqrt3_terms.items():
            if b == 'pi': val += kball(c) * arb(3).sqrt() * arb.pi()
            else: val += kball(c) * arb(3).sqrt() * basis_ball(b)
        forms[name] = dict(terms={b: kstr(c) for b, c in terms.items()}, sqrt3_times={b: kstr(c) for b, c in sqrt3_terms.items()},
                           unresolved=unresolved, ball=val)
    pi2 = arb.pi() ** 2
    ck_form = None
    if not forms['M']['unresolved'] and not forms['X']['unresolved']:
        ck_form = (arb(9) / 2 * forms['M']['ball'] + 9 / pi2 * forms['X']['ball']) / (216 + 108 / pi2)
    ck_ref, _, _ = evaluate(Amid, Bmid, Aax, Bax)
    agree = ck_form is not None and (ck_form - ck_ref.real).contains(0)
    print('k=%d' % k)
    for name in ('M', 'X'):
        f = forms[name]; print('  %s = %s  + sqrt3*[%s]   unresolved: %s   value %s' % (name, ' + '.join('%s*%s' % (c, b) for b, c in f['terms'].items()),
              ' + '.join('%s*%s' % (c, b) for b, c in f['sqrt3_times'].items()), f['unresolved'], f['ball'].str(25)))
    print('  c_k = ((9/2) M + (9/pi^2) X) / (216 + 108/pi^2) = %s ; agrees with limit_ck ball: %s' % (ck_form.str(25) if ck_form is not None else None, agree))
    out[k] = dict(M=dict((a, b) for a, b in forms['M'].items() if a != 'ball'), X=dict((a, b) for a, b in forms['X'].items() if a != 'ball'),
                  M_ball=forms['M']['ball'].str(40, radius=True), X_ball=forms['X']['ball'].str(40, radius=True),
                  c_k=ck_form.str(40, radius=True) if ck_form is not None else None, agrees_with_limit_ck=bool(agree))
json.dump(out, open(OUT, 'w'), indent=1)
print('FINAL done')
