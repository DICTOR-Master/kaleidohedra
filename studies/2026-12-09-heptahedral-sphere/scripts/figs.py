# DICTO · dictospheres.com — scenes for the heptahedral sphere cards (house three.js renderer, render3d.py of 2026-12-04-ekp-vacuus,
# unchanged; mesh helpers and label palette of 2026-12-08-lattice-cell-figures). Reads renders/data/f<f>.pkl (sphere.py). Fill H (pits
# filled to the hull of the body). Colours label kinds: heptahedron kinds first, then filler kinds; a neutral palette, not app colours.
# Writes renders/html/f<f>.html (0 whole, 1 see-through, 2 pulled apart by kind, 3 one piece of each kind) and renders/html/cmp.html
# (0-3: f = 1..4 whole, same view; 4: f = 1 with the star fill). Checks: piece counts per scene equal sphere.py's; every kind present.
# With Claude (Anthropic).
import os, pickle, importlib.util
import numpy as np
from common import STUDY, LCF
spec = importlib.util.spec_from_file_location('lcf', os.path.join(LCF, 'common.py')); lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
KIND, poly_part, frame, write = lcf.KIND, lcf.poly_part, lcf.frame, lcf.write
DATA = os.path.join(STUDY, 'renders', 'data'); OUT = os.path.join(STUDY, 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
DIR = np.array([0.30, 0.42, 0.86]); DIR /= np.linalg.norm(DIR)
ok = True

def pieces(d, fill='H'):
    """[(kind index, V, faces, is_filler)]; filler kinds numbered after the heptahedron kinds."""
    out = [(k, V, F, False) for V, F, k in d['hepta']]
    src, lab = (d['pits'], d['plab']) if fill == 'H' else (d['stars'], d['slab'])
    out += [(d['nk'] + l, V, F, True) for (V, F), l in zip(src, lab)]
    return out

def part(V, F, k, alpha=1.0, rad=0.0016, shift=0.0):
    V = np.asarray(V, float); c = V.mean(0); V = V + shift * c / np.linalg.norm(c)
    return poly_part(V, F, KIND[k], alpha, rad)

def scene(parts, pad=1.06, dirv=DIR):
    PP = np.vstack([np.array(p['v']) for p in parts]); E, dd = frame(PP, dirv, pad); return {'E': E, 'dir': dd, 'parts': parts}

def rot_to(u, w):
    u = u / np.linalg.norm(u); w = w / np.linalg.norm(w); v = np.cross(u, w); s = np.linalg.norm(v); c = u @ w
    if s < 1e-12: return np.eye(3) if c > 0 else -np.eye(3)
    K = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + K + K @ K * ((1 - c) / s ** 2)

cmp = []
for f in (1, 2, 3, 4):
    d = pickle.load(open(os.path.join(DATA, f'f{f}.pkl'), 'rb')); pc = pieces(d); nk = d['nk'] + max(d['plab']) + 1
    rad = 0.0022 / (1 + 0.25 * (f - 1))
    whole = [part(V, F, k, rad=rad) for k, V, F, _ in pc]
    see = [part(V, F, k, alpha=(1.0 if fil else 0.22), rad=rad * (1.0 if fil else 0.6)) for k, V, F, fil in pc]
    R = d['R']; push = lambda k: R * (0.10 + 0.07 * k) * (1.4 if f == 1 else 1.0 / f ** 0.5)
    apart = [part(V, F, k, rad=rad, shift=push(k)) for k, V, F, _ in pc]
    # one of each kind, outward axis turned to the viewer's upper side, in a row across the view
    x_ax = np.cross([0, 1, 0], DIR); x_ax /= np.linalg.norm(x_ax); up = np.cross(DIR, x_ax)
    reps = [next(p for p in pc if p[0] == k) for k in range(nk)]; row = []; xpos = 0.0
    sizes = []
    for k, V, F, fil in reps:
        V = np.asarray(V, float); c = V.mean(0); M = rot_to(c, 0.9 * DIR + up); W = (V - c) @ M.T; w = np.ptp(W @ x_ax); sizes.append((W, F, k, w))
    gap = 0.25 * max(s[3] for s in sizes); tot = sum(s[3] for s in sizes) + gap * (len(sizes) - 1); xpos = -tot / 2
    for W, F, k, w in sizes:
        lo = (W @ x_ax).min(); row.append(poly_part(W + (xpos - lo) * x_ax, F, KIND[k], 1.0, 0.0030)); xpos += w + gap
    sc = [scene(whole), scene(see), scene(apart, 1.04), scene(row, 1.08)]
    write(os.path.join(OUT, f'f{f}.html'), sc)
    n_ok = len(whole) == len(see) == len(apart) == 30 * f * f + 2 and len(row) == nk and {p[0] for p in pc} == set(range(nk))
    print(f'f = {f}: {len(whole)} pieces ({len(d["hepta"])} heptahedra + {len(d["pits"])} pit pieces), {nk} kinds; scenes written:', n_ok)
    ok &= n_ok; cmp.append(scene(whole))
d = pickle.load(open(os.path.join(DATA, 'f1.pkl'), 'rb'))
s1 = [part(V, F, k, rad=0.0022) for k, V, F, _ in pieces(d, 'S')]; cmp.append(scene(s1))
E = max(s['E'] for s in cmp)
for s in cmp: s['E'] = E                 # one scale for the comparison: all spheres have circumradius R
write(os.path.join(OUT, 'cmp.html'), cmp)
print('comparison scenes', len(cmp))
print('FINAL ok' if ok and len(cmp) == 5 else 'FINAL FAIL')
