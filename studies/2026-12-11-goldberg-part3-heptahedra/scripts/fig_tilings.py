"""Part III figure (13 Dec 2026; with Claude (Anthropic)): the plane tilings of the pentagons of types 2, 6, 7 and 8 under
which the prisms 7-II, 7-VI, 7-VII, 7-VIII fill space. Types 6-8: the exact frames data/t{6,7,8}_frame.txt (two pentagons
P, Q; glide g(X, Y) = (X + a, -Y) and half-turn h(X, Y) = (-X, 2 q0 - Y)) evaluated at one t. Type 2: the normal form of
t2_exact.py (A = (0, a2), B, D = (-1, -a2), C = B + l (D' - B), E = g(C); half-turn s about the midpoint of AB, glide
g(x, y) = (x + 1, -y)) at one convex member. The orbit of the block under the group is grown in a disc; checks (shapely):
no two tiles overlap (area < 1e-9 of a tile) and the tiles cover the inner window. The block bold, one lattice cell dashed;
tiles shaded by class (P or Q) and lighter when mirrored. Writes FIG-p3-tilings.png. FINAL ok."""
import sys, numpy as np, sympy as sp, itertools
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from matplotlib.patches import Polygon as MP
from shapely.geometry import Polygon, box
from shapely.ops import unary_union
DATA = sys.argv[1]; OUT = sys.argv[2]
t = sp.symbols('t', positive=True)
def frame(typ, tv):
    d = {}
    for line in open(f'{DATA}/t{typ}_frame.txt'):
        if '=' in line: k, v = line.split('=', 1); d[k.strip()] = v.strip()
    ev = lambda s: complex(sp.N(sp.sympify(s, locals={'t': t}).subs(t, tv)))
    P = np.array([[float(sp.N(c.subs(t, tv))) for c in sp.sympify(d['P' + x], locals={'t': t})] for x in 'ABCDE'])
    Q = np.array([[float(sp.N(c.subs(t, tv))) for c in sp.sympify(d['Q' + x], locals={'t': t})] for x in 'ABCDE'])
    a, q0 = ev(d['a']).real, ev(d['q0']).real
    g = (np.diag([1.0, -1.0]), np.array([a, 0.0])); h = (-np.eye(2), np.array([0.0, 2 * q0]))
    return [P, Q], [g, h]
def type2(a2, b1, b2, l):
    A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2])
    C = B + l * (Dp - B); E = np.array([C[0] + 1, -C[1]]); P = np.array([A, B, C, D, E], float)
    s = (-np.eye(2), A + B); g = (np.diag([1.0, -1.0]), np.array([1.0, 0.0])); return [P], [s, g]
def cr2(u, v): return u[0] * v[1] - u[1] * v[0]
def inv(m): Mi = np.linalg.inv(m[0]); return (Mi, -Mi @ m[1])
def comp(m, n): return (m[0] @ n[0], m[0] @ n[1] + m[1])
def app(m, X): return X @ m[0].T + m[1]
def convex(P):
    cr = [cr2(P[(i + 1) % 5] - P[i], P[(i + 2) % 5] - P[(i + 1) % 5]) for i in range(5)]
    return all(c > 0 for c in cr) or all(c < 0 for c in cr)
def orbit(tiles, gens, R):
    gens = gens + [inv(x) for x in gens]; c0 = np.mean(np.vstack(tiles), 0)
    seen = {}; front = [(i, (np.eye(2), np.zeros(2))) for i in range(len(tiles))]
    while front:
        nf = []
        for i, m in front:
            V = app(m, tiles[i]); key = tuple(np.round(np.sort(V, 0).ravel(), 6))
            if key in seen or np.linalg.norm(V.mean(0) - c0) > R: continue
            seen[key] = (i, m, V); nf += [(i, comp(x, m)) for x in gens]
        front = nf
    return list(seen.values()), c0
ok = True
panels = []
def minang(P):
    out = []
    for k in range(5):
        u, v = P[(k + 1) % 5] - P[k], P[(k - 1) % 5] - P[k]; out.append(np.arccos(np.clip(u @ v / np.linalg.norm(u) / np.linalg.norm(v), -1, 1)))
    return min(min(out), min(np.pi - a for a in out))      # far from 0 and from 180 degrees: every corner reads as a corner
# type 2: the convex member with the largest smallest angle on a grid (a2, b1, b2 in steps of 0.1, l in steps of 0.05)
best = None
for a2, b1, b2, l in itertools.product(np.arange(-1.5, 1.51, 0.1), np.arange(-1.5, 1.51, 0.1), np.arange(-1.5, 2.51, 0.1), np.arange(0.1, 0.91, 0.05)):
    T = type2(a2, b1, b2, l)[0][0]
    if convex(T) and Polygon(T).is_valid:
        sc = minang(T)
        if best is None or sc > best[0]: best = (sc, (round(a2, 2), round(b1, 2), round(b2, 2), round(l, 2)))
a2, b1, b2, l = best[1]
panels.append(('type 2 (7-II): a2 = %g, B = (%g, %g), l = %g' % (a2, b1, b2, l), type2(a2, b1, b2, l)))
for typ, rng in ((6, (0.28, 0.99)), (7, (0.05, 6.0)), (8, (0.02, 0.98))):
    best = None
    for k in range(1, 60):
        tv = sp.Rational(int(round((rng[0] + (rng[1] - rng[0]) * k / 60) * 100)), 100)
        try: tl, gs = frame(typ, tv)
        except Exception: continue
        if all(convex(T) and Polygon(T).is_valid for T in tl):
            sc = min(minang(T) for T in tl)
            if best is None or sc > best[0]: best = (sc, tv, (tl, gs))
    panels.append(('type %d (7-%s): t = %s' % (typ, {6: 'VI', 7: 'VII', 8: 'VIII'}[typ], best[1]), best[2]))
SH = [(0.80, 0.73, 0.60), (0.62, 0.68, 0.76)]
fig, axs = plt.subplots(2, 2, figsize=(12, 12))
for ax, (title, (tiles, gens)) in zip(axs.ravel(), panels):
    good = all(convex(T) for T in tiles)
    sc = 1 / np.sqrt(Polygon(tiles[0]).area); tiles = [T * sc for T in tiles]; gens = [(M, b * sc) for M, b in gens]
    orb, c0 = orbit(tiles, gens, 9.0)
    polys = [Polygon(V) for _, _, V in orb]; ta = polys[0].area
    over = max((a.intersection(b).area for a, b in itertools.combinations(polys, 2) if a.distance(b) < 1e-9), default=0)
    win = box(c0[0] - 4.5, c0[1] - 4.5, c0[0] + 4.5, c0[1] + 4.5)
    gap = win.difference(unary_union(polys)).area
    good &= over < 1e-9 * ta and gap < 1e-9 * win.area
    trans = sorted([m[1] for i, m, V in orb if i == 0 and np.allclose(m[0], np.eye(2)) and np.linalg.norm(m[1]) > 1e-9], key=np.linalg.norm)
    u = trans[0]; v = next(x for x in trans if abs(cr2(u, x)) > 1e-6)
    print(title, 'tiles', len(polys), 'overlap', over, 'gap', gap, 'cell', np.round(u, 3), np.round(v, 3), 'ok' if good else 'FAIL'); ok &= good
    for i, m, V in orb:
        col = np.array(SH[i % 2]); col = col + (1 - col) * 0.45 if np.linalg.det(m[0]) < 0 else col
        ax.add_patch(MP(V, closed=True, fc=col, ec=(0.25, 0.25, 0.25), lw=0.6))
    for T in tiles: ax.add_patch(MP(T, closed=True, fill=False, ec='black', lw=2.4))
    o = tiles[0].mean(0); cellp = np.array([o, o + u, o + u + v, o + v])
    ax.add_patch(MP(cellp, closed=True, fill=False, ec=(0.55, 0.1, 0.1), lw=1.6, ls='--'))
    ax.set_xlim(c0[0] - 4.5, c0[0] + 4.5); ax.set_ylim(c0[1] - 4.5, c0[1] + 4.5); ax.set_aspect('equal'); ax.axis('off')
    ax.set_title(title, fontsize=13)
fig.tight_layout(); fig.savefig(OUT, dpi=170)
print('FINAL ok' if ok else 'FINAL FAIL')
