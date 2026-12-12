# 7-II normal form pilot (12 Dec 2026; with Claude (Anthropic)). Type-2 tiling (t2_explore.py, 10 of 10 generic pentagons):
# the half-turn about the midpoint of AB and the glide gamma with gamma(D) = A, gamma(C) = E. Normal form: gamma(x, y) =
# (x + 1, -y); A = (0, a2), D = gamma^-1(A) = (-1, -a2); C on the segment from B to D' = gamma^-1(D) = (-2, a2)
# (the angle condition C + E = pi), C = B + lam (D' - B); E = gamma(C). Free: a2, b1, b2, lam (four, as the type).
# Checks for random convex members: type-2 conditions; the group's distinct linear parts (expect 4); its translations
# (a lattice); cell area = 4 x pentagon area; tiling grown to radius 8 (separating-line overlap test).
import numpy as np, itertools
cr2 = lambda u, v: u[0] * v[1] - u[1] * v[0]
exec(open('t2_explore.py').read().split('found = {}')[0])
src = open('t2_explore.py').read()
exec(src[src.index('def iso_pts'):src.index('inv = lambda')])
exec('inv = lambda g: (g[0].T, -g[0].T @ g[1])\ndef compose(g, h): return (g[0] @ h[0], g[0] @ h[1] + g[1])')
rng = np.random.default_rng(7)
def member(a2, b1, b2, lam):
    A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2])
    C = B + lam * (Dp - B); E = np.array([C[0] + 1, -C[1]]); return np.array([A, B, C, D, E])
def convex_ccw(P):
    cr = [cr2(P[(i + 1) % 5] - P[i], P[(i + 2) % 5] - P[(i + 1) % 5]) for i in range(5)]
    return all(c > 1e-3 for c in cr)
def angle(P, k):
    u, v = P[(k + 1) % 5] - P[k], P[(k - 1) % 5] - P[k]; return np.arccos(u @ v / np.linalg.norm(u) / np.linalg.norm(v))
good = 0; tries = 0; ok = True
while good < 8 and tries < 20000:
    tries += 1
    a2, b1, b2, lam = rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(-3, 3), rng.uniform(0.02, 0.98)
    P = member(a2, b1, b2, lam)
    if not convex_ccw(P): continue
    good += 1
    cond = abs(angle(P, 2) + angle(P, 4) - np.pi) < 1e-9 and abs(np.linalg.norm(P[4] - P[0]) - np.linalg.norm(P[3] - P[2])) < 1e-9
    sig = iso_pts(P[0], P[1], P[1], P[0], False); gam = (np.array([[1.0, 0], [0, -1]]), np.array([1.0, 0]))
    assert np.allclose(gam[0] @ P[3] + gam[1], P[0]) and np.allclose(gam[0] @ P[2] + gam[1], P[4])
    res = test_gens(P, [sig, gam, inv(gam)], 8.0)
    # group elements: linear parts and translations
    G = [(np.eye(2), np.zeros(2))]
    for _ in range(4):
        G = G + [compose(g, h) for g in G for h in (sig, gam, inv(gam))]
        uniq = []
        for g in G:
            if not any(np.allclose(g[0], u[0]) and np.allclose(g[1], u[1]) for u in uniq): uniq.append(g)
        G = uniq
    lin = []
    for g in G:
        if not any(np.allclose(g[0], u) for u in lin): lin.append(g[0])
    T = [g[1] for g in G if np.allclose(g[0], np.eye(2)) and np.linalg.norm(g[1]) > 1e-9]
    # two shortest independent translations
    T = sorted(T, key=np.linalg.norm); t1 = T[0]; t2 = next(t for t in T if abs(cr2(t1, t)) > 1e-6)
    area_cell = abs(cr2(t1, t2)); areaP = 0.5 * abs(sum(cr2(P[i], P[(i + 1) % 5]) for i in range(5)))
    print(f'type-2 conditions {cond}; tiles {res}; linear parts {len(lin)}; t1 {np.round(t1, 4)} t2 {np.round(t2, 4)}; cell / pentagon {area_cell / areaP:.6f}')
    ok &= cond and res == 'tiles' and len(lin) == 4 and abs(area_cell / areaP - 4) < 1e-6
print('members tested', good, 'FINAL ok' if ok and good == 8 else 'FINAL fail')
