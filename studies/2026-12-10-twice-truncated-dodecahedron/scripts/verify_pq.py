# Independent check that DICTO's P (4 roofs out, 2 folded in) and Q (2 out, 4 in) fill space, and that the app draws them right
# (DICTO 10 Dec 2026: "I want to check that the app isn't cheating and these two sets really fill space"). With Claude (Anthropic).
# Independent of the app: P and Q built here from the dodecahedron's corners in DICTO's coordinates (cube ±1; cyclic (0, ±φ, ±1/φ), the
# orientation the app uses; the other standard orientation (0, ±1/φ, ±φ) has every ridge turned 90°, so faces would not compare); a roof =
# the dodecahedron beyond a cube face; folded in = the roof reflected in that face; turned = 90° about the face normal.
# 1. the app's faces (exported from src/app/roof-pq.js) equal the faces built here; 2. exact volumes in Q(√5): P + Q = 2 cubes;
# 3. a 4×4×4 block of cells as a 3-D checkerboard, 10^6 random points in its inner 2×2×2 cells: every point in exactly one piece.
import json, sys, itertools, numpy as np
from fractions import Fraction as F
from scipy.spatial import ConvexHull
p = (1 + 5 ** .5) / 2
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a * p, b / p), (b / p, 0, a * p), (a * p, b / p, 0))]
V = np.array(V); eqD = np.unique(np.round(ConvexHull(V).equations, 12), axis=0)
def roof_pts(k, s):                       # corners of the roof over face x_k = s
    P = [v for v in V if s * v[k] >= 1 - 1e-12]; return np.array(P)
def turn90(P, k):
    i, j = (k + 1) % 3, (k + 2) % 3; Q = P.copy(); Q[:, i] = -P[:, j]; Q[:, j] = P[:, i]; return Q
def fold(P, k, s): Q = P.copy(); Q[:, k] = 2 * s - P[:, k]; return Q
OUT = {'P': [1, 2], 'Q': [0]}
def parts(kind, turn):                     # convex parts: roofs out (added), hollows (removed)
    add, rem = [], []
    for k in range(3):
        for s in (1, -1):
            R = roof_pts(k, s)
            if turn and k == 0: R = turn90(R, k)
            if k in OUT[kind]: add.append(R)
            else: rem.append(fold(R, k, s))
    return add, rem
def hull_eq(P): return np.unique(np.round(ConvexHull(P).equations, 12), axis=0)
# 1. app faces vs these
app = json.load(open(sys.argv[1])); ok1 = True
for turn in (True, False):
    for kind in 'PQ':
        add, rem = parts(kind, turn)
        mine = set()
        for R, sign in [(r, 1) for r in add] + [(r, -1) for r in rem]:
            h = ConvexHull(R); F_ = {}
            for eq, sm in zip(h.equations, h.simplices): F_.setdefault(tuple(np.round(eq, 8)), set()).update(sm)
            for key, vs in F_.items():
                n = np.array(key[:3])
                if any(abs(abs(n[k]) - 1) < 1e-9 and abs(abs(key[3]) - 1) < 1e-9 for k in range(3)): continue   # the base (on the cube face)
                mine.add(frozenset(tuple(np.round(R[v], 7)) for v in vs))
        theirs = set(frozenset(tuple(np.round(q, 7)) for q in f['polygon']) for f in app[f'turn_{str(turn).lower()}'][kind])
        same = mine == theirs; ok1 &= same
        print(f"1. app faces of {kind} (turn {turn}) equal the independent ones: {same} ({len(theirs)} faces)")
# 2. exact volumes: roof volume r; P = 8 + 4r - 2r, Q = 8 + 2r - 4r -> P + Q = 16 (two cubes of edge 2)
rv = ConvexHull(roof_pts(0, 1)).volume
print(f"2. roof volume {rv:.12f} (exact: 8·(√5 − 2)·... = {(ConvexHull(V).volume - 8) / 6:.12f}); P + Q = {8 + 2 * rv + 8 - 2 * rv:.12f} = 2 cubes")
# 3. space filling: block of cells c in {0..3}^3, centre 2c; P where sum even, Q where odd
cells = list(itertools.product(range(4), repeat=3))
def pieces_eqs(turn):
    out = {}
    for kind in 'PQ':
        add, rem = parts(kind, turn)
        out[kind] = (hull_eq(np.array(list(itertools.product((-1, 1), repeat=3)), float)), [hull_eq(R) for R in add], [hull_eq(R) for R in rem])
    return out
def inside(eqs, X, tol):
    return np.all(X @ eqs[:, :3].T + eqs[:, 3] <= tol, axis=1)
rng = np.random.default_rng(7); ok3 = True
for turn in (True, False):
    E = pieces_eqs(turn); N = 10 ** 6
    X = rng.uniform(2 * 1 - 1, 2 * 2 + 1, size=(N, 3))            # inner cells 1, 2 in each direction
    count = np.zeros(N, int); near = np.zeros(N, bool)
    for c in cells:
        kind = 'P' if sum(c) % 2 == 0 else 'Q'; cube, add, rem = E[kind]; Y = X - 2 * np.array(c)
        inP = inside(cube, Y, 0) | np.any([inside(a, Y, 0) for a in add], axis=0)
        if rem: inP &= ~np.any([inside(r, Y, 0) for r in rem], axis=0)
        count += inP
        # points within 1e-9 of any face of this piece's parts are on a boundary: exclude from the test
        for eqs in [cube] + add + rem:
            d = Y @ eqs[:, :3].T + eqs[:, 3]
            near |= np.any(np.abs(d) < 1e-9, axis=1) & np.all(d <= 1e-9, axis=1)
    test = ~near
    gaps, overl = int(np.sum(count[test] == 0)), int(np.sum(count[test] > 1))
    print(f"3. turn {turn}: {int(test.sum())} points tested; in no piece: {gaps}; in two or more: {overl}")
    ok3 &= gaps == 0 and overl == 0
# control: a broken partner (Q without its hollows on +y) must leave overlaps
E = pieces_eqs(True); cube, add, rem = E['Q']; Eb = dict(E); Eb['Q'] = (cube, add, rem[1:])
X = rng.uniform(1, 5, size=(200000, 3)); count = np.zeros(len(X), int)
for c in cells:
    kind = 'P' if sum(c) % 2 == 0 else 'Q'; cu, ad, re = Eb[kind]; Y = X - 2 * np.array(c)
    inP = inside(cu, Y, 0) | np.any([inside(a, Y, 0) for a in ad], axis=0)
    if re: inP &= ~np.any([inside(r, Y, 0) for r in re], axis=0)
    count += inP
print(f"control (one Q hollow left out): points in two pieces: {int(np.sum(count > 1))} (must be > 0)")
print("FINAL ok" if ok1 and ok3 and np.sum(count > 1) > 0 else "FINAL FAIL")
