"""Part III figure (13 Dec 2026; with Claude (Anthropic)): the two misprinted captions of Section 5. Left: the captions of
7-XXV and 7-XXVI cropped from our copy of Goldberg 1978, p. 179 (text only; no other change). Right: the exact pieces of the
5 December study (7-XXV at t = 1, 7-XXVI at g = 1/2, t = 3/2) drawn orthographically with every edge numbered (hidden edges
dashed). Checks: seven faces; 13 and 14 edges; Federico numbers 30 and 22 (heptahedra.py federico); the crops hold ink.
Writes FIG-p3-misprints.png. FINAL ok."""
import sys, itertools, numpy as np
PAGE, OUT = sys.argv[1], sys.argv[2]; sys.argv = sys.argv[:1]
from figs_part2_common import npts, Fr
import heptahedra as H7
from scipy.spatial import ConvexHull
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MP
from PIL import Image
def planes(P):
    ns = []
    for eq in ConvexHull(P).equations:
        if not any(np.allclose(eq, m, atol=1e-7) for m in ns): ns.append(eq)
    return ns
def struct(P):
    ns = planes(P); P = np.array([p for p in P if sum(abs(n[:3] @ p + n[3]) < 1e-7 for n in ns) >= 3])
    on = [{k for k, n in enumerate(ns) if abs(n[:3] @ p + n[3]) < 1e-7} for p in P]
    E = [(i, j, tuple(on[i] & on[j])) for i, j in itertools.combinations(range(len(P)), 2) if len(on[i] & on[j]) >= 2]
    F = []
    for k, n in enumerate(ns):
        idx = [i for i in range(len(P)) if k in on[i]]; c = P[idx].mean(0)
        u = P[idx[0]] - c; u /= np.linalg.norm(u); v = np.cross(n[:3], u)
        F.append((n[:3], sorted(idx, key=lambda i: np.arctan2((P[i] - c) @ v, (P[i] - c) @ u))))
    return P, E, F
ok = True
pg = Image.open(PAGE).convert('L'); crops = {'7-XXV': pg.crop((50, 100, 700, 182)), '7-XXVI': pg.crop((50, 340, 700, 420))}
for k, im in crops.items():
    ink = sum(1 for v in im.tobytes() if v < 128); print(k, 'crop', im.size, 'ink', ink); ok &= ink > 1500
ent = {e['key']: e for e in H7.ENTRIES}
pieces = {'7-XXV': (H7.c_7XXV, (Fr(1),), (13, 30)), '7-XXVI': (H7.c_7XXVI, (Fr(1, 2), Fr(3, 2)), (14, 22))}
fig = plt.figure(figsize=(13, 8.6))
for r, (k, (b, rep, (ne, nf))) in enumerate(pieces.items()):
    Pc, _, _ = H7.numeric(b, rep); fed = H7.federico(Pc)[0]; P, E, F = struct(npts(Pc))
    good = len(F) == 7 and len(E) == ne and fed == nf; ok &= good
    print(k, 'corners', len(P), 'faces', len(F), 'edges', len(E), 'Federico', fed, 'ok' if good else 'FAIL')
    ax0 = fig.add_axes([0.02, 0.55 - 0.5 * r, 0.5, 0.38]); ax0.imshow(np.array(crops[k]), cmap='gray', vmin=0, vmax=255); ax0.axis('off')
    ax0.set_title('%s: caption in our copy (1978, p. 179)' % k, fontsize=12, loc='left')
    c = P.mean(0); best = None; rng = np.random.default_rng(1)
    for d in rng.normal(size=(600, 3)):                       # the view that spreads the edge midpoints most (and the corners)
        d /= np.linalg.norm(d); u = np.cross([0, 0, 1.0], d)
        if np.linalg.norm(u) < 0.2: continue
        u /= np.linalg.norm(u); v = np.cross(d, u); Q = np.array([[(p - c) @ u, (p - c) @ v] for p in P]); sc = np.ptp(Q, 0).max()
        M = np.array([(Q[i] + Q[j]) / 2 for i, j, _ in E])
        sep = min(min(np.linalg.norm(a - b) for a, b in itertools.combinations(M, 2)), min(np.linalg.norm(a - b) for a, b in itertools.combinations(Q, 2))) / sc
        angs = []
        for a in range(len(P)):
            inc = [Q[j] - Q[i] if i == a else Q[i] - Q[j] for i, j, _ in E if a in (i, j)]
            for x, y in itertools.combinations(inc, 2):
                angs.append(np.arccos(np.clip(x @ y / (np.linalg.norm(x) * np.linalg.norm(y) + 1e-12), -1, 1)))
        sep *= min(angs)                                      # and no two edges at a corner seen nearly on top of each other
        if best is None or sep > best[0]: best = (sep, d, u, v)
    _, d, u, v = best; Q = np.array([[(p - c) @ u, (p - c) @ v] for p in P])
    vis = [n @ d > 1e-9 for n, _ in F]
    ax = fig.add_axes([0.56, 0.52 - 0.5 * r, 0.42, 0.45])
    for (n, idx), vv in zip(F, vis):
        if vv: ax.add_patch(MP(Q[idx], closed=True, fc=(0.86, 0.80, 0.66), ec='none', alpha=0.9))
    for m, (i, j, fs) in enumerate(E, 1):
        seen = any(vis[f] for f in fs)
        ax.plot(*zip(Q[i], Q[j]), color='black', lw=1.6 if seen else 0.9, ls='-' if seen else (0, (4, 3)))
        mid = (Q[i] + Q[j]) / 2; e = Q[j] - Q[i]; nrm = np.array([-e[1], e[0]]) / (np.linalg.norm(e) + 1e-12); nrm = nrm if nrm @ (mid - Q.mean(0)) >= 0 else -nrm; off = nrm * 0.045 * np.ptp(Q, 0).max()
        ax.text(*(mid + off), str(m), fontsize=11, ha='center', va='center', color=(0.15, 0.15, 0.15) if seen else (0.45, 0.45, 0.45),
                bbox=dict(boxstyle='circle,pad=0.15', fc='white', ec='none', alpha=0.8))
    ax.set_aspect('equal'); ax.axis('off'); lim = np.ptp(Q, 0).max() * 0.62; cq = (Q.max(0) + Q.min(0)) / 2
    ax.set_xlim(cq[0] - lim, cq[0] + lim); ax.set_ylim(cq[1] - lim, cq[1] + lim)
    ax.set_title('%s exact: %d corners, 7 faces, %d edges, F%d' % (k, len(P), len(E), fed), fontsize=12)
fig.savefig(OUT, dpi=170); print('FINAL ok' if ok else 'FINAL FAIL')
