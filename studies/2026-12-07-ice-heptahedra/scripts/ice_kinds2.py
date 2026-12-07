# Fewer kinds? (DICTO 7 Dec 2026: "8 kinds is a lot"). Face point = CENTROID (as ice_kinds.py) vs the FOOT of the perpendicular from
# the atom (the midpoint towards the neighbouring atom: shared by both cells across a face). Union of kinds over the four ice cells.
# With Claude (Anthropic). Float.
import itertools, numpy as np
exec(open('ice_kinds.py').read().split('K = {}')[0])
def tets_foot(F):
    T = []
    for f in F:
        n = np.cross(f[1] - f[0], f[2] - f[0]); n /= np.linalg.norm(n); foot = n * (n @ f[0])
        for k in range(len(f)): T.append(np.array([np.zeros(3), foot, f[k], f[(k + 1) % len(f)]]))
    return T
for label, fn in (('centroid', tets), ('foot', tets_foot)):
    K = {}
    for name, F in cellsF.items():
        ks = {}
        for t in fn(F):
            if abs(np.linalg.det(np.c_[t[1] - t[0], t[2] - t[0], t[3] - t[0]])) < 1e-9: continue   # flat: foot on an edge line
            ks[sig(t)] = ks.get(sig(t), 0) + 1
        K[name] = ks
    U = set().union(*[set(k) for k in K.values()])
    print(f'{label}: kinds per cell ' + ', '.join(f'{n} {len(k)}' for n, k in K.items()) + f'; UNION {len(U)}')
print('FINAL ok' if len(cellsF) == 4 else 'FINAL FAIL')
