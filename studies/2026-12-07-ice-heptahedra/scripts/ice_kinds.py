# Heptahedra of all four oxygen cells of ice stacking (DICTO 7 Dec 2026: "move forward with research: ice"). With Claude (Anthropic).
# Each cell (ice_mixed.py contexts) split from its atom into tetrahedra (atom, face centroid, two neighbouring corners), #126 cut.
# Kinds by sorted edge lengths (mirror images together). Reports kinds per cell, the union over all four (the piece set for every
# cubic/hexagonal stacking), and which kinds are shared. Float.
import itertools, numpy as np
exec(open('render_ice_cells.py').read().split('import matplotlib')[0])
def tets(F):
    T = []
    for f in F:
        c = f.mean(0)
        for k in range(len(f)): T.append(np.array([np.zeros(3), c, f[k], f[(k + 1) % len(f)]]))
    return T
sig = lambda t: tuple(np.round(sorted(np.linalg.norm(t[i] - t[j]) for i in range(4) for j in range(i + 1, 4)), 5))
cellsF = {}
Pq, lq = build(list('ABCABCABCABC')); iq = {l: t for t, l in enumerate(lq)}; cellsF['cc'] = polys(Pq, iq[(6, 0, 0, 0)])
Pq, lq = build(list('ABABABABABAB')); iq = {l: t for t, l in enumerate(lq)}; cellsF['hh'] = polys(Pq, iq[(6, 0, 0, 0)])
for key, name in ((('h', 'c'), 'hc'), (('c', 'h'), 'ch')):
    i, kk = want[key]; cellsF[name] = polys(P, idx[(i, kk, 0, 0)])
K = {}
for name, F in cellsF.items():
    T = tets(F); ks = {}
    for t in T: ks[sig(t)] = ks.get(sig(t), 0) + 1
    K[name] = ks
    print(f'cell {name}: {len(F)} faces, {len(T)} heptahedra in {len(ks)} kinds {sorted(ks.values())}')
U = set().union(*[set(k) for k in K.values()])
print(f'UNION over the four cells: {len(U)} kinds (the piece set for every cubic/hexagonal ice stacking)')
for s in sorted(U, key=lambda s: -sum(1 for k in K.values() if s in k)):
    where = [n for n, k in K.items() if s in k]; print(f'  kind in {len(where)} cells: {", ".join(where)}')
print('FINAL ok' if len(cellsF) == 4 and all(len(F) in (11, 13, 14, 16) for F in cellsF.values()) else 'FINAL FAIL')
