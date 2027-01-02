# Content law data: per cone, T_l(planeV x y) = f_l N(theta) + Tr(nu_l conj(theta) x) (rational f, nu), rank of the 3 rows,
# and beta != 0 (so beta*y = theta - alpha*x). Exact.
import sys, json, math, random
from fractions import Fraction as F
exec(open('gen_cusp.py').read().split("def solve(A, b):")[0])
def solve(A, b):
    n = len(A); A = [row[:] + [b[i]] for i, row in enumerate(A)]
    for c in range(n):
        p = next(r for r in range(c, n) if A[r][c] != 0); A[c], A[p] = A[p], A[c]
        for r in range(n):
            if r != c and A[r][c] != 0:
                f = A[r][c] / A[c][c]; A[r] = [a - f*bb for a, bb in zip(A[r], A[c])]
    return [A[i][n] / A[i][i] for i in range(n)]
random.seed(7); out = {}; okall = True
for j in midI:
    al, be, _ = FORMS[j]
    assert be != [0, 0]
    rows = {0: [], 1: [], 2: []}; X = []
    samples = [[random.randint(-9, 9) for _ in range(4)] for _ in range(12)]
    for z in samples:
        v = pv(*z); th = thraw(j, v); x = v[0]; w = km(kc(th), x)
        X.append([kn(th), ktr(w), ktr(km((F(0), F(1)), w))])
        T = Tvec(PB[j], v)
        for l in range(3): rows[l].append(F(T[l]))
    fits = []
    for l in range(3):
        while True:
            idx = random.sample(range(12), 3)
            try: sol = solve([X[k] for k in idx], [rows[l][k] for k in idx]); break
            except StopIteration: pass
        okall &= all(sum(a*s for a, s in zip(X[k], sol)) == rows[l][k] for k in range(12))
        fits.append(sol)
    det = (fits[0][0]*(fits[1][1]*fits[2][2]-fits[1][2]*fits[2][1]) - fits[0][1]*(fits[1][0]*fits[2][2]-fits[1][2]*fits[2][0]) + fits[0][2]*(fits[1][0]*fits[2][1]-fits[1][1]*fits[2][0]))
    out[j] = {'fits': [[str(x) for x in f] for f in fits], 'det': str(det)}
    if det == 0: okall = False
print('all 48 fits exact and rank 3:', okall)
print('cone 0:', out[0])
json.dump(out, open('contentfit.json', 'w'))
