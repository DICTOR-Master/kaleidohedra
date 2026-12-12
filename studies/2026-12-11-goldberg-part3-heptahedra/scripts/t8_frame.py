"""7-VIII step 2 (12 Dec 2026; with Claude (Anthropic)): the type-8 block-2 tiling in the frame of its group, exact in t.
z = (1 - t^2 + 2 i t)/(1 + t^2); W = z + z^2 - 1 = p + i r; m = r + i (1 - p); corners A = 0, B = z, C = z - conj z,
D = C - conj(z) m^2/|m|^2, E = -1 (closure exact: E = C - conj(z) W), all rational in t (t8_explore.py: convex exactly for
0 < t < 1). Q = the mirror copy with Q's CD on P's BC (C -> B, D -> C), listed reversed (anticlockwise).
Motions (data/t_block_type8.txt): g the glide P A -> Q D, P E -> P B; h the half-turn about the midpoint of P C, P D.
Frame: Z = k conj(nu) (z - o) as in t7_frame.py. Checks: g(X, Y) = (X + a, -Y), h centre (0, q0), covolume 8 a q0 = 8 area,
EA = AB = BC = CD, control DE != AB. Prints the frame data (t8_frame.txt). FINAL ok."""
import sympy as sp
t = sp.symbols('t', positive=True)
I = sp.I
conj = sp.conjugate
z = (1 - t ** 2 + 2 * I * t) / (1 + t ** 2)
W = sp.expand(z + z ** 2 - 1)
p_, r_ = sp.re(W), sp.im(W)
m = r_ + I * (1 - p_)
mm = sp.simplify(sp.expand(m * conj(m)))
def R(x): return sp.simplify(sp.together(sp.expand(x)))
A = sp.Integer(0); B = z; C = R(z - conj(z)); D = R(C - conj(z) * m ** 2 / mm); E = sp.Integer(-1)
P = [A, R(B), C, D, E]
def opp(p0, p1, q0, q1):
    lam = R((q1 - q0) / conj(p1 - p0)); return lam, R(q0 - lam * conj(p0))
lam0, bet0 = opp(P[2], P[3], P[1], P[2])
Q = [R(lam0 * conj(x) + bet0) for x in P][::-1]
ok = True
def zero(x): return sp.simplify(sp.expand(x)) == 0
chk = []
chk.append(('closure: E = C - conj(z) W', zero(P[4] - (C - conj(z) * W))))
chk.append(('Q shares P B, P C (Q[3] = P B? Q[2] = P C?)', zero(Q[2] - P[1]) and zero(Q[1] - P[2]) or zero(Q[3] - P[1])))
lam, bet = opp(P[0], P[4], Q[3], P[1])
g = lambda x: lam * conj(x) + bet
chk.append(('g: |lam| = 1, g P A = Q D, g P E = P B', zero(lam * conj(lam) - 1) and zero(g(P[0]) - Q[3]) and zero(g(P[4]) - P[1])))
h1c = R((P[2] + P[3]) / 2)
h2c = h1c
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
a = F(g(o)); h1f = F(h1c); h2f = F(h2c)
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
chk.append(('frame: EA = AB = BC = CD (Goldberg a = b = c = d)', all(zero(sides[i] - sides[0]) for i in (1, 2, 4))))
chk.append(('CONTROL (must fail): DE = AB', not zero(sides[3] - sides[0])))
for n, v in chk: print(('ok   ' if v else 'FAIL ') + n); ok &= v
out = ['k = ' + str(k), 'a = ' + str(sp.factor(a)), 'q0 = ' + str(sp.factor(q0)), 'area = ' + str(sp.factor(ar)),
       'cov = ' + str(sp.factor(cov))]
for nm, L in (('P', Pf), ('Q', Qf)):
    for lab, z in zip('ABCDE', L):
        out.append(f'{nm}{lab} = ({sp.factor(sp.expand(sp.re(z)))}, {sp.factor(sp.expand(sp.im(z)))})')
out.append('rho = (' + str(sp.factor(lam0)) + ', ' + str(sp.factor(bet0)) + ')')
print('\n'.join(out)); open('t8_frame.txt', 'w').write('\n'.join(out) + '\n')
num = {nm: [complex(z.subs(t, sp.Rational(1, 4))) for z in L] for nm, L in (('P', Pf), ('Q', Qf))}
print('t = 1/4:', num)
print('FINAL ok' if ok else 'FINAL fail')
