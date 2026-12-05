#!/usr/bin/env python3
"""Render: the Penta-die's 360 DICTO Heptahedra (one in each tetrahedron from the centre; pulled apart), and its four kinds alone.
With Claude (Anthropic). Exact geometry of data/penta_die_heptahedra.json (double precision, from penta_hepta.py); the
renderer (solid faces, crisp edges, own z-buffer) is that of the study 2026-12-04-torus-sat-batch (render_cleo.py), loaded
up to its scene code as the other studies do. Neutral tones (no element colours): slate for the regular-face kind R,
three tans for the irregular-face kinds S, A, B (mirror twins A', B' a shade darker).
Usage (from the study folder): scripts/render_penta_hepta.py OUT.png LOGO.png RENDER_CLEO.py
"""
import sys, json, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)
d = json.load(open('data/penta_die_heptahedra.json'))
V = np.array(d['die']['vertices']); F = d['die']['faces']
kinds = {k['name']: k for k in d['kinds']}
TONE = {'R': np.array([140, 152, 170]), 'S': np.array([222, 204, 166]), 'A': np.array([201, 176, 132]), 'B': np.array([176, 146, 104])}
DARK = 0.80
def key(T):
    """kind name and handedness of a tetrahedron (O, F, a, b): matched to the kinds' tetrahedra by labelled edge lengths with
    O fixed (outer corners in any order); handedness = sign of the determinant under the matching order."""
    import itertools
    lens = lambda X: np.round([np.linalg.norm(X[1]), np.linalg.norm(X[2]), np.linalg.norm(X[3]),
                               np.linalg.norm(X[1] - X[2]), np.linalg.norm(X[2] - X[3]), np.linalg.norm(X[1] - X[3])], 7)
    for n, k in kinds.items():
        T0 = np.array(k['tetrahedron_OFab'])
        for p in itertools.permutations((1, 2, 3)):
            X = T[[0, *p]]
            if np.array_equal(lens(X), lens(T0)):
                return n, bool(np.sign(np.linalg.det(X[1:])) == np.sign(np.linalg.det(T0[1:])))
    raise ValueError('unmatched tetrahedron')
VIEW = un([0.62, 0.70, 0.36])
pieces, count = [], {}
for i, f in enumerate(F):
    c = V[f].mean(0); u = un(c)
    front = u @ VIEW > 0.2                                        # the front half is drawn; all 360 are counted
    for k in range(5):
        T = np.array([np.zeros(3), c, V[f[k]], V[f[(k + 1) % 5]]])
        n, same = key(T); count[(n, same)] = count.get((n, same), 0) + 1
        mid = (V[f[k]] + V[f[(k + 1) % 5]]) / 2
        shift = 0.9 * u + 1.5 * (mid - c)                        # out along the face, then apart within the face
        col = TONE[n] / 255 * (1 if (same or kinds[n]['heptahedron_achiral']) else DARK)
        H = np.array([T[0]] + [2 / 3 * T[a] + 1 / 3 * T[b] for a in (1, 2, 3) for b in range(4) if b != a])   # the #126 heptahedron of T
        if front: pieces.append((H + shift, col))
print('tetrahedra by kind (name, same hand as the listed one):', dict(sorted(count.items())))
lim = max(np.linalg.norm(P, axis=1).max() for P, _ in pieces) * 1.04
big = render(pieces, view(VIEW), lim, np.zeros(3))
def piece_view(P):
    """side view: the axis O -> hexagon horizontal on screen, the hexagon end turned toward the viewer"""
    O = P[0]; ax = un(P[1:].mean(0) - O)
    n1 = un(np.cross(ax, [0.3, 0.2, 0.93])); n2 = np.cross(ax, n1)
    dv = un(1.1 * ax + n1 + 0.45 * n2); r = un(ax - (ax @ dv) * dv); u = np.cross(dv, r)
    return np.array([r, u, dv])
small = []
for n in 'RSAB':
    P = np.array(kinds[n]['heptahedron_vertices']); c = (P.min(0) + P.max(0)) / 2
    R = piece_view(P); ext = np.abs((P - c) @ R.T)[:, :2].max() * 1.12
    im = render([(P, TONE[n] / 255)], R, ext, c)
    bb = Image.eval(im.convert('L'), lambda v: 255 - v).getbbox()
    small.append(im.crop((0, max(0, bb[1] - 30), im.width, min(im.height, bb[3] + 30))))
W, S, s = 1600, 1000, 380
hs = max(int(im.height * s / im.width) for im in small)
cv = Image.new('RGB', (W, 60 + S + 70 + hs + 90), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
dr.text((24, 14), 'The Penta-die cut into DICTO Heptahedra: 360 heptahedra, 4 kinds up to mirror', fill=(30, 30, 30), font=fb)
cv.paste(big.resize((S, S), Image.LANCZOS), ((W - S) // 2, 56))
dr.text((24, 60 + S), '(a) The 360 heptahedra, one in each tetrahedron (centre, face point, edge; 5 per face, from its corner mean), pulled apart,', fill=(30, 30, 30), font=fr)
dr.text((24, 82 + S), "front half shown. Slate: R (regular faces); tans: S, A, B (irregular faces), mirror twins A', B' darker.", fill=(30, 30, 30), font=fr)
lab = {'R': ('R', '60 (regular faces)'), 'S': ('S', '60 (on the mirror)'), 'A': ('A', "60 + 60 mirror twins A'"), 'B': ('B', "60 + 60 mirror twins B'")}
x0 = 24
for j, n in enumerate('RSAB'):
    x = x0 + j * (s + 10); y = 60 + S + 70
    im = small[j]; h = int(im.height * s / im.width)
    cv.paste(im.resize((s, h), Image.LANCZOS), (x, y + (hs - h) // 2)); y += hs - s
    k = kinds[n]; a, b = lab[n]
    dr.text((x + 6, y + s + 4), f'({chr(98 + j)}) heptahedron {a}: {b}', fill=(30, 30, 30), font=fr)
    dr.text((x + 6, y + s + 26), '3 triangles, 3 pentagons, 1 hexagon', fill=(30, 30, 30), font=fr)
    dr.text((x + 6, y + s + 48), f"volume {k['heptahedron_volume']:.6f}; " + ('achiral' if k['heptahedron_achiral'] else 'chiral'), fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
cv.save(OUT)
ok = all(count.get((n, h), 0) == 60 for n in 'AB' for h in (True, False)) and 0 < len(pieces) < 360 and sum(count.values()) == 360 and sum(v for (n, _), v in count.items() if n == 'R') == 60
print('FINAL ok' if ok else 'FINAL FAIL')
