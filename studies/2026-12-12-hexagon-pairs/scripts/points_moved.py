# DICTO 12 Dec 2026: "if you put them back at the now truncated ends it becomes a parallelepiped". The two points removed from
# the six-ball pair, put back on the two far triangle ends (corner Z of each piece). Pilot (float 1e-9; reasons exact in the
# README): faces, convexity, volume vs the brick lattice cell; and the point at O is a translate of the corner at Z by (2/3)Z.
# With Claude (Anthropic).
import sys, numpy as np
from scipy.spatial import ConvexHull
exec(open(sys.argv[1]).read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); ok = True
def cutset(T, which):  # tetrahedron T (list of 4) cut at the corners in `which` (indices) at 1/3, the others kept
    pts = []
    for i in range(4):
        if i in which: pts += [2 / 3 * T[i] + 1 / 3 * T[j] for j in range(4) if j != i]
        else: pts.append(T[i])
    return np.array(pts)
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    T0 = np.array(S[nm][0]); O = T0[0]; T = [t - O for t in T0]; Ov, X, Y, Z = T
    A = cutset(T, (0, 1, 2)); m = (X + Y) / 3; B = 2 * m - A          # kept corner Z; turned through m
    U = []
    for q in np.vstack([A, B]):                       # merge near-duplicates by distance (rounding can split them)
        if not any(np.linalg.norm(q - r) < 1e-7 for r in U): U.append(q)
    U = np.array(U); h = ConvexHull(U)
    vT = abs(np.linalg.det(np.array([X, Y, Z]))) / 6; vol = h.volume
    convex = abs(vol / (2 * ConvexHull(A).volume) - 1) < 1e-7
    planes = []   # group hull facets by plane with a tolerance (rounding keys split planes)
    for e in h.equations:
        e = e / np.linalg.norm(e[:3])
        if not any(np.allclose(e, q, atol=1e-7) for q in planes): planes.append(e)
    g = {i: None for i in range(len(planes))}
    cell = abs(vol / (16 / 9 * vT) - 1) < 1e-7
    pO = Ov + (np.array(T) - Ov) / 3; pZ = Z + (np.array(T) - Z) / 3
    trans = np.allclose(pZ - pO, 2 / 3 * (Z - Ov))
    print(f"{nm}: convex {convex}; faces {len(g)}; volume = brick lattice cell (16/9 T): {cell}; corner at Z = corner at O moved by (2/3)Z: {trans}")
    ok &= convex and len(g) == 6 and cell and trans
print('FINAL ok' if ok else 'FINAL fail')
# DICTO "with six diamond faces": the faces' side lengths and angles (diamond = rhombus, four equal sides)
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    T0 = np.array(S[nm][0]); O = T0[0]; T = [t - O for t in T0]; Ov, X, Y, Z = T
    E = [2 / 3 * (Ov - Z), 2 / 3 * (X - Z), 2 / 3 * (Y - Z)]   # brick edges at the kept corner Z (#126 Corollary 2)
    A = cutset(T, (0, 1, 2)); m = (X + Y) / 3; B = 2 * m - A; U = np.vstack([A, B])
    box = [Z + a * E[0] + b * E[1] + c * E[2] for a in (0, 1) for b in (0, 1) for c in (0, 1)]
    same = all(np.min(np.linalg.norm(U - q, axis=1)) < 1e-7 for q in box)
    L = [np.linalg.norm(e) for e in E]
    rh = [(i, j) for i in range(3) for j in range(i + 1, 3) if abs(L[i] - L[j]) < 1e-9]
    ang = {f'{i}{j}': round(float(np.degrees(np.arccos(E[i] @ E[j] / L[i] / L[j]))), 4) for i in range(3) for j in range(i + 1, 3)}
    print(f"{nm}: corners = the box on edges (2/3)(O-Z), (2/3)(X-Z), (2/3)(Y-Z): {same}; edge lengths {[round(float(l), 5) for l in L]}; angles {ang}; rhombus face pairs {len(rh)} of 3")
