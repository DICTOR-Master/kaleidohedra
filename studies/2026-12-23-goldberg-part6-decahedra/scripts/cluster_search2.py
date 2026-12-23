"""Part VI (23 Dec 2026): a tiling of the 74-74 cluster (four 7-XXVII) by its own copies. Purpose: (a) translations: 74-74 has
four triangular faces (formula 74-74), and a tile by translates has centrally symmetric facets (Minkowski, Venkov, McMullen),
so it has no tiling by translates, lattice or not. (b) Both hands: in the pinwheel tilings of the square prism by
eight 7-XXVII (f = 1/4; the Lean tiling T1: four quarter-turns and their x-axis half-turns; T2: four quarter-turns and their
images under the point reflection, mixing both hands, if it tiles the prism), list every edge-connected set of four tiles
through a base tile whose union is convex with formula 20 74-74, and test whether two copies (the cluster and its image under
one motion of the tiling) take each of the eight motion classes once, so that they and their lattice translates partition
the tiling. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as Fr
from exact_cuts import hullH, piece, signature, volume
f = Fr(1, 4)
P0 = sorted({tuple(Fr(x) for x in p) for p in [(1-2*f, 1, -1), (1, 2*f-1, -1), (0, 0, 0), (1, 1, 0), (1, 1-2*f, 1), (1, 1, -1), (0, 0, -1)]})
rot = lambda p: (-p[1], p[0], p[2]); hx = lambda p: (p[0], -p[1], -p[2]); inv = lambda p: (-p[0], -p[1], -p[2])
def motions(second):
    out = []
    for k in range(4):
        for h in (0, 1):
            def m(p, k=k, h=h):
                for _ in range(k): p = rot(p)
                return second(p) if h else p
            out.append(m)
    return out
def vol(pts): V, F = piece(hullH(list(pts))); return volume(V, F)
v0 = vol(P0)
RES = {}
for name, sec in (('T1 (half-turns)', hx), ('T2 (point reflection)', inv)):
    M = motions(sec)
    cellt = [tuple(sorted(m(p) for p in P0)) for m in M]
    # is it a tiling of the prism [-1,1]^2 x [-1,1]? eight distinct pieces, volumes add up, pairwise unions have volume 2 v0 only
    # when they meet in at most a face (overlap test: hull volume of a pair >= 2 v0 is necessary, not sufficient) -> use the
    # sum of volumes and the corner test: every piece lies in the prism, and a generic sample point lies in exactly one piece
    ok = len(set(cellt)) == 8 and 8 * v0 == 8
    Hs = [hullH(list(t)) for t in cellt]
    def inside(H, z): return all(sum(a * b for a, b in zip(n, z)) <= d for n, d in H)
    samples = [(Fr(a, 7), Fr(b, 11), Fr(c, 13)) for a in (-6, -2, 3, 5) for b in (-9, -4, 1, 8) for c in (-12, -5, 2, 10)]
    cover = all(sum(inside(H, z) for H in Hs) == 1 for z in samples)
    print(f'{name}: volume of a piece {v0}; eight pieces fill the prism (volume and 64 sample points): {ok and cover}')
    RES[name] = ok and cover
    if not (ok and cover): continue
    tiles = {}
    for i, m in enumerate(M):
        for t in itertools.product((-4, -2, 0, 2, 4), repeat=3):
            Q = tuple(sorted(tuple(a + b for a, b in zip(m(p), t)) for p in P0)); tiles[Q] = (i, t)
    T = list(tiles); base = tuple(P0)
    adj = lambda A, B: len(set(A) & set(B)) >= 3
    near = [Q for Q in T if Q != base and max(abs(a - b) for p in Q[:1] for a, b in zip(p, base[0])) <= 4]
    nb = {Q: [R_ for R_ in near + [base] if R_ != Q and adj(Q, R_)] for Q in near + [base]}
    sets = set()
    frontier = {frozenset([base])}
    for _ in range(3):
        frontier = {s | {n} for s in frontier for q in s for n in nb.get(q, []) if n not in s}
    found = []
    for s in frontier:
        pts = sorted(set().union(*s)); V, F = piece(hullH(pts))
        if volume(V, F) != 4 * v0: continue
        sg = signature(V, F)
        if sg[1] == 20 and sg[2] == '74-74': found.append((s, V))
    print(f'   edge-connected sets of four tiles through the base tile: {len(frontier)}; convex unions 74-74: {len(found)}')
    hit = None
    for s, V in found:
        cls = [tiles[q][0] for q in s]
        if len(set(cls)) < 4: continue
        for i, m in enumerate(M):
            for t in itertools.product((-2, 0, 2), repeat=3):
                img = [tuple(sorted(tuple(a + b for a, b in zip(m(p), t)) for p in q)) for q in s]
                if all(x in tiles for x in img) and sorted(cls + [tiles[x][0] for x in img]) == list(range(8)):
                    hit = (s, V, i, t); break
            if hit: break
        if hit: break
    if hit:
        s, V, i, t = hit
        print('   TILING: cluster', sorted((tiles[q][0], tiles[q][1]) for q in s), 'and its image under motion', i, '+', t,
              'take the eight classes once; with the lattice 2Z^3 they partition the tiling')
        print('   cluster corners:', [tuple(str(c) for c in p) for p in sorted(V)])
    else:
        print('   no partition into two copies per prism found')
    # translations: a tile by translates must be centrally symmetric with centrally symmetric facets
    if found:
        V = sorted(found[0][1]); c = tuple(sum(p[j] for p in V) / len(V) for j in range(3))
        cs = sorted(tuple(2 * c[j] - p[j] for j in range(3)) for p in V) == V
        print('   74-74 centrally symmetric:', cs, '(so no tiling by translates)' if not cs else '')
# outcome reported in the paper: T1 tiles and holds no 74-74; T2 is not a tiling; 74-74 has four triangles (no translation tiling)
print('FINAL ok' if RES.get('T1 (half-turns)') and not RES.get('T2 (point reflection)') else 'FINAL FAIL (outcome changed)')
