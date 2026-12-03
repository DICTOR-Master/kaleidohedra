# Is the star a general law? (DICTO 3 Dec: "ok go ahead with both"; decision 1.) With Claude (Anthropic). Exact (Fractions).
# Construction for ANY face-to-face honeycomb of convex cells with centres Z (vertex average): each cell is cut into tetrahedra
# (Z, face) for a triangular face, (Z, F, a, b) for each edge ab of a larger face with centre F; each tetrahedron keeps its corner Z
# and loses its three outer corners at 1/3 (the DICTO Heptahedra rule). The corners cut at one point v gather into the star at v.
# Checked per star: (A) SOLID: every corner face through v is shared by exactly two corners, every other face by one (so the star
# is a solid neighbourhood of v and its surface is the outer faces); (B) VACUUS: each outer face is the 1/3 copy (centre v) of the
# face of its tetrahedron opposite v; it is a Vacuus fin when that face is (cell centre, cell edge); fraction reported; (C) ATOMIC:
# the star's corner points = v + 1/3 (cell centres, face centres, cell vertices) round v; for honeycomb vertices, whether the cell
# centres are exactly the vertices of v's Voronoi cell among the honeycomb's vertices.
# Honeycombs: tetrahedral-octahedral (control: reproduces 3 Dec), cubic, bitruncated cubic (truncated octahedra = permutahedra),
# rhombic dodecahedral. NEGATIVE control: one cell removed -> (A) fails.
import itertools
from fractions import Fraction as Fr
from collections import Counter
H = Fr(1, 2)
def V(*a): return tuple(Fr(x) for x in a)
def add(p, q): return tuple(x + y for x, y in zip(p, q))
def sub(p, q): return tuple(x - y for x, y in zip(p, q))
def dot(p, q): return sum(x * y for x, y in zip(p, q))
def cross(a, b): return (a[1]*b[2] - a[2]*b[1], a[2]*b[0] - a[0]*b[2], a[0]*b[1] - a[1]*b[0])
def avg(P): P = list(P); return tuple(sum(p[i] for p in P) / len(P) for i in range(3))
def faces_of(cell):
    pts = list(cell); planes = {}
    for a, b, c in itertools.combinations(range(len(pts)), 3):
        n = cross(sub(pts[b], pts[a]), sub(pts[c], pts[a]))
        if n == (0, 0, 0): continue
        s = [dot(n, sub(p, pts[a])) for p in pts]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            on = frozenset(p for p, x in zip(pts, s) if x == 0); planes[on] = 1
    F = list(planes)
    edges = set()
    for f in F:
        for a, b in itertools.combinations(f, 2):
            if sum(1 for g in F if a in g and b in g) >= 2: edges.add(frozenset((a, b)))
    return F, edges
def honeycomb(name, R=3):
    rng = range(-R, R + 1); cells = []
    if name == 'tet-oct':
        for c in itertools.product(rng, repeat=3):
            if sum(c) % 2: cells.append(frozenset(add(V(*c), e) for e in [V(*s) for i in range(3) for s in ([1 if j == i else 0 for j in range(3)], [-1 if j == i else 0 for j in range(3)])]))
        for c in itertools.product(rng, repeat=3):
            cc = V(c[0] + H, c[1] + H, c[2] + H)
            vs = [add(cc, V(*s)) for s in itertools.product((-H, H), repeat=3)]
            cells.append(frozenset(v for v in vs if sum(v) % 2 == 0))
    elif name == 'cubic':
        for c in itertools.product(rng, repeat=3):
            cc = V(c[0] + H, c[1] + H, c[2] + H); cells.append(frozenset(add(cc, V(*s)) for s in itertools.product((-H, H), repeat=3)))
    elif name == 'bitruncated cubic':
        T = {tuple(s * x for s, x in zip(sg, p)) for p in itertools.permutations((0, 1, 2)) for sg in itertools.product((1, -1), repeat=3)}
        for c in itertools.product(range(-2, 3), repeat=3):
            for o in ((0, 0, 0), (2, 2, 2)):
                cc = V(*(4 * x + y for x, y in zip(c, o))); cells.append(frozenset(add(cc, V(*t)) for t in T))
    elif name == 'rhombic dodecahedral':
        T = [V(*s) for i in range(3) for s in ([1 if j == i else 0 for j in range(3)], [-1 if j == i else 0 for j in range(3)])] + [V(*s) for s in itertools.product((-H, H), repeat=3)]
        for c in itertools.product(rng, repeat=3):
            if sum(c) % 2 == 0: cells.append(frozenset(add(V(*c), t) for t in T))
    return cells
def tets(cells, near, rad2):
    out = []
    for cell in cells:
        Z = avg(cell)
        if dot(sub(Z, near), sub(Z, near)) > rad2: continue
        F, E = faces_of(cell)
        for f in F:
            if len(f) == 3: out.append((Z, None, tuple(f), cell, E))
            else:
                Fc = avg(f)
                for e in E:
                    if e <= f: a, b = tuple(e); out.append((Z, Fc, (Fc, a, b), cell, E))
    return out
def star(T, v):
    corners = []
    for Z, Fc, outer, cell, E in T:
        if v not in outer: continue
        others = [w for w in outer if w != v]
        pts = [v] + [add(v, tuple((w[i] - v[i]) / 3 for i in range(3))) for w in [Z] + others]
        fin = Fc is None or (v == Fc)   # opposite face = (Z, two outer points): a fin iff those two form a cell edge
        fin = frozenset(others) in E
        corners.append((pts, Z, others, fin))
    return corners
def check(corners, v):
    fc = Counter()
    for pts, *_ in corners:
        for t in itertools.combinations(pts, 3): fc[frozenset(t)] += 1
    solid = all((fc[t] == 2) if v in t else (fc[t] == 1) for t in fc)
    fins = sum(1 for *_, f in corners if f)
    P = {p for pts, *_ in corners for p in pts}
    return solid, fins, P
def voronoi(cells, X, rad2=5):
    verts = {p for c in cells for p in c if 0 < dot(sub(p, X), sub(p, X)) <= rad2}
    nb = [sub(p, X) for p in verts]; out = set()
    for a, b, c in itertools.combinations(nb, 3):
        M = [list(a), list(b), list(c)]; rhs = [dot(a, a) / 2, dot(b, b) / 2, dot(c, c) / 2]
        A = [r + [x] for r, x in zip(M, rhs)]
        try:
            for i in range(3):
                piv = next(j for j in range(i, 3) if A[j][i] != 0); A[i], A[piv] = A[piv], A[i]
                for j in range(3):
                    if j != i and A[j][i] != 0: f = A[j][i] / A[i][i]; A[j] = [x - f * y for x, y in zip(A[j], A[i])]
        except StopIteration: continue
        p = tuple(A[i][3] / A[i][i] for i in range(3))
        if all(dot(n, p) <= dot(n, n) / 2 for n in nb): out.add(add(p, X))
    return out
OK = True
CASES = [('tet-oct', V(0, 0, 0), 'vertex'), ('cubic', V(0, 0, 0), 'vertex'), ('cubic', V(H, H, 0), 'face centre'),
         ('bitruncated cubic', V(0, 1, 2), 'vertex'), ('bitruncated cubic', V(0, 0, 2), 'square centre'), ('bitruncated cubic', V(1, 1, 1), 'hexagon centre'),
         ('rhombic dodecahedral', V(H, H, H), '3-fold vertex'), ('rhombic dodecahedral', V(1, 0, 0), '4-fold vertex'), ('rhombic dodecahedral', V(H, H, 0), 'rhombus centre')]
cache = {}
for name, v, kind in CASES:
    if name not in cache: cache[name] = honeycomb(name)
    cells = cache[name]; T = tets(cells, v, Fr(30))
    C = star(T, v); solid, fins, P = check(C, v)
    cen = {t[0] for t in T if v in t[2]}                  # centres of the cells whose tetrahedra meet v
    vcen = {avg(c) for c in cells if v in c}
    third = lambda S: {add(v, tuple((w[i] - v[i]) / 3 for i in range(3))) for w in S}
    fcs = {Z for Z in [None]}
    fcen = {t[1] for t in T if t[1] is not None and v in t[2]}
    vtx = {w for t in T if v in t[2] for w in t[2] if w != v and w not in fcen}
    cats = {'cell centres': len(third(cen) & P), 'face centres': len(third(fcen) & P), 'cell vertices': len(third(vtx) & P)}
    allcat = P == ({v} | third(cen) | third(fcen) | third(vtx))
    line = f"{name}, {kind} {tuple(map(str, v))}: {len(C)} corners; (A) solid {solid}; (B) outer faces that are 1/3 Vacuus fins {fins}/{len(C)}; (C) corner points = v + 1/3 of {cats}: {allcat}"
    if 'vertex' in kind:
        vor = voronoi(cells, v); line += f"; cell centres = Voronoi vertices of v ({len(vor)}): {vcen == vor}"
    print(line, flush=True)
    OK &= solid and allcat
    if name == 'tet-oct': OK &= fins == len(C) == 48 and cen == voronoi(cells, v)
# NEGATIVE: one cell removed at the tet-oct vertex
cells = [c for c in cache['tet-oct'] if not (V(0, 0, 0) in c and len(c) == 4)][:]
first = next(c for c in cache['tet-oct'] if V(0, 0, 0) in c and len(c) == 4)
cells = [c for c in cache['tet-oct'] if c != first]
solid, *_ = check(star(tets(cells, V(0, 0, 0), Fr(30)), V(0, 0, 0)), V(0, 0, 0))
print(f"NEGATIVE one tetrahedron removed: solid {solid}")
OK &= not solid
print('FINAL ok' if OK else 'FINAL FAIL')
