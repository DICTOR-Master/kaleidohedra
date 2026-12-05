# DICTO's origin point, side by side (6 Dec 2026; DICTO: "my origin point tetrahedra were all the same size"; "side by side").
# With Claude (Anthropic). (a) DICTO's: five equal tetrahedra (edge 1): a central one and four touching it point to point, each aimed at
# the centre and turned so its outer triangle lines up; the four outer triangles are the triangles of a truncated tetrahedron cut at 3/11
# (triangle distance 7*sqrt(6)/12 from the centre; hexagons with long and short sides). (b) the regular truncated tetrahedron (cut at 1/3):
# the same four tetrahedra on its triangles meet a central tetrahedron of edge 1/3. Glass = the truncated tetrahedron in each case.
# Usage (from the study folder): tt_origin_pair.py OUT.png LOGO.png RENDER_CLEO.py
import sys, itertools, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
U = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float) / np.sqrt(3)     # unit vertex directions
E1 = np.linalg.norm(U[0] - U[1])                                                         # edge of the unit-circumradius tetrahedron
def tet(R): return U * R
def build(f, central_edge):
    """big tetrahedron cut at fraction f with corner triangles of edge 1; four inward unit tetrahedra on them; central tetrahedron"""
    L = 1 / f; B = tet(L / E1); TT = np.array([B[i] + f * (B[j] - B[i]) for i in range(4) for j in range(4) if i != j])
    quads = []
    for i in range(4):
        tri = np.array([B[i] + f * (B[j] - B[i]) for j in range(4) if j != i]); c = tri.mean(0); n = c / np.linalg.norm(c)
        quads.append(np.vstack([tri, c - np.sqrt(2 / 3) * n]))
    central = tet(central_edge / E1)
    return TT, quads, central
TTa, Qa, Ca = build(3 / 11, 1.0)
TTb, Qb, Cb = build(1 / 3, 1 / 3)
# checks: in (a) each inner point is a corner of the central tetrahedron of edge 1 (all five equal); in (b) the central edge is 1/3
ok_a = all(min(np.linalg.norm(Ca - q[3], axis=1)) < 1e-12 for q in Qa); ok_b = all(min(np.linalg.norm(Cb - q[3], axis=1)) < 1e-12 for q in Qb)
ea = sorted({round(float(np.linalg.norm(TTa[i] - TTa[j])), 9) for i, j in itertools.combinations(range(12), 2)})[:2]
print('(a) five equal tetrahedra touch point to point:', ok_a, '| (a) truncated tetrahedron shortest edges', ea)
print('(b) central tetrahedron edge 1/3 touches:', ok_b)
TAN = np.array([201, 180, 138]) / 255; GOLD = np.array([212, 175, 85]) / 255
d = view(np.array([0.55, 0.35, 0.76])); lim = np.linalg.norm(TTa, axis=1).max() * 1.12
a = render([(q, TAN) for q in Qa] + [(Ca, GOLD)], d, lim, np.zeros(3), glass=TTa)
b = render([(q, TAN) for q in Qb] + [(Cb, GOLD)], d, lim, np.zeros(3), glass=TTb)
S = W1 // 2
cv = Image.new('RGB', (2 * S + 50, S + 120), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 14)
dr.text((20, 8), "DICTO's origin point, side by side (same scale: the four outer tetrahedra have edge 1)", fill=(30, 30, 30), font=fb)
cv.paste(a.resize((S, S), Image.LANCZOS), (20, 40)); cv.paste(b.resize((S, S), Image.LANCZOS), (30 + S, 40))
caps = ["(a) DICTO's: five equal tetrahedra, touching point to point; the outer triangles make a truncated tetrahedron cut at 3/11 (long and short hexagon sides)",
        "(b) the regular truncated tetrahedron, cut at 1/3: the same four tetrahedra meet a central tetrahedron one third their size"]
for k, t in enumerate(caps):
    words = t.split(); line = ''; y = 48 + S
    for w in words:
        if dr.textlength(line + ' ' + w, font=fr) > S - 10: dr.text((26 + k * (S + 10), y), line.strip(), fill=(30, 30, 30), font=fr); y += 18; line = ''
        line += ' ' + w
    dr.text((26 + k * (S + 10), y), line.strip(), fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(OUT); print('FINAL ok' if ok_a and ok_b else 'FINAL FAIL')
