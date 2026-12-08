# DICTO · dictospheres.com — figures for the draft "Dehn Zero, Yet No Tiling, Until the Heptahedral Cut" (DICTO 9 Dec 2026). With Claude
# (Anthropic). House renderer (2026-12-04-ekp-vacuus render3d.py) through the lattice-cell figures' helpers (common.py: #126 cut, parts).
# Colours label pieces or hands: the neutral label palette (common.KIND), not the app's solid colours.
# fig1: the centre pyramids of the cube, RD and RT, each in its see-through solid.
# fig2: the RT cut into 120 heptahedra (faces split at their centres, each cone cut as in #126), coloured by hand: all 120; pulled apart
#       from the centre; the 4 pieces over one rhombus.
# fig3: the single pieces: the cube's, the RD's, the RT's in its two hands, and the RT piece with its flip (the box of #126).
# Checks (float, against the exact data of rt_hepta_kinds.py): 30 / 12 / 6 faces; 120 / 48 / 24 cones; the RT cones' volumes sum to the
# RT's; 60 + 60 hands for the RT, 24 + 24 for the RD, the cube's piece achiral (hands not defined: its two side corners are at equal
# distance); every RT piece congruent to the first or its mirror image (sorted distances); flip = point reflection in the box centre.
import os, sys, itertools
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from common import write, hepta, poly_part, frame, pca_dir, KIND, EDGE   # noqa: E402
OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
P = (1 + 5 ** .5) / 2
def zono_faces(G):
    G = [np.asarray(g, float) for g in G]; F = []
    for i, j in itertools.combinations(range(len(G)), 2):
        n = np.cross(G[i], G[j])
        for sg in (1, -1):
            c = sum(sg * np.sign(n @ G[k]) * G[k] / 2 for k in range(len(G)) if k not in (i, j))
            gi, gj = G[i] / 2, G[j] / 2
            F.append((c, [c + gi + gj, c + gi - gj, c - gi - gj, c - gi + gj]))
    return F
CUBE = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
RD = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
RT = [tuple(np.roll(v, s)) for s in range(3) for v in ((0, 1, P), (0, 1, -P))]
def solid(G):
    F = zono_faces(G); V = np.unique(np.round(np.vstack([np.array(f) for _, f in F]), 9), axis=0)
    idx = lambda p: int(np.argmin(np.linalg.norm(V - p, axis=1)))
    return V, [[idx(p) for p in f] for _, f in F], F
def cones(G):
    """(O, C, A, B) with A the corner nearer the centre (the lower-valence corner for RD and RT), B the farther"""
    out = []
    for c, f in zono_faces(G):
        for k in range(4):
            a, b = f[k], f[(k + 1) % 4]
            if np.linalg.norm(a) > np.linalg.norm(b) + 1e-9: a, b = b, a
            out.append((np.zeros(3), c, a, b))
    return out
hand = lambda T: int(np.sign(np.linalg.det(np.array([T[1], T[2], T[3]]))))
dists = lambda V: np.sort([np.linalg.norm(p - q) for p, q in itertools.combinations(V, 2)])
vol6 = lambda T: abs(np.linalg.det(np.array([T[1] - T[0], T[2] - T[0], T[3] - T[0]])))
ok = True
data = {}
for name, G, nf in (('cube', CUBE, 6), ('RD', RD, 12), ('RT', RT, 30)):
    V, F, Fz = solid(G); C = cones(G)
    from scipy.spatial import ConvexHull
    vs = sum(vol6(T) for T in C) / 6; vh = {'cube': 1.0, 'RD': 16.0, 'RT': 20 * P ** 3}[name]   # exact volumes (RT: 20 phi^3)
    assert abs(ConvexHull(V).volume - vh) < 1e-6
    H = [hand(T) for T in C]; equal = abs(np.linalg.norm(C[0][2]) - np.linalg.norm(C[0][3])) < 1e-9
    d0 = dists(hepta(*C[0])[0]); cong = all(np.allclose(dists(hepta(*T)[0]), d0) for T in C)
    print(f'{name}: faces {len(Fz)}, cones {len(C)}, cone volumes sum {vs:.9f} = exact solid volume {vh:.9f}: {abs(vs - vh) < 1e-9}; hands +{H.count(1)} -{H.count(-1)}; side corners equidistant (achiral cone): {equal}; all pieces congruent or mirror: {cong}')
    ok &= len(Fz) == nf and len(C) == 4 * nf and abs(vs - vh) < 1e-9 and cong
    if name != 'cube': ok &= H.count(1) == H.count(-1) == 2 * nf and not equal
    else: ok &= equal
    data[name] = (V, F, C, H)
# ---- fig1: centre pyramids in their solids
CREAM, SAND, SLATE, ROSE = '#e9dfc8', KIND[0], KIND[1], KIND[2]
def pyramid(c, f):
    Vp = np.array([np.zeros(3)] + list(f)); Fp = [[1, 2, 3, 4], [0, 2, 1], [0, 3, 2], [0, 4, 3], [0, 1, 4]]
    m = Vp.mean(0); Fo = []
    for q in Fp:
        n = np.cross(Vp[q[1]] - Vp[q[0]], Vp[q[2]] - Vp[q[0]]); Fo.append(q if n @ (Vp[q[0]] - m) > 0 else q[::-1])
    return Vp, Fo
scenes = []
for name, G in (('cube', CUBE), ('RD', RD), ('RT', RT)):
    V, F, C, H = data[name]; Fz = zono_faces(G)
    c, f = max(Fz, key=lambda cf: cf[0] @ np.array([0.35, 0.55, 1.0]))      # a face toward the viewer
    Vp, Fp = pyramid(c, f)
    nn = c / np.linalg.norm(c); u = np.cross([0, 1, 0], nn); u = u / np.linalg.norm(u) if np.linalg.norm(u) > 1e-6 else np.array([1.0, 0, 0])
    dirv = np.cos(np.radians(62)) * nn + np.sin(np.radians(62)) * u + np.array([0, 0.45, 0]); dirv /= np.linalg.norm(dirv)   # from the side: apex and base both seen
    s = 1 / np.max(np.linalg.norm(V, axis=1))
    E, d = frame(V * s, dirv, 1.08)
    scenes.append({'E': E, 'dir': d, 'parts': [poly_part(V * s, F, CREAM, 0.16, 0.0025), poly_part(Vp * s, Fp, SAND, 1.0, 0.0045)]})
write(os.path.join(OUT, 'fig1.html'), scenes)
# ---- fig2: the RT in 120 heptahedra, by hand
V, F, C, H = data['RT']; s = 1 / np.max(np.linalg.norm(V, axis=1)); DIR = np.array([0.42, 0.62, 0.66]); DIR /= np.linalg.norm(DIR)
col = lambda h: SAND if h > 0 else SLATE
parts0 = [poly_part(hepta(*T)[0] * s, hepta(*T)[1], col(h), 1.0, 0.0022) for T, h in zip(C, H)]
parts1 = []
for T, h in zip(C, H):
    Vh, Fh = hepta(*T); sh = 0.55 * T[1] / np.linalg.norm(T[1]) * np.linalg.norm(T[1]) / P ** 2
    parts1.append(poly_part((Vh + sh) * s, Fh, col(h), 1.0, 0.0022))
c0 = C[0][1]; four = [(T, h) for T, h in zip(C, H) if np.allclose(T[1], c0)]
assert len(four) == 4 and sorted(h for _, h in four) == [-1, -1, 1, 1]
cen = np.mean([hepta(*T)[0].mean(0) for T, _ in four], axis=0)
parts2 = [poly_part((hepta(*T)[0] - cen) * s * 2.2, hepta(*T)[1], col(h), 1.0, 0.004) for T, h in four]
E0, d0 = frame(V * s, DIR, 1.06)
P1 = np.vstack([np.array(q['v']) for q in parts1]); E1, d1 = frame(P1, DIR, 1.04)
dir2 = c0 / np.linalg.norm(c0) + 0.45 * np.cross([0, 1, 0], c0 / np.linalg.norm(c0)) + np.array([0, 0.35, 0]); dir2 /= np.linalg.norm(dir2)
P2 = np.vstack([np.array(q['v']) for q in parts2]); E2, d2 = frame(P2 - P2.mean(0), dir2, 1.12)
parts2 = [{**q, 'v': (np.array(q['v']) - P2.mean(0)).round(6).tolist()} for q in parts2]
write(os.path.join(OUT, 'fig2.html'), [{'E': E0, 'dir': d0, 'parts': parts0}, {'E': E1, 'dir': d1, 'parts': parts1}, {'E': E2, 'dir': d2, 'parts': parts2}])
# ---- fig3: single pieces; each scaled to its own solid's circumradius 1, shown at a common scale
def piece_scene(T, colr, s):
    Vh, Fh = hepta(*T); Vh = (Vh - Vh.mean(0)) * s
    return Vh, poly_part(Vh, Fh, colr, 1.0, 0.0045)
sc = []
Tc = data['cube'][2][0]; Td = data['RD'][2][data['RD'][3].index(1)]
TR = [T for T, h in zip(data['RT'][2], data['RT'][3]) if h > 0][0]; TL = [T for T, h in zip(data['RT'][2], data['RT'][3]) if h < 0][0]
ok &= np.allclose(dists(hepta(*TR)[0]), dists(hepta(*TL)[0]))
items = [(Tc, GREY := KIND[4], 'cube'), (Td, ROSE, 'RD'), (TR, SAND, 'RT'), (TL, SLATE, 'RT')]
sbig = []
for T, colr, nm in items: sbig.append(1 / np.max(np.linalg.norm(data[nm][0], axis=1)))
Vs = []; Ps = []
for (T, colr, nm), s_ in zip(items, sbig):
    Vh, part = piece_scene(T, colr, s_ * 2.6); Vs.append(Vh); Ps.append(part)
# panel 4 shows the other hand as the mirror image of panel 3 in the plane x = 0, seen from the mirrored direction, so the two panels are
# mirror pictures of each other (congruent to the RT's own left-handed pieces: checked above by sorted distances)
M = np.diag([-1.0, 1, 1]); Vm = Vs[2] @ M; Fh3 = hepta(*TR)[1]
ok &= np.allclose(dists(Vm), dists(hepta(*TL)[0] * sbig[3] * 2.6))
Vs[3] = Vm; Ps[3] = poly_part(Vm, [f[::-1] for f in Fh3], SLATE, 1.0, 0.0045)
DV = np.array(pca_dir(Vs[2]))
for k, (Vh, part) in enumerate(zip(Vs, Ps)):
    dv = DV if k == 2 else DV @ M if k == 3 else pca_dir(Vh)                 # each piece at its own scale, seen across its flat side
    E_, d_ = frame(Vh, dv, 1.15); sc.append({'E': E_, 'dir': d_, 'parts': [part]})
# the RT piece with its flip: point reflection in the centre of its box (edges (2/3)(X - O))
Vh, Fh = hepta(*TR); a = [(2 / 3) * (TR[i] - TR[0]) for i in (1, 2, 3)]; cb = TR[0] + sum(a) / 2
Vf = 2 * cb - Vh
ok &= np.allclose(dists(Vf), dists(Vh))
s_ = sbig[2] * 2.6
pv = [poly_part((Vh - cb) * s_, Fh, SAND, 1.0, 0.0045), poly_part((Vf - cb) * s_, Fh, SLATE, 1.0, 0.0045)]
Pv = np.vstack([np.array(q['v']) for q in pv]); E4, d4 = frame(Pv, pca_dir(Pv), 1.12)
sc.append({'E': E4, 'dir': d4, 'parts': pv})
# the flip is the mirror hand: its signed edge triple at the kept corner has the opposite sign
def sgn(Vx):
    e = sorted([Vx[1] - Vx[0], Vx[2] - Vx[0], Vx[3] - Vx[0]], key=np.linalg.norm); return np.sign(np.linalg.det(np.array(e)))
ok &= sgn(Vf) == -sgn(Vh) and sgn(hepta(*TL)[0]) == -sgn(Vh)
print('flip = other hand:', sgn(Vf) == -sgn(Vh))
write(os.path.join(OUT, 'fig3.html'), sc)
print('FINAL ok' if ok else 'FINAL FAIL')
