# DICTO · dictospheres.com — figure panels for the Network-Frustruus (2D, drawn with PIL on a transparent 1600 px frame, as the
# house shots). With Claude (Anthropic).
# p0: twisted bilayer, (m, r) = (2, 1), θ = 13.17°: one coincidence cell; layer A atoms coloured by room kind (orbits of <C, 120° turn>,
#     tbg_exact.py: 14 kinds), layer B as small grey rings. p1: meteorite NW rectangular approximant (misfit < 1%: 9 fcc rows = 8 bcc
#     rows along x, 11 = 12 along y, centred): one period, fcc atoms (discs) and bcc atoms (rings) shaded by room kind (55 + 54 kinds);
#     the mirror line x = 0 dashed. Checks: kinds counted while drawing equal the exact counts (14; 55 and 54).
import os, sys, math, itertools
from fractions import Fraction as Fr
import numpy as np
from PIL import Image, ImageDraw
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'tbg_exact.py')).read(); exec(src.split("out, ok = [], True")[0])
OUT = os.path.join(HERE, '..', 'renders', 'shots', 'figC'); os.makedirs(OUT, exist_ok=True)
KIND = ['#d6b46a', '#7f93a8', '#c99e95', '#9c7448', '#8f8a80', '#6f9a8d', '#a87ca0', '#c8c39a', '#5f6f86',
        '#b8604f', '#e3d3b8', '#6b5b4b', '#9fb7c4', '#d08a5c', '#7a6a8e', '#b0a48a', '#4f7a72', '#e0b8c0']
hexrgb = lambda h: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
PX = 1600; ok = True
# ---------- p0: TBG (2, 1) ----------
z, al = zeta_mr(2, 1); C = coincidence(z); (p, q), (_, r) = C
atoms = [(Fr(i), Fr(j)) for i in range(p) for j in range(r)] + [(Fr(i) + DELTA[0], Fr(j) + DELTA[1]) for i in range(p) for j in range(r)]
key = {reduce_mod(a, C): n for n, a in enumerate(atoms)}; par = list(range(len(atoms)))
def find(x):
    while par[x] != x: par[x] = par[par[x]]; x = par[x]
    return x
for n, a in enumerate(atoms): par[find(n)] = find(key[reduce_mod(mul(W, a), C)])
roots = sorted({find(i) for i in range(len(atoms))}); lab = {i: roots.index(find(i)) for i in range(len(atoms))}
ok &= len(roots) == 14
w = complex(-0.5, 3 ** .5 / 2); cpx = lambda v: float(v[0]) + float(v[1]) * w
c1, c2 = cpx((p, q)), cpx((0, r))                                          # the coincidence cell
while True:                                                                  # Gauss reduction of the cell basis (drawing only)
    if abs(c2) < abs(c1): c1, c2 = c2, c1
    m = round(((c2 * c1.conjugate()).real) / abs(c1) ** 2)
    if m == 0: break
    c2 = c2 - m * c1
zc = complex(float(z[0]), 0) + float(z[1]) * w
corners = [0, c1, c1 + c2, c2]; cen = (c1 + c2) / 2
S = PX * 0.44 / max(abs(c - cen) for c in corners)
P = lambda c: (PX / 2 + S * (c - cen).real, PX / 2 - S * (c - cen).imag)
im = Image.new('RGBA', (PX, PX), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
d.polygon([P(c) for c in corners], outline=(239, 230, 210, 255), width=5)
# layer B atoms inside the drawn cell region (small rings)
def inside(c):
    M = np.array([[c1.real, c2.real], [c1.imag, c2.imag]]); s, t = np.linalg.solve(M, [c.real, c.imag]); return -0.02 <= s <= 1.02 and -0.02 <= t <= 1.02
R0 = int(abs(c1) + abs(c2)) + 3
for i in range(-R0, R0 + 1):
    for j in range(-R0, R0 + 1):
        for dl in (0, cpx(DELTA)):
            b = zc * (i + j * w + dl)
            if inside(b): x, y = P(b); d.ellipse([x - 7, y - 7, x + 7, y + 7], outline=(150, 145, 135, 255), width=3)
for i in range(-R0, R0 + 1):                                                 # every layer-A atom in the drawn cell, labelled mod C
    for j in range(-R0, R0 + 1):
        for dl in ((Fr(0), Fr(0)), DELTA):
            a = (Fr(i) + dl[0], Fr(j) + dl[1]); cA = cpx(a)
            if not inside(cA): continue
            x, y = P(cA); col = hexrgb(KIND[lab[key[reduce_mod(a, C)]] % len(KIND)])
            d.ellipse([x - 15, y - 15, x + 15, y + 15], fill=col + (255,), outline=(43, 38, 30, 255), width=2)
x0, y0 = P(0); d.ellipse([x0 - 24, y0 - 24, x0 + 24, y0 + 24], outline=(239, 230, 210, 255), width=4)   # the AA atom (turn centre)
im.save(os.path.join(OUT, 'p0.png'))
# ---------- p1: NW rectangular approximant ----------
pp, qq, rr, tt = 9, 8, 11, 12; cen_ = (pp - rr) % 2 == 0 and (qq - tt) % 2 == 0
def red(x, y):
    x, y = x % 1, y % 1
    if cen_ and x >= Fr(1, 2): x, y = x - Fr(1, 2), (y + Fr(1, 2)) % 1
    return (x, y)
def kinds(A, B):
    at = sorted({red(Fr(i, 2 * A), Fr(j, 2 * B)) for i in range(2 * A) for j in range(2 * B) if (i - j) % 2 == 0})
    lab = {}; k = 0
    for a in at:
        if a in lab: continue
        b = red(-a[0], a[1]); lab[a] = lab[b] = k; k += 1
    return lab, k
LF, KF = kinds(pp, rr); LB, KB = kinds(qq, tt); ok &= (KF, KB) == (55, 54)
Xp, Yp = 1.0, (rr * 3 ** .5) / pp                                            # period aspect: X = 9 s, Y = 11 s √3
Sx = PX * 0.86 / max(Xp, Yp); ox, oy = (PX - Sx * Xp) / 2, (PX - Sx * Yp) / 2
Pn = lambda x, y: (ox + Sx * float(x) * Xp, PX - oy - Sx * float(y) * Yp)
im = Image.new('RGBA', (PX, PX), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
d.rectangle([Pn(0, 1)[0], Pn(0, 1)[1], Pn(1, 0)[0], Pn(1, 0)[1]], outline=(239, 230, 210, 255), width=5)
def shade(k, K):
    t = k / max(1, K - 1); a, b = np.array(hexrgb('#7f93a8')), np.array(hexrgb('#d6b46a')); return tuple(int(v) for v in a + (b - a) * t)
for i in range(2 * pp + 1):
    for j in range(2 * rr + 1):
        if (i - j) % 2: continue
        x, y = Fr(i, 2 * pp), Fr(j, 2 * rr)
        if x > 1 or y > 1: continue
        X, Y = Pn(x, y); d.ellipse([X - 13, Y - 13, X + 13, Y + 13], fill=shade(LF[red(x, y)], KF) + (255,), outline=(43, 38, 30, 255), width=2)
for i in range(2 * qq + 1):
    for j in range(2 * tt + 1):
        if (i - j) % 2: continue
        x, y = Fr(i, 2 * qq), Fr(j, 2 * tt)
        if x > 1 or y > 1: continue
        X, Y = Pn(x, y); d.ellipse([X - 9, Y - 9, X + 9, Y + 9], outline=shade(LB[red(x, y)], KB) + (255,), width=4)
for yy in range(0, PX, 40):                                                   # the mirror x = 0 and x = 1/2 (dashed)
    for xm in (0, Fr(1, 2), 1):
        X, _ = Pn(xm, 0); d.line([X, max(Pn(0, 1)[1], yy), X, min(Pn(0, 0)[1], yy + 20)], fill=(239, 230, 210, 200), width=3)
im.save(os.path.join(OUT, 'p1.png'))
print(f'TBG (2,1): {len(roots)} kinds drawn; NW 9:8 x 11:12: {KF} + {KB} kinds drawn')
print('FINAL ok' if ok else 'FINAL FAIL')
