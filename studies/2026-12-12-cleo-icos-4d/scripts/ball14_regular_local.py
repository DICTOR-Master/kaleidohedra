# DICTO 13 Dec ("yes please do"): can the 8 closing caps be placed (sockets fixed at the strut directions, mirror symmetry,
# same face pattern 12 pentagons + 2 hexagons, no overlap) so every cap's contacts (all neighbours across its face edges) fall
# at fifths (72 deg) on pentagon caps and sixths (60 deg) on the hexagon caps? Minimise the largest departure; report per cap.
# TEST ONLY: nothing in the design changes. With Claude (Anthropic).
import numpy as np
src = open('ball14.py').read().split("NAMES += ['closing cap'] * 8")[0].replace("if best is None or mm > best[0]: best = (mm, W)", "if best is None or mm > best[0]: best = (mm, W); ZB = r.x.copy()")
exec(src)
from scipy.optimize import minimize
from scipy.spatial import SphericalVoronoi
rho = np.arcsin(0.5 / 1.18); TWO = 2 * rho
def nbrs(Wx):
    sv = SphericalVoronoi(Wx); sv.sort_vertices_of_regions()
    return [[g for g in range(14) if g != f and len(set(sv.regions[f]) & set(sv.regions[g])) == 2] for f in range(14)]
NB0 = nbrs(W)
def gaps(Wx, f):
    e1 = n(np.cross(np.cross(Wx[f], Wx[NB0[f][0]]), Wx[f])); e2 = np.cross(Wx[f], e1)
    th = np.sort([np.arctan2(Wx[g] @ e2, Wx[g] @ e1) % (2 * np.pi) for g in NB0[f]])
    return np.diff(np.r_[th, th[0] + 2 * np.pi])
def dev(Wx): return np.concatenate([gaps(Wx, f) - 2 * np.pi / len(NB0[f]) for f in range(14)])
iu = np.triu_indices(14, 1)
def energy(z, p):
    Wx = build(z); d = dev(Wx); ov = np.minimum(np.arccos(np.clip((Wx @ Wx.T)[iu], -1, 1)) - TWO, 0)
    return np.sum(np.abs(d) ** p) + 1e4 * np.sum(ov ** 2)
def report(Wx, tag):
    print(tag)
    for f in range(14):
        g = np.degrees(gaps(Wx, f)); print(f'  cap {f + 1:2d} ({len(NB0[f])} sides): {np.round(g, 1).tolist()}  largest departure {np.abs(g - 360 / len(NB0[f])).max():.1f}')
    print('  overall largest departure', round(float(np.degrees(np.abs(dev(Wx)).max())), 2), 'deg; closest caps', round(float(np.degrees(np.arccos(np.clip((Wx @ Wx.T)[iu], -1, 1)).min())), 2))
report(W, 'NOW (12 Dec placement):')
rng = np.random.default_rng(11); best = None; fails = {'overlap': 0, 'pattern': 0}
for trial in range(8):
    if trial % 10 == 0: print("trial", trial, "best so far", None if best is None else round(float(np.degrees(best[0])), 2), flush=True)
    z = ZB + (0 if trial == 0 else 0.05) * rng.normal(size=15)
    cons = {'type': 'ineq', 'fun': lambda zz: np.arccos(np.clip((build(zz) @ build(zz).T)[iu], -1, 1)) - TWO - 1e-6}
    z = minimize(lambda zz: np.sum(dev(build(zz)) ** 2), z, method='SLSQP', constraints=[cons], options={'maxiter': 500, 'ftol': 1e-12}).x
    Wx = build(z)
    if np.arccos(np.clip((Wx @ Wx.T)[iu], -1, 1)).min() < TWO - 1e-6: fails['overlap'] += 1; continue
    if nbrs(Wx) != NB0: fails['pattern'] += 1; continue
    m = np.abs(dev(Wx)).max()
    if best is None or m < best[0]: best = (m, Wx)
print('fails', fails)
if best is None: print('no valid placement found'); raise SystemExit
report(best[1], 'BEST POSSIBLE (sockets fixed, same face pattern):')
np.save('W_regular.npy', best[1]); print('FINAL ok')
