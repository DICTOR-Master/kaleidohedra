# Render the 4 oxygen cells of cubic/hexagonal ice stacking (study 2026-12-07-ice-heptahedra, ice_mixed.py). With Claude (Anthropic).
import itertools, numpy as np
exec(open('ice_mixed.py').read().split('random.seed(7)')[0])
from scipy.spatial import HalfspaceIntersection
def polys(P, i0):
    ctr = P[i0]; Q = P[np.linalg.norm(P - ctr, axis=1) < 2.4]; Q = Q[np.linalg.norm(Q - ctr, axis=1) > 1e-9] - ctr
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; F = []
    for n, h in zip(N, d):
        on = np.array([p for p in V if abs(n @ p - h) < 1e-7])
        if len(on) < 3: continue
        on = np.unique(np.round(on, 9), axis=0)
        if len(on) < 3: continue
        c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        F.append(on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))])
    return F
cases = [('cubic, cubic\ntriakis truncated tetrahedron', list('ABCABCABCABC'), 6, 0),
         ('hexagonal, hexagonal\nDICTO\'s three-heptahedra solid', list('ABABABABABAB'), 6, 0),
         ('hexagonal then cubic\nmixed cell', None, None, None),
         ('cubic then hexagonal\nmixed cell', None, None, None)]
# find mixed contexts in a sequence: layer i 'h' with bonded-side neighbour 'c' and vice versa
seq = list('ABCABACBCABCBA'); P, lab = build(seq); idx = {l: j for j, l in enumerate(lab)}
hc = lambda j: 'h' if seq[j - 1] == seq[j + 1] else 'c'
want = {}
for i in range(3, len(seq) - 3):
    for k in (0, 1):
        nb = i - 1 if k == 0 else i + 1; key = (hc(i), hc(nb))
        if key in (('h', 'c'), ('c', 'h')) and key not in want: want[key] = (i, k)
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
fig = plt.figure(figsize=(16, 4.6))
COL = {3: (0.85, 0.80, 0.68), 4: (0.70, 0.78, 0.86), 6: (0.55, 0.70, 0.85), 9: (0.80, 0.55, 0.55)}
for j, (title, sq, li, k) in enumerate(cases):
    if sq is not None:
        Pq, lq = build(sq); iq = {l: t for t, l in enumerate(lq)}; F = polys(Pq, iq[(li, k, 0, 0)])
    else:
        key = ('h', 'c') if j == 2 else ('c', 'h'); i, kk = want[key]; F = polys(P, idx[(i, kk, 0, 0)])
    print(title[:20], len(F), flush=True)
    if not F: continue
    ax = fig.add_subplot(1, 4, j + 1, projection='3d')
    ax.add_collection3d(Poly3DCollection(F, facecolors=[COL.get(len(f), (0.7, 0.7, 0.7)) for f in F], edgecolor='k', lw=0.6, alpha=0.92))
    lim = 0.48; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1)); ax.view_init(18, 30); ax.set_axis_off()
    ax.set_title(title + f'\n{len(F)} faces: ' + ', '.join(f'{sum(1 for f in F if len(f) == s)}x{s}-gon' for s in sorted({len(f) for f in F})), fontsize=9.5)
fig.suptitle('The four oxygen cells of cubic / hexagonal ice stacking (stacking axis vertical; nine-gons red, hexagons blue)  ·  DICTO', fontsize=11)
fig.savefig('../figures/ice_cells.png', dpi=110, bbox_inches='tight'); print('FINAL ok' if len(want) == 2 else 'FINAL FAIL (mixed contexts not found)')
