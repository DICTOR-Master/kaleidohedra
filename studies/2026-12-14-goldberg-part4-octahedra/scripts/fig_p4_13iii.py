"""Part IV figure (18 Dec 2026; with Claude (Anthropic)): our construction of Goldberg's 13-III (Proposition 4) and its thirds
8-XIV, from the exact construction of exact_xiv.py (Q(sqrt3); k = 1, h = 2). (a) the piece over an up triangle; (b) with the
piece over the neighbouring down triangle (a half-turn about a horizontal axis); (c) one layer: up pieces over the A points,
down pieces over the B points within radius 2; (d) two layers, the second the first moved by (B - A, h); (e) 8-XIV: the three
thirds of the up piece by half-planes from its 3-fold axis through corners of the flat hexagon, pulled apart. Checks (exact):
the up and down pieces have Goldberg's 13-III counts and volume h x triangle area; the down piece is the half-turn image of the
up piece; the second layer's piece built from its own interfaces equals the first layer's moved by (B - A, h); the thirds are
F8 E16 1052-28, carried onto each other by the rotation, each a third of the volume. Writes FIG-p4-13iii.png; FINAL ok only if
every check passes. Usage: fig_p4_13iii.py OUT"""
import sys, io, contextlib, numpy as np
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
src = open('exact_xiv.py').read(); pre = src[src.index('src = open'):src.index('allok = True')]
with contextlib.redirect_stdout(io.StringIO()):
    exec(pre.replace("open(__file__.replace('exact_xiv.py', 'exact_slice25_26.py'))", "open('exact_slice25_26.py')"))
from PIL import Image, ImageDraw
def rot(p): return (-p[0] / 2 - H3 * p[1], H3 * p[0] - p[1] / 2)   # as exact_xiv.py
def rot3(p): r = rot((p[0], p[1])); return (r[0], r[1], p[2])
area = Q3(0, Fr(3, 4)); k = q(1); h = q(2)
Vu, Fu, Hu = piece((Z, Z), C + A, B + C, k, h, True)
Vd, Fd, Hd = piece((-u[0][0], Z), C + A, B + C, k, h, False)
want = ({8: 3, 6: 1, 4: 3, 3: 6}, {6: 1, 3: 18}, 30)
ok1 = counts(Vu, Fu) == want and counts(Vd, Fd) == want and volume(Vu, Fu) == area * h and volume(Vd, Fd) == area * h
ok2 = {(q(-1) - p[0], p[1], h - p[2]) for p in Vu} == set(Vd)
V1, F1, _ = piece((-u[0][0], Z), A + B, C + A, k, h, True)        # layer 1: centre a B point, below S0 = A u B, above S2 = C u A
ok3 = {(p[0], p[1], p[2] + h) for p in V1} == {(p[0] - q(1), p[1], p[2] + h) for p in Vu}
w0 = (H3, q(Fr(1, 2))); w1 = rot(w0); w2 = rot(w1)
def third(a, b):
    Hw = Hu + [((a[1], -a[0], Z), Z), ((-b[1], b[0], Z), Z)]; V = polytope(Hw); return V, faces(V, Hw)
th = [third(w0, w1), third(w1, w2), third(w2, w0)]
ok4 = all(signature(V, F) == 'F8 E16 1052-28' and volume(V, F) * 3 == volume(Vu, Fu) for V, F in th) and \
      {rot3(p) for p in th[0][0]} == set(th[1][0])
print(f'13-III counts and volumes (up, down): {ok1}; half-turn up -> down: {ok2}; second layer = first moved by (B - A, h): {ok3}; '
      f'thirds 1052-28, rotation, volume 1/3: {ok4}', flush=True)
fl = lambda V: np.array([[float(x) for x in p] for p in V])
U, D = fl(Vu), fl(Vd)
E1 = np.array([1.5, np.sqrt(3) / 2, 0]); E2 = np.array([0, np.sqrt(3), 0])
# 27 Dec 2026 (DICTO: reconstructions in their own colour, labelled): 13-III is our construction (Proposition 4), so the whole figure is in blues
import numpy as _np
PAL = [_np.array(c) / 255 for c in [(150, 176, 212), (112, 138, 180), (186, 204, 230), (92, 116, 156), (170, 190, 222), (128, 154, 196)]]
layer = []
for i in range(-3, 4):
    for j in range(-3, 4):
        t = i * E1 + j * E2
        if np.linalg.norm(t[:2]) <= 2.2: layer.append((U + t, PAL[0]))
        if np.linalg.norm((t + np.array([-1, 0, 0]))[:2]) <= 2.2: layer.append((D + t, PAL[1]))
shift = np.array([-1.0, 0, float(h)])
two = layer + [(V + shift, PAL[2] if c is PAL[0] else PAL[3]) for V, c in layer]
Rv = view(np.array([0.55, -0.62, 0.56]) / np.linalg.norm([0.55, -0.62, 0.56]))
def pan(items, size=560, pad=1.08):
    allv = np.vstack([V for V, _ in items]); c = allv.mean(0); lim = np.abs(((allv - c) @ Rv.T)[:, :2]).max() * pad
    return render(items, Rv, lim, c, size=size)
pa = pan([(U, PAL[0])]); pb = pan([(U, PAL[0]), (D, PAL[1])]); pc = pan(layer); pd = pan(two)
thv = [fl(V) for V, F in th]; pe = pan(list(zip(explode(thv, 0.9, U.mean(0)), [PAL[0], PAL[4], PAL[5]])))
labs = ['(a) 13-III over an up triangle', '(b) with its down neighbour', '(c) one layer', '(d) two layers', '(e) 8-XIV: three thirds']
Tt = 380; cv = Image.new('RGB', (5 * Tt + 40, Tt + 150), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 14), "Goldberg's 13-III rebuilt (Proposition 4) and its thirds 8-XIV", fill=(30, 30, 30), font=font(28, True)); dr.text((26 + dr.textlength("Goldberg's 13-III rebuilt (Proposition 4) and its thirds 8-XIV", font=font(28, True)), 20), 'OUR RECONSTRUCTION', fill=(40, 70, 130), font=font(22, True))
for i, (im, lb) in enumerate(zip([pa, pb, pc, pd, pe], labs)):
    cv.paste(im.resize((Tt, Tt), Image.LANCZOS), (20 + i * Tt, 60)); dr.text((26 + i * Tt, 66 + Tt), lb, fill=(40, 40, 40), font=font(18, True))
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 14, cv.height - lg.height - 8), lg)
cv.save(OUT); print('FINAL ok' if ok1 and ok2 and ok3 and ok4 else 'FINAL FAIL')
