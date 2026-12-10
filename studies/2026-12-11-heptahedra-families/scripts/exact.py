# The heptahedra families survey made EXACT (DICTO 10 Dec 2026, "build the families up properly"; exact before claimed). Every number is
# exact in a number field Q[x]/(m): Q(√2) (x² − 2) for the cube family, the tribonacci field (x³ − x² − x − 1) for the snub cube and its
# dual, and Q(ξ) (x⁶ + 4x⁵ + 4x⁴ − 3x³ − 6x² + 1, the pentagonal hexecontahedron study's field, which contains √5) for every
# icosahedral solid. Floats are used only to find which corners make a face (the hull); every face is then checked planar exactly, and
# every count and equality below is exact. Result compared one by one with the 50-digit survey (data/survey.json). With Claude (Anthropic).
import json, itertools, os, sys
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
class NF:
    """An element of Q[x]/(m), m monic of degree d (m given low to high, without its leading 1); coefficients Fractions."""
    def __init__(s, F, c):
        s.F = F; c = [Fr(a) for a in c] + [Fr(0)] * (F['d'] - len(c)); s.c = tuple(c[:F['d']])
    def of(s, o): return o if isinstance(o, NF) else NF(s.F, [o])
    def __add__(s, o): o = s.of(o); return NF(s.F, [a + b for a, b in zip(s.c, o.c)])
    __radd__ = __add__
    def __neg__(s): return NF(s.F, [-a for a in s.c])
    def __sub__(s, o): return s + (-s.of(o))
    def __rsub__(s, o): return s.of(o) - s
    def __mul__(s, o):
        o = s.of(o); d = s.F['d']; m = s.F['m']; r = [Fr(0)] * (2 * d - 1)
        for i, a in enumerate(s.c):
            if a:
                for j, b in enumerate(o.c):
                    if b: r[i + j] += a * b
        for k in range(2 * d - 2, d - 1, -1):          # x^k = x^(k-d) · x^d, x^d = −Σ m_i x^i
            t = r[k]
            if t:
                r[k] = Fr(0)
                for i, mi in enumerate(m): r[k - d + i] -= t * mi
        return NF(s.F, r[:d])
    __rmul__ = __mul__
    def inv(s):
        d = s.F['d']; cols = []; e = NF(s.F, [1])
        x = NF(s.F, [0, 1]) if d > 1 else None
        b = s
        for k in range(d): cols.append(list(b.c)); b = b * x if x is not None else b
        A = [[cols[j][i] for j in range(d)] + [Fr(1 if i == 0 else 0)] for i in range(d)]      # solve (s · Σ y_j x^j) = 1
        for c in range(d):
            p = next(r for r in range(c, d) if A[r][c] != 0); A[c], A[p] = A[p], A[c]
            iv = 1 / A[c][c]; A[c] = [v * iv for v in A[c]]
            for r in range(d):
                if r != c and A[r][c] != 0: f = A[r][c]; A[r] = [a - f * b_ for a, b_ in zip(A[r], A[c])]
        return NF(s.F, [A[r][d] for r in range(d)])
    def __truediv__(s, o): return s * s.of(o).inv()
    def __rtruediv__(s, o): return s.of(o) * s.inv()
    def __eq__(s, o): o = s.of(o); return s.c == o.c
    def __hash__(s): return hash(s.c)
    def __float__(s): return float(sum(float(a) * s.F['r'] ** i for i, a in enumerate(s.c)))
def field(m, root): return {'m': [Fr(a) for a in m], 'd': len(m), 'r': root}
Q2 = field([-2, 0], 2 ** .5)
QT = field([-1, -1, -1], 1.839286755214161)
XI_ = 0.94315125924
QX = field([1, 0, -6, -3, 4, 4], XI_)
def X(F): return NF(F, [0, 1])
def C(F, a): return NF(F, [a])
s2 = X(Q2); t = X(QT); xi = X(QX)
S5 = 2 * xi * xi * xi + 4 * xi * xi - 3; PHI = (1 + S5) / 2
assert S5 * S5 == 5 and xi * xi * xi + 2 * xi * xi == PHI * PHI and t * t * t == t * t + t + 1 and s2 * s2 == 2
def perms(v, even_only):
    out = []
    for p in itertools.permutations(range(3)):
        inv = sum(1 for i in range(3) for j in range(i + 1, 3) if p[i] > p[j])
        if not (even_only and inv % 2): out.append(tuple(v[i] for i in p))
    return out
def orbit(seeds, even_only):
    pts = []
    for v in seeds:
        for q in perms(v, even_only):
            for s in itertools.product((1, -1), repeat=3):
                w = tuple(s[i] * q[i] for i in range(3))
                if w not in pts: pts.append(w)
    return pts
def snub_cube():
    pts = []; one = C(QT, 1); v = (one, 1 / t, t)
    for p in itertools.permutations(range(3)):
        inv = sum(1 for i in range(3) for j in range(i + 1, 3) if p[i] > p[j]) % 2
        for s in itertools.product((1, -1), repeat=3):
            plus = sum(1 for x in s if x > 0)
            if (inv == 0 and plus % 2 == 0) or (inv == 1 and plus % 2 == 1): pts.append(tuple(s[i] * v[p[i]] for i in range(3)))
    return pts
def snub_dodecahedron():
    sys.path.insert(0, os.path.expanduser('~/k-research/studies/2026-12-06-pentagonal-hexecontahedron-heptahedra/scripts'))
    import pdh_common
    return [tuple(NF(QX, list(c.c)) for c in v) for v in pdh_common.snub_dodecahedron()]
o2 = lambda a: C(Q2, a); ox = lambda a: C(QX, a)
ARCH = {
  'truncated tetrahedron': lambda: [w for w in orbit([(o2(3), o2(1), o2(1))], False) if sum(1 for x in w if float(x) < 0) % 2 == 0],
  'cuboctahedron': lambda: orbit([(o2(1), o2(1), o2(0))], False),
  'truncated cube': lambda: orbit([(s2 - 1, o2(1), o2(1))], False),
  'truncated octahedron': lambda: orbit([(o2(0), o2(1), o2(2))], False),
  'rhombicuboctahedron': lambda: orbit([(o2(1), o2(1), 1 + s2)], False),
  'truncated cuboctahedron': lambda: orbit([(o2(1), 1 + s2, 1 + 2 * s2)], False),
  'snub cube': snub_cube,
  'icosidodecahedron': lambda: orbit([(ox(0), ox(0), PHI), (ox(Fr(1, 2)), PHI / 2, PHI * PHI / 2)], True),
  'truncated dodecahedron': lambda: orbit([(ox(0), 1 / PHI, 2 + PHI), (1 / PHI, PHI, 2 * PHI), (PHI, ox(2), PHI + 1)], True),
  'truncated icosahedron': lambda: orbit([(ox(0), ox(1), 3 * PHI), (ox(1), 2 + PHI, 2 * PHI), (PHI, ox(2), 2 * PHI + 1)], True),
  'rhombicosidodecahedron': lambda: orbit([(ox(1), ox(1), PHI * PHI * PHI), (PHI * PHI, PHI, 2 * PHI), (2 + PHI, ox(0), PHI * PHI)], True),
  'truncated icosidodecahedron': lambda: orbit([(1 / PHI, 1 / PHI, 3 + PHI), (2 / PHI, PHI, 1 + 2 * PHI), (1 / PHI, PHI * PHI, -1 + 3 * PHI),
                                                (2 * PHI - 1, ox(2), 2 + PHI), (PHI, ox(3), 2 * PHI)], True),
  'snub dodecahedron': snub_dodecahedron,
}
DUAL = {'truncated tetrahedron': 'triakis tetrahedron', 'cuboctahedron': 'rhombic dodecahedron', 'truncated cube': 'triakis octahedron',
        'truncated octahedron': 'tetrakis hexahedron', 'rhombicuboctahedron': 'deltoidal icositetrahedron', 'truncated cuboctahedron': 'disdyakis dodecahedron',
        'snub cube': 'pentagonal icositetrahedron', 'icosidodecahedron': 'rhombic triacontahedron', 'truncated dodecahedron': 'triakis icosahedron',
        'truncated icosahedron': 'pentakis dodecahedron', 'rhombicosidodecahedron': 'deltoidal hexecontahedron',
        'truncated icosidodecahedron': 'disdyakis triacontahedron', 'snub dodecahedron': 'pentagonal hexecontahedron'}
def sub(a, b): return tuple(a[i] - b[i] for i in range(3))
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def d2(a, b): d = sub(a, b); return dot(d, d)
def faces(P):
    A = np.array([[float(x) for x in p] for p in P]); h = ConvexHull(A); seen, out = set(), []
    for eq in h.equations:
        ids = tuple(i for i in range(len(P)) if abs(np.dot(eq[:3], A[i]) + eq[3]) < 1e-7)
        if ids in seen: continue
        seen.add(ids); c = A[list(ids)].mean(0); n = eq[:3]; u = A[ids[0]] - c; u /= np.linalg.norm(u); v = np.cross(n, u)
        out.append(sorted(ids, key=lambda i: np.arctan2(np.dot(A[i] - c, v), np.dot(A[i] - c, u))))
    return out
OK = []
def check(name, cond): OK.append(bool(cond)); print(('ok   ' if cond else 'FAIL ') + name, flush=True)
def foot(P, f):
    a = P[f[0]]; n = cross(sub(P[f[1]], a), sub(P[f[2]], a)); k = dot(n, a) / dot(n, n); return tuple(k * x for x in n)
PAIRS = [(i, j) for i in range(4) for j in range(i + 1, 4)]
P3 = list(itertools.permutations(range(3)))
sgn = lambda s: (-1) ** sum(1 for i in range(3) for j in range(i + 1, 3) if s[i] > s[j])
def key6(Q): return tuple(d2(Q[i], Q[j]) for i, j in PAIRS)
def permuted(key, s):
    lab = [0] + [1 + x for x in s]; D = dict(zip(PAIRS, key)); return tuple(D[tuple(sorted((lab[i], lab[j])))] for i, j in PAIRS)
def survey(name, P, archimedean):
    Fs = faces(P); zero = P[0][0] * 0; O = (zero, zero, zero)
    planar = all(dot(cross(sub(P[f[1]], P[f[0]]), sub(P[f[2]], P[f[0]])), sub(P[q], P[f[0]])) == 0 for f in Fs for q in f[3:])
    E = {frozenset((f[k], f[(k + 1) % len(f)])) for f in Fs for k in range(len(f))}
    euler = len(P) - len(E) + len(Fs) == 2
    convex = all(float(dot(cross(sub(P[f[1]], P[f[0]]), sub(P[f[2]], P[f[0]])), sub(P[q], P[f[0]]))) <= 1e-9 for f in Fs for q in range(len(P)))
    msg = f'{name}: {len(P)} corners, {len(E)} edges, {len(Fs)} faces; every face planar (exact); Euler'
    if archimedean:
        r = [d2(p, O) for p in P]; L = {d2(P[a], P[b]) for a, b in map(tuple, E)}
        check(msg + '; corners on one sphere, one edge length (exact)', planar and euler and all(x == r[0] for x in r) and len(L) == 1)
    else:
        check(msg, planar and euler)
    shapes = []
    for fi, f in enumerate(Fs):
        F = foot(P, f)
        for k in range(len(f)):
            a, b = P[f[k]], P[f[(k + 1) % len(f)]]; key = key6((O, F, a, b)); det = dot(F, cross(a, b))
            assert not det == 0
            o = 1 if float(det) > 0 else -1
            for S in shapes:
                s = next((s for s in P3 if permuted(key, s) == S['key']), None)
                if s is not None: S['m'].append(o * sgn(s)); break
            else: shapes.append({'key': key, 'm': [o], 'ends_equal': d2(a, O) == d2(b, O)})
    out = []
    for S in shapes:
        achiral = any(sgn(s) < 0 and permuted(S['key'], s) == S['key'] for s in P3)
        out.append({'count': len(S['m']), 'achiral': achiral, 'hands': {'+': S['m'].count(1), '-': S['m'].count(-1)}, 'ends_equal': S['ends_equal']})
    return Fs, out
def polar(P, Fs):
    zero = P[0][0] * 0; r2 = d2(P[0], (zero, zero, zero)); out = []
    for f in Fs:
        F = foot(P, f); k = r2 / dot(F, F); out.append(tuple(k * x for x in F))
    return out
old = {x['solid']: x for x in json.load(open('data/survey.json'))}
res = []
for name, gen in ARCH.items():
    P = gen(); Fs, A = survey(name, P, True)
    Q = polar(P, Fs); _, Cc = survey(DUAL[name], Q, False)
    for nm, sh in ((name, A), (DUAL[name], Cc)):
        o = old[nm]['shapes']
        same = sorted((s['count'], s['achiral'], s['hands']['+'], s['hands']['-']) for s in sh) == sorted((s['count'], s['achiral'], s['hands']['+'], s['hands']['-']) for s in o)
        rule = all(s['achiral'] == s['ends_equal'] for s in sh)
        check(f'  {nm}: {sum(s["count"] for s in sh)} pieces, {len(sh)} shape(s) — equals the 50-digit survey; achiral exactly where the edge ends are at one distance from O', same and rule)
        res.append({'solid': nm, 'shapes': sh})
json.dump(res, open('data/exact.json', 'w'), indent=1)
print('FINAL ok' if all(OK) else 'FINAL FAIL', flush=True)
