"""Checks of every lemma of PROOFS.md against the geometry, exactly, for n = 1..NMAX (29 Dec 2026).
PURPOSE: PROOFS.md proves the counts by describing the corner and copper-site sets as explicit sets of whole-number points and of
lattice edges. This script builds the bodies from the brief's coordinates (the D solid, its turned copy U, the three position rules)
and compares, as SETS and not only as counts, with the sets the proofs describe. It also checks the map to #126's cone (Section 7)
and the fixed-point counts of Section 6. Integers only. Usage: python3 proof_checks.py [NMAX]. With Claude (Anthropic)."""
import sys
from itertools import combinations, permutations, product

B = [(-3, -3, -3), (3, 3, -3), (3, -3, 3), (-3, 3, 3)]
F3 = [(1, 1, 0), (1, 0, 1), (0, 1, 1)]                      # f1, f2, f3
E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
ONE = (1, 1, 1)
def add(a, b, s=1): return tuple(x + s * y for x, y in zip(a, b))
def neg(a): return tuple(-x for x in a)
def Fmul(c): return tuple(sum(c[i] * F3[i][k] for i in range(3)) for k in range(3))
def Finv(w):
    a, b, c = w[0] + w[1] - w[2], w[0] - w[1] + w[2], -w[0] + w[1] + w[2]
    assert a % 2 == b % 2 == c % 2 == 0, w
    return (a // 2, b // 2, c // 2)

# ---------- the brief's geometry (cartesian, as given) ----------
def solid(o, s):
    """corners (10) and long-edge points (3) of D (s = 1) at o, or of U (s = -1) at o + (2,2,2)"""
    if s == -1: o = add(o, (2, 2, 2))
    c = [tuple(s * x for x in v) for v in B]
    p = lambda i, j: tuple(o[a] + (2 * c[i][a] + c[j][a]) // 3 for a in range(3))
    tip = add(o, c[0])
    hexa = [p(i, j) for i in (1, 2, 3) for j in (1, 2, 3) if j != i]
    cuts = [p(i, 0) for i in (1, 2, 3)]
    return tip, cuts, hexa, [p(0, i) for i in (1, 2, 3)]
def tri(n):
    U = [(i, j, k - i - j) for k in range(n) for i in range(k + 1) for j in range(k + 1 - i)]
    D = [p for p in U if sum(p) <= n - 2]
    o = lambda p: (-4 * p[0] - 4 * p[1], -4 * p[0] - 4 * p[2], -4 * p[1] - 4 * p[2])
    return [o(p) for p in U], [o(p) for p in D]
def sq(n):
    W = [(-4 * k + 4 * i + 4 * j, 4 * i - 4 * j, -4 * k) for k in range(n) for i in range(k + 1) for j in range(k + 1)]
    return W, W
def octa(n):
    m = n - 1; sh = 4 * (m % 2); r = range(-m, m + 1)
    W = [(4 * a + sh, 4 * b, 4 * c) for a in r for b in r for c in r if abs(a) + abs(b) + abs(c) <= m and (a + b + c - m) % 2 == 0]
    return W, W

# ---------- Section 1: the q frame ----------
def q_of(P):
    assert all(x % 2 == 1 for x in P), P                    # every corner and site has odd coordinates
    return tuple((x - 1) // 2 for x in P)
def is_even_point(q): return all(x % 2 == 0 for x in q)
def edge_of(q):
    """the lattice edge {u, v} (u, v in D3, v - u a permutation of (1,-1,0)) whose midpoint is q/2... i.e. u + v = q"""
    odd = [i for i in range(3) if q[i] % 2]
    assert len(odd) == 2 and sum(q) % 4 == 0, q
    h = [0, 0, 0]; h[odd[0]] = 1; h[odd[1]] = -1
    u = tuple((q[i] - h[i]) // 2 for i in range(3)); v = tuple((q[i] + h[i]) // 2 for i in range(3))
    assert sum(u) % 2 == 0 and sum(v) % 2 == 0
    return frozenset((u, v))
HDIR = [h for h in permutations((1, -1, 0))]
def lemma1_single():
    """Lemma 1: one solid at w = o/4, in the q frame"""
    for w in [(0, 0, 0), (1, 1, 0), (-2, 1, 3), (5, -3, 2)]:
        o = tuple(4 * x for x in w)
        for s in (1, -1):
            tip, cuts, hexa, longp = solid(o, s)
            Epts = {q_of(tip)} | {q_of(P) for P in cuts}
            assert all(is_even_point(q) for q in Epts)
            xs = {tuple(x // 2 for x in q) for q in Epts}
            want = {add(w, ONE, -s)} | {add(w, e, -s) for e in E3}          # D: w - (1,1,1), w - e_i; U: w + (1,1,1), w + e_i
            assert xs == want and all(sum(x) % 2 == 1 for x in xs)
            H = {edge_of(q_of(P)) for P in hexa}
            assert H == {frozenset((w, add(w, h))) for h in HDIR} and len(H) == 6
            L = {edge_of(q_of(P)) for P in longp}
            t = [add(w, f, -s) for f in F3]                                    # D: w - f_i; U: w + f_i
            assert L == {frozenset(pr) for pr in combinations(t, 2)} and len(L) == 3
    return True

def body_sets(WU, WD):
    """E = set of x (odd-sum points), H = set of hexagon edges, L = set of long-edge edges, from the brief's geometry"""
    E, H, L = set(), set(), set(); allc = set(); alls = set()
    for W, s in ((WU, -1), (WD, 1)):
        for o in W:
            tip, cuts, hexa, longp = solid(o, s)
            for P in [tip] + cuts: E.add(tuple(x // 2 for x in q_of(P)))
            for P in hexa: H.add(edge_of(q_of(P)))
            for P in longp: L.add(edge_of(q_of(P)))
            allc.update([tip] + cuts + hexa); alls.update([tip] + cuts + hexa + longp)
    assert len(allc) == len(E) + len(H) and len(alls) == len(E) + len(H | L)      # even points and midpoints never coincide
    return E, H, L, len(allc), len(alls)
def edges_touching(Wset):
    return {frozenset((w, add(w, h))) for w in Wset for h in HDIR}
def internal_edges(Wset):
    return {frozenset((w, add(w, h))) for w in Wset for h in HDIR if add(w, h) in Wset}

P2 = lambda n: n * (n + 1) * (2 * n + 1) // 6
Oct = lambda n: n * (2 * n * n + 1) // 3
bad = 0
def check(name, n, cond):
    global bad
    if not cond: bad += 1; print('FAIL', name, n, flush=True)

NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 14
print('Lemma 1 (single solid)', 'ok' if lemma1_single() else 'FAIL', flush=True)

for n in range(1, NMAX + 1):
    # ================= triangular pyramid (Section 3) =================
    WU, WD = tri(n); solids = len(WU) + len(WD)
    E, H, L, nc, ns = body_sets(WU, WD)
    W = {tuple(x // 4 for x in o) for o in WU}
    pW = {neg(Finv(w)) for w in W}                                             # p coordinates: w = -(p1 f1 + p2 f2 + p3 f3)
    check('tri W', n, pW == {(i, j, k) for i in range(n) for j in range(n) for k in range(n) if i + j + k <= n - 1})
    check('tri solids', n, solids == P2(n))
    Z = {neg(Finv(add(x, ONE, -1))) for x in E}                                # x = (1,1,1) - F z
    R = range(0, n + 2)
    Zwant = {z for z in product(R, R, R) if sum(z) <= n} | {z for z in product(R, R, R) if sum(z) == n + 1 and min(z) >= 1}
    check('tri E set', n, Z == Zwant); check('tri E count', n, len(E) == (n + 1) * (n + 2) * (n + 3) // 6 + n * (n - 1) // 2)
    check('tri H set', n, H == edges_touching(W)); check('tri H count', n, len(H) == n * (n + 1) * (n + 5) // 2)
    for k in range(n):                                                         # per layer: 3(k+1)(k+4)/2 edges, 3k(k+1)/2 internal
        Wk = {w for w in W if sum(w) == -2 * k}
        check('tri H layer', n, len(edges_touching(Wk)) == 3 * (k + 1) * (k + 4) // 2 and len(internal_edges(Wk)) == 3 * k * (k + 1) // 2)
    newL = {frozenset(neg(Finv(u)) for u in e) for e in (L - H)}               # in p coordinates
    want = set()
    for k in range(n):
        for l in range(3):
            p = tuple(k if a == l else 0 for a in range(3))
            for i, j in combinations(range(3), 2):
                if p[i] == 0 and p[j] == 0: want.add(frozenset((add(p, E3[i], -1), add(p, E3[j], -1))))
    check('tri new edges', n, newL == want and len(want) == 3 * n)
    check('tri corners', n, nc == (4 * n**3 + 27 * n**2 + 23 * n + 6) // 6 == len(E) + len(H))
    check('tri sites', n, ns == (4 * n**3 + 27 * n**2 + 41 * n + 6) // 6 == nc + 3 * n)
    tri_row = (solids, nc, ns)
    # #126 cone, 3x coordinates (whole_shells.py): moved corner 2(a,b,c) + o, turned corner 2(a,b,c) + (2,2,2) - o
    OFFS = [(0, 0, 0)] + [tuple(2 * (a == x) + (a == k) for a in range(3)) for x in range(3) for k in list(range(3)) + [None] if k != x]
    assert len(set(OFFS)) == 10
    C126 = {add(tuple(2 * a for a in p), o) for p in pW for o in OFFS}
    C126 |= {add(add(tuple(2 * a for a in p), (2, 2, 2)), o, -1) for p in pW if sum(p) <= n - 2 for o in OFFS}
    check('tri = #126 cone corner count', n, len(C126) == nc)
    # Section 7: the similarity phi(P) = ((5,5,5) - P)/2 takes the brief's pieces onto #126's pieces, corner set by corner set
    T126 = [(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)]
    HT = {T126[0]} | {tuple((2 * T126[i][a] + T126[j][a]) // 3 for a in range(3)) for i in (1, 2, 3) for j in range(4) if j != i}
    HTr = {add((4, 4, 4), c, -1) for c in HT}                                  # point reflection through (2,2,2)
    phi = lambda P: tuple((5 - x) // 2 for x in P)
    okmap = True
    for W_, s, base in ((WU, -1, HT), (WD, 1, HTr)):
        for o in W_:
            tip, cuts, hexa, _ = solid(o, s)
            p = neg(Finv(tuple(x // 4 for x in o)))
            step = tuple(2 * x for x in Fmul(p))                               # p1 a1 + p2 a2 + p3 a3, a_i = (2/3) X_i = 2 f_i
            okmap &= {phi(P) for P in [tip] + cuts + hexa} == {add(c, step) for c in base}
    check('map to #126 cone', n, okmap)

    # ================= square pyramid (Section 4) =================
    WU, WD = sq(n); solids = len(WU) + len(WD)
    E, H, L, nc, ns = body_sets(WU, WD)
    W = {tuple(x // 4 for x in o) for o in WU}
    pW = {neg(Finv(w)) for w in W}
    inW = lambda p: p[1] >= 0 and p[2] >= 0 and p[1] + p[2] <= n - 1 and -(p[1] + p[2]) <= p[0] <= 0
    R = range(-n - 2, n + 3)
    check('sq W', n, pW == {p for p in product(R, R, R) if inW(p)} and len(pW) == P2(n))
    check('sq solids', n, solids == 2 * P2(n))
    Z = {neg(Finv(add(x, ONE, -1))) for x in E}
    def inE(z):
        x, y, t = z
        if y < 0 or t < 0: return False
        if y + t <= n - 1: return -(y + t) <= x <= 1
        if y + t == n: return -(n - 1) <= x <= 1
        if y + t == n + 1: return y >= 1 and t >= 1 and -(n - 1) <= x <= 1
        return False
    check('sq E = W + cube', n, Z == {add(p, d) for p in pW for d in product((0, 1), repeat=3)})
    check('sq E set', n, Z == {z for z in product(R, R, R) if inE(z)})
    check('sq E count', n, len(E) == n * (n + 1) * (n + 2) // 3 + (n + 1) * (2 * n + 1))
    check('sq H set', n, H == edges_touching(W))
    check('sq internal', n, len(internal_edges(W)) == n * n * (n - 1)); check('sq H count', n, len(H) == n**3 + 4 * n**2 + n)
    newL = {frozenset(neg(Finv(u)) for u in e) for e in (L - H)}
    want = set()
    for p in pW:
        s = p[1] + p[2]
        A = [add(p, e, -1) for e in E3]; Bv = [add(p, e) for e in E3]
        if p[0] == -s: want |= {frozenset(pr) for pr in combinations(A, 2)}    # U triangle, all three edges
        if s == n - 1:
            want.add(frozenset((Bv[1], Bv[2])))                                # D triangle
            if p[0] == 0: want |= {frozenset((Bv[0], Bv[1])), frozenset((Bv[0], Bv[2]))}
    check('sq new edges', n, newL == want and len(want) == n * (5 * n + 7) // 2)
    check('sq corners', n, nc == (4 * n**3 + 21 * n**2 + 14 * n + 3) // 3 == len(E) + len(H))
    check('sq sites', n, ns == (8 * n**3 + 57 * n**2 + 49 * n + 6) // 6)
    sq_row = (solids, nc, ns)

    # ================= octahedron (Section 5) =================
    WU, WD = octa(n); solids = len(WU) + len(WD); m = n - 1; sh = (m % 2, 0, 0)
    E, H, L, nc, ns = body_sets(WU, WD)
    W = {add(tuple(x // 4 for x in o), sh, -1) for o in WU}                    # W' : the unshifted set
    l1 = lambda v: sum(abs(x) for x in v)
    R = range(-m - 3, m + 4)
    check('oct W', n, W == {v for v in product(R, R, R) if l1(v) <= m and (sum(v) - m) % 2 == 0} and len(W) == Oct(n))
    check('oct solids', n, solids == 2 * Oct(n))
    for c in range(-m, m + 1):                                                 # slices: (r+1)^2 points, r = m - |c|
        check('oct slice', n, sum(1 for v in W if v[2] == c) == (m - abs(c) + 1) ** 2)
    Ex = {add(x, sh, -1) for x in E}
    ball = {v for v in product(R, R, R) if l1(v) <= m + 1 and (sum(v) - m - 1) % 2 == 0}
    capP = {add(w, ONE) for w in W if l1(w) == m and min(w) >= 0}; capN = {neg(v) for v in capP}
    check('oct E set', n, Ex == ball | capP | capN and not (ball & (capP | capN)))
    check('oct E count', n, len(ball) == Oct(n + 1) and len(capP) == n * (n + 1) // 2 and len(E) == Oct(n + 1) + n * (n + 1))
    Hs = {frozenset(add(u, sh, -1) for u in e) for e in H}; Ls = {frozenset(add(u, sh, -1) for u in e) for e in L}
    check('oct H set', n, Hs == edges_touching(W))
    N1 = sum(1 for w in W if add(w, (1, -1, 0)) in W)
    check('oct internal', n, N1 == m * (m + 1) * (2 * m + 1) // 3 and len(internal_edges(W)) == 3 * N1)
    check('oct H count', n, len(H) == n * (n + 1) * (2 * n + 1))
    want = set()
    for w in W:
        if l1(w) == m and min(w) >= 0:
            t = [add(w, f) for f in F3]
            for pr in combinations(t, 2):
                want.add(frozenset(pr)); want.add(frozenset(neg(u) for u in pr))
    check('oct new edges', n, Ls - Hs == want and len(want) == 3 * n * (n + 1))
    check('oct corners', n, nc == (n + 1) * (2 * n + 1) * (4 * n + 3) // 3 == P2(2 * n + 1))
    check('oct sites', n, ns == (n + 1) * (8 * n * n + 19 * n + 3) // 3)
    # Section 6: points fixed by the three-fold turn (cyclic permutation of the coordinates)
    fix_oct = sum(1 for x in Ex if x[0] == x[1] == x[2])                       # hexagon corners are never on the axis
    N = 2 * n + 1
    fix_tri = sum(1 for i in range(N) if 3 * i <= N - 1) + sum(1 for i in range(N) if 3 * i <= N - 2)
    print(n, 'tri', tri_row, 'sq', sq_row, 'oct', (solids, nc, ns), '| three-fold fixed: oct corners', fix_oct,
          'tri(2n+1) solids', fix_tri, flush=True)
print('FINAL ok' if bad == 0 else f'FINAL FAIL ({bad})')
