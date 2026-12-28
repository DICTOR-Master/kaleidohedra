"""Independent recount of the chat's pyramid and octahedron counts (29 Dec 2026). Written from the brief's DEFINITIONS, not from its
script: the D solid = tetrahedron c0..c3 (c0 the whole limb) with corners c1, c2, c3 cut a third of the way along every edge from
them; copper sites = corners + the 3 points on the long edges 1 unit (= short edge) from the tip; the turned solid U = point reflection
of D through the centre of its hexagon (the cut face opposite c0). Exact: all coordinates x3 so they are integers. Positions as the
brief's layer rules. Compared with the fitted formulas for n = 1..NMAX. With Claude (Anthropic)."""
import sys
from fractions import Fraction as F
T = [(-3, -3, -3), (3, 3, -3), (3, -3, 3), (-3, 3, 3)]
def add(a, b, s=1): return tuple(x + s * y for x, y in zip(a, b))
def sc(a, k): return tuple(k * x for x in a)
def solid(o, turned):
    c = [add(sc(o, 3), sc(v, 3)) for v in T]                 # x3 coordinates
    corners = {c[0]}
    for i in (1, 2, 3):
        for j in range(4):
            if j != i: corners.add(add(c[i], sc(add(c[j], c[i], -1), F(1, 3))))
    long_pts = {add(c[0], sc(add(c[i], c[0], -1), F(1, 3))) for i in (1, 2, 3)}
    if turned:                                                # point reflection through the hexagon centre
        h = sc(add(add(c[1], c[2]), c[3]), F(1, 3))
        refl = lambda p: add(sc(h, 2), p, -1)
        corners = {refl(p) for p in corners}; long_pts = {refl(p) for p in long_pts}
    norm = lambda S: {tuple(int(x) if F(x).denominator == 1 else F(x) for x in p) for p in S}
    return norm(corners), norm(long_pts)
def tri(n):
    for k in range(n):
        for i in range(k + 1):
            for j in range(k + 1 - i):
                m = k - i - j; o = (-4 * i - 4 * j, -4 * i - 4 * m, -4 * j - 4 * m)
                yield o, True
                if k < n - 1: yield o, False
def sq(n):
    for k in range(n):
        for i in range(k + 1):
            for j in range(k + 1):
                o = (-4 * k + 4 * i + 4 * j, 4 * i - 4 * j, -4 * k); yield o, True; yield o, False
def octa(n):
    m = n - 1; sh = 4 * (m % 2)
    for a in range(-m, m + 1):
        for b in range(-m, m + 1):
            for c in range(-m, m + 1):
                if abs(a) + abs(b) + abs(c) <= m and (a + b + c - m) % 2 == 0:
                    o = (4 * a + sh, 4 * b, 4 * c); yield o, True; yield o, False
def count(gen):
    S = list(gen); C = set(); E = set()
    for o, t in S:
        c, l = solid(o, t); C |= c; E |= c | l
    return len(S), len(C), len(E)
FORM = {'triangular': (tri, lambda n: (n*(n+1)*(2*n+1)//6, (4*n**3+27*n**2+23*n+6)//6, (4*n**3+27*n**2+41*n+6)//6)),
        'square': (sq, lambda n: (n*(n+1)*(2*n+1)//3, (4*n**3+21*n**2+14*n+3)//3, (8*n**3+57*n**2+49*n+6)//6)),
        'octahedron': (octa, lambda n: (2*n*(2*n**2+1)//3, (n+1)*(2*n+1)*(4*n+3)//3, (n+1)*(8*n**2+19*n+3)//3))}
NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 14; bad = 0
for name, (g, f) in FORM.items():
    for n in range(1, NMAX + 1):
        got, want = count(g(n)), f(n); ok = got == want; bad += not ok
        print(name, n, got, 'ok' if ok else f'MISMATCH formula {want}', flush=True)
print('FINAL ok' if bad == 0 else f'FINAL FAIL ({bad} mismatches)')
