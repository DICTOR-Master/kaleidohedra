# DICTO · dictospheres.com — exact confirmation of the Dehn-zero regular-faced members found by census.py (PSLQ at 85 digits). With Claude
# (Anthropic). For each member: (1) the cosine of every distinct dihedral angle is identified as a closed form in Q(sqrt2, sqrt3, sqrt5)
# (sympy nsimplify) and checked against the refined corners to 80 digits; (2) a basis of integer relations among the angles and pi is
# found (PSLQ) and EVERY relation r . theta = q pi is proved exactly: cos and sin of r . theta, expanded from the exact cosines and sines
# (sin = +sqrt(1 - cos^2), angles in (0, pi)), simplify exactly to cos(q pi) and sin(q pi); (3) S = sum of all dihedral angles is then a
# rational multiple of pi by linear algebra over Q, so D = 1 (x) S = 0 exactly (all edges have length 1).
import json, os
import sympy as sp
import mpmath as mp
from census_lib import *
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data')
app = json.load(open(os.path.join(DATA, 'app_solids.json')))
R = json.load(open(os.path.join(DATA, 'census.json')))
CONST = [sp.sqrt(2), sp.sqrt(3), sp.sqrt(5), sp.sqrt(6), sp.sqrt(10), sp.sqrt(15)]
ok = True; out = {}
for r in R:
    if not r['dehn_zero']: continue
    sid = r['id']
    if sid.startswith('PRISM_'):
        print(f"{r['name']}: dihedrals 90 and (n - 2) 180 / n degrees, rational multiples of pi by construction: D = 0 exactly"); out[sid] = 'exact (rational angles)'; continue
    s = app[sid]; Vf = np.array(s['vertices'], float); F = faces_outward(Vf, s['faces']); Vm, _ = refine(Vf, F)
    ed = edges_dihedrals(Vm, F); angs = distinct([t for *_, t in ed])
    cnt = [sum(1 for *_, t in ed if abs(t - a) < mp.mpf(10) ** -60) for a in angs]
    cs = []
    for a in angs:
        c = mp.cos(a); c2 = c * c; B = [mp.mpf(1)] + [mp.sqrt(k) for k in (2, 3, 5, 6, 10, 15)]
        if abs(c) < mp.mpf(10) ** -80: cs.append(sp.Integer(0)); continue
        rel = mp.pslq([c2] + B, maxcoeff=10 ** 6, maxsteps=10 ** 6); assert rel and rel[0] != 0, (sid, c)
        e2 = -sum(sp.Rational(int(x), int(rel[0])) * cb for x, cb in zip(rel[1:], [sp.Integer(1)] + CONST))
        e = sp.sign(float(c)) * sp.sqrt(e2) if c != 0 else sp.Integer(0)
        assert abs(mp.mpf(str(sp.N(e, 95))) - c) < mp.mpf(10) ** -75, (sid, e); cs.append(e)
    sn = [sp.sqrt(1 - c ** 2) for c in cs]
    # relations: kernel of (angles, pi) over Z, by PSLQ on successive subsets
    rels = []
    basis = []
    for j, a in enumerate(angs):
        rel = mp.pslq([a] + [angs[k] for k in basis] + [mp.pi], maxcoeff=10 ** 6, maxsteps=10 ** 6)
        if rel is not None and rel[0] != 0 and abs(sum(x * y for x, y in zip(rel, [a] + [angs[k] for k in basis] + [mp.pi]))) < mp.mpf(10) ** -80:
            rels.append((j, rel))
        else: basis.append(j)
    proved = True
    for j, rel in rels:
        idx = [j] + basis; coeffs = rel[:-1]; q = rel[-1]
        # sum coeffs_i theta_idx_i = -q pi : check exp(i * lhs) = exp(-i q pi) exactly
        zr, zi = sp.Integer(1), sp.Integer(0)
        for k, m in zip(idx, coeffs):
            m = int(m); cr, ci = cs[k], (sn[k] if m >= 0 else -sn[k])
            for _ in range(abs(m)): zr, zi = sp.expand(zr * cr - zi * ci), sp.expand(zr * ci + zi * cr)
        want_r, want_i = sp.cos(-q * sp.pi), sp.sin(-q * sp.pi)
        X = sp.Symbol('X')
        good = sp.minimal_polynomial(zr - want_r, X) == X and sp.minimal_polynomial(zi - want_i, X) == X
        proved &= good
        print(f"  relation {[int(x) for x in coeffs]} . theta{[int(i) for i in idx]} = {-int(q)} pi : {'exact' if good else 'NOT PROVED'}")
    # S in terms of the basis: every non-basis angle = combination of basis angles + rational pi; S rational iff basis coefficients cancel
    coefS = {k: mp.mpf(0) for k in basis}
    for j, a in enumerate(angs):
        if j in basis: coefS[j] += cnt[j]
        else:
            rel = dict(rels)[j]; idx = [j] + basis
            for k, m in zip(idx[1:], rel[1:-1]): coefS[k] += cnt[j] * mp.mpf(-m) / rel[0]
    zero = all(abs(v) < mp.mpf(10) ** -40 for v in coefS.values())
    print(f"{r['name']}: cos = {cs}; counts {cnt}; basis angles {[round(float(angs[k] * 180 / mp.pi), 6) for k in basis]} -> S coefficients "
          f"{[float(v) for v in coefS.values()]}; D = 0 {'EXACT' if zero and proved else 'NOT PROVED'}")
    ok &= zero and proved; out[sid] = 'exact' if zero and proved else 'not proved'
json.dump(out, open(os.path.join(DATA, 'exact_zero.json'), 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
