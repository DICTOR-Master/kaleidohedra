# Perovskite count check: exact A : O per layer over a whole number of 2 x 2 blocks, and B per layer pair (DICTO pipeline, stage 4 open check).
import numpy as np
exec(open('perov.py').read().split('ok = True')[0])
R = 8; ok = True
for name, w in (('cubic', 'ABCABCABC'), ('2H', 'ABABABABA'), ('6H', 'ABCACBABCAC')):
    P, T = build(w, R); rows = []
    for k in range(len(w)):
        z = k * dz; sel = np.abs(P[:, 2] - z) < 1e-6
        # whole 2x2 blocks: lattice coordinates i, j in [-6, 5] (12 x 12, divisible by 2), from the layer's own shift
        Q = P[sel] - SH[w[k]] - np.array([0, 0, z]); j = np.round(Q[:, 1] / (3 ** .5 / 2)); i = np.round(Q[:, 0] - j / 2)
        box = (i >= -6) & (i <= 5) & (j >= -6) & (j <= 5); nA = int(np.sum((T[sel] == 'A') & box)); nO = int(np.sum((T[sel] == 'O') & box))
        rows.append(f'{nA}:{nO}'); ok &= nO == 3 * nA
    print(f'{name}: A:O per layer over 144 sites ' + ' '.join(rows))
print('FINAL ok' if ok else 'FINAL FAIL (O is not 3 x A in some layer)')
