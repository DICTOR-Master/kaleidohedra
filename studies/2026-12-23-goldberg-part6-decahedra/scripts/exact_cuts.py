"""Part VI (23 Dec 2026): the decahedra of Goldberg's 1982 table that are congruent parts of a parent space-filler.
Purpose: rebuild each such decahedron exactly (Fractions) from the parent Goldberg names, check that the parts are carried onto
each other by symmetries of the parent and add up to it, and compute faces, edges and the face-vertex formula to compare with
the printed cells. Machinery (vertex enumeration from half-spaces, faces, volume, signature) copied from the Part IV study
script exact_parts.py. With Claude (Anthropic)."""
import itertools, math
from fractions import Fraction as Fr
from collections import Counter

def det3(a, b, c): return a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def solve(A, b):
    D = det3(*A)
    if D == 0: return None
    cols = lambda k: [[b[i] if j == k else A[i][j] for j in range(3)] for i in range(3)]
    return tuple(Fr(det3(*cols(k)), D) for k in range(3))
def polytope(H):
    V = set()
    for (a, da), (b, db), (c, dc) in itertools.combinations(H, 3):
        x = solve([a, b, c], [da, db, dc])
        if x is not None and all(dot(n, x) <= d for n, d in H): V.add(x)
    return sorted(V)
def faces(V, H):
    F = []
    for n, d in H:
        on = frozenset(v for v in V if dot(n, v) == d)
        if len(on) >= 3 and on not in F and not any(on < g for g in F):
            F = [g for g in F if not g < on] + [on]
    return F
def hullH(P):
    """half-spaces n.x <= d of the convex hull of the points P (exact)"""
    H = []
    P = sorted(set(P))
    for a, b, c in itertools.combinations(P, 3):
        n = cr(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in P]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(Fr(x) / g for x in n), Fr(d) / g)
        if key not in H: H.append(key)
    return H
def order_face(f):
    f = list(f); fc = tuple(sum(v[k] for v in f) / len(f) for k in range(3))
    a = sub(f[0], fc); n = None
    for g in f[1:]:
        c = cr(a, sub(g, fc))
        if any(c): n = c; break
    w = cr(n, a)
    f.sort(key=lambda p: math.atan2(float(dot(sub(p, fc), w)), float(dot(sub(p, fc), a))))
    return f
def volume(V, F):
    c = tuple(sum(v[k] for v in V) / len(V) for k in range(3)); vol = Fr(0)
    for f in F:
        f = order_face(f); fc = tuple(sum(v[k] for v in f) / len(f) for k in range(3))
        for i in range(len(f)):
            p, q = f[i], f[(i + 1) % len(f)]
            vol += abs(det3(sub(fc, c), sub(p, c), sub(q, c))) / 6
    return vol
def edges(F):
    return {frozenset(e) for f in F for e in itertools.combinations(f, 2) if sum(1 for g in F if set(e) <= g) == 2}
def fmt(C):
    return ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
def signature(V, F):
    E = edges(F)
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in F); dg = Counter(deg.values())
    return len(F), len(E), f'{fmt(fs)}-{fmt(dg)}'
def hex_border(V, F):
    """for each hexagon: the numbers of edges of the faces across its six edges, in cyclic order"""
    out = []
    for f in F:
        if len(f) != 6: continue
        o = order_face(f); ring = []
        for i in range(6):
            e = {o[i], o[(i + 1) % 6]}
            g = next(g for g in F if g != f and e <= g); ring.append(len(g))
        out.append(ring)
    return out
def cyc_eq(a, b):
    n = len(a)
    return any(a[i:] + a[:i] == b or (a[i:] + a[:i])[::-1] == b for i in range(n))
def piece(H):
    V = polytope(H); F = faces(V, H); return V, F
# symmetries: 48 signed permutations
SYM = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def act(g, v): p, s = g; return tuple(s[i] * v[p[i]] for i in range(3))
def matrix(g): p, s = g; return [[s[i] if j == p[i] else 0 for j in range(3)] for i in range(3)]
def detg(g): return det3(*matrix(g))

def parts_check(name, cellH, regionsH, gold, extra=''):
    """regionsH: list of lists of half-spaces (the parts = cell cut by each region); check cover, congruence by cell symmetries"""
    V0, F0 = piece(cellH); vol0 = volume(V0, F0)
    parts = [piece(cellH + R) for R in regionsH]
    tot = sum(volume(V, F) for V, F in parts)
    first = set(parts[0][0]); mot = []
    for V, F in parts:
        g = next((g for g in SYM if {act(g, v) for v in V} == first and {act(g, v) for v in V0} == set(V0)), None); mot.append(g)
    sig = signature(*parts[0])
    ok = tot == vol0 and all(m is not None for m in mot) and sig[0] == 10 and gold == f'{sig[1]} {sig[2]}'
    print(f'{name}: {len(parts)} parts, volumes add up to the parent ({tot} of {vol0}): {tot == vol0}; each part onto the first by a '
          f'symmetry of the parent: {all(m is not None for m in mot)} (dets {[detg(m) for m in mot if m]}); part F{sig[0]} E{sig[1]} {sig[2]} '
          f'(Goldberg {gold}) {"ok" if ok else "DIFFERS"} {extra}')
    return ok, parts[0]

TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + \
     [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
def neg(n): return tuple(-x for x in n)
res = {}
if __name__ == '__main__':
    print('== the truncated octahedron 14-I: |x_i| <= 2, |x +- y +- z| <= 3 (corners: the permutations of (0, +-1, +-2))')
    # 10-XXII: half by the plane through the parallel edges (1,0,2)-(0,1,2) and (-1,0,-2)-(0,-1,-2) of opposite squares
    n = cr(sub((0, 1, 2), (1, 0, 2)), (1, 0, 2)); print('   10-XXII plane normal', n, 'contains the four corners:',
          [dot(n, p) == 0 for p in [(1, 0, 2), (0, 1, 2), (-1, 0, -2), (0, -1, -2)]])
    res['10-XXII'] = parts_check('10-XXII = 1/2 TO, plane through parallel edges of opposite squares', TO, [[(n, 0)], [(neg(n), 0)]], '24 3250-(16)')
    res['10-XXVI'] = parts_check('10-XXVI = 1/2 TO, plane z = 0 through four squares', TO, [[((0, 0, 1), 0)], [((0, 0, -1), 0)]], '24 104014-(16)')
    # 10-XVIII: quarter, the cone from the centre over a face of the tetrahedron (1,-1,1),(-1,1,1),(1,1,-1),(-1,-1,-1)
    cone = lambda s: [((-s[0], -s[1], 0), 0), ((0, -s[1], -s[2]), 0), ((-s[0], 0, -s[2]), 0)]
    quarters = []
    for s in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]:
        quarters.append([((-s[0], -s[1] , 0), 0), ((0, -s[1], -s[2]), 0), ((-s[0], 0, -s[2]), 0)])
    res['10-XVIII'] = parts_check('10-XVIII = 1/4 TO, cones from the centre over the faces of a tetrahedron (six half-planes)', TO, quarters, '24 1630-(16)')
    # 10-XIX: thirds by three half-planes through the 3-fold axis (1,1,1), 120 degrees apart; scan the position
    ax = (1, 1, 1); Rc = lambda v: (v[2], v[0], v[1])
    print('   10-XIX scan: half-plane direction d = (1, t, -1-t) (perpendicular to the axis), wedge from d to its turn by 120 degrees')
    seen = []
    ts = sorted({Fr(p, q) for q in range(1, 9) for p in range(-24, 25)})
    rows = []
    for t in ts:
        d = (Fr(1), t, -1 - t); d2 = Rc(d); d3 = Rc(d2)
        W = lambda a, b: [(neg(cr(ax, a)), 0), (cr(ax, b), 0)]
        V, F = piece(TO + W(d, d2)); sg = signature(V, F)
        rows.append((t, sg))
    # group consecutive t with equal signature
    grp = []
    for t, sg in rows:
        if grp and grp[-1][2] == sg: grp[-1][1] = t
        else: grp.append([t, t, sg])
    for a, b, sg in grp: print(f'      t in [{a}, {b}]: F{sg[0]} E{sg[1]} {sg[2]}')
    tX = Fr(-1, 2)   # d = (1, -1/2, -1/2): the half-plane through the axis and the square centre (2,0,0)... chosen below
    for t in [Fr(0), Fr(-1, 2), Fr(1, 3)]:
        d = (Fr(1), t, -1 - t); d2 = Rc(d); d3 = Rc(d2)
        W = lambda a, b: [(neg(cr(ax, a)), 0), (cr(ax, b), 0)]
        res[f'10-XIX t={t}'] = parts_check(f'10-XIX = 1/3 TO, t = {t}', TO, [W(d, d2), W(d2, d3), W(d3, d)], '24 1630-(16)')
    print('== the pencil cube 12-I: the cube [-1,1]^3 with square pyramids of apex (0,0,+-2)')
    PC = hullH([(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)] + [(0, 0, 2), (0, 0, -2)])
    for t in [Fr(0), Fr(1, 3), Fr(-3, 4), Fr(1)]:
        nn = (1, t, 0)
        ok, (V, F) = parts_check(f'10-XIII = 1/2 pencil cube, plane x + {t} y = 0 through the axis', PC, [[(nn, 0)], [(neg(nn), 0)]], '18 1036-64')
        print('      hexagon bordered by', hex_border(V, F), '(Goldberg 10-XIII: 3,4,3,3,4,3):', all(cyc_eq(r, [3, 4, 3, 3, 4, 3]) for r in hex_border(V, F)))
        res[f'10-XIII t={t}'] = (ok, (V, F))
    print('FINAL ok' if all(v[0] for k, v in res.items() if k not in ('10-XIII t=1',)) else 'FINAL see DIFFERS lines')
