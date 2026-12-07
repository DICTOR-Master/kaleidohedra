# Third method for the 8H OEIS candidates (DICTO 8 Dec 2026): count CELLS of the heptahedron model shell by shell. Each atom is its cell (the
# union of its DICTO heptahedra with the cut-off pits restored, i.e. the Voronoi cell); two cells are neighbours iff they share a face with
# 6 or more corners (the bond faces: hexagons and nine-gons). No bond lengths are used. Compare with the 8H sequences (sic8h_checks.out).
# With Claude (Anthropic). Float. Control: the same count on 3C (diamond) must give A008253 (1,4,10... no: 1,4,12,24,42,64,92,124).
import itertools, numpy as np
from scipy.spatial import Voronoi
exec(open('ice_mixed.py').read().split('random.seed(7)')[0])
def cellcount(word, reps, N):
    seq = list(word * reps); P, lab = build(seq)          # build() from ice_mixed.py: lateral range +-4
    V = Voronoi(P); adj = {i: set() for i in range(len(P))}
    for (p, q), rv in zip(V.ridge_points, V.ridge_vertices):
        if -1 in rv: continue
        if len(rv) >= 6: adj[p].add(q); adj[q].add(p)
    mid = len(seq) // 2; idx = {l: j for j, l in enumerate(lab)}; out = {}
    for k in range(mid, mid + len(word)):
        for u in (0, 1):
            j0 = idx[(k, u, 0, 0)]; seen = {j0}; cur = [j0]; s = [1]
            for _ in range(N):
                nxt = [q for p in cur for q in adj[p] if q not in seen]; nxt = list(dict.fromkeys(nxt)); seen.update(nxt); s.append(len(nxt)); cur = nxt
            out.setdefault(tuple(s), []).append((k % len(word), u))
    return out
ctrl = cellcount('ABC', 6, 6); okc = [1, 4, 12, 24, 42, 64, 92] in [list(s) for s in ctrl]
print('control 3C (diamond):', list(ctrl), '->', okc)
res = cellcount('ABACBABC', 3, 6)
for s, who in res.items(): print('8H cells:', ','.join(map(str, s)), who)
print('FINAL ok' if okc else 'FINAL FAIL (control)')
