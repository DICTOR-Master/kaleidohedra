# Reconcile: does the DICTO FCC cell (zonohedron on 4 golden blue directions, equal edges) tile by translations? (app claim vs the
# unimodularity test). With Claude (Anthropic). Float, then exact-style integer test.
# A 4-zone RD-type zonohedron tiles by translations iff g4 = s1 g1 + s2 g2 + s3 g3 with s_i in {+1, -1} for a labelling (then all triple
# volumes are equal); otherwise its face translations do not form a lattice. Also: the face-translation set and whether any third
# translation cuts the cell (a direct packing check on a patch).
import itertools, numpy as np
exec(open('place.py').read().split("TYPE = {")[0])
g = D4
c = np.linalg.solve(np.array(g[:3]).T, g[3]); print('g4 in terms of g1, g2, g3:', np.round(c, 9))
for perm in itertools.permutations(range(4)):
    h = [g[i] for i in perm]; cc = np.linalg.solve(np.array(h[:3]).T, h[3])
    if np.allclose(np.abs(cc), 1, atol=1e-9): print('integer +-1 relation found with order', perm, np.round(cc, 9)); break
else: print('NO relation g4 = +-g1 +-g2 +-g3 in any order: the face translations do not generate a lattice')
# direct check: translates of the cell by integer combinations of three face translations: do neighbours overlap?
V, F = zonotope([gi * (3 ** .5 / 2) for gi in g]); T = [2 * cF for _, cF, _ in F]
B = lattice_basis(T)
from scipy.optimize import linprog
def overlap(P, Q):
    from scipy.spatial import ConvexHull
    E = np.vstack([ConvexHull(P).equations, ConvexHull(Q).equations]); n = np.linalg.norm(E[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[E[:, :3], n], b_ub=-E[:, 3], bounds=[(None, None)] * 3 + [(0, None)]); return r.x[3] if r.success else 0
worst = 0
for m in itertools.product(range(-1, 2), repeat=3):
    if m == (0, 0, 0): continue
    worst = max(worst, overlap(V, V + B @ np.array(m)))
print('overlap depth with translates by the 3 shortest face translations (patch +-1):', round(worst, 6))
print('FINAL ok' if len(T) == 12 else 'FINAL FAIL')
# gaps? volume of the cell vs the lattice's cell volume, and random points of space: how many lie in no translate
from scipy.spatial import ConvexHull, Delaunay
volC = ConvexHull(V).volume; volL = abs(np.linalg.det(B)); print(f'cell volume {volC:.9f}; lattice cell volume {volL:.9f}; ratio {volC / volL:.9f}')
D = Delaunay(V); rng = np.random.default_rng(3); pts = rng.uniform(-1, 1, size=(4000, 3)) @ B.T * 0.5
cov = np.zeros(len(pts), int)
for m in itertools.product(range(-3, 4), repeat=3):
    cov += (D.find_simplex(pts - B @ np.array(m)) >= 0)
print(f'random points covered 0 times: {np.sum(cov == 0)}, once: {np.sum(cov == 1)}, twice or more: {np.sum(cov >= 2)} (of {len(pts)})')
