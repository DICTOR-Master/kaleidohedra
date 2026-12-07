# Barium check (DICTO 8 Dec 2026: "check barium now"): every A (Ba) in the built perovskite polytypes must have 12 nearest neighbours at the
# close-packing distance 1, all of them O (6 in its layer, 3 above, 3 below), no Ba and no B among them. With Claude (Anthropic).
import numpy as np
from scipy.spatial import cKDTree
exec(open('perov.py').read().split('ok = True')[0])
ok = True
for name, w in (('cubic', 'ABCABCABC'), ('2H', 'ABABABABA'), ('6H', 'ABCACBABCAC')):
    P, T = build(w); tree = cKDTree(P); mid = 4.5 * dz; bad = 0; n = 0
    for j in np.where((T == 'A') & (np.abs(P[:, 2] - mid) < 2.6 * dz) & (np.linalg.norm(P[:, :2], axis=1) < 3))[0]:
        nb = [q for q in tree.query_ball_point(P[j], 1 + 1e-6) if q != j]
        if not (len(nb) == 12 and all(T[q] == 'O' for q in nb)): bad += 1
        n += 1
    print(f'{name}: {n} Ba checked, {bad} without exactly 12 O neighbours'); ok &= bad == 0 and n > 0
print('FINAL ok' if ok else 'FINAL FAIL')
