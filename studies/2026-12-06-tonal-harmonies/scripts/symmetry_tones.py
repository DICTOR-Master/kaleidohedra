# Neumann tones of the Penta-die's SYMMETRY heptahedron (two of the die's 120 mirror sectors joined: 2 triangles, 4 quadrilaterals,
# 1 hexagon; data/symmetry_heptahedron.json from studies/2026-12-05-penta-die-heptahedra) at true size, against the R piece, on the
# music study's scale (R's lowest tone = 220 Hz). DICTO 6 Dec 2026. With Claude (Anthropic).
# It is not a cut tetrahedron, so it is meshed as a general convex polyhedron: the convex hull's triangles, each joined to the
# centroid (a fan of tetrahedra), refined uniformly (levels 3 and 4); scikit-fem P2 Neumann Laplacian, 13 lowest eigenvalues.
# R is computed by the same method for the comparison, and checked against the music study's accurate n = 24 tones (data/music_tones_n24.json).
# Controls: the unit cube by the same mesher (exact pi^2 (l^2+m^2+n^2)); hull volume = the json volume; mesh volume = hull volume.
# Usage: symmetry_tones.py OUT.json
import sys, json, numpy as np
from scipy.sparse.linalg import eigsh
from scipy.spatial import ConvexHull
import skfem
from skfem.helpers import dot, grad
HERE = __file__.rsplit('/', 2)[0]
@skfem.BilinearForm
def lap(u, v, w): return dot(grad(u), grad(v))
@skfem.BilinearForm
def mass(u, v, w): return u * v
def fan_mesh(V):
    h = ConvexHull(V); c = V[h.vertices].mean(0); X = np.vstack([V, c]); ci = len(V)
    t = np.array([[ci, *s] for s in h.simplices]); a = X[t]
    vol = np.einsum('ij,ij->i', a[:, 1] - a[:, 0], np.cross(a[:, 2] - a[:, 0], a[:, 3] - a[:, 0]))
    t[vol < 0] = t[vol < 0][:, [0, 2, 1, 3]]
    used = np.unique(t); remap = -np.ones(len(X), int); remap[used] = np.arange(len(used))
    return skfem.MeshTet(X[used].T.copy(), remap[t].T.copy()), h.volume
def tones(V, L, k=13):
    m0, hv = fan_mesh(np.array(V, float)); m = m0.refined(L); b = skfem.Basis(m, skfem.ElementTetP2())
    mv = sum(abs(np.linalg.det((m.p[:, m.t[1:, i]].T - m.p[:, m.t[0, i]]).T)) for i in range(m.t.shape[1])) / 6 if m.t.shape[1] < 2000 else None
    lam = np.sort(eigsh(lap.assemble(b), k=k, M=mass.assemble(b), sigma=-0.5, which='LM', return_eigenvectors=False))
    return lam, b.N, hv
ok = True; res = {}
cube = np.array([[i, j, l] for i in (0, 1) for j in (0, 1) for l in (0, 1)], float)
for L in (3, 4):
    lam, N, _ = tones(cube, L); ex = np.array([1, 1, 1, 2, 2, 2, 3, 4, 4, 4, 5, 5]) * np.pi ** 2
    e = np.max(np.abs(lam[1:] - ex) / ex); print(f'CONTROL cube, level {L} ({N} unknowns): largest relative error {e:.1e}', flush=True); ok &= e < 2e-3
S = json.load(open(f'{HERE}/data/symmetry_heptahedron.json')); VS = np.array(S['vertices'])
R = np.array(json.load(open(f'{HERE}/data/R_heptahedron.json'))['R_heptahedron_vertices'])
hvS = ConvexHull(VS).volume; print(f'symmetry heptahedron: hull volume {hvS:.15f}, json volume {S["volume"]:.15f}, '
                                   f'all 9 corners on the hull: {len(ConvexHull(VS).vertices) == 9}', flush=True)
ok &= abs(hvS - S['volume']) < 1e-12 and len(ConvexHull(VS).vertices) == 9
ref = np.array(json.load(open(f'{HERE}/data/music_tones_n24.json'))['shapes']['R']['lambda_true'])
for name, V in (('R', R), ('symmetry', VS)):
    res[name] = {}
    for L in (3, 4):
        lam, N, hv = tones(V, L); res[name][L] = lam.tolist()
        print(f'{name}, level {L} ({N} unknowns): lambda (true size) {np.round(lam[1:9], 4).tolist()}', flush=True)
    a, b = np.array(res[name][3]), np.array(res[name][4]); ch = np.max(np.abs(a[1:9] - b[1:9]) / b[1:9])
    print(f'   {name}: level 3 -> 4 change, tones 1-8: {ch:.1e} (largest)', flush=True); res[name]['change'] = ch
R4 = np.array(res['R'][4]); dR = np.max(np.abs(R4[1:9] - ref[1:9]) / ref[1:9])
print(f'CONTROL R by this mesher (level 4) against the music study (cell mesh n = 24), tones 1-8: largest relative difference {dR:.1e}', flush=True)
ok &= dR < 5e-3
l1R = ref[1]                                                    # the score's scale: R's lowest tone (music study, n = 24) = 220 Hz
S4 = np.array(res['symmetry'][4]); hz = 220 * np.sqrt(S4[1:9] / l1R)
print('symmetry heptahedron tones (level 4), Hz on the score scale (R tone 1 = 220 Hz), and cents above R tone 1:')
for i, f in enumerate(hz): print(f'   tone {i + 1}: {f:9.3f} Hz   {1200 * np.log2(f / 220):+8.1f} c')
Rhz = 220 * np.sqrt(ref[1:9] / l1R); print('R tones (music study n = 24), Hz:', np.round(Rhz, 3).tolist())
print(f'volume at the same scale: symmetry {hvS:.6f}, R {ConvexHull(R).volume:.6f} (ratio {hvS / ConvexHull(R).volume:.4f})')
res['symmetry_hz'] = hz.tolist(); res['R_hz'] = Rhz.tolist()
json.dump(res, open(sys.argv[1], 'w'), indent=1, default=float)
print('FINAL ok' if ok else 'FINAL FAIL')
