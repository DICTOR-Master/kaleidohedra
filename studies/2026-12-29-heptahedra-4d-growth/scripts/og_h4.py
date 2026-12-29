# og_h4.py (29 Dec 2026): DICTO's Ogdoecontahedron (OG: 102 corners, 80 faces = 20 hexagons + 60 kites) against every slice and the
# shadow of the 15 uniform polytopes of the 600-cell / 120-cell family (H4), axis = a 600-cell vertex (the axis with icosahedral symmetry).
# PURPOSE: Question 4 of the tie "heptahedra growth in four dimensions": the parked study 2026-11-11-og-4d asked this (DICTO 11 Nov: "so is
# it possible that the OG is the same form as a 4D polytope") and stopped on faulty float hulls. Here no hull is built:
#  - a slice of a convex polytope by a hyperplane has as corners exactly the polytope's vertices on the hyperplane and the points where
#    it crosses edges, so the corner count of EVERY slice is read from the vertices and edges alone, exactly;
#  - a projected vertex is a corner of the shadow exactly when the projected edges leaving its fibre lie in an open half-space.
# Exact integer arithmetic in Z[phi] (pairs u + w phi).  usage: python og_h4.py out.json
import sys, json, itertools, time
from fractions import Fraction as Fr
from math import lcm
from collections import Counter, defaultdict
from q5 import *
t0 = time.time()
def zmul(a, b): return (a[0] * b[0] + a[1] * b[1], a[0] * b[1] + a[1] * b[0] + a[1] * b[1])
def zsign(u, w):                       # sign of u + w phi = ((2u + w) + w sqrt5) / 2
    A, B = 2 * u + w, w
    if A >= 0 and B >= 0: return 0 if (A == 0 and B == 0) else 1
    if A <= 0 and B <= 0: return -1
    d = A * A - 5 * B * B
    return (1 if d > 0 else -1) if A > 0 else (1 if d < 0 else -1)
def zf(u, w): return u + w * 1.6180339887498949
def q_to_z(q, mult=1):                 # a + b sqrt5 = (a - b) + 2b phi
    u = (q.a - q.b) * mult; w = 2 * q.b * mult; assert u.denominator == 1 and w.denominator == 1
    return (int(u), int(w))
V6 = v600()
half_phi = PHI * Fr(1, 2)
# simple roots n1 -5- n2 -3- n3 -3- n4 among the 120 roots (= the 600-cell's vertices)
n1 = V6[0]
n2 = next(r for r in V6 if dot(r, n1) == -half_phi)
n3 = next(r for r in V6 if dot(r, n2) == Fr(-1, 2) and dot(r, n1) == 0)
n4 = next(r for r in V6 if dot(r, n3) == Fr(-1, 2) and dot(r, n1) == 0 and dot(r, n2) == 0)
simple = [n1, n2, n3, n4]
W = solve([list(n) for n in simple], [[ONE if i == j else ZERO for j in range(4)] for i in range(4)])   # column j = weight omega_j
omega = [tuple(W[r][j] for r in range(4)) for j in range(4)]
for i in range(4):
    for j in range(4): assert dot(omega[i], simple[j]) == (1 if i == j else 0)
SR = [tuple(x for q in n for x in q_to_z(q, 2)) for n in simple]           # 2 n_i in Z[phi]^4, flat 8-tuples
def reflect(X, R):
    tu = tw = 0
    for k in range(0, 8, 2):
        m = zmul((X[k], X[k + 1]), (R[k], R[k + 1])); tu += m[0]; tw += m[1]
    assert tu % 2 == 0 and tw % 2 == 0
    h = (tu // 2, tw // 2); o = []
    for k in range(0, 8, 2):
        m = zmul(h, (R[k], R[k + 1])); o += [X[k] - m[0], X[k + 1] - m[1]]
    return tuple(o)
NAMES = {(4,): '600-cell', (1,): '120-cell', (3,): 'rectified 600-cell', (2,): 'rectified 120-cell', (3, 4): 'truncated 600-cell',
         (1, 2): 'truncated 120-cell', (2, 3): 'bitruncated 120-cell', (2, 4): 'cantellated 600-cell', (1, 3): 'cantellated 120-cell',
         (1, 4): 'runcinated 120-cell', (2, 3, 4): 'cantitruncated 600-cell', (1, 2, 3): 'cantitruncated 120-cell',
         (1, 3, 4): 'runcitruncated 600-cell', (1, 2, 4): 'runcitruncated 120-cell', (1, 2, 3, 4): 'omnitruncated 120-cell'}
KNOWN = {'600-cell': (120, 720), '120-cell': (600, 1200), 'rectified 600-cell': (720, 3600), 'rectified 120-cell': (1200, 3600),
         'truncated 600-cell': (1440, 4320), 'truncated 120-cell': (2400, 4800), 'bitruncated 120-cell': (3600, 7200),
         'cantellated 600-cell': (3600, 10800), 'cantellated 120-cell': (3600, 10800), 'runcinated 120-cell': (2400, 7200),
         'cantitruncated 600-cell': (7200, 14400), 'cantitruncated 120-cell': (7200, 14400), 'runcitruncated 600-cell': (7200, 18000),
         'runcitruncated 120-cell': (7200, 18000), 'omnitruncated 120-cell': (14400, 28800)}       # standard tables (Coxeter; Johnson)
OG = {'corners': 102, 'faces': 80}
def cross(a, b):
    def c(i, j):
        m1 = zmul((a[2 * i], a[2 * i + 1]), (b[2 * j], b[2 * j + 1])); m2 = zmul((a[2 * j], a[2 * j + 1]), (b[2 * i], b[2 * i + 1]))
        return (m1[0] - m2[0], m1[1] - m2[1])
    x, y, z = c(1, 2), c(2, 0), c(0, 1)
    return (x[0], x[1], y[0], y[1], z[0], z[1])
def dot3(a, b):
    u = w = 0
    for k in range(0, 6, 2):
        m = zmul((a[k], a[k + 1]), (b[k], b[k + 1])); u += m[0]; w += m[1]
    return (u, w)
def is_corner(Dv):
    """Dv: non-zero vectors in Z[phi]^3 spanning the space. True iff they lie in an open half-space: the sum W of all supporting
    normals +-(d_i x d_j) (all d on the closed positive side) must be strictly positive on every d."""
    Wn = [0] * 6; found = False
    for i in range(len(Dv)):
        for j in range(i + 1, len(Dv)):
            c = cross(Dv[i], Dv[j])
            if not any(c): continue
            sg = [zsign(*dot3(c, d)) for d in Dv]
            if all(s >= 0 for s in sg): found = True; Wn = [a + b for a, b in zip(Wn, c)]
            if all(s <= 0 for s in sg): found = True; Wn = [a - b for a, b in zip(Wn, c)]
    if not found: return False
    return all(zsign(*dot3(Wn, d)) > 0 for d in Dv)
# control of is_corner: cube corner (true), a point inside a face (false), on an edge (false), interior (false)
E3 = lambda *v: tuple(x for a in v for x in (a, 0))
assert is_corner([E3(1, 0, 0), E3(0, 1, 0), E3(0, 0, 1)])
assert not is_corner([E3(1, 0, 0), E3(-1, 0, 0), E3(0, 1, 0), E3(0, -1, 0), E3(0, 0, 1)])
assert not is_corner([E3(1, 0, 0), E3(-1, 0, 0), E3(0, 1, 0), E3(0, 0, 1)])
assert not is_corner([E3(1, 0, 0), E3(-1, 0, 0), E3(0, 1, 0), E3(0, -1, 0), E3(0, 0, 1), E3(0, 0, -1)])
CHECKS = []
out = {'axis': 'a vertex of the 600-cell (the first coordinate axis)', 'OG': OG, 'polytopes': {}}
hits = []
for S in sorted(NAMES, key=lambda s: KNOWN[NAMES[s]]):
    name = NAMES[S]
    p = qv(0, 0, 0, 0)
    for i in S: p = vadd(p, omega[i - 1])
    Dn = 1
    for q in p: Dn = lcm(Dn, (q.a - q.b).denominator, (2 * q.b).denominator)
    P = tuple(x for q in p for x in q_to_z(q, Dn))
    # vertices: orbit under the four simple reflections; perm[j][i] = image of vertex i under generator j
    idx = {P: 0}; verts = [P]; perm = [[], [], [], []]; k = 0
    while k < len(verts):
        X = verts[k]
        for j in range(4):
            Y = reflect(X, SR[j])
            if Y not in idx: idx[Y] = len(verts); verts.append(Y)
            perm[j].append(idx[Y])
        k += 1
    nv = len(verts)
    # edges: orbit of the edges {p, s_i p}, i ringed
    start = set()
    for i in S: start.add((0, perm[i - 1][0]) if 0 < perm[i - 1][0] else (perm[i - 1][0], 0))
    edges = set(start); todo = list(start)
    while todo:
        a, b = todo.pop()
        for j in range(4):
            c, d = perm[j][a], perm[j][b]; e = (c, d) if c < d else (d, c)
            if e not in edges: edges.add(e); todo.append(e)
    ne = len(edges)
    assert (nv, ne) == KNOWN[name], (name, nv, ne)
    nb = defaultdict(list)
    for a, b in edges: nb[a].append(b); nb[b].append(a)
    deg = Counter(len(v) for v in nb.values()); assert len(deg) == 1
    # one edge length (control): |x - y|^2 the same for all edges
    def d2(a, b):
        u = w = 0
        for k_ in range(0, 8, 2):
            df = (verts[a][k_] - verts[b][k_], verts[a][k_ + 1] - verts[b][k_ + 1]); m = zmul(df, df); u += m[0]; w += m[1]
        return (u, w)
    assert len(set(d2(a, b) for a, b in edges)) == 1
    # ---- slices: heights = first coordinate ------------------------------------------------------------------------------
    hk = sorted(set((X[0], X[1]) for X in verts), key=lambda h: zf(*h))
    for a, b in zip(hk, hk[1:]): assert zsign(b[0] - a[0], b[1] - a[1]) > 0           # exact order
    hi = {h: i for i, h in enumerate(hk)}; m = len(hk)
    at = [0] * m
    for X in verts: at[hi[(X[0], X[1])]] += 1
    cross_open = [0] * (m + 1); between = [0] * (m + 1)                                 # difference arrays
    for a, b in edges:
        i, j = sorted((hi[(verts[a][0], verts[a][1])], hi[(verts[b][0], verts[b][1])]))
        if j > i:
            between[i] += 1; between[j] -= 1                                            # crossed between h_k and h_k+1 for i <= k < j
            if j - i >= 2: cross_open[i + 1] += 1; cross_open[j] -= 1                   # crossed strictly inside at heights i < k < j
    sl = {}
    run = 0; inside = []
    for k_ in range(m):
        run += cross_open[k_]; inside.append(run)
    run = 0; btw = []
    for k_ in range(m - 1):
        run += between[k_]; btw.append(run)
    at_counts = [at[k_] + inside[k_] for k_ in range(1, m - 1)]                         # slices through a vertex layer (ends left out)
    all_counts = sorted(set(at_counts + btw))
    for k_ in range(1, m - 1):
        if at[k_] + inside[k_] == OG['corners']: hits.append((name, 'slice at layer', k_, zf(*hk[k_]) / Dn))
    for k_ in range(m - 1):
        if btw[k_] == OG['corners']: hits.append((name, 'slice between layers', k_, (zf(*hk[k_]) + zf(*hk[k_ + 1])) / 2 / Dn))
    # ---- shadow along the axis -------------------------------------------------------------------------------------------
    fib = defaultdict(list)
    for i, X in enumerate(verts): fib[X[2:]].append(i)
    ncorner = 0; classes = Counter()
    for q, pre in fib.items():
        Dv = set()
        for i in pre:
            for y in nb[i]:
                yq = verts[y][2:]
                if yq != q: Dv.add(tuple(a - b for a, b in zip(yq, q)))
        if is_corner(sorted(Dv)):
            ncorner += 1; classes[dot3(q, q)] += 1
    def orbit_sum(c):                                                                   # c = a sum of icosahedral orbit sizes
        ok = [True] + [False] * c
        for x in range(1, c + 1): ok[x] = any(x >= s and ok[x - s] for s in (12, 20, 30, 60, 120))
        return ok[c]
    orbit_ok = all(orbit_sum(c) for c in classes.values())
    if ncorner == OG['corners']: hits.append((name, 'shadow', None, None))
    out['polytopes'][name] = {'rings': list(S), 'vertices': nv, 'edges': ne, 'edges at a vertex': list(deg)[0], 'vertex layers along the axis': m,
                              'slices tested': (m - 2) + (m - 1), 'corner counts of the slices (distinct values)': all_counts,
                              'closest slice corner counts to 102': sorted(all_counts, key=lambda c: abs(c - 102))[:3],
                              'shadow: projected points': len(fib), 'shadow corners': ncorner,
                              'shadow corners by distance from the axis (sizes)': sorted(classes.values()),
                              'control: sizes are sums of icosahedral orbits 12, 20, 30, 60, 120': orbit_ok}
    assert orbit_ok
    CHECKS.append((nv, ne) == KNOWN[name] and len(deg) == 1 and orbit_ok)
    print(name, nv, ne, 'layers', m, 'slice counts near 102:', sorted(all_counts, key=lambda c: abs(c - 102))[:3], 'shadow corners', ncorner,
          sorted(classes.values()), f'{time.time() - t0:.0f}s', flush=True)
out['slices or shadows with 102 corners'] = [list(h) for h in hits]
out['slices tested in all'] = sum(v['slices tested'] for v in out['polytopes'].values())
ok = (len(CHECKS) == 15 and all(CHECKS) and out['polytopes']['600-cell']['shadow corners'] == 42
      and out['polytopes']['120-cell']['shadow corners'] == 80)
out['seconds'] = round(time.time() - t0, 1); out['FINAL'] = 'ok' if ok else 'FAIL'
json.dump(out, open(sys.argv[1], 'w'), indent=1)
print('102-corner slices or shadows:', hits); print('FINAL ok' if ok else 'FINAL FAIL: a control of og_h4.py did not hold')
