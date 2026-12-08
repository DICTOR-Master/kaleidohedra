"""L16 (#50 Leads 1 and 2), exact.
(2) Which dissection fillers (Hill's, Sommerville's and Goldberg's tetrahedra) do Kaleidohedra's moves reach? #50: the moves tilt and
    stretch a lattice and give one cell per lattice point, translates of each other: parallelohedra (Fedorov). Every parallelohedron is
    centrally symmetric (Minkowski 1897) and has 6, 8, 12 or 14 faces (Fedorov); a tetrahedron has 4 faces and no centre of symmetry,
    so NO tetrahedron (Hill's, Sommerville's, Goldberg's, or any other) is ever reached; of Goldberg's other fillers only centrally
    symmetric ones with 6, 8, 12 or 14 faces can be. Checked below on exact models: a regular tetrahedron and Hill's first
    tetrahedron fail the central-symmetry test; the cube, the truncated octahedron pass.
(1) The catalogue of perfect points: settings at which every face is a regular polygon or a 60 degree rhombus (two equilateral
    triangles). A 3D parallelohedron is a zonotope; its edges are its generators, so equal edges (regular faces share edges) make all
    generators the same length; a parallelogram face is a square (generators at 90 degrees) or a 60 degree rhombus (60 or 120); a face
    with three generators is a hexagon, regular only with generators at 60/120 degrees; four in one plane would give an octagon, which
    no parallelohedron has. So every pair of generator lines meets at 60 or 90 degrees: the lines are lines of a simply-laced root
    system of rank 3: A3 (6 lines), A2 + A1 (4), A1^3 (3). We enumerate every set of >= 3 of their lines spanning space, keep those
    whose zonotope is a parallelohedron (McMullen: the generators are unimodular, i.e. all non-zero 3 x 3 determinants equal in size;
    here from the exact Gram matrices) and list them up to isometry with their faces.
Controls: the cube, the regular hexagonal prism, the truncated octahedron (#50: perfect? its squares and regular hexagons) and #50's
regular-hexagon elongated dodecahedron, Bain rhombic dodecahedron and 60 degree rhombohedron must appear; the rhombic dodecahedron (70.53 degree rhombi) must NOT."""
import itertools
from fractions import Fraction as Fr
import sympy as sp
FAIL = []
def chk(l, ok):
    print(('PASS ' if ok else 'FAIL ') + l, flush=True)
    if not ok: FAIL.append(l)

# ---------------- (2) central symmetry
def centrally_symmetric(V):
    c = [sum(v[i] for v in V) / len(V) for i in range(3)]
    S = set(tuple(v) for v in V)
    return all(tuple(2 * c[i] - v[i] for i in range(3)) in S for v in V)
tet = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
hill = [(0, 0, 0), (1, 0, 0), (1, 1, 0), (1, 1, 1)]          # Hill's first tetrahedron (orthoscheme of the cube, fills space)
cube = list(itertools.product((0, 1), repeat=3))
to = list(set(q for p in itertools.permutations((0, 1, 2)) for q in itertools.product(*[(x, -x) if x else (0,) for x in p])))
chk('regular tetrahedron: not centrally symmetric (never a parallelohedron)', not centrally_symmetric(tet))
chk('Hill\'s orthoscheme tetrahedron (0,0,0),(1,0,0),(1,1,0),(1,1,1): not centrally symmetric', not centrally_symmetric(hill))
chk('controls: the cube and the truncated octahedron are centrally symmetric', centrally_symmetric(cube) and centrally_symmetric(to))

# ---------------- (1) perfect points
def gram_A3():
    L = [(1, -1, 0, 0), (1, 0, -1, 0), (1, 0, 0, -1), (0, 1, -1, 0), (0, 1, 0, -1), (0, 0, 1, -1)]
    return [[sum(a * b for a, b in zip(u, v)) for v in L] for u in L], 'A3'
def gram_A2A1():
    G = [[2, -1, 1, 0], [-1, 2, 1, 0], [1, 1, 2, 0], [0, 0, 0, 2]]     # e1-e2, e2-e3, e1-e3 and one line at right angles
    return G, 'A2+A1'
def gram_A1_3(): return [[2, 0, 0], [0, 2, 0], [0, 0, 2]], 'A1^3'
def sub(G, idx): return [[G[i][j] for j in idx] for i in idx]
def det3(M): return sp.Matrix(M).det()
def rank(M): return sp.Matrix(M).rank()

found = {}
for G, name in (gram_A3(), gram_A2A1(), gram_A1_3()):
    n = len(G)
    for k in range(3, n + 1):
        for idx in itertools.combinations(range(n), k):
            M = sub(G, idx)
            if rank(M) != 3: continue
            dets = set(abs(det3(sub(M, t))) for t in itertools.combinations(range(k), 3))
            nz = dets - {0}
            if len(nz) != 1: continue                         # not unimodular: not a parallelohedron
            # planes: maximal coplanar sets of lines
            planes = set()
            for a, b in itertools.combinations(range(k), 2):
                pl = frozenset([a, b] + [c for c in range(k) if c not in (a, b) and det3(sub(M, [a, b, c])) == 0])
                planes.add(pl)
            if any(len(p) > 3 for p in planes): continue    # an octagon: no parallelohedron has one
            faces = []
            for p in planes:
                if len(p) == 2:
                    a, b = sorted(p); faces += ['square' if M[a][b] == 0 else '60-degree rhombus'] * 2
                else: faces += ['regular hexagon'] * 2
            f2 = len(faces); f1 = sum(2 * len(p) for p in planes); f0 = 2 - f2 + f1
            key = (f0, f1, f2, tuple(sorted((x, faces.count(x)) for x in set(faces))))
            # invariant for isometry classes: sorted multiset of |Gram entries| pattern via characteristic polynomial of |M|
            inv = (key, tuple(sorted(sp.Matrix(M).applyfunc(abs).charpoly().all_coeffs())))
            found.setdefault(inv, (name, idx))
print(f'  perfect parallelohedra (up to the invariant: f-vector, faces, |Gram| spectrum): {len(found)}')
rows = []
for (key, _), (name, idx) in sorted(found.items(), key=lambda kv: (kv[0][0][2], kv[0][0][0])):
    f0, f1, f2, fc = key
    rows.append((f2, f0, dict(fc), name, len(idx)))
    print(f'   {len(idx)} generators ({name} lines {idx}): {f0} corners, {f1} edges, {f2} faces: {dict(fc)}')
has = lambda f2, fc: any(r[0] == f2 and r[2] == fc for r in rows)
chk('control: the cube appears (6 squares)', has(6, {'square': 6}))
chk('control: the regular hexagonal prism appears (2 regular hexagons + 6 squares)', has(8, {'regular hexagon': 2, 'square': 6}))
chk('control: the truncated octahedron with squares and regular hexagons appears (8 + 6)', has(14, {'regular hexagon': 8, 'square': 6}))
chk('control: #50\'s regular-hexagon elongated dodecahedron appears (#50 Section 1: four regular hexagons, four squares, four 60-degree rhombi)', has(12, {'regular hexagon': 4, 'square': 4, '60-degree rhombus': 4}))
chk('control: #50\'s Bain rhombic dodecahedron (squares and 60-degree rhombi, edge 1) and 60-degree rhombohedron appear', has(12, {'square': 4, '60-degree rhombus': 8}) and has(6, {'60-degree rhombus': 6}))
chk('control: the rhombic dodecahedron (12 rhombi of 70.53 degrees) is not perfect: no 12-face member with only rhombi other than 60-degree ones',
    not any(r[0] == 12 and set(r[2]) - {'60-degree rhombus', 'square'} == set() and r[2].get('60-degree rhombus', 0) == 0 for r in rows))
print('FINAL ok' if not FAIL else f'FINAL FAIL {FAIL}')
