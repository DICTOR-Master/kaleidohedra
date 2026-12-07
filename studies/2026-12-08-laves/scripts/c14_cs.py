# Coordination sequences of the Laves C14 (MgZn2) Frank-Kasper network, three sites (DICTO 8 Dec 2026: OEIS candidates). With Claude.
# Ideal geometry as c14.py; graph = the same three nearest distances as C15 (Mg-Mg, Zn-Zn, Mg-Zn): coordination 16 at Mg, 12 at Zn (checked).
# BFS on a large float patch (neighbours by distance, tolerance 1e-6), shells to n = 10; control: the same code on C15 must give A009931/A009930.
import itertools, numpy as np
from scipy.spatial import cKDTree
exec(open('c14.py').read().split('TM, TZ = tile(Mg)')[0])
ac = 2 ** .5; dMM, dZZ, dMZ = ac * 3 ** .5 / 4, ac * 2 ** .5 / 4, ac * 11 ** .5 / 8
R = 9; pts, typ = [], []
for p, t in [(m, 'M') for m in Mg] + [(z, 'Z') for z in Zn2a + Zn6h]:
    for i in range(-R, R + 1):
        for j in range(-R, R + 1):
            for k in range(-6, 7): pts.append(p + i * A1 + j * A2 + k * A3); typ.append(t)
P = np.array(pts); T = np.array(typ); tree = cKDTree(P)
def nb(i):
    out = []
    for j in tree.query_ball_point(P[i], dMM + 1e-6):
        if j == i: continue
        d = np.linalg.norm(P[j] - P[i]); want = dMM if T[i] == T[j] == 'M' else (dZZ if T[i] == T[j] == 'Z' else dMZ)
        if abs(d - want) < 1e-6: out.append(j)
    return out
def cs(i0, N):
    seen = {i0}; cur = [i0]; out = [1]
    for _ in range(N):
        nxt = []
        for i in cur:
            for j in nb(i):
                if j not in seen: seen.add(j); nxt.append(j)
        out.append(len(nxt)); cur = nxt
    return out
def at(p): return int(np.argmin(np.linalg.norm(P - p, axis=1)))
res = {}
for name, p in (('Mg 4f', Mg[0]), ('Zn 2a', Zn2a[0]), ('Zn 6h', Zn6h[0])):
    i = at(p); res[name] = cs(i, 10); print(f'{name}: coordination {len(nb(i))}; sequence', ','.join(map(str, res[name])))
ok = len(nb(at(Mg[0]))) == 16 and len(nb(at(Zn2a[0]))) == 12 and len(nb(at(Zn6h[0]))) == 12
print('FINAL ok' if ok else 'FINAL FAIL (coordination)')
