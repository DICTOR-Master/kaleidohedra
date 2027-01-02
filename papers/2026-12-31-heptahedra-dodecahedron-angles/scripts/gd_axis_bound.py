import json, itertools
from fractions import Fraction as F
from sympy import symbols, Poly, sympify
p, q = symbols('p q')
ne = json.load(open('ne.json'))
def co(e):
    P = Poly(e, p, q); c = {m: int(v) for m, v in P.terms()}
    return (c.get((2,0),0), c.get((1,1),0), c.get((0,2),0))
res = []
grid = [F(k, 4) for k in range(0, 13)]
for x in ne:
    if x['wkind'] != 'axis' or x['flag'] != 'conic': continue
    Rp = [sympify(e) for e in x['Rp']]
    pp, qq, u = x['ex'][0]
    sg = 1 if int(Rp[0].subs({p: pp, q: qq})) * u[0] > 0 else -1
    R = [co(sg * e) for e in Rp]
    B = tuple(sum(r[k] for r in R) for k in range(3))
    best = None
    for lam in itertools.product(grid, repeat=3):
        for mu in grid:
            # M = B - sum lam R - mu*pq ; find max c with M - c(p+q)^2 PSD
            A = B[0] - sum(l * r[0] for l, r in zip(lam, R))
            Bm = B[1] - sum(l * r[1] for l, r in zip(lam, R)) - mu
            C = B[2] - sum(l * r[2] for l, r in zip(lam, R))
            # binary search c in rationals 1/k
            for c in [F(1, k) for k in (1, 2, 3, 4, 6, 8, 12, 16, 24, 32, 48, 64, 100, 200, 400, 1000)]:
                a2, b2, c2 = A - c, Bm - 2 * c, C - c
                if a2 >= 0 and c2 >= 0 and 4 * a2 * c2 >= b2 * b2:
                    if best is None or c > best[0]: best = (c, lam, mu)
                    break
    res.append((x['wall'], x['cone'], best))
    print(x['wall'], x['cone'], R, best)
print('missing', [r for r in res if r[2] is None])
