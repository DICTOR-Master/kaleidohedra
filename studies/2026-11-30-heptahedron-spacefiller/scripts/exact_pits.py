# Exact check of the pit and shell non-overlaps for the five Platonic solids (1 Dec 2026, decision 1 before the Fable review; with
# Claude (Anthropic)). Coordinates exact in Q(sqrt5) (C, T, O rational, at scales that remove sqrt2). Two convex pieces have no common
# interior point iff some plane weakly separates them; the candidate planes are the face normals and edge-edge cross products (the
# separating-axis theorem for convex polyhedra). Floating point only proposes the best axis; the separation is then verified exactly.
# Checks per solid: (P) the pit pieces (pieces containing each outer corner X, moved by (2/3)X) against the body and each other;
# (S) the shells to depth DMAX (growth rule), all near pairs, and the shell counts (d+1)(d+2)/2 x body. Usage: exact_pits.py SOLID DMAX
import sys, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
class Q5:
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return Q5(o) - s
    def __mul__(s, o): o = o if isinstance(o, Q5) else Q5(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __neg__(s): return Q5(-s.a, -s.b)
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a >= 0 and b >= 0: return 1
        if a <= 0 and b <= 0: return -1
        return ((a > 0) - (a < 0)) if a * a > 5 * b * b else ((b > 0) - (b < 0))
    def f(s): return float(s.a) + float(s.b) * 5 ** 0.5
    def key(s): return (s.a, s.b)
P = Q5(Fr(1, 2), Fr(1, 2)); iP = P - 1                     # golden ratio and its inverse
V = lambda *c: tuple(x if isinstance(x, Q5) else Q5(x) for x in c)
add = lambda u, v: tuple(a + b for a, b in zip(u, v)); sub = lambda u, v: tuple(a - b for a, b in zip(u, v))
mul = lambda k, u: tuple(k * a for a in u); dot = lambda u, v: u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
cross = lambda u, v: (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
fl = lambda u: np.array([x.f() for x in u]); K = lambda u: tuple(x.key() for x in u)
def cyc(t): return [t, (t[1], t[2], t[0]), (t[2], t[0], t[1])]
def solid(nm):
    if nm == 'tetrahedron': return [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1)]
    if nm == 'octahedron': return [V(*[s if i == k else 0 for i in range(3)]) for k in range(3) for s in (1, -1)]
    if nm == 'cube': return [V(*p) for p in itertools.product((1, -1), repeat=3)]
    if nm == 'icosahedron': return [V(*c) for s1 in (1, -1) for s2 in (1, -1) for c in cyc((0, s1, s2 * P))]
    if nm == 'dodecahedron': return [V(*p) for p in itertools.product((1, -1), repeat=3)] + [V(*c) for s1 in (1, -1) for s2 in (1, -1) for c in cyc((0, s1 * iP, s2 * P))]
def tets(nm):
    X = solid(nm); F = np.array([fl(x) for x in X]); h = ConvexHull(F); fac = {}
    for s_, e in zip(h.simplices, h.equations): fac.setdefault(tuple(np.round(e, 9)), set()).update(s_)
    L = min(np.linalg.norm(F[i] - F[j]) for i, j in itertools.combinations(range(len(X)), 2)); O = V(0, 0, 0); out = []
    for vs in fac.values():
        vs = sorted(vs)
        if len(vs) == 3: out.append([O] + [X[i] for i in vs]); continue
        C = mul(Q5(Fr(1, len(vs))), tuple(sum((X[i][k] for i in vs), Q5(0)) for k in range(3)))
        out += [[O, C, X[i], X[j]] for i, j in itertools.combinations(vs, 2) if abs(np.linalg.norm(F[i] - F[j]) - L) < 1e-9]
    return out
def cut(T): return [T[0]] + [add(mul(Q5(Fr(2, 3)), T[x]), mul(Q5(Fr(1, 3)), T[y])) for x in (1, 2, 3) for y in range(4) if y != x]
def axes(A):
    Af = np.array([fl(p) for p in A]); h = ConvexHull(Af); ed = set(); nor = []
    for s_ in h.simplices:
        a, b, c = (A[i] for i in s_); nor.append(cross(sub(b, a), sub(c, a)))
        for i, j in itertools.combinations(sorted(s_), 2): ed.add((i, j))
    return nor, [sub(A[j], A[i]) for i, j in ed]
def separated(A, B, axA, axB):
    """exact: is there a weakly separating plane (no common interior point)?"""
    nA, eA = axA; nB, eB = axB; cand = nA + nB + [cross(u, v) for u in eA for v in eB]
    Af = np.array([fl(p) for p in A]); Bf = np.array([fl(p) for p in B]); sc = []
    for k, n in enumerate(cand):
        nf = fl(n); m = np.linalg.norm(nf)
        if m < 1e-12: continue
        pa = Af @ nf / m; pb = Bf @ nf / m; sc.append((max(pb.min() - pa.max(), pa.min() - pb.max()), k))
    for gap, k in sorted(sc, reverse=True)[:6]:
        if gap < -1e-6: break
        n = cand[k]; pa = [dot(p, n) for p in A]; pb = [dot(p, n) for p in B]
        if all((a - b).sign() <= 0 for a in pa for b in pb) or all((b - a).sign() <= 0 for a in pa for b in pb): return True
    return False
NM, DMAX = sys.argv[1], int(sys.argv[2]); MOVE = Fr(sys.argv[3]) if len(sys.argv) > 3 else Fr(2, 3)   # negative control: MOVE 1/2 must fail
TS = tets(NM); ok = True
geo = lambda T, t: [add(p, t) for p in cut(T)]
def check(pieces, tag):
    global ok
    G = [geo(T, t) for T, t in pieces]; AX = [axes(g) for g in G]; C = np.array([np.mean([fl(p) for p in g], 0) for g in G])
    R = max(np.linalg.norm(np.array([fl(p) for p in g]) - C[i], axis=1).max() for i, g in enumerate(G))
    near = bad = 0
    for i in range(len(G)):
        for j in range(i + 1, len(G)):
            if np.linalg.norm(C[i] - C[j]) > 2 * R + 1e-9: continue
            near += 1
            if not separated(G[i], G[j], AX[i], AX[j]): bad += 1
    ok &= bad == 0; print(f"  {tag}: {len(G)} pieces, {near} near pairs checked exactly, overlapping pairs {bad}", flush=True)
Z = V(0, 0, 0)
corners = {}
for T in TS:
    for m in (1, 2, 3): corners.setdefault(K(T[m]), T[m])
# (P): corner pits (outer corners = solid vertices; for C and D the face centres are corners too)
check([(T, Z) for T in TS] + [(T, mul(Q5(MOVE), T[m])) for T in TS for m in (1, 2, 3)], 'P body + all moved pieces (every outer corner)')
# (S): shells
lay = [[(T, Z) for T in TS]]; have = {(id(T), K(Z)) for T in TS}
idx = {id(T): T for T in TS}
for d in range(1, DMAX + 1):
    nx = {}
    for T, t in lay[-1]:
        for m in (1, 2, 3):
            u = add(t, mul(Q5(MOVE), sub(T[m], T[0]))); k = (id(T), K(u))
            if k not in have and k not in nx: nx[k] = (T, u)
    have |= set(nx); lay.append(list(nx.values()))
    exp = (d + 1) * (d + 2) // 2 * len(TS); good = len(nx) == exp; ok &= good
    print(f"  shell {d}: {len(nx)} pieces (expected {exp}) {'ok' if good else 'MISMATCH'}", flush=True)
check([p for L_ in lay for p in L_], f'S body + shells 1..{DMAX}')
print(f"{NM}: FINAL ok" if ok else f"{NM}: FINAL FAIL")
