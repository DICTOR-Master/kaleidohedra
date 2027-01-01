# Identity checks for the closed forms of spec.py, to 50 digits against direct numerical integration (1 January 2027).
# Purpose: check, for segment pieces of every build and many k,
#   (Q)  direct quadrature of  int_0^1 exp(i k arg(u a + (1-u) b)) du                       (mpmath, 70 digits)
#   (E)  the elementary closed form (finite sum + one Log; spec.seg)
#   (H)  the Gauss hypergeometric form: with psi the angle from the foot of the perpendicular (distance h),
#        s the signed position along the line,  x = exp(2 i psi),  a = k/2 + 1,
#        int_0^1 ... du = h/(s_a - s_b) e^{i k phi0} (-2i) [G(x_a) - G(x_b)],  G(x) = x^a/a 2F1(2, a; a+1; -x)
#        (G' (x) = x^(a-1) (1+x)^(-2): G is the incomplete beta integral int_0^x t^(a-1) (1+t)^(-2) dt, DLMF 8.17.7 /
#        MathWorld "Incomplete Beta Function" with b = -1 at argument -x; series DLMF 15.2.1).
#   (G)  G(x) against the integral int_0^x t^(a-1) (1+t)^(-2) dt along the straight path, |x| = 1.
#   (R)  for T, O, C the single-formula  c_k = (-1)^(k/N) 2 cot(b) Im[ e^{i(k+2)b} 2F1(2, k/2+1; k/2+2; -e^{2ib}) ] / (k/2+1)
#        against the Fejer-sum closed form and against quadrature of (-1)^(k/N) cot b int_0^b cos(k psi) sec^2 psi dpsi.
# Usage: hyp_check.py OUT.json
import sys, json
sys.path.insert(0, sys.argv[0].rsplit('/', 1)[0])
import spec
from flint import arb, acb
import mpmath as mp
mp.mp.dps = 70
OUT = sys.argv[1]
def tompc(z): return mp.mpc(mp.mpf(z.real.mid().str(80, radius=False)), mp.mpf(z.imag.mid().str(80, radius=False)))
def quad_seg(a, b, k):
    return mp.quad(lambda u: mp.expj(k * mp.arg(u * a + (1 - u) * b)), [0, 0.25, 0.5, 0.75, 1])
def hyp_seg(a, b, k):
    d = b - a; dh = d / abs(d); F = a - mp.re(a * mp.conj(dh)) * dh; h = abs(F); e0 = F / h
    sa, sb = mp.im(a * mp.conj(e0)), mp.im(b * mp.conj(e0))
    A = mp.mpf(k) / 2 + 1
    def G(s):
        psi = mp.atan(s / h); x = mp.expj(2 * psi)
        return mp.expj(2 * A * psi) / A * mp.hyp2f1(2, A, A + 1, -x)     # x^a on the principal branch, |2 psi| < pi
    return h / (sa - sb) * mp.expj(k * mp.arg(e0)) * (-2j) * (G(sa) - G(sb))
def elem_seg(a, b, k):
    ab = acb(arb(mp.nstr(a.real, 75)), arb(mp.nstr(a.imag, 75))); bb = acb(arb(mp.nstr(b.real, 75)), arb(mp.nstr(b.imag, 75)))
    return tompc(spec.seg(ab, bb, k // 2))
out = dict(segments=[], G_integral=[], regular=[])
worst = {'QE': 0, 'QH': 0, 'G': 0, 'R': 0}
for name in 'TOCID':
    N, mk = spec.SOLIDS[name]
    P = mk()
    picks = [P[0], P[-1]] if name in 'ID' else [P[0]]
    for w, a, b in picks:
        a, b = tompc(a), tompc(b)
        for k in sorted({N * j for j in (1, 2, 3, 5, 12) if (N * j) % 2 == 0} | ({N} if N % 2 else set())):
            q = quad_seg(a, b, k); hh = hyp_seg(a, b, k)
            e = elem_seg(a, b, k) if k % 2 == 0 else None
            dQE = float(abs(q - e)) if e is not None else None; dQH = float(abs(q - hh))
            worst['QH'] = max(worst['QH'], dQH)
            if dQE is not None: worst['QE'] = max(worst['QE'], dQE)
            out['segments'].append(dict(solid=name, k=k, quad=mp.nstr(q, 50), hyp=mp.nstr(hh, 50), elem=mp.nstr(e, 50) if e is not None else None,
                                        quad_minus_elem=dQE, quad_minus_hyp=dQH))
            print('%s k=%3d  quad %s  |quad-elem| %s  |quad-2F1| %.1e' % (name, k, mp.nstr(q, 30), ('%.1e' % dQE) if dQE is not None else '-', dQH), flush=True)
# (G): G(x) = int_0^x t^(a-1)(1+t)^(-2) dt on |x| = 1
for A, th in ((2, 1.0), (4, 2.0), (31, 0.7), (61, 2.9), (2.5, 1.3), (30.5, 2.2)):
    x = mp.expj(th); A = mp.mpf(A)
    g = mp.expj(A * th) / A * mp.hyp2f1(2, A, A + 1, -x)
    I = x * mp.quad(lambda t: (t * x) ** (A - 1) / (1 + t * x) ** 2, [0, 0.5, 1])
    worst['G'] = max(worst['G'], float(abs(g - I)))
    out['G_integral'].append(dict(a=str(A), arg_x=th, diff=float(abs(g - I))))
    print('G check a=%s arg x=%s: |2F1 form - integral| %.1e' % (A, th, float(abs(g - I))))
# (R): single-formula for the regular sectors
for name, N in (('T', 3), ('O', 4), ('C', 6)):
    b = mp.pi / N
    for k in range(N, 121, N):
        a = mp.mpf(k) / 2 + 1
        hform = (-1) ** (k // N) * 2 * mp.cot(b) * mp.im(mp.expj((k + 2) * b) * mp.hyp2f1(2, a, a + 1, -mp.expj(2 * b))) / a
        fejer = tompc(acb(spec.c_regular(N, k))).real
        qd = (-1) ** (k // N) * mp.cot(b) * mp.quad(lambda p: mp.cos(k * p) / mp.cos(p) ** 2, mp.linspace(0, b, 8))
        d1, d2 = float(abs(hform - fejer)), float(abs(qd - fejer)); worst['R'] = max(worst['R'], d1, d2)
        out['regular'].append(dict(solid=name, k=k, fejer=mp.nstr(fejer, 50), hyp_minus_fejer=d1, quad_minus_fejer=d2))
    print('%s: single 2F1 formula vs Fejer closed form vs quadrature, k <= 120: max diff %.1e' % (name, worst['R']), flush=True)
out['worst'] = worst
print('worst differences:', worst, ' (50-digit agreement means < 1e-50)')
json.dump(out, open(OUT, 'w'), indent=1)
print('FINAL done')
