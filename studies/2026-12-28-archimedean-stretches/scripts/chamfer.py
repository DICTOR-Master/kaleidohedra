"""The cube with four caps (K inscribed) against an independent construction of the equilateral chamfered tetrahedron
(29 Dec 2026).  Exact, in Q(sqrt2).

Purpose: the caps step identified this cap solid with the equilateral chamfered tetrahedron by face counts, symmetry and equal
edges only.  Here the corners are compared exactly.

Construction A (the cap solid): cube corners (+-1, +-1, +-1) (edge 2) plus K, the tetrahedron inscribed in the cube scaled to
side 2: corners (1,1,1)/sqrt2, (1,-1,-1)/sqrt2, (-1,1,-1)/sqrt2, (-1,-1,1)/sqrt2.  S = hull of all sums (exact hull).
Construction B (chamfered tetrahedron as the alternated truncation of a cube, independent of A): the cube [-h, h]^3 with four
alternate corners cut off by planes at depth c measured along the edges.  A square face with two opposite corners cut is a
hexagon with sides c sqrt2 (two) and 2h - c (four); equal sides need c sqrt2 = 2h - c, and edge 2 gives c = sqrt2,
h = 1 + sqrt2/2.  Its corners: the four uncut cube corners and three points on the edges at each cut corner.
Both parities of the cut corners are tried.  Congruence: some signed permutation matrix g maps the centred corner set of B
exactly onto that of A.
usage: python chamfer.py OUTDIR
"""
import sys, os, json, itertools
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom

OUT = sys.argv[1]
F = geom.FIELDS['Q(sqrt2)']
s = F.g
q = F.c
LOG = open(os.path.join(OUT, 'chamfer.log'), 'w')
CH = []


def say(*a):
    t = ' '.join(str(x) for x in a)
    print(t, flush=True)
    LOG.write(t + '\n')


def check(label, ok):
    CH.append((label, bool(ok)))
    say(('PASS ' if ok else 'FAIL ') + label)


cube = [tuple(q(x) for x in v) for v in itertools.product([1, -1], repeat=3)]
half = s / 2  # 1/sqrt2
K = [tuple(q(x) * half for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
check('K regular of side 2 (squared side 4)', all(dot(vsub(a, b), vsub(a, b)) == q(4) for a, b in itertools.combinations(K, 2)))
pts = [vadd(v, k) for v in cube for k in K]
H = geom.exact_hull(pts)
A = [pts[i] for i in H['verts']]
cnt = {}
for f in H['faces']:
    cnt[len(f)] = cnt.get(len(f), 0) + 1
el = set(repr(dot(vsub(pts[i], pts[j]), vsub(pts[i], pts[j]))) for i, j, _, _ in H['edges'])
check(f'construction A: V={len(H["verts"])} E={len(H["edges"])} F={len(H["faces"])}, faces {cnt}, squared edge lengths {sorted(el)}',
      (len(H['verts']), len(H['edges']), len(H['faces'])) == (16, 24, 10) and cnt == {3: 4, 6: 6} and el == {'4'})


def chamfered(parity, c=None):
    h = q(1) + s / 2
    c = s if c is None else c
    out = []
    for v in itertools.product([1, -1], repeat=3):
        corner = tuple(h * x for x in v)
        if v[0] * v[1] * v[2] == parity:  # cut this corner: three points at depth c along its three edges
            for k in range(3):
                p = list(corner)
                p[k] = p[k] - c * v[k]
                out.append(tuple(p))
        else:
            out.append(corner)
    return out


def centred(X):
    n = len(X)
    cen = tuple(sum((p[i] for p in X), F.zero) / n for i in range(3))
    return [vsub(p, cen) for p in X], cen


Ac, ca = centred(A)
Akeys = set(vkey(p) for p in Ac)
G = geom.signed_perms(F)
found = []
for parity in (1, -1):
    B = chamfered(parity)
    HB = geom.exact_hull(B)
    cb = {}
    for f in HB['faces']:
        cb[len(f)] = cb.get(len(f), 0) + 1
    elB = set(repr(dot(vsub(B[i], B[j]), vsub(B[i], B[j]))) for i, j, _, _ in HB['edges'])
    check(f'construction B (cut corners of parity {parity:+d}): V={len(HB["verts"])} E={len(HB["edges"])} F={len(HB["faces"])}, faces {cb}, '
          f'squared edge lengths {sorted(elB)} (equilateral chamfered tetrahedron)',
          (len(HB['verts']), len(HB['edges']), len(HB['faces'])) == (16, 24, 10) and cb == {3: 4, 6: 6} and elB == {'4'})
    Bc, cbn = centred(B)
    maps = [g for g in G if set(vkey(matvec(g, p)) for p in Bc) == Akeys]
    say(f'  parity {parity:+d}: centre of B {[repr(x) for x in cbn]}, centre of A {[repr(x) for x in ca]}; '
        f'{len(maps)} signed permutations map B onto A exactly ')
    found.append((parity, len(maps)))
check('the cap solid (cube + four caps, K inscribed) is congruent to the equilateral chamfered tetrahedron: exact corner match '
      f'(maps found for parities {found})', any(n > 0 for _, n in found))
Bw, _ = centred(chamfered(-1, q(1)))
check('CONTROL must fail: the same construction with a wrong cut depth (c = 1, not equilateral) is not congruent to A',
      not any(set(vkey(matvec(g, p)) for p in Bw) == Akeys for g in G))
json.dump(dict(A_corners=[[repr(x) for x in p] for p in A], parities=found, checks=CH), open(os.path.join(OUT, 'chamfer.json'), 'w'), indent=1)
say('FINAL ok' if all(o for _, o in CH) else 'FINAL FAIL')
