# DICTO · dictospheres.com — scenes for the golden zonohedra card (house three.js renderer render3d.py of 2026-12-04-ekp-vacuus, unchanged;
# mesh helpers and neutral label palette of 2026-12-08-lattice-cell-figures). Reads data/golden_zonohedra_geo.pkl and
# data/golden_zonohedra.json (golden_zono.py, FINAL ok). Writes renders/html/family.html: one scene per member (28, in table order), then
# the rhombic icosahedron cut into its 80 heptahedra (#126, coloured by the 4 kinds, pulled slightly apart). Colours are labels only
# (tilers / non-tilers / kinds), a neutral palette, not app colours. With Claude (Anthropic).
import os, json, pickle, importlib.util
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
LCF = os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts')
spec = importlib.util.spec_from_file_location('lcf', os.path.join(LCF, 'common.py')); lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
KIND, poly_part, frame, write, hepta_part = lcf.KIND, lcf.poly_part, lcf.frame, lcf.write, lcf.hepta_part
geo = pickle.load(open(os.path.join(STUDY, 'data', 'golden_zonohedra_geo.pkl'), 'rb'))
rows = json.load(open(os.path.join(STUDY, 'data', 'golden_zonohedra.json')))
OUT = os.path.join(STUDY, 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
TILE, NOT = KIND[1], KIND[9]
DIR = np.array([0.31, 0.47, 0.83]); DIR /= np.linalg.norm(DIR)
ok = True

def mesh(F):
    P = []; idx = []
    for f in F:
        g = []
        for p in f:
            for k, q in enumerate(P):
                if np.linalg.norm(np.subtract(p, q)) < 1e-9: g.append(k); break
            else: P.append(list(p)); g.append(len(P) - 1)
        idx.append(g)
    return np.array(P), idx

sc = []
for r in rows:
    g = geo[r['member']]; V, F = mesh(g['F'])
    euler = len(V) - (2 * len(F)) + len(F) == 2           # rhombic faces: E = 2F
    ok &= euler
    col = TILE if r['verdict'].startswith('tiles') else NOT
    E, d = frame(V, DIR, 1.10); sc.append({'E': E, 'dir': d, 'parts': [poly_part(V, F, col, 1.0, 0.006 * E / 2)]})
# the rhombic icosahedron (equal lengths) cut into heptahedra, coloured by kind
g = geo['rhombic icosahedron']; tets = []
for f, c in zip(g['F'], g['centres']):
    for k in range(4): tets.append((np.zeros(3), np.array(c), np.array(f[k]), np.array(f[(k + 1) % 4])))
lab, nk = lcf.kinds_checked(tets)
parts = []
for t, l in zip(tets, lab):
    cen = (t[1] + t[2] + t[3]) / 3; parts.append(hepta_part(t, KIND[[0, 2, 5, 6][l]], shift=0.12 * cen, alpha=1.0, rad=0.004))
PP = np.vstack([np.array(p['v']) for p in parts]); E, d = frame(PP, DIR, 1.08); sc.append({'E': E, 'dir': d, 'parts': parts})
print('scenes', len(sc), 'heptahedra', len(tets), 'kinds', nk); ok &= len(sc) == 29 and len(tets) == 80 and nk == 4
write(os.path.join(OUT, 'family.html'), sc)
print('FINAL ok' if ok else 'FINAL FAIL')
