# Gap (d) by a Vacuus-Solid (DICTO 7 Dec 2026: "maybe a Vacuus could fit"). With Claude (Anthropic). Float.
# Definition (#123 §3, quoted in study 2026-12-04-ekp-vacuus): tip c_f = lam n_f / d_f on each face axis, pit = pyramid (face, tip),
# t = lam / min_f d_f^2 (t = 0 tips at O, t = 1 pits close). Hulls P: as gap_d_seed.py (cycle planes under Th at phi-steps), with
# D0 ⊂ P ⊂ hull(Sunstar) and P touching the hull. For each P: t* = smallest t with no pit entering D0 (pits then touch D0).
import itertools, numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
src = open('gap_d_seed.py').read(); exec(src.split('hits = 0')[0])
hD0 = ConvexHull(D0); EqD = hD0.equations
def depth(Eq2):
    Eq = np.vstack([EqD, Eq2]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
found = 0; KS = [None, 0, 1, 2]
for ks in itertools.product(KS, repeat=5):
    use = [(name, ORB[name][0], ORB[name][1] * phi ** k) for name, k in zip(ORB, ks) if k is not None]
    if not use: continue
    N = np.vstack([n for _, n, _ in use]); d = np.concatenate([[h] * len(n) for _, n, h in use])
    if ((D0 @ N.T) > d + 1e-9).any(): continue
    try: V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    except Exception: continue
    if not np.isfinite(V).all() or np.abs(V).max() > 50: continue
    if ((V @ Hn.T) > Hh + 1e-9).any() or not ((V @ Hn.T) > Hh - 1e-9).any(): continue
    faces = []
    for n, h in zip(N, d):
        on = np.array([p for p in V if abs(n @ p - h) < 1e-9])
        if len(on) >= 3: faces.append((n, h, on))
    dmin = min(h for _, h, _ in faces)
    def bad(t):
        lam = t * dmin ** 2
        return any(depth(ConvexHull(np.vstack([on, lam * n / h])).equations) > 1e-9 for n, h, on in faces)
    if bad(1.0): continue
    lo, hi = 0.0, 1.0
    for _ in range(40):
        m = (lo + hi) / 2
        if bad(m): lo = m
        else: hi = m
    t = hi; lam = t * dmin ** 2
    tips = [lam * n / h for n, h, _ in faces]
    onD = sum(1 for c in tips if np.isclose(np.linalg.norm(D0 - c, axis=1).min(), 0, atol=1e-7))
    found += 1
    print('VS FIT', dict(zip(ORB, ks)), f'faces {len(faces)}', f't* = {t:.10f}', f'(log_phi {np.log(t) / np.log(phi):.6f})',
          f'tips at D0 corners: {onD} of {len(tips)}', f'tip radii {sorted(set(np.round([np.linalg.norm(c) for c in tips], 6)))}', flush=True)
print('fits', found)
print('FINAL ok' if len(ORB['2f6'][0]) == 6 and len(ORB['3f8'][0]) == 8 else 'FINAL FAIL (orbit sizes)')
