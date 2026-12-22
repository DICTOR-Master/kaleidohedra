"""Part IV (23 Dec 2026): Federico numbers checked from the solid. P. J. Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975)
469-481, Table I gives for each octahedron its face formula, vertex formula, the order of the automorphism group of its graph
("Symmetry"; blank = not symmetrical, order 1) and its "Complexity", "the number of spanning trees of the graph". All four are computed
here from the exact solid's edge graph (automorphisms by backtracking, spanning trees by the matrix-tree theorem in exact integers), and
the Federico number is the table row that matches all four. FED holds the rows of Table I with the face formulas that occur for the
pieces checked (transcribed from Federico's pages 470-472, 23 Dec 2026). With Claude (Anthropic)."""
from fractions import Fraction as Fr
from collections import Counter
import itertools
# number: (faces, vertices, symmetry, complexity)
FED = {50: ('3113', '(12)', 2, 6320), 54: ('2060', '(12)', 24, 8100),
       74: ('2042', '1(10)', 4, 4680), 75: ('2042', '1(10)', 1, 4446),
       103: ('2024', '28', 2, 2622), 104: ('2024', '28', 1, 2592), 105: ('2024', '28', 2, 2562), 106: ('2024', '28', 1, 2601),
       45: ('20042', '(12)', 4, 6240), 46: ('11213', '(12)', 1, 6235), 47: ('11132', '(12)', 1, 6435), 48: ('10322', '(12)', 2, 6555),
       49: ('4004', '(12)', 24, 6000), 51: ('2222', '(12)', 4, 7140), 52: ('2222', '(12)', 2, 6580), 53: ('2141', '(12)', 2, 7344),
       55: ('1412', '(12)', 4, 7280), 56: ('1331', '(12)', 2, 7797), 57: ('602', '(12)', 12, 7350), 58: ('440', '(12)', 8, 8640)}
def fmt(C): return ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
def graph(F):
    """F: faces as frozensets of vertex indices -> edges (vertex pairs on exactly two faces)."""
    return {frozenset(e) for f in F for e in itertools.combinations(sorted(f), 2) if sum(1 for g in F if set(e) <= g) == 2}
def aut_order(E):
    vs = sorted({x for e in E for x in e}); n = len(vs); idx = {v: i for i, v in enumerate(vs)}
    adj = [[False] * n for _ in range(n)]
    for e in E:
        a, b = (idx[x] for x in e); adj[a][b] = adj[b][a] = True
    deg = [sum(r) for r in adj]; count = 0
    def bt(m, used):
        nonlocal count
        i = len(m)
        if i == n: count += 1; return
        for j in range(n):
            if not used[j] and deg[j] == deg[i] and all(adj[i][k] == adj[j][m[k]] for k in range(i)):
                used[j] = True; m.append(j); bt(m, used); m.pop(); used[j] = False
    bt([], [False] * n); return count
def spanning_trees(E):
    vs = sorted({x for e in E for x in e}); n = len(vs); idx = {v: i for i, v in enumerate(vs)}
    L = [[Fr(0)] * n for _ in range(n)]
    for e in E:
        a, b = (idx[x] for x in e); L[a][b] -= 1; L[b][a] -= 1; L[a][a] += 1; L[b][b] += 1
    M = [row[1:] for row in L[1:]]; m = len(M); det = Fr(1)
    for c in range(m):
        p = next(r for r in range(c, m) if M[r][c] != 0)
        if p != c: M[c], M[p] = M[p], M[c]; det = -det
        det *= M[c][c]
        for r in range(c + 1, m):
            f = M[r][c] / M[c][c]
            M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return int(det)
def federico(F):
    """returns (face formula, vertex formula, symmetry, complexity, matching Federico numbers)."""
    E = graph(F); deg = Counter(x for e in E for x in e)
    ff, vf = fmt(Counter(len(f) for f in F)), fmt(Counter(deg.values()))
    s, c = aut_order(E), spanning_trees(E)
    return ff, vf, s, c, [k for k, row in FED.items() if row == (ff, vf, s, c)]
