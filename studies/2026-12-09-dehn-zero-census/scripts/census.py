# DICTO · dictospheres.com — Dehn-zero census of the regular-faced solids (5 Platonic, 13 Archimedean, 92 Johnson, prisms and antiprisms
# n = 3..12) and of the centre pyramids of the solids with a centre (Platonic, Archimedean, prisms, antiprisms); the Catalan solids are
# Proposition 2 of the draft (exact, study 2026-12-09-centre-pyramids). For every Dehn-zero member: the local edge-angle test (Chentouf-Sun
# Prop. 2.3 / Theorem 3 step 1) and the heptahedral cut (pieces, kinds, chirality, hands). Writes data/census.json. With Claude (Anthropic).
# Precision: corners refined to ~80 digits from the app's double-precision corners (census_lib.refine; residual printed); prisms and
# antiprisms generated in closed form at 90 digits. Dehn tests by PSLQ with every relation re-checked at 85 digits: a NUMERICAL decision at
# that precision, not an exact proof (exact statements for the zero members are made separately in the README).
import json, os, sys, time
from fractions import Fraction as Fr
import mpmath as mp
from census_lib import *
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data')
app = json.load(open(os.path.join(DATA, 'app_solids.json')))
J_OF_D = {'D6': 'J12', 'D10': 'J13', 'D12': 'J84', 'D14': 'J51', 'D16': 'J17'}
PLATONIC = {'D4': 'tetrahedron', 'D8': 'octahedron', 'D20': 'icosahedron', 'CUBE': 'cube', 'DODECAHEDRON': 'dodecahedron'}
ONLY = sys.argv[1] if len(sys.argv) > 1 else None
log = lambda *a: print(*a, flush=True)


def prism(n, anti=False):
    R = 1 / (2 * mp.sin(mp.pi / n))
    if not anti:
        h = mp.mpf(1)
        V = [[R * mp.cos(2 * mp.pi * k / n), R * mp.sin(2 * mp.pi * k / n), s * h / 2] for s in (-1, 1) for k in range(n)]
        F = [list(range(n)), list(range(n, 2 * n))] + [[k, (k + 1) % n, n + (k + 1) % n, n + k] for k in range(n)]
    else:
        h = mp.sqrt(1 - (R * R) * (2 - 2 * mp.cos(mp.pi / n)))      # lateral edge 1: (2R sin(pi/2n))^2 + h^2 = 1
        V = [[R * mp.cos(2 * mp.pi * k / n), R * mp.sin(2 * mp.pi * k / n), -h / 2] for k in range(n)] + \
            [[R * mp.cos(2 * mp.pi * (k + mp.mpf(1) / 2) / n), R * mp.sin(2 * mp.pi * (k + mp.mpf(1) / 2) / n), h / 2] for k in range(n)]
        F = [list(range(n)), list(range(n, 2 * n))] + [[k, (k + 1) % n, n + k] for k in range(n)] + [[n + k, (k + 1) % n, n + (k + 1) % n] for k in range(n)]
    Vf = np.array([[float(t) for t in v] for v in V]); F = faces_outward(Vf, F)
    return V, F


solids = []   # (family, id, name, V(mp), F, residual)
for sid, s in app.items():
    fam = s['family']
    if fam in ('PRISMS', 'ANTIPRISMS') and sid != 'CUBE': continue
    if fam == 'DELTAHEDRA' and sid not in PLATONIC and sid not in J_OF_D: continue
    if fam == 'PRISMS' and sid == 'CUBE': fam = 'PLATONIC'
    if sid in PLATONIC: fam = 'PLATONIC'
    if sid in J_OF_D: fam = 'JOHNSON'
    name = PLATONIC.get(sid, s['name'])
    if sid in J_OF_D: name = f"{J_OF_D[sid]} {s['name']}"
    elif fam == 'JOHNSON': name = sid.split('_')[0] + ' ' + s['name']
    solids.append((fam, sid, name, s['vertices'], s['faces']))
gen = []
for n in range(3, 13):
    gen.append(('PRISM', f'PRISM_{n}', f'{n}-gonal prism', *prism(n)))
    gen.append(('ANTIPRISM', f'ANTIPRISM_{n}', f'{n}-gonal antiprism', *prism(n, True)))
if ONLY: solids = [s for s in solids if ONLY in s[1]]; gen = [g for g in gen if ONLY in g[1]]
seen = set(); rows = []
t0 = time.time()
for fam, sid, name, V, F in solids + [(g[0], g[1], g[2], g[3], g[4]) for g in gen]:
    if sid in seen: continue
    seen.add(sid)
    if fam in ('PRISM', 'ANTIPRISM'): Vm, res = V, mp.mpf(0)
    else:
        Vf = np.array(V, float); F = faces_outward(Vf, F); Vm, res = refine(Vf, F)
    ed = edges_dihedrals(Vm, F)
    Lmax = max(abs(L - 1) for *_, L, _ in ed)
    S = sum(t for *_, t in ed)
    r = rational_multiple_of_pi(S)
    angs = distinct([t for *_, t in ed])
    row = {'family': fam, 'id': sid, 'name': name, 'V': len(Vm), 'E': len(ed), 'F': len(F), 'residual': float(res), 'edge_dev': float(Lmax),
           'dihedrals_deg': sorted(set(round(float(a * 180 / mp.pi), 9) for a in angs)), 'S_over_pi': float(S / mp.pi),
           'dehn_zero': r is not None, 'S_rational': None if r is None else f'{r[0]}/{r[1]}'}
    # the Dehn-zero members: per-angle rationality and the local edge test
    if r is not None:
        rat = [rational_multiple_of_pi(a) for a in angs]
        row['all_angles_rational'] = all(x is not None for x in rat)
        lt = local_edge_test_mp(angs)
        row['local_test'] = {str(a): v for a, v in lt.items()}
        row['local_test_blocks'] = [a for a, v in lt.items() if not v]
        T, kinds = hepta_cut(Vm, F)
        row['hepta'] = {'pieces': len(T), 'kinds': len(kinds), 'chiral_kinds': sum(1 for k in kinds.values() if not k['achiral']),
                        'kind_list': [{'n': k['n'], 'achiral': k['achiral'], 'hands': [k['hands'][1], k['hands'][-1]]} for k in kinds.values()]}
    rows.append(row)
    log(f"{fam:10s} {name:52s} V{row['V']:4d} res {row['residual']:.1e} edge {row['edge_dev']:.1e} S/pi {row['S_over_pi']:.12f} "
        f"{'ZERO ' + row['S_rational'] if r else 'nonzero'} {row.get('local_test_blocks', '')} {row.get('hepta', {}).get('pieces', '')} "
        f"{row.get('hepta', {}).get('kinds', '')}  [{time.time() - t0:.0f}s]")
json.dump(rows, open(os.path.join(DATA, 'census' + ('-' + ONLY if ONLY else '') + '.json'), 'w'), indent=1)
# controls
by = {r['id']: r for r in rows}
ctl = []
def chk(sid, key, want):
    if sid in by: ctl.append(by[sid][key] == want); log('control', sid, key, by[sid][key], 'want', want)
chk('CUBE', 'dehn_zero', True); chk('TRUNCATED_OCTAHEDRON', 'dehn_zero', True); chk('J26_GYROBIFASTIGIUM', 'dehn_zero', True)
chk('D4', 'dehn_zero', False); chk('D8', 'dehn_zero', False); chk('DODECAHEDRON', 'dehn_zero', False)
for n in range(3, 13): chk(f'PRISM_{n}', 'dehn_zero', True)
ok = all(ctl) and all(r['residual'] < 1e-60 and r['edge_dev'] < 1e-60 for r in rows)
log('zero members:', [r['name'] for r in rows if r['dehn_zero']])
log('FINAL ok' if ok else 'FINAL FAIL')
