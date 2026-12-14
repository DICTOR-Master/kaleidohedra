"""Which walls are seams (14 Dec 2026; with Claude (Anthropic)). Wall between cones (O,X,Y,Z) and (O,X,Y,Z'): the grid of cone 1
continues into cone 2 iff Z' = -Z + pX + qY with p, q integers (then cone 2's cubes are cone 1's cubes continued); the hexagonal
planes continue (no bend) iff X, Y, Z, Z' are coplanar (both cones over one flat face of the parent). Prints, per parent, the walls
of each kind and the bend angle between the two hexagonal planes. FINAL ok when every wall is classified."""
import itertools, numpy as np
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
S = solids(); EXPECT = {'dodecahedron': 90, 'icosahedron': 30, 'cube': 36, 'tetrahedron': 6, 'octahedron': 12}; ok = True
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    tets = [np.array(T, float) for T in S[nm]]; kinds = {}
    for i, j in itertools.combinations(range(len(tets)), 2):
        A, B = tets[i][1:], tets[j][1:]
        sh = [x for x in A if any(np.allclose(x, y) for y in B)]
        if len(sh) != 2: continue
        X, Y = sh; Z = next(x for x in A if not any(np.allclose(x, s) for s in sh)); Z2 = next(x for x in B if not any(np.allclose(x, s) for s in sh))
        pq, res, *_ = np.linalg.lstsq(np.array([X, Y]).T, Z2 + Z, rcond=None)
        inplane = np.linalg.norm(np.array([X, Y]).T @ pq - (Z2 + Z)) < 1e-9
        grid = inplane and np.allclose(pq, np.round(pq), atol=1e-9)
        n1 = np.cross(Y - X, Z - X); n2 = np.cross(Y - X, Z2 - X)
        bend = np.degrees(np.arccos(np.clip(abs(n1 @ n2) / np.linalg.norm(n1) / np.linalg.norm(n2), -1, 1)))
        flat = np.linalg.norm(np.cross(n1, n2)) / np.linalg.norm(n1) / np.linalg.norm(n2) < 1e-9   # sine, not arccos
        bend = 0.0 if flat else bend
        k = ('grid continues' if grid else 'grid breaks') + (', planes flat' if flat else f', planes bend {bend:.4f} deg')
        kinds[k] = kinds.get(k, 0) + 1
    nw = sum(kinds.values()); ok &= nw == EXPECT[nm]
    print(f"{nm}: " + '; '.join(f"{v} walls: {k}" for k, v in sorted(kinds.items())) + f" (walls {nw}, expected {EXPECT[nm]})")
print('FINAL ok' if ok else 'FINAL FAIL (wall count)')
