"""Correction test (16 Dec 2026): hexpairs.py joined the CORES (truncated tetrahedra, field 'C') across their shared hexagons, not the
pieces. Here: pairs of PIECES (heptahedra, field 'V') whose own hexagonal faces coincide; union convex? its corners, faces, face normals
(stella octangula test: normals of type (+-1,+-1,+-1)); point reflection through the hexagon centre? With Claude (Anthropic)."""
import os, sys, numpy as np, itertools
from collections import Counter
from scipy.spatial import ConvexHull
sys.argv = [sys.argv[0], '3', '4', '4']
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
fl = lambda v: tuple(float(x) for x in v)
for unit in ('ccc', 'hh', 'hc'):
    L = 6 * len(unit) + 5; P = apply_word(build(L, 4), (unit * L)[:L - 1])
    hexface = {}
    for i, q in enumerate(P):
        for fc in q['Fc']:
            if len(fc) == 6: hexface.setdefault(frozenset(fl(v) for v in fc), []).append(i)
    res = Counter(); shared_n = Counter(len(v) for v in hexface.values())
    for f, ids in hexface.items():
        if len(ids) != 2: continue
        i, j = ids; Vi = np.array([fl(v) for v in P[i]['V']]); Vj = np.array([fl(v) for v in P[j]['V']])
        h = ConvexHull(np.r_[Vi, Vj]); conv = abs(h.volume - ConvexHull(Vi).volume - ConvexHull(Vj).volume) < 1e-6
        m = np.array(list(f)).mean(0); pr = all(np.min(np.linalg.norm(Vj - (2 * m - v), axis=1)) < 1e-6 for v in Vi)
        if conv:
            N = sorted({tuple(np.round(e[:3] / np.abs(e[:3]).max(), 4)) for e in h.equations})
            stella = all(sorted(np.abs(n)) == [1, 1, 1] for n in N)
            res[(f'convex, {len(set(h.vertices))} corners, {len(N)} face planes', 'normals all (+-1,+-1,+-1)' if stella else 'other normals', f'point reflection {pr}')] += 1
        else: res[('not convex', f'point reflection {pr}')] += 1
    print(unit, '| pieces per hexagon face:', dict(shared_n), '|', dict(res), flush=True)
