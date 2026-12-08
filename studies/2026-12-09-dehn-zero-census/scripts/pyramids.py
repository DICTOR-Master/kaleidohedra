# DICTO · dictospheres.com — Dehn invariants of the centre pyramids (apex at the centre, base one face) of the Platonic and Archimedean
# solids and of the prisms and antiprisms n = 3..12 (the Catalan solids: Proposition 2 of the draft, exact). One pyramid per congruence
# class of faces. D = sum length (x) angle, decided by census_lib.dehn_general (angle basis mod Q pi and length sums by PSLQ at 85 digits;
# numerical). For the Dehn-zero pyramids: the local edge-angle test and the heptahedral cut of the pyramid from its apex (base split at its
# corner mean). With Claude (Anthropic).
import json, os, itertools
import mpmath as mp
from census_lib import *
HERE = os.path.dirname(os.path.abspath(__file__)); DATA = os.path.join(HERE, '..', 'data')
app = json.load(open(os.path.join(DATA, 'app_solids.json')))
exec(open(os.path.join(HERE, 'census.py')).read().split('solids = []')[0].split("ONLY =")[0])   # prism() and the tables
def prism_(n, anti=False):
    src = open(os.path.join(HERE, 'census.py')).read(); g = {}
    exec(src[src.index('def prism'):src.index('solids = []')], {**globals(), **g}, g); return g['prism'](n, anti)
items = []
for sid in ['D4', 'D8', 'D20', 'CUBE', 'DODECAHEDRON'] + [k for k, v in app.items() if v['family'] == 'ARCHIMEDEAN']:
    s = app[sid]; Vf = np.array(s['vertices'], float); F = faces_outward(Vf, s['faces']); Vm, _ = refine(Vf, F)
    items.append((sid, s['name'], Vm, F))
for n in range(3, 13):
    for anti in (False, True):
        V, F = prism_(n, anti); items.append((('ANTIPRISM_' if anti else 'PRISM_') + str(n), f"{n}-gonal {'antiprism' if anti else 'prism'}", V, F))
rows = []; ok = True
for sid, name, V, F in items:
    O = [sum(v[k] for v in V) / len(V) for k in range(3)]
    classes = {}
    for f in F:
        P = [O] + [V[i] for i in f]
        key = tuple(mp.nstr(d, 30) for d in sorted(mp.sqrt(sum((p[k] - q[k]) ** 2 for k in range(3))) for p, q in itertools.combinations(P, 2)))
        classes.setdefault(key, []).append(f)
    for key, fs in classes.items():
        f = fs[0]; P = [O] + [V[i] for i in f]; Fp = [list(range(1, len(f) + 1))] + [[0, i + 1, (i + 1) % len(f) + 1] for i in range(len(f))]
        Pf = np.array([[float(t) for t in p] for p in P]); Fp = faces_outward(Pf, Fp)
        ed = edges_dihedrals(P, Fp)
        zero, coef, basis = dehn_general([(L, t) for *_, L, t in ed])
        row = {'solid': name, 'id': sid, 'face': len(f), 'count': len(fs), 'dehn_zero': zero, 'basis_deg': basis, 'coefficients': coef,
               'dihedrals_deg': sorted(set(round(float(t * 180 / mp.pi), 6) for *_, t in ed))}
        if zero:
            lt = local_edge_test_mp(distinct([t for *_, t in ed]))
            row['local_test_blocks'] = [a for a, v in lt.items() if not v]
            T, kinds = hepta_cut(P, [Fp[0]], O=O)   # the pyramid's own cut: cones from the apex over the base only
            row['hepta'] = {'pieces': len(T), 'kinds': len(kinds), 'kind_list': [{'n': k['n'], 'achiral': k['achiral'], 'hands': [k['hands'][1], k['hands'][-1]]} for k in kinds.values()]}
        rows.append(row)
        print(f"{name:34s} {len(f)}-gon pyramid x{len(fs):3d}: dihedrals {row['dihedrals_deg']} -> {'ZERO' if zero else 'nonzero'} "
              f"{row.get('local_test_blocks', '')} {row.get('hepta', '')}", flush=True)
json.dump(rows, open(os.path.join(DATA, 'pyramids.json'), 'w'), indent=1)
by = {(r['id'], r['face']): r for r in rows}
# controls: cube pyramid zero (tiles: six make a cube); tetrahedron and octahedron pyramids nonzero (#44); dodecahedron pyramid nonzero
ctl = [by[('CUBE', 4)]['dehn_zero'], not by[('D4', 3)]['dehn_zero'], not by[('D8', 3)]['dehn_zero'], not by[('DODECAHEDRON', 5)]['dehn_zero']]
print('controls', ctl)
print('zero pyramids:', [(r['solid'], r['face']) for r in rows if r['dehn_zero']])
print('FINAL ok' if all(ctl) else 'FINAL FAIL')
