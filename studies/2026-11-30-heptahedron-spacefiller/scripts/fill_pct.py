# How much of its convex hull does each heptahedra body fill? (1 Dec 2026, DICTO "I need volume percentages how much space do these
# fill in their hull forms"; with Claude (Anthropic)). Body = all cut pieces of the solid = 8/9 of the solid (each corner cut is 1/27).
import sys, numpy as np
from scipy.spatial import ConvexHull
sys.argv = ['x', '0']; src = open('shells_any.py').read(); exec(src[:src.index('for name in sys.argv[2:]')])
cut3 = lambda T: [np.array(T[0])] + [np.array(T[0]) + s * (np.array(T[m]) - np.array(T[0])) for m in (1, 2, 3) for s in (2 / 3,)] 
def cutpts(T):   # vertices of the cut piece: kept corner, and each outer corner X replaced by its three 1/3 points
    T = [np.array(x, float) for x in T]; P = [T[0]]
    for m in (1, 2, 3):
        for n in range(4):
            if n != m: P.append(T[m] + (T[n] - T[m]) / 3)
    return P
RES = []
def row(name, tets):
    vs = sum(abs(np.linalg.det(np.array([T[1] - T[0], T[2] - T[0], T[3] - T[0]]))) / 6 for T in map(lambda T: [np.array(x, float) for x in T], tets))
    body = 8 / 9 * vs; hull = ConvexHull(np.vstack([cutpts(T) for T in tets])).volume
    RES.append(body / hull); print(f"{name:28s} body/hull {100 * body / hull:7.3f}%   hull/solid {100 * hull / vs:7.3f}%")
L2 = open('layer2.py').read(); exec(L2.split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids()
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']: row(nm, S[nm])
for k in ARCH: row(k.split(' (')[0], cat_tets(k.split(' (')[0]))
for k in ARCH11: row(k, arch_tets(k))
print("FINAL ok" if len(RES) == 23 and all(0.8 < r <= 1 + 1e-9 for r in RES) else "FINAL FAIL")
