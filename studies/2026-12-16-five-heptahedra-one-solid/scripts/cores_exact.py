"""Exact check in Q(sqrt5) of the cube cut from the 60 D pieces (DICTO 16 Dec: "60 d pieces cut to form a cube"; "what kind of
shapes do cores of d come out at"; decision 16 Dec: exact checks in gaps). Each core = D piece ∩ cube |x_i| <= 2/3.
Own exact arithmetic a + b·sqrt5 with Fractions (the sympy version ran out of 4 GB on the first piece). Float hull finds which
planes meet at each vertex; each vertex is solved EXACTLY (Cramer) and checked exactly (sign of a + b·sqrt5 decided exactly) against
all 13 planes. Checks: (1) exact core volumes, three kinds, sum = cube volume 64/27 (control); (2) the A bases on each face form the
golden rhombus (±1/φ, 0), (0, ±1/φ²) in half-edge units; (3) the long diagonal turns from face to face. With Claude (Anthropic)."""
import itertools, numpy as np
from fractions import Fraction as Fr
from collections import Counter, defaultdict
from scipy.spatial import ConvexHull
R5 = 5 ** .5
class Q:
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a = Fr(a); s.b = Fr(b)
    def __add__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q(-s.a, -s.b)
    def __sub__(s, o): return s + (-(o if isinstance(o, Q) else Q(o)))
    def __rsub__(s, o): return Q(o) - s
    def __mul__(s, o): o = o if isinstance(o, Q) else Q(o); return Q(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s): n = s.a * s.a - 5 * s.b * s.b; return Q(s.a / n, -s.b / n)
    def __truediv__(s, o): o = o if isinstance(o, Q) else Q(o); return s * o.inv()
    def sign(s):                                   # exact sign of a + b sqrt5
        if s.b == 0: return (s.a > 0) - (s.a < 0)
        if s.a == 0: return (s.b > 0) - (s.b < 0)
        if (s.a > 0) == (s.b > 0): return 1 if s.a > 0 else -1
        d = s.a * s.a - 5 * s.b * s.b               # a, b opposite signs: compare a^2 with 5 b^2
        return 0 if d == 0 else ((1 if s.a > 0 else -1) if d > 0 else (1 if s.b > 0 else -1))
    def __eq__(s, o): o = o if isinstance(o, Q) else Q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def f(s): return float(s.a) + float(s.b) * R5
    def __repr__(s): return f'{s.a}' if s.b == 0 else (f'{s.b}√5' if s.a == 0 else f'({s.a} + {s.b}√5)')
phi = Q(Fr(1, 2), Fr(1, 2)); iphi = phi.inv(); c = Q(Fr(2, 3))
def V3(*x): return [x_ if isinstance(x_, Q) else Q(x_) for x_ in x]
def sub(u, v): return [a - b for a, b in zip(u, v)]
def add(u, v): return [a + b for a, b in zip(u, v)]
def sc(k, u): return [k * a for a in u]
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
def det3(a, b, cc): return dot(a, cross(b, cc))
def F(u): return np.array([x.f() for x in u])
DV = [V3(*v) for v in itertools.product((1, -1), repeat=3)]
for s1, s2 in itertools.product((1, -1), repeat=2):
    for k in range(3):
        w = [Q(0), s1 * iphi, s2 * phi]; DV.append([w[(i - k) % 3] for i in range(3)])
DVf = np.array([F(v) for v in DV]); hull = ConvexHull(DVf); faces = {}
for sm, eq in zip(hull.simplices, hull.equations): faces.setdefault(tuple(np.round(eq, 6)), set()).update(sm)
O = V3(0, 0, 0)
def cut(T):
    O_, X, Y, Z = T; P = [O_]
    for A, B, C in ((X, Y, Z), (Y, Z, X), (Z, X, Y)):
        for W in (O_, B, C): P.append(add(A, sc(Q(Fr(1, 3)), sub(W, A))))
    return P
Dp = []
for f in faces.values():
    f = list(f); Fc = sc(Q(Fr(1, len(f))), [sum((DV[i][j] for i in f), Q(0)) for j in range(3)])
    for a, b in itertools.combinations(f, 2):
        if abs(np.linalg.norm(DVf[a] - DVf[b]) - 2 / ((1 + R5) / 2)) < 1e-9: Dp.append(cut([O, Fc, DV[a], DV[b]]))
assert len(Dp) == 60
def planes_exact(P):
    Pf = np.array([F(p) for p in P]); h = ConvexHull(Pf); out = {}; m = Pf.mean(0)
    for sm, eq in zip(h.simplices, h.equations):
        k = tuple(np.round(eq, 6))
        if k in out: continue
        a, b, cc = (P[i] for i in sm); n = cross(sub(b, a), sub(cc, a))
        if np.dot(F(n), m - F(a)) > 0: n = [-x for x in n]
        out[k] = (n, dot(n, a))                     # n.x <= d
    return list(out.values())
CUBE = [([Q(int(i == j) * s) for j in range(3)], c) for i in range(3) for s in (1, -1)]
cube_vol = Q(Fr(64, 27)); total = Q(0); kinds = Counter(); Abases = defaultdict(set); ok = True
for ip, P in enumerate(Dp):
    PL = planes_exact(P) + CUBE; V = []; Vf = []
    for t in itertools.combinations(range(len(PL)), 3):
        A = [PL[i][0] for i in t]; D = det3(*A)
        if D.sign() == 0: continue
        d = [PL[i][1] for i in t]
        cols = lambda j: [[(d[r] if jj == j else A[r][jj]) for jj in range(3)] for r in range(3)]
        x = [det3(*cols(j)) / D for j in range(3)]
        xf = F(x)
        if any(np.allclose(xf, y) for y in Vf): continue
        if all((dot(n, x) - dd).sign() <= 0 for n, dd in PL): V.append(x); Vf.append(xf)
    h = ConvexHull(np.array(Vf)); cen = sc(Q(Fr(1, len(V))), [sum((v[j] for v in V), Q(0)) for j in range(3)])
    vol = Q(0)
    for sm in h.simplices:
        a, b, cc = (V[i] for i in sm); t6 = det3(sub(a, cen), sub(b, cen), sub(cc, cen))
        vol = vol + (t6 if t6.sign() > 0 else -t6) / 6
    total = total + vol; kinds[vol] += 1
    if vol.f() < 0.03:
        for i in range(3):
            for sg in (1, -1):
                B = [v for v in V if v[i] == Q(sg) * c]
                if len(B) == 3: Abases[(i, sg)] |= {tuple(x / c for j, x in enumerate(v) if j != i) for v in B}
    print(f'PROGRESS {ip + 1}/60', flush=True)
print('core volumes (exact):')
for v, n in sorted(kinds.items(), key=lambda t: t[0].f()): print(f'   {n} x {v}  (~{v.f():.6f})')
eq = total == cube_vol
print('sum of the 60 core volumes =', total, '; cube volume = 64/27:', 'EQUAL' if eq else 'MISMATCH')
ok &= eq and len(kinds) == 3
want = {(iphi, Q(0)), (-iphi, Q(0)), (Q(0), iphi * iphi), (Q(0), -(iphi * iphi))}; want2 = {(b, a) for a, b in want}
print('A bases per cube face (half-edge units, the face\'s other two axes in order), golden rhombus (±1/φ, 0), (0, ±1/φ²):')
for (i, sg), pts in sorted(Abases.items()):
    ax = [j for j in range(3) if j != i]
    g = f'golden rhombus, long diagonal along axis {ax[0] if pts == want else ax[1]}' if pts in (want, want2) else 'NOT the golden rhombus'
    ok &= pts in (want, want2)
    print(f'   face x{i} = {"+" if sg > 0 else "-"}2/3: {sorted(pts, key=lambda p: (p[0].f(), p[1].f()))}: {g}')
ok &= len(Abases) == 6
print('FINAL ok' if ok else 'FINAL FAIL')
