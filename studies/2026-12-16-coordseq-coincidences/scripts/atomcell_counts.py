"""Atom counts with the atom cell itself (DICTO 16 Dec: "atom counts using the new 16-sided shape?"). The atom cell of a tetrahedral
stacking (c = diamond, h = lonsdaleite, and the polytypes) is its Voronoi cell; in diamond it is Goldberg's 16-I (4 hexagons on the
bonds, 12 triangles on the second neighbours) = four DICTO T-heptahedra (cell_from_T.py). For each stacking: the cell's faces by kind
(sides), and two counting sequences from each kind of atom: through hexagons only (the bonds: must give the atom sequence, A005893 for
c) and through every face (the cells' own contact sequence). Survey with floating Voronoi (scipy), no claim; controls: c cell has 16
faces, 4 hexagons + 12 triangles; c hexagon sequence = 1, 4, 12, 24, 42, 64, 92, 124, 162. With Claude (Anthropic)."""
import sys, math, itertools, numpy as np
from collections import Counter, deque
from scipy.spatial import Voronoi, ConvexHull
B = math.sqrt(3 / 8); NMAX = 8; R = 13.5
SITE = {0: (0.0, 0.0), 1: (0.5, math.sqrt(3) / 6), 2: (1.0, math.sqrt(3) / 3)}
def atoms(word, R):
    nl = int(2 * R / (4 * B / 3)) + 4
    seq = [word[k % len(word)] for k in range(nl)]
    p, s, P = [0], 1, []
    for k in range(1, nl):
        if seq[k - 1] == 'h': s = -s
        p.append((p[-1] + s) % 3)
    z0 = -(nl // 2) * 4 * B / 3
    a1, a2 = np.array([1.0, 0]), np.array([0.5, math.sqrt(3) / 2])
    M = int(R) + 3
    for k in range(nl):
        z = z0 + k * 4 * B / 3; x0, y0 = SITE[p[k]]
        for i in range(-M, M + 1):
            for j in range(-M, M + 1):
                x, y = i * a1 + j * a2 + (x0, y0)
                for zz in (z, z + B):
                    if x * x + y * y + zz * zz <= R * R: P.append((x, y, zz, k, seq[k]))
    return np.array([q[:3] for q in P]), [q[3:] for q in P]
def run(word):
    X, tag = atoms(word, R)
    vor = Voronoi(X)
    nb = {i: {} for i in range(len(X))}
    for (a, b), rv in zip(vor.ridge_points, vor.ridge_vertices):
        if -1 in rv: continue
        V = vor.vertices[rv]
        # number of corners of the face (merge corners closer than 1e-6)
        U = []
        for v in V:
            if all(np.linalg.norm(v - u) > 1e-6 for u in U): U.append(v)
        n = len(U)
        if n < 3: continue
        bond = abs(np.linalg.norm(X[a] - X[b]) - B) < 1e-6
        nb[a][b] = (n, bond); nb[b][a] = (n, bond)
    out = {}
    d = np.linalg.norm(X, axis=1)
    for k in sorted({t[0] for t in tag}):
        for upper in (0, 1):
            cand = [i for i in range(len(X)) if tag[i][0] == k and d[i] < 1.2 and (X[i][2] > min(X[j][2] for j in range(len(X)) if tag[j][0] == k and d[j] < 2)) == bool(upper)]
            if not cand: continue
            i0 = cand[0]
            faces = Counter(n for n, _ in nb[i0].values())
            def bfs(ok):
                dist = {i0: 0}; q = deque([i0]); cnt = Counter({0: 1})
                while q:
                    u = q.popleft()
                    if dist[u] == NMAX: continue
                    for v, (n, bond) in nb[u].items():
                        if ok(n, bond) and v not in dist: dist[v] = dist[u] + 1; cnt[dist[u] + 1] += 1; q.append(v)
                return [cnt[i] for i in range(NMAX + 1)]
            out[(tag[i0][1], k, upper)] = (dict(sorted(faces.items())), bfs(lambda n, bond: bond), bfs(lambda n, bond: True))
    return out
def words_upto(P):
    out = []
    for n in range(1, P + 1):
        for w in itertools.product('ch', repeat=n):
            w = ''.join(w)
            if any(w == w[k:] + w[:k] for k in range(1, n)) or any(n % d == 0 and w == w[:d] * (n // d) for d in range(1, n)): 
                if n > 1: continue
            if min(w[k:] + w[:k] for k in range(n)) != w: continue
            out.append(w)
    return out
words = sys.argv[1:] if len(sys.argv) > 1 and sys.argv[1] != 'upto' else words_upto(int(sys.argv[2]) if len(sys.argv) > 2 else 4)
for w in words:
    res = run(w); seen = set()
    print(f'stacking {w}:')
    for (lt, k, up), (faces, hexs, alls) in res.items():
        key = (str(faces), str(hexs), str(alls))
        if key in seen: continue
        seen.add(key)
        print(f'   layer {lt} {"upper" if up else "lower"}: faces by sides {faces} (total {sum(faces.values())}); through the bond faces {hexs}; through all faces {alls}')
c = run('c'); f, h, a = next(iter(c.values()))
ok = f == {3: 12, 6: 4} and h == [1, 4, 12, 24, 42, 64, 92, 124, 162]
print('control c (16-I: 12 triangles + 4 hexagons; bonds give A005893):', ok)
print('FINAL ok (survey ran; no claim)' if ok else 'FINAL FAIL')
