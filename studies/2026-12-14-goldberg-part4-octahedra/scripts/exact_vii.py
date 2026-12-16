"""Part IV (17 Dec 2026): EXACT check of 8-VII-1, -2, -3 (Goldberg Section 5): the star clusters (a cube with one cube, two cubes, or
half a cube attached to each face) fill space by translations (Stein [11]); dividing the central cube into six square pyramids from its
centre gives six congruent nine-faced capped cubes (pyramid + attached box), so the capped cube fills space; a plane through its axis
not containing an edge halves it, the halves exchanged by the half-turn about the axis (a symmetry of the capped cube: proper
congruence), so the half fills space. Exact here: (1) each cluster tiles Z^3 (in half-cube units for the third) by a lattice found by
search over all sublattices of the right index (Hermite normal form): the cluster's cells fall in distinct classes mod the lattice; (2) the capped cube has
nine faces (F9); (3) the half has Goldberg's formula F8 E15 143-36 and volume half the capped cube, for planes y + s z = 0 with
s = 0, 1/3, 2 (s = +-1 contain lateral edges of the pyramid: excluded by Goldberg). With Claude (Anthropic)."""
exec(open('exact_parts.py').read().split('h = Fr(1, 2)')[0])
from fractions import Fraction as Fr
import itertools
def cluster(n):   # unit cells: centre + n cells along each of the six directions
    C = [(0, 0, 0)]
    for i in range(3):
        for s in (1, -1):
            for k in range(1, n + 1): C.append(tuple(s * k * (j == i) for j in range(3)))
    return C
res = []
# clusters in unit cells: 7 cubes (n = 1), 13 cubes (n = 2); the half-cube cluster in half units: central 2x2x2 block + 1x2x2 slabs
C3 = [(x, y, z) for x in (0, 1) for y in (0, 1) for z in (0, 1)]
for i in range(3):
    for side in (-1, 2):
        for u, v in itertools.product((0, 1), repeat=2):
            p = [u, v]; p.insert(i, side); C3.append(tuple(p))
def hnf_tiles(C):
    """every sublattice of Z^3 of index N = len(C) in Hermite normal form (rows (a,0,0)? no: lower-triangular basis
    v1 = (d1, 0, 0), v2 = (b21, d2, 0), v3 = (b31, b32, d3), 0 <= b < d on the diagonal's left); C tiles by L iff the reductions of
    its cells mod L are distinct (then they are N classes = all of Z^3 / L)."""
    N = len(C)
    for d1 in range(1, N + 1):
        if N % d1: continue
        for d2 in range(1, N // d1 + 1):
            if (N // d1) % d2: continue
            d3 = N // (d1 * d2)
            for b21 in range(d1):
                for b31 in range(d1):
                    for b32 in range(d2):
                        def red(c):
                            x, y, z = c; k = z // d3; x, y, z = x - k * b31, y - k * b32, z - k * d3
                            k = y // d2; x, y = x - k * b21, y - k * d2
                            return (x % d1, y, z)
                        if len({red(c) for c in C}) == N: return ((d1, 0, 0), (b21, d2, 0), (b31, b32, d3))
    return None
for name, C in [('7-cube star (8-VII-1)', cluster(1)), ('13-cube star (8-VII-2)', cluster(2)), ('half-cube star, half units (8-VII-3)', C3)]:
    L = hnf_tiles(C); res.append(L is not None)
    print(f'{name}: {len(C)} unit cells; tiles by translations of the lattice with basis {L}' if L else f'{name}: no lattice tiling (CHECK)')
for name, ext in [('8-VII-1', Fr(1)), ('8-VII-2', Fr(2)), ('8-VII-3', Fr(1, 2))]:
    h = Fr(1, 2)
    # capped cube: pyramid apex (0,0,0), base x = 1/2, |y|, |z| <= 1/2; plus box 1/2 <= x <= 1/2 + ext
    H = [((1, 0, 0), h + ext), ((0, 1, 0), h), ((0, -1, 0), h), ((0, 0, 1), h), ((0, 0, -1), h),
         ((-1, 1, 0), Fr(0)), ((-1, -1, 0), Fr(0)), ((-1, 0, 1), Fr(0)), ((-1, 0, -1), Fr(0))]
    # x >= |y| and x >= |z| hold on the pyramid; on the box x >= 1/2 >= |y|, |z| as well, so the union is this intersection
    V = polytope(H); F = faces(V, H); vc = volume(V, F)
    okc = len(F) == 9 and vc == Fr(1, 6) + ext
    for s in (Fr(0), Fr(1, 3), Fr(2)):
        Hh = H + [((0, -1, -s), Fr(0))]; Vh = polytope(Hh); Fh = faces(Vh, Hh); vh = volume(Vh, Fh); sg = signature(Vh, Fh)
        other = polytope(H + [((0, 1, s), Fr(0))]); turned = sorted((x, -y, -z) for x, y, z in Vh) == sorted(other)
        ok = okc and sg == 'F8 E15 143-36' and vh == vc / 2 and turned; res.append(ok)
        print(f'{name}: capped cube F{len(F)}, volume {vc}; plane y + {s} z = 0: half {sg}, volume {vh}, other half = half-turn about the axis {turned}  {"ok" if ok else "FAIL"}')
print('FINAL ok (8-VII-1, -2, -3 exact)' if all(res) else 'FINAL FAIL (see above)')
