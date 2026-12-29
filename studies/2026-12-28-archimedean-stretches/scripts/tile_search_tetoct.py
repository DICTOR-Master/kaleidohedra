"""Periodic tiling search for cap solid row 50 (truncated tetrahedron + four caps turned the same way
= tetrahedron of edge 4 with its corners of edge 1 cut off), on the tetrahedral-octahedral honeycomb.

Cells of the honeycomb (unit edge sqrt2, vertices = FCC = integer points with even coordinate sum):
  a tetrahedron in every unit cube [i,i+1]x[j,j+1]x[k,k+1] (key ('T', i, j, k)); its kind (a/b) is the parity of i+j+k;
  an octahedron at every integer point with odd coordinate sum (key ('O', x, y, z)).
The solid U = {0 <= x+y-z <= 6, 0 <= x-y+z <= 6, 0 <= -x+y+z <= 6, 2 <= x+y+z <= 8} is a union of cells (its faces lie in honeycomb
planes). Every symmetry of the honeycomb maps U to a translate of U or of -U (U has full tetrahedral symmetry), so the placements of U
that respect the honeycomb are U + t and -U + t, t in FCC. A period lattice L of index n in FCC holds n octahedra and 2n tetrahedra;
cell counts force n = 20 p with p copies of U and p copies of -U per period (see the log).
For each sublattice L (Hermite normal form in the FCC basis) of index 20 p, p = 1..PMAX, an exact cover of the 3n cells of R^3/L is
searched (first uncovered cell, all placements through it). A cover found is an exact, periodic tiling of space by congruent copies.
None found means only: no tiling of this kind with these periods.
Usage: python tile_search_tetoct.py RESULTS PMAX
"""
import sys, os, json, time, itertools
from fractions import Fraction as Fr

OUT = sys.argv[1] if len(sys.argv) > 1 else '../results'
PMAX = int(sys.argv[2]) if len(sys.argv) > 2 else 2
log = open(os.path.join(OUT, 'tile_search_tetoct.log'), 'w')


def say(s):
    print(s)
    log.write(s + '\n')
    log.flush()


def inside(p):
    x, y, z = p
    a, b, c, s = x + y - z, x - y + z, -x + y + z, x + y + z
    return 0 < a < 6 and 0 < b < 6 and 0 < c < 6 and 2 < s < 8


U = []
for i, j, k in itertools.product(range(-2, 10), repeat=3):
    if inside((i + Fr(1, 2), j + Fr(1, 2), k + Fr(1, 2))):
        U.append(('T', i, j, k))
    if (i + j + k) % 2 and inside((i, j, k)):
        U.append(('O', i, j, k))
na = sum(1 for c in U if c[0] == 'T' and (c[1] + c[2] + c[3]) % 2 == 0)
nb = sum(1 for c in U if c[0] == 'T' and (c[1] + c[2] + c[3]) % 2 == 1)
no = sum(1 for c in U if c[0] == 'O')
say(f'U: {len(U)} cells: tetrahedra {na} + {nb} (two kinds), octahedra {no}')
assert (na, nb, no) in ((16, 4, 10), (4, 16, 10))
# control: volume. unit tetrahedron (edge sqrt2) = 1/3, octahedron = 4/3; U = T(edge 4 sqrt2) - 4 T(edge sqrt2) = 64/3 - 4/3 = 20
assert Fr(na + nb, 3) + Fr(4 * no, 3) == 20
NEG = [('T', -c[1] - 1, -c[2] - 1, -c[3] - 1) if c[0] == 'T' else ('O', -c[1], -c[2], -c[3]) for c in U]
nb2 = sum(1 for c in NEG if c[0] == 'T' and (c[1] + c[2] + c[3]) % 2 == 0)
say(f'-U: kind-a tetrahedra {nb2} (so U and -U use the two kinds in the ratios 16:4 and 4:16)')
say('counts per period of index n: octahedra n, kind-a n, kind-b n; p copies of U and q of -U: 16p+4q = n = 4p+16q, 10(p+q) = n  =>  p = q, n = 20p')

# FCC basis (columns): (1,1,0), (1,0,1), (0,1,1); coordinates w = B^-1 v
def to_w(v):
    x, y, z = v
    return (Fr(x + y - z, 2), Fr(x - y + z, 2), Fr(-x + y + z, 2))


def hnfs(n):
    for a in range(1, n + 1):
        if n % a:
            continue
        for b in range(1, n // a + 1):
            if (n // a) % b:
                continue
            c = n // a // b
            for d in range(a):
                for e in range(a):
                    for f in range(b):
                        # columns h1 = (a,0,0), h2 = (d,b,0), h3 = (e,f,c)  (upper triangular)
                        yield ((a, 0, 0), (d, b, 0), (e, f, c))


def reducer(H):
    h1, h2, h3 = H

    def red(w):
        w = list(w)
        q = (w[2] // h3[2]); w = [w[i] - q * h3[i] for i in range(3)]
        q = (w[1] // h2[1]); w = [w[i] - q * h2[i] for i in range(3)]
        q = (w[0] // h1[0]); w = [w[i] - q * h1[i] for i in range(3)]
        return tuple(w)
    return red


def cellkey(c, red):
    # a cell is located by a point: cube corner for T (with tag), the point for O; reduce in w-coordinates
    return (c[0],) + red(to_w(c[1:]))


def shift(c, t):
    return (c[0], c[1] + t[0], c[2] + t[1], c[3] + t[2])


def search(H, p):
    n = 20 * p
    red = reducer(H)
    # translation representatives of FCC / L
    reps = []
    a, b, c = H[0][0], H[1][1], H[2][2]
    for i in range(a):
        for j in range(b):
            for k in range(c):
                reps.append((i + j * 0 + k * 0, j, k))
    reps = [(w0 + w1 * 0, w1, w2) for (w0, w1, w2) in reps]
    tv = [(w0 + w1, w0 + w2, w1 + w2) for (w0, w1, w2) in reps]   # v = B w
    assert len(tv) == n
    pieces = []
    for sgn, base in ((1, U), (-1, NEG)):
        for t in tv:
            ks = [cellkey(shift(c_, t), red) for c_ in base]
            if len(set(ks)) == len(ks):
                pieces.append((sgn, t, frozenset(ks)))
    if not pieces:
        return None
    allcells = set()
    for pc in pieces:
        allcells |= pc[2]
    if len(allcells) != 3 * n:
        return None
    by_cell = {}
    for idx, pc in enumerate(pieces):
        for k_ in pc[2]:
            by_cell.setdefault(k_, []).append(idx)
    order = sorted(allcells)
    covered = set()
    chosen = []

    def rec():
        if len(covered) == 3 * n:
            return True
        cell = next(k_ for k_ in order if k_ not in covered)
        for idx in by_cell[cell]:
            s_ = pieces[idx][2]
            if covered.isdisjoint(s_):
                covered.update(s_)
                chosen.append(idx)
                if rec():
                    return True
                chosen.pop()
                covered.difference_update(s_)
        return False
    # translation freedom: the first piece may be taken as U at the origin
    first = [i for i, pc in enumerate(pieces) if pc[0] == 1 and pc[1] == (0, 0, 0)]
    if not first:
        return None
    covered.update(pieces[first[0]][2])
    chosen.append(first[0])
    if rec():
        return [(pieces[i][0], pieces[i][1]) for i in chosen]
    return None


found = []
t0 = time.time()
for p in range(1, PMAX + 1):
    n = 20 * p
    cnt = 0
    hits = 0
    for H in hnfs(n):
        cnt += 1
        r = search(H, p)
        if r:
            hits += 1
            if len(found) < 5:
                found.append(dict(index=n, H=H, pieces=r))
                say(f'  TILING index {n}, period lattice (FCC coordinates, columns) {H}: pieces (sign, translation) {r}')
    say(f'index {n} (p = {p}): {cnt} period lattices, {hits} with a tiling; {time.time() - t0:.0f} s')
json.dump(dict(cells=dict(a=na, b=nb, oct=no), found=found), open(os.path.join(OUT, 'tile_search_tetoct.json'), 'w'), indent=1, default=str)
say('FINAL ' + ('tiling found' if found else f'no periodic tiling with p <= {PMAX}'))
