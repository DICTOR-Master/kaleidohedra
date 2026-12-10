# DICTO's octet heptahedron (10 Dec 2026): "a section of octet built from pet bottles ... it is a heptahedron (different kind) ...
# two octahedra and three tetrahedra joined into one piece"; "it is two heptahedral arrangements joined with an extra tetrahedron
# added in alignment so two sides joining three triangles now have four triangles". With Claude (Anthropic).
# Exact enumeration: the octet (tetrahedral-octahedral honeycomb) on the FCC lattice {x+y+z even} (edge sqrt2); every face-connected
# set of 2 octahedra + 3 tetrahedra containing the octahedron at (1,0,0), up to the 48 cube symmetries and translations by the
# lattice; for each: faces of the union (coplanar boundary triangles merged), triangles per face, convex or not (exact volumes).
import itertools, json
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
def octa(c): return frozenset(tuple(c[k] + (s if k == i else 0) for k in range(3)) for i in range(3) for s in (1, -1))
def tets_at(c2):   # c2 = doubled centre with all coords odd; corners = FCC points p with |2p - c2| = (1,1,1) and x+y+z even
    pts = [tuple((c2[k] + d[k]) // 2 for k in range(3)) for d in itertools.product((1, -1), repeat=3)]
    pts = [p for p in pts if sum(p) % 2 == 0]
    return frozenset(pts) if len(pts) == 4 else None
def faces_of(cell):
    v = sorted(cell)
    if len(v) == 4: return [frozenset(t) for t in itertools.combinations(v, 3)]
    out = []
    for t in itertools.combinations(v, 3):           # octahedron faces: 3 vertices pairwise at distance sqrt2
        if all(sum((a[k]-b[k])**2 for k in range(3)) == 2 for a, b in itertools.combinations(t, 2)): out.append(frozenset(t))
    return out
def neighbours(cell):
    out = []
    for f in faces_of(cell):
        fs = list(f); c = [sum(p[k] for p in fs) for k in range(3)]   # 3 * face centre
        if len(cell) == 6:   # octahedron: the cell across is a tetrahedron
            oc = [sum(p[k] for p in cell) for k in range(3)]  # 6 * centre
            # tetrahedron centre = face centre + (face centre - oct centre)/2 ... use doubled coords: candidates around
            for d in itertools.product((1, -1), repeat=3):
                t = tets_at(tuple(2 * (oc[k] // 6) + d[k] for k in range(3)))
                if t and f <= t: out.append(t)
        else:
            for d in itertools.product((1, -1, 0), repeat=3):
                pass
    return out
# simpler: build a finite patch of all cells near the origin, adjacency by shared faces
R = 4; cells = set()
for c in itertools.product(range(-R, R + 1), repeat=3):
    if sum(c) % 2 == 1: cells.add(octa(c))
for c2 in itertools.product(range(-2 * R - 1, 2 * R + 2, 2), repeat=3):
    t = tets_at(c2)
    if t: cells.add(t)
cells = list(cells); idx = {c: i for i, c in enumerate(cells)}
face_to = {}
for i, c in enumerate(cells):
    for f in faces_of(c): face_to.setdefault(f, []).append(i)
adj = {i: set() for i in range(len(cells))}
for f, l in face_to.items():
    if len(l) == 2: a, b = l; adj[a].add(b); adj[b].add(a)
start = idx[octa((1, 0, 0))]
SYM = [M for M in itertools.product(itertools.permutations(range(3)), itertools.product((1, -1), repeat=3))]
def canon(S):
    best = None
    for perm, sg in SYM:
        pts = sorted({tuple(sg[k] * p[perm[k]] for k in range(3)) for c in S for p in cells[c]})
        m = pts[0]; key = tuple(tuple(p[k] - m[k] for k in range(3)) for p in pts)
        # include cell structure: sorted cells as sets of shifted points
        cs = tuple(sorted(tuple(sorted(tuple(sg[k] * p[perm[k]] - m[k] for k in range(3)) for p in cells[c])) for c in S))
        if best is None or cs < best: best = cs
    return best
found = {}
def grow(S, frontier_ok):
    if len(S) == 5:
        return
    cand = set().union(*(adj[c] for c in S)) - set(S)
    for c in cand:
        if c > max(S) or True:
            T = S | {c}
            no = sum(1 for x in T if len(cells[x]) == 6)
            if no <= 2 and len(T) - no <= 3:
                key = frozenset(T)
                if key in seen: continue
                seen.add(key); grow(T, True)
seen = set(); grow(frozenset([start]), True)
def analyse(S):
    tris = {}
    for c in S:
        for f in faces_of(cells[c]): tris[f] = tris.get(f, 0) + 1
    bnd = [f for f, k in tris.items() if k == 1]
    pts = np.array(sorted({p for c in S for p in cells[c]}), float)
    # merge coplanar boundary triangles that share an edge, with the same outward plane
    cen = pts.mean(0)
    def pl(f):
        a, b, c = [np.array(p, float) for p in f]; n = np.cross(b - a, c - a); n = n / np.linalg.norm(n)
        # outward: away from the cell that owns it
        owner = [x for x in S if f <= cells[x]][0]; oc = np.array(sorted(cells[owner]), float).mean(0)
        if n @ (a - oc) < 0: n = -n
        return tuple(np.round(n, 9)), round(float(n @ a), 9)
    P = [pl(f) for f in bnd]; parent = list(range(len(bnd)))
    def find(i):
        while parent[i] != i: parent[i] = parent[parent[i]]; i = parent[i]
        return i
    for i, j in itertools.combinations(range(len(bnd)), 2):
        if P[i] == P[j] and len(bnd[i] & bnd[j]) == 2: parent[find(i)] = find(j)
    groups = {}
    for i in range(len(bnd)): groups.setdefault(find(i), []).append(i)
    sizes = sorted(len(g) for g in groups.values())
    vol = sum(Fr(4 if len(cells[c]) == 6 else 1) for c in S)   # in tetrahedron units (octahedron = 4)
    hv = ConvexHull(pts).volume; tet = 2 / 3 * 2 ** .5 * (2 ** .5) ** 3 / (6 * 2 ** .5) * 0 + (2 ** .5) ** 3 / (6 * 2 ** .5)
    convex = abs(hv - float(vol) * tet) < 1e-9
    return len(groups), sizes, convex, len(pts)
res = []
for key, S in found.items():
    nf, sizes, convex, nv = analyse(S); res.append((nf, sizes, convex, nv, S))
res.sort(key=lambda r: (r[0], r[1]))
print(f"pieces of 2 octahedra + 3 tetrahedra (face-connected, up to symmetry): {len(res)}")
for nf, sizes, convex, nv, S in res:
    if nf <= 8: print(f"  faces {nf}: triangles per face {sizes}; corners {nv}; convex {convex}")
seven = [r for r in res if r[0] == 7]
match = [r for r in seven if r[1].count(4) == 2]
print(f"7-faced: {len(seven)}; 7-faced with two faces of four triangles: {len(match)}")
json.dump([dict(faces=r[0], sizes=r[1], convex=r[2], corners=r[3], cells=[sorted(cells[c]) for c in r[4]]) for r in res], open('enum.json', 'w'))
# control: one octahedron + one tetrahedron on a face must give 7 faces (3 rhombi + 4 triangles)
o = start; t = [c for c in adj[o]][0]; print("control oct+tet:", analyse(frozenset([o, t]))[:2])
# ---- all face-connected joins of up to 2 octahedra and up to 4 tetrahedra (DICTO 10 Dec: "a normal octet pair only has four sides")
allfound = {}
def grow2(S):
    no = sum(1 for c in S if len(cells[c]) == 6); nt = len(S) - no
    allfound.setdefault((no, nt, canon(S)), S)
    cand = set().union(*(adj[c] for c in S)) - set(S)
    for c in cand:
        T = S | {c}; o2 = sum(1 for x in T if len(cells[x]) == 6)
        if o2 <= 2 and len(T) - o2 <= 4 and frozenset(T) not in seen2: seen2.add(frozenset(T)); grow2(T)
seen2 = set(); grow2(frozenset([start]))
tidx = [i for i, c in enumerate(cells) if len(c) == 4 and (0, 0, 0) in c][0]
seen2.add(frozenset([tidx])); grow2(frozenset([tidx]))
rows = {}
for (no, nt, key), S in allfound.items():
    nf, sizes, convex, nv = analyse(S); rows.setdefault((no, nt), []).append((nf, convex, tuple(sizes)))
print("octahedra tetrahedra : pieces up to symmetry -> faces (convex?) [triangles per face]")
for k in sorted(rows):
    print(f"  {k[0]} O + {k[1]} T: " + "; ".join(f"{nf}{'c' if cv else ''} {list(sz)}" for nf, cv, sz in sorted(set(rows[k]))))
