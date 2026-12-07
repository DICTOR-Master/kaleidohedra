# The three candidates (DICTO 8 Dec 2026: "check the other three first"). With Claude (Anthropic). Float.
# (1) 6H perovskite (hexagonal BaTiO3) B-O net: every B and O near the middle, sequences grouped into site classes (to n = 12);
# (2) MoS2 layer: Mo and S sequences to n = 30 for comparison with the OEIS entries of the Dual(3.6.3.6) tiling.
import numpy as np
src = open('seqs.py').read(); exec(src.split('res = {}')[0])
src2 = open('../../2026-12-08-perovskite/scripts/perov.py').read(); exec(src2.split('ok = True')[0])
P, T = build('ABCACBABCACBABCAC', 12); sel = np.where(T != 'A')[0]; Q = P[sel]; Tq = T[sel]; mid = np.array([0, 0, 8 * dz])
for t in ('B', 'O'):
    cand = np.where(Tq == t)[0]; cand = cand[np.argsort(np.linalg.norm(Q[cand] - mid, axis=1))][:30]; cls = {}
    for c in cand: s = tuple(cs(Q, int(c), 2 ** -.5, 10)); cls[s] = cls.get(s, 0) + 1
    for s, k in cls.items(): print(f'6H {t} class ({k} of 30 sampled): {",".join(map(str, s))}')
a = 3.16; zS = 1.59; A1 = np.array([a, 0, 0]); A2 = np.array([a / 2, a * 3 ** .5 / 2, 0]); bnd = (a * a / 3 + zS * zS) ** .5
L = []; [L.extend([i * A1 + j * A2, i * A1 + j * A2 + (A1 + A2) / 3 + [0, 0, zS], i * A1 + j * A2 + (A1 + A2) / 3 - [0, 0, zS]]) for i in range(-40, 41) for j in range(-40, 41)]
L = np.array(L)
print('MoS2 Mo:', ','.join(map(str, cs(L, int(np.argmin(np.linalg.norm(L, axis=1))), bnd, 30))))
print('MoS2 S :', ','.join(map(str, cs(L, int(np.argmin(np.linalg.norm(L - ((A1 + A2) / 3 + [0, 0, zS]), axis=1))), bnd, 30))))
print('FINAL ok' if len(L) > 0 else 'FINAL FAIL')
