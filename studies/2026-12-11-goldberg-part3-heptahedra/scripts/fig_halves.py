"""Part III figure (13 Dec 2026; with Claude (Anthropic)): the halves of Section 4.7 over all slopes. For the symmetric
prisms of types 2 (t2s_edges.py pentagon), 3 (the 5 Dec SYM3, hexagonal frame) and 9 (t9s_edges.py: the square with one
corner cut off), the plane through the 2-fold axis at slope k > 0: the slopes through corners are the breakpoints; one
panel at each breakpoint and one between consecutive breakpoints (and beyond the last), with its numbers of corners, faces
and edges computed (true corners only). Checks: the general halves are 10/7/15, those through two corners 9/7/14, and the
regime between them has 8 faces (Section 4.7). One view per row. Writes FIG-p3-halves.png. FINAL ok."""
import sys, numpy as np
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
from scipy.spatial import ConvexHull
gsrc = open('gallery_supplement.py').read(); exec(gsrc[:gsrc.index('out = {}; ok = True')])
s3 = np.sqrt(3)
def hexmap(P): return np.array([[p[0] + p[1] / 2, p[1] * s3 / 2, p[2]] for p in P])      # hexagonal frame -> true space
ROWS = []
# type 2: mirror x = 0, axis at z = 4 (height 8); plane z - 4 = k x
ROWS.append(('7-II-s (type 2)', prism([(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)], 8.0), lambda k: (np.array([-k, 0, 1.0]), 4.0), lambda p: p[0], 4.0, None))
# type 3: SYM3 in the hexagonal frame, mirror 2x + y = 2, height 2; plane z - 1 = k (2x + y - 2)
ROWS.append(('7-III-s (type 3)', prism([(0, 2), (-1, 1), (0, 0), (2, 0), (2, 1)], 2.0), lambda k: (np.array([-2 * k, -k, 1.0]), 1.0 - 2 * k), lambda p: 2 * p[0] + p[1] - 2, 1.0, hexmap))
# type 9: mirror x = 0, height 1; plane z - 1/2 = m x
ROWS.append(('7-IX-s (type 9)', prism([(-0.5, 0), (0.5, 0), (1, 0.5), (0, 1.5), (-1, 0.5)], 1.0), lambda k: (np.array([-k, 0, 1.0]), 0.5), lambda p: p[0], 0.5, None))
ok = True; rows_out = []
for name, P, plane, f, zc, tomap in ROWS:
    bks = sorted(set(round((p[2] - zc) / f(p), 12) for p in P if abs(f(p)) > 1e-12 and (p[2] - zc) / f(p) > 1e-9))
    ks = []
    for i, b in enumerate(bks):
        ks.append(((bks[i - 1] + b) / 2 if i else b / 2, False)); ks.append((b, True))
    ks.append((bks[-1] * 1.6, False))
    panels = []
    for k, isb in ks:
        n, c = plane(k); Q = clip(P, n, c); V, F_, E = counts(Q)
        panels.append((k, isb, (V, F_, E), hexmap(Q) if tomap else Q))
    seq = [c for _, _, c, _ in panels]
    print(name, 'breakpoints', [round(b, 4) for b in bks]); [print('   k = %.4f %s %s' % (k, 'corner' if isb else 'between', c)) for k, isb, c, _ in panels]
    good = seq[0] == (10, 7, 15) and (9, 7, 14) in seq and any(c[1] == 8 for c in seq)
    i0 = seq.index((9, 7, 14)); good &= seq[i0 + 1][1] == 8
    print('  ', 'ok' if good else 'FAIL'); ok &= good
    rows_out.append((name, panels))
T = 300; LB = 64; HD = 50; ncol = max(len(p) for _, p in rows_out)
W = 40 + ncol * T; Hh = 80 + len(rows_out) * (HD + T + LB) + 50
cv = Image.new('RGB', (W, Hh), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 16), 'Halves of the symmetric prisms through the 2-fold axis, at every slope k', fill=(30, 30, 30), font=font(32, True))
for r, (name, panels) in enumerate(rows_out):
    y0 = 80 + r * (HD + T + LB); dr.text((24, y0 + 6), name, fill=(30, 30, 30), font=font(28, True))
    Vs = [Q for *_, Q in panels]; R = best_view(Vs[0]); lim = max(np.abs(((V - V.mean(0)) @ R.T)[:, :2]).max() for V in Vs) * 1.1
    for j, (k, isb, c, Q) in enumerate(panels):
        col = PAL[0] if c[1] == 7 else GREY
        im = render([(Q, col)], R, lim, Q.mean(0), size=360); x = 20 + j * T; cv.paste(im.resize((T, T), Image.LANCZOS), (x, y0 + HD))
        tag = ('-s-0' if c == (9, 7, 14) else '-s' if c == (10, 7, 15) else '%d faces, not a heptahedron' % c[1] if c[1] != 7 else 'heptahedron')
        for li, lt in enumerate(['k = %.3g%s' % (k, ' (through corners)' if isb else ''), '%d corners · %d faces · %d edges' % c, tag]):
            f = font(19, li == 2); dr.text((x + T / 2 - dr.textlength(lt, font=f) / 2, y0 + HD + T - 6 + 21 * li), lt, fill=(50, 50, 50), font=f)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (W - lg.width - 16, Hh - lg.height - 10), lg)
cv.save(OUT); print('FINAL ok' if ok else 'FINAL FAIL')
