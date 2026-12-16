"""DICTO 16 Dec: "the 8 faced solid, is it related to stella octangula?" Face normals of the union of two #127 pieces sharing a hexagon
(3C and the eclipsed case): are its 8 face planes the 8 face planes of a stella octangula (normals +-(1,1,1) type)? Also: are the two
pieces point reflections of each other through the hexagon's centre? With Claude (Anthropic)."""
import os, sys, numpy as np, itertools
from scipy.spatial import ConvexHull
sys.argv = [sys.argv[0], '3', '4', '4']
exec(open('contacts.py').read().split("if __name__ == '__main__':")[0])
fl = lambda v: tuple(float(x) for x in v)
for unit in ('ccc', 'hh'):
    L = 6 * len(unit) + 5; P = apply_word(build(L, 4), (unit * L)[:L - 1]); E = contacts_exact(P)
    hexE = [(i, j) for i, j in E if len(set(P[i]['C']) & set(P[j]['C'])) == 6]
    seen = set()
    for i, j in hexE:
        Vi = np.array([fl(v) for v in P[i]['V']]); Vj = np.array([fl(v) for v in P[j]['V']])
        V = np.unique(np.r_[Vi, Vj].round(9), axis=0); h = ConvexHull(V)
        conv = abs(h.volume - ConvexHull(Vi).volume - ConvexHull(Vj).volume) < 1e-6
        N = sorted({tuple(np.round(e[:3] / np.abs(e[:3]).max(), 4)) for e in h.equations})
        shared = np.array([fl(v) for v in set(P[i]['C']) & set(P[j]['C'])]); m = shared.mean(0)
        pr = all(np.min(np.linalg.norm(Vj - (2 * m - v), axis=1)) < 1e-6 for v in Vi)
        k = (conv, tuple(N), pr)
        if k in seen: continue
        seen.add(k); print(unit, 'convex' if conv else 'NOT convex', '| point reflection through hexagon centre:', pr, '| face normals:', N if conv else '-')
