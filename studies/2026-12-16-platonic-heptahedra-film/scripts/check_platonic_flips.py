"""Platonic heptahedra film (DICTO 16 Dec 2026: one film, D·I·C·T·O order, each solid building with shells and flips as in the
Penta-die film). First step: do the shells and flips fit for I, C, T, O? (D = the Penta-die film's control, clean to shell 3.)
Pieces: the #126 heptahedra of each regular solid (cone from the centre over each face, the face split at its centre; each cone
tetrahedron cut at three corners by a third), their copies through shell S by the shell rule, and the flip of every one (point
reflection through its parallelepiped centre). Same code and LP overlap depth as the Penta-die film's check_shell_flips.py (run from
studies/2026-12-05-penta-die-heptahedra). Control: the regular dodecahedron first (must be clean, as recorded). Double precision.
With Claude (Anthropic). Usage: check_platonic_flips.py S"""
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
sys.argv = [sys.argv[0]] + sys.argv[1:2]
exec(open('/tmp/hnet/pdfilm/check_shell_flips.py').read().split("ok1 = check(")[0])
def faces_of(V):
    H = ConvexHull(V); groups = {}
    for eq, simp in zip(H.equations, H.simplices):
        key = tuple(np.round(eq, 6)); groups.setdefault(key, set()).update(simp)
    F = []
    for key, idx in groups.items():
        idx = list(idx); n = np.array(key[:3]); c = V[idx].mean(0); u = V[idx[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2((V[i] - c) @ w, (V[i] - c) @ u)); F.append(idx)
    return F
phi = (1 + 5 ** 0.5) / 2
SOL = {'I': np.array([p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1, s2 * phi), (s1, s2 * phi, 0), (s2 * phi, 0, s1))], float),
       'C': np.array(list(itertools.product((1, -1), repeat=3)), float),
       'T': np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float),
       'O': np.array([(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)], float)}
ok = check(tets(DV, DF), 'CONTROL dodecahedron')
for nm in 'ICTO':
    V = SOL[nm]; F = faces_of(V); print(f'{nm}: {len(V)} corners, {len(F)} faces, {sum(len(f) for f in F)} heptahedra', flush=True)
    ok &= check(tets(V, F), nm)
print('FINAL ok (control clean; I, C, T, O clean)' if ok else 'FINAL FAIL (see overlapping pairs)')
