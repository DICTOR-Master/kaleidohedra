"""Part IV (16 Dec 2026): EXACT check of the fractions found in float. Parent cell with rational corners (centre 0), cut by rational planes
through the centre; parts = sign regions, corners by exact vertex enumeration (Fractions); then (1) the parts cover the cell (volumes
sum to the cell's, exact), (2) every part is carried onto the first by a symmetry of the cell from the 48 signed permutation matrices
(cubic cells), found and printed, (3) the part's face/vertex formula (Goldberg's right-to-left format). If (1)-(3) hold, each part fills
space (Part III, fillsSpace of parts: symmetries of a space-filler carry C onto sets covering it with disjoint interiors). With Claude
(Anthropic)."""
import itertools
from fractions import Fraction as Fr
from collections import Counter
def det3(a, b, c): return a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def solve(A, b):
    D = det3(*A)
    if D == 0: return None
    cols = lambda k: [[b[i] if j == k else A[i][j] for j in range(3)] for i in range(3)]
    return tuple(Fr(det3(*cols(k)), D) for k in range(3))
def polytope(H):   # H: list of (n, d) with n.x <= d
    V = set()
    for (a, da), (b, db), (c, dc) in itertools.combinations(H, 3):
        x = solve([a, b, c], [da, db, dc])
        if x is not None and all(dot(n, x) <= d for n, d in H): V.add(x)
    return sorted(V)
def faces(V, H):
    F = []
    for n, d in H:
        on = frozenset(v for v in V if dot(n, v) == d)
        if len(on) >= 3 and on not in F: F.append(on)
    return F
def volume(V, F):
    c = tuple(sum(v[k] for v in V) / len(V) for k in range(3)); vol = Fr(0)
    for f in F:
        f = list(f); fc = tuple(sum(v[k] for v in f) / len(f) for k in range(3))
        # order the face's corners around fc
        import math
        n = None
        a = [x - y for x, y in zip(f[0], fc)]
        for g in f[1:]:
            b = [x - y for x, y in zip(g, fc)]; cr = (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
            if any(cr): n = cr; break
        u = a; w = (n[1]*u[2]-n[2]*u[1], n[2]*u[0]-n[0]*u[2], n[0]*u[1]-n[1]*u[0])
        f.sort(key=lambda p: math.atan2(float(dot([x - y for x, y in zip(p, fc)], w)), float(dot([x - y for x, y in zip(p, fc)], u))))
        for i in range(len(f)):
            p, q = f[i], f[(i + 1) % len(f)]
            vol += abs(det3([x - y for x, y in zip(fc, c)], [x - y for x, y in zip(p, c)], [x - y for x, y in zip(q, c)])) / 6
    return vol
def signature(V, F):
    E = {frozenset(e) for f in F for e in itertools.combinations(f, 2) if sum(1 for g in F if set(e) <= g) == 2}
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in F); dg = Counter(deg.values())
    fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
    return f'F{len(F)} E{len(E)} {fmt(fs)}-{fmt(dg)}'
SYM = [((p, s)) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def act(g, v): p, s = g; return tuple(s[i] * v[p[i]] for i in range(3))
def check(name, cellH, planes, gold):
    V0 = polytope(cellH); F0 = faces(V0, cellH); vol0 = volume(V0, F0)
    parts = []
    for sg in itertools.product((1, -1), repeat=len(planes)):
        H = cellH + [(tuple(-s * x for x in n), 0) for s, n in zip(sg, planes)]
        V = polytope(H)
        if len(V) >= 4:
            F = faces(V, H)
            if volume(V, F) > 0: parts.append((V, F))
    tot = sum(volume(V, F) for V, F in parts)
    first = set(parts[0][0]); motions = []
    for V, F in parts:
        g = next((g for g in SYM if {act(g, v) for v in V} == first), None); motions.append(g)
    sig = signature(*parts[0])
    ok = tot == vol0 and all(m is not None for m in motions) and sig.endswith(gold)
    print(f'{name}: {len(parts)} parts; volumes sum to the cell exactly: {tot == vol0} ({tot} of {vol0}); every part onto the first by a cell symmetry: {all(m is not None for m in motions)}; part {sig} (Goldberg {gold}): {"ok" if ok else "FAIL"}')
    return ok
h = Fr(1, 2); t = Fr(1, 2)
RD = [((sx, sy, 0), 2) for sx in (1, -1) for sy in (1, -1)] + [((sx, 0, sz), 2) for sx in (1, -1) for sz in (1, -1)] + [((0, sy, sz), 2) for sy in (1, -1) for sz in (1, -1)]
TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
SQ = [((1, 0, 0), 1), ((-1, 0, 0), 1), ((0, 1, 0), 1), ((0, -1, 0), 1)] + [((sx * t, sy * t, sz), h + 2 * t) for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)]
res = [check('8-XIII = 1/4 rhombic dodecahedron', RD, [(0, 0, 1), (3, 1, 0)], '143-36'),
       check('8-XVIII = 1/6 truncated octahedron', TO, [(1, 2, -1), (-1, 1, -2), (-2, -1, -1)], '1214-28'),
       check('8-XIX = 1/6 truncated octahedron', TO, [(0, 1, -1), (-1, 0, -1), (-1, -1, 0)], '440-(12)'),
       check('8-XXVII = 1/6 truncated octahedron', TO, [(-3, -1, -2), (-2, -3, 1), (1, -2, 3)], '341-1(10)'),
       check('8-XV = 1/4 square honeycomb cell (H = t = 1/2)', SQ, [(1, -1, 0), (-1, -1, 2)], '1232-1(10)'),
       check('8-XVI = 1/4 square honeycomb cell', SQ, [(1, -1, 0), (1, 1, 1)], '1214-28'),
       check('8-XVII = 1/4 square honeycomb cell', SQ, [(0, 1, 0), (3, 0, -4)], '1412-(12)')]
print('FINAL ok' if all(res) else 'FINAL: failures above')
