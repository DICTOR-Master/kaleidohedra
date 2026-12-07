# Centroid split (the foot of the perpendicular lies outside most faces of the ice cells: foot_check.py), otherwise as ice_kinds_keyed.py.
# How many heptahedron kinds build every ice stacking, unkeyed and KEYED (DICTO 7 Dec 2026, "heptahedra home"). With Claude (Anthropic).
# Foot-point split (ice_kinds2.py). A piece on a slanted hexagon edge (corners k, k+1) carries the key marks of that edge: inside the far
# half -> bump of the own letter; inside the near half -> socket of the neighbour letter; straddling -> both. Kind = (shape, marks).
import itertools, numpy as np
exec(open('ice_kinds2.py').read().split('for label, fn in')[0])
def keyed_pieces(F, t):
    out = []
    for f in F:
        n = np.cross(f[1] - f[0], f[2] - f[0]); n /= np.linalg.norm(n)
        if n @ f.mean(0) < 0: n = -n
        foot = f.mean(0); slanted = len(f) == 6 and abs(abs(n[2]) - 1) > 1e-6
        if slanted:
            best = max(range(6), key=lambda s: sum(abs(f[(s + q) % 6][2]) for q in range(3))); far = {(best + q) % 6 for q in range(3)}
        for k in range(len(f)):
            T = np.array([np.zeros(3), foot, f[k], f[(k + 1) % len(f)]])
            if abs(np.linalg.det(np.c_[T[1] - T[0], T[2] - T[0], T[3] - T[0]])) < 1e-9: continue
            mark = ''
            if slanted:
                ends = {k, (k + 1) % len(f)}
                mark = ('B' + t[0] if ends <= far else '') + ('S' + t[1] if not ends <= far and not (ends & far) else '') + ('B' + t[0] + 'S' + t[1] if ends & far and not ends <= far else '')
            out.append((sig(T), mark))
    return out
U0, U1 = set(), set()
for name, F in cellsF.items():
    P_ = keyed_pieces(F, name); U0 |= {s for s, _ in P_}; U1 |= set(P_)
    print(f'cell {name}: {len(P_)} pieces, {len({s for s, _ in P_})} shapes, {len(set(P_))} keyed kinds')
print(f'ALL ICE STACKINGS: unkeyed {len(U0)} kinds; keyed {len(U1)} kinds')
print("FINAL ok" if len(U0) >= 7 and len(U1) >= len(U0) else "FINAL FAIL")
