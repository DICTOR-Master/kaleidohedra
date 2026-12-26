# DICTO 26 Dec: "reminds me of our 9 and 11 faced solids that made every type of ice crystal". Test the hexagonal-ice
# (lonsdaleite) oxygen cell -- DICTO's 11-faced three-heptahedra solid -- against Goldberg's 8-XXXVI drawing.
import numpy as np, itertools
from scipy.spatial import Voronoi
exec(open('x36i.py').read().split("cands = {")[0])
c = np.sqrt(8/3); u = 3/8
A = np.array([[1,0,0],[-0.5,np.sqrt(3)/2,0],[0,0,c]])
basis = [(1/3,2/3,0),(2/3,1/3,0.5),(1/3,2/3,u),(2/3,1/3,0.5+u)]
pts = np.array([np.array([i+f[0], j+f[1], k+f[2]]) @ A for i in range(-3,4) for j in range(-3,4) for k in range(-2,3) for f in basis])
cen = np.array([1/3,2/3,0]) @ A
d = np.linalg.norm(pts - cen, axis=1); o = np.argsort(d); pts = pts[o]
print("bond lengths:", np.round(d[o][1:5], 6))
H = []
for p in pts[1:60]:
    n = p - cen; H.append(np.r_[n, -n @ (cen + p)/2])
Vc = dedup(verts(np.array(H))) - cen
print("hexagonal-ice cell:", code(Vc), "volume", round(ConvexHull(Vc).volume, 6))
V16 = dedup(verts(H16)); s = (ConvexHull(Vc).volume / ConvexHull(V16).volume) ** (1/3)
print("16-I scaled to the same volume: scale", round(s, 6), "(the two cells have equal volume: one atom each)")
oct8 = np.array([[2260,1310],[2570,1310],[2737,1470],[2740,1798],[2582,1960],[2267,1960],[2095,1806],[2100,1472]], float)
up6 = np.array([[2260,1310],[2570,1310],[2737,1470],[2740,1650],[2100,1650],[2100,1472]], float)
for name, target in (("full octagon", oct8), ("upper half (the piece)", up6)):
    res = []
    for th in np.linspace(0, np.pi, 91):
        for ph in np.linspace(0, 2*np.pi, 181):
            v = np.array([np.sin(th)*np.cos(ph), np.sin(th)*np.sin(ph), np.cos(th)])
            e1 = np.cross(v, [0.31, 0.52, 0.79]); e1 /= np.linalg.norm(e1); e2 = np.cross(v, e1)
            sc = match(outline(np.stack([Vc @ e1, Vc @ e2], 1)), target)
            if sc < 1e8: res.append((round(sc, 1), tuple(np.round(v, 2))))
    res.sort(); print("ice cell vs", name, ":", res[:2] if res else "no outline with that many corners")
