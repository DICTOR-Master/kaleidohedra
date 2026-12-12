# Numbers for #54 Version 4 (fourteen stations): exact volumes / I, the golden ratios among all 91 station pairs, the added
# volumes of the 13 steps and their golden forms, step ratios. Exact in Q(sqrt5) (fractions). With Claude (Anthropic).
from fractions import Fraction as F
import itertools, math
class Q:
    def __init__(s, a, b=0): s.a, s.b = F(a), F(b)
    def __add__(s, o): return Q(s.a + o.a, s.b + o.b)
    def __sub__(s, o): return Q(s.a - o.a, s.b - o.b)
    def __mul__(s, o): return Q(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    def inv(s): n = s.a * s.a - 5 * s.b * s.b; return Q(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * o.inv()
    def f(s): return float(s.a) + float(s.b) * 5 ** .5
    def __repr__(s):
        if s.b == 0: return f'{s.a}'
        if s.a == 0: return f'({s.b})√5'
        return f'{s.a} {"+" if s.b > 0 else "−"} ({abs(s.b)})√5'
V = {'I': Q(F(-5, 12), F(5, 12)), 'Cleo star': Q(F(-5, 6), F(5, 6)), 'D′': Q(F(10, 9), F(14, 27)), 'Keystone': Q(F(155, 48), F(19, 48)),
     'ID': Q(F(175, 48), F(79, 48)), 'OG': Q(F(1975, 456), F(895, 456)), 'Dancing Sun': Q(F(45, 8), F(15, 8)), 'rTI': Q(F(-15, 2), F(73, 8)),
     'TI': Q(F(-35, 4), F(39, 4)), 'H': Q(F(-365, 4), F(189, 4)), 'jtI': Q(F(-3465, 38), F(900, 19)), 'RT': Q(-135, F(135, 2)),
     'M': Q(F(145, 12), F(65, 12)), 'I·φ³': Q(F(235, 12), F(35, 4))}
names = list(V)
PHI = Q(F(1, 2), F(1, 2)); PHIi = PHI.inv()
def golden(x):
    """x = q·φ^k with q rational: return (q, k) or None"""
    for k in range(-40, 41):
        y = x
        p = PHIi if k > 0 else PHI
        for _ in range(abs(k)): y = y * p
        if y.b == 0: return (y.a, k)
    return None
VI = V['I']
print('station / I:')
for nm in names:
    r = V[nm] / VI; g = golden(r); print(f'  {nm}: {r!r} ≈ {r.f():.4f}' + (f'   = {g[0]}·φ^{g[1]}' if g else ''))
print('golden ratios among the 91 pairs:')
cnt = 0
for a, b in itertools.combinations(names, 2):
    r = V[b] / V[a]; g = golden(r)
    if g: cnt += 1; print(f'  {b}/{a} = {g[0]}·φ^{g[1]}')
print('count', cnt)
print('steps:')
gs = 0
for a, b in zip(names, names[1:]):
    d = (V[b] - V[a]) / VI; g = golden(d); gs += bool(g)
    print(f'  {a} → {b}: added/I = {d!r} ≈ {d.f():.4f}' + (f'  = {g[0]}·φ^{g[1]}' if g else '') + f'; step ratio ≈ {(V[b] / V[a]).f():.4f}')
print('golden steps', gs, 'of', len(names) - 1)
