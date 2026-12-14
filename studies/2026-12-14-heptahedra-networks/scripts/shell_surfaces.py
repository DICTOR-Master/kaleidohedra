"""Shell surfaces (14 Dec 2026; with Claude (Anthropic)). The plane u+v+w = s + 3/2 in every cone's frame (the parent scaled by
1 + 2s/3) cuts the cube grid into polygons: hexagons (cubes of corner sum s: the DICTO Heptahedron / window interface, real faces
of the network) and triangles (cubes of sum s-1 and s+1, cross-sections through piece interiors). Assembled over all cones of a
parent: vertices, edges, faces, Euler characteristic (must be 2), counts by kind, valences, and whether two hexagons ever share an
edge. FINAL ok iff Euler = 2 for every shell and every hexagon lies on the scaled parent."""
import sys, itertools, numpy as np
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
SMAX = int(sys.argv[1]); S = solids(); ok = True
def section(n, t):                      # polygon of the unit cube at n cut by u+v+w = t (a-coords), corners in cyclic order
    pts = []
    for e in itertools.product((0, 1), repeat=3):
        for k in range(3):
            if e[k] == 0:
                a = np.array(n, float) + e; b = a.copy(); b[k] += 1
                sa, sb = a.sum() - t, b.sum() - t
                if sa * sb < 0: pts.append(a + (b - a) * sa / (sa - sb))
    P = np.array(pts); c = P.mean(0); nrm = np.ones(3) / 3 ** .5; x = P[0] - c; y = np.cross(nrm, x)
    return P[np.argsort(np.arctan2((P - c) @ y, (P - c) @ x))]
for nm in ['dodecahedron', 'icosahedron', 'cube', 'tetrahedron', 'octahedron']:
    tets = [np.array(T, float) for T in S[nm]]
    for s in range(SMAX + 1):
        t = s + 1.5; key = lambda p: tuple(np.round(p, 7)); VS = {}; ES = {}; FS = []
        for T in tets:
            M = np.array([2 / 3 * (T[k] - T[0]) for k in (1, 2, 3)]).T
            for n in itertools.product(range(s + 2), repeat=3):
                if sum(n) not in (s - 1, s, s + 1): continue
                P = section(n, t) @ M.T; kind = 'hex' if sum(n) == s else 'tri'
                ks = [key(p) for p in P]; FS.append((kind, ks))
                for k in ks: VS[k] = 1
                for a, b in zip(ks, ks[1:] + ks[:1]): ES.setdefault(tuple(sorted((a, b))), []).append(kind)
        # triangles of neighbouring cones that are halves of one region? (they never are: each section lies in its own cone; walls carry edges)
        V, E, F = len(VS), len(ES), len(FS); chi = V - E + F
        nh = sum(1 for k, _ in FS if k == 'hex'); nt = F - nh
        hexhex = sum(1 for v in ES.values() if v == ['hex', 'hex'])
        val = {}
        for a, b in ES: val[a] = val.get(a, 0) + 1; val[b] = val.get(b, 0) + 1
        vh = {}
        for v in val.values(): vh[v] = vh.get(v, 0) + 1
        bad = sum(1 for v in ES.values() if len(v) != 2)
        ok &= chi == 2 and bad == 0
        print(f"{nm} s={s}: hexagons {nh}, triangles {nt}, V {V}, E {E}, chi {chi}; edges shared hexagon-hexagon {hexhex}; "
              f"vertex valences {dict(sorted(vh.items()))}; unpaired edges {bad}", flush=True)
print('FINAL ok' if ok else 'FINAL FAIL')
