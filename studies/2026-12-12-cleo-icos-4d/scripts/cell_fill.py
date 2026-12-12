# Decision 1 (DICTO 12 Dec "yes to all"): can a cell of the 600-cell (a regular tetrahedron) be filled exactly by cut
# tetrahedra (Conway and Torquato's heptahedron)? Pilot on the exact tiling of study 2026-11-30-heptahedron-spacefiller
# (tiling_exact.py: H and its point reflection on the fcc lattice of cube side 4; the quarter-cubic honeycomb with each small
# tetrahedron glued to one truncated tetrahedron). Test: is some regular tetrahedron, in the piece's own orientation or the
# reflected one, of edge 3m (m = 1..4) and any integer corner position (mod the lattice), an exact union of tiles (no tile
# crosses its boundary)? A yes would fill each cell with heptahedra only. Exact (fractions). With Claude (Anthropic).
import itertools, sys
from fractions import Fraction as F
src = open('~/k-research/studies/2026-11-30-heptahedron-spacefiller/scripts/tiling_exact.py').read()
g = {}; exec(src[:src.index('def check(')], g)
piece, planes, dot = g['piece'], g['planes'], g['dot']
H = piece([1, 2, 3]); Hi = [tuple(F(4) - x for x in v) for v in H]
R = 14
fcc = [(a, b, c) for a in range(-R, R + 1, 2) for b in range(-R, R + 1, 2) for c in range(-R, R + 1, 2) if (a + b + c) % 4 == 0]
tiles = [[tuple(v[i] + t[i] for i in range(3)) for v in S] for S in (H, Hi) for t in fcc]
TP = [planes(t) for t in tiles]
T0 = [(0, 0, 0), (3, 3, 0), (3, 0, 3), (0, 3, 3)]
def exact_union(B):
    BP = planes(B)
    for t, tp in zip(tiles, TP):
        if all(all(dot(n, v) <= d for n, d in BP) for v in t): continue
        if any(all(dot(n, v) >= d for v in t) for n, d in BP) or any(all(dot(n, v) >= d for v in B) for n, d in tp): continue
        return False
    return True
control = exact_union(H)   # positive control: the piece itself is a union of tiles (itself)
print('control: the piece H is an exact union of tiles:', control)
found = []
for m in range(1, 5):
    for sgn in (1, -1):
        for off in itertools.product(range(4), repeat=3):
            B = [tuple(F(sgn * m * x + o) for x, o in zip(v, off)) for v in T0]
            BP = planes(B)
            ok = True; inside = 0
            for t, tp in zip(tiles, TP):
                if all(all(dot(n, v) <= d for n, d in BP) for v in t): inside += 1; continue
                if any(all(dot(n, v) >= d for v in t) for n, d in BP) or any(all(dot(n, v) >= d for v in B) for n, d in tp): continue
                ok = False; break
            if ok: found.append((m, sgn, off, inside))
    print(f'edge {3 * m}: exact unions found so far {len([f for f in found if f[0] == m])}', flush=True)
print('exact unions:', found[:10])
print('FINAL ok' if control else 'FINAL FAIL (control)')
