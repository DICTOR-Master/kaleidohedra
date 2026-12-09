# DICTO · dictospheres.com — scenes for the Pacioli-hexagon cards (house three.js renderer: 2026-12-04-ekp-vacuus render3d.py; part
# helpers of 2026-12-08-lattice-cell-figures common.py). One HTML per hexagon kind: up to four special solids (named patterns and the
# most symmetric first) and one solid at a generic angle. The hull is see-through cream; the hexagon copies are drawn inside it,
# coloured by the plane they lie in (neutral label palette, not the Platonic app colours). Corners and faces are the certified ones
# from logs/exact_k*.json. Writes renders/html/kind<k>.html and logs/figsel.json. With Claude (Anthropic).
import os, sys, json, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from common import poly_part, frame, write, KIND
from pacioli import GROUPS, FAMILY
L = os.path.join(HERE, '..', 'logs'); OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
KF = json.load(open(os.path.join(L, 'kinds_float.json'))); SUM = json.load(open(os.path.join(L, 'summary.json')))
GORDER = ['T', 'Td', 'Th', 'O', 'Oh', 'I', 'Ih']; SYMORD = {'T': 12, 'Td': 24, 'Th': 24, 'O': 24, 'Oh': 48, 'I': 60, 'Ih': 120}
HULL = '#e9dfc8'; DIR = np.array([0.42, 0.55, 1.0]); DIR /= np.linalg.norm(DIR)


def copies(kd, g, th):
    k = KF[str(kd)]; fam = '3' if '3' in k['place'] else FAMILY[g]
    A, m = (np.array(x) for x in k['place'][fam]); mn = m / np.linalg.norm(m); B = np.cross(mn, A)
    H = math.cos(th) * A + math.sin(th) * B; out = []; seen = set()
    for M in GROUPS[g]:
        Mf = np.array([[float(x) for x in r] for r in M]); C = H @ Mf.T
        key = tuple(sorted(map(tuple, np.round(C, 7).tolist())))
        if key in seen: continue
        seen.add(key); nrm = np.cross(C[1] - C[0], C[2] - C[0]); nrm /= np.linalg.norm(nrm); out.append((C, nrm))
    return out


def record(kd, g, theta_deg, generic=False):
    rs = json.load(open(os.path.join(L, f'exact_k{kd}_{g}{"_generic" if generic else ""}.json')))
    return min((r for r in rs if r.get('certified')), key=lambda r: abs(r['theta_deg'] - theta_deg))


def scene(kd, g, r):
    th = math.radians(r['theta_deg']); P = np.array(r['_P']); F = r['_F']
    cps = copies(kd, g, th)
    planes = []
    for C, n in cps:
        if not any(abs(abs(n @ q) - 1) < 1e-6 for q in planes): planes.append(n)
    col = lambda n: KIND[next(i for i, q in enumerate(planes) if abs(abs(n @ q) - 1) < 1e-6) % len(KIND)]
    # scale: corners of r are the true corners up to the common factor dropped in exact.py; match to the float copies
    Pc = np.vstack([C for C, _ in cps]); sc = np.abs(Pc).max() / np.abs(P).max(); P = P * sc
    parts = []          # copies first: the renderer draws see-through parts in list order within each pass, and the hull's near side
    for C, n in cps:    # writes depth, so a copy listed after it would be hidden behind it
        parts.append(poly_part(C, [list(range(len(C)))], col(n), 0.82, 0.0022, edge_col='#2b261e'))
    parts.append(poly_part(P, F, HULL, 0.13, 0.0026, edge_col='#8a7c64'))
    E, d = frame(P, DIR, 1.10)
    return {'E': E, 'dir': d, 'parts': parts}, len(cps), len(planes)


def pick(kd):
    cand = []
    for g in GORDER:
        for row in SUM[f'{kd}:{g}']['special']:
            cand.append((g, row))
    def rank(x):
        g, r = x
        return (0 if r['identified'] else 1, 0 if r['regular_faced'] else 1, -SYMORD.get(r['sym_group'], 0), len(r['edge_lengths']), r['corners'])
    chosen, seenid = [], set()
    for g, r in sorted(cand, key=rank):
        key = (tuple(r['identified']) or (r['corners'], tuple(sorted(r['faces'].items()))), r['sym_group'])
        if key in seenid: continue
        seenid.add(key); chosen.append((g, r))
        if len(chosen) == 4: break
    return chosen


sel = {}
for kd in (1, 2, 3, 4, 6):
    sc, meta = [], []
    # kind 1: the four solids of the float first look (DICTO saw these first), made exact; other kinds: named and most symmetric first
    picks = [(g, a) for g, a in (('T', 7.761244), ('T', 37.761244), ('O', 37.761244), ('I', 7.761244))] if kd == 1 else [(g, row['angles_deg'][0]) for g, row in pick(kd)]
    for g, a in picks:
        r = record(kd, g, a); s, nc, npl = scene(kd, g, r); sc.append(s)
        per = json.load(open(os.path.join(L, f'scan_k{kd}_{g}.json')))['period_deg']
        meta.append({'group': g, 'theta_deg': round(r['theta_deg'], 7) % per, 'tan': r['tan_theta'], 'copies': nc, 'planes': npl, 'corners': r['corners'],
                     'faces': r['faces'], 'identified': r['identified'], 'sym_group': r['sym_group'], 'chirality': r['chirality'],
                     'edge_classes': len(r['edge_lengths']), 'regular_faced': r['regular_faced'], 'generic': False})
    # one generic solid: the sample farthest from every special angle, group T (kind 2: O)
    gg = 'O' if kd == 2 else 'T'      # kind 2 under T has its widest interval centred on the O-aligned angle: show O's family instead
    gen = json.load(open(os.path.join(L, f'exact_k{kd}_{gg}_generic.json')))
    evs = [e['theta_deg'] for e in json.load(open(os.path.join(L, f'scan_k{kd}_{gg}.json')))['events']]
    per = json.load(open(os.path.join(L, f'scan_k{kd}_{gg}.json')))['period_deg']
    far = lambda t: min(min(abs(t - e), per - abs(t - e)) for e in evs) if evs else 0
    r = max((x for x in gen if x.get('certified')), key=lambda x: far(x['theta_deg']))     # the sample farthest from every special angle
    s, nc, npl = scene(kd, gg, r); sc.append(s)
    meta.append({'group': gg, 'theta_deg': r['theta_deg'], 'tan': r['tan_theta'], 'copies': nc, 'planes': npl, 'corners': r['corners'], 'faces': r['faces'],
                 'identified': r['identified'], 'sym_group': r['sym_group'], 'chirality': r['chirality'], 'edge_classes': len(r['edge_lengths']),
                 'regular_faced': r['regular_faced'], 'generic': True})
    write(os.path.join(OUT, f'kind{kd}.html'), sc); sel[kd] = meta
    print('kind', kd, [(m['group'], round(m['theta_deg'], 4), m['corners'], m['identified'], m['generic']) for m in meta])
json.dump(sel, open(os.path.join(L, 'figsel.json'), 'w'), indent=1)
from pacioli import controls
print('FINAL ok' if controls() and len(sel) == 5 else 'FINAL FAIL')
