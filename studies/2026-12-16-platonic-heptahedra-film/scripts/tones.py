# The tones of the film's five heptahedra (one piece per solid; all pieces of a solid are congruent, mirror images included), for the
# film's singing-bowl score. Method and mesher taken unchanged from the Penta-die music study (studies/2026-12-06-penta-die-music,
# scripts/tones.py): each piece a room with hard (Neumann) walls; the Laplacian's lowest 13 eigenvalues by quadratic finite elements
# (scikit-fem P2) on the Kuhn triangulation of the piece in its own cell coordinates X = O + alpha a1 + beta a2 + gamma a3 (a_j = the
# piece's shell vectors (2/3)(X_j - O) in film-data.json; the piece = the half alpha + beta + gamma <= 3/2 of the unit cell, #126), so
# the mesh is the shape exactly. Levels n = 12, 18, 24 (P2: error ~ n^-4). Sizes as in the film (every solid circumradius 1).
# Controls: the unit cube by the same mesher (exact pi^2 (l^2 + m^2 + n^2)); mesh volume and hull corners = the piece of film-data.json;
# every piece of the solid congruent to piece 0 (sorted corner distances); cross-check: lambda at volume 1 against the 2 Dec study
# (studies/2026-12-02-sound-of-heptahedra, sound_L4.out, centre-fan mesh), the same five DICTO heptahedra.
# Usage: tones.py N FILM_DATA.json OUT.json. With Claude (Anthropic).
import sys, json, itertools, numpy as np
from scipy.sparse.linalg import eigsh
from scipy.spatial import ConvexHull
from scipy.spatial.distance import pdist
import skfem
from skfem.helpers import dot, grad
NL, FILM, OUT = int(sys.argv[1]), sys.argv[2], sys.argv[3]
REF = {'D': [3.26585, 9.07138, 9.09725, 15.67944], 'I': [7.04503, 8.46520, 8.46520, 20.32431], 'C': [4.69204, 5.26045, 13.08403, 15.45477],
       'T': [3.86854, 3.86854, 10.91891, 12.44398], 'O': [5.91243, 5.91243, 12.39588, 18.17014]}   # sound_L4.out, volume 1

def cell_mesh(O, A, n, half):
    E = np.array([[1, -1, 0], [0, 1, -1], [0, 0, 1]])
    c = np.stack(np.meshgrid(*[np.arange(-1, n + 2)] * 3, indexing='ij'), -1).reshape(-1, 3)
    tets = []
    for s in itertools.permutations(range(3)):
        p1 = E[s[0]]; p2 = p1 + E[s[1]]; p3 = p2 + E[s[2]]
        tets.append(np.stack([c, c + p1, c + p2, c + p3], 1))
    T = np.concatenate(tets)
    inside = np.all((T >= 0) & (T <= n), axis=(1, 2))
    if half: inside &= np.all(T.sum(2) * 2 <= 3 * n, axis=1)
    T = T[inside]; nodes, inv = np.unique(T.reshape(-1, 3), axis=0, return_inverse=True)
    X = O + (nodes / n) @ np.array(A)
    t = inv.reshape(-1, 4)
    v = np.einsum('ij,ij->i', X[t[:, 1]] - X[t[:, 0]], np.cross(X[t[:, 2]] - X[t[:, 0]], X[t[:, 3]] - X[t[:, 0]]))
    t[v < 0] = t[v < 0][:, [0, 2, 1, 3]]
    return skfem.MeshTet(X.T.copy(), t.T.copy()), X, np.abs(v).sum() / 6
@skfem.BilinearForm
def lap(u, v, w): return dot(grad(u), grad(v))
@skfem.BilinearForm
def mass(u, v, w): return u * v
def spectrum(m, k=13):
    b = skfem.Basis(m, skfem.ElementTetP2())
    return np.sort(eigsh(lap.assemble(b), k=k, M=mass.assemble(b), sigma=-1.0, which='LM', return_eigenvectors=False)), b.N
def same_points(P, Q, tol=1e-7):
    P, Q = np.array(P), np.array(Q)
    return len(P) == len(Q) and all(np.min(np.linalg.norm(Q - p, axis=1)) < tol for p in P)

S = json.load(open(FILM))['solids']; ok = True
todo = [('cube', np.zeros(3), np.eye(3), False, 1.0, None)]
for k in 'DICTO':
    P = S[k]['pieces']; V = np.array(P[0]['v']); A = [np.array(a) for a in P[0]['a']]
    d0 = np.sort(pdist(V)); worst = max(np.max(np.abs(np.sort(pdist(np.array(p['v']))) - d0)) for p in P)
    print(f'{k}: {len(P)} pieces, all congruent to piece 0 (sorted corner distances, largest difference {worst:.1e}): {worst < 1e-7}', flush=True)
    ok &= worst < 1e-7
    todo.append((k, np.zeros(3), A, True, ConvexHull(V).volume, V))
res = {}
for i, (name, O, A, half, vol, V) in enumerate(todo):
    m, X, mv = cell_mesh(O, A, NL, half)
    hull = X[ConvexHull(X).vertices]
    good = abs(mv - vol) < 1e-8 * max(1, vol) and (V is None or same_points(hull, V))
    vals, ndof = spectrum(m)
    res[name] = {'volume': vol, 'lambda_true': vals.tolist(), 'lambda_vol1': (vals * vol ** (2 / 3)).tolist(), 'unknowns': int(ndof)}
    print(f'{name}: n = {NL}, {m.t.shape[1]} tetrahedra, {ndof} unknowns; mesh = shape (volume{", corners" if V is not None else ""}): {good}; '
          f'lambda (true size) {np.round(vals[1:9], 5).tolist()}', flush=True)
    ok &= bool(good)
    if name == 'cube':
        exact = np.array([1, 1, 1, 2, 2, 2, 3, 4, 4, 4, 5, 5]); err = np.max(np.abs(vals[1:] / np.pi ** 2 - exact) / exact)
        print(f'   CONTROL cube: largest relative error against pi^2 (l^2+m^2+n^2): {err:.2e}', flush=True); ok &= err < 5e-3
    else:
        r = np.array(res[name]['lambda_vol1'][1:5]); dv = np.max(np.abs(r / np.array(REF[name]) - 1))
        print(f'   CROSS-CHECK against the 2 Dec study (volume 1, lowest four): largest relative difference {dv:.1e}', flush=True); ok &= dv < 5e-3
    print(f'PROGRESS {(i + 1) / len(todo):.3f} shapes ({i + 1} of {len(todo)})', flush=True)
json.dump({'n': NL, 'mesh': 'Kuhn triangulation in cell coordinates', 'scale': 'film size: every solid circumradius 1', 'shapes': res}, open(OUT, 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
