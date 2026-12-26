# #134 v2 Figure 2: 6-XX-1, 6-XX-2, 6-XX-0 rebuilt, each drawn with a perspective camera fitted to Goldberg's own
# drawing (1977 p. 103, 600 dpi), beside the crop of his drawing, corners labelled in both. Control: per-corner error.
import numpy as np, sys
from scipy.optimize import least_squares
from scipy.spatial import ConvexHull
from scipy.spatial.transform import Rotation as Rot
from PIL import Image
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt

g12 = Image.open('g6xx12.png').convert('L')
xx0 = Image.open('xx0.png').convert('L')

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

def fit(piece, img, p_init, npar, seeds=300, rotfix=None):
    rng = np.random.default_rng(7)
    def proj(p):
        rv = p[npar:npar+3] if rotfix is None else rotfix
        V = piece(p[:npar]); R = Rot.from_rotvec(rv).as_matrix(); t = p[npar+3:npar+6]
        X = V @ R.T + t
        return p[npar+6] * X[:, :2] / X[:, 2:3] + p[npar+7:npar+9], X
    def res(p):
        P, X = proj(p)
        return np.r_[(P - img).ravel(), 1e3 * np.minimum(X[:, 2] - 0.5, 0)]
    best = None
    for _ in range(seeds):
        p0 = np.r_[np.array(p_init) * rng.uniform(0.7, 1.3, npar), rng.normal(size=3) * 2, rng.normal(size=2), rng.uniform(3, 15), rng.uniform(300, 4000), img.mean(0)]
        try: r = least_squares(res, p0)
        except Exception: continue
        if best is None or r.cost < best.cost: best = r
    P, X = proj(best.x)
    x = best.x.copy()
    if rotfix is not None: x[npar:npar+3] = rotfix
    return x, P, X

def draw(ax, V, P, X, p, npar, names, title):
    faces, edges = faces_edges(V)
    R = Rot.from_rotvec(p[npar:npar+3]).as_matrix(); t = p[npar+3:npar+6]; cam = -R.T @ t
    vis = [np.dot(n, cam) + d > 1e-9 for n, d, _ in faces]
    for a, b, i, j in edges:
        ls = '-' if (vis[i] or vis[j]) else (0, (5, 4))
        ax.plot(*zip(P[a], P[b]), color='k', lw=1.6, ls=ls)
    for n, d, idx in faces:
        if np.dot(n, cam) + d > 1e-9:
            c = V[idx].mean(0)
            # order the face corners around their centre for a fill
            u = V[idx] - c; e1 = u[0] / np.linalg.norm(u[0]); e2 = np.cross(n, e1)
            order = np.argsort(np.arctan2(u @ e2, u @ e1))
            ax.fill(*P[np.array(idx)[order]].T, color='#c9b77a', alpha=0.25, lw=0)
    for k, nm in enumerate(names):
        ax.annotate(nm, P[k], xytext=(7, -7), textcoords='offset points', fontsize=11, color='#7a1f1f')
    ax.set_title(title, fontsize=11)
    return len(edges), len(faces)

def show(ax, im, box, img, names, title):
    ax.imshow(im.crop(box), cmap='gray', extent=(box[0], box[2], box[3], box[1]))
    for k, nm in enumerate(names):
        ax.plot(*img[k], 'o', ms=4, color='#7a1f1f')
        ax.annotate(nm, img[k], xytext=(7, -7), textcoords='offset points', fontsize=11, color='#7a1f1f')
    ax.set_title(title, fontsize=11)

rows = []
# 6-XX-1: B, L, R, A, L', R', D (fitxx1 corner reading, upper drawing of g6xx12.png)
img1 = np.array([[385, 390], [130, 550], [640, 465], [390, 85], [130, 395], [640, 330], [445, 205]], float)
n1 = ['B', 'L', 'R', 'A', "L'", "R'", 'D']
def p1(q):
    H, a = q; return np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, a], [1, 0, H - a], [0, 1, H - a], [.5, .5, H / 2]], float)
rows.append(('6-XX-1', g12, (60, 40, 720, 600), img1, n1, p1, [1.6, 1.0], 2))
# 6-XX-2: B, L, R, A, L', D (corners of the 26 Dec reading, L corrected to the dark-pixel end of its edge)
img2 = np.array([[400, 902], [130, 1200], [637, 870], [404, 650], [127, 935], [470, 792]], float)
n2 = ['B', 'L', 'R', 'A', "L'", 'D']
def p2(q):
    k, h = q; return np.array([[0, 0, 0], [1, 0, -k], [0, 1, k], [0, 0, k + h], [1, 0, k], [.5, .5, k + h / 2]], float)
rows.append(('6-XX-2', g12, (60, 610, 720, 1235), img2, n2, p2, [0.3, 0.5], 2))
# 6-XX-0: B, L, R, A, D (6-XX-1 at a = H; corners read on xx0.png)
img0 = np.array([[315, 318], [65, 465], [560, 388], [318, 32], [372, 190]], float)
n0 = ['B', 'L', 'R', 'A', 'D']
def p0(q):
    H, = q; return np.array([[0, 0, 0], [1, 0, 0], [0, 1, 0], [0, 0, H], [.5, .5, H / 2]], float)
rows.append(('6-XX-0', xx0, (0, 0, 650, 540), img0, n0, p0, [1.2], 1))

fig, axs = plt.subplots(3, 2, figsize=(9.5, 13))
rot1 = None
expected = {'6-XX-1': (7, 11, 6), '6-XX-2': (6, 10, 6), '6-XX-0': (5, 9, 6)}  # his captions and drawings
fails = []
for r, (nm, im, box, img, names, piece, init, npar) in enumerate(rows):
    p, P, X = fit(piece, img, init, npar, rotfix=rot1)
    if rot1 is None: rot1 = p[npar:npar+3].copy()  # the 6-XX-1 camera direction, shared by the drawings of the page
    err = np.linalg.norm(P - img, axis=1); rms = np.sqrt((err ** 2).mean())
    V = piece(p[:npar])
    show(axs[r, 0], im, box, img, names, f"{nm}: Goldberg's drawing (1977, p. 103)")
    ne, nf = draw(axs[r, 1], V, P, X, p, npar, names, (f"{nm} rebuilt, camera fitted to his drawing" if r == 0 else f"{nm} rebuilt, the camera of 6-XX-1"))
    for a in axs[r]:
        a.set_xlim(box[0], box[2]); a.set_ylim(box[3], box[1]); a.set_aspect('equal'); a.axis('off')
    if (len(V), ne, nf) != expected[nm]: fails.append(f'{nm} counts {(len(V), ne, nf)}')
    print(nm, 'params', np.round(p[:npar], 4), 'corners', len(V), 'edges', ne, 'faces', nf,
          'rms px', round(rms, 2), 'max px', round(err.max(), 1), dict(zip(names, np.round(err, 1))))
plt.tight_layout()
plt.savefig('FIG-p2-6XX012-v2.png', dpi=200)

# control: 6-XX-2 with D free on its front face x + y = 1 (D = (u, 1 - u, w)), same shared camera direction
def p2f(q):
    k, h, u, w = q; return np.array([[0, 0, 0], [1, 0, -k], [0, 1, k], [0, 0, k + h], [1, 0, k], [u, 1 - u, w]], float)
pf, Pf, Xf = fit(p2f, img2, [0.3, 0.5, 0.5, 0.6], 4, rotfix=rot1)
ef = np.linalg.norm(Pf - img2, axis=1)
print('6-XX-2 D free: params', np.round(pf[:4], 3), 'rms px', round(np.sqrt((ef ** 2).mean()), 2), 'max px', round(ef.max(), 1))
print('FINAL ok' if not fails else 'FINAL FAIL ' + '; '.join(fails))
