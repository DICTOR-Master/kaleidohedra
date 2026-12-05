# DICTO's origin point (6 Dec 2026, recalled): "a tetrahedron with four tetrahedra touching point to point and rotated so they could form
# the basis of a larger truncated tetrahedron"; "just so the outer flat triangles aligned perfectly as a truncated tetrahedron".
# With Claude (Anthropic). Exact construction (checked in floating point here; all values are simple surds):
# truncated tetrahedron TT of edge a = 1 (the tetrahedron of edge 3 with every corner cut at a third). On each of its 4 triangles stands
# a regular tetrahedron of edge 1 pointing inward; their 4 inner points are the corners of a central tetrahedron of edge 1/3, which they
# touch point to point. Beside it: the DICTO heptahedron of the regular tetrahedron (3 corners cut at a third, one kept), same scale.
# Usage (from the study folder): tt_origin.py OUT.png LOGO.png RENDER_CLEO.py
import sys, os, itertools, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
T = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float); T *= 3 / np.linalg.norm(T[0] - T[1])   # big tetrahedron, edge 3
TT = np.array([T[i] + (T[j] - T[i]) / 3 for i in range(4) for j in range(4) if i != j])                     # 12 corners, edge 1
tris = [np.array([T[i] + (T[j] - T[i]) / 3 for j in range(4) if j != i]) for i in range(4)]                  # the 4 triangles (edge 1)
def inward_tet(tri):
    c = tri.mean(0); n = c / np.linalg.norm(c); h = np.sqrt(2 / 3)
    return np.vstack([tri, c - h * n])
quad = [inward_tet(t) for t in tris]
apex = np.array([q[3] for q in quad])
ce = np.linalg.norm(apex[0] - apex[1]); edges_ok = all(abs(np.linalg.norm(t[a] - t[b]) - 1) < 1e-12 for t in tris for a, b in itertools.combinations(range(3), 2))
print('triangle edges 1:', edges_ok, '| central tetrahedron edge:', round(ce, 12), '(1/3 expected)')
H = np.array([T[0]] + [T[i] + (T[j] - T[i]) / 3 for i in (1, 2, 3) for j in range(4) if j != i])           # heptahedron of tetrahedron T
TAN = np.array([201, 180, 138]) / 255; SLATE = np.array([120, 132, 150]) / 255; GOLD = np.array([212, 175, 85]) / 255
pieces = [(q, TAN) for q in quad] + [(apex, GOLD)]
d = view(np.array([0.55, 0.35, 0.76]))
lim = np.linalg.norm(TT, axis=1).max() * 1.15
a = render(pieces, d, lim, np.zeros(3), glass=TT)
b = render([(q, TAN) for q in quad] + [(apex, GOLD)], d, lim * 0.95, np.zeros(3))
Tc = T.mean(0); c = render([(H - Tc, SLATE)], d, np.linalg.norm(T - Tc, axis=1).max() * 1.1, np.zeros(3), glass=T - Tc)
S = W1 // 2
cv = Image.new('RGB', (3 * S + 60, S + 120), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 14)
dr.text((20, 8), "DICTO's origin point: four tetrahedra whose outer triangles are a truncated tetrahedron's, and the heptahedron", fill=(30, 30, 30), font=fb)
for k, im in enumerate((a, b, c)): cv.paste(im.resize((S, S), Image.LANCZOS), (20 + k * (S + 10), 40))
cap = ['(a) inside the truncated tetrahedron (glass): four tetrahedra on its triangles, points inward',
       '(b) the same, closer: their points touch the corners of a central tetrahedron (gold), exactly 1/3 their size',
       '(c) the DICTO heptahedron: the big tetrahedron (glass) with three corners cut at that third, one kept']
for k, t in enumerate(cap):
    words = t.split(); line = ''; y = 48 + S
    for w in words:
        if dr.textlength(line + ' ' + w, font=fr) > S - 10: dr.text((26 + k * (S + 10), y), line.strip(), fill=(30, 30, 30), font=fr); y += 18; line = ''
        line += ' ' + w
    dr.text((26 + k * (S + 10), y), line.strip(), fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(OUT); print('FINAL ok' if edges_ok and abs(ce - 1 / 3) < 1e-12 else 'FINAL FAIL')
