"""Part IV (16 Dec 2026): EXACT check of 8-XXV and 8-XXVI = Part III's hexagonal pinwheel 7-XXVIII (12 per hexagonal prism) and triangular
pinwheel 7-XXIX (6 per triangular prism) sliced to |z| <= h. Exact arithmetic in Q(sqrt3) (numbers a + b sqrt3, a, b Fractions; signs
decided exactly). Tests as for 8-XXIV: volume = 1/12 (1/6) of the sliced prism, formula F8 E17 2204-1(10) = Goldberg's; the slab is
carried onto itself by the prism group, so the sliced pieces stay congruent and tile the shorter prism. With Claude (Anthropic)."""
import itertools, math
from fractions import Fraction as Fr
from collections import Counter
class Q3:
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a, s.b = Fr(a), Fr(b)
    def _c(o): return o if isinstance(o, Q3) else Q3(o)
    def __add__(s, o): o = Q3._c(o); return Q3(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q3(-s.a, -s.b)
    def __sub__(s, o): return s + (-Q3._c(o))
    def __rsub__(s, o): return Q3._c(o) - s
    def __mul__(s, o): o = Q3._c(o); return Q3(s.a * o.a + 3 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __truediv__(s, o):
        o = Q3._c(o); n = o.a * o.a - 3 * o.b * o.b
        return s * Q3(o.a / n, -o.b / n)
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if (a > 0) == (b > 0): return 1 if a > 0 else -1
        d = a * a - 3 * b * b          # |a| vs |b| sqrt3
        return (1 if a > 0 else -1) * ((d > 0) - (d < 0))
    def __eq__(s, o): return (s - Q3._c(o)).sign() == 0
    def __hash__(s): return hash((s.a, s.b))
    def __lt__(s, o): return (s - Q3._c(o)).sign() < 0
    def __le__(s, o): return (s - Q3._c(o)).sign() <= 0
    def __gt__(s, o): return (s - Q3._c(o)).sign() > 0
    def __float__(s): return float(s.a) + float(s.b) * math.sqrt(3)
    def __repr__(s): return f'{s.a}' + (f' + {s.b}*sqrt3' if s.b else '')
Z = Q3(0)
def det3(a, b, c): return a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
def dot(a, b): return sum((x * y for x, y in zip(a, b)), Z)
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def solve(A, b):
    D = det3(*A)
    if D == 0: return None
    return tuple(det3(*[[b[i] if j == k else A[i][j] for j in range(3)] for i in range(3)]) / D for k in range(3))
def hull_H(P):
    H = []
    for a, b, c in itertools.combinations(P, 3):
        n = cross(sub(b, a), sub(c, a))
        if all(x == 0 for x in n): continue
        d = dot(n, a); s = {(dot(n, p) - d).sign() for p in P} - {0}
        if s == {1}: n, d = tuple(-x for x in n), -d
        if len(s) <= 1: H.append((n, d))
    return H
def polytope(H):
    V = []
    for (a, da), (b, db), (c, dc) in itertools.combinations(H, 3):
        x = solve([a, b, c], [da, db, dc])
        if x is not None and all(dot(n, x) <= d for n, d in H) and x not in V: V.append(x)
    return V
def faces(V, H):
    F = []
    for n, d in H:
        on = frozenset(i for i, v in enumerate(V) if dot(n, v) == d)
        if len(on) >= 3 and on not in F: F.append(on)
    return F
def volume(V, F):
    c = tuple(sum((v[k] for v in V), Z) / len(V) for k in range(3)); vol = Z
    for f in F:
        f = list(f); fc = tuple(sum((V[i][k] for i in f), Z) / len(f) for k in range(3))
        a = sub(V[f[0]], fc); n = next(cross(a, sub(V[g], fc)) for g in f[1:] if any(x != 0 for x in cross(a, sub(V[g], fc))))
        w = cross(n, a); fl = lambda p: [float(x) for x in p]
        f.sort(key=lambda i: math.atan2(sum(x * y for x, y in zip(fl(sub(V[i], fc)), fl(w))), sum(x * y for x, y in zip(fl(sub(V[i], fc)), fl(a)))))
        for i in range(len(f)):
            t = det3(sub(fc, c), sub(V[f[i]], c), sub(V[f[(i + 1) % len(f)]], c))
            vol = vol + (t if t.sign() >= 0 else -t) / 6
    return vol
def signature(V, F):
    E = {frozenset(e) for f in F for e in itertools.combinations(f, 2) if sum(1 for g in F if set(e) <= g) == 2}
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in F); dg = Counter(deg.values())
    fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
    return f'F{len(F)} E{len(E)} {fmt(fs)}-{fmt(dg)}'
R = Q3(0, Fr(1, 2))   # sqrt3 / 2
def corners(f, n):
    c = (Q3(1), Z); c1 = (Q3(Fr(1, 2)), R) if n == 6 else (Q3(Fr(-1, 2)), R); cm = (c1[0], -c1[1])
    lin = lambda p, q: tuple(x + f * (y - x) for x, y in zip(p, q))
    q1 = lin(c, c1); X = lin(cm, c); q2 = lin(c, cm); m1 = Q3(-1); one = Q3(1)
    return [(*q1, m1), (*X, m1), (Z, Z, Z), (one, Z, Z), (*q2, one), (one, Z, m1), (Z, Z, m1)]
res = []
for n, name, gold, k in ((6, '7-XXVIII', '8-XXV', 12), (3, '7-XXIX', '8-XXVI', 6)):
    area = Q3(0, Fr(3, 2)) if n == 6 else Q3(0, Fr(3, 4))      # base polygon with circumradius 1
    for f in (Fr(1, 4), Fr(1, 3)):
        P = corners(Q3(f), n); Hp = hull_H(P); V7 = polytope(Hp); vol7 = volume(V7, faces(V7, Hp))
        for h in (Fr(1, 4), Fr(1, 2), Fr(3, 4)):
            H = Hp + [((Z, Z, Q3(1)), Q3(h)), ((Z, Z, Q3(-1)), Q3(h))]
            V = polytope(H); F = faces(V, H); vol = volume(V, F); s = signature(V, F)
            ok = vol7 == area * 2 / k and vol == area * 2 * h / k and s == 'F8 E17 2204-1(10)'
            res.append(ok)
            print(f'{gold} from {name}, f {f}, h {h}: uncut volume {vol7} (1/{k} of prism {area * 2}), sliced {vol} (1/{k} of {area * 2 * h}), {s}{"  ok" if ok else "  FAIL"}')
print('FINAL ok (8-XXV, 8-XXVI exact)' if all(res) else 'FINAL: failures above')
