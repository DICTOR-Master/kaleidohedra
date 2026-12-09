# DICTO · dictospheres.com — tables of the Pacioli-hexagon study from logs/exact_k*.json: per kind and group, the special solids
# (events; configurations with the same corners, faces, edge lengths, symmetry and handedness are one solid, listed with all their
# angles) and the one-parameter families between them (generic samples). Writes logs/summary.json and logs/summary.md (README source).
# With Claude (Anthropic).
import os, sys, json, glob, math
from collections import defaultdict
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
L = os.path.join(HERE, '..', 'logs')
KINDS = [1, 2, 3, 4, 6]; GROUPS = ['T', 'Td', 'Th', 'O', 'Oh', 'I', 'Ih']
NAMES = {1: 'truncated triangle', 2: 'regular hexagon', 3: 'mirror-plane hexagon (4 long + 2 short)', 4: 'diagonal hexagon (2 long + 4 short)',
         6: 'three-corner hexagon (one mirror)'}


import math as _m
from exact import references, map_isomorphic
CAT = {'tetrahedron': 'tetrahedron', 'cube': 'octahedron', 'octahedron': 'cube', 'dodecahedron': 'icosahedron', 'icosahedron': 'dodecahedron', 'cuboctahedron': 'rhombic dodecahedron', 'truncated tetrahedron': 'triakis tetrahedron', 'truncated cube': 'triakis octahedron',
       'truncated octahedron': 'tetrakis hexahedron', 'rhombicuboctahedron': 'deltoidal icositetrahedron', 'truncated cuboctahedron': 'disdyakis dodecahedron',
       'snub cube': 'pentagonal icositetrahedron', 'icosidodecahedron': 'rhombic triacontahedron', 'truncated dodecahedron': 'triakis icosahedron',
       'truncated icosahedron': 'pentakis dodecahedron', 'rhombicosidodecahedron': 'deltoidal hexecontahedron', 'truncated icosidodecahedron': 'disdyakis triacontahedron'}


def dual(faces):
    """combinatorial dual of an oriented map: one face per corner, the faces around it in cyclic order"""
    owner = {}
    for fi, f in enumerate(faces):
        for i in range(len(f)): owner[(f[i], f[(i + 1) % len(f)])] = fi
    around = {}
    for (a, b), fi in owner.items():
        if b in around: continue
        cyc = []; d = (a, b)                       # dart a->b in face fi; walk around corner b
        f0 = fi; cur = fi; prev = a
        while True:
            cyc.append(cur); f = faces[cur]; i = f.index(b); nxt = f[(i + 1) % len(f)]
            cur = owner[(nxt, b)]; 
            if cur == f0: break
        around[b] = cyc
    return [around[v] for v in sorted(around)]


REFS = references(); DREFS = {}
for nm, ((nv, F), fv) in REFS.items():
    D = dual(F); from collections import Counter as _C
    DREFS[CAT.get(nm, 'dual of ' + nm)] = ((len(F), D), _C(len(f) for f in D))


_F0 = REFS['truncated octahedron'][0][1]
assert map_isomorphic(dual(dual(_F0)), _F0) and not map_isomorphic(dual(REFS['snub cube'][0][1]), REFS['snub cube'][0][1]) is None


def ident_all(r):
    from collections import Counter as _C
    F = r['_F']; fv = _C(len(f) for f in F); out = []
    for nm, ((nv, G), gfv) in list(REFS.items()) + list(DREFS.items()):
        if nv == r['corners'] and gfv == fv and map_isomorphic(F, G) and nm not in out: out.append(nm)
    return out


def exact_angle(r, per):
    t = r['tan_theta']
    if t == 'inf': a = 90.0
    elif t.startswith('√'):
        m2 = int(t[1:t.index(' ')]); u = float(t.split('≈ ')[1].split(' ')[0]); a = _m.degrees(_m.atan(_m.sqrt(m2) * u))
    else:
        import sympy as _sp; a = _m.degrees(_m.atan(float(_sp.sympify(t))))
    # same branch as the scan angle (tan has period 180°)
    a += 180 * round((r['theta_deg'] - a) / 180)
    a = round(a, 6) % per
    return 0.0 if abs(a - per) < 1e-6 or abs(a) < 1e-6 else a


def inv(r):
    return (r['corners'], tuple(sorted(r['faces'].items())), tuple(round(e['value'], 8) for e in r['edge_lengths']),
            tuple(e['count'] for e in r['edge_lengths']), r['sym_group'], r['chirality'])


def fstr(fc):
    nm = {3: 'triangles', 4: 'quadrilaterals', 5: 'pentagons', 6: 'hexagons', 8: 'octagons', 10: 'decagons', 9: '9-gons'}
    return ' + '.join(f"{c} {nm.get(int(k), str(k) + '-gons')}" for k, c in sorted(fc.items(), key=lambda kv: int(kv[0])))


ok = True; out = {}; md = []
for kd in KINDS:
    for g in GROUPS:
        fe, fg = os.path.join(L, f'exact_k{kd}_{g}.json'), os.path.join(L, f'exact_k{kd}_{g}_generic.json')
        if not (os.path.exists(fe) and os.path.exists(fg)): print('missing', kd, g); ok = False; continue
        ev = json.load(open(fe)); ge = json.load(open(fg))
        bad = [r for r in ev + ge if not r.get('certified')]
        if bad: print('not certified', kd, g, [(r.get('theta_deg'), r.get('why')) for r in bad]); ok = False
        cls = defaultdict(list)
        for r in ev:
            if r.get('certified'): r['identified'] = ident_all(r)
        for r in ev:
            if r.get('certified'): cls[inv(r)].append(r)
        rows = []
        for key, rs in sorted(cls.items(), key=lambda kv: (kv[0][0], kv[1][0]['theta_deg'])):
            # the float scan can report one exact event twice (two bisection ends a hair apart); exact tanθ identifies them
            u = {}
            for x in sorted(rs, key=lambda x: x['theta_deg']): u.setdefault(x['tan_theta'], x)
            rs = list(u.values()); r = rs[0]
            per = json.load(open(os.path.join(L, f'scan_k{kd}_{g}.json')))['period_deg']
            for x in rs: x['identified'] = ident_all(x)
            rows.append({'angles_deg': sorted(set(exact_angle(x, per) for x in rs)), 'tan_theta': [x['tan_theta'] for x in sorted(rs, key=lambda x: x['theta_deg'])],
                         'corners': r['corners'], 'points': r['points'], 'faces': r['faces'], 'edges': r['edges'],
                         'edge_lengths': r['edge_lengths'], 'dihedral_types': len(r['dihedral_types']), 'sym_group': r['sym_group'],
                         'chirality': r['chirality'], 'isogonal': r['isogonal'], 'isohedral': r['isohedral'], 'regular_faced': r['regular_faced'],
                         'vertex_configs': r['vertex_configs'], 'identified': r['identified'], 'field_degree': r['field_degree'], 'cause': r['cause']})
        fam = defaultdict(list)
        for r in ge:
            if r.get('certified'): r['identified'] = ident_all(r)
        for r in ge:
            if r.get('certified'): fam[(r['corners'], tuple(sorted(r['faces'].items())), r['sym_group'], r['chirality'], tuple(r['identified']))].append(r)
        frows = [{'samples': len(rs), 'corners': k[0], 'faces': dict(k[1]), 'sym_group': k[2], 'chirality': k[3], 'identified': list(k[4]),
                  'edge_classes': sorted({len(r['edge_lengths']) for r in rs}), 'vertex_configs': rs[0]['vertex_configs']} for k, rs in fam.items()]
        out[f'{kd}:{g}'] = {'special': rows, 'generic': frows, 'events': len(ev), 'intervals': len(ge)}

json.dump(out, open(os.path.join(L, 'summary.json'), 'w'), indent=1)
# markdown tables (README source)
for kd in KINDS:
    md.append(f'\n### Kind {kd}: {NAMES[kd]}\n')
    md.append('| group | angles θ (deg) | tan θ (first angle) | corners | faces | edge lengths (squared, exact) | dihedral types | symmetry | hand | isogonal / isohedral | combinatorial type |')
    md.append('|---|---|---|---|---|---|---|---|---|---|---|')
    for g in GROUPS:
        d = out.get(f'{kd}:{g}')
        if not d: continue
        for r in d['special']:
            el = ', '.join(f"{e['len2']} (×{e['count']})" for e in r['edge_lengths'])
            ang = ', '.join(f'{a:.4f}' for a in r['angles_deg'])
            iso = ('isogonal' if r['isogonal'] else '') + (' isohedral' if r['isohedral'] else '') or 'neither'
            idn = (r['identified'][0] + ' pattern') if r['identified'] else ('vertex types ' + ', '.join(f'{k} ×{v}' for k, v in r['vertex_configs'].items()))
            if r['regular_faced']: idn += ' (regular-faced: the solid itself)'
            md.append(f"| {g} | {ang} | {r['tan_theta'][0]} | {r['corners']} | {fstr(r['faces'])} | {el} | {r['dihedral_types']} | {r['sym_group']} | {r['chirality']} | {iso} | {idn} |")
    md.append(f'\nGeneric angles (one-parameter families between the special angles), kind {kd}:\n')
    md.append('| group | intervals | corners | faces | symmetry | hand | edge-length classes | combinatorial type |')
    md.append('|---|---|---|---|---|---|---|---|')
    for g in GROUPS:
        d = out.get(f'{kd}:{g}')
        if not d: continue
        for r in d['generic']:
            idn = (r['identified'][0] + ' pattern') if r['identified'] else ('vertex types ' + ', '.join(f'{k} ×{v}' for k, v in r['vertex_configs'].items()))
            md.append(f"| {g} | {r['samples']} of {d['intervals']} | {r['corners']} | {fstr(r['faces'])} | {r['sym_group']} | {r['chirality']} | {r['edge_classes']} | {idn} |")
open(os.path.join(L, 'summary.md'), 'w').write('\n'.join(md) + '\n')
n_special = sum(len(v['special']) for v in out.values())
print('cases', len(out), 'distinct special solids', n_special)
from pacioli import controls
print('FINAL ok' if controls() and ok and len(out) == len(KINDS) * len(GROUPS) else 'FINAL FAIL')
