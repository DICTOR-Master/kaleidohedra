# EKP cell as a fair die (DICTO 7 Dec 2026). With Claude (Anthropic).
# Fairness as in #35 / study 2026-11-18-fair-32-die: every face subtends the same solid angle 4π/N from the centre.
# Lines (pyritohedral, EKP orientation: cube corners (±1,±1,±1), dodecahedron normals ∝ cyclic (0,±1,±φ)):
#   dc : dodecahedron faces at distance 1, cube faces |x_k| <= mu        (12 + 6 = 18 faces)
#   do : dodecahedron faces at distance 1, octahedron faces |x|+|y|+|z| <= mu*sqrt3   (12 + 8 = 20 faces)
#   co : CONTROL cube at 1, octahedron |x|+|y|+|z| <= mu (must match fair_line.py co, Lucky 7)
import sys, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
from scipy.optimize import brentq
phi = (1 + 5 ** .5) / 2
def cyc(v): return [v, v[1:] + v[:1], v[2:] + v[:2]]
D = [np.array(w) / np.linalg.norm(w) for s1 in (1, -1) for s2 in (1, -1) for w in cyc([0, s1, s2 * phi])]
C = [s * np.eye(3)[k] for k in range(3) for s in (1, -1)]
O = [np.array(s) / 3 ** .5 for s in itertools.product((1, -1), repeat=3)]
def faces_of(fams):
    N = np.array([n for n, d, _ in fams]); d = np.array([d for _, d, _ in fams]); lab = [l for _, _, l in fams]
    hs = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)); V = hs.intersections; out = []
    for i in range(len(N)):
        on = [p for p in V if abs(N[i] @ p - d[i]) < 1e-9]
        if len(on) < 3: out.append((lab[i], 0.0)); continue
        on = np.array(on); c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(N[i], u)
        on = on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))]; om = 0.0
        for k in range(len(on)):
            a, b = c, on[k]; e = on[(k + 1) % len(on)]
            num = a @ np.cross(b, e); den = np.linalg.norm(a) * np.linalg.norm(b) * np.linalg.norm(e) + (a @ b) * np.linalg.norm(e) + (a @ e) * np.linalg.norm(b) + (b @ e) * np.linalg.norm(a)
            om += 2 * np.arctan2(abs(num), den)
        out.append((lab[i], om))
    return out
def fams(line, mu):
    if line == 'dc': return [(n, 1.0, 'D') for n in D] + [(n, mu, 'C') for n in C]
    if line == 'do': return [(n, 1.0, 'D') for n in D] + [(n, mu, 'O') for n in O]
    if line == 'co': return [(n, 1.0, 'C') for n in C] + [(n, mu / 3 ** .5, 'O') for n in O]
def gap(line, mu):
    F = faces_of(fams(line, mu)); N = len(F); lab0 = F[0][0]
    a = [om for l, om in F if l == lab0]; return np.mean(a) - 4 * np.pi / N, F
ok = True
for line in sys.argv[1:] or ['co', 'dc', 'do']:
    grid = np.linspace(0.5, 3.0, 2001); prev = None; roots = []
    for mu in grid:
        try:
            g, F = gap(line, mu)
            if min(om for _, om in F) <= 1e-12: prev = None; continue
        except Exception: prev = None; continue
        if prev is not None and np.sign(g) != np.sign(prev[1]): roots.append(brentq(lambda m: gap(line, m)[0], prev[0], mu, xtol=1e-14))
        prev = (mu, g)
    for r in roots:
        g, F = gap(line, r); oms = [om for _, om in F]
        print(f'{line}: fair at mu = {r:.12f}; {len(F)} faces; solid angles spread {max(oms) - min(oms):.2e} (4π/N = {4*np.pi/len(F):.10f})')
    if not roots: print(f'{line}: no fair member with all faces present on mu in [0.5, 3]')
    if line == 'co' and not roots: ok = False
print('FINAL ok' if ok else 'FINAL FAIL (control)')
