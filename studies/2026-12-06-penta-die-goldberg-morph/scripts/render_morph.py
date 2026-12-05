#!/usr/bin/env python3
"""Render (a): GP(1,2) <- Penta-die -> GP(2,1) at t = -1, -1/2, 0, 1/2, 1, down a two-fold axis and in a general view.
With Claude (Anthropic). Geometry: the morph of morph.py (data/morph_samples.json: parameters linear in |t|; corners as
plane triples). Neutral tones (no element colours): slate for the 12 faces on the five-fold axes, sand for the 60 others;
the 30 new edges in orange (at t = 0 their 30 degree-4 corners as orange dots).
Usage (from the study folder): scripts/render_morph.py OUT.png LOGO.png RENDER_CLEO.py
"""
import sys, json, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
sys.path.insert(0, 'scripts')
from render_lib import *
OUT, LOGO = sys.argv[1], sys.argv[2]
from common import normals, vertex, TWOFOLD, ROT
from PIL import Image, ImageDraw, ImageFont
M = json.load(open('data/morph_samples.json'))
p0, p1 = np.array(M['params_at']['t0']), np.array(M['params_at']['t1'])
SLATE, SAND, ORANGE = np.array([140, 152, 170]) / 255, np.array([222, 204, 166]) / 255, np.array([226, 118, 30]) / 255
cols = [SLATE] * 12 + [SAND] * 60
def solid(t):
    p = p0 + abs(t) * (p1 - p0)
    if t < 0: p[1] = -p[1]
    trip = M['corner_triples_plus'] if t >= 0 else M['corner_triples_minus']
    F = M['faces_plus'] if t >= 0 else M['faces_minus']
    N = normals(p[0], p[1]); H = np.r_[p[2] * np.ones(12), p[3] * np.ones(60)]
    V = np.array([vertex(N, H, tr) for tr in trip])
    # the 30 new edges: corner pairs whose triples share the same two faces of a degree-4 die corner (sharing two faces, both
    # gaining); found as pairs of corners that coincide at t = 0
    V0 = np.array([vertex(normals(p0[0], 0), np.r_[np.ones(12), p0[3] * np.ones(60)], tr) for tr in trip])
    pairs = [(a, b) for a in range(140) for b in range(a + 1, 140) if np.linalg.norm(V0[a] - V0[b]) < 1e-9]
    assert len(pairs) == 30
    if t == 0:                                                    # draw the Penta-die itself (pentagons)
        G = []
        for f in F:
            g = [f[0]]
            for v in f[1:]:
                if np.linalg.norm(V[v] - V[g[-1]]) > 1e-12: g.append(v)
            if np.linalg.norm(V[g[-1]] - V[g[0]]) < 1e-12: g.pop()
            G.append(g)
        F = G
    return V, F, pairs
# a two-fold axis through a degree-4 corner; up = a five-fold axis perpendicular to it
ax = TWOFOLD[0]
def view_up(d, up):
    d = un(d); r = un(np.cross(up, d)); u = np.cross(d, r); return np.array([r, u, d])
from common import PENT
up = [p for p in PENT if abs(p @ ax) < 1e-9]
up = up[0] if up else un(np.cross(ax, [0.2, 0.3, 0.9]))
R2 = view_up(ax, up)
RG = view_up(un(ax + 0.55 * np.cross(ax, up) + 0.45 * up), up)
TS = [-1, -0.5, 0, 0.5, 1]
LAB = {-1: ('t = -1', 'GP(1,2), canonical'), -0.5: ('t = -1/2', 'GP(1,2)'), 0: ('t = 0', 'the Penta-die (Ih)'), 0.5: ('t = 1/2', 'GP(2,1)'), 1: ('t = 1', 'GP(2,1), canonical')}
S = 700
row = []
for R in (R2, RG):
    ims = []
    for t in TS:
        V, F, pairs = solid(t)
        tris = poly_tris(V, F, cols, 0)
        segs = [(V[a], V[b], ORANGE, 7) for a, b in pairs] if t != 0 else []
        dots = [(V[a], ORANGE, 6) for a, b in pairs] if t == 0 else []
        ims.append(rtris(tris, R, 1.18, np.zeros(3), size=S, segs=segs, dots=dots))
    row.append(ims)
W = 5 * S + 40; Hh = 100 + 2 * (S + 80) + 70
cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 30); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 24)
dr.text((24, 18), 'The Penta-die halfway between the two hands of the Goldberg polyhedron GP(2,1)', fill=(30, 30, 30), font=fb)
for j, ims in enumerate(row):
    y = 100 + j * (S + 80)
    for k, (t, im) in enumerate(zip(TS, ims)):
        cv.paste(im, (20 + k * S, y))
        if j == 0:
            a, b = LAB[t]; dr.text((20 + k * S + 30, y + S - 6), a, fill=(30, 30, 30), font=fb); dr.text((20 + k * S + 200, y + S - 2), b, fill=(80, 80, 80), font=fr)
    dr.text((24, y - 26), 'down a two-fold axis' if j == 0 else 'general view', fill=(110, 110, 110), font=fr)
dr.text((24, Hh - 48), 'Slate: the 12 faces on the five-fold axes (pentagons throughout). Sand: the 60 faces that are pentagons on the Penta-die and hexagons '
        'otherwise. Orange: the 30 new edges (dots: the 30 corners where four faces meet).', fill=(60, 60, 60), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (W - lg.width - 14, 8), lg)
cv.save(OUT)
nonblank = all(np.asarray(im).min() < 100 for ims in row for im in ims)
print('FINAL ok' if nonblank and len(row) == 2 and all(len(r) == 5 for r in row) else 'FINAL FAIL (a panel is blank or missing)')
