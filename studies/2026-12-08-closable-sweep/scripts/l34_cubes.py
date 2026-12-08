"""L34, second half: #89 also compared the central sections in the A3 direction (1,1,0,0) with the Greater and Lesser Golden Cut
Cubes. Exact field argument: every chord-class section of the 600-cell or 120-cell corners (coordinates in Q(sqrt5)) by the central
hyperplane x1 + x2 = 0 has its corners in Q(sqrt5)^4, so all its squared-distance RATIOS lie in Q(sqrt5). A similar copy of a
Golden Cut Cube must have the same ratios. Here: each Golden Cut Cube has a squared-distance ratio outside Q(sqrt5) (it changes under
sqrt2 -> -sqrt2), so no such section is a Golden Cut Cube, for every chord class (the companion field obstruction of #89, ref. [12],
made explicit for sections). Control that must keep all ratios in Q(sqrt5): the
cube cut at the rational depth 1/3 (ratios rational)."""
import itertools, sympy as sp
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)
r2, r5 = sp.sqrt(2), sp.sqrt(5); ph = (1 + r5) / 2
def ratios(x):
    V = [sp.Matrix(v) for v in itertools.product((1, -1), repeat=3)]
    E = [(a, b) for a, b in itertools.combinations(V, 2) if (a - b).dot(a - b) == 4]
    P = [a + x * (b - a) for a, b in E] + [b + x * (a - b) for a, b in E]
    d = {}
    for p, q in itertools.combinations(P, 2):
        e = sp.radsimp(sp.expand((p - q).dot(p - q)))
        d[sp.N(e, 40)] = e
    vals = [d[k] for k in sorted(d, key=float)]
    m = vals[0]
    return len(P), [sp.radsimp(sp.expand(v / m)) for v in vals]
def outside_Q5(r): return sp.simplify(r.subs(r2, -r2) - r) != 0
for nm, x in (('Greater Golden Cut Cube', ph / (r2 + 2 * ph)), ('Lesser Golden Cut Cube', 1 / (ph * r2 + 2))):
    n, R = ratios(x)
    bad = [r for r in R if outside_Q5(r)]
    chk(f'{nm}: {n} corners, {len(R)} distinct squared distances; ratios outside Q(sqrt5): {len(bad)} (e.g. {bad[0] if bad else None})', n == 24 and len(bad) > 0)
n, R = ratios(sp.Rational(1, 3))
chk(f'control: cube cut at x = 1/3: all {len(R)} ratios in Q(sqrt5) (rational)', not any(outside_Q5(r) for r in R))
print('RESULT: no central A3 section of any chord class of the 600-cell or 120-cell corners is a Golden Cut Cube (field obstruction, exact).')
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
