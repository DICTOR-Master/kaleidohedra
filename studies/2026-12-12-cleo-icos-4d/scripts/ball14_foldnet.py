# FOLDING NET of the 14-cap rim-node ball (DICTO 13 Dec: "a net is a construction diagram where it can be folded to make the
# construction and all cap circles are the same size"). The solid: each cap's flat end lies in the plane touching the ball at
# the cap centre (ball radius = 1.18 cap diameters); these 14 planes bound a solid with 12 pentagon and 2 hexagon faces (the face
# grooves). Unfolded along a spanning tree of face adjacencies, no two faces overlapping (checked exactly by separating axes).
# Every cap is drawn as a circle of the same diameter at its true spot in its face. Ties: green = touching (rim gap <= 2.4 deg),
# orange = bridging (5.4-9.9 deg); a tie across a fold is a bar; a tie across a cut edge is marked by the same letter on both
# edges (glue/tie these edges together). Unit: cap diameter d. With Claude (Anthropic).
import sys, itertools, numpy as np
src = open('ball14.py').read().split("NAMES += ['closing cap'] * 8")[0]
exec(src)
from scipy.spatial import SphericalVoronoi
Rb = 1.18                                                # ball radius (cap centre distance) in cap diameters
sv = SphericalVoronoi(W, radius=1.0); sv.sort_vertices_of_regions()
V3 = {}                                                  # solid's vertices: Voronoi vertex pushed out to the tangent planes
for f, reg in enumerate(sv.regions):
    for k in reg:
        p = sv.vertices[k] * Rb / (sv.vertices[k] @ W[f]); V3.setdefault(k, []).append(p)
spread = max(np.ptp(np.array(v), axis=0).max() for v in V3.values()); V3 = {k: np.mean(v, axis=0) for k, v in V3.items()}
print('vertex consistency', spread)
regs = [list(r) for r in sv.regions]
adj = {}
for f, g in itertools.combinations(range(14), 2):
    sh = set(regs[f]) & set(regs[g])
    if len(sh) == 2: adj[(f, g)] = tuple(sh)
ang = lambda i, j: float(np.degrees(np.arccos(np.clip(W[i] @ W[j], -1, 1))))
rho = np.arcsin(0.5 / Rb)
ties = {(i, j): ang(i, j) - 2 * np.degrees(rho) for i, j in itertools.combinations(range(14), 2) if ang(i, j) <= max(amin + 3.0, 60.5)}
assert all(t in adj for t in ties)
for (f, g) in adj:                                      # DICTO 13 Dec: hexagon caps 13, 14 tie to ALL SIX neighbours
    if 12 in (f, g) or 13 in (f, g): ties.setdefault((f, g), ang(f, g) - 2 * np.degrees(rho))
print('hexagon ties: 13 ->', sorted(g + 1 for (f, g) in ties if f == 12) + sorted(f + 1 for (f, g) in ties if g == 12), ' 14 ->', sorted(f + 1 for (f, g) in ties if g == 13))
def local(f):                                            # 2D coords of face f in a right-handed frame with outward normal
    nrm = W[f]; e1 = n(np.cross(nrm, [0.3, 0.5, 0.8])); e2 = np.cross(nrm, e1); c = W[f] * Rb
    return {k: np.array([(V3[k] - c) @ e1, (V3[k] - c) @ e2]) for k in regs[f]}, np.zeros(2)
def fit(Lf, Cf, a, b, A, B):                             # rigid map sending Lf[a]->A, Lf[b]->B
    u = Lf[b] - Lf[a]; v = B - A; th = np.arctan2(v[1], v[0]) - np.arctan2(u[1], u[0])
    Rm = np.array([[np.cos(th), -np.sin(th)], [np.sin(th), np.cos(th)]]); T = lambda p: Rm @ (p - Lf[a]) + A
    return {k: T(p) for k, p in Lf.items()}, T(Cf)
def sat(P, Q):
    for poly in (P, Q):
        for i in range(len(poly)):
            e = poly[(i + 1) % len(poly)] - poly[i]; ax_ = np.array([-e[1], e[0]])
            a, b = P @ ax_, Q @ ax_
            if a.max() <= b.min() + 1e-9 or b.max() <= a.min() + 1e-9: return False
    return True
rng = np.random.default_rng(1); best = None
for trial in range(4000):
    root = int(rng.integers(14)); L, C = local(root); place = {root: (L, C)}; tree = []; front = [root]
    order = list(adj.keys()); rng.shuffle(order); ok = True
    while len(place) < 14 and ok:
        cand = [(f, g) for (f, g) in order if (f in place) != (g in place)]
        if not cand: ok = False; break
        f, g = cand[0]; par, ch = (f, g) if f in place else (g, f)
        a, b = adj[(f, g)]; Lc, Cc = local(ch); Pm = place[par][0]
        Lc2, Cc2 = fit(Lc, Cc, a, b, Pm[a], Pm[b])
        cr = lambda u, v: u[0] * v[1] - u[1] * v[0]
        assert cr(Lc2[b] - Lc2[a], Cc2 - Lc2[a]) * cr(Pm[b] - Pm[a], place[par][1] - Pm[a]) < 0   # child lands across the fold
        Pnew = np.array([Lc2[k] for k in regs[ch]])
        if any(sat(Pnew, np.array([place[q][0][k] for k in regs[q]])) for q in place): ok = False; break
        place[ch] = (Lc2, Cc2); tree.append((min(f, g), max(f, g)))
    if not ok or len(place) < 14: continue
    pts = np.array([p for q in place for p in place[q][0].values()]); area = np.ptp(pts[:, 0]) * np.ptp(pts[:, 1])
    nfold = sum(1 for t in ties if t in tree)
    score = area - 0.15 * nfold
    if best is None or score < best[0]: best = (score, place, tree, area, nfold)
score, place, tree, area, nfold = best
print('nets found; best: folds', len(tree), 'ties across folds', nfold, 'of', len(ties), 'bbox area', round(area, 2))
import matplotlib.patheffects as pe
fig, ax = plt.subplots(figsize=(14, 11))
col = lambda g: '#00e000' if g <= 4.0 else '#ff6a00'
OUT = [pe.Stroke(linewidth=12, foreground='black'), pe.Normal()]
for f in range(14):
    P = np.array([place[f][0][k] for k in regs[f]]); ax.add_patch(plt.Polygon(P, closed=True, fc='#faf7f0', ec='none', zorder=1))
    for i in range(len(regs[f])):
        a_, b_ = regs[f][i], regs[f][(i + 1) % len(regs[f])]; g_ = next((h for h in range(14) if h != f and a_ in regs[h] and b_ in regs[h]), None)
        if g_ is not None and (min(f, g_), max(f, g_)) in tree: continue
        ax.plot(*zip(place[f][0][a_], place[f][0][b_]), color='#222', lw=2, zorder=1.6)
    c = place[f][1]; fc = '#7a4a1e' if f < 6 else '#e8dfcc'
    ax.add_patch(plt.Circle(c, 0.5, fc=fc, ec='#c0392b' if f >= 12 else '#333', lw=3 if f >= 12 else 1.2, zorder=2))
    ax.text(c[0], c[1], str(f + 1), ha='center', va='center', fontsize=16, weight='bold', color='white' if f < 6 else 'black', zorder=3)
letters = iter('ABCDEFGHIJKLMNOPQRSTUVWXYZ')
for (f, g), (a, b) in adj.items():
    if (f, g) in tree:
        A, B = place[f][0][a], place[f][0][b]; ax.plot(*zip(A, B), color='#555', lw=1.5, ls=(0, (6, 4)), zorder=1.6)
        if (f, g) in ties:
            cf, cg = place[f][1], place[g][1]; u = n(cg - cf); ax.plot(*zip(cf + 0.5 * u, cg - 0.5 * u), color=col(ties[(f, g)]), lw=9, solid_capstyle='butt', zorder=2.5, path_effects=OUT)
    elif (f, g) in ties:
        L = next(letters); c_ = col(ties[(f, g)])
        for q, r in ((f, g), (g, f)):
            A, B = place[q][0][a], place[q][0][b]; m = (A + B) / 2; cq = place[q][1]; inw = n(cq - m)
            ax.plot(*zip(m, cq - 0.5 * inw), color=c_, lw=9, solid_capstyle='butt', zorder=2.5, path_effects=OUT)
            ax.text(*(m + 0.08 * inw - 0.12 * n(np.array([-(B - A)[1], (B - A)[0]])) * 0), L, ha='center', va='center', fontsize=11, weight='bold', color='black', zorder=4,
                    bbox=dict(boxstyle='circle,pad=0.2', fc=c_, ec='black', lw=2))
ax.set_aspect('equal'); ax.axis('off'); ax.autoscale_view()
ax.set_title('Folding net of the 14-cap rim-node ball (all caps the same size, d = cap diameter; ball radius 1.18 d)\n'
             'solid lines = cut edges, dashed = fold lines; fold up so the caps face inward and the faces close into 12 pentagons + 2 hexagons\n'
             'green = touching tie, orange = bridging tie; a lettered mark on a cut edge meets the same letter when folded', fontsize=11)
key = '  '.join(f'{k + 1} {NAMES[k]}' for k in range(6)) if False else ('sockets (brown): 1 pit strut; 2, 4, 6 rim struts; 3, 5 struts to hexagon middles.   '
      'closing caps (pale): 7-14; red ring = the two hexagon faces 13, 14.')
fig.text(0.5, 0.06, key, ha='center', fontsize=10); fig.text(0.5, 0.035, 'With Claude (Anthropic). DICTO', ha='center', fontsize=9)
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight'); print('saved')
