# DICTO · dictospheres.com — scenes for the scaling cards (house three.js renderer render3d.py of 2026-12-04-ekp-vacuus, unchanged; mesh
# helpers and label palette of 2026-12-08-lattice-cell-figures). Reads renders/data/rock.pkl (scaling.py). Colours label shells (shell 0 =
# the body, 1, 2, 3) and window pieces; a neutral palette, not app colours. Thin lines: the edges of the rock scaled by 1 + 2d/3 about O.
# Writes renders/html/rock.html (0 the rock, 1 its heptahedra, 2-4 depth 1-3 with the earlier shells see-through) and
# renders/html/affine.html (0-2 depth 3 of the rock, its shear and its stretch, one scale; 3 one vertex sector at depth 3 with the
# windows filled). Checks: piece counts per scene. With Claude (Anthropic).
import os, pickle, importlib.util
import numpy as np
from common import STUDY, LCF, HF
spec = importlib.util.spec_from_file_location('lcf', os.path.join(LCF, 'common.py')); lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
KIND, poly_part, line_part, frame, write = lcf.KIND, lcf.poly_part, lcf.line_part, lcf.frame, lcf.write
d = pickle.load(open(os.path.join(STUDY, 'renders', 'data', 'rock.pkl'), 'rb'))
OUT = os.path.join(STUDY, 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
SHELL = [KIND[0], KIND[1], KIND[2], KIND[3]]; WIN = KIND[4]; ROCK = KIND[10]; LINE = '#efe6d2'
ok = True

def outward(V, F):
    V = np.asarray(V, float); c = V.mean(0); out = []
    for f in F:
        n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]]); out.append(f if n @ (V[f[0]] - c) > 0 else f[::-1])
    return out

def piece(P, col, alpha=1.0, rad=0.0016):
    return poly_part(P, outward(P, HF), col, alpha, rad)

def outline(V, F, O, lam, rad=0.0020):
    E = sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in F for i in range(len(f))})
    S = O + lam * (np.asarray(V) - O); return [line_part(S[a], S[b], LINE, rad) for a, b in E]

def scene(parts, pad=1.06, E=None):
    PP = np.vstack([np.array(p['v']) for p in parts if p['t']]); E0, dd = frame(PP, DIR, pad); return {'E': E if E else E0, 'dir': dd, 'parts': parts}

def depth(src, k, last_solid=True, windows=False, alpha_old=0.14, alpha_new=1.0):
    parts = []
    for ci, lab, n, P in src['build'][k]:
        if lab == 'W' and not windows: continue
        sh = sum(n)
        if lab == 'W': parts.append(piece(P, WIN, 1.0))
        elif sh == k and last_solid: parts.append(piece(P, SHELL[sh], alpha_new, 0.0012))
        else: parts.append(piece(P, SHELL[sh], alpha_old, 0.0009))
    return parts

V, F, O = d['V'], d['F'], d['O']
DIR = np.array(lcf.pca_dir(V))                               # mostly along the rock's thinnest axis
rock = [poly_part(V, outward(V, F), ROCK, 1.0, 0.0025)]
body = [piece(P, SHELL[0]) for _, lab, n, P in d['build'][0]]
sc = [scene(rock), scene(body)]
for k in (1, 2, 3):
    parts = depth(d, k, alpha_new=0.42, alpha_old=0.22) + outline(V, F, O, (2 * k + 3) / 3)
    sc.append(scene(parts))
E3 = sc[-1]['E']
for s in sc[2:]: s['E'] = E3                                  # one scale for depths 1-3 (the rock and its body: their own scale)
sc[0]['E'] = sc[1]['E'] = max(sc[0]['E'], sc[1]['E'])
write(os.path.join(OUT, 'rock.html'), sc)
n_ok = len(body) == 72 and all(len([p for p in s['parts'] if p['t']]) == 72 * (k + 1) * (k + 2) * (k + 3) // 6 for k, s in zip((1, 2, 3), sc[2:]))
print('rock scenes', len(sc), 'piece counts', n_ok); ok &= n_ok

aff = []
for src in (d, d['shear'], d['stretch']):
    aff.append(scene(depth(src, 3) + outline(src['V'], src['F'], src['O'], 3.0)))
E = max(s['E'] for s in aff)
for s in aff: s['E'] = E
sec = [piece(P, WIN if lab == 'W' else SHELL[sum(n)]) for ci, lab, n, P in d['build'][3] if ci in d['sector_cones']]
aff.append(scene(sec, 1.08))
write(os.path.join(OUT, 'affine.html'), aff)
n_ok = len(sec) == 30 * len(d['sector_cones'])
print('affine scenes', len(aff), 'sector pieces', len(sec), n_ok); ok &= n_ok
print('FINAL ok' if ok else 'FINAL FAIL')
