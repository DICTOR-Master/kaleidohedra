# growth4d.py (29 Dec 2026): DICTO's shell growth in four dimensions round the six regular 4-polytopes. Exact.
# PURPOSE: Questions 1 and 3 of the tie "heptahedra growth in four dimensions": build the growth (cones from the centre over the
# cells, each cone filled by the 4-simplex cut at its four outer corners by a half, moved by half steps, windows filled by the turned
# piece), check that it fills, and count pieces and distinct corners per whole shell.
# Whole shell d in the cone (O; X1..X4), steps a_i = X_i / 2 (O = 0):  pieces H + sum n_i a_i, n1+n2+n3+n4 = d  (H = {sum s_i a_i :
# 0 <= s_i <= 1, sum s <= 2}), plus the turned pieces H' + sum m_i a_i, m1+..+m4 = d - 1 (H' = {.. sum s >= 2}); the rule of #126
# Theorem 7 with one more step.
# usage: python growth4d.py <polytope> <dmax> out.json      polytope: 5-cell 16-cell 600-cell tesseract 24-cell 120-cell
import sys, json, itertools, random, time
from fractions import Fraction as Fr
from math import lcm, floor
from q5 import *

name, dmax, outp = sys.argv[1], int(sys.argv[2]), sys.argv[3]
t0 = time.time()
def cen(ps):
    t = ps[0]
    for p in ps[1:]: t = vadd(t, p)
    return vscale(Fr(1, len(ps)), t)
def build(name):
    """Returns vertices, cones (4 outer corners each), edge^2, known volume / edge^4 (Coxeter, Regular Polytopes, Table I)."""
    if name in ('5-cell', '16-cell', '600-cell'):
        V, cells = polytope(name)
        cones = [tuple(V[i] for i in c) for c in cells]
        e2 = dot(vsub(V[cells[0][0]], V[cells[0][1]]), vsub(V[cells[0][0]], V[cells[0][1]]))
        vol = {'5-cell': R5 * Fr(1, 96), '16-cell': Q5(Fr(1, 6)), '600-cell': (2 + R5) * Fr(25, 4)}[name]
        return V, cones, e2, vol
    if name == 'tesseract':
        V = [qv(*s) for s in itertools.product([1, -1], repeat=4)]; cones = []
        for i in range(4):
            for si in (1, -1):
                for j in range(4):
                    if j == i: continue
                    for sj in (1, -1):
                        k, l = [m for m in range(4) if m not in (i, j)]
                        for (fix, free) in ((k, l), (l, k)):
                            for sf in (1, -1):
                                C = [0] * 4; C[i] = si; F = list(C); F[j] = sj
                                e1 = list(F); e1[fix] = sf; e2_ = list(e1); e1[free] = 1; e2_[free] = -1
                                cones.append((qv(*C), qv(*F), qv(*e1), qv(*e2_)))
        return V, cones, Q5(4), Q5(1)
    if name == '24-cell':
        V = []
        for i, j in itertools.combinations(range(4), 2):
            for si in (1, -1):
                for sj in (1, -1):
                    e = [0] * 4; e[i] = si; e[j] = sj; V.append(qv(*e))
        centres = v16() + [qv(*s) for s in itertools.product([Fr(1, 2), Fr(-1, 2)], repeat=4)]
        cones = []
        for c in centres:
            cell = [p for p in V if dot(p, c) == 1]; assert len(cell) == 6
            for tri in itertools.combinations(cell, 3):
                if all(dot(p, q) == 1 for p, q in itertools.combinations(tri, 2)): cones.append((c,) + tri)
        return V, cones, Q5(2), Q5(2)
    if name == '120-cell':
        V6 = v600(); adj, cells = cells600(V6)
        w = {c: vadd(vadd(V6[c[0]], V6[c[1]]), vadd(V6[c[2]], V6[c[3]])) for c in cells}
        at = [[] for _ in V6]
        for c in cells:
            for i in c: at[i].append(c)
        cones = []
        for v in range(120):
            C = cen([w[c] for c in at[v]])
            for a in adj[v]:
                ring = [c for c in at[v] if a in c]; assert len(ring) == 5
                F = cen([w[c] for c in ring])
                for c1, c2 in itertools.combinations(ring, 2):
                    if len(set(c1) & set(c2)) == 3: cones.append((C, F, w[c1], w[c2]))
        V = list(w.values())
        c1, c2 = next((x, y) for x in cells for y in cells if len(set(x) & set(y)) == 3)
        e2 = dot(vsub(w[c1], w[c2]), vsub(w[c1], w[c2]))
        return V, cones, e2, (105 + 47 * R5) * Fr(15, 4)
    raise ValueError(name)
V, cones, e2, volc = build(name)
N = len(cones)
out = {'polytope': name, 'cones (pieces of the body)': N, 'vertices': len(V)}
assert N == {'5-cell': 5, '16-cell': 16, '600-cell': 600, 'tesseract': 192, '24-cell': 192, '120-cell': 7200}[name]
# control: the cone simplices have the polytope's known volume in all
vol = ZERO
for c in cones:
    d = det([list(x) for x in c]); assert d.sign() != 0
    vol = vol + (d if d.sign() > 0 else -d) * Fr(1, 24)
assert vol == volc * e2 * e2, (vol, volc * e2 * e2)
out['volume control'] = f'sum of the {N} cone simplices = {vol!r} = known volume of the polytope (Coxeter)'
out['body'] = f'{N} pieces, 3/4 of the polytope: volume {vol * Fr(3, 4)!r}'

# ---- integer coordinates: Q(sqrt5) -> Z[phi] pairs times a common denominator ---------------------------------------------
K = 1
for c in cones:
    for x in c:
        for q in x: K = lcm(K, q.a.denominator, q.b.denominator)
def ti(x):   # a + b sqrt5 = (a - b) + 2b phi
    o = []
    for q in x:
        u = (q.a - q.b) * K; w = 2 * q.b * K; assert u.denominator == 1 and w.denominator == 1
        o += [int(u), int(w)]
    return tuple(o)
IC = [tuple(ti(x) for x in c) for c in cones]

# ---- lattice corner sets of a whole shell, in cone coordinates s ----------------------------------------------------------
U = list(itertools.product([0, 1], repeat=4))
Ulo = [u for u in U if sum(u) <= 2]; Uhi = [u for u in U if sum(u) >= 2]
assert len(Ulo) == 11 and len(Uhi) == 11
def comps(total):
    return [(a, b, c, total - a - b - c) for a in range(total + 1) for b in range(total + 1 - a) for c in range(total + 1 - a - b)]
def shell_pieces(d):
    return [('build', n) for n in comps(d)] + ([('turned', m) for m in comps(d - 1)] if d >= 1 else [])
def piece_corners(kind, n):
    return [tuple(n[i] + u[i] for i in range(4)) for u in (Ulo if kind == 'build' else Uhi)]
def shell_s(d):
    S = set()
    for kind, n in shell_pieces(d): S.update(piece_corners(kind, n))
    return S
def to_points(S):
    P = set()
    for c in IC:
        X1, X2, X3, X4 = c
        for s in S:
            P.add(tuple(s[0] * X1[k] + s[1] * X2[k] + s[2] * X3[k] + s[3] * X4[k] for k in range(8)))
    return P
rows = []; cum = set(); cumS = set()
for d in range(dmax + 1):
    np_ = len(shell_pieces(d)); assert np_ == (d + 1) * (d + 2) * (2 * d + 3) // 6
    S = shell_s(d); P = to_points(S); cum |= P
    rows.append({'d': d, 'pieces per cone': np_, 'pieces': N * np_, 'build pieces': N * (d + 1) * (d + 2) * (d + 3) // 6,
                 'turned pieces': N * d * (d + 1) * (d + 2) // 6, 'corners of whole shell d': len(P), 'corners of the filled build to depth d': len(cum),
                 'lattice corners per cone': len(S)})
    print(rows[-1], f'{time.time() - t0:.0f}s', flush=True)
out['shells'] = rows
out['sequences'] = {'pieces': [r['pieces'] for r in rows], 'pieces in all': list(itertools.accumulate(r['pieces'] for r in rows)),
                    'corners of whole shell': [r['corners of whole shell d'] for r in rows],
                    'corners of the filled build': [r['corners of the filled build to depth d'] for r in rows]}
# skin: the octahedral outer facets of shell d (sum s = d + 2) are all octahedra of the tetrahedral-octahedral division of the
# scaled cells; corners on the hypersurface sum s = L (the polytope scaled by L/2, cells divided into L parts)
skin = []
for L in range(1, dmax + 3):
    S = set(s for s in itertools.product(range(L + 1), repeat=4) if sum(s) == L)
    skin.append(len(to_points(S)))
out['corners on the polytope scaled by L/2, cone lattice (L = 1, 2, ...)'] = skin

# ---- polynomial fits (exact Lagrange through the first 4 or 5 values, checked on the rest) --------------------------------
def fit(vals, x0, deg):
    xs = list(range(x0, x0 + deg + 1)); ys = vals[:deg + 1]
    def P(x):
        t = Fr(0)
        for i, xi in enumerate(xs):
            term = Fr(ys[i])
            for j, xj in enumerate(xs):
                if j != i: term *= Fr(x - xj, xi - xj)
            t += term
        return t
    ok = all(P(x0 + k) == vals[k] for k in range(len(vals)))
    # coefficients by solving Vandermonde
    M = [[Q5(Fr(x) ** p) for p in range(deg + 1)] for x in xs]; B = [[Q5(y)] for y in ys]
    co = [str(r[0].a) for r in solve(M, B)]
    return {'degree': deg, 'coefficients (constant first)': co, 'holds on all computed terms': ok, 'terms beyond the fit': len(vals) - deg - 1}
fits = {}
for key, x0, deg in (('corners of whole shell', 0, 3), ('corners of the filled build', 0, 4)):
    vals = out['sequences'][key]
    for skip in (0, 1, 2):
        if len(vals) - skip >= deg + 2:
            f = fit(vals[skip:], x0 + skip, deg); f['from d'] = skip; fits.setdefault(key, []).append(f)
if len(skin) >= 5: fits['skin corners (L from 1)'] = [fit(skin, 1, 3)]
out['fits'] = fits

# ---- filling check by exact sample points ---------------------------------------------------------------------------------
# a point of the polytope scaled by (D+1)/2 must lie in exactly one piece of the filled build of depth D (D = 2)
import numpy as np
D = 2
Minv_f = np.array([np.linalg.inv(np.array([[float(q) for q in x] for x in c]).T) for c in cones])   # s = Minv @ (2x)
rng = random.Random(20261229)
def rand_point():
    k = rng.randint(3, 6); idx = [rng.randrange(len(V)) for _ in range(k)]
    wts = [Fr(rng.randint(1, 97)) for _ in range(k)]; tot = sum(wts) * rng.choice([Fr(1), Fr(3, 2), Fr(5, 2), Fr(7), Fr(9, 8)])
    x = qv(0, 0, 0, 0)
    for i, wt in zip(idx, wts): x = vadd(x, vscale(wt / tot, V[i]))
    return vscale(Fr(D + 1, 2), x)
exact_inv = {}
def s_exact(ci, x):
    if ci not in exact_inv:
        c = cones[ci]; exact_inv[ci] = inverse([[c[r][k] for r in range(4)] for k in range(4)])
    Mi = exact_inv[ci]
    return [2 * dot(Mi[r], x) for r in range(4)]
def qfloor(q):
    f = floor(float(q))
    for g in (f, f - 1, f + 1):
        if Q5(g) <= q and q < Q5(g + 1): return g
    raise ArithmeticError
def locate(x):
    """pieces of the 4D cube tiling of the cones that contain x in their interior: list of (cone, kind, n, sum of fractional parts)."""
    xf = np.array([float(q) for q in x]); sf = Minv_f @ (2 * xf)
    hits = []
    for ci in np.nonzero(sf.min(axis=1) > -1e-9)[0]:
        s = s_exact(int(ci), x)
        if any(q.sign() < 0 for q in s): continue
        if any(q.sign() == 0 for q in s): return None                 # on a cone wall: not a generic point
        n = [qfloor(q) for q in s]; f = [q - m for q, m in zip(s, n)]
        if any(q.sign() == 0 for q in f): return None
        fs = f[0] + f[1] + f[2] + f[3]
        if fs == 2: return None
        hits.append((int(ci), 'build' if fs < 2 else 'turned', tuple(n), fs))
    return hits
def in_build(kind, n, depth, windows=True):
    return sum(n) <= depth if kind == 'build' else (windows and sum(n) <= depth - 1)
npts = 60 if N <= 600 else 25
tested = 0; once = 0; unfilled_miss = 0; third_miss = 0; cones_once = 0
while tested < npts:
    x = rand_point(); h = locate(x)
    if h is None: continue
    tested += 1
    cones_once += (len(h) == 1)
    once += (len(h) == 1 and in_build(h[0][1], h[0][2], D))
    unfilled_miss += (not in_build(h[0][1], h[0][2], D, windows=False))                 # control: windows left empty
    fs = h[0][3]
    third_miss += (Q5(Fr(3, 2)) < fs and fs < Q5(Fr(5, 2)))                               # control: pieces cut by a third (sum <= 3/2, >= 5/2)
out['filling check'] = {'depth': D, 'sample points in the polytope scaled by (D+1)/2': tested, 'in exactly one cone': cones_once,
                        'in exactly one piece of the filled build': once,
                        'control, windows left empty: points in no piece': unfilled_miss,
                        'control, corners cut by a third instead of a half: points in no piece': third_miss}
# deterministic controls in cone 0: the centre of a turned piece of the filled build, and a point with fractional sum 39/20
def pt(ci, s):
    x = qv(0, 0, 0, 0)
    for i in range(4): x = vadd(x, vscale(Fr(s[i]) / 2, cones[ci][i]))
    return x
h1 = locate(pt(0, (D - 1 + Fr(3, 4), Fr(3, 4), Fr(3, 4), Fr(3, 4))))
assert len(h1) == 1 and h1[0][1] == 'turned' and in_build(h1[0][1], h1[0][2], D) and not in_build(h1[0][1], h1[0][2], D, windows=False)
h2 = locate(pt(0, (Fr(1, 2), Fr(1, 2), Fr(1, 2), Fr(9, 20))))
assert len(h2) == 1 and h2[0][1] == 'build' and Q5(Fr(3, 2)) < h2[0][3] and h2[0][3] < Q5(Fr(5, 2))
out['filling check']['fixed controls'] = ('centre of a turned piece: in one piece of the filled build, in none when the windows are left '
                                          'empty; a point with fractional sum 39/20: in one piece, in none when the corners are cut by a third')
assert cones_once == tested and once == tested
ok = (vol == volc * e2 * e2 and cones_once == tested and once == tested and len(h1) == 1 and len(h2) == 1
      and all(r['pieces'] == N * (r['d'] + 1) * (r['d'] + 2) * (2 * r['d'] + 3) // 6 for r in rows))
out['seconds'] = round(time.time() - t0, 1); out['FINAL'] = 'ok' if ok else 'FAIL'
json.dump(out, open(outp, 'w'), indent=1)
print(json.dumps({k: v for k, v in out.items() if k != 'shells'}, indent=1))
print('FINAL ok' if ok else 'FINAL FAIL: volume, cone or filling check did not hold')
