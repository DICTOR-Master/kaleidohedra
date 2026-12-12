# 7-II exact chart data (13 Dec 2026; with Claude (Anthropic)). Normal form (t2_normal.py): A = (0, a2), B = (b1, b2),
# D = (-1, -a2), D' = (-2, a2), C = B + l (D' - B), E = g(C); s = half-turn about the midpoint of AB, g(x, y) = (x + 1, -y),
# G = g^-1. Checks EXACTLY (sympy, symbolic in a2, b1, b2, l) every point identity the Lean charts use, and expresses every
# positivity the charts need as a positive multiple of one of P's fifteen edge-side quantities
# T[k][m] = cr2(V_{k+1} - V_k, V_m - V_k) (m not in {k, k+1}), which are > 0 exactly for a strictly convex ccw pentagon.
# Controls: a wrong identity (s(A) = A) and a wrong reduction (Q on the left) must fail. Prints FINAL ok / FINAL fail.
import sympy as sp
a2, b1, b2, l, t = sp.symbols('a2 b1 b2 l t', real=True)
V = lambda x, y: sp.Matrix([x, y])
A, B, D, Dp = V(0, a2), V(b1, b2), V(-1, -a2), V(-2, a2)
C = B + l * (Dp - B)
def g(p): return V(p[0] + 1, -p[1])
def G(p): return V(p[0] - 1, -p[1])
def s(p): return A + B - p
cr2 = lambda u, v: sp.expand(u[0] * v[1] - u[1] * v[0])
E = g(C)
P = [A, B, C, D, E]; N = 'ABCDE'
T = {}
for k in range(5):
    for m in range(5):
        if m not in (k, (k + 1) % 5):
            T[(k, m)] = cr2(P[(k + 1) % 5] - P[k], P[m] - P[k])
ok = True
def eq(name, X, Y):
    global ok
    r = sp.simplify(X - Y) == sp.zeros(2, 1)
    print(('ok   ' if r else 'FAIL ') + name); ok &= r
def red(name, q, expect_pos=True):
    """q (> 0 wanted) as c * T[k][m] with c a positive constant or l, 1 - l, t, 1 - t products"""
    global ok
    q = sp.expand(q)
    for key, Tk in T.items():
        c = sp.factor(sp.cancel(q / Tk))
        if c.free_symbols <= {l, t}:
            # positive on 0 < l < 1, 0 < t < 1?
            pos = all(c.subs({l: lv, t: tv}) > 0 for lv in (sp.Rational(1, 7), sp.Rational(1, 2), sp.Rational(6, 7))
                      for tv in (sp.Rational(1, 9), sp.Rational(1, 2), sp.Rational(8, 9)))
            if pos == expect_pos:
                print(f'ok    {name} = ({c}) * T[{N[key[0]]}{N[(key[0] + 1) % 5]}; {N[key[1]]}]'); return
    print('FAIL  ' + name + ' : ' + str(sp.factor(q))); ok = False
sg = lambda p: s(g(p)); sgg = lambda p: s(g(g(p))); Gs = lambda p: G(s(p))
F = B + (1 - l) * (Dp - B); Q = sg(A)
print('-- point identities')
eq('s(A) = B', s(A), B); eq('s(B) = A', s(B), A)
eq('g(D) = A', g(D), A); eq('g(C) = E', g(C), E); eq('G(A) = D', G(A), D); eq('G(E) = C', G(E), C); eq('G(D) = D\'', G(D), Dp)
eq('sg(D) = B', sg(D), B); eq('sg(C) = s(E)', sg(C), s(E)); eq('sg(E) = F', sg(E), F); eq('sgg(C) = F', sgg(C), F)
eq('sgg(D) = sg(A)', sgg(D), Q); eq('sgg(B) = D\'', sgg(B), Dp); eq('Gs(B) = D', Gs(B), D)
r_ = cr2(g(E) - A, s(C) - A) == 0; print(('ok   ' if r_ else 'FAIL ') + 'corner A: g(E), s(C) on one ray from A (collinear)'); ok &= r_
alpha = sp.factor(sp.cancel((s(C) - A)[0] / (g(E) - A)[0])); print('     s(C) - A = (' + str(alpha) + ') (g(E) - A)')
eq('  check', (s(C) - A) * 1, alpha * (g(E) - A))
xy = V(sp.Symbol('x'), sp.Symbol('y')); eq('Gs = g s g g (on a generic point)', Gs(xy), g(sgg(xy)))
eq('F - D on DE line: g(F) - D = l/(1-l) (E - D)', (g(F) - D) * (1 - l), l * (E - D))
eq('B side: F - B = (1-l)/l (C - B)', (F - B) * l, (1 - l) * (C - B))
print('-- corner A: cones (B-A, E-A) in P, (E-A, gE-A) in g(P), (gE-A, B-A) in s(P)')
red('A1 cr2(B-A, E-A)', cr2(B - A, E - A)); red('A2 cr2(E-A, gE-A)', cr2(E - A, g(E) - A)); red('A3 cr2(gE-A, B-A)', cr2(g(E) - A, B - A))
print('-- corner B: (C-B, A-B) P, (A-B, sE-B) s(P), (sE-B, C-B) sg(P) [its point F on the ray]')
red('B1', cr2(C - B, A - B)); red('B2', cr2(A - B, s(E) - B)); red('B3', cr2(s(E) - B, C - B))
print('-- corner D: (E-D, C-D) P, (C-D, GB-D) G(P), (GB-D, E-D) Gs(P) [its point g(F) on the ray]')
red('D1', cr2(E - D, C - D)); red('D2', cr2(C - D, G(B) - D)); red('D3', cr2(G(B) - D, E - D))
print('-- edge charts (y = (1-t) V_k + t V_k+1): cones (V_k - y, Z - y), (Z - y, V_k+1 - y) in the neighbour')
for name, Vk, Vk1, Z in (('AB, s(P), Z = s(D)', A, B, s(D)), ('CD, G(P), Z = G(B)', C, D, G(B)), ('EA, g(P), Z = g(B)', E, A, g(B))):
    y = (1 - t) * Vk + t * Vk1
    red(name + ' 1', cr2(Vk - y, Z - y)); red(name + ' 2', cr2(Z - y, Vk1 - y))
print('-- line charts: u = X1 - X0; L left (> 0), R right (< 0) for BC; the DE line is its g-image (sides swap)')
red('BC: cr2(D\'-B, D-B) > 0', cr2(Dp - B, D - B)); red('BC: -cr2(D\'-B, Q-B) > 0', -cr2(Dp - B, Q - B))
red('DE: -cr2(D-gB, A-gB) > 0', -cr2(D - g(B), A - g(B))); red('DE: cr2(D-gB, gQ-gB) > 0', cr2(D - g(B), g(Q) - g(B)))
eq('DE line: E = gB + l (D - gB)', E, g(B) + l * (D - g(B))); eq('DE line: gF = gB + (1-l)(D - gB)', g(F), g(B) + (1 - l) * (D - g(B)))
eq('BC line: C = B + l (D\' - B)', C, B + l * (Dp - B))
print('-- membership of the line copies: P has B, C, D; G(P) has C = G(E), D\' = G(D), D = G(A); sg(P) has B, F, Q;')
print('   sgg(P) has F, D\', Q (identities above). DE line: g(P) has gB, E = gC, A = gD; P has E, D, A; gsg(P) has gB, gF, gQ;')
eq('Gs(P) has gF = Gs(C)', Gs(C), g(F)); eq('Gs(D)', Gs(D), g(sgg(D))); eq('Gs(B) = D', Gs(B), D)
print('-- area: P = a2 + b2 (shoelace; the cell of 4 copies = lattice cell 2 x 2(a2 + b2))')
area = sum(cr2(P[k], P[(k + 1) % 5]) for k in range(5)) / 2
r = sp.simplify(area - (a2 + b2)) == 0; print(('ok   ' if r else 'FAIL ') + f'area = {sp.factor(area)}'); ok &= r
print('-- controls (must fail)')
okc = ok
ok = True; eq('CONTROL s(A) = A', s(A), A); c1 = not ok
ok = True; red('CONTROL Q on the left', cr2(Dp - B, Q - B)); c2 = not ok
print('controls failed as they must' if c1 and c2 else 'CONTROL DID NOT FAIL')
ok = okc and c1 and c2
print('FINAL ok' if ok else 'FINAL fail')
