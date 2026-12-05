# Pineapple layers (DICTO 5 Dec 2026: "focus on the pineapple layers"). With Claude (Anthropic). Double precision (to be made exact).
# Fruitlet centres at turn k * a (a = the golden angle) and rise k h on a cylinder of radius rho. Unrolled, they form the lattice with steps
# v_m = (rho d_m, m h), d_m = m a reduced to (-pi, pi]. The fruitlet cell at radius rho = the Voronoi cell of 0 in that lattice (all cells
# congruent). The Scutoid-Frustum of a layer = the cells stacked over rho; its neighbour set changes at the radii where two steps have equal
# length (a swap). Claims checked here:
#  (1) the swap radii rho_n and their ratios (expected to tend to phi^2);
#  (2) the cell at the swap radius rho_{n+1}, divided by phi and mirrored, against the cell at rho_n (expected to agree in the limit);
# and the piece of one layer is drawn as stacked cross-sections, with its 3D loft.
# Usage: pineapple_layers.py OUT_PREFIX LOGO.png RENDER_CLEO.py
import sys, os, json, numpy as np
PRE, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], PRE + '.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import ConvexHull, HalfspaceIntersection
PHI = (1 + 5 ** 0.5) / 2; GA = 2 * np.pi * (2 - PHI); H = 0.1
def d(m): return (m * GA + np.pi) % (2 * np.pi) - np.pi
MS = np.arange(1, 3000)
def steps(rho, k=6):
    L = np.hypot(rho * d(MS), MS * H); o = np.argsort(L)[:k]; return MS[o], L[o]
def cell(rho):
    """Voronoi cell of 0 in the unrolled lattice at radius rho: intersection of half-planes v.x <= |v|^2 / 2 over short steps +-v_m"""
    ms, _ = steps(rho, 12); hs = []
    for m in ms:
        for s in (1, -1):
            v = s * np.array([rho * d(m), m * H]); hs.append(np.r_[v, -(v @ v) / 2])
    hi = HalfspaceIntersection(np.array(hs), np.zeros(2)); V = hi.intersections; h = ConvexHull(V)
    return V[h.vertices]
# (1) swap radii: scan rho, record where the set of three shortest steps changes; solve the tie exactly by the closed form
swaps = []; prev = None
for rho in np.geomspace(0.3, 400, 200000):
    s3 = tuple(sorted(steps(rho, 3)[0].tolist()))
    if prev and s3 != prev:
        out = (set(prev) - set(s3)).pop(); inn = (set(s3) - set(prev)).pop()
        r = H * np.sqrt((inn ** 2 - out ** 2) / (d(out) ** 2 - d(inn) ** 2))
        swaps.append({'radius': float(r), 'before': list(prev), 'after': list(s3), 'tie': [int(out), int(inn)]})
    prev = s3
for i in range(1, len(swaps)): swaps[i]['ratio_to_previous'] = swaps[i]['radius'] / swaps[i - 1]['radius']
# (2) self-similarity of the cell at the swap radii: cell(rho_{n+1}) / phi, mirrored in x, against cell(rho_n), compared as polygons
def poly_dist(P, Q):
    return max(max(min(np.linalg.norm(Q - p, axis=1)) for p in P), max(min(np.linalg.norm(P - q, axis=1)) for q in Q))
sim = []
for i in range(len(swaps) - 1):
    A = cell(swaps[i]['radius'] * 1.0000001); B = cell(swaps[i + 1]['radius'] * 1.0000001) / PHI
    Bm = B * np.array([-1, 1]); sim.append({'from': swaps[i]['radius'], 'to': swaps[i + 1]['radius'],
                                             'distance_mirrored': float(poly_dist(A, Bm)), 'distance_unmirrored': float(poly_dist(A, B)),
                                             'cell_size': float(np.linalg.norm(A, axis=1).max())})
# the piece of one layer: from just above swap n to just above swap n+1 (choose the 5,8,13 -> 8,13,21 layer when present)
k = next((i for i, s in enumerate(swaps) if s['after'] == [5, 8, 13]), 2)
r0, r1 = swaps[k]['radius'], swaps[k + 1]['radius']
radii = np.geomspace(r0 * 1.001, r1 * 1.15, 26)
secs = [cell(r) for r in radii]
def to3d(P, r):   # unrolled (x = r theta, z) on the cylinder of radius r, around fruitlet 0 at theta = 0
    th = P[:, 0] / r; return np.c_[r * np.cos(th), r * np.sin(th), P[:, 1]]
slabs = []
TONES = [np.array(t) / 255 for t in ((201, 180, 138), (176, 186, 200))]
for i in range(len(radii) - 1):
    a = to3d(secs[i], radii[i]); b = to3d(secs[i + 1], radii[i + 1])
    slabs.append((np.vstack([a, b]), TONES[0] if radii[i] < r1 else TONES[1]))
allv = np.vstack([s for s, _ in slabs]); c = allv.mean(0)
loft = render(slabs, view(np.array([0.35, 0.85, 0.4])), np.linalg.norm(allv - c, axis=1).max() * 1.1, c)
# 2D drawing of sections: before the swap, at the swap, after
S = 420; cv = Image.new('RGB', (S * 2 + loft.width // 2 + 80, S + 150), 'white'); dr = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 14)
dr.text((20, 8), f'Pineapple layer: the fruitlet cell through the layer (radius {r0:.3f} to {r1:.3f}; counts {swaps[k]["after"]} -> {swaps[k+1]["after"]})', fill=(30, 30, 30), font=fb)
sel = [radii[0], 0.5 * (r0 + r1), r1 * 0.999, r1 * 1.05]
scale = 0.45 * S / max(np.abs(cell(r)).max() for r in sel); cols = [(170, 150, 112), (120, 132, 150), (40, 40, 40), (200, 90, 60)]
for j, r in enumerate(sel):
    P = cell(r); pts = [(30 + S // 2 + p[0] * scale, 50 + S // 2 - p[1] * scale) for p in P]
    dr.polygon(pts, outline=cols[j]); dr.text((30, 60 + S + 14 * j - 30), f'radius {r:.3f}: {len(P)}-gon', fill=cols[j], font=fr)
cv.paste(loft.resize((loft.width // 2, loft.height // 2), Image.LANCZOS), (S + 40, 40))
dr.text((S + 50, 50 + loft.height // 2), 'the piece (stacked sections; after the swap in light tone)', fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(PRE + '.png'); json.dump({'rise_h': H, 'swaps': swaps, 'self_similarity': sim}, open(PRE + '.json', 'w'), indent=1)
for s in swaps: print('swap', round(s['radius'], 6), s['before'], '->', s['after'], 'ratio', round(s.get('ratio_to_previous', 0), 6))
for s in sim: print('cell at next swap / phi, mirrored vs this: distance', round(s['distance_mirrored'], 6), '(unmirrored', round(s['distance_unmirrored'], 6), ') cell size', round(s['cell_size'], 4))
print('FINAL ok' if len(swaps) >= 4 else 'FINAL FAIL')
