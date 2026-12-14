"""Truncated tetrahedra with a corner on a corner of a truncated octahedron (equal edges): every placement, exact.
DICTO 14 Dec 2026: "If you stack truncated tetrahedra around truncated Octahedra can they share any kind of tip combination?" -> "1"
(corners meeting: a TT corner on a TO corner). Doubled coordinates, edge 2*sqrt2. TO: corners perms(0,+-2,+-4). TT: corners
v_i + (v_j - v_i)/3 of the tetrahedron 3*(+-1,+-1,+-1) (even minus signs), and its negative; translated so a corner lands on a TO
corner. Contact = intersection of the closed solids, computed exactly: vertices from all triples of face planes (integer Cramer),
kept if inside both; its affine rank: 3 overlap, 2 face, 1 edge, 0 point, empty none. Control: the TT at the TO's centre must be rank 3.
With Claude (Anthropic)."""
import itertools
from fractions import Fraction as F
def perms(v): return {p for p in itertools.permutations(v)}
def signed(vs): return {tuple(s * x for s, x in zip(sg, v)) for v in vs for sg in itertools.product((1, -1), repeat=3)}
TOc = sorted(signed(perms((0, 2, 4))))
TOh = [(n, 6) for n in signed({(1, 1, 1)})] + [(n, 4) for n in signed(perms((1, 0, 0)))]          # n.x <= d  (hexagons, squares)
base = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]
TTc0 = sorted({tuple(a + (b - a) // 3 for a, b in zip(p, q)) for p in base for q in base if p != q})
assert len(TOc) == 24 and len(TTc0) == 12
def hfaces(pts):
    """exact H-representation of the hull of pts (integer normals), by brute force over triples."""
    out = set()
    for a, b, c in itertools.combinations(pts, 3):
        u = [b[i] - a[i] for i in range(3)]; v = [c[i] - a[i] for i in range(3)]
        n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        if n == (0, 0, 0): continue
        d = sum(n[i]*a[i] for i in range(3)); s = [sum(n[i]*p[i] for i in range(3)) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d
        else: continue
        from math import gcd
        g = gcd(gcd(abs(n[0]), abs(n[1])), gcd(abs(n[2]), abs(d))); out.add((tuple(x // g for x in n), d // g))
    return sorted(out)
assert sorted(hfaces(TOc)) == sorted(TOh)
def inter(H):
    V = set()
    for (n1, d1), (n2, d2), (n3, d3) in itertools.combinations(H, 3):
        M = [n1, n2, n3]; det = (M[0][0]*(M[1][1]*M[2][2]-M[1][2]*M[2][1]) - M[0][1]*(M[1][0]*M[2][2]-M[1][2]*M[2][0]) + M[0][2]*(M[1][0]*M[2][1]-M[1][1]*M[2][0]))
        if det == 0: continue
        def rep(col, rhs): m = [list(r) for r in M]; [m[i].__setitem__(col, rhs[i]) for i in range(3)]; return m
        def dt(m): return m[0][0]*(m[1][1]*m[2][2]-m[1][2]*m[2][1]) - m[0][1]*(m[1][0]*m[2][2]-m[1][2]*m[2][0]) + m[0][2]*(m[1][0]*m[2][1]-m[1][1]*m[2][0])
        x = tuple(F(dt(rep(k, (d1, d2, d3))), det) for k in range(3))
        if all(sum(n[i]*x[i] for i in range(3)) <= d for n, d in H): V.add(x)
    return V
def rank(V):
    V = list(V)
    if not V: return -1
    D = [[v[i] - V[0][i] for i in range(3)] for v in V[1:]]
    r = 0; rows = [r_ for r_ in D if any(r_)]
    # exact rank by elimination
    M = [list(r_) for r_ in rows]; rk = 0
    for c in range(3):
        piv = next((i for i in range(rk, len(M)) if M[i][c] != 0), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]
        for i in range(len(M)):
            if i != rk and M[i][c] != 0: f = M[i][c] / M[rk][c]; M[i] = [M[i][j] - f*M[rk][j] for j in range(3)]
        rk += 1
    return rk
def tt(o, t): return [tuple(o*p[i] + t[i] for i in range(3)) for p in TTc0]
HTT = {o: hfaces(tt(o, (0, 0, 0))) for o in (1, -1)}
def Htt(o, t): return [(n, d + sum(n[i]*t[i] for i in range(3))) for n, d in HTT[o]]
ok = rank(inter(TOh + Htt(1, (0, 0, 0)))) == 3                                   # control
print('control (TT at centre overlaps):', ok)
place = {}
for o in (1, -1):
    for c in TOc:
        for p in TTc0:
            t = tuple(c[i] - o*p[i] for i in range(3)); place[(o, t)] = None
KIND = {-1: 'none', 0: 'corner', 1: 'edge', 2: 'face', 3: 'overlap'}
res = {}
for (o, t) in place:
    V = inter(TOh + Htt(o, t)); k = rank(V); res[(o, t)] = (k, V)
from collections import Counter
print('placements with a TT corner on a TO corner:', len(place), dict(Counter(KIND[k] for k, _ in res.values())))
cor = [(o, t) for (o, t), (k, V) in res.items() if k == 0]
for (o, t) in cor[:1]: print('example corner-only TT: orientation', o, 'shift', t, 'meets at', [tuple(map(str, v)) for v in res[(o, t)][1]])
# per TO corner: the corner-only TTs there, and which sets of them fit together (pairwise interiors disjoint)
c0 = TOc[0]; here = [(o, t) for (o, t) in cor if list(res[(o, t)][1])[0] == tuple(map(F, c0))]
print('TO corner', c0, ': corner-only TTs there:', len(here))
pair = {}
for a, b in itertools.combinations(range(len(here)), 2):
    (o1, t1), (o2, t2) = here[a], here[b]; pair[(a, b)] = rank(inter(Htt(o1, t1) + Htt(o2, t2)))
best = []
for r in range(len(here), 0, -1):
    for S in itertools.combinations(range(len(here)), r):
        if all(pair[(a, b)] < 3 for a, b in itertools.combinations(S, 2)): best.append(S)
    if best: break
print('most TTs sharing that corner with the TO, none overlapping:', len(best[0]) if best else 0, 'ways:', len(best))
for S in best[:3]: print('  set', [here[i] for i in S], 'TT-TT contacts', [KIND[pair[(a, b)]] for a, b in itertools.combinations(S, 2)])
print('TT-TT contact kinds at that corner over all pairs:', dict(Counter(KIND[k] for k in pair.values())))
print('FINAL', 'ok' if ok and cor else 'FAIL')
