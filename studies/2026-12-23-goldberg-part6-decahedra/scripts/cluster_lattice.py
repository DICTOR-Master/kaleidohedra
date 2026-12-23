"""Part VI (23 Dec 2026): the cluster 74-74 of four 7-XXVII as a tile. Purpose: find, in the pinwheel tiling of the Lean
library (Hepta7XXVII: pin f 0, f = 1/4, its eight motions about the z-axis and the x-axis half-turns, lattice 2Z^3), the
convex unions of four tiles with formula 20 74-74, and test whether the tiling splits into translates of one such
cluster (a lattice tiling, the form the Part IV generator certifies). With Claude (Anthropic)."""
import itertools, sys
from fractions import Fraction as Fr
from exact_cuts import hullH, piece, signature, volume
f = Fr(1, 4)
P0 = [(1-2*f, 1, -1), (1, 2*f-1, -1), (0, 0, 0), (1, 1, 0), (1, 1-2*f, 1), (1, 1, -1), (1-2*f, 1, -1), (1, 2*f-1, -1), (0, 0, -1)]
P0 = sorted({tuple(Fr(x) for x in p) for p in P0})
rot = lambda p: (-p[1], p[0], p[2]); hx = lambda p: (p[0], -p[1], -p[2])
def mots():
    out = []
    for k in range(4):
        for h in (0, 1):
            def m(p, k=k, h=h):
                for _ in range(k): p = rot(p)
                return hx(p) if h else p
            out.append(m)
    return out
M = mots()
tiles = {}
for i, m in enumerate(M):
    for t in itertools.product((-2, 0, 2), repeat=3):
        Q = tuple(sorted(tuple(a + b for a, b in zip(m(p), t)) for p in P0)); tiles[Q] = (i, t)
T = list(tiles)
cen = {Q: tuple(sum(p[j] for p in Q) / len(Q) for j in range(3)) for Q in T}
v0 = volume(*piece(hullH(list(T[0]))))
print('tile volume', v0, '| tiles in the box', len(T))
# convex unions of four tiles containing the base tile (tiles with centres close to it)
base = tuple(sorted(P0)); near = [Q for Q in T if Q != base and sum((a-b)**2 for a, b in zip(cen[Q], cen[base])) <= 3]
found = []
for trio in itertools.combinations(near, 3):
    pts = sorted(set(base).union(*trio))
    V, F = piece(hullH(pts))
    if volume(V, F) != 4 * v0: continue
    sg = signature(V, F)
    if sg[2] == '74-74' and sg[1] == 20: found.append((tuple(sorted(V)), (base,) + trio))
print('near tiles', len(near)); print('74-74 clusters through the base tile:', len(found), flush=True)
ok = False
for V, quad in found[:20]:
    tileset = set(quad)
    # translates of the cluster by the lattice 2Z^3 plus one extra vector v carrying tiles to tiles
    for Q in T:
        v = tuple(a - b for a, b in zip(Q[0], base[0]))
        img = [tuple(sorted(tuple(a + b for a, b in zip(p, v)) for p in R_)) for R_ in quad]
        if all(x in tiles for x in img) and not (set(img) & tileset):
            if all(c % 2 == 0 for c in (2 * x for x in v)) and all((2 * x) % 2 == 0 for x in v):
                pass
            # residues: the two clusters must cover the 8 motions once
            cls = sorted(tiles[x][0] for x in list(quad) + img)
            if cls == list(range(8)) and all((2 * x) % 2 == 0 for x in v):
                print('lattice tiling: cluster corners', [tuple(str(c) for c in p) for p in V], 'extra vector', tuple(str(x) for x in v), '(2v in 2Z^3:', all((2*x) % 2 == 0 for x in v), ')')
                ok = True; break
    if ok: break
print('FINAL ok' if found else 'FINAL none', '| lattice tiling by translates found:', ok)
