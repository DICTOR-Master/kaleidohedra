#!/usr/bin/env python3
"""Renders: the Penta-die assembled from, and pulled apart into, (1) its 60 symmetry heptahedra and (2) its 360 #126 heptahedra.
With Claude (Anthropic). Exact geometry of data/symmetry_heptahedron.json and data/penta_die_heptahedra.json (double
precision); renderer of render_cleo.py (study 2026-12-04-torus-sat-batch), loaded up to its scene code as in
render_penta_hepta.py. Pulled apart: each piece moved outward along its centroid direction, by the same factor times its
centroid (each piece is a cone-like piece from the centre O, so it stays inside its own cone from O and no two overlap).
Checks before drawing:
  60 pieces: the 60 rotations of the icosahedral group (generated from the 5-fold turn about (0, phi, 1) and the 3-fold
  turn about (1, 1, 1), the die's frame) map the die's vertices onto themselves; the 60 images are distinct, their volumes
  sum to the die's, and random points of the die lie in exactly one piece (none in two).
  360 pieces: volumes sum to 8/9 of the die; random points lie in at most one piece; a point lies in no piece exactly when
  it lies in one of the pits: the 72 face pits (the pyramid from O over a face, shrunk by 1/3 toward the face point F) and
  the 110 corner pits (the die near a corner v, shrunk by 1/3 toward v).
Usage (from the study folder): scripts/render_assembled.py OUTDIR LOGO.png RENDER_CLEO.py ; ends FINAL ok.
"""
import sys, json, itertools, numpy as np
OUTDIR, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUTDIR + '/x.png', LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)
ok = True
def check(name, cond):
    global ok
    print(('ok   ' if cond else 'FAIL ') + name); ok &= bool(cond)

d = json.load(open('data/penta_die_heptahedra.json'))
V = np.array(d['die']['vertices']); FD = d['die']['faces']
kinds = {k['name']: k for k in d['kinds']}
sym = json.load(open('data/symmetry_heptahedron.json'))
P0 = np.array(sym['vertices'])
def vol(P):
    return ConvexHull(P).volume
dieV = vol(V)

# ---- the icosahedral rotation group in the die's frame
PHI = (1 + 5 ** 0.5) / 2
def axrot(ax, t):
    a = un(ax); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K
G = [np.eye(3)]; gens = [axrot([0, PHI, 1], 2 * np.pi / 5), axrot([1, 1, 1], 2 * np.pi / 3)]
while True:
    new = [g @ h for g in G for h in gens]
    add = [m for m in new if not any(np.allclose(m, x, atol=1e-9) for x in G)]
    uniq = []
    for m in add:
        if not any(np.allclose(m, x, atol=1e-9) for x in uniq): uniq.append(m)
    if not uniq: break
    G += uniq
check('group has 60 rotations', len(G) == 60)
def maps_onto(R, X):
    Y = X @ R.T
    return all(np.min(np.linalg.norm(X - y, axis=1)) < 1e-9 for y in Y)
check('every rotation maps the die vertices onto themselves', all(maps_onto(R, V) for R in G))
S60 = [P0 @ R.T for R in G]
cen60 = np.array([P.mean(0) for P in S60])
check('60 images distinct', min(np.linalg.norm(a - b) for a, b in itertools.combinations(cen60, 2)) > 1e-3)
v60 = sum(vol(P) for P in S60)
check(f'60 volumes sum to die volume ({v60:.12f} vs {dieV:.12f})', abs(v60 - dieV) < 1e-10)

def halfspaces(P):
    h = ConvexHull(P); return h.equations
def inside(eqs, X, tol):
    return np.all(X @ eqs[:, :3].T + eqs[:, 3] <= tol, axis=1)
rng = np.random.default_rng(5)
lo, hi = V.min(0), V.max(0)
X = rng.uniform(lo, hi, (40000, 3)); X = X[inside(halfspaces(V), X, -1e-6)]
E60 = [halfspaces(P) for P in S60]
cnt_strict = sum(inside(e, X, -1e-6).astype(int) for e in E60)      # interior points
cnt_loose = sum(inside(e, X, 1e-6).astype(int) for e in E60)
check(f'60 pieces: {len(X)} die points, none in two pieces, all in at least one (boundary tolerance 1e-6)',
      cnt_strict.max() <= 1 and cnt_loose.min() >= 1)

# ---- the 360 #126 heptahedra
def key(T):
    lens = lambda X: np.round([np.linalg.norm(X[1]), np.linalg.norm(X[2]), np.linalg.norm(X[3]),
                               np.linalg.norm(X[1] - X[2]), np.linalg.norm(X[2] - X[3]), np.linalg.norm(X[1] - X[3])], 7)
    for n, k in kinds.items():
        T0 = np.array(k['tetrahedron_OFab'])
        for p in itertools.permutations((1, 2, 3)):
            Xp = T[[0, *p]]
            if np.array_equal(lens(Xp), lens(T0)):
                return n, bool(np.sign(np.linalg.det(Xp[1:])) == np.sign(np.linalg.det(T0[1:])))
    raise ValueError('unmatched tetrahedron')
hept = lambda T: np.array([T[0]] + [2 / 3 * T[i] + 1 / 3 * T[j] for i in (1, 2, 3) for j in range(4) if j != i])
H360, tets, facept = [], [], []
for f in FD:
    c = V[f].mean(0)
    for k in range(5):
        T = np.array([np.zeros(3), c, V[f[k]], V[f[(k + 1) % 5]]])
        n, same = key(T); H360.append((hept(T), n, same)); tets.append(T)
check('360 heptahedra', len(H360) == 360)
check('every heptahedron: 3 triangles, 3 pentagons, 1 hexagon',
      all(sorted(len(i) for _, i in faces(P)) == [3, 3, 3, 5, 5, 5, 6] for P, _, _ in H360))
vh = sum(vol(P) for P, _, _ in H360)
check(f'360 volumes sum to 8/9 of the die ({vh:.12f} vs {8 / 9 * dieV:.12f})', abs(vh - 8 / 9 * dieV) < 1e-10)
EH = [halfspaces(P) for P, _, _ in H360]
ch_strict = sum(inside(e, X, -1e-6).astype(int) for e in EH)
ch_loose = sum(inside(e, X, 1e-6).astype(int) for e in EH)
ET = [halfspaces(T) for T in tets]
def in_pit(X, tol, corners=(1, 2, 3)):
    """face pits: 3(p - F) + F in a tetrahedron at F (corner 1); corner pits: 3(p - v) + v in a tetrahedron having v as a
    corner (corners 2, 3)"""
    r = np.zeros(len(X), bool)
    for T, e in zip(tets, ET):
        for c in corners:
            r |= inside(e, 3 * (X - T[c]) + T[c], tol)
    return r
pit_s, pit_l = in_pit(X, -1e-6), in_pit(X, 1e-6)
check('360 pieces: none in two pieces', ch_strict.max() <= 1)
check('a point is in no piece exactly when it is in a pit (away from boundaries)',
      not np.any((ch_loose == 0) & ~pit_l) and not np.any(pit_s & (ch_strict >= 1)))
check(f'empty fraction {np.mean(ch_loose == 0):.4f} ~ 1/9 = {1 / 9:.4f}', abs(np.mean(ch_loose == 0) - 1 / 9) < 0.01)
nfacepits, ncornerpits = len(FD), len(V)
check('72 face pits, 110 corner pits', (nfacepits, ncornerpits) == (72, 110))
fF, fC = np.mean(in_pit(X, 1e-6, (1,))), np.mean(in_pit(X, 1e-6, (2, 3)))
check(f'pit shares of the die: face pits {fF:.4f} ~ 1/27 = {1 / 27:.4f}, corner pits {fC:.4f} ~ 2/27 = {2 / 27:.4f}',
      abs(fF - 1 / 27) < 0.006 and abs(fC - 2 / 27) < 0.008)

# ---- render
TAN, SLATE = np.array([206, 186, 150]), np.array([140, 152, 170])
TONE = {'R': np.array([140, 152, 170]), 'S': np.array([222, 204, 166]), 'A': np.array([201, 176, 132]), 'B': np.array([176, 146, 104])}
DARK = 0.80
VIEW = un([0.62, 0.70, 0.36])
def scene(pieces, k):
    """pieces: (P, colour); k: pull-apart factor (0 = assembled)"""
    return [(P + k * P.mean(0), c) for P, c in pieces]
def draw(pieces, lim):
    return render(pieces, view(VIEW), lim, np.zeros(3))
p60 = [(P, TAN / 255) for P in S60]
col360 = [(P, TONE[n] / 255 * (1 if (same or kinds[n]['heptahedron_achiral']) else DARK)) for P, n, same in H360]
K60, K360 = 0.9, 1.1
ims = {}
for name, pcs, k in (('60a', p60, 0), ('60b', p60, K60), ('360a', col360, 0), ('360b', col360, K360)):
    sc = scene(pcs, k)
    lim = max(np.linalg.norm(P, axis=1).max() for P, _ in sc) * 1.04
    ims[name] = draw(sc, lim)
    print('rendered', name)

fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22)
fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 17)
def sheet(out, title, a, b, cap_a, cap_b):
    S, W = 780, 1600
    nl = max(len(cap_a), len(cap_b))
    cv = Image.new('RGB', (W, 60 + S + 16 + 22 * nl + 20), 'white'); dr = ImageDraw.Draw(cv)
    dr.text((24, 14), title, fill=(30, 30, 30), font=fb)
    for j, (im, cap) in enumerate(((a, cap_a), (b, cap_b))):
        x = 10 + j * (W // 2)
        cv.paste(im.resize((S, S), Image.LANCZOS), (x, 56))
        for i, line in enumerate(cap):
            dr.text((x + 14, 60 + S + 8 + 22 * i), line, fill=(30, 30, 30), font=fr)
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 10, 6), lg)
    cv.save(out); print('wrote', out)
sheet(OUTDIR + '/penta-die-60-symmetry-heptahedra.png',
      'The Penta-die from its 60 symmetry heptahedra (all 60 directly congruent)',
      ims['60a'], ims['60b'],
      ['(a) Assembled: the 60 rotations of the icosahedral group applied',
       'to one symmetry heptahedron give the whole Penta-die',
       '(60 x volume 0.073386894742 = 4.403213684528).',
       'Each piece: 2 triangles, 4 quadrilaterals, 1 hexagon.'],
      ['(b) Pulled apart: each piece moved outward along its',
       f'centroid direction (by {K60} x its centroid).',
       'This piece does not fill space (edge-closure test:',
       'its 75.74, 155.22 and 158.22 degree edges close in no way).'])
sheet(OUTDIR + '/penta-die-360-heptahedra.png',
      'The Penta-die from its 360 DICTO Heptahedra (#126): 4 kinds up to mirror, 8/9 of the die',
      ims['360a'], ims['360b'],
      ['(a) Assembled: the 360 heptahedra fill 8/9 of the die. The 1/9 left',
       'empty is 182 pits: at each of the 72 face points a pit of',
       '1/27 of the pyramid from the centre over that face (the pyramid',
       'shrunk by 1/3 toward the face point), and at each of the 110',
       'corners the die near that corner shrunk by 1/3 toward it,',
       'reaching in to 2/3 of the way from the centre to the corner.',
       'Face pits 1/27, corner pits 2/27 of the die volume.'],
      ['(b) Pulled apart: each heptahedron moved outward along its',
       f'centroid direction (by {K360} x its centroid); all 360 drawn.',
       "Slate: R (60, regular faces); tans: S (60), A + A' (60 + 60),",
       "B + B' (60 + 60), mirror twins A', B' a shade darker.",
       'Each: 3 triangles, 3 pentagons, 1 hexagon. All four kinds fill',
       "space (#126, Corollary 2; A and B with their twins A', B')."])
print('FINAL ok' if ok else 'FINAL FAIL')
