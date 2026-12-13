"""Part III figure (13 Dec 2026; with Claude (Anthropic)): inclined 7-II by columns (Section 4.8, Proposition 3; Goldberg's
prismatic fibres). The type-2 pentagon of the tilings figure (a2 = -1, B = (-0.6, -1.5), l = 0.55), prism with lateral
vector v = (0.7, 0, 1) (leaning along the glide axis) and v = (0, 0.7, 1) (across it). In the coordinates (X, Y) of the plane
normal to v and s along v, the prism is a slanted prism over P' (P squeezed by cos theta along the lean); its translates by
multiples of v make a column; the motions of the type-2 group, conjugated by the squeeze, tile the plane by P' and carry the
columns to a tiling of space. Checks (coordinates rounded to 1e-9 for shapely): P' tiles a window (shapely: no overlap, cover); the volume of the prism equals
area(P') |v|. Drawn: seven columns, two prisms high, coloured by column. Writes FIG-p3-inclined.png. FINAL ok."""
import sys, itertools, numpy as np
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
from scipy.spatial import ConvexHull
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
a2, b1, b2, l = -1.0, -0.6, -1.5, 0.55
A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2]); C = B + l * (Dp - B); E = np.array([C[0] + 1, -C[1]])
P = np.array([A, B, C, D, E], float); sc = 1 / np.sqrt(Polygon(P).area); P = P * sc
GENS = [(-np.eye(2), (A + B) * sc), (np.diag([1.0, -1.0]), np.array([1.0, 0]) * sc)]
def inv(m): Mi = np.linalg.inv(m[0]); return (Mi, -Mi @ m[1])
def comp(m, n): return (m[0] @ n[0], m[0] @ n[1] + m[1])
ok = True; panels = []
for lab, v in (('leaning along the glide axis, v = (0.7, 0, 1)', np.array([0.7, 0, 1.0])), ('leaning across it, v = (0, 0.7, 1)', np.array([0, 0.7, 1.0]))):
    nv = np.linalg.norm(v); n = v / nv
    a1 = np.array([1.0, 0, 0]) - n[0] * n; a1 /= np.linalg.norm(a1); a2v = np.cross(n, a1)
    Pp = np.array([[np.array([x, y, 0]) @ a1, np.array([x, y, 0]) @ a2v] for x, y in P])          # P' = P projected along v
    # the squeeze S with Pp = P S^T (linear, from three corners) conjugates the group
    Smat = np.linalg.lstsq(P, Pp, rcond=None)[0].T
    gens = [(Smat @ M @ np.linalg.inv(Smat), Smat @ b) for M, b in GENS]; gens += [inv(g) for g in gens]
    seen = {}; front = [(np.eye(2), np.zeros(2))]; c0 = Pp.mean(0)
    while front:
        nf = []
        for m in front:
            V = Pp @ m[0].T + m[1]
            if np.linalg.norm(V.mean(0) - c0) > 7: continue
            if any(np.allclose(np.sort(V, 0), np.sort(W, 0), atol=1e-7) for _, W in seen.values()): continue    # same tile (tolerance)
            seen[len(seen)] = (m, V); nf += [comp(g, m) for g in gens]
        front = nf
    polys = [Polygon(np.round(V, 9)) for _, V in seen.values()]   # rounded: GEOS misjudged one shared edge in raw floats (0.77 for two tiles on opposite sides of it)
    bad = [(i, j, round(x.intersection(y).area, 4)) for (i, x), (j, y) in itertools.combinations(enumerate(polys), 2) if x.distance(y) < 1e-9 and x.intersection(y).area > 1e-9]
    if bad: print('overlapping pairs', bad[:5], [np.round(list(seen.values())[i][1].mean(0), 3) for i, _, _ in bad[:3]])
    over = max((x.intersection(y).area for x, y in itertools.combinations(polys, 2) if x.distance(y) < 1e-9), default=0)
    gap = box(c0[0] - 3, c0[1] - 3, c0[0] + 3, c0[1] + 3).difference(unary_union(polys)).area
    prism = np.array([[x, y, 0] for x, y in P] + [[x + v[0], y + v[1], v[2]] for x, y in P])
    good = over < 1e-9 and gap < 1e-9 and abs(ConvexHull(prism).volume - Polygon(Pp).area * nv) < 1e-9
    print(lab, "P' tiles: copies", len(polys), 'overlap', over, 'gap', gap, 'volume ok', abs(ConvexHull(prism).volume - Polygon(Pp).area * nv) < 1e-9, 'ok' if good else 'FAIL'); ok &= good
    # (X, Y, s) of the prism corners; columns = planar motions on (X, Y), s kept; stacked by multiples of |v|
    XYS = np.array([[p @ a1, p @ a2v, p @ n] for p in prism])
    near = sorted(seen.values(), key=lambda t: np.linalg.norm(t[1].mean(0) - c0))[:7]
    items = []
    for ci, (m, _) in enumerate(near):
        for k in range(2):
            Q = np.column_stack([XYS[:, :2] @ m[0].T + m[1], XYS[:, 2] + k * nv])
            xyz = Q[:, :1] * a1 + Q[:, 1:2] * a2v + Q[:, 2:3] * n
            col = PAL[ci % len(PAL)]; col = col if k == 0 else col + (1 - col) * 0.35
            items.append((xyz, col))
    panels.append((lab, items))
T = 620; cv = Image.new('RGB', (2 * T + 40, T + 110), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 14), 'Inclined 7-II by columns: seven columns, two prisms high', fill=(30, 30, 30), font=font(30, True))
for i, (lab, items) in enumerate(panels):
    allv = np.vstack([V for V, _ in items]); R = view(np.array([0.62, -0.55, 0.56]) / np.linalg.norm([0.62, -0.55, 0.56]))
    im = panel(items, R, size=760, pad=1.05); cv.paste(im.resize((T, T), Image.LANCZOS), (20 + i * T, 80))
    f = font(22); dr.text((20 + i * T + T / 2 - dr.textlength(lab, font=f) / 2, 60), lab, fill=(60, 60, 60), font=f)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 16, cv.height - lg.height - 10), lg)
cv.save(OUT); print('FINAL ok' if ok else 'FINAL FAIL')
