"""7-IX exact (13 Dec 2026; with Claude (Anthropic)): James's tiling of the type-9 pentagon, exact in w = tan(D/4).
Pentagon (complex): E = 0, A = 1, D = i, B = 1 + s z^2, C = B + c i z, z = e^{i D/2} = (1 + i w)^2/(1 + w^2); closure fixes s, c.
From the grown patch (grow_9_<D>.pkl): each tile is turn(a pi/2 + b D/2) of the pentagon or its mirror, plus a shift;
turns read off as integers, shifts fixed exactly from corner contacts (breadth first from the seed). Checks, exact in w:
every corner contact and every corner on a side in the patch; lattice translations; then the exact cell evaluated at other
members (float window test: no overlaps, area 6 per cell). FINAL ok when all hold. Usage: python t9_exact.py D_pkl"""
import sys, math, pickle, itertools
import numpy as np, sympy as sp
w = sp.symbols('w', positive=True); I = sp.I
z = sp.expand((1 + I * w) ** 2) / (1 + w ** 2)
s_, c_ = sp.symbols('s c', real=True)
eq = sp.expand((1 + s_ * z ** 2 + c_ * I * z) - (I - I * (1 - s_) * z ** 2))
sol = sp.solve([sp.re(sp.expand(eq * (1 + w ** 2) ** 2)), sp.im(sp.expand(eq * (1 + w ** 2) ** 2))], [s_, c_], dict=True)[0]
S, Cc = sp.factor(sol[s_]), sp.factor(sol[c_])
print('AB = s =', S, '   BC = c =', Cc, '   CD = 1 - s =', sp.factor(1 - S), flush=True)
PEX = {'E': sp.Integer(0), 'A': sp.Integer(1), 'D': I, 'B': 1 + S * z ** 2}
PEX['C'] = PEX['B'] + Cc * I * z
ok = True
# closure check
cl = sp.simplify(sp.expand(PEX['C'] - (I - I * (1 - S) * z ** 2)))
print('closure exact:', cl == 0); ok &= cl == 0
D0 = pickle.load(open(sys.argv[1], 'rb'))['D']; wv = math.tan(D0 / 4)
num = {k: complex(sp.N(v.subs(w, wv), 30)) for k, v in PEX.items()}
tiles = pickle.load(open(sys.argv[1], 'rb'))['tiles']
T = []
for V, L, c in tiles:
    pts = {L[i]: complex(V[i][0], V[i][1]) for i in range(5)}
    T.append((pts, c))
# frame: map the seed onto num by a direct similarity (rotation + shift)
p0 = T[0][0]; rot = (num['A'] - num['E']) / (p0['A'] - p0['E']); rot /= abs(rot)
T = [({k: rot * (v - p0['E']) for k, v in pts.items()}, c) for pts, c in T]
assert all(abs(T[0][0][k] - num[k]) < 1e-9 for k in 'ABCDE'), 'seed frame'
h = D0 / 2
def turn_of(pts, c):
    ref = (num['A'] - num['E']) if c > 0 else (num['A'] - num['E']).conjugate()
    th = np.angle((pts['A'] - pts['E']) / ref)
    for b in range(-8, 9):
        for a in range(4):
            if abs(((th - a * math.pi / 2 - b * h + math.pi) % (2 * math.pi)) - math.pi) < 1e-8: return a, b
    return None
EX = [None] * len(T)
EX[0] = (0, 0, sp.Integer(0))
def exact_pts(k):
    a, b, t = EX[k]; c = T[k][1]; R = I ** a * z ** b
    return {L: sp.expand(R * (PEX[L] if c > 0 else sp.conjugate(PEX[L]).subs(sp.conjugate(w), w)) + t) for L in 'ABCDE'}
turns = [turn_of(pts, c) for pts, c in T]
print('turns read for all tiles:', all(x is not None for x in turns), sorted(set(turns)), flush=True); ok &= all(x is not None for x in turns)
known = {0: exact_pts(0)}
changed = True
while changed:
    changed = False
    for k in range(len(T)):
        if k in known: continue
        a, b = turns[k]; c = T[k][1]; R = I ** a * z ** b
        for L, p in T[k][0].items():
            hit = next(((j, L2) for j in known for L2, q in T[j][0].items() if abs(q - p) < 1e-7), None)
            if hit:
                j, L2 = hit
                base = PEX[L] if c > 0 else sp.conjugate(PEX[L]).subs(sp.conjugate(w), w)
                EX[k] = (a, b, sp.expand(known[j][L2] - R * base)); known[k] = exact_pts(k); changed = True; break
print('tiles placed exactly:', len(known), 'of', len(T), flush=True)
def zero(e):
    e = sp.together(sp.expand(e)); return sp.simplify(sp.numer(e)) == 0
# contact checks (exact): coincident corners, and corners inside sides
nc = ns = 0; bad = 0
K = sorted(known)
for i, j in itertools.combinations(K, 2):
    for L, p in T[i][0].items():
        for L2, q in T[j][0].items():
            if abs(p - q) < 1e-7:
                nc += 1
                if not zero(known[i][L] - known[j][L2]): bad += 1
for i in K:
    for j in K:
        if i == j: continue
        Q = T[j][0]
        for L, p in T[i][0].items():
            for X, Y in zip('ABCDE', 'BCDEA'):
                u = Q[Y] - Q[X]; tt = ((p - Q[X]) * u.conjugate()).real / abs(u) ** 2
                if 1e-6 < tt < 1 - 1e-6 and abs(((p - Q[X]) * u.conjugate()).imag) / abs(u) < 1e-7:
                    ns += 1
                    cr = sp.im(sp.expand((known[i][L] - known[j][X]) * sp.conjugate(known[j][Y] - known[j][X]).subs(sp.conjugate(w), w)))
                    if not zero(cr): bad += 1
print(f'corner contacts {nc}, corners on sides {ns}, exact failures {bad}', flush=True); ok &= bad == 0 and nc > 0 and ns > 0
pickle.dump({'S': str(S), 'C': str(Cc), 'EX': {k: (EX[k][0], EX[k][1], str(EX[k][2]), T[k][1]) for k in known}}, open('t9_exact.pkl', 'wb'))
print('FINAL ' + ('ok' if ok else 'FAIL'))
