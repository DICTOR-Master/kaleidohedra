# Reverse-engineer gap (d) (DICTO 7 Dec 2026: "reverse engineer the gaps to seed the solid that is required"). With Claude (Anthropic).
# Search: polyhedra from the cycle's plane directions under Th, each orbit absent or at phi^k times its ladder base distance
# (five-fold: D0 inradius; three-fold: I0 inradius; two-fold: phi = the shared midsphere), k = -1..3. Keep P with D0 ⊂ P ⊂ hull(Sunstar)
# touching both (a D0 corner on P's boundary, a P corner on the hull). Report face orbits and solid-angle shares (fair if all equal).
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
exec(open('gap_d_fit.py').read().split('C = np.vstack')[0])
I0 = Is; hI = ConvexHull(I0); rI = -hI.equations[0, 3]
I3 = np.unique(np.round(hI.equations[:, :3], 9), axis=0)                               # 20 three-fold normals
F5 = Dn                                                                                  # 12 five-fold normals
E2 = []
for a, b in itertools.combinations(range(12), 2):
    if abs(np.linalg.norm(I0[a] - I0[b]) - 2) < 1e-9: m = (I0[a] + I0[b]) / 2; E2.append(m / np.linalg.norm(m))
E2 = np.array(E2)                                                                        # 30 two-fold normals
ax = lambda n: np.isclose(np.abs(n), 1).any() if False else None
cubeish = lambda n: np.allclose(np.abs(n), 1 / 3 ** .5)                                  # three-fold along cube diagonals (8)
coord = lambda n: np.isclose(np.abs(n).max(), 1)                                         # two-fold along coordinate axes (6)
ORB = {'5f': (F5, rD), '3f8': (np.array([n for n in I3 if cubeish(n)]), rI), '3f12': (np.array([n for n in I3 if not cubeish(n)]), rI),
       '2f6': (np.array([n for n in E2 if coord(n)]), phi), '2f24': (np.array([n for n in E2 if not coord(n)]), phi)}
print({k: len(v[0]) for k, v in ORB.items()})
def omega(Vf, c):
    om = 0.0
    for k in range(len(Vf)):
        a, b, e = c, Vf[k], Vf[(k + 1) % len(Vf)]
        num = a @ np.cross(b, e); den = np.linalg.norm(a) * np.linalg.norm(b) * np.linalg.norm(e) + (a @ b) * np.linalg.norm(e) + (a @ e) * np.linalg.norm(b) + (b @ e) * np.linalg.norm(a)
        om += 2 * np.arctan2(abs(num), den)
    return om
hits = 0; KS = [None, -1, 0, 1, 2, 3]
for ks in itertools.product(KS, repeat=5):
    use = [(name, ORB[name][0], ORB[name][1] * phi ** k) for name, k in zip(ORB, ks) if k is not None]
    if not use: continue
    N = np.vstack([n for _, n, _ in use]); d = np.concatenate([[h] * len(n) for _, n, h in use])
    if (np.abs(N @ np.ones(3)) < 0).any(): continue
    if ((D0 @ N.T) > d + 1e-9).any(): continue                                           # D0 inside P
    try: V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    except Exception: continue
    if not np.isfinite(V).all() or np.abs(V).max() > 50: continue
    if ((V @ Hn.T) > Hh + 1e-9).any(): continue                                           # P inside hull
    tD = ((D0 @ N.T) > d - 1e-9).any(); tH = ((V @ Hn.T) > Hh - 1e-9).any()
    if not (tD and tH): continue
    shares = {}; present = []
    for name, n_, h in use:
        for n in n_:
            on = [p for p in V if abs(n @ p - h) < 1e-9]
            if len(on) < 3: continue
            on = np.array(on); c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
            on = on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))]
            shares.setdefault(name, []).append(omega(on, n * h))
    nf = sum(len(v) for v in shares.values()); per = {k: round(np.mean(v) / (4 * np.pi / nf), 6) for k, v in shares.items()}
    fair = all(abs(x - 1) < 1e-6 for x in per.values())
    hits += 1
    print('HIT', dict(zip(ORB, ks)), f'faces {nf}', {k: len(v) for k, v in shares.items()}, 'share/(4pi/N)', per, 'FAIR' if fair else '')
print('hits', hits); print('FINAL ok' if len(ORB['3f8'][0]) == 8 and len(ORB['2f6'][0]) == 6 and len(E2) == 30 else 'FINAL FAIL (orbit sizes)')
