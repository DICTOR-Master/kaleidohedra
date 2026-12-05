"""Boole Stott 1900 against #63/#65: exact cell-first sections of the 16-, 24-, 600- and 120-cell.

Exact arithmetic in Q(sqrt5) with Fractions (no floats in any check). For each polytope the cell-first direction d is the
centre of one bounding cell Z (her first solid); every section is cut parallel to Z. For the 600-cell and 120-cell the
sections are cut at every vertex layer from Z to the centre (her series); for the 16-cell at the quarter points of the edge
AD' (her §§4-5); for the 24-cell at Z, the edge midpoints, the vertex layer, the next edge midpoints and the opposite cell
(her §7). For each section: number of vertices, faces by kind, squared edge lengths in units of the polytope's edge, the
squared distance from the centre in units of the squared circumradius, and the ratios at which the cut edges are divided.
For the 600-cell also: vertex-layer sizes, cells by layer span, and orbits of the 600 cells under the symmetry group of Z
(order 24) and with the central inversion (order 48), compared with her §17 table.
Assertions compare with her text (page numbers of the 1900 paper in comments) and with atlas600.json / atlas120.json of
#63 / #65 (values copied in below). Prints FINAL ok only if every assertion holds.
Run:  python3 boolestott_exact.py
"""
from fractions import Fraction as Fr
from itertools import combinations, permutations
import sys


class Q5:
    __slots__ = ("a", "b")

    def __init__(self, a, b=0):
        self.a = Fr(a); self.b = Fr(b)

    def __add__(s, o): o = q(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__

    def __sub__(s, o): o = q(o); return Q5(s.a - o.a, s.b - o.b)

    def __rsub__(s, o): return q(o) - s

    def __neg__(s): return Q5(-s.a, -s.b)

    def __mul__(s, o): o = q(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__

    def __truediv__(s, o):
        o = q(o); n = o.a * o.a - 5 * o.b * o.b
        return s * Q5(o.a / n, -o.b / n)

    def __rtruediv__(s, o): return q(o) / s

    def __eq__(s, o): o = q(o); return s.a == o.a and s.b == o.b

    def __hash__(s): return hash((s.a, s.b))

    def sign(s):
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 0 if (a == 0 and b == 0) else 1
        if a <= 0 and b <= 0: return -1
        d = a * a - 5 * b * b
        if d == 0: return 0
        return (1 if a > 0 else -1) if d > 0 else (1 if b > 0 else -1)

    def __lt__(s, o): return (s - o).sign() < 0

    def __float__(s): return float(s.a) + float(s.b) * 5 ** 0.5

    def __repr__(s):
        if s.b == 0: return str(s.a)
        if s.a == 0: return f"{s.b}√5"
        return f"{s.a} {'+' if s.b > 0 else '-'} {abs(s.b)}√5"


def q(x): return x if isinstance(x, Q5) else Q5(x)


def dot(u, v): return sum((x * y for x, y in zip(u, v)), Q5(0))


def sub(u, v): return tuple(x - y for x, y in zip(u, v))


def add(u, v): return tuple(x + y for x, y in zip(u, v))


def scl(t, u): return tuple(t * x for x in u)


PHI = Q5(Fr(1, 2), Fr(1, 2)); IPHI = PHI - 1


def even_perms(t):
    out = []
    for p in permutations(range(4)):
        inv = sum(1 for i in range(4) for j in range(i + 1, 4) if p[i] > p[j])
        if inv % 2 == 0: out.append(tuple(t[p[i]] for i in range(4)))
    return out


def signs(t):
    out = {()}
    for x in t:
        out = {o + (s,) for o in out for s in ([x, -x] if not x == 0 else [x])}
    return out


def cell600():
    V = set()
    for i in range(4):
        for s in (2, -2):
            v = [Q5(0)] * 4; v[i] = Q5(s); V.add(tuple(v))
    for t in signs((Q5(1),) * 4): V.add(t)
    for t in signs((PHI, Q5(1), IPHI, Q5(0))):
        for p in even_perms(t): V.add(p)
    V = sorted(V, key=lambda v: tuple(float(x) for x in v))
    assert len(V) == 120
    e2 = Q5(6, -2)  # (2/phi)^2
    E = [(i, j) for i, j in combinations(range(120), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == e2]
    assert len(E) == 720
    adj = {i: set() for i in range(120)}
    for i, j in E: adj[i].add(j); adj[j].add(i)
    C = []
    for i, j in E:
        for k in adj[i] & adj[j]:
            if k > j:
                for l in adj[i] & adj[j] & adj[k]:
                    if l > k: C.append((i, j, k, l))
    assert len(C) == 600
    return V, E, [frozenset(c) for c in C], e2


def cell16():
    V = []
    for i in range(4):
        for s in (1, -1):
            v = [Q5(0)] * 4; v[i] = Q5(s); V.append(tuple(v))
    E = [(i, j) for i, j in combinations(range(8), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == Q5(2)]
    F = [frozenset(i for i in range(8) if dot(V[i], n) == 1) for n in signs((Q5(1),) * 4)]
    assert len(E) == 24 and len(F) == 16 and all(len(f) == 4 for f in F)
    return V, E, F, Q5(2)


def cell24():
    V = set()
    for i, j in combinations(range(4), 2):
        for si in (1, -1):
            for sj in (1, -1):
                v = [Q5(0)] * 4; v[i] = Q5(si); v[j] = Q5(sj); V.add(tuple(v))
    V = sorted(V, key=lambda v: tuple(float(x) for x in v))
    E = [(i, j) for i, j in combinations(range(24), 2) if dot(sub(V[i], V[j]), sub(V[i], V[j])) == Q5(2)]
    N = []
    for i in range(4):
        for s in (1, -1):
            n = [Q5(0)] * 4; n[i] = Q5(s); N.append(tuple(n))
    N += list(signs((Q5(Fr(1, 2)),) * 4))
    F = [frozenset(i for i in range(24) if dot(V[i], n) == 1) for n in N]
    assert len(V) == 24 and len(E) == 96 and len(F) == 24 and all(len(f) == 6 for f in F)
    return V, E, F, Q5(2)


def cell120_from_600(V6, C6):
    """120-cell as the dual of the 600-cell: vertices = centres of the 600 tetrahedra; facets = the 20 tetrahedra round
    each 600-cell vertex; edges = tetrahedra sharing a triangle."""
    C6 = list(C6)
    V = [scl(Q5(Fr(1, 4)), tuple(sum((V6[i][k] for i in c), Q5(0)) for k in range(4))) for c in C6]
    E = [(i, j) for i, j in combinations(range(600), 2) if len(C6[i] & C6[j]) == 3]
    F = [frozenset(i for i, c in enumerate(C6) if v in c) for v in range(120)]
    assert len(E) == 1200 and all(len(f) == 20 for f in F)
    e2 = dot(sub(V[E[0][0]], V[E[0][1]]), sub(V[E[0][0]], V[E[0][1]]))
    assert all(dot(sub(V[i], V[j]), sub(V[i], V[j])) == e2 for i, j in E)
    return V, E, F, e2


def polygon_edges(P):
    if len(P) == 3: return [(0, 1), (0, 2), (1, 2)]
    out = []
    for i, j in combinations(range(len(P)), 2):
        u = sub(P[j], P[i]); uu = dot(u, u)
        ws = []
        for k in range(len(P)):
            if k in (i, j): continue
            r = sub(P[k], P[i]); ws.append(sub(r, scl(dot(r, u) / uu, u)))
        if all(dot(a, b).sign() > 0 for a, b in combinations(ws, 2)) or len(ws) == 1: out.append((i, j))
    assert len(out) == len(P)
    return out


def face_kind(P, e2):
    ed = polygon_edges(P)
    L = sorted((dot(sub(P[i], P[j]), sub(P[i], P[j])) / e2 for i, j in ed), key=float)
    n = len(P)
    if n == 3:
        k = len(set(L)); return ("equilateral triangle" if k == 1 else "isosceles triangle" if k == 2 else "scalene triangle"), L
    if n == 4:
        diag = [(i, j) for i, j in combinations(range(4), 2) if (i, j) not in ed]
        D = sorted((dot(sub(P[i], P[j]), sub(P[i], P[j])) / e2 for i, j in diag), key=float)
        if len(set(L)) == 1: return ("square" if D[0] == D[1] else "rhombus"), L
        if D[0] == D[1]:
            # equal diagonals: rectangle or isosceles trapezium
            adj = {i: [b if a == i else a for a, b in ed if i in (a, b)] for i in range(4)}
            opp_equal = all(dot(sub(P[i], P[adj[i][0]]), sub(P[i], P[adj[i][0]])) ==
                            dot(sub(P[adj[i][1]], P[[x for x in range(4) if x not in (i, *adj[i])][0]]),
                                sub(P[adj[i][1]], P[[x for x in range(4) if x not in (i, *adj[i])][0]])) for i in range(4))
            return ("rectangle" if opp_equal else "isosceles trapezium"), L
        return "quadrilateral", L
    return f"{n}-gon" + (" (equal sides)" if len(set(L)) == 1 else ""), L


def section(V, E, F, e2, d, h):
    H = [dot(v, d) for v in V]
    pts, key = [], {}
    def addp(p):
        if p not in key: key[p] = len(pts); pts.append(p)
        return key[p]
    layer = [i for i in range(len(V)) if H[i] == h]
    for i in layer: addp(V[i])
    ratios = {}
    cut = {}
    for a, b in E:
        sa, sb = (H[a] - h).sign(), (H[b] - h).sign()
        if sa * sb < 0:
            lo, hi = (a, b) if H[a] < H[b] else (b, a)   # ratio measured from the endpoint farther from Z
            t = (h - H[lo]) / (H[hi] - H[lo])
            ratios[t] = ratios.get(t, 0) + 1
            cut[(a, b)] = addp(add(V[a], scl((h - H[a]) / (H[b] - H[a]), sub(V[b], V[a]))))
    faces = set(); owners = {}
    for fi, f in enumerate(F):
        s = {key[V[i]] for i in f if H[i] == h}
        s |= {cut[e] for e in cut if e[0] in f and e[1] in f}
        if len(s) >= 3:
            fs = frozenset(s); faces.add(fs); owners.setdefault(fs, []).append(fi)
    fkind = {}
    for fs in faces:
        fkind[fs] = face_kind([pts[i] for i in sorted(fs)], e2)[0]
    kinds, edges = {}, set()
    for f in faces:
        P = [pts[i] for i in sorted(f)]
        k, L = face_kind(P, e2)
        kinds[k] = kinds.get(k, 0) + 1
        for i, j in polygon_edges(P): edges.add(frozenset((sorted(f)[i], sorted(f)[j])))
    lens = {}
    for e in edges:
        i, j = tuple(e); l = dot(sub(pts[i], pts[j]), sub(pts[i], pts[j])) / e2
        lens[l] = lens.get(l, 0) + 1
    V_, E_, F_ = len(pts), len(edges), len(faces)
    if F_: assert V_ - E_ + F_ == 2, (V_, E_, F_)
    R2 = dot(V[0], V[0])
    dist2 = h * h / dot(d, d) / R2
    return dict(layer=len(layer), V=V_, E=E_, F=F_, kinds=kinds, lens=lens, ratios=ratios, dist2=dist2,
                owners=owners, fkind=fkind,
                faces=faces, pts=pts)


def show(name, s):
    k = ", ".join(f"{n} {kk}" for kk, n in sorted(s["kinds"].items()))
    L = ", ".join(f"{l}:{n}" for l, n in sorted(s["lens"].items(), key=lambda x: float(x[0])))
    R = ", ".join(f"{t}:{n}" for t, n in sorted(s["ratios"].items(), key=lambda x: float(x[0])))
    print(f"  {name}: layer {s['layer']}  V {s['V']} E {s['E']} F {s['F']}  [{k}]\n"
          f"      edge^2/e^2 {{{L}}}\n      dist^2/R^2 {s['dist2']}  cut-edge ratios {{{R}}}")


FAILS = []
def check(cond, msg):
    print(("  ok   " if cond else "  FAIL ") + msg)
    if not cond: FAILS.append(msg)


def tip_series(V, E, F, e2, Z):
    d = tuple(sum((V[i][k] for i in Z), Q5(0)) for k in range(4))
    H = sorted(set(dot(v, d) for v in V), key=float, reverse=True)
    return d, H


def main():
    # ---------------- 16-cell (her §§4-5, pp. 5-6, figs 2-5) ----------------
    print("16-cell, cell-first, spaces through A, A_1/4 D', A_1/2 D', A_3/4 D', D' (Definition 1, p. 5)")
    V, E, F, e2 = cell16()
    Z = F[0]; d, H = tip_series(V, E, F, e2, Z)
    hs = [H[0] + (H[-1] - H[0]) * Fr(k, 4) for k in range(5)]
    check(len(H) == 2, "16-cell cell-first has only two vertex layers (Z and the opposite cell), so her quarter-point "
                       "spaces lie between layers")
    S16 = []
    for k, h in enumerate(hs):
        if k in (0, 4):
            print(f"  t={Fr(k,4)}: the cell itself (regular tetrahedron)"); S16.append(None); continue
        s = section(V, E, F, e2, d, h); show(f"t={Fr(k,4)}", s); S16.append(s)
    s = S16[1]
    check(s["kinds"] == {"equilateral triangle": 8, "rectangle": 6}
          and s["lens"] == {Q5(Fr(1, 16)): 12, Q5(Fr(9, 16)): 12},
          "A_1/4 D' (fig. 2/3): 4 triangles side 3/4, 4 triangles side 1/4, 6 rectangles 1/4 x 3/4 (p. 6)")
    tri = {}
    for fs in s["faces"]:
        if len(fs) == 3:
            P = [s["pts"][i] for i in fs]; l = dot(sub(P[0], P[1]), sub(P[0], P[1])) / e2; tri[l] = tri.get(l, 0) + 1
    check(tri == {Q5(Fr(9, 16)): 4, Q5(Fr(1, 16)): 4},
          "A_1/4 D': the four triangles on Z's faces (ABCD', BCDA', CDAB', DABC') all have side 3/4; her p. 6 prints "
          "'1/4' for BCDA', CDAB', DABC' after giving 3/4 for ABCD' ('Similarly'): a misprint for 3/4")
    s = S16[2]
    check(s["kinds"] == {"equilateral triangle": 8, "square": 6} and s["lens"] == {Q5(Fr(1, 4)): 24},
          "A_1/2 D' (fig. 4): cuboctahedron of edge 1/2 (her fig. 4; her text names only the figure)")
    check(S16[3]["kinds"] == S16[1]["kinds"] and S16[3]["lens"] == S16[1]["lens"],
          "A_3/4 D' (fig. 5): same as A_1/4 D' turned over")
    # ---------------- 24-cell (her §§6-7, pp. 6-8, figs 6-8) ----------------
    print("24-cell, cell-first")
    V, E, F, e2 = cell24()
    Z = F[0]; d, H = tip_series(V, E, F, e2, Z)
    print("  vertex-layer heights:", H, " sizes:", [sum(1 for v in V if dot(v, d) == h) for h in H])
    check([sum(1 for v in V if dot(v, d) == h) for h in H] == [6, 12, 6], "24-cell cell-first layers 6, 12, 6")
    cuts = [("S (Z)", H[0]), ("S1 midpoint of A(AC)", (H[0] + H[1]) / 2), ("S2 through (AC)", H[1]),
            ("S3 midpoint of (AC)A'", (H[1] + H[2]) / 2), ("S4 (opposite cell)", H[2])]
    S24 = {}
    for nm, h in cuts:
        if h in (H[0], H[2]): print(f"  {nm}: the cell itself (regular octahedron)"); continue
        s = section(V, E, F, e2, d, h); show(nm, s); S24[nm] = s
    s = S24["S1 midpoint of A(AC)"]
    check(s["kinds"] == {"6-gon (equal sides)": 8, "square": 6} and s["lens"] == {Q5(Fr(1, 4)): 36},
          "S1 (fig. 7): 8 regular hexagons and 6 squares, side half the edge (p. 7)")
    check(s["dist2"] == Fr(1, 8), "S1 lies at distance^2 1/8 R^2 from the centre")
    s = S24["S2 through (AC)"]
    check(s["kinds"] == {"equilateral triangle": 8, "square": 6} and s["lens"] == {Q5(1): 24} and s["dist2"] == 0,
          "S2 (fig. 8): 8 triangles and 6 squares, sides equal to the edge; it is the central section (p. 8)")
    check(S24["S3 midpoint of (AC)A'"]["kinds"] == S24["S1 midpoint of A(AC)"]["kinds"],
          "S3: 'like the section by S1' (p. 8)")
    # ---------------- 600-cell (her §§9-17, pp. 8-14, diagrams I-VII) ----------------
    print("600-cell, cell-first")
    V, E, C, e2 = cell600()
    Z = next(iter(C)); d, H = tip_series(V, E, C, e2, Z)
    sizes = [sum(1 for v in V if dot(v, d) == h) for h in H]
    print("  vertex-layer sizes from Z:", sizes)
    # her layers: Z = ABCD (4); §10 A'B'C'D' (4); §11 (AB)...(CD) (6); §12 12 points; §13 12; §14 12;
    # §15 the 4 points alpha'..delta'? (4); §16 (A beta)...(D gamma) (12, central)
    her = [4, 4, 6, 12, 12, 12, 4, 12]
    check(sizes[:8] == her and sizes[8:] == her[:-1][::-1], "layer sizes 4,4,6,12,12,12,4,12 then mirrored "
          "(her §§10-16 vertex lists, pp. 9-14; 'repeated in reverse order', p. 14)")
    S6 = []
    names = ["Z (ABCD)", "§10 diag I", "§11 diag II", "§12 diag III", "§13 diag IV", "§14 diag V", "§15 diag VI",
             "§16 diag VII (central)"]
    for k in range(8):
        if k == 0: print("  Z: the cell itself"); S6.append(None); continue
        s = section(V, E, C, e2, d, H[k]); show(names[k], s); S6.append(s)
    # #63 atlas600.json cell-first corner cuts, from the tip inwards: (V, E, F, faces)
    atlas63 = [(4, 6, 4, {3: 4}), (28, 78, 52, {3: 52}), (42, 120, 80, {3: 80}), (48, 138, 92, {3: 92}),
               (72, 198, 128, {3: 116, 4: 12}), (84, 234, 152, {3: 140, 4: 12}), (124, 324, 202, {3: 160, 4: 42}),
               (84, 240, 158, {3: 152, 4: 6})]
    for k in range(1, 8):
        s = S6[k]; byn = {}
        for kk, n in s["kinds"].items():
            m = 3 if "triangle" in kk else 4
            byn[m] = byn.get(m, 0) + n
        check((s["V"], s["E"], s["F"], byn) == atlas63[k], f"{names[k]} equals #63 atlas600.json cell-first cut {k}")
    s = S6[1]
    # §10 (p. 10): 4 equilateral triangles pqr in tetrahedral position; isosceles prs on their sides; isosceles sD'..;
    # 'arranged in pairs with a common side'; four congruent regions joined by triangles.
    check(s["kinds"].get("equilateral triangle", 0) == 4, "§10: exactly 4 equilateral triangles (pqr) (p. 10)")
    # cells by layer span and colours (her §17, p. 14)
    lay = {}
    for i, v in enumerate(V): lay[i] = H.index(dot(v, d))
    span = {}
    for c in C:
        key = tuple(sorted(lay[i] for i in c)); span[key] = span.get(key, 0) + 1
    # symmetry group of Z: linear maps permuting Z's vertices that preserve V
    Zl = sorted(Z); Vset = {v: i for i, v in enumerate(V)}
    def solve(Bm, Tm):  # M with M*B_col = T_col: M = T B^-1
        n = 4; A = [list(Bm[i]) + [Q5(1) if r == i else Q5(0) for r in range(4)] for i in range(4)]
        for col in range(n):
            piv = next(r for r in range(col, n) if not A[r][col] == 0); A[col], A[piv] = A[piv], A[col]
            p = A[col][col]; A[col] = [x / p for x in A[col]]
            for r in range(n):
                if r != col and not A[r][col] == 0:
                    f = A[r][col]; A[r] = [x - f * y for x, y in zip(A[r], A[col])]
        Binv = [row[4:] for row in A]  # B^-1, B = rows of the source vectors; row vectors map v -> v M, M = B^-1 T
        MT = [[sum((Binv[i][k] * Tm[k][j] for k in range(4)), Q5(0)) for j in range(4)] for i in range(4)]
        return MT
    G = []
    for p in permutations(range(4)):
        MT = solve([V[i] for i in Zl], [V[Zl[p[i]]] for i in range(4)])
        img = [tuple(sum((v[k] * MT[k][j] for k in range(4)), Q5(0)) for j in range(4)) for v in V]
        if all(w in Vset for w in img): G.append([Vset[w] for w in img])
    check(len(G) == 24, "the symmetry group of Z inside the 600-cell has order 24")
    neg = [Vset[tuple(-x for x in v)] for v in V]
    def orbits(group):
        seen, orbs = set(), []
        for c in C:
            if c in seen: continue
            o = {frozenset(g[i] for i in c) for g in group}
            seen |= o; orbs.append(o)
        return orbs
    O24 = orbits(G)
    G48 = G + [[neg[g[i]] for i in range(120)] for g in G]
    O48 = orbits(G48)
    print("  orbits under the order-24 group:", len(O24), sorted(len(o) for o in O24))
    print("  orbits under the order-48 group (with central inversion):", len(O48), sorted(len(o) for o in O48))
    check(len(O24) == len(span) == 45, "the 45 orbits of cells under Z's group are exactly the 45 layer-span classes")
    check(sum(n for t, n in span.items() if n in (1, 4)) == 42,
          "cells with a 3-fold axis along d (orbits of size 1 and 4): 42 = her L + L' (21 each)")
    check([t for t, n in span.items() if n == 6] == [(5, 5, 9, 9)], "the only orbit of 6 cells is (5,5,9,9): her Z = 6")
    sp_of = [tuple(sorted(lay[i] for i in c)) for c in C]
    mir = lambda t: tuple(sorted(14 - x for x in t))
    # faces of each section by the span class of the cell(s) cutting them
    crossing, layerf = {}, {}
    for k in range(1, 8):
        s = S6[k]; one, two = {}, {}
        for fs, own in s["owners"].items():
            if len(own) == 1:
                key_ = (sp_of[own[0]], s["fkind"][fs]); one[key_] = one.get(key_, 0) + 1
            else:
                assert len(own) == 2
                key_ = tuple(sorted(sp_of[o] for o in own)); two[key_] = two.get(key_, 0) + 1
        crossing[k] = {t for t, _ in one}; layerf[k] = list(two)
        print(f"  section {k} ({names[k]}): faces by span class:")
        for (t, kk), n in sorted(one.items()): print(f"      {t} {kk}: {n}")
        for t, n in sorted(two.items()): print(f"      face in the cutting space, shared by {t[0]} and {t[1]}: {n}")
    # her colour letters as read on plates III and IV (diagrams I-VII), and her §17 totals (p. 14)
    seen = {1: {"L'", "M'", "N", "M"}, 2: {"L'", "M'", "N", "Y", "X", "L"}, 3: {"L'", "M'", "N", "M", "Y", "X", "L"},
            4: {"L'", "M'", "N", "M", "Y", "X", "L", "P", "S"},
            5: {"M", "N", "Y", "X", "P", "S", "L'", "R", "T", "L"},
            6: {"M", "N", "Y", "X", "P", "R'", "N'", "M'", "Z", "R", "T", "L"},
            7: {"M'", "Z", "M", "N", "N'", "R'", "T'", "L'", "R", "T", "L"}}
    total = {"L": 21, "M": 60, "N": 72, "P": 24, "R": 24, "S": 12, "T": 12, "X": 48, "Y": 96, "Z": 6}
    for c_ in "LMNPRST": total[c_ + "'"] = total[c_]
    check(sum(total.values()) == 600, "§17 total: 42+120+144+96+48+48+96+6 = 600")
    size = dict(span)
    first = lambda t: min([k for k in range(1, 8) if t in crossing[k] or mir(t) in crossing[k]
                           or any(t in lf or mir(t) in lf for lf in layerf[k])] or [99])
    pairs = sorted({min(t, mir(t)) for t in span}, key=lambda t: (first(t), t))
    acc = lambda c_: c_[:-1] if c_.endswith("'") else (c_ + "'" if c_ in "LMNPRST" else c_)

    dom = {}
    for t in pairs:
        m = mir(t)
        opts = ["Z", "X", "Y"] if t == m else ["X", "Y"] + [c_ + a for c_ in "LMNPRST" for a in ("", "'")]
        keep = []
        for c_ in opts:
            cm = c_ if t == m else acc(c_)
            if any((t in crossing[k] and c_ not in seen[k]) or (m in crossing[k] and cm not in seen[k])
                   for k in range(1, 8)): continue
            if size[t] > total[c_]: continue
            keep.append(c_)
        dom[t] = keep
    print("  colour options per span class after the letters of diagrams I-VII:")
    for t in pairs: print(f"      {t} / {mir(t)} ({size[t]} each): {dom[t]}")

    def solve_colours(complete):
        sols = []; col = {}; tot = {c_: 0 for c_ in total}
        def ok_section(k):
            if any(t not in col for t in crossing[k]) or any(t not in col for lf in layerf[k] for t in lf): return True
            have = {col[t] for t in crossing[k]}
            if not have <= seen[k]: return False
            if not all(any(col[t] in seen[k] for t in lf) for lf in layerf[k]): return False
            if complete and not seen[k] <= have | {col[t] for lf in layerf[k] for t in lf}: return False
            return True
        def rec(i):
            if i == len(pairs):
                if all(tot[c_] == total[c_] for c_ in total): sols.append(dict(col))
                return
            t = pairs[i]; m = mir(t)
            for c_ in dom[t]:
                col[t] = c_; col[m] = c_ if t == m else acc(c_)
                add_ = {}
                for u in ({t} if t == m else {t, m}): add_[col[u]] = add_.get(col[u], 0) + size[u]
                if all(tot[x] + n <= total[x] for x, n in add_.items()):
                    for x, n in add_.items(): tot[x] += n
                    if all(ok_section(k) for k in range(1, 8)): rec(i + 1)
                    for x, n in add_.items(): tot[x] -= n
                col.pop(t, None); col.pop(m, None)
        rec(0)
        return sols
    sols = solve_colours(True)
    print(f"  colourings of the 45 span classes agreeing with her letters (diagrams I-VII) and §17 totals: {len(sols)}")
    for sol in sols[:6]:
        print("   ", " ".join(f"{''.join(map(lambda x: format(x, 'x'), t))}={sol[t]}" for t in sorted(sol)))
    fixed = {t: sols[0][t] for t in sols[0] if all(so[t] == sols[0][t] for so in sols)} if sols else {}
    free = sorted(t for t in span if t not in fixed)
    print(f"  span classes with the same colour in every agreeing colouring: {len(fixed)} of 45; open: {free}")
    check(len(sols) >= 1, "§17: some colouring of the 600 cells by span class agrees with her letters on diagrams I-VII "
                          "and with every total of her table")
    for t in free:
        if t <= mir(t): print(f"      open: {t} -> {sorted({so[t] for so in sols})}")
    exp_free = {(0, 0, 0, 0), (0, 0, 0, 1), (2, 3, 3, 5), (2, 4, 5, 5), (3, 4, 5, 7), (3, 5, 6, 7), (4, 5, 7, 9),
                (4, 7, 8, 9)}
    check(len(sols) == 32 and len(fixed) == 29 and {min(t, mir(t)) for t in free} == exp_free,
          "§17: 32 agreeing colourings; 29 of the 45 classes forced; open: the unseen classes (0,0,0,0), (0,0,0,1) "
          "(L or L'), and three swaps of equal-size classes seen in the same diagrams: M/M' on (2,3,3,5)/(2,4,5,5), "
          "P/Y on (3,4,5,7)/(3,5,6,7), N/R on (4,5,7,9)/(4,7,8,9)")
    LL = {t for t in span if all(so[t] in ("L", "L'") for so in sols)}
    check(LL == {t for t, n in span.items() if n in (1, 4)} and all(so[(5, 5, 9, 9)] == "Z" for so in sols),
          "in every agreeing colouring L and L' are exactly the 3-fold-axis cells, and Z the six (5,5,9,9) cells")
    # her named division ratios (Definition 1, p. 5: X_r Y is the point at r times XY from X), read from the vertex
    # lists pp. 15-21 with her endpoints' layers (layer index from Z: 0 ABCD, 1 A', 2 (AB), 3 (A_B), 4 (A'_B),
    # 5 (A^2B), 6 A_1, 7 (A beta), 8 alpha_1, 9 (alpha^2 beta), 10 (alpha'_beta), ... )
    def r(x, y, k):
        assert any({lay[i], lay[j]} == {x, y} for i, j in E), (x, y)
        return (H[x] - H[k]) / (H[x] - H[y])
    named = {"a": [r(2, 0, 1), r(5, 7, 6), r(5, 10, 7)],            # (AB)_a B §10; (A²B)_a(Aδ) VI; (A²B)_a(α'_β) VII
             "c": [r(1, 4, 2), r(6, 3, 5), r(5, 9, 6)],             # A'_c(A'_B) II; (A_1)_c(A_B) V; (A²B)_c(γ²δ) VI
             "f": [r(2, 5, 3), r(5, 2, 4), r(6, 10, 7)],            # (AB)_f(A²B) III; (A²B)_f(AB) IV; (A_1)_f(α'_β) VII
             "h": [r(4, 9, 5), r(7, 3, 6)],                         # (A'_B)_h(α²β) V; (Aβ)_h(A_B) VI
             "m": [r(5, 10, 6)], "n": [r(4, 8, 6)],                 # (A²B)_m(α'_β) VI; (A'_B)_n α_1 VI
             "1/2": [r(1, 4, 3), r(3, 6, 4)]}                       # A'_1/2(A'_B) III; (A_B)_1/2 A_1 IV
    for nm, vals in named.items():
        print(f"      her {nm}: {vals}")
    check(all(len(set(v)) == 1 for v in named.values()), "each named ratio has one exact value wherever she uses it")
    check(named["1/2"][0] == Fr(1, 2), "her points A'_1/2(A'_B) etc. are exact midpoints")
    vals = {nm: v[0] for nm, v in named.items()}
    check(vals["a"] == Q5(Fr(3, 2), Fr(-1, 2)) and vals["c"] == Q5(Fr(3, 4), Fr(-1, 4))
          and vals["f"] == Q5(Fr(1, 2), Fr(-1, 10)) and vals["h"] == Q5(-2, 1)
          and vals["m"] == Q5(Fr(7, 2), Fr(-3, 2)) and vals["n"] == Q5(0, Fr(1, 5)),
          "a = (3-√5)/2 = φ^-2, c = (3-√5)/4 = φ^-2/2, f = (5-√5)/10 = 1/(φ√5), h = √5-2 = φ^-3, "
          "m = (7-3√5)/2 = φ^-4, n = √5/5 = 1/√5 (each from her named endpoints)")
    # her counts of points per ratio in each diagram's vertex list (pp. 15-21) against the exact cut-edge ratios
    her_counts = {1: {"a": 24}, 2: {"a": 24, "c": 12}, 3: {"f": 12, "a": 12, "1/2": 12},
                  4: {"1/2": 12, "a": 36, "f": 12}, 5: {"c": 12, "a": 36, "h": 12, "f": 12},
                  6: {"a": 60, "m": 12, "h": 12, "c": 24, "n": 12}, 7: {"f": 24, "a": 24, "1/2": 24}}
    her_layer = {1: 4, 2: 6, 3: 12, 4: 12, 5: 12, 6: 4, 7: 12}
    for k in range(1, 8):
        got = {}
        for t, n in S6[k]["ratios"].items():
            nm = next((x for x, v in vals.items() if t == v or t == 1 - v), "?")
            got[nm] = got.get(nm, 0) + n
        check(got == her_counts[k] and S6[k]["layer"] == her_layer[k] and
              S6[k]["V"] == her_layer[k] + sum(her_counts[k].values()),
              f"diagram {['', 'I', 'II', 'III', 'IV', 'V', 'VI', 'VII'][k]}: {her_layer[k]} vertices + points by ratio "
              f"{her_counts[k]} = {S6[k]['V']} section vertices")
    # ---------------- 120-cell (her §8, p. 8, diagrams VIII-XIV, plate V) ----------------
    print("120-cell, cell-first (dual of the 600-cell above)")
    V2, E2, F2, e22 = cell120_from_600(V, C)
    Z2 = F2[0]; d2, H2 = tip_series(V2, E2, F2, e22, Z2)
    sizes2 = [sum(1 for v in V2 if dot(v, d2) == h) for h in H2]
    print("  vertex-layer sizes from Z:", sizes2, " number of layers:", len(H2))
    atlas65 = [(20, 30, 12, {5: 12}), (20, 30, 12, {5: 12}), (30, 60, 32, {3: 20, 5: 12}), (60, 90, 32, {5: 12, 6: 20}),
               (60, 90, 32, {5: 12, 6: 20}), (60, 120, 62, {3: 20, 4: 30, 5: 12}), (80, 120, 42, {5: 12, 6: 30}),
               (80, 120, 42, {5: 12, 6: 30})]
    S12 = []
    for k in range(8):
        s = section(V2, E2, F2, e22, d2, H2[k]) if k else None
        if k == 0:
            S12.append(None); print("  layer 0: the cell Z itself (regular dodecahedron, edge 1)"); continue
        show(f"layer {k}", s); S12.append(s)
        byn = {}
        sig = {}
        for fs in s["faces"]:
            P = [s["pts"][i] for i in sorted(fs)]
            byn[len(P)] = byn.get(len(P), 0) + 1
            ed = polygon_edges(P)
            L = tuple(sorted((dot(sub(P[i], P[j]), sub(P[i], P[j])) / e22 for i, j in ed), key=float))
            sig[(len(P), L)] = sig.get((len(P), L), 0) + 1
        for (n, L), c_ in sorted(sig.items(), key=lambda x: (x[0][0], [float(y) for y in x[0][1]])):
            print(f"      {c_} x {n}-gon, sides^2/e^2 {list(L)}")
        check((s["V"], s["E"], s["F"], byn) == atlas65[k], f"120-cell layer {k} equals #65 atlas120.json cell-first cut")
    return dict(S16=S16, S24=S24, S6=S6, S12=S12, span=span, sols=sols)


if __name__ == "__main__":
    R = main()
    print("FINAL ok" if not FAILS else f"FINAL FAIL ({len(FAILS)} failed)")
