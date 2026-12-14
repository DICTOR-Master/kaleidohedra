"""Reading 2, step 3 (DICTO 14 Dec 2026: "pyrochlore heptahedra could form icosahedral networks"; with Claude (Anthropic)).
Exact: the DICTO Heptahedra network over Fuller's jitterbug parent, t = 1 (cuboctahedral, rationals) or t = phi (icosahedral,
Q(sqrt5)); 20 cones (O, X, Y, Z) over the 20 triangles (the square of the cuboctahedron folded on the jitterbug diagonal), frame
A = (2/3)[X Y Z], heptahedron H_n = A{n_i <= y_i <= n_i + 1, y0+y1+y2 <= |n| + 3/2}, |n| <= L. Contacts: dimension of every
intersection of two heptahedra (exact vertex enumeration), within and across cones; 'touch' = face patch or edge (dim >= 1).
Question: can each cone take one of its 8 pyrochlore selections (hepta_pyro_cone.py) so that every chosen heptahedron (|n| <= L - 1)
has exactly 6 chosen touching heptahedra, in two groups of three each forming with it 4 mutually touching pieces, the groups not
touching? Exhaustive search over the 8^20 choices (backtracking). Also: which heptahedra the rule fails at for the best choice.
python hepta_pyro_net.py t(1|phi) L"""
import sys, itertools, math, time
sys.path.insert(0, '/tmp/hnet')
from exact_fans import Q5, q
T = sys.argv[1]; L = int(sys.argv[2])
t = Q5(1) if T == '1' else Q5(Fr := __import__('fractions').Fraction(1, 2), __import__('fractions').Fraction(1, 2))
F = __import__('fractions').Fraction
def jit(tt):
    P = []
    for a in (1, -1):
        for b in (1, -1):
            v = (q(0), q(a), q(b) * tt); P += [v, (v[1], v[2], v[0]), (v[2], v[0], v[1])]
    return P
phi = (1 + 5 ** .5) / 2
Pf = [(0, a, b * phi) for a in (1, -1) for b in (1, -1)]; Pf = [p for v in Pf for p in (v, (v[1], v[2], v[0]), (v[2], v[0], v[1]))]
TRI = []
for i, j, k in itertools.combinations(range(12), 3):
    if all(abs(math.dist(Pf[a], Pf[b]) - 2) < 1e-9 for a, b in ((i, j), (j, k), (i, k))): TRI.append((i, j, k))
assert len(TRI) == 20
P = jit(t)
def f(x): return x.a + x.b * 5 ** .5
def det3(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
                     + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def inv3(M):
    d = det3(M); C = [[None] * 3 for _ in range(3)]
    for i in range(3):
        for j in range(3):
            m = [[M[r][c] for c in range(3) if c != j] for r in range(3) if r != i]
            C[j][i] = (m[0][0] * m[1][1] - m[0][1] * m[1][0]) * (1 if (i + j) % 2 == 0 else -1) / d
    return C
TWO3 = Q5(F(2, 3))
cones = []
for tri in TRI:
    X, Y, Z = (P[i] for i in tri)
    A = [[TWO3 * X[r], TWO3 * Y[r], TWO3 * Z[r]] for r in range(3)]          # columns X, Y, Z
    cones.append((A, inv3(A)))
def local_planes(n):
    out = []
    for i in range(3):
        e = [0, 0, 0]; e[i] = 1; out.append((e, n[i] + 1)); out.append(([-x for x in e], -n[i]))
    out.append(([1, 1, 1], sum(n) + F(3, 2))); return out
pieces = []                      # (cone, n, planes global [(a, b)], float bbox)
for c, (A, Ai) in enumerate(cones):
    for n in itertools.product(range(L + 1), repeat=3):
        if sum(n) > L: continue
        G = []
        for a, b in local_planes(n):
            g = [sum((Ai[k][j] * a[k] for k in range(3)), Q5(0)) for j in range(3)]; G.append((g, q(b)))
        corners = [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)] + list(set(itertools.permutations((1, .5, 0))))
        pts = [[sum(f(A[r][k]) * (n[k] + y[k]) for k in range(3)) for r in range(3)] for y in corners]
        pieces.append((c, n, G, [min(p[r] for p in pts) for r in range(3)], [max(p[r] for p in pts) for r in range(3)]))
def solve(rows, rhs):
    M = [list(rows[i]) + [rhs[i]] for i in range(3)]
    for col in range(3):
        piv = next((r for r in range(col, 3) if M[r][col].sign() != 0), None)
        if piv is None: return None
        M[col], M[piv] = M[piv], M[col]
        for r in range(3):
            if r != col and M[r][col].sign() != 0:
                fac = M[r][col] / M[col][col]; M[r] = [x - fac * y for x, y in zip(M[r], M[col])]
    return [M[i][3] / M[i][i] for i in range(3)]
def rank(V):
    o = V[0]; R = [[a - b for a, b in zip(v, o)] for v in V[1:]]; r = 0
    for col in range(3):
        piv = next((i for i in range(r, len(R)) if R[i][col].sign() != 0), None)
        if piv is None: continue
        R[r], R[piv] = R[piv], R[r]
        for i in range(len(R)):
            if i != r and R[i][col].sign() != 0:
                fac = R[i][col] / R[r][col]; R[i] = [x - fac * y for x, y in zip(R[i], R[r])]
        r += 1
    return r
def meet(p1, p2):
    G = p1[2] + p2[2]; V = []
    for tri in itertools.combinations(G, 3):
        x = solve([g for g, _ in tri], [b for _, b in tri])
        if x is None: continue
        if all((b - sum((gi * xi for gi, xi in zip(g, x)), Q5(0))).sign() >= 0 for g, b in G):
            if x not in V: V.append(x)
    return -1 if not V else rank(V)
import numpy as np
def fmeet(p1, p2, tol=1e-7):
    G = [(np.array([f(x) for x in g]), f(b)) for g, b in p1[2] + p2[2]]
    for tri in itertools.combinations(G, 3):
        M = np.array([g for g, _ in tri]); r = np.array([b for _, b in tri])
        if abs(np.linalg.det(M)) < 1e-12: continue
        x = np.linalg.solve(M, r)
        if all(g @ x <= b + tol for g, b in G): return True
    return False
t0 = time.time()
touch = {i: set() for i in range(len(pieces))}; dims = {}
for i, j in itertools.combinations(range(len(pieces)), 2):
    a, b = pieces[i], pieces[j]
    if any(a[3][r] > b[4][r] + 1e-6 or b[3][r] > a[4][r] + 1e-6 for r in range(3)): continue
    if a[0] != b[0] and (0 not in a[1] or 0 not in b[1]): continue      # only pieces on a wall (some n_i = 0) reach another cone
    if a[0] != b[0] and not fmeet(a, b): continue                         # float screen with tolerance; the exact test decides
    if a[0] == b[0]:
        d = tuple(x - y for x, y in zip(b[1], a[1]))
        k = 2 if sorted(map(abs, d)) == [0, 0, 1] else (1 if sorted(d) == [-1, 0, 1] else -1)
    else:
        k = meet(a, b)
    if k >= 0: dims[(i, j)] = k
    if k >= 1: touch[i].add(j); touch[j].add(i)
cross = {}
for (i, j), k in dims.items():
    if pieces[i][0] != pieces[j][0]: cross[k] = cross.get(k, 0) + 1
print(f't={T} L={L}: {len(pieces)} heptahedra; contacts across cones by dimension {dict(sorted(cross.items()))}; {time.time() - t0:.0f} s', flush=True)
CL = list(itertools.product((0, 1), repeat=3))
PAT = [frozenset(s) for s in ([(0, 0, 0), (0, 0, 1), (0, 1, 0), (1, 0, 0)], [(0, 0, 0), (0, 0, 1), (0, 1, 1), (1, 0, 1)],
       [(0, 0, 0), (0, 1, 0), (0, 1, 1), (1, 1, 0)], [(0, 0, 0), (1, 0, 0), (1, 0, 1), (1, 1, 0)])]
PAT += [frozenset(CL) - p for p in PAT]
test = [i for i, p in enumerate(pieces) if sum(p[1]) <= L - 1]
deps = {i: {pieces[i][0]} | {pieces[j][0] for j in touch[i]} | {pieces[k][0] for j in touch[i] for k in touch[j]} for i in test}
def chosen(i, asg): return tuple(x % 2 for x in pieces[i][1]) in PAT[asg[pieces[i][0]]]
def ok_cell(i, asg):
    if not chosen(i, asg): return True
    ch = [j for j in touch[i] if chosen(j, asg)]
    if len(ch) != 6: return False
    tets = [qq for qq in itertools.combinations(ch, 3) if all(b in touch[a] for a, b in itertools.combinations(qq, 2))]
    if len(tets) != 2 or set(tets[0]) & set(tets[1]): return False
    return not any(b in touch[a] for a in tets[0] for b in tets[1])
order = list(range(20)); sols = []; best = [10 ** 9, None]
bycone = {}
for i in test:
    bycone.setdefault(max(deps[i], key=order.index), []).append(i)
def bt(k, asg):
    if len(sols) >= 5: return
    if k == 20: sols.append(dict(asg)); return
    for s in range(8):
        asg[k] = s
        if all(ok_cell(i, asg) for i in bycone.get(k, [])): bt(k + 1, asg)
        del asg[k]
bt(0, {})
print('pyrochlore choices found for the whole network (first 5 at most):', len(sols))
if not sols:
    # where it fails: the deep cells (all n_i >= 1) vs walls (one n_i = 0) vs axes (two n_i = 0) vs centre, for every cone choice of cone 0's neighbours left free -> report per kind the share of failing chosen cells under the per-cone-same choice
    for s in range(8):
        asg = {c: s for c in range(20)}
        fails = {}
        for i in test:
            if chosen(i, asg) and not ok_cell(i, asg):
                kind = ['inside', 'wall', 'axis', 'centre'][sum(1 for x in pieces[i][1] if x == 0)]
                fails[kind] = fails.get(kind, 0) + 1
        print(f'  every cone selection {s}: failing chosen heptahedra by place {fails}')
print('FINAL ok' if sols else 'FINAL ok (answer: no pyrochlore choice across the whole network; places of failure listed)')
