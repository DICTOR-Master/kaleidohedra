# The Focus v3, Figure 2 data (DICTO 18 Dec, "1a": three figures). For rock salt and for cadmium iodide, the exact total
# volume per layer of one role on each of the six stackings up to six layers, at one weight, from the run-2 weight walks
# (#60, #64), and the straight line through the two pure stackings. Run in the folder holding hexlaw.py and raw/.
import json, sys
from fractions import Fraction as Fr
import sympy as sp
from hexlaw import words, layer_types, vol_at, RAW, L
import os
W6 = words(6)
def totals(pre, roles, role, lam, double_odd):
    out = {}
    for w0 in W6:
        w = w0 + w0 if (double_odd and len(w0) % 2) else w0
        d = json.load(open(os.path.join(RAW, f'{pre}_{w}.json')))
        n = len(w); tot = sp.Integer(0)
        for g in range(n):
            v = vol_at(d, g * len(roles) + roles.index(role), lam, lam)
            if v is None: tot = None; break
            tot += v.subs(L, sp.Rational(lam.numerator, lam.denominator))
        if tot is None: continue
        lt = layer_types(w); h = Fr(lt.count('h'), n)
        out[w0] = {'h': str(h), 'per_layer': str(sp.Rational(tot) / n), 'float': float(tot / n)}
    return out
res = {}
roles = ['S', 'C', 'O', 'Y']
# scan for the role and weight with the clearest picture
best = None
for pre, name, dbl in [('rsw', 'rock salt', False), ('cdw', 'cadmium iodide', True)]:
    for role in roles:
        for lam in [Fr(-1, 4), Fr(-3, 16), Fr(-1, 8), Fr(-1, 16), Fr(0), Fr(1, 16), Fr(1, 8)]:
            t = totals(pre, roles, role, lam, dbl)
            if 'ABC' not in t or 'AC' not in t or len(t) < 6: continue
            a = Fr(t['ABC']['per_layer']); b = Fr(t['AC']['per_layer'])
            dev = {w: float(Fr(v['per_layer']) - (a + Fr(v['h']) * (b - a))) for w, v in t.items()}
            spread = abs(float(b - a))
            res.setdefault(name, []).append({'role': role, 'lam': str(lam), 'totals': t, 'dev': dev, 'spread': spread})
json.dump(res, open('focus_fig2_data.json', 'w'), indent=1)
for name, rows in res.items():
    for r in rows:
        mx = max(abs(x) for x in r['dev'].values())
        print(name, r['role'], r['lam'], 'spread %.5f' % r['spread'], 'maxdev %.2e' % mx, {w: round(x, 6) for w, x in r['dev'].items() if abs(x) > 1e-12})
