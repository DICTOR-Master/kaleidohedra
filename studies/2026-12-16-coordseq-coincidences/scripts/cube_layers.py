import itertools, numpy as np, os
exec(open('atom_cubes.py').read().split('NB = int')[0])
A = 4 / 3 ** .5
for u in (0, 1):
    S = shells('ABC', 3, u, 8); V = [v for sh in S for v in sh]; P = np.array([pos(v) for v in V]); O = P[0]
    idx = {tuple(np.round(q, 5)): v for q, v in zip(P, V)}
    W = [q - O for q in P[1:] if abs(np.linalg.norm(q - O) - A) < 1e-5]
    for x, y, z in itertools.combinations(W, 3):
        if abs(x @ y) < 1e-6 and abs(x @ z) < 1e-6 and abs(y @ z) < 1e-6:
            C = [O + c for c in (0 * x, x, y, z, x + y, x + z, y + z, x + y + z)]
            if all(tuple(np.round(c, 5)) in idx for c in C):
                L = sorted((idx[tuple(np.round(c, 5))][0] - 3, idx[tuple(np.round(c, 5))][3]) for c in C)
                print('upper' if u else 'lower', 'cube corners (bilayer offset, u):', L)
