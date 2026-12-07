# Stackings built from DICTO heptahedra, then sheared (DICTO 7 Dec 2026: "build the stacking patterns with heptahedra and see what happens
# to them sheared"). With Claude (Anthropic). Float.
# Fact used (exact, elementary): the #126 cut points lie at 1/3 along edges, which every linear map preserves, so the image of a heptahedron
# tiling under a linear map is again a tiling by DICTO heptahedra (those of the image tetrahedra).
# Stackings: fcc (ABC), hcp (AB), ABAC; each atom's Voronoi cell (RD / TRD) cut into heptahedra (apex = atom, faces split at the foot of the
# perpendicular). Kinds (apex-fixed corner matching, mirror images together) before and after: identity, Bain stretch (to c/a 1.2 and 1,
# along the cubic axis of the fcc), and the golden shear M (fcc's 12 neighbour vectors -> DICTO FCC's 12 face translations, nearest to
# identity). Also DICTO's skewed RD cut directly.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
exec(open('place.py').read().split("TYPE = {")[0])
a1, a2 = np.array([1, 0, 0.]), np.array([.5, 3 ** .5 / 2, 0.]); POS = {'A': np.zeros(3), 'B': (a1 + a2) / 3, 'C': 2 * (a1 + a2) / 3}; dz = (2 / 3) ** .5
def stack(seq):
    pts = []
    for i, X in enumerate(seq):
        for m, n in itertools.product(range(-3, 4), repeat=2): pts.append(POS[X] + m * a1 + n * a2 + np.array([0, 0, i * dz]))
    return np.array(pts)
def cell_polys(P, j):
    c = P[j]; Q = P[(np.linalg.norm(P - c, axis=1) < 1.9) & (np.linalg.norm(P - c, axis=1) > 1e-9)] - c
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2; V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; F = []
    for n, h in zip(N, d):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-8], 9), axis=0)
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u); F.append((n * h, on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))]))
    return F
def tets(F):
    return [np.array([np.zeros(3), foot, f[k], f[(k + 1) % len(f)]]) for foot, f in F for k in range(len(f))]
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 7) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
# a cubic frame for the fcc stacking: (111) along z; the Bain stretch acts along a cubic axis of that fcc
cube_axis = np.array([1, 1, -2]) / 6 ** .5 * 0 + np.array([0, 0, 0.])
R = np.array([[1 / 2 ** .5, -1 / 2 ** .5, 0], [1 / 6 ** .5, 1 / 6 ** .5, -2 / 6 ** .5], [1 / 3 ** .5, 1 / 3 ** .5, 1 / 3 ** .5]])   # cubic -> stacking frame
def bain(r):                                                   # stretch along the cubic z axis (in cubic frame), volume kept, back to stacking frame
    S = np.diag([(2 ** .5 / r) ** (1 / 3)] * 2 + [r / 2 ** .5 * (2 ** .5 / r) ** (1 / 3)]); return R @ S @ R.T
# golden shear: fcc neighbours (cubic frame, x+y+z even, |v| = sqrt2) -> DICTO FCC face translations
NB = [np.array(v, float) for v in itertools.product((-1, 0, 1), repeat=3) if sum(abs(np.array(v))) == 2]
V, F = zonotope([g * 1.0 for g in D4]); T = [2 * c for _, c, _ in F]
best = None
for i, j, k in itertools.combinations(range(12), 3):
    A = np.array([NB[i], NB[j], NB[k]]).T
    if abs(np.linalg.det(A)) < 1e-9: continue
    for p, q, s in itertools.permutations(range(12), 3):
        M = np.array([T[p], T[q], T[s]]).T @ np.linalg.inv(A)
        if all(min(np.linalg.norm(M @ n - t) for t in T) < 1e-7 for n in NB):
            sc = np.linalg.norm(M / np.cbrt(abs(np.linalg.det(M))) - np.eye(3))
            if best is None or sc < best[0]: best = (sc, M)
    if best is not None and best[0] < 0.3: break
Mg = R @ (best[1] / np.cbrt(abs(np.linalg.det(best[1])))) @ R.T if best else None
print('golden shear found:', best is not None)
maps = {'identity': np.eye(3), 'Bain c/a 1.2': bain(1.2), 'Bain to bcc (c/a 1)': bain(1.0)}
if Mg is not None: maps['golden shear (fcc -> DICTO FCC)'] = Mg
for name, seq in (('fcc ABC', list('ABCABCABC')), ('hcp AB', list('ABABABABA')), ('ABAC', list('ABACABACA'))):
    P = stack(seq); mid = [len(P) // 2 + t for t in (0,)]
    js = [int(np.argmin(np.linalg.norm(P - (POS[seq[i]] + np.array([0, 0, i * dz])), axis=1))) for i in (3, 4, 5, 6)]
    T0 = [t for j in js for t in tets(cell_polys(P, j))]
    row = []
    for mn, M in maps.items(): row.append(f'{mn}: {len({kind(np.array([M @ v for v in t])) for t in T0})}')
    print(f'{name}: {len(T0)} heptahedra in 4 cells; kinds  ' + '  |  '.join(row))
Fd = []
for n, c, _ in F:
    on = V[np.abs(V @ n - n @ c) < 1e-8]; cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u)
    Fd.append((n * (n @ c), on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))]))
print(f"DICTO's skewed RD cut directly: {len(tets(Fd))} heptahedra in {len({kind(t) for t in tets(Fd)})} kinds")
print('FINAL ok' if best is not None else 'FINAL FAIL (golden shear not found)')
