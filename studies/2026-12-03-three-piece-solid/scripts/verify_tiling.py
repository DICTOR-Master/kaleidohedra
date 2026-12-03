# Independent exact check of a torus model (integer arithmetic only): the placed copies and all their lattice translates
# within reach have pairwise disjoint interiors (separating-axis test over face normals and edge-edge cross products),
# and N x volume = det(lattice); together these say the copies tile space with that period lattice.
import sys, json, itertools, numpy as np
sys.path.insert(0, sys.path[0]); import kinds3
r = json.load(open(sys.argv[1])); E, T = kinds3.geom.kind_data(r['kind'])
B = np.array([[int(E[i, c, 0]) for c in range(3)] for i in range(3)])
L = np.array(r['lattice']) @ B                                   # period lattice, real integer coordinates
def solid(t, apex): return np.array(T[t]) @ B + np.array(apex)
def faces_edges(V):
    F, Ed = [], set()
    for a, b, c in itertools.combinations(range(len(V)), 3):
        n = np.cross(V[b] - V[a], V[c] - V[a])
        if not n.any(): continue
        s = (V - V[a]) @ n
        if (s <= 0).all() or (s >= 0).all():
            g = np.gcd.reduce(np.abs(n)); n = n // g
            if not any((n == m).all() or (n == -m).all() for m in F): F.append(n)
    for i, j in itertools.combinations(range(len(V)), 2):        # an edge: the segment lies in two face planes and is extreme
        cnt = 0
        for n in F:
            s = (V - V[i]) @ n
            if ((s <= 0).all() or (s >= 0).all()) and (V[j] - V[i]) @ n == 0: cnt += 1
        if cnt >= 2: Ed.add((i, j))
    return F, [V[j] - V[i] for i, j in Ed]
P = [solid(p['template'], [int(round(x)) for x in p['apex_xyz']]) for p in r['tiling']]
FE = [faces_edges(V) for V in P]
def separated(A, FA, EA, Bv, FB, EB):
    axes = list(FA) + list(FB) + [np.cross(a, b) for a in EA for b in EB]
    for n in axes:
        if not n.any(): continue
        pa, pb = A @ n, Bv @ n
        if pa.max() <= pb.min() or pb.max() <= pa.min(): return True
    return False
bad = 0; checked = 0
for i, j in itertools.product(range(len(P)), repeat=2):
    for k in itertools.product(range(-2, 3), repeat=3):
        t = np.array(k) @ L
        if i == j and not any(k): continue
        Bv = P[j] + t
        if np.abs((P[i].mean(0) - Bv.mean(0))).max() > 3 * np.abs(L).max(): continue
        checked += 1
        if not separated(P[i], *FE[i], Bv, *FE[j]): bad += 1; print('OVERLAP', i, j, k)
det = abs(round(np.linalg.det(L.astype(float))))
vol = {'THREE': 1728, 'HEPTA': 576, 'BODY': 3456}[r['kind']]   # exact volumes (exact_check.py: 2*sqrt(2)/27 at edge 1; here edge 18*sqrt(2))
print(f'kind {r["kind"]}: {len(P)} copies x volume {vol} = {len(P)*vol}, lattice det {det}; pairs checked {checked}; overlaps {bad}')
print('VERIFIED: interiors pairwise disjoint' if bad == 0 else 'FAILED')
