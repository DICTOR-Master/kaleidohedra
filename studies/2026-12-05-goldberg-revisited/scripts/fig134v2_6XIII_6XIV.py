# #134 v2 Figure 10: 6-XIII and 6-XIV, Goldberg's captions and drawings (1977 p. 102, 600 dpi) beside the two pieces
# rebuilt from his text, each drawn with a perspective camera fitted to his drawing. The corner correspondence is not
# assigned by hand: every isomorphism of the drawn edge graph onto the piece's edge graph is fitted (piece or its
# mirror image; for the 11-edge piece also its parameter a), and the best fit is kept. Control: per-corner error.
import numpy as np, itertools
from scipy.optimize import least_squares
from scipy.spatial import ConvexHull
from scipy.spatial.transform import Rotation as Rot
from PIL import Image
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt

def faces_edges(V):
    h = ConvexHull(V); groups = {}
    for simp, eq in zip(h.simplices, h.equations):
        key = tuple(np.round(eq / np.linalg.norm(eq[:3]), 6))
        groups.setdefault(key, set()).update(simp)
    faces = [(np.array(k[:3]), k[3], sorted(v)) for k, v in groups.items()]
    edges = []
    for i in range(len(faces)):
        for j in range(i + 1, len(faces)):
            sh = sorted(set(faces[i][2]) & set(faces[j][2]))
            if len(sh) == 2: edges.append((sh[0], sh[1], i, j))
    return faces, edges

def isomorphisms(dE, n, pE):
    """maps m: drawn corner -> piece corner with every drawn edge onto a piece edge (same counts, so a bijection of edges)"""
    dA = {i: set() for i in range(n)}; pA = {i: set() for i in range(n)}
    for a, b in dE: dA[a].add(b); dA[b].add(a)
    for a, b in pE: pA[a].add(b); pA[b].add(a)
    out = []
    def rec(m, used):
        i = len(m)
        if i == n: out.append(list(m)); return
        for c in range(n):
            if c in used or len(pA[c]) != len(dA[i]): continue
            if all((m[j] in pA[c]) for j in dA[i] if j < i):
                m.append(c); used.add(c); rec(m, used); m.pop(); used.discard(c)
    rec([], set())
    return out

def fit_camera(piece, npar, init, img, seeds=40, rng=np.random.default_rng(5)):
    def proj(p):
        V = piece(p[:npar]); R = Rot.from_rotvec(p[npar:npar+3]).as_matrix(); X = V @ R.T + p[npar+3:npar+6]
        return p[npar+6] * X[:, :2] / X[:, 2:3] + p[npar+7:npar+9], X
    def res(p):
        P, X = proj(p)
        return np.r_[(P - img).ravel(), 1e3 * np.minimum(X[:, 2] - 0.5, 0)]
    best = None
    for _ in range(seeds):
        p0 = np.r_[init, rng.normal(size=3) * 2, rng.normal(size=2), rng.uniform(4, 15), rng.uniform(300, 4000), img.mean(0)]
        try: r = least_squares(res, p0)
        except Exception: continue
        if best is None or r.cost < best.cost: best = r
    return best, proj

h = 0.5
def g13(q):  # goldberg6XIII, the text's 6-XIII (12 edges)
    return np.array([[h, 3*h, -h], [-h, 3*h, h], [1, 1, -h], [-h, 1, 1], [h, h, h], [1, 1, -1], [-1, 1, 1], [0, 0, 0]], float)
def g14(q):  # goldberg6XIV a, the text's 6-XIV (11 edges), -1 < a < 0
    a = q[0]
    return np.array([[3*h, h, -h], [3*h, a + h, -a - h], [h, 3*h, -h], [-a - h, 3*h, a + h], [h, h, h], [1, 1, -1], [0, 0, 0]], float)

# drawn corners and edges, read on gridded 2x enlargements of the 600 dpi crops (x13.png, x14.png)
d13 = np.array([[230, 57], [90, 117], [55, 230], [85, 345], [375, 325], [345, 92], [275, 280]], float)   # 6-XIII drawing: 7 corners
e13 = [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 0), (0, 2), (5, 6), (3, 6), (6, 4), (1, 4)]               # (1, 4) dashed
h13 = {(1, 4)}   # drawn dashed
d14 = np.array([[305, 37], [160, 117], [250, 112], [62, 312], [217, 290], [300, 337], [110, 362], [97, 460]], float)  # 8 corners
e14 = [(0, 1), (0, 2), (1, 2), (1, 3), (2, 4), (0, 5), (4, 5), (3, 6), (4, 6), (3, 7), (6, 7), (5, 7)]
h14 = set()      # drawn: no dashed edge

cases = [  # drawing symbol, crop, corners, edges, matching piece (by edge count), its text symbol, npar, init
    ('6-XIII', 'x13.png', d13, e13, g14, '6-XIV', 1, [-0.5], h13),
    ('6-XIV', 'x14.png', d14, e14, g13, '6-XIII', 0, [], h14),
]
page = Image.open('pg-04.png').convert('L')
capbox = {'6-XIII': (540, 560, 1460, 800), '6-XIV': (540, 1210, 1460, 1500)}
fig, axs = plt.subplots(2, 3, figsize=(13, 8.4), gridspec_kw={'width_ratios': [1.35, 1, 1]})
fails = []
for r, (dsym, crop, img, dE, piece, tsym, npar, init, dH) in enumerate(cases):
    im = Image.open(crop).convert('L')
    best = None
    for mirror in (1, -1):
        pc = (lambda q, piece=piece, mirror=mirror: piece(q) * np.array([mirror, 1, 1]))
        V0 = pc(init if npar else [])
        _, pedges = faces_edges(V0)
        pE = [(a, b) for a, b, _, _ in pedges]
        if len(pE) != len(dE) or len(V0) != len(img):
            print(dsym, 'COUNT MISMATCH', len(V0), len(pE), len(img), len(dE)); continue
        isos = isomorphisms(dE, len(img), pE)
        print(dsym, 'mirror' if mirror < 0 else 'direct', 'isomorphisms', len(isos))
        for m in isos:
            pm = (lambda q, pc=pc, m=m: pc(q)[m])
            fr, proj = fit_camera(pm, npar, init, img)
            if fr is None: continue
            if npar and not (-1 < fr.x[0] < 0): continue
            P, X = proj(fr.x); err = np.linalg.norm(P - img, axis=1); rms = np.sqrt((err ** 2).mean())
            Vc = pm(fr.x[:npar]); fc, ec = faces_edges(Vc)
            Rc = Rot.from_rotvec(fr.x[npar:npar+3]).as_matrix(); camc = -Rc.T @ fr.x[npar+3:npar+6]
            visc = [np.dot(n, camc) + d > 1e-9 for n, d, _ in fc]
            hid = {(a, b) for a, b, i, j in ec if not (visc[i] or visc[j])}
            hd = {tuple(sorted(e)) for e in dH}
            mism = len(hid ^ hd)
            key = (mism, rms)
            if best is None or key < best[-1]: best = (rms, err, fr.x, pm, P, mirror, m, key)
    if best is None: fails.append(f'{dsym}: no isomorphism'); continue
    rms, err, p, pm, P, mirror, m, key = best
    if key[0] != 0: fails.append(f'{dsym}: {key[0]} dashed-line mismatches')
    V = pm(p[:npar]); faces, edges = faces_edges(V)
    R = Rot.from_rotvec(p[npar:npar+3]).as_matrix(); cam = -R.T @ p[npar+3:npar+6]
    vis = [np.dot(n, cam) + d > 1e-9 for n, d, _ in faces]
    ax = axs[r, 0]; ax.imshow(page.crop(capbox[dsym]), cmap='gray'); ax.axis('off'); ax.set_title(f"Goldberg's caption of {dsym}", fontsize=11)
    ax = axs[r, 1]; ax.imshow(im, cmap='gray'); ax.axis('off')
    for k in range(len(img)):
        ax.plot(*img[k], 'o', ms=3.5, color='#7a1f1f'); ax.annotate(str(k + 1), img[k], xytext=(5, -6), textcoords='offset points', fontsize=10, color='#7a1f1f')
    ax.set_title(f"his drawing of {dsym}: {len(img)} corners, {len(dE)} edges", fontsize=11)
    ax = axs[r, 2]; ax.set_xlim(0, im.size[0]); ax.set_ylim(im.size[1], 0); ax.set_aspect('equal'); ax.axis('off')
    for a, b, i, j in edges:
        ax.plot(*zip(P[a], P[b]), color='k', lw=1.6, ls='-' if (vis[i] or vis[j]) else (0, (5, 4)))
    for n_, d_, idx in faces:
        if np.dot(n_, cam) + d_ > 1e-9:
            c = V[idx].mean(0); u = V[idx] - c; e1 = u[0] / np.linalg.norm(u[0]); e2 = np.cross(n_, e1)
            o = np.argsort(np.arctan2(u @ e2, u @ e1)); ax.fill(*P[np.array(idx)[o]].T, color='#c9b77a', alpha=0.25, lw=0)
    for k in range(len(img)):
        ax.annotate(str(k + 1), P[k], xytext=(5, -6), textcoords='offset points', fontsize=10, color='#7a1f1f')
    par = f", a = {p[0]:.2f}" if npar else ''
    ax.set_title(f"{tsym} of the text{par}: {len(V)} corners, {len(edges)} edges", fontsize=11)
    print(dsym, '-> piece', tsym, 'mirror' if mirror < 0 else 'direct', 'params', np.round(p[:npar], 3), 'rms px', round(rms, 2),
          'max px', round(err.max(), 1), 'per corner', np.round(err, 1), 'dashed mismatches', key[0])
plt.tight_layout(); plt.savefig('FIG-p2-6XIII-6XIV-v2.png', dpi=200)
print('FINAL ok' if not fails else 'FINAL FAIL ' + '; '.join(fails))
