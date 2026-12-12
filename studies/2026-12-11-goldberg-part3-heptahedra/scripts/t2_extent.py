# 7-II pilot: how large can the 4-copy cluster be in lattice coordinates, over the normal form's convex region? (float)
import numpy as np
exec(open('t2_pairs.py').read().split('tot = {}')[0])
rng = np.random.default_rng(5); ext_max = 0; worst = None; n = 0
while n < 20000:
    a2, b1, b2, lam = rng.uniform(-6, 6), rng.uniform(-6, 6), rng.uniform(-6, 6), rng.uniform(0.001, 0.999)
    P = member(a2, b1, b2, lam)
    if not convex_ccw(P): continue
    n += 1
    Cs = copies(P, a2, b1, b2); Li = np.linalg.inv(np.c_[[2.0, 0], [0, 2 * (a2 + b2)]])
    ext = max(np.abs(Li @ v).max() for Q in Cs for v in Q)
    if ext > ext_max: ext_max, worst = ext, (a2, b1, b2, lam)
print('convex members sampled', n, 'largest cluster extent in lattice coordinates', round(ext_max, 2), 'at', np.round(worst, 3))
