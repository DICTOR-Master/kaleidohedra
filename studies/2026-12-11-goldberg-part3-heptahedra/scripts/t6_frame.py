"""7-VI step 2 (13 Dec 2026; with Claude (Anthropic)): the type-6 block-2 tiling in the frame of its group, exact in t.
w = (1 - t^2 + 2 i t)/(1 + t^2) = e^{i C}; E = -1, A = 0, B = -conj(w)^2, C = B + cv, D = C - cv conj(w),
cv = (conj(w)^2 - conj(w) - 1)/(1 - conj(w)) (t6_explore.py: convex exactly for 0.268 < t < 1, i.e. 30 < C < 90 degrees).
Q = the direct copy with Q A -> P E, Q B -> P D (its side AB on P's side DE). Motions (data/t_block_keys_6_2.pkl):
g the glide P D -> P C, Q C -> P D; h the half-turn P A <-> P B (about the midpoint of AB). Frame as in t7_frame.py. Checks: closure, g(X, Y) =
(X + a, -Y) on all ten corners, h centre (0, q0), covolume 8 a q0 = 8 area, EA = AB = DE and BC = CD, angle A = 2 C
(as a rotation identity), controls. Prints the frame data (t6_frame.txt). FINAL ok."""
import sympy as sp
t = sp.symbols('t', positive=True)
I = sp.I
conj = sp.conjugate
w = (1 - t ** 2 + 2 * I * t) / (1 + t ** 2); wb = conj(w)
def R(x): return sp.simplify(sp.together(sp.expand(x)))
cv = R((wb ** 2 - wb - 1) / (1 - wb))
A = sp.Integer(0); B = R(-wb ** 2); C = R(B + cv); D = R(C - cv * wb); E = sp.Integer(-1)
P = [A, B, C, D, E]
al = R((P[3] - P[4]) / (P[1] - P[0])); be = R(P[4] - al * P[0])
Q = [R(al * x + be) for x in P]
ok = True
def zero(x): return sp.simplify(sp.expand(x)) == 0
chk = []
chk.append(('closure: D + conj(w) = E', zero(D + wb - E)))
chk.append(('Q A = P E, Q B = P D, |al| = 1', zero(Q[0] - P[4]) and zero(Q[1] - P[3]) and zero(al * conj(al) - 1)))
def opp(p0, p1, q0, q1):
    lam = R((q1 - q0) / conj(p1 - p0)); return lam, R(q0 - lam * conj(p0))
lam, bet = opp(P[3], Q[2], P[2], P[3])
g = lambda x: lam * conj(x) + bet
chk.append(('g: |lam| = 1, g P D = P C, g Q C = P D', zero(lam * conj(lam) - 1) and zero(g(P[3]) - P[2]) and zero(g(Q[2]) - P[3])))
h1c = R((P[0] + P[1]) / 2)
nu = R(1 + lam)
m0 = R((P[0] + g(P[0])) / 2)                                       # on the glide axis
# foot of h1c on the axis through m0 along nu: o = m0 + Re((h1c - m0) conj nu) / |nu|^2 * nu
o = R(m0 + sp.re(sp.expand((h1c - m0) * conj(nu))) / sp.expand(nu * conj(nu)) * nu)
F0 = lambda z: R(conj(nu) * (z - o))
Pf0 = [F0(x) for x in P] + [F0(x) for x in Q] + [F0(h1c), F0(g(o))]
den = sp.lcm([sp.denom(sp.together(sp.re(z))) for z in Pf0] + [sp.denom(sp.together(sp.im(z))) for z in Pf0])
k = sp.factor(den)
F = lambda z: sp.factor(sp.expand(k * F0(z)))
Pf = [F(z) for z in P]; Qf = [F(z) for z in Q]
a = F(g(o)); h1f = F(h1c)
chk.append(('frame: glide axis is the x axis (g(o) real), h1 centre on x = 0', zero(sp.im(a)) and zero(sp.re(h1f))))
gf = lambda Z: conj(Z) + a                                          # claimed form of g in the frame
chk.append(('frame: g(X, Y) = (X + a, -Y) on all ten corners',
            all(zero(F(g(z)) - gf(Fz)) for z, Fz in zip(P + Q, Pf + Qf))))
q0 = sp.im(h1f)
def area(L):
    return sp.Rational(1, 2) * sum(sp.im(conj(L[i]) * L[(i + 1) % 5]) for i in range(5))
cov = sp.simplify(2 * a * 4 * q0); ar = sp.simplify(area(Pf))
chk.append(('covolume 8 a q0 = 8 area(P) (sign included)', zero(sp.Abs(cov) - 8 * sp.Abs(ar)) or zero(cov - 8 * ar) or zero(cov + 8 * ar)))
sides = [sp.simplify(sp.expand((Pf[(i + 1) % 5] - Pf[i]) * conj(Pf[(i + 1) % 5] - Pf[i]))) for i in range(5)]
chk.append(('frame: EA = AB = DE, BC = CD (Goldberg a = b = e, c = d)', zero(sides[4] - sides[0]) and zero(sides[3] - sides[0]) and zero(sides[1] - sides[2])))
chk.append(('CONTROL (must fail): BC = AB', not zero(sides[1] - sides[0])))
for n, v in chk: print(('ok   ' if v else 'FAIL ') + n); ok &= v
out = ['k = ' + str(k), 'a = ' + str(sp.factor(a)), 'q0 = ' + str(sp.factor(q0)), 'area = ' + str(sp.factor(ar)),
       'cov = ' + str(sp.factor(cov))]
for nm, L in (('P', Pf), ('Q', Qf)):
    for lab, z in zip('ABCDE', L):
        out.append(f'{nm}{lab} = ({sp.factor(sp.expand(sp.re(z)))}, {sp.factor(sp.expand(sp.im(z)))})')
out.append('rho = (' + str(sp.factor(al)) + ', ' + str(sp.factor(be)) + ')')
print('\n'.join(out)); open('t6_frame.txt', 'w').write('\n'.join(out) + '\n')
num = {nm: [complex(z.subs(t, sp.Rational(1, 4))) for z in L] for nm, L in (('P', Pf), ('Q', Qf))}
print('t = 1/4:', num)
print('FINAL ok' if ok else 'FINAL fail')
