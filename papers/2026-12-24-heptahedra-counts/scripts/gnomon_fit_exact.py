# Closed forms of the whole-shell gnomon counts (31 Dec 2026; with Claude (Anthropic)). Reads gnomon_whole.json (gnomon_whole_exact.py).
# For each count, the exact polynomial in n through the first terms (shell: n = 1, 2, 3, degree 2; figure: n = 0..3, degree 3),
# tested on every further computed term, then written as c*A(n) + B(n) (c = pieces of the body) from two solids and tested on all five.
import json
from fractions import Fraction as Fr
R = json.load(open('gnomon_whole.json'))
def lagr(pts):  # exact coefficients (low to high) of the polynomial through pts
    n = len(pts); co = [Fr(0)] * n
    for i, (xi, yi) in enumerate(pts):
        num = [Fr(1)]; den = Fr(1)
        for j, (xj, _) in enumerate(pts):
            if j == i: continue
            num = [Fr(0)] + num; num = [num[k] - xj * (num[k + 1] if k + 1 < len(num) else 0) for k in range(len(num))]
            den *= xi - xj
        for k in range(len(num)): co[k] += yi * num[k] / den
    return co
def ev(co, x): return sum(c * x ** k for k, c in enumerate(co))
ok = True; out = {}
for part, deg, start in (('shell', 2, 1), ('figure', 3, 0)):
    for key in ('pieces', 'V', 'E', 'F', 'cV', 'cE', 'cF', 'chi'):
        polys = {}
        for nm, d in R.items():
            rows = d['rows']; pts = [(Fr(r['n']), Fr(r[part][key])) for r in rows if r['n'] >= start][:deg + 1]
            co = lagr(pts); miss = [r['n'] for r in rows if r['n'] >= start and ev(co, r['n']) != r[part][key]]
            if miss: ok = False
            polys[nm] = (d['c'], co, miss, len([r for r in rows if r['n'] >= start]))
        names = list(polys); (c1, p1, _, _), (c2, p2, _, _) = polys[names[0]], polys[names[1]]
        A = [(a - b) / (c1 - c2) for a, b in zip(p1, p2)]; B = [a - c1 * x for a, x in zip(p1, A)]
        allc = all(all(polys[nm][1][k] == polys[nm][0] * A[k] + B[k] for k in range(deg + 1)) for nm in names)
        if not allc: ok = False
        zero = {nm: R[nm]['rows'][0][part][key] for nm in names}
        out[f'{part}.{key}'] = dict(A=[str(x) for x in A], B=[str(x) for x in B], all_solids=allc,
                                   misses={nm: polys[nm][2] for nm in names}, tested={nm: polys[nm][3] for nm in names}, n0=zero)
        print(f'{part:6s} {key:6s} c*({", ".join(map(str, A))}) + ({", ".join(map(str, B))})  [low to high]  all five: {allc}',
              ' misses:', {nm[:4]: polys[nm][2] for nm in names}, ' tested:', {nm[:4]: polys[nm][3] for nm in names}, ' n=0:', zero)
json.dump(out, open('gnomon_fit.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
