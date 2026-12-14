"""DICTO-Heptahedra networks (14 Dec 2026; with Claude (Anthropic)). Checks, for the five Platonic parents, of what #126 Theorem 7
implies: (1) in each cone's frame a_k = (2/3)(X_k - O) every shell piece (layer2.py rule, depth D) is the half-cube
n + {u+v+w <= 3/2} of a unit cube of the octant (n integer >= 0); (2) its hexagon lies on the parent scaled by 1 + 2s/3 (s = n1+n2+n3);
(3) across every wall (two cones sharing two corners) the faces lying in the wall are the same polygons from both sides, window
pieces (u+v+w >= 3/2 halves, s <= D-1) included. Numeric, tolerance 1e-9 (exact form to follow). FINAL ok/FAIL."""
import sys, itertools, numpy as np
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
D = int(sys.argv[1]); S = solids(); allok = True
HC = np.array([(0, 0, 0)] + list(set(itertools.permutations((1, 0, 0)))) + list(set(itertools.permutations((1, .5, 0)))))   # half-cube u+v+w <= 3/2: 10 corners
WC = 1 - HC                                                                          # its window half (point reflection in the cube centre): 10 corners
assert len(HC) == 10
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    tets = [np.array(T, float) for T in S[nm]]
    faces = []                                                   # parent face planes n.x = h (outer triangles of cones, merged)
    for T in tets:
        nrm = np.cross(T[2] - T[1], T[3] - T[1]); nrm /= np.linalg.norm(nrm); h = nrm @ T[1]
        if h < 0: nrm, h = -nrm, -h
        faces.append((nrm, h))
    gauge = lambda x: max(n @ x / h for n, h in faces)
    ok1 = ok2 = True; npieces = 0
    for T in tets:
        M = np.array([2 / 3 * (T[k] - T[0]) for k in (1, 2, 3)]).T; Mi = np.linalg.inv(M)
        for n in itertools.product(range(D + 1), repeat=3):
            if sum(n) > D: continue
            P = (HC + n) @ M.T; npieces += 1
            hexv = P[4:]; ok2 &= all(abs(gauge(x) - (1 + 2 * sum(n) / 3)) < 1e-9 for x in hexv)
    # (1) also against the layer2.py shell build itself: every built piece is one of these half-cubes
    L = [(T, O) for T in S[nm]]; have = {}; lay = L
    for _ in range(D):
        lay = [(T, t + 2 / 3 * (np.array(T[m]) - np.array(T[0]))) for T, t in lay for m in (1, 2, 3)]
        for T, t in lay: have[tuple(np.round(np.concatenate([np.ravel(T), t]), 6))] = (np.array(T, float), t)
    okb = True
    for T, t in have.values():
        M = np.array([2 / 3 * (T[k] - T[0]) for k in (1, 2, 3)]).T; n = np.linalg.solve(M, t)
        okb &= np.allclose(n, np.round(n), atol=1e-9) and (np.round(n) >= 0).all()
        G = cut(T) + t; Hn = (HC + np.round(n)) @ M.T
        ok1 &= len(G) == 10 and all(min(np.linalg.norm(Hn - g, axis=1)) < 1e-9 for g in G) and all(min(np.linalg.norm(G - h, axis=1)) < 1e-9 for h in Hn)
    # (3) walls
    def wall_faces(T, X, Y):
        M = np.array([2 / 3 * (T[k] - T[0]) for k in (1, 2, 3)]).T
        nrm = np.cross(X, Y); nrm /= np.linalg.norm(nrm); out = set()
        aX, aY = 2 / 3 * X, 2 / 3 * Y; B = np.array([aX, aY]).T
        for n in itertools.product(range(D + 1), repeat=3):
            for C, lim in ((HC, D), (WC, D - 1)):
                if sum(n) > lim: continue
                P = (C + n) @ M.T; on = [p for p in P if abs(p @ nrm) < 1e-9]
                if len(on) >= 3:
                    uv = [tuple(np.round(np.linalg.lstsq(B, p, rcond=None)[0], 6)) for p in on]
                    if max(a + b for a, b in uv) <= D - 1 + 1e-9: out.add(tuple(sorted(set(uv))))
        return out
    nw = 0; ok3 = True
    for i, j in itertools.combinations(range(len(tets)), 2):
        sh = [x for x in tets[i][1:] if any(np.allclose(x, y) for y in tets[j][1:])]
        if len(sh) != 2: continue
        X, Y = sh; A = wall_faces(tets[i], X, Y); B_ = wall_faces(tets[j], X, Y); nw += 1
        ok3 &= (A == B_ and len(A) > 0)
    ok = ok1 and ok2 and okb and ok3; allok &= ok
    print(f"{nm}: {len(tets)} cones, {npieces} half-cubes; built pieces = half-cubes of their cone's grid (10 corners each) {ok1}; layer2 pieces on the grid {okb} ({len(have)}); "
          f"hexagons on scale 1+2s/3 {ok2}; walls {nw}, face to face {ok3}", flush=True)
print('FINAL ok' if allok else 'FINAL FAIL')
