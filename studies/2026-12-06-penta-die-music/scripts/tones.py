# The tones of the four Penta-die heptahedra (R, S, A, B) and of each piece with its flip (the parallelepiped pair), for the
# Penta-die film's score (DICTO 6 Dec 2026: "perhaps we could do something with the musical theory we investigated to do with
# heptahedra, chords etc."). With Claude (Anthropic).
# Method as studies/2026-12-02-sound-of-heptahedra (sound.py, pair.py): each shape a room with hard (Neumann) walls; the Laplacian's
# eigenvalues lambda by quadratic finite elements (scikit-fem P2), lowest 13; tone = sqrt(lambda); reported at volume 1 (lambda V^(2/3))
# and at true size (lambda, the die's own scale). One change, the MESH: the study's mesh (the shape fanned from its centre, refined)
# did not settle for these long, thin pieces (levels 3 and 4 differ by 3% in tone 4 and 12% in tone 7 of R; logs/tones_fan_L3.out),
# so each shape is meshed in its own cell coordinates: X = O + alpha a1 + beta a2 + gamma a3, ai = (2/3)(Xi - O) (Xi = F, a, b, the
# tetrahedron's outer corners). The pair (piece + flip) is the cell 0 <= alpha, beta, gamma <= 1; the piece is its half
# alpha + beta + gamma <= 3/2 (#126). In u = alpha, v = alpha + beta, w = alpha + beta + gamma every boundary plane is of the form
# x_i = c or x_i - x_j = c, so the Kuhn (Freudenthal) triangulation of the grid of step 1/n is exactly conforming: the mesh is the
# shape, no cut and no gap (checked: mesh volume and hull corners equal the shape's). Levels n = 12, 18, 24 must agree; with P2 the
# error falls as n^-4, so the n = 18 -> 24 change bounds the n = 24 error.
# Controls: the unit cube by the same mesher (exact pi^2 (l^2+m^2+n^2)); the piece's mesh hull = the heptahedron of
# penta_die_heptahedra.json (corner sets equal); the flip of the piece (point reflection through O + (a1+a2+a3)/2) completes the cell;
# the film's own shapes (app geometry, page/data.json of the film study) are congruent (up to scale; A_TWIN, B_TWIN up to mirror) to
# R, S, A, B (sorted corner distances equal), so they carry the same tones. Usage: tones.py N OUT.json [film data.json]
import sys, json, itertools, numpy as np
from scipy.sparse.linalg import eigsh
from scipy.spatial import ConvexHull
from scipy.spatial.distance import pdist
import skfem
from skfem.helpers import dot, grad
NL, OUT = int(sys.argv[1]), sys.argv[2]
FILM = sys.argv[3] if len(sys.argv) > 3 else None
HERE = __file__.rsplit('/', 2)[0]

def cell_mesh(O, A, n, half):
    """Kuhn triangulation, grid step 1/n in cell coordinates; half: keep alpha + beta + gamma <= 3/2 (n even)"""
    E = np.array([[1, -1, 0], [0, 1, -1], [0, 0, 1]])                     # u, v, w unit steps in (alpha, beta, gamma)
    c = np.stack(np.meshgrid(*[np.arange(-1, n + 2)] * 3, indexing='ij'), -1).reshape(-1, 3)
    tets = []
    for s in itertools.permutations(range(3)):
        p1 = E[s[0]]; p2 = p1 + E[s[1]]; p3 = p2 + E[s[2]]
        tets.append(np.stack([c, c + p1, c + p2, c + p3], 1))
    T = np.concatenate(tets)                                                # (m, 4, 3) integer corners
    inside = np.all((T >= 0) & (T <= n), axis=(1, 2))
    if half: inside &= np.all(T.sum(2) * 2 <= 3 * n, axis=1)
    T = T[inside]; nodes, inv = np.unique(T.reshape(-1, 3), axis=0, return_inverse=True)
    X = O + (nodes / n) @ np.array(A)
    t = inv.reshape(-1, 4)
    v = np.einsum('ij,ij->i', X[t[:, 1]] - X[t[:, 0]], np.cross(X[t[:, 2]] - X[t[:, 0]], X[t[:, 3]] - X[t[:, 0]]))
    t[v < 0] = t[v < 0][:, [0, 2, 1, 3]]                                   # positive orientation
    return skfem.MeshTet(X.T.copy(), t.T.copy()), X, np.abs(v).sum() / 6
@skfem.BilinearForm
def lap(u, v, w): return dot(grad(u), grad(v))
@skfem.BilinearForm
def mass(u, v, w): return u * v
def spectrum(m, k=13):
    b = skfem.Basis(m, skfem.ElementTetP2())
    return np.sort(eigsh(lap.assemble(b), k=k, M=mass.assemble(b), sigma=-1.0, which='LM', return_eigenvectors=False)), b.N
def same_points(P, Q, tol=1e-9):
    P, Q = np.array(P), np.array(Q)
    return len(P) == len(Q) and all(np.min(np.linalg.norm(Q - p, axis=1)) < tol for p in P)

src = json.load(open(f'{HERE}/../2026-12-05-penta-die-heptahedra/data/penta_die_heptahedra.json'))
todo, ok = [('cube', np.zeros(3), np.eye(3), False, 1.0, None)], True
for k in src['kinds']:
    V = np.array(k['heptahedron_vertices']); O, F, a, b = np.array(k['tetrahedron_OFab']); A = [(2 / 3) * (X - O) for X in (F, a, b)]
    vp = ConvexHull(V).volume; C = O + sum(A) / 2
    flip_fills = abs(ConvexHull(np.vstack([V, 2 * C - V])).volume - 2 * vp) < 1e-12
    print(f"{k['name']}: flip through O + (a1+a2+a3)/2 completes the cell (volume 2 x piece): {flip_fills}", flush=True); ok &= flip_fills
    todo += [(k['name'], O, A, True, vp, V), (k['name'] + ' pair', O, A, False, 2 * vp, None)]
res = {}
for i, (name, O, A, half, vol, V) in enumerate(todo):
    m, X, mv = cell_mesh(O, A, NL, half)
    hull = X[ConvexHull(X).vertices]
    good = abs(mv - vol) < 1e-12 * max(1, vol) * 1e3 and (V is None or same_points(hull, V))
    vals, ndof = spectrum(m)
    res[name] = {'volume': vol, 'lambda_true': vals.tolist(), 'lambda_vol1': (vals * vol ** (2 / 3)).tolist(), 'unknowns': int(ndof)}
    print(f'{name}: n = {NL}, {m.t.shape[1]} tetrahedra, {ndof} unknowns; mesh = shape (volume{", corners" if V is not None else ""}): {good}; '
          f'lambda (volume 1) {np.round(vals[1:9] * vol ** (2 / 3), 5).tolist()}', flush=True)
    print(f'PROGRESS {(i + 1) / len(todo):.3f} shapes ({i + 1} of {len(todo)})', flush=True)
    ok &= good
    if name == 'cube':
        exact = np.array([1, 1, 1, 2, 2, 2, 3, 4, 4, 4, 5, 5]); err = np.max(np.abs(vals[1:] / np.pi ** 2 - exact) / exact)
        print(f'   CONTROL cube: largest relative error against pi^2 (l^2+m^2+n^2): {err:.2e}', flush=True); ok &= err < 5e-3
if FILM:
    fs = json.load(open(FILM))['shapes']; byname = {k['name']: np.array(k['heptahedron_vertices']) for k in src['kinds']}
    for k, s in fs.items():
        P, Q = pdist(np.array(s['vertices'])), pdist(byname[k.replace('_TWIN', '')]); sc = np.sqrt(np.sum(P ** 2) / np.sum(Q ** 2))
        d = np.max(np.abs(np.sort(P) / sc - np.sort(Q))) / Q.max()
        print(f'   CROSS-CHECK film shape {k}: scale {sc:.9f} x, sorted corner distances against {k.replace("_TWIN", "")}: largest difference {d:.1e}', flush=True)
        ok &= d < 1e-9
json.dump({'n': NL, 'mesh': 'Kuhn triangulation in cell coordinates', 'shapes': res}, open(OUT, 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
