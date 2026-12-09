# DICTO · dictospheres.com — scenes for the paper "Which Golden Zonohedra Fill Space" (draft of 9 Dec 2026), house three.js renderer
# render3d.py (2026-12-04-ekp-vacuus, unchanged) through the helpers of 2026-12-08-lattice-cell-figures/common.py. With Claude (Anthropic).
# Writes renders/html/paper.html, scenes:
#   0  the rhombic icosahedron (equal lengths), opaque neutral faces, every edge a tube coloured by its dihedral angle (108 / 144);
#   1  the rhombic icosahedron cut into its 80 heptahedra (#126), coloured by the 4 kinds, pulled apart from the centre;
#   2-5 one heptahedron of each kind (each at its own scale).
# Checks (FINAL ok only if all hold): 40 edges, 10 at 108 and 30 at 144 (= data/golden_zonohedra.json); every zone 2 x 108 and 6 x 144;
# 80 heptahedra in 4 kinds of 20. Colours are labels (angle classes, kinds), a neutral palette, not app colours.
import os, json, pickle, importlib.util
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts', 'common.py'))
lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
KIND, poly_part, frame, write, hepta_part, line_part = lcf.KIND, lcf.poly_part, lcf.frame, lcf.write, lcf.hepta_part, lcf.line_part
geo = pickle.load(open(os.path.join(STUDY, 'data', 'golden_zonohedra_geo.pkl'), 'rb'))
OUT = os.path.join(STUDY, 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
C108, C144, FACE = '#6f9a8d', '#d6b46a', '#8f8a80'
KCOL = [KIND[0], KIND[2], KIND[5], KIND[6]]
DIR = np.array([0.31, 0.47, 0.83]); DIR /= np.linalg.norm(DIR)
ok = True

g = geo['rhombic icosahedron']; F = [np.array(f, float) for f in g['F']]
P = []; idx = []
for f in F:
    h = []
    for p in f:
        for k, q in enumerate(P):
            if np.linalg.norm(p - q) < 1e-9: h.append(k); break
        else: P.append(p); h.append(len(P) - 1)
    idx.append(h)
P = np.array(P); c0 = P.mean(0); ok &= np.linalg.norm(c0) < 1e-9
def normal(f):
    n = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]]); n /= np.linalg.norm(n); return n if n @ P[f[0]] > 0 else -n
edges = {}
for fi, f in enumerate(idx):
    for i in range(4): edges.setdefault(tuple(sorted((f[i], f[(i + 1) % 4]))), []).append(fi)
ang = {}
for e, fs in edges.items():
    assert len(fs) == 2
    a = 180 - np.degrees(np.arccos(np.clip(normal(idx[fs[0]]) @ normal(idx[fs[1]]), -1, 1))); ang[e] = int(round(a)); ok &= abs(a - round(a)) < 1e-9
cnt = {a: sum(1 for v in ang.values() if v == a) for a in set(ang.values())}
print('edges', len(ang), 'by angle', cnt); ok &= len(ang) == 40 and cnt == {108: 10, 144: 30}
# per zone (edge direction up to sign)
zones = {}
for (a, b), v in ang.items():
    d = P[b] - P[a]; d /= np.linalg.norm(d); d = d if (d[np.argmax(np.abs(d) > 1e-9)] > 0) else -d
    key = tuple(np.round(d, 6)); zones.setdefault(key, []).append(v)
zs = [sorted(v) for v in zones.values()]; print('zones', len(zs), zs[0]); ok &= len(zs) == 5 and all(z == [108] * 2 + [144] * 6 for z in zs)

sc = []
part = poly_part(P, idx, FACE, 1.0, 0.0, edges=False)
for (a, b), v in ang.items():
    part['tubes'].append([int(a), int(b), C108 if v == 108 else C144, '#1a140e'])
part['rad'] = 0.011
# view: the direction (on a fixed grid of the sphere) that shows the most 108-degree edge length on the near side
best = None
for th in np.linspace(0.15, np.pi - 0.15, 24):
    for ph in np.linspace(0, 2 * np.pi, 48, endpoint=False):
        v = np.array([np.sin(th) * np.cos(ph), np.cos(th), np.sin(th) * np.sin(ph)])
        if abs(v[1]) > 0.8: continue
        L = 0.0
        for (a, b), w in ang.items():
            if w == 108 and max(normal(idx[fi]) @ v for fi in edges[(a, b)]) > 0.05:
                dd = P[b] - P[a]; L += np.linalg.norm(dd - (dd @ v) * v)
        if best is None or L > best[0] + 1e-9: best = (L, v)
VIEW0 = best[1]; print('view for the angle scene', np.round(VIEW0, 3), 'visible 108 length', round(best[0], 3))
E, d = frame(P, VIEW0, 1.12); sc.append({'E': E, 'dir': d, 'parts': [part]})

tets = []
for f, c in zip(g['F'], g['centres']):
    for k in range(4): tets.append((np.zeros(3), np.array(c, float), np.array(f[k], float), np.array(f[(k + 1) % 4], float)))
lab, nk = lcf.kinds_checked(tets); ok &= nk == 4 and all(lab.count(k) == 20 for k in range(4))
parts = []
for t, l in zip(tets, lab):
    cen = (t[1] + t[2] + t[3]) / 3; parts.append(hepta_part(t, KCOL[l], shift=0.32 * cen, alpha=1.0, rad=0.004))
PP = np.vstack([np.array(p['v']) for p in parts]); E, d = frame(PP, DIR, 1.12); sc.append({'E': E, 'dir': d, 'parts': parts})
for k in range(4):
    t = tets[lab.index(k)]; p = hepta_part(t, KCOL[k], shift=-np.mean(lcf.hepta(*t)[0], 0), alpha=1.0, rad=0.006)
    V = np.array(p['v']); E, d = frame(V, lcf.pca_dir(V), 1.18); sc.append({'E': E, 'dir': d, 'parts': [p]})
print('scenes', len(sc), 'heptahedra', len(tets), 'kinds', nk)
write(os.path.join(OUT, 'paper.html'), sc)
json.dump({'edges_by_angle': {str(k): v for k, v in cnt.items()}, 'zones': zs, 'kinds': nk}, open(os.path.join(STUDY, 'data', 'paper_figs.json'), 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
