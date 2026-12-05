#!/usr/bin/env python3
"""Render (b): the layer of 72 cells between the Penta-die and GP(2,1), pulled apart; one Scutoid-Frustum alone.
With Claude (Anthropic). Geometry: data/scutoid_frusta_layer.json (layer.py). Neutral tones (no element colours): sand for
the 60 Scutoid-Frusta, slate for the 12 frusta; orange marks each Scutoid-Frustum's new edge on GP(2,1) and its corner on the
Penta-die (where four cells meet).
Usage (from the study folder): scripts/render_layer.py OUT.png LOGO.png RENDER_CLEO.py
"""
import sys, json, numpy as np
sys.path.insert(0, 'scripts')
from render_lib import *
OUT, LOGO = sys.argv[1], sys.argv[2]
from common import PENT, TWOFOLD
from PIL import Image, ImageDraw, ImageFont
L = json.load(open('data/scutoid_frusta_layer.json'))
SLATE, SAND, ORANGE = np.array([140, 152, 170]) / 255, np.array([222, 204, 166]) / 255, np.array([226, 118, 30]) / 255
parts = {}
def cell_tris(c, shift, gid0):
    out = []
    for a, b, cc, part in c['triangles']:
        g = parts.setdefault((c['face'], part), len(parts))
        out.append((np.array(a) + shift, np.array(b) + shift, np.array(cc) + shift, SAND if c['face'] >= 12 else SLATE, g))
    return out
def marks(c, shift):
    """new edge on the outer end (the outer-end side not matched by an inner side) and the inner corner where four cells meet"""
    outer = [t for t in c['triangles'] if t[3] == 'outer']; inner = [t for t in c['triangles'] if t[3] == 'inner']
    key = lambda p: tuple(np.round(p, 8))
    def boundary(tris):
        E = {}
        for a, b, cc, _ in tris:
            for x, y in ((a, b), (b, cc), (cc, a)):
                E[(key(x), key(y))] = (x, y)
        return [v for k, v in E.items() if (k[1], k[0]) not in E]
    ob = boundary(outer)
    # the new edge: the outer side whose strip (side triangles touching both ends) ends in a single inner point
    side = {}
    for a, b, cc, part in c['triangles']:
        if part.startswith('side'): side.setdefault(part, []).append(np.array([a, b, cc]))
    ip = {key(p) for a, b, cc, _ in inner for p in (a, b, cc)}
    segs, dots = [], []
    for x, y in ob:
        x, y = np.array(x), np.array(y)
        for pt, T in side.items():
            P = np.vstack(T)
            if min(np.linalg.norm(P - x, axis=1)) < 1e-8 and min(np.linalg.norm(P - y, axis=1)) < 1e-8:
                inn = {key(p) for p in P} & ip
                if len(inn) == 1:
                    segs.append((x + shift, y + shift, ORANGE, 6)); dots.append((np.array(list(inn)[0]) + shift, ORANGE, 5))
    return segs, dots
cells = L['cells']
VIEW = un([0.62, 0.70, 0.36])
tris, segs, dots = [], [], []
nSF = 0
for c in cells:
    P = np.array([p for t in c['triangles'] for p in t[:3]]); u = un(P.mean(0))
    if u @ VIEW < 0.15: continue
    shift = 0.75 * u
    tris += cell_tris(c, shift, 0)
    if c['face'] >= 12:
        s, d = marks(c, shift); segs += s; dots += d; nSF += 1
lim = max(np.linalg.norm(t[k]) for t in tris for k in range(3)) * 1.03
R = view(VIEW)
big = rtris(tris, R, lim, np.zeros(3), size=1300, segs=segs, dots=dots)
# one Scutoid-Frustum alone (cell 12), two views
c = cells[12]; P = np.array([p for t in c['triangles'] for p in t[:3]]); cen = (P.min(0) + P.max(0)) / 2; ax = un(P.mean(0))
s1, d1 = marks(c, -cen)
assert len(s1) == 1
e = s1[0][1] - s1[0][0]; side_dir = un(np.cross(ax, e))
mid = (s1[0][0] + s1[0][1]) / 2
def vw(d, up):
    d = un(d); r = un(np.cross(up, d)); u = np.cross(d, r); return np.array([r, u, d])
# side view looking at the strip of the new edge; outer end up on screen
toward = un(mid - (mid @ ax) * ax)
Ra = vw(un(toward + 0.35 * ax), ax)
Rb = vw(un(ax + 0.6 * toward), np.cross(ax, toward))
one = [(a - cen, b - cen, cc - cen, col, g) for a, b, cc, col, g in cell_tris(c, 0, 0)]
ext = np.abs(P - cen).max() * 1.25
ia = rtris(one, Ra, ext, np.zeros(3), size=620, segs=s1, dots=d1)
ib = rtris(one, Rb, ext, np.zeros(3), size=620, segs=s1, dots=d1)
W = 1300 + 620 + 60; Hh = 90 + 1300 + 110
cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 28); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 21)
dr.text((24, 16), 'From the Penta-die to GP(2,1): a layer of 60 Scutoid-Frusta and 12 frusta', fill=(30, 30, 30), font=fb)
cv.paste(big, (10, 80))
x = 1300 + 40
cv.paste(ia, (x, 80)); cv.paste(ib, (x, 80 + 640))
dr.text((x + 10, 80 + 600), '(b) one Scutoid-Frustum: side view', fill=(30, 30, 30), font=fr)
dr.text((x + 10, 80 + 640 + 600), '(c) the same, from outside (hexagon end)', fill=(30, 30, 30), font=fr)
dr.text((24, 80 + 1300 + 4), f'(a) the 72 cells pulled apart (front half: {nSF} Scutoid-Frusta shown). Sand: Scutoid-Frusta, pentagon on the Penta-die (inside) to hexagon on '
        'GP(2,1) (outside);', fill=(30, 30, 30), font=fr)
dr.text((24, 80 + 1300 + 32), 'slate: frusta on the five-fold axes, pentagon to pentagon (turned 13.1 degrees). Orange: each new edge, and the Penta-die corner '
        'where four cells meet.', fill=(30, 30, 30), font=fr)
dr.text((24, 80 + 1300 + 60), 'Side walls: the morph surfaces at t = 0, 0.1, ..., 1 stacked radially (radius 1 to 1.6), ruled between levels.', fill=(90, 90, 90), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (W - lg.width - 14, 8), lg)
cv.save(OUT)
print('FINAL ok' if nSF > 20 else 'FINAL FAIL')
