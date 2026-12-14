"""Fuller's movement and the networks (14 Dec 2026; with Claude (Anthropic)). The cuboctahedron with each square split by one diagonal,
chosen so every corner lies on exactly one diagonal (5 triangles at every corner, as the icosahedron), is coned from its centre:
20 cones. By result 1 its network is the image of the icosahedron network under the map that is linear on each cone (cones matched
through the unique 5-regular triangulation on 12 corners). Here: the diagonal choices with five triangles at every corner, and the
seams of the resulting network (whole-number test as seams.py, exact in Q since the corners are integral). FINAL ok iff a valid
choice exists and every wall is classified (30 walls)."""
import itertools, sympy as sp
V = [sp.Matrix(v) for v in set(itertools.permutations((1, 1, 0))) | set(itertools.permutations((1, -1, 0))) | set(itertools.permutations((-1, -1, 0)))]
V = [v for v in V]; assert len(V) == 12
d2 = lambda a, b: (a - b).dot(a - b)
tris = [t for t in itertools.combinations(range(12), 3) if all(d2(V[i], V[j]) == 2 for i, j in itertools.combinations(t, 2))]
sqs = []
for q in itertools.combinations(range(12), 4):
    c = sum((V[i] for i in q), sp.zeros(3, 1)) / 4
    if sum(1 for i, j in itertools.combinations(q, 2) if d2(V[i], V[j]) == 2) == 4 and all(abs(x) in (0, 1) for x in c) and sum(abs(x) for x in c) == 1:
        sqs.append(q)
assert len(tris) == 8 and len(sqs) == 6, (len(tris), len(sqs))
def diagonals(q): return [(i, j) for i, j in itertools.combinations(q, 2) if d2(V[i], V[j]) == 4]
good = []
for choice in itertools.product((0, 1), repeat=6):
    ds = [diagonals(q)[c] for q, c in zip(sqs, choice)]
    cov = [x for d in ds for x in d]
    if sorted(cov) == list(range(12)): good.append(ds)
print('diagonal choices with five triangles at every corner:', len(good))
ds = good[0]; faces = list(tris)
for q, (a, b) in zip(sqs, ds):
    o = [x for x in q if x not in (a, b)]; faces += [(a, b, o[0]), (a, b, o[1])]
deg = [sum(1 for f in faces if i in f) for i in range(12)]
print('triangles', len(faces), 'per corner', sorted(set(deg)))
kinds = {}; nw = 0
for f, g in itertools.combinations(faces, 2):
    sh = sorted(set(f) & set(g))
    if len(sh) != 2: continue
    nw += 1; X, Y = V[sh[0]], V[sh[1]]; Z = V[(set(f) - set(sh)).pop()]; Z2 = V[(set(g) - set(sh)).pop()]
    p, q = sp.symbols('p q'); sol = sp.solve(list(Z + Z2 - p * X - q * Y), [p, q], dict=True)
    pq = (sol[0][p], sol[0][q]) if sol else None
    cont = pq is not None and all(x.is_integer for x in pq)
    n1 = (Y - X).cross(Z - X); n2 = (Y - X).cross(Z2 - X); flat = n1.cross(n2) == sp.zeros(3, 1)
    c = sp.nsimplify(abs(n1.dot(n2)) / sp.sqrt(n1.dot(n1) * n2.dot(n2)))
    insq = any(set(sh) == set(d) for d in ds)
    k = ('inside a square' if insq else 'triangle-square edge') + f": (p, q) = {pq}, grid {'continues' if cont else 'breaks'}, " + ('flat' if flat else f"cos(bend) = {c} ({float(sp.deg(sp.acos(c))):.4f} deg)")
    kinds[k] = kinds.get(k, 0) + 1
for k, v in sorted(kinds.items()): print(f"  {v} walls: {k}")
print('FINAL ok' if good and nw == 30 else 'FINAL FAIL')
