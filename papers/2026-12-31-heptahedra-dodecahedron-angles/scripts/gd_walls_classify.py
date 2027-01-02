import json, sys
from fractions import Fraction
from math import gcd
from sympy import symbols, Poly, sympify, factor
p, q = symbols('p q')
d = json.load(open(sys.argv[1]))
ne = [x for x in d['pos'] if x.get('hits', 0) > 0]
for x in ne:
    Rp = [sympify(e) for e in x['Rp']]
    u = x['ex'][0][2]; pp, qq = x['ex'][0][0], x['ex'][0][1]
    sg = 1 if int(Rp[0].subs({p: pp, q: qq})) * u[0] > 0 else -1
    B = sg * (Rp[0] + Rp[1] + Rp[2])
    B = Poly(B, p, q)
    deg = B.total_degree()
    c = {m: int(v) for m, v in B.terms()}
    if deg == 1:
        a_, b_ = c.get((1, 0), 0), c.get((0, 1), 0)
        flag = 'LIN-DEGEN' if a_ == b_ else 'lin'
    else:
        a_, b_, c_ = c.get((2, 0), 0), c.get((1, 1), 0), c.get((0, 2), 0)
        flag = 'SQ-DEGEN' if (b_ == 2 * a_ and c_ == a_) else 'conic'
    x['flag'] = flag; x['B'] = str(B.as_expr())
from collections import Counter
print(Counter((x['wkind'], x['flag']) for x in ne))
for x in ne:
    if 'DEGEN' in x['flag']: print(x['wkind'], x['wall'], x['cone'], x['Rp'], x['B'])
json.dump(ne, open(sys.argv[2], 'w'))
