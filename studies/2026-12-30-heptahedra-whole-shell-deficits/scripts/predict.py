# Counts from the classes (30 Dec 2026, with Claude (Anthropic)); the counting half of the proof in README "PROOF".
# Reads results/classes_<solid>_3.json (locality.py at n = 3, where every class is present, by the proof) and for every n >= 1 gives
# the number of corners of each class:
#   interior class (cone, f, lam):  points f + q, q in Z^3, q_i >= [f_i = 0], sum q = n + lam - sum f   -> C(m + 2, 2), m = n + lam - sum f - #(f_i = 0)
#   wall class (2 corners, f, lam):  the same in 2 coordinates                                           -> m + 1
#   edge class (corner, lam):        the point (n + lam) a_i                                               -> 1
# (0 when m < 0; the polynomial forms (m+1)(m+2)/2 and m + 1 are right for m >= -2 and m >= -1, checked for n = 1 below).
# Checks: (a) every class at every other classified ring is a class of n = 3, with the same deficit, sign and shape;
#         (b) the predicted count of every (deficit value, shape) and every total equals the computed ring (results/table.json) at every
#             computed n >= 1 (D 1..7, I and C 1..9, T and O 1..12);
#         (c) the exact quadratics (sum of the class polynomials) equal the fitted formulas of results/sequences.json;
#         (d) the set of deficit values of the classes equals the computed set at every n >= 1.
# Usage: python3 predict.py -> results/proof_counts.json
import json, glob, re
from fractions import Fraction as Fr
ORDER = ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']
T = json.load(open('../results/table.json')); SQ = json.load(open('../results/sequences.json'))
def cls_m(key, n):
    kind = key[0]
    if kind == 'E': return None
    if kind == 'I': f = [Fr(x) for x in key[2]]; lam = Fr(key[3])
    else: f = [Fr(x[1]) for x in key[1]]; lam = Fr(key[2])
    S = n + lam - sum(f); assert S.denominator == 1, key
    return int(S) - sum(1 for x in f if x == 0)
def count(key, n):
    if key[0] == 'E': return 1 if n + Fr(key[2]) > 0 else 0
    m = cls_m(key, n)
    if m < 0: return 0
    return (m + 1) * (m + 2) // 2 if key[0] == 'I' else m + 1
def poly(key):
    """exact (a, b, c) with count = a n^2 + b n + c for n >= 1."""
    if key[0] == 'E': return (Fr(0), Fr(0), Fr(1))
    m0 = cls_m(key, 0)       # m = n + m0
    if key[0] == 'I':
        assert m0 + 1 >= -2   # polynomial form right from n = 1
        return (Fr(1, 2), Fr(2 * m0 + 3, 2), Fr((m0 + 1) * (m0 + 2), 2))
    assert m0 + 1 >= -1
    return (Fr(0), Fr(1), Fr(m0 + 1))
def fmt(p):
    a, b, c = p; t = []
    for co, mon in ((a, 'n²'), (b, 'n'), (c, '')):
        if co == 0: continue
        s = str(abs(co)) if co.denominator == 1 else f"{abs(co.numerator)}/{co.denominator}"
        s = (s if (s != '1' or not mon) else '') + mon
        t.append(('− ' if co < 0 else ('+ ' if t else '')) + s)
    return ' '.join(t) if t else '0'
out = {}; allok = True
for nm in ORDER:
    base = json.load(open(f'../results/classes_{nm}_3.json')); assert base['ok']
    C = {json.dumps(c['key']): c for c in base['classes']}
    for c in C.values(): c['type'] = tuple(c['type'])
    # (a)
    ok_a = True; others = []
    for fn in sorted(glob.glob(f'../results/classes_{nm}_*.json')):
        R = json.load(open(fn)); n = R['n']
        if n == 0: continue
        others.append(n); ok_a &= R['ok']
        for c in R['classes']:
            k = json.dumps(c['key']); ok_a &= k in C and tuple(c['type']) == C[k]['type'] and c['count'] == count(c['key'], n)
    # (b), (d)
    ok_b = ok_d = True; nmax = len(T[nm]['rings']) - 1
    for n in range(1, nmax + 1):
        pred = {}
        for c in C.values():
            k = (round(c['type'][0], 6), c['type'][2]); pred[k] = pred.get(k, 0) + count(c['key'], n)
        pred = {k: v for k, v in pred.items() if v}
        comp = {}
        for d in T[nm]['rings'][n]['closed']['distinct']:
            for sh, v in d['shapes'].items(): comp[(round(d['deg'], 6), sh)] = comp.get((round(d['deg'], 6), sh), 0) + v
        ok_b &= pred == comp
        ok_d &= {k[0] for k in pred} == {round(d['deg'], 6) for d in T[nm]['rings'][n]['closed']['distinct']}
    # (c)
    def total(sel):
        a = b = c0 = Fr(0)
        for c in C.values():
            if sel(c['type']):
                p = poly(c['key']); a += p[0]; b += p[1]; c0 += p[2]
        return (a, b, c0)
    seqs = {'corners': total(lambda t: True), 'spikes': total(lambda t: t[1] == 'spike'), 'pits': total(lambda t: t[1] == 'pit'),
            'convex': total(lambda t: t[2] == 'convex'), 'dimple': total(lambda t: t[2] == 'concave'), 'saddle': total(lambda t: t[2] == 'saddle')}
    ok_c = all([str(x) for x in p] == SQ[nm][k + '_closed']['quadratic'] for k, p in seqs.items())
    per_value = {}
    for c in C.values():
        p = poly(c['key']); k = f"{c['type'][0]:.6f}"
        q = per_value.get(k, (0, 0, 0)); per_value[k] = tuple(x + y for x, y in zip(q, p))
    ok = ok_a and ok_b and ok_c and ok_d; allok &= ok
    out[nm] = {'classes': len(C), 'interior': sum(1 for c in C.values() if c['key'][0] == 'I'), 'wall': sum(1 for c in C.values() if c['key'][0] == 'W'),
               'edge': sum(1 for c in C.values() if c['key'][0] == 'E'), 'other_rings_checked': others,
               'a_classes_consistent': ok_a, 'b_counts_equal_computed_n1_to': nmax if ok_b else False, 'c_quadratics_equal_fits': ok_c, 'd_value_set_equal': ok_d,
               'quadratics_n_ge_1': {k: fmt(p) for k, p in seqs.items()}, 'per_value_n_ge_1': {k: fmt(p) for k, p in sorted(per_value.items(), key=lambda z: float(z[0]))}}
    print(nm, json.dumps(out[nm], ensure_ascii=False))
json.dump(out, open('../results/proof_counts.json', 'w'), indent=1, ensure_ascii=False)
print('FINAL ok' if allok else 'FINAL FAIL')
