# Exact versions of the study's floating-point screens shared_shapes.py, node_table.py and one_length.py (30 Dec 2026;
# with Claude (Anthropic)). Arithmetic in Q(sqrt5): x = a + b sqrt5 with Fractions a, b (the representation is unique).
# Face lists come from a floating-point convex hull (combinatorics only) and are then verified exactly: every face's corners
# lie on one plane and all other corners strictly on one side. All Platonic solids are corner-, edge- and face-transitive, so
# one corner, one edge midpoint and one face centre stand for all.
#  (1) shared shapes: cone (apex A, base triangle t) up to similarity with the apex kept apart: the six squared lengths
#      (three apex edges, then the base edges opposite each), divided by their sum, least over the 6 orders of the base;
#      mirror images apart by the sign of det(t - A) over the least orders. Apex: centre, corner, edge midpoint, face centre;
#      splits: #126's face-centre fan, and for squares and pentagons the fans from each corner.
#  (2) node table (apex centre and corner, #126's split): edge directions (port lines) and distinct piece edge lengths
#      (1/3 and 2/3 of the cone edges); one bottle length iff every length is a whole multiple of the shortest.
#  (3) one length: a far face is buildable with one length if, with some listed split, every cone edge is a rational
#      multiple of the solid's edge.
import itertools, sys, json, math
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull

Z = (Fr(0), Fr(0))
def q(a, b=0): return (Fr(a), Fr(b))
def add(x, y): return (x[0] + y[0], x[1] + y[1])
def sub(x, y): return (x[0] - y[0], x[1] - y[1])
def mul(x, y): return (x[0] * y[0] + 5 * x[1] * y[1], x[0] * y[1] + x[1] * y[0])
def inv(x):
    n = x[0] * x[0] - 5 * x[1] * x[1]; return (x[0] / n, -x[1] / n)
def div(x, y): return mul(x, inv(y))
def sign(x):
    a, b = x
    if b == 0: return (a > 0) - (a < 0)
    if a == 0: return (b > 0) - (b < 0)
    if a > 0 and b > 0: return 1
    if a < 0 and b < 0: return -1
    s = a * a - 5 * b * b                   # a + b sqrt5 has the sign of the term with the larger square
    return (1 if a > 0 else -1) if s > 0 else (1 if b > 0 else -1)
def flt(x): return float(x[0]) + float(x[1]) * 5 ** 0.5
def vsub(u, v): return tuple(sub(a, b) for a, b in zip(u, v))
def vadd(u, v): return tuple(add(a, b) for a, b in zip(u, v))
def vsc(k, u): return tuple(mul(k, a) for a in u)
def dot(u, v):
    s = Z
    for a, b in zip(u, v): s = add(s, mul(a, b))
    return s
def cross(u, v): return (sub(mul(u[1], v[2]), mul(u[2], v[1])), sub(mul(u[2], v[0]), mul(u[0], v[2])), sub(mul(u[0], v[1]), mul(u[1], v[0])))
def mean(P):
    s = (Z, Z, Z)
    for p in P: s = vadd(s, p)
    return vsc(q(Fr(1, len(P))), s)

PHI = q(Fr(1, 2), Fr(1, 2)); IPHI = q(Fr(-1, 2), Fr(1, 2))   # phi, 1/phi
def verts(nm):
    I = lambda *t: tuple(q(x) for x in t)
    if nm == 'tetrahedron': return [I(1, 1, 1), I(1, -1, -1), I(-1, 1, -1), I(-1, -1, 1)]
    if nm == 'cube': return [I(*s) for s in itertools.product((1, -1), repeat=3)]
    if nm == 'octahedron': return [I(1, 0, 0), I(-1, 0, 0), I(0, 1, 0), I(0, -1, 0), I(0, 0, 1), I(0, 0, -1)]
    if nm == 'icosahedron':
        out = []
        for s1, s2 in itertools.product((1, -1), repeat=2):
            p = vsc(q(s2), (PHI, PHI, PHI))[0]
            out += [(Z, q(s1), p), (q(s1), p, Z), (p, Z, q(s1))]
        return out
    out = [I(*s) for s in itertools.product((1, -1), repeat=3)]
    for x, y in itertools.product((1, -1), repeat=2):
        a = mul(q(x), IPHI); b = mul(q(y), PHI); out += [(Z, a, b), (a, b, Z), (b, Z, a)]
    return out

def faces(V):
    F = np.array([[flt(c) for c in v] for v in V]); h = ConvexHull(F); groups = {}
    for s, eq in zip(h.simplices, h.equations): groups.setdefault(tuple(np.round(eq, 6)), set()).update(int(i) for i in s)
    out = []
    for idx in groups.values():
        idx = sorted(idx); c = mean([V[i] for i in idx])
        n = cross(vsub(V[idx[1]], V[idx[0]]), vsub(V[idx[2]], V[idx[0]]))
        if sign(dot(n, vsub(c, (Z, Z, Z)))) < 0: n = tuple(sub(Z, x) for x in n)   # outward (solid centred at 0)
        assert all(sign(dot(n, vsub(V[i], V[idx[0]]))) == 0 for i in idx)
        assert all(sign(dot(n, vsub(V[j], V[idx[0]]))) < 0 for j in range(len(V)) if j not in idx)
        cf = np.array([flt(x) for x in c]); nf = np.array([flt(x) for x in n]); u = F[idx[0]] - cf; w = np.cross(nf, u)
        idx.sort(key=lambda i: np.arctan2((F[i] - cf) @ w, (F[i] - cf) @ u))
        out.append((idx, n))
    return out

def splits(V, f):
    idx = f[0]; m = len(idx)
    if m == 3: return [('triangle', [tuple(V[i] for i in idx)])]
    c = mean([V[i] for i in idx])
    res = [('centre fan', [(c, V[idx[i]], V[idx[(i + 1) % m]]) for i in range(m)])]
    for j in range(m):
        r = idx[j:] + idx[:j]; res.append((f'fan from corner {j}', [(V[r[0]], V[r[i]], V[r[i + 1]]) for i in range(1, m - 1)]))
    return res

def sq(u): return dot(u, u)
def det(a, b, c): return dot(a, cross(b, c))
def shape(A, t):
    best, sg = None, set()
    for p in itertools.permutations(range(3)):
        x = [vsub(t[i], A) for i in p]
        L = [sq(x[0]), sq(x[1]), sq(x[2]), sq(vsub(x[1], x[2])), sq(vsub(x[0], x[2])), sq(vsub(x[0], x[1]))]
        S = Z
        for l in L: S = add(S, l)
        k = tuple(div(l, S) for l in L); s = sign(det(*x))
        if best is None or k < best: best, sg = k, {s}
        elif k == best: sg.add(s)
    return best, frozenset(sg)

def is_rat_sq(x):
    """x in Q(sqrt5) is the square of a rational"""
    if x[1] != 0 or x[0] < 0: return False
    a = x[0]; isq = lambda n: math.isqrt(n) ** 2 == n
    return isq(a.numerator) and isq(a.denominator)

SOL = ['tetrahedron', 'cube', 'octahedron', 'dodecahedron', 'icosahedron']
LOG = {}
occ = {}; shared_rows = []; one_rows = []; node_rows = []
for nm in SOL:
    V = verts(nm); F = faces(V)
    E = sorted({tuple(sorted((a, b))) for f in F for a, b in zip(f[0], f[0][1:] + f[0][:1])})
    e2 = sq(vsub(V[E[0][0]], V[E[0][1]])); assert all(sq(vsub(V[a], V[b])) == e2 for a, b in E)
    apexes = [('centre', (Z, Z, Z)), ('corner', V[0]), ('edge midpoint', mean([V[E[0][0]], V[E[0][1]]])), ('face centre', mean([V[i] for i in F[0][0]]))]
    for an, A in apexes:
        far = [f for f in F if sign(dot(f[1], vsub(A, V[f[0][0]]))) != 0]
        okf = 0
        for f in far:
            good = False
            for sn, tris in splits(V, f):
                for t in tris: occ.setdefault(shape(A, t), set()).add((nm, an, sn))
                if all(is_rat_sq(div(sq(vsub(x, y)), e2)) for t in tris for x, y in itertools.combinations([A] + list(t), 2)): good = True
            okf += good
        one_rows.append((nm, an, okf, len(far)))
        if an in ('centre', 'corner'):            # node table, #126's split (the first split listed)
            lines, lens = set(), set()
            for f in far:
                for t in splits(V, f)[0][1]:
                    for x, y in itertools.combinations([A] + list(t), 2):
                        d = vsub(y, x); k = next(c for c in d if sign(c) != 0); d = tuple(div(c, k) for c in d)   # direction up to sign
                        lines.add(d); L2 = div(sq(vsub(y, x)), e2)
                        lens.add(mul(q(Fr(1, 9)), L2)); lens.add(mul(q(Fr(4, 9)), L2))
            lens = sorted(lens, key=flt); m = lens[0]
            one = all(div(l, m)[1] == 0 and div(l, m)[0].denominator == 1 and math.isqrt(div(l, m)[0].numerator) ** 2 == div(l, m)[0].numerator for l in lens)
            node_rows.append((nm, an, 2 * len(lines), len(lines), len(lens), one))
shared = {k: v for k, v in occ.items() if len({x[0] for x in v}) >= 2}
kinds_mirror_together = {k[0] for k in occ}
print('cone shapes (similarity, apex apart): mirror images apart', len(occ), '; mirror images together', len(kinds_mirror_together))
shared_tog = {}
for (k, s), v in occ.items(): shared_tog.setdefault(k, set()).update(v)
sh_tog = {k: v for k, v in shared_tog.items() if len({x[0] for x in v}) >= 2}
print('shared by two or more solids: mirror images apart', len(shared), '; together', len(sh_tog))
for k, v in sh_tog.items():
    print('  SHAPE ratios', [flt(x) for x in k]); [print('    ', x) for x in sorted(v)]
for r in node_rows: print(f'NODE {r[0]:13s} {r[1]:7s} ports {r[2]:3d} ({r[3]} lines) distinct piece edge lengths {r[4]:2d} one bottle length: {"YES" if r[5] else "no"}')
for r in one_rows: print(f'ONE  {r[0]:13s} {r[1]:14s} far faces buildable with one length: {r[2]}/{r[3]}')
reg = tuple(q(Fr(1, 6)) for _ in range(6))
ok = (len(sh_tog) == 1 and reg in sh_tog
      and [r[:2] for r in one_rows if r[2] == r[3]] == [('tetrahedron', 'corner')]
      and [r[:2] for r in node_rows if r[5]] == [('tetrahedron', 'corner')])
json.dump(dict(shapes_mirror_apart=len(occ), shapes_mirror_together=len(kinds_mirror_together), shared_mirror_apart=len(shared),
               shared_mirror_together=len(sh_tog), nodes=node_rows, one_length=one_rows), open(sys.argv[1] if len(sys.argv) > 1 else 'exact_screens.json', 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
