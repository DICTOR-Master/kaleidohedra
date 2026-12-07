# Does the foot of the perpendicular from the atom lie inside every face of the four ice cells? (If not, the foot-point split used for
# Proposition 5 of the ice paper does not tile the cell.) Also the volume share of the foot-split heptahedra (8/9 iff they tile).
# With Claude (Anthropic). Float.
import numpy as np
exec(open('ice_kinds2.py').read().split('for label, fn in')[0])
from scipy.spatial import ConvexHull
bad_total = 0
for name, F in cellsF.items():
    out = 0
    for f in F:
        n = np.cross(f[1] - f[0], f[2] - f[0]); n /= np.linalg.norm(n); foot = n * (n @ f[0]); c = f.mean(0)
        signs = [np.sign(np.cross(f[(k + 1) % len(f)] - f[k], foot - f[k]) @ n) for k in range(len(f))]
        if not (all(s >= 0 for s in signs) or all(s <= 0 for s in signs)): out += 1
    vt = sum(abs(np.linalg.det(np.c_[t[1] - t[0], t[2] - t[0], t[3] - t[0]])) / 6 for t in tets_foot(F)); cv = ConvexHull(np.vstack(F)).volume
    print(f'cell {name}: faces with the foot OUTSIDE: {out} of {len(F)}; foot-split pieces / cell volume = {vt / cv:.6f}'); bad_total += out
print('FINAL ok' if bad_total == 0 else 'FINAL: foot outside some faces: Proposition 5 counts must be redone with the centroid split')
