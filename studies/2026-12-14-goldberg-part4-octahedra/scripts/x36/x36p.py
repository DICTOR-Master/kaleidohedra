# DICTO's reading (26 Dec): the drawn octagon is the 11-faced solid made of two copies of 8-XXXVI, cut along the base line.
# Fit the full drawn octagon to each 11-faced half of 16-I (X: z >= 0, Goldberg's p. 326 half; Y: y >= x) from every direction.
import numpy as np
exec(open('x36i.py').read().split("cands = {")[0])
oct8 = np.array([[2260,1310],[2570,1310],[2737,1470],[2740,1798],[2582,1960],[2267,1960],[2095,1806],[2100,1472]], float)
for name, extra in [("X z>=0", [0,0,-1,0]), ("Y y>=x", [1,-1,0,0]), ("16-I", None)]:
    V = dedup(verts(np.vstack([H16, [extra]]))) if extra else dedup(verts(H16))
    res = []
    for th in np.linspace(0, np.pi, 91):
        for ph in np.linspace(0, 2*np.pi, 181):
            v = np.array([np.sin(th)*np.cos(ph), np.sin(th)*np.sin(ph), np.cos(th)])
            e1 = np.cross(v, [0.31, 0.52, 0.79]); e1 /= np.linalg.norm(e1); e2 = np.cross(v, e1)
            sc = match(outline(np.stack([V @ e1, V @ e2], 1)), oct8)
            if sc < 1e8: res.append((round(sc, 1), tuple(np.round(v, 3))))
    res.sort(); print(name, code(V)[3], "best:", res[:4])
