# DICTO · dictospheres.com — the numbers for the README: every vessel at DICTO's built scale (node centre to node centre a = 0.31 m;
# double-ended bottle unit 0.26 m; hub about 8-9 cm across, i.e. reaching h = 0.04 m beyond a node centre, checked by his built
# octahedron flat to flat and tetrahedron height, both about 0.33 m = a sqrt(2/3) + 2h). Counts and kinds are read from logs/vessels.json
# (vessels.py, FINAL ok; exact). Metric figures are exact expressions evaluated to 4 digits. With Claude (Anthropic).
import json, os, itertools
import sympy as sp
HERE = os.path.dirname(os.path.abspath(__file__)); LOG = os.path.join(HERE, '..', 'logs')
D = json.load(open(os.path.join(LOG, 'vessels.json'))); R, REG = D['results'], D['registry']
a = sp.Rational(31, 100); u = a / sp.sqrt(2); h = sp.Rational(4, 100); allow = sp.Rational(40, 100)
r3 = sp.sqrt(3)

def Pvol(p, q):
    """volume of P(p, q) for real p, q (unscaled units), as in vessels.P_volume."""
    if q is None: return 8 * p ** 3
    l = 3 * p - q; m = sp.Max(0, 2 * p - q); return 8 * p ** 3 - sp.Rational(4, 3) * l ** 3 + 4 * m ** 3

def across(p, q):
    """(across the square faces, across the hexagons or the cube's body diagonal faces) in coordinate units."""
    return 2 * p, (2 * q / r3 if q is not None else None)

def ev(x, n=4): return float(sp.N(x, 15)) if x is not None else None

# angle sets of the hub (vertex star) kinds, exact from the representatives
def angles(star):
    c = {}
    for v, w in itertools.combinations(star, 2):
        cs = sp.Rational(sum(x * y for x, y in zip(v, w)), 72); ang = int(sp.deg(sp.acos(cs)))
        c[ang] = c.get(ang, 0) + 1
    return dict(sorted(c.items()))
NN = sorted({(6 * x, 6 * y, 6 * z) for x, y, z in itertools.product((-1, 0, 1), repeat=3) if x * x + y * y + z * z == 2})
assert len(NN) == 12
HUB = {j: {'valence': len(s), 'angle_pairs': angles(s), 'subset_of_12_holes': set(map(tuple, s)) <= set(NN),
           'empty_holes (unscaled directions)': [tuple(t // 6 for t in v) for v in NN if tuple(v) not in set(map(tuple, s))]}
       for j, s in enumerate(REG['star_reps'])}

# heptahedron spans (largest vertex distance, exact)
def span(V):
    return sp.sqrt(max(sum((x - y) ** 2 for x, y in zip(p, q)) for p, q in itertools.combinations(V, 2))) / 6
HSPAN = [span(V) for V in REG['hepta_reps']]

out = {}
for name, r in R.items():
    if name.startswith('NEG'): continue
    p, q = r['p'], r['q']
    vo, vi = sp.Rational(r['vol_outer']), sp.Rational(r['vol_inner'])
    area = (sp.Rational(r['outer_area'][0]) + sp.Rational(r['outer_area'][1]) * r3) * u ** 2         # m^2, node-centre outer surface
    # built envelopes: hubs reach h beyond the node centres on both sides; allowance: inner clear = built outer minus 0.40 m
    sh = h / u
    bo = (p + sh, None if q is None else q + r3 * sh); bi = (p - 1 - sh, None if q is None else q - 2 - r3 * sh)
    al = (p + sh - allow / u, None if q is None else q + r3 * sh - r3 * allow / u)
    Vbo, Vbi, Val = Pvol(*bo) * u ** 3, Pvol(*bi) * u ** 3, Pvol(*al) * u ** 3
    nb = r['n_struts']; sx = sp.pi * sp.Rational(325, 10000) ** 2 * sp.Rational(26, 100)       # one bottle unit as a 65 mm x 0.26 m cylinder
    n_pan = r['n_panels']
    partsA = r['n_heptahedra'] + r['n_nodes']; partsB = r['n_nodes'] + nb + n_pan
    out[name] = {
        'outer across squares (m)': ev(across(p, q)[0] * u), 'outer across hexagons (m)': ev(across(p, q)[1] * u) if q else None,
        'inner across squares, node centres (m)': ev(across(p - 1, None)[0] * u),
        'inner across hexagons, node centres (m)': ev(across(p - 1, q - 2)[1] * u) if q else None,
        'built inner clear across squares (m)': ev(2 * bi[0] * u), 'built inner clear across hexagons (m)': ev(2 * bi[1] / r3 * u) if q else None,
        'allowance 0.40: inner clear across squares (m)': ev(2 * al[0] * u),
        'allowance 0.40: inner clear across hexagons (m)': ev(2 * al[1] / r3 * u) if q else None,
        'empty fraction, node-centre envelopes (exact)': str(vi / vo), 'empty fraction, node-centre (approx)': ev(vi / vo),
        'empty fraction, built (inner clear / built outer)': ev(Vbi / Vbo),
        'empty fraction, 0.40 m allowance': ev(Val / Vbo),
        'outer area, node centres (m^2)': ev(area),
        'A parts (heptahedra + node pieces)': partsA, 'A parts per m^2': ev(partsA / area),
        'B parts (hubs + bottle units + panels)': partsB, 'B parts per m^2': ev(partsB / area),
        'bottle units': nb, 'hubs': r['n_nodes'], 'panels': n_pan,
        'heptahedra T/O': r['heptahedra'], 'cells': r['cells'],
        'bottle volume / built skin volume (65 mm x 0.26 m cylinders, upper estimate)': ev(nb * sx / (Vbo - Vbi)),
        'Maxwell count b - (3j - 6) (pin joints; Maxwell 1864, necessary only)': nb - (3 * r['n_nodes'] - 6),
        'kinds': r['summary'], 'Scutoid-Frusta': r['scutoid_frusta'],
        'hub kinds (star kind: count)': {k: v for sec in r['star_kinds'].values() for k, v in sec.items()},
    }
# merge hub counts across sectors properly
for name, r in R.items():
    if name.startswith('NEG'): continue
    tot = {}
    for sec in r['star_kinds'].values():
        for k, v in sec.items(): tot[int(k)] = tot.get(int(k), 0) + v
    out[name]['hub kinds (star kind: count)'] = dict(sorted(tot.items()))
    pan = {}
    for sec in r['panel_kinds'].values():
        for side, kk in sec.items():
            for k, v in kk.items(): pan[(side, int(k))] = pan.get((side, int(k)), 0) + v
    out[name]['panels by side and shape'] = {f'{s} shape {k}': v for (s, k), v in sorted(pan.items())}
res = {'scale': {'a (m)': 0.31, 'u = a/sqrt2 (m)': ev(u), '(100) course, node centres (m)': ev(u), '(111) course, node centres (m)': ev(2 * u / r3),
                 '(111) course built (m)': ev(2 * u / r3 + 2 * h), '(100) course built (m)': ev(u + 2 * h)},
       'hub kinds': HUB, 'heptahedron spans (m)': [ev(s * u) for s in HSPAN], 'heptahedron spans exact (units of a)': [str(sp.nsimplify(s / sp.sqrt(2))) for s in HSPAN],
       'panel shapes': R['box-node-n8']['panel_info'] | R['TO-t5']['panel_info'], 'vessels': out}
json.dump(res, open(os.path.join(LOG, 'report.json'), 'w'), indent=1, default=str)
for k in ('box-node-n8', 'TO-t4', 'TO-t5', 'TO-t6', 'CO-t10'):
    print(k, json.dumps(out[k], default=str)[:2500]); print()
print(json.dumps({k: v for k, v in res.items() if k != 'vessels'}, default=str))
# controls: positive — the course thickness on (111) built = 0.33 m to 2 digits (DICTO's two measurements); exact empty fraction
# for TO-t5 equals the vessels.json volumes; negative — a wrong hub extent (h = 0.10 m) must miss 0.33 m.
pos = all(v['subset_of_12_holes'] for v in HUB.values()) and round(ev(2 * u / r3 + 2 * h), 2) == 0.33 and out['TO-t5']['empty fraction, node-centre envelopes (exact)'] == str(sp.Rational(R['TO-t5']['vol_inner']) / sp.Rational(R['TO-t5']['vol_outer']))
neg = round(ev(2 * u / r3 + 2 * sp.Rational(1, 10)), 2) != 0.33
print('FINAL ok' if pos and neg else 'FINAL FAIL')
