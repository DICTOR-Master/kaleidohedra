"""7-VII step 2 (12 Dec 2026; with Claude (Anthropic)): the type-7 block-2 tiling in the frame of its group, exact in t.
w = c + i s, c = (1 - t^2)/(1 + t^2), s = 2t/(1 + t^2); the corner E uses e q, quadratic in q, so the root N cancels and
every corner is rational in t. Corners A = 0, B = 1, C = 1 + w, D = C - conj w, E = D + e conj(w) q (t7_exact.py).
Q = w (z - C) + B. Motions: h1 half-turn about (P B + Q B)/2, g the glide P A -> P D, P E -> P C (z -> lam conj z + bet).
Frame: Z = k conj(nu) (z - o), nu = 1 + lam along the glide axis, o the foot of h1's centre on the axis, k clearing
denominators. Checks (sympy, exact in t): in the frame g(X, Y) = (X + a, -Y), h1(X, Y) = (-X, 2 q0 - Y); g^2 = (2a, 0),
(h1 g)^2 = (0, 4 q0); the block-2 identities of t7_exact.py; covolume 8 a q0 = 8 area(P) (a lattice cell holds 8 copies);
|P_i P_i+1| equal for EA, AB, BC, CD (Goldberg's a = b = c = d; DE = e free). Prints the frame data for the Lean generator (data/t7_frame.txt). FINAL ok."""
import sympy as sp
t = sp.symbols('t', positive=True)
I = sp.I
c = (1 - t ** 2) / (1 + t ** 2); s = 2 * t / (1 + t ** 2)
w = c + I * s
Nsq = t ** 8 + 12 * t ** 6 + 6 * t ** 4 - 4 * t ** 2 + 1
# q = -(1 - 4t^2 - t^4 + 2 i t (1 - t^2)) / N ; only e q enters: e = -2 (s X + c Y), X = sp - s cp, Y = s sp
qn = -(1 - 4 * t ** 2 - t ** 4 + 2 * I * t * (1 - t ** 2))     # q = qn / N
cpn, spn = sp.re(qn), sp.im(qn)
en = -2 * (s * (spn - s * cpn) + c * s * spn)                     # e = en / N
eq = sp.simplify(en * qn / Nsq)                                    # e q, rational
conj = sp.conjugate
def R(z): return sp.simplify(sp.together(sp.expand(z)))
A = sp.Integer(0); B = sp.Integer(1); C = B + w; D = C - conj(w); E = R(D + eq * conj(w))
P = [A, B, R(C), R(D), E]
Q = [R(w * (z - P[2]) + B) for z in P]
ok = True
def zero(z): return sp.simplify(sp.expand(z)) == 0
chk = []
chk.append(('closure (E = q^2 = qn^2/N^2)', zero(E - qn ** 2 / Nsq)))
chk.append(('Q C = P B, Q D = P A', zero(Q[2] - P[1]) and zero(Q[3] - P[0])))
h1c = R((P[1] + Q[1]) / 2)
chk.append(('h1: P C + Q A = P B + Q B', zero(P[2] + Q[0] - P[1] - Q[1])))
lam = R((P[2] - P[3]) / conj(P[4] - P[0])); bet = R(P[3] - lam * conj(P[0]))
g = lambda z: lam * conj(z) + bet
chk.append(('g: |lam| = 1, g P A = P D, g P E = P C', zero(lam * conj(lam) - 1) and zero(g(P[0]) - P[3]) and zero(g(P[4]) - P[2])))
chk.append(('g: Q D -> P D, Q E -> P E', zero(g(Q[3]) - P[3]) and zero(g(Q[4]) - P[4])))
h2c = R((Q[4] + Q[0]) / 2)
nu = R(1 + lam)
m0 = R((P[0] + g(P[0])) / 2)                                       # on the glide axis
# foot of h1c on the axis through m0 along nu: o = m0 + Re((h1c - m0) conj nu) / |nu|^2 * nu
o = R(m0 + sp.re(sp.expand((h1c - m0) * conj(nu))) / sp.expand(nu * conj(nu)) * nu)
F0 = lambda z: R(conj(nu) * (z - o))
Pf0 = [F0(z) for z in P] + [F0(z) for z in Q] + [F0(h1c), F0(h2c), F0(g(o))]
den = sp.lcm([sp.denom(sp.together(sp.re(z))) for z in Pf0] + [sp.denom(sp.together(sp.im(z))) for z in Pf0])
k = sp.factor(den / (3 * t ** 2 - 1))
F = lambda z: sp.factor(sp.expand(k * F0(z)))
Pf = [F(z) for z in P]; Qf = [F(z) for z in Q]
a = F(g(o)); h1f = F(h1c); h2f = F(h2c)
chk.append(('frame: glide axis is the x axis (g(o) real), h1 centre on x = 0', zero(sp.im(a)) and zero(sp.re(h1f))))
gf = lambda Z: conj(Z) + a                                          # claimed form of g in the frame
chk.append(('frame: g(X, Y) = (X + a, -Y) on all ten corners',
            all(zero(F(g(z)) - gf(Fz)) for z, Fz in zip(P + Q, Pf + Qf))))
q0 = sp.im(h1f)
chk.append(('h2 = h1 g^2: centre h2 = centre h1 + a', zero(h2f - h1f - a) or zero(h2f - h1f + a)))
def area(L):
    return sp.Rational(1, 2) * sum(sp.im(conj(L[i]) * L[(i + 1) % 5]) for i in range(5))
cov = sp.simplify(2 * a * 4 * q0); ar = sp.simplify(area(Pf))
chk.append(('covolume 8 a q0 = 8 area(P) (sign included)', zero(sp.Abs(cov) - 8 * sp.Abs(ar)) or zero(cov - 8 * ar) or zero(cov + 8 * ar)))
sides = [sp.simplify(sp.expand((Pf[(i + 1) % 5] - Pf[i]) * conj(Pf[(i + 1) % 5] - Pf[i]))) for i in range(5)]
chk.append(('frame: EA = AB = BC = CD (Goldberg a = b = c = d)', all(zero(sides[i] - sides[0]) for i in (1, 2, 4))))
chk.append(('CONTROL (must fail): DE = AB', not zero(sides[3] - sides[0])))
for n, v in chk: print(('ok   ' if v else 'FAIL ') + n); ok &= v
out = ['k = ' + str(k), 'a = ' + str(sp.factor(a)), 'q0 = ' + str(sp.factor(q0)), 'area = ' + str(sp.factor(ar)),
       'cov = ' + str(sp.factor(cov))]
for nm, L in (('P', Pf), ('Q', Qf)):
    for lab, z in zip('ABCDE', L):
        out.append(f'{nm}{lab} = ({sp.factor(sp.expand(sp.re(z)))}, {sp.factor(sp.expand(sp.im(z)))})')
out.append('w = (' + str(c) + ', ' + str(s) + ')')
print('\n'.join(out)); open('t7_frame.txt', 'w').write('\n'.join(out) + '\n')
num = {nm: [complex(z.subs(t, sp.Rational(1, 4))) for z in L] for nm, L in (('P', Pf), ('Q', Qf))}
print('t = 1/4:', num)
print('FINAL ok' if ok else 'FINAL fail')
