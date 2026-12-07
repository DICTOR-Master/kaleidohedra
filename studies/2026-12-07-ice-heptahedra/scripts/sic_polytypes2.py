# SiC polytypes from Zhdanov symbols (DICTO 7 Dec 2026: "move along with that and other materials"). With Claude (Anthropic). Float.
# Zhdanov (n1 n2 ...) -> h/c letters: each n gives 'h' followed by n-1 'c' (e.g. (22) = 4H = hchc, (33) = 6H = hcchcc, (32)3 = 15R);
# R polytypes repeat the block three times (letters cyclic). Cells used and heptahedron kinds as sic_polytypes.py. Controls: 4H and 6H
# must reproduce the first run (8 / 14 and 8 / 15); 3C (no h) is the cubic cell alone.
import itertools, numpy as np
src = open('ice_kinds_keyed_centroid.py').read(); exec(src.split('U0, U1 = set(), set()')[0])
KP = {name: keyed_pieces(F, name) for name, F in cellsF.items()}
Z = {'4H': ((2, 2), 1), '6H': ((3, 3), 1), '8H': ((4, 4), 1), '10H': ((5, 5), 1), '15R': ((3, 2), 3), '21R': ((3, 4), 3),
     '27R': ((2, 2, 2, 3), 3), '33R': ((3, 3, 3, 2), 3), '9R': ((2, 1), 3)}
def word(z, rep): return ''.join(('h' + 'c' * (n - 1)) for n in z) * rep
res = {}
for p, (z, rep) in Z.items():
    L = word(z, rep); used = set()
    for i in range(len(L)): used.add(L[i] + L[i - 1]); used.add(L[i] + L[(i + 1) % len(L)])
    U0 = set(); U1 = set()
    for c in used: U0 |= {s for s, _ in KP[c]}; U1 |= set(KP[c])
    res[p] = (len(U0), len(U1)); print(f'{p:4s} Zhdanov {str(z):14s} letters {L:33s} cells {sorted(used)}: {len(U0)} shapes, {len(U1)} keyed kinds')
ok = res['4H'] == (8, 14) and res['6H'] == (8, 15)
print('controls 4H, 6H reproduce the first run:', ok); print('FINAL ok' if ok else 'FINAL FAIL')
