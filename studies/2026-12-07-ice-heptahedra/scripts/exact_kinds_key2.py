# Heptahedron kinds of the four ice cells with the key of exact_key.py (bumps on the two corners of a slanted hexagon away from the
# cell's vertical bond, sockets on the two toward it, level corners bare). DICTO 8 Dec 2026. With Claude (Anthropic). Exact (Fractions).
# Each cell coned from its atom, every face split from its centroid into triangles; the tetrahedron (atom, centroid, two face corners)
# with the atom as kept corner is cut as in #126. Kind = exact congruence class of the tetrahedron with the kept corner fixed (min over
# relabellings of the other three corners of the six labelled squared edge lengths; this determines it up to isometry, so mirror images
# are counted together). Keyed kind = kind + the unordered pair of key marks at its two face corners (only on slanted hexagons).
# Control: the unkeyed count must reproduce the 8 shapes of exact_kinds_centroid.py (sympy), and 60, 48, 54, 54 pieces per cell.
import itertools
from fractions import Fraction as Fr
from exact_ice import exact_cell, hl, dot, sub
WORDS = {'cc': 'ABCABCA', 'hh': 'BABABAB', 'hc': 'CABABCA', 'ch': 'ABCABAB'}    # upper atom of layer 3: own A, bonded side B
O = (Fr(0), Fr(0), Fr(0)); U0, U1 = set(), set(); ok = True; per = {}
for t, w in WORDS.items():
    ok &= hl(w, 3) + hl(w, 4) == t
    C = exact_cell(w, 3, 1); kinds, kk, n = set(), set(), 0
    for q, f in C['faces'].items():
        P = [C['corners'][a] for a in f]; g = tuple(sum(p[s] for p in P) / len(P) for s in range(3)); v = C['nbr'][q]
        slanted = len(f) == 6 and (v[0], v[1]) != (0, 0)
        def mk(p):
            if not slanted or p[2] == g[2]: return 'bare'
            return ('bump ' + t[0]) if p[2] > g[2] else ('sock ' + t[1])     # upper atom: vertical bond below, away = above
        for s in range(len(P)):
            T = [O, g, P[s], P[(s + 1) % len(P)]]; n += 1
            D = {(i, j): dot(sub(T[i], T[j]), sub(T[i], T[j])) for i in range(4) for j in range(4) if i != j}
            sig = min(tuple(D[(o[i], o[j])] for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
            mark = tuple(sorted((mk(P[s]), mk(P[(s + 1) % len(P)])))) if slanted else ()
            kinds.add(sig); kk.add((sig, mark))
    per[t] = (n, len(kinds), len(kk)); U0 |= kinds; U1 |= kk
    print(f'cell {t}: {n} heptahedra, {len(kinds)} shapes, {len(kk)} keyed kinds')
print(f'all four cells: {len(U0)} shapes, {len(U1)} keyed kinds (new key)')
ctl = len(U0) == 8 and [per[t][0] for t in ('cc', 'hh', 'hc', 'ch')] == [60, 48, 54, 54] and [per[t][1] for t in ('cc', 'ch', 'hc', 'hh')] == [3, 4, 7, 6]
print('control (8 shapes; 60, 48, 54, 54 pieces; shapes per cell cc 3, ch 4, hc 7, hh 6 as exact_kinds_centroid.py):', ctl)
print('FINAL ok' if ok and ctl else 'FINAL FAIL')
