# The DICTO heptahedra of the five Platonic solids (#126 Platonic bodies: cone from the centre O over each face, a square or
# pentagon split at its centre; each cone tetrahedron cut at three corners by a third, O kept), in security rings (DICTO 11 Dec
# 2026: "I am more interested in the platonic solids initially", option 2). Every DICTO heptahedron is an affine image of the
# regular one, so all five take the same 120-ring layout as render_rings.py (28 + 28 + 28 + 24 + 4 + 4 + 4); only the ring
# shapes change. For each solid: the ring triangles' side lengths against one common ring size s (the scale that makes the
# mean side s), and their angles; B1NR (tip to tip) and six-tie renders, D·I·C·T·O order. Float.
# Usage (compute host): LOGO=<logo> python3 platonic_rings.py <outdir>. With Claude (Anthropic).
import os, sys, math, json, numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.path import Path; from matplotlib.patches import PathPatch, Polygon
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); LOGO = os.environ.get('LOGO')
phi = (1 + 5 ** .5) / 2
def cyc(v): return [v, (v[2], v[0], v[1]), (v[1], v[2], v[0])]
def solid(name):
    if name == 'T': V = [(1, 1, 1), (1, -1, -1), (-1, 1, -1)]; return np.array(V, float)              # one face of the tetrahedron
    if name == 'O': return np.array([(1, 0, 0), (0, 1, 0), (0, 0, 1)], float)                          # one face of the octahedron
    if name == 'I':                                                                                       # one face of the icosahedron
        return np.array([(0, 1, phi), (0, -1, phi), (phi, 0, 1)], float)
    if name == 'C': return np.array([(0, 0, 1), (1, 1, 1), (1, -1, 1)], float)                        # face centre + edge, cube
    if name == 'D':                                                                                       # face centre + edge, dodecahedron
        pent = [np.array(p, float) for p in ((1, 1, 1), (0, 1 / phi, phi), (0, -1 / phi, phi), (1, -1, 1), (phi, 0, 1 / phi))]
        F = sum(pent) / 5; return np.array([F, pent[1], pent[2]])
NAMES = {'D': 'dodecahedron', 'I': 'icosahedron', 'C': 'cube', 'T': 'tetrahedron', 'O': 'octahedron'}
def layout(O, A, B, C):
    cen = (O + A + B + C) / 4
    def keep(w): return all(w.get(k, 0) < 2 / 3 - 1e-9 for k in 'ABC')
    def face_rings(P, names, n=6):
        out = []
        for i in range(n):
            for j in range(n - i):
                tris = [((i, j), (i + 1, j), (i, j + 1))]
                if i + j < n - 1: tris.append(((i + 1, j), (i + 1, j + 1), (i, j + 1)))
                for T in tris:
                    pts = [P[0] + (a / n) * (P[1] - P[0]) + (b / n) * (P[2] - P[0]) for a, b in T]
                    ca = sum(a for a, b in T) / 3 / n; cb = sum(b for a, b in T) / 3 / n
                    if keep({names[0]: 1 - ca - cb, names[1]: ca, names[2]: cb}): out.append(pts)
        return out
    faces = [(nm, face_rings(P, nm)) for P, nm in (((O, A, B), 'OAB'), ((O, B, C), 'OBC'), ((O, C, A), 'OCA'), ((A, B, C), 'ABC'))]
    for k, X in (('A', A), ('B', B), ('C', C)):
        P = [X + (Y - X) / 3 for Y in (O, A, B, C) if Y is not X]
        faces.append(('cut ' + k, [[P[0] + (a / 2) * (P[1] - P[0]) + (b / 2) * (P[2] - P[0]) for a, b in T]
                                   for T in (((0, 0), (1, 0), (0, 1)), ((1, 0), (2, 0), (1, 1)), ((0, 1), (1, 1), (0, 2)), ((1, 0), (1, 1), (0, 1)))]))
    return faces, cen
def tri_stats(T):
    L = [np.linalg.norm(T[(m + 1) % 3] - T[m]) for m in range(3)]
    ang = []
    for m in range(3):
        u, v = T[(m + 1) % 3] - T[m], T[(m + 2) % 3] - T[m]; ang.append(math.degrees(math.acos(u @ v / np.linalg.norm(u) / np.linalg.norm(v))))
    return L, ang
rows, data = [], {}
for key in 'DICTO':
    X = solid(key); O = np.zeros(3)
    faces, cen = layout(O, X[0], X[1], X[2])
    assert sum(len(r) for _, r in faces) == 120
    sides = [l for _, R in faces for T in R for l in tri_stats(T)[0]]
    s = float(np.mean(sides)); angs = [a for _, R in faces for T in R for a in tri_stats(T)[1]]
    per = {}
    for nm, R in faces:
        Ls = [l / s for T in R for l in tri_stats(T)[0]]; As = [a for T in R for a in tri_stats(T)[1]]
        per[nm] = dict(side_min=min(Ls), side_max=max(Ls), ang_min=min(As), ang_max=max(As))
    data[key] = dict(faces=faces, cen=cen, s=s)
    rows.append((key, min(sides) / s, max(sides) / s, min(angs), max(angs), per))
    print(f"{NAMES[key]:12s}: ring sides {min(sides)/s:.3f} s .. {max(sides)/s:.3f} s; ring angles {min(angs):.1f}° .. {max(angs):.1f}°")
json.dump([dict(solid=NAMES[k], side_min=a, side_max=b, angle_min=c, angle_max=d,
                faces={f: {kk: round(vv, 4) for kk, vv in v.items()} for f, v in per.items()}) for k, a, b, c, d, per in rows],
          open(os.path.join(OUT, 'platonic-rings.json'), 'w'), indent=1)
# ---- renders ----
def view(az, el):
    a, e = math.radians(az), math.radians(el)
    f = -np.array([math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)])
    r = np.cross(f, [0, 0, 1.0]); r /= np.linalg.norm(r); u = np.cross(r, f)
    L = -f * 0.55 + u * 0.65 - r * 0.45; L /= np.linalg.norm(L)
    return f, r, u, L
def rounded(P, k):
    verts, codes = [], []
    for n in range(3):
        a, b, c = P[n - 1], P[n], P[(n + 1) % 3]
        verts += [b + (a - b) * k, b, b + (c - b) * k]
        codes += ([Path.MOVETO] if not codes else [Path.LINETO]) + [Path.CURVE3, Path.CURVE3]
    verts.append(verts[0]); codes.append(Path.CLOSEPOLY); return Path(verts, codes)
FACE, CUT, RING, TIE = np.array([0.85, 0.66, 0.2]), np.array([0.95, 0.85, 0.55]), '#f7f7f2', '#111111'
STYLE = {'six': dict(k=0.10, ts=(0.25, 0.75), mid=False, tips=False, shrink=0.035, title='six ties per ring (two per side)'),
         'b1nr': dict(k=0.14, ts=(), mid=True, tips=True, shrink=0.0, title='B1NR: three connections per ring, tip to tip')}
for sname, st in STYLE.items():
    fig, axs = plt.subplots(2, 5, figsize=(20, 8.6), dpi=130)
    for col, key in enumerate('DICTO'):
        faces, cen = data[key]['faces'], data[key]['cen']
        # view along the line from the base centroid through O (kept corner in front) and the reverse
        axis = cen / np.linalg.norm(cen)
        az = math.degrees(math.atan2(axis[1], axis[0])); el = math.degrees(math.asin(axis[2]))
        for row, (vaz, vel, vt) in enumerate(((az + 180 + 25, -el + 20, 'kept corner in front'), (az + 25, el + 20, 'base hexagon, cut faces'))):
            ax = axs[row, col]; f, r, u, Lt = view(vaz, vel); pr = lambda P: np.array([[p @ r, p @ u] for p in P])
            for nm, rings in faces:
                n = np.cross(rings[0][1] - rings[0][0], rings[0][2] - rings[0][0]); n /= np.linalg.norm(n)
                if n @ (rings[0][0] - cen) < 0: n = -n
                if n @ f > -1e-9: continue
                shade = 0.55 + 0.45 * max(0.0, float(n @ Lt)); base = (CUT if nm.startswith('cut') else FACE) * shade
                for T in rings: ax.add_patch(Polygon(pr(T), closed=True, fc=np.clip(base, 0, 1), ec='none', zorder=1))
                for T in rings:
                    if st['mid']: T = [(T[m] + T[(m + 1) % 3]) / 2 for m in range(3)]
                    c3 = sum(T) / 3; Ti = [c3 + (p - c3) * (1 - st['shrink']) for p in T]
                    ax.add_patch(PathPatch(rounded(pr(Ti), st['k']), fc='none', ec=RING, lw=1.8, zorder=2))
                    ax.add_patch(PathPatch(rounded(pr(Ti), st['k']), fc='none', ec='#5a5a52', lw=0.4, zorder=3))
                    for m in range(3):
                        a, b = Ti[m], Ti[(m + 1) % 3]
                        for t in st['ts']: ax.plot(*pr([a + (b - a) * t])[0], marker='s', ms=1.6, color=TIE, zorder=4)
                    if st['tips']:
                        for p in pr(Ti): ax.plot(*p, marker='s', ms=1.8, color=TIE, zorder=4)
            ax.set_aspect('equal'); ax.autoscale_view(); ax.axis('off')
            if row == 0:
                k, a, b, c, d, per = next(x for x in rows if x[0] == key)
                ax.set_title(f'{NAMES[key]}\nring sides {a:.2f}–{b:.2f} s, angles {c:.0f}°–{d:.0f}°', fontsize=10)
    fig.suptitle(f'DICTO heptahedra of the Platonic solids in security rings, {st["title"]}: 120 rings each '
                 f'(top: kept corner in front; bottom: base and cut faces). s = mean ring side.', fontsize=11)
    if LOGO:
        lg = plt.imread(LOGO); a2 = fig.add_axes([0.93, 0.01, 0.06, 0.06]); a2.imshow(lg); a2.axis('off')
    fig.savefig(os.path.join(OUT, f'platonic-rings-{sname}.png'), dpi=130, bbox_inches='tight'); plt.close(fig)
ok = all(os.path.exists(os.path.join(OUT, f'platonic-rings-{n}.png')) for n in STYLE) and len(rows) == 5
print('FINAL ok' if ok else 'FINAL FAIL')
