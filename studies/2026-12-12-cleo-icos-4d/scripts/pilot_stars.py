# Cleo-Icos and the 600-cell (DICTO 12 Dec 2026: "perhaps heptahedra could build the surface of the 120-cell or 600-cell
# anyway, so a fold would not be needed"; "I like the Cleo-Icos idea"). Pilot, with Claude (Anthropic).
# P3: the vertex star of a regular 4D polytope with tetrahedral cells {3,3,q} (q = 3, 4, 5: 5-cell, 16-cell, 600-cell) is
#     q-fold... its 3D link is the tetrahedron, octahedron, icosahedron. Project the star orthogonally along the vertex v onto
#     the hyperplane of v's neighbours: v goes to the centre of the link, each regular cell (v, a, b, c) to the centre
#     tetrahedron (centre, a, b, c) of the link solid. The map is affine, so cutting the three outer corners at 1/3 commutes
#     with it: the regular cut piece (Conway and Torquato's heptahedron) goes to the DICTO Heptahedron T, O, I (Cleo-Icos).
#     Checked exactly (sympy, Q(sqrt5)): neighbours in one hyperplane, v -> link centre, cells regular, shadows = centre
#     tetrahedra; shadow piece compared with the stored Cleo-Icos up to similarity.
# P1: can the 600 cells of the 600-cell be split into 30 vertex stars (every cell holds exactly one chosen vertex)? Then the
#     whole surface is 600 cut pieces (one corner kept per cell) plus 90 small stars of corner tetrahedra (scale 1/3).
#     Exact cover (Algorithm X). Controls: 16-cell (2 antipodal vertices must work), 5-cell (5 cells, stars of 4: impossible).
import itertools, json, sys, numpy as np, sympy as sp
r5 = sp.sqrt(5); phi = (1 + r5) / 2; h = sp.Rational(1, 2)
def evenperms(t):
    out = []
    for p in itertools.permutations(range(4)):
        inv = sum(1 for i in range(4) for j in range(i + 1, 4) if p[i] > p[j])
        if inv % 2 == 0: out.append(tuple(t[p[i]] for i in range(4)))
    return out
def poly600():
    V = set()
    for i in range(4):
        for s in (1, -1):
            v = [0] * 4; v[i] = s; V.add(tuple(sp.Integer(x) for x in v))
    for s in itertools.product((1, -1), repeat=4): V.add(tuple(h * x for x in s))
    for s in itertools.product((1, -1), repeat=3):
        base = (h * phi * s[0], h * s[1], h / phi * s[2], sp.Integer(0))
        for p in evenperms(base): V.add(tuple(sp.nsimplify(x) if False else sp.simplify(x) for x in p))
    return [sp.Matrix(v) for v in V]
def poly16(): return [sp.Matrix([s if j == i else 0 for j in range(4)]) for i in range(4) for s in (1, -1)]
def poly5():
    # regular simplex in R^4: the 5 points of the hyperplane sum = 1 in R^5, mapped by an orthonormal basis of it
    E = [sp.Matrix([1 if j == i else 0 for j in range(5)]) for i in range(5)]
    c = sp.Matrix([sp.Rational(1, 5)] * 5)
    B = sp.Matrix.hstack(*[E[i] - E[4] for i in range(4)]).QRdecomposition()[0]
    return [sp.simplify(B.T * (e - c)) for e in E]
def cells(V):
    F = np.array([[float(x) for x in v] for v in V]); D = np.linalg.norm(F[:, None] - F[None], axis=2)
    e = np.min(D[D > 1e-9]); A = np.abs(D - e) < 1e-9
    C = [t for t in itertools.combinations(range(len(V)), 4) if all(A[a, b] for a, b in itertools.combinations(t, 2))]
    return C, A, e
def exact_cover(ncols, rows, limit=1):
    # Algorithm X with dict-of-sets
    X = {c: set() for c in range(ncols)}
    for r, cols in rows.items():
        for c in cols: X[c].add(r)
    sol, out = [], []
    def select(r):
        cols = []
        for j in rows[r]:
            for i in X[j]:
                for k in rows[i]:
                    if k != j: X[k].remove(i)
            cols.append(X.pop(j))
        return cols
    def deselect(r, cols):
        for j in reversed(rows[r]):
            X[j] = cols.pop()
            for i in X[j]:
                for k in rows[i]:
                    if k != j: X[k].add(i)
    def solve():
        if not X: out.append(list(sol)); return len(out) >= limit
        c = min(X, key=lambda c: len(X[c]))
        for r in list(X[c]):
            sol.append(r); cols = select(r)
            if solve(): return True
            deselect(r, cols); sol.pop()
        return False
    solve(); return out
OK = []
cleo = None
for name, V, q in (('5-cell', poly5(), 3), ('16-cell', poly16(), 4), ('600-cell', poly600(), 5)):
    C, A, e = cells(V)
    v0 = 0; nb = [j for j in range(len(V)) if A[v0, j]]
    star = [t for t in C if v0 in t]
    v = V[v0]; n = v / sp.sqrt(v.dot(v))
    hs = {sp.simplify(V[j].dot(n)) for j in nb}
    one_plane = len(hs) == 1; hval = list(hs)[0]
    proj = lambda p: p - (p.dot(n) - hval) * n
    centre = sp.simplify(proj(v)); centre_ok = sp.simplify(centre - sum((V[j] for j in nb), sp.zeros(4, 1)) / len(nb)) == sp.zeros(4, 1)
    regular = all(abs(np.linalg.norm(np.array([float(x) for x in V[a] - V[b]], float)) - e) < 1e-12 for t in star for a, b in itertools.combinations(t, 2))
    # one cut piece in 4D and its shadow
    t = [tt for tt in star][0]; outer = [V[j] for j in t if j != v0]
    def cut(top, outs):
        pts = [top]
        for X in outs:
            others = [top] + [Y for Y in outs if Y is not X]
            pts += [X + (Y - X) / 3 for Y in others]
        return pts
    P4 = cut(v, outer); Ps = [sp.simplify(proj(p)) for p in P4]; Pc = cut(centre, [proj(X) for X in outer])
    commute = all(sp.simplify(a - b) == sp.zeros(4, 1) for a, b in zip(Ps, Pc))
    print(f'{name}: {len(V)} vertices, {len(C)} cells, edge {e:.6f}; star of a vertex: {len(star)} cells (link has {len(nb)} corners);'
          f' neighbours in one hyperplane {one_plane}; v -> link centre {centre_ok}; star cells regular {regular};'
          f' cutting at 1/3 commutes with the shadow {commute}')
    OK += [one_plane, centre_ok, regular, commute, len(star) == {3: 4, 4: 8, 5: 20}[q]]
    if name == '600-cell':
        # shadow piece vs the Cleo-Icos (centre pyramid of an icosahedron of edge 1, face corners cut at 1/3), up to similarity
        Fs = np.array([[float(x) for x in p] for p in Pc]); ds = np.sort([np.linalg.norm(a - b) for a, b in itertools.combinations(Fs, 2)])
        ico = [np.array(p, float) for p in [(0, 1, pf) for pf in [(1 + 5 ** .5) / 2]]]
        pfl = (1 + 5 ** .5) / 2
        I = [np.array(x) for x in set(itertools.chain.from_iterable([[(0, a, b * pfl), (a, b * pfl, 0), (b * pfl, 0, a)] for a in (1, -1) for b in (1, -1)]))]
        I = [x / 2 for x in I]   # edge 1
        face = None
        for a, b, c in itertools.combinations(I, 3):
            if all(abs(np.linalg.norm(x - y) - 1) < 1e-9 for x, y in ((a, b), (b, c), (a, c))): face = (a, b, c); break
        O3 = np.zeros(3); outs = list(face)
        pts = [O3] + [X + (Y - X) / 3 for X in outs for Y in [O3] + [Z for Z in outs if Z is not X]]
        dc = np.sort([np.linalg.norm(a - b) for a, b in itertools.combinations(pts, 2)])
        sim = np.allclose(ds / ds[-1], dc / dc[-1], atol=1e-12)
        print(f'  shadow piece similar to the Cleo-Icos (pairwise distances up to scale): {sim}; scale {dc[-1] / ds[-1]:.6f}')
        OK.append(sim)
        # flat 3D: regular tetrahedra round an edge leave a gap
        print(f'  flat 3D: five regular tetrahedra round an edge leave {360 - 5 * np.degrees(np.arccos(1 / 3)):.4f} degrees')
    # P1: exact cover of the cells by vertex stars
    rows = {i: [k for k, tt in enumerate(C) if i in tt] for i in range(len(V))}
    sols = exact_cover(len(C), rows, limit=1)
    print(f'  P1 exact cover of the {len(C)} cells by vertex stars: {"FOUND " + str(len(sols[0])) + " vertices" if sols else "NONE"}'
          + (f' {sorted(sols[0])}' if sols and len(sols[0]) <= 4 else ''))
    if name == '5-cell': OK.append(not sols)
    if name == '16-cell': OK.append(bool(sols))
    if name == '600-cell' and sols:
        S = sols[0]; F = np.array([[float(x) for x in v] for v in V])
        md = min(np.linalg.norm(F[a] - F[b]) for a, b in itertools.combinations(S, 2))
        print(f'  the 30 chosen vertices: least distance {md:.6f} (edge {e:.6f}); their norms-of-differences classes',
              sorted(set(np.round([np.linalg.norm(F[a] - F[b]) for a, b in itertools.combinations(S, 2)], 6))))
        json.dump(dict(chosen=sorted(S)), open(sys.argv[1] if len(sys.argv) > 1 else '/tmp/cover600.json', 'w'))
print('FINAL ok' if all(OK) else 'FINAL FAIL')
