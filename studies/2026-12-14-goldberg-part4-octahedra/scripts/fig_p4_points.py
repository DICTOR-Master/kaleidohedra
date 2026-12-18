"""Part IV figure (18 Dec 2026; with Claude (Anthropic)): Section 5, where the text and the table disagree, each point drawn from
the exact solid. (a) 8-XI is a quarter: the ten-of-diamonds cut by z = 1/2 and x = y into four congruent parts (tan: 8-XI);
(b) 16-I has four hexagons and twelve triangles (not six hexagons); (c) 7-XXXVI is 52-26: its two vertices of degree 4 marked;
(d) 8-I-1-0, one segment of the sliced column at the critical spacing: an octahedron, 2042-1(10); (e) 8-I-2-0, two segments at
the critical spacing: two lateral edges vanish together, a heptahedron 2032-(10); (f) 8-V unstretched: square edges 1, lateral
edges sqrt3/2, eight congruent isosceles faces. Checks (exact): each solid's formula as stated; the four parts of (a) congruent with
a quarter of the volume each. Writes FIG-p4-points.png; FINAL ok only if every check passes. Usage: fig_p4_points.py OUT"""
import sys, io, contextlib, itertools, numpy as np
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
from PIL import Image, ImageDraw
from fractions import Fraction as Fr
with contextlib.redirect_stdout(io.StringIO()):
    import exact_parts as XP
    g16 = {}; src = open('exact_16i.py').read(); exec(src[:src.index('for t in ts:')], g16)
    gi = {}; src = open('exact_i_slices.py').read(); exec(src[src.index('src = open'):src.index('allok = True')].replace(
        "open(__file__.replace('exact_i_slices.py', 'exact_slice25_26.py'))", "open('exact_slice25_26.py')"), gi)
ok = True
# (a) ten-of-diamonds quarters by z = 1/2 and x = y
h = Fr(1, 2)
DP = [(Fr(1), Fr(0), Fr(0)), (Fr(-1), Fr(0), Fr(0)), (Fr(0), h, Fr(0)), (Fr(0), -h, Fr(0)), (Fr(0), Fr(1), Fr(1)), (Fr(0), Fr(-1), Fr(1)), (h, Fr(0), Fr(1)), (-h, Fr(0), Fr(1))]
HD = g16['hull_H'](DP); VD = XP.polytope(HD); vD = XP.volume(VD, XP.faces(VD, HD))
qa = []
for s1, s2 in itertools.product((1, -1), repeat=2):
    H = HD + [((Fr(0), Fr(0), Fr(s1)), s1 * h), ((Fr(s2), Fr(-s2), Fr(0)), Fr(0))]; V = XP.polytope(H); F = XP.faces(V, H); qa.append((V, F))
oka = all(XP.signature(V, F) == 'F8 E15 143-117' and XP.volume(V, F) * 4 == vD for V, F in qa); ok &= oka
# (b) 16-I
s16 = g16['s16']; okb = g16['ok16']; ok &= okb
# (c) 7-XXXVI: the third of the nine-faced part at a breakpoint where it has seven faces
H9, V9, vol9 = g16['H9'], g16['V9'], g16['vol9']; c7 = None
for t in g16['bk']:
    H = H9 + g16['wedge'](t); V = XP.polytope(H); F = XP.faces(V, H)
    if XP.volume(V, F) * 3 == vol9 and XP.signature(V, F).startswith('F7'): c7 = (V, F); break
okc = c7 is not None and XP.signature(*c7) == 'F7 E13 52-26'; ok &= okc
deg = {v: sum(1 for fc in c7[1] for e in itertools.combinations(fc, 2) if v in e and sum(1 for g in c7[1] if set(e) <= g) == 2) // 2 for v in c7[0]}
deg4 = [v for v, d in deg.items() if d == 4]
# (d), (e) sliced column at the critical spacing, t = 1
Q3 = gi['Q3']; c60 = gi['c60']; tt = Q3(1); segs = {}
for j in (1, 2):
    dstar = max((tt * ((c60[0][0] - c60[j][0]) * v[0] + (c60[0][1] - c60[j][1]) * v[1]) / j for v in c60), key=float)
    segs[j] = gi['seg'](j, dstar, tt)
okd = XP.signature(*segs[1]) == 'F8 E17 2042-1(10)' if hasattr(XP, 'signature') else False
okd = gi['signature'](*segs[1]) == 'F8 E17 2042-1(10)' and gi['signature'](*segs[2]) == 'F7 E15 2032-(10)'; ok &= okd
# (f) 8-V
H_ = Fr(1, 2); Bv = [(H_, Fr(0), Fr(0)), (-H_, Fr(0), Fr(0)), (Fr(0), H_, H_), (Fr(0), H_, -H_), (Fr(0), -H_, H_), (Fr(0), -H_, -H_)]
HB = g16['hull_H'](Bv); VB = XP.polytope(HB); FB = XP.faces(VB, HB)
e2 = sorted({sum((a - b) ** 2 for a, b in zip(p, q)) for fc in FB for p, q in itertools.combinations(fc, 2)})
okf = XP.signature(VB, FB) == 'F8 E12 8-60' and e2 == [Fr(3, 4), Fr(1)]; ok &= okf
print(f'(a) 8-XI quarters: {oka}; (b) 16-I {s16}, four hexagons: {okb}; (c) 7-XXXVI {XP.signature(*c7) if c7 else None}, '
      f'degree-4 vertices {len(deg4)}: {okc}; (d), (e) 8-I-1-0 / 8-I-2-0: {okd}; (f) 8-V edges^2 {e2}: {okf}', flush=True)
fl = lambda V: np.array([[float(x) for x in p] for p in V])
def pan(items, R=None, pad=1.1, size=520):
    allv = np.vstack([V for V, _ in items]); c = allv.mean(0); R = best_view(allv) if R is None else R
    lim = np.abs(((allv - c) @ R.T)[:, :2]).max() * pad; return render(items, R, lim, c, size=size)
def marker(p, r):
    p = np.array(p, float); return np.array([p + r * e for e in np.vstack([np.eye(3), -np.eye(3)])])
RED = np.array([200, 60, 50]) / 255
QA = [fl(V) for V, F in qa]
da = np.array([0.6, -0.6, 0.53]) / np.linalg.norm([0.6, -0.6, 0.53]); EX = explode(QA, 0.8, fl(VD).mean(0))
front = max(range(4), key=lambda i: EX[i].mean(0) @ da)        # tan for the part nearest the viewer (all four are 8-XI)
colsA = [PAL[1], PAL[2], PAL[3], PAL[4]]; colsA[front] = PAL[0]
pa = pan(list(zip(EX, colsA)), view(da))
pb = pan([(fl(g16['V16']), PAL[0])], view(np.array([1.0, 1.0, 1.0]) / np.sqrt(3)))
C7 = fl(c7[0]); r = 0.05 * np.ptp(C7, axis=0).max()
pc = pan([(C7, PAL[0])] + [(marker([float(x) for x in v], r), RED) for v in deg4])
pd = pan([(fl(segs[1][0]), PAL[0])]); pe = pan([(fl(segs[2][0]), PAL[0])]); pf = pan([(fl(VB), PAL[0])], view(np.array([0.5, -0.75, 0.43]) / np.linalg.norm([0.5, -0.75, 0.43])))
labs = ['(a) 8-XI: a quarter, not a half', '(b) 16-I: four hexagons', '(c) 7-XXXVI: 52-26 (two of degree 4)', '(d) 8-I-1-0: eight faces',
        '(e) 8-I-2-0: seven faces', '(f) 8-V: isosceles faces']
Tt = 380; cv = Image.new('RGB', (3 * Tt + 40, 2 * (Tt + 40) + 110), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 14), 'Where the text and the table disagree: the solids', fill=(30, 30, 30), font=font(28, True))
for i, (im, lb) in enumerate(zip([pa, pb, pc, pd, pe, pf], labs)):
    rr, cc = divmod(i, 3); x = 20 + cc * Tt; y = 60 + rr * (Tt + 40)
    cv.paste(im.resize((Tt, Tt), Image.LANCZOS), (x, y)); dr.text((x + 6, y + Tt + 4), lb, fill=(40, 40, 40), font=font(18, True))
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 14, cv.height - lg.height - 8), lg)
cv.save(OUT); print('FINAL ok' if ok else 'FINAL FAIL')
