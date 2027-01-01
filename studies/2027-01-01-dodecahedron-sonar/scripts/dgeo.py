# Copied unchanged (below this line) from the study record of the dodecahedron angles paper (geometry module, round 1).
# Dodecahedron whole-shell angle structure: own exact geometry in Z[phi] (pairs (a, b) = a + b phi, phi^2 = phi + 1).
import itertools, math
def add(x, y): return (x[0] + y[0], x[1] + y[1])
def sub(x, y): return (x[0] - y[0], x[1] - y[1])
def mul(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def sc(k, x): return (k * x[0], k * x[1])
def sgn(x):
    # a + b phi = ((2a + b) + b sqrt5) / 2
    p, q = 2 * x[0] + x[1], x[1]
    if p >= 0 and q >= 0: return 0 if (p == 0 and q == 0) else 1
    if p <= 0 and q <= 0: return -1
    return (1 if p > 0 else -1) if p * p > 5 * q * q else (1 if q > 0 else -1)
def conj(x): return (x[0] + x[1], -x[1])       # phi -> 1 - phi
def nrm(x): return x[0] * x[0] + x[0] * x[1] - x[1] * x[1]
Z0, ONE, PHI, IPHI = (0, 0), (1, 0), (0, 1), (-1, 1)
def vdot(X, Y): return add(add(mul(X[0], Y[0]), mul(X[1], Y[1])), mul(X[2], Y[2]))
def vadd(X, Y): return tuple(add(a, b) for a, b in zip(X, Y))
def vsub(X, Y): return tuple(sub(a, b) for a, b in zip(X, Y))
def vneg(X): return tuple((-a[0], -a[1]) for a in X)
def s(k, x): return x if k > 0 else (-x[0], -x[1])
V = [tuple(s(k, ONE) for k in v) for v in itertools.product((1, -1), repeat=3)]
for x, y in itertools.product((1, -1), repeat=2):
    V += [(Z0, s(x, IPHI), s(y, PHI)), (s(x, IPHI), s(y, PHI), Z0), (s(y, PHI), Z0, s(x, IPHI))]
A = (PHI, Z0, IPHI)
E2 = (8, -4)
def d2(X, Y): D = vsub(X, Y); return vdot(D, D)
EDGES = [(i, j) for i in range(20) for j in range(i + 1, 20) if d2(V[i], V[j]) == E2]
assert len(EDGES) == 30
# faces: for each icosahedron direction, the 5 vertices of largest dot product
ICO = []
for x, y in itertools.product((1, -1), repeat=2):
    ICO += [(Z0, s(x, ONE), s(y, PHI)), (s(x, ONE), s(y, PHI), Z0), (s(y, PHI), Z0, s(x, ONE))]
FACES = []
for dv in ICO:
    dv = (dv[1], dv[0], dv[2])
    dots = [vdot(v, dv) for v in V]
    mx = dots[0]
    for t in dots:
        if sgn(sub(t, mx)) > 0: mx = t
    f = [i for i in range(20) if dots[i] == mx]; assert len(f) == 5; FACES.append(f)
iA = V.index(A); NB = [j if i == iA else i for i, j in EDGES if iA in (i, j)]; assert len(NB) == 3
B1, B2, B3 = (V[i] for i in NB)
W1, W2 = vsub(B1, B2), vsub(B3, B2)
def zproj(X): return (vdot(X, W1), vdot(X, W2))     # z = x + y w, w a primitive cube root of unity; kills A; 3-fold rotation = times w
assert zproj(A) == (Z0, Z0)
mA = vneg(A)
CONES = []      # (G1, G2, G3) = (5 C, 5 P, 5 Q): 5 node = al G1 + be G2 + ga G3
for f in FACES:
    C5 = (Z0, Z0, Z0)
    for i in f: C5 = vadd(C5, V[i])
    for i, j in EDGES:
        if i in f and j in f:
            P, Q = V[i], V[j]
            if sgn(sub(vdot(P, A), vdot(Q, A))) < 0: P, Q = Q, P
            CONES.append((C5, tuple(sc(5, c) for c in P), tuple(sc(5, c) for c in Q)))
assert len(CONES) == 60
AXIS = [any(G in (tuple(sc(5, c) for c in A), tuple(sc(5, c) for c in mA)) for G in T) for T in CONES]
assert sum(AXIS) == 12
def hts(T): return tuple(vdot(G, A) for G in T)
import functools
def tkey(T):
    h = hts(T); return tuple(round((x[0] + x[1] * (1 + 5 ** 0.5) / 2), 6) for x in h)   # label only
TYPES = sorted({tkey(T) for T in CONES}, reverse=True); TYPE = [TYPES.index(tkey(T)) for T in CONES]
ZC = [tuple(zproj(G) for G in T) for T in CONES]
OFFS = [(0, 0, 0)]
for x in range(3):
    for y in range(4):
        if y == x + 1: continue
        o = [0, 0, 0]; o[x] += 2
        if y: o[y - 1] += 1
        OFFS.append(tuple(o))
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def triples(n):
    S = set()
    for a, b, c in comps(n):
        for o in OFFS: S.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
    if n >= 1:
        for a, b, c in comps(n - 1):
            for o in OFFS: S.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
    return S
def dkey(x, y):
    # class of z = x + y w modulo positive elements of Q(sqrt5)
    if y == Z0: return (0, sgn(x))
    t = mul(x, conj(y)); N = nrm(y)
    if N < 0: t = (-t[0], -t[1]); N = -N
    g = math.gcd(math.gcd(t[0], t[1]), N); return (sgn(y), t[0] // g, t[1] // g, N // g)
def zof(ci, tr):
    z = ZC[ci]; al, be, ga = tr
    return (tuple(al * z[0][0][k] + be * z[1][0][k] + ga * z[2][0][k] for k in (0, 1)), tuple(al * z[0][1][k] + be * z[1][1][k] + ga * z[2][1][k] for k in (0, 1)))
def ray3(ci, tr):
    T = CONES[ci]; X = [al * 0 for al in range(6)]
    v = []
    for k in range(3):
        for j in (0, 1): v.append(tr[0] * T[0][k][j] + tr[1] * T[1][k][j] + tr[2] * T[2][k][j])
    g = 0
    for t in v: g = math.gcd(g, t)
    return tuple(t // g for t in v)
def prim(tr):
    g = math.gcd(math.gcd(tr[0], tr[1]), tr[2]); return tuple(t // g for t in tr)
