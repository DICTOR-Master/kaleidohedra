"""Fable area 7 (29 Dec 2026): root steps that were marked 'to check', as exact lemmas where a short check exists.
Lemma S1 (Sommerville's tetrahedron No. 1 -> the rhombic dodecahedron). No. 1 is the tetrahedron with two opposite edges 2
and four edges sqrt 3 (here scaled by 1/2: corners (0,0,0), (1,0,0), (1/2,1/2,1/2), (1/2,1/2,-1/2), a cell of the
body-centred cubic lattice). Its 24 images under the 48 symmetries of the cube that fix the origin are 24 tetrahedra with a
common corner; they have no common interior points, and their union is the convex hull of the 14 points (+-1,0,0) and
(+-1/2,+-1/2,+-1/2): the rhombic dodecahedron (12 rhombs, 24 edges, corners 6 of degree four and 8 of degree three), which
fills space by the translations (x, y, z), x + y + z even (checked: the hull and its 18 nearest translates have no common
interior point; volume 2 = volume of a cell of that lattice). Control that must fail: the same with the Hill tetrahedron
(0,0,0), (1,0,0), (1,1,0), (1,1,1) (1/6 of a cube): its images do not make the rhombic dodecahedron.
Lemma V1 (8-V -> the rhombic dodecahedron). The square bipyramid (+-1,+-1,0), (0,0,+-1) of Part IV (8-V at stretch 1) is the
union of the four No. 1 tetrahedra around one long edge; six of them, one on each long edge at a lattice point, make the rhombic
dodecahedron. The stretch of 8-V (factor lam along the threefold axis (1,1,1)) commutes with the six symmetries used (the
threefold turns about that axis and the point reflection), so for every lam > 0 six congruent copies of 8-V(lam) make the
rhombic dodecahedron stretched along a threefold axis, an affine image of Fedorov's and itself a parallelohedron. Checked
exactly at lam = 1, 1/2, 2, 7/3: six pieces, pairwise congruent, no common interior points, union = hull, hull has the rows of
the rhombic dodecahedron and is centrally symmetric. Control that must fail: the stretch along (1,0,0) (pieces not congruent).
Lemma C1 (the cube's centre pyramid -> the cube): six images of the pyramid (centre, one face) make the cube. Exact.
With Claude (Anthropic)."""
import itertools
from fractions import Fraction as Fr
from fa_lib import *
from fa6_chipless import hull_planes
OH = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def act(g, v): p, s = g; return tuple(s[i] * v[p[i]] for i in range(3))
def rank3(pts):
    return any(det3(sub(c[1], c[0]), sub(c[2], c[0]), sub(c[3], c[0])) != 0 for c in itertools.combinations(pts, 4))
def overlap(A, B):
    I = Poly(list(A.planes) + list(B.planes)); return len(I.V) >= 4 and rank3(I.V)
def star(T0, label, want_rd):
    tets = {frozenset(act(g, v) for v in T0) for g in OH}; P = [Poly(hull_planes(sorted(t))) for t in tets]
    vol = sum(p.volume() for p in P); pts = sorted(set(v for t in tets for v in t)); H = Poly(hull_planes(pts))
    ov = sum(1 for a, b in itertools.combinations(P, 2) if overlap(a, b))
    d2 = sorted(dot(sub(a, b), sub(a, b)) for a, b in itertools.combinations(T0, 2))
    rd = H.key() == (12, (4,) * 12, 24, tuple([3] * 8 + [4] * 6)) and vol == H.volume() and ov == 0
    print(f'{label}: squared edges {[str(x) for x in d2]}; images with the origin as corner: {len(tets)}; pairs with a common interior point: {ov}; total volume {vol}; hull {H.row()}, volume {H.volume()}')
    print('   => union of the images = rhombic dodecahedron:', rd, '' if rd == want_rd else '  UNEXPECTED')
    return rd, H
h = Fr(1, 2); ok = True
r1, RD = star([(Fr(0),) * 3, (Fr(1), Fr(0), Fr(0)), (h, h, h), (h, h, -h)], 'Sommerville No. 1 (half scale)', True); ok &= r1
tr = [t for t in itertools.product((-2, -1, 0, 1, 2), repeat=3) if sum(t) % 2 == 0 and any(t) and dot(t, t) <= 4]
ovt = sum(1 for t in tr if overlap(RD, Poly([(pl[0], pl[1], pl[2], pl[3] + dot(pl[:3], t)) for pl in RD.planes])))
print(f'   rhombic dodecahedron against its {len(tr)} nearest translates (x + y + z even): common interior points {ovt}; volume {RD.volume()} = cell volume 2: {RD.volume() == 2}')
ok &= ovt == 0 and RD.volume() == 2
r2, _ = star([(Fr(0),) * 3, (Fr(1), Fr(0), Fr(0)), (Fr(1), Fr(1), Fr(0)), (Fr(1), Fr(1), Fr(1))], 'control that must fail: Hill tetrahedron (1/6 of the cube)', False); ok &= not r2
pyr = [(Fr(0),) * 3] + [(Fr(1), Fr(a), Fr(b)) for a in (1, -1) for b in (1, -1)]
ims = {frozenset(act(g, v) for v in pyr) for g in OH}; PP = [Poly(hull_planes(sorted(t))) for t in ims]
cube = Poly(hull_planes(sorted(set(v for t in ims for v in t))))
c1 = len(ims) == 6 and sum(p.volume() for p in PP) == cube.volume() == 8 and not any(overlap(a, b) for a, b in itertools.combinations(PP, 2)) and cube.key()[:3] == (6, (4,) * 6, 12)
print(f'cube centre pyramid: images {len(ims)}, total volume {sum(p.volume() for p in PP)}, hull {cube.row()}: six make the cube: {c1}'); ok &= c1
# Lemma V1. Part IV frame: bipyramid centre at the origin, apexes (0,0,+-1); centre of the rhombic dodecahedron at (0,0,-1)
bip = [(Fr(1), Fr(1), Fr(0)), (Fr(1), Fr(-1), Fr(0)), (Fr(-1), Fr(-1), Fr(0)), (Fr(-1), Fr(1), Fr(0)), (Fr(0), Fr(0), Fr(1)), (Fr(0), Fr(0), Fr(-1))]
c0 = (Fr(0), Fr(0), Fr(-1)); rel = [sub(v, c0) for v in bip]
four = [t for t in [frozenset(tuple(2 * x for x in act(g, v)) for v in [(Fr(0),) * 3, (Fr(1), Fr(0), Fr(0)), (h, h, h), (h, h, -h)]) for g in OH] if all(v in [tuple(x) for x in rel] for v in t)]
four = set(four); PB = Poly(hull_planes(sorted(rel)))
b1 = len(four) == 4 and sum(Poly(hull_planes(sorted(t))).volume() for t in four) == PB.volume()
print(f'bipyramid of Part IV = union of {len(four)} No. 1 tetrahedra around a long edge (volumes add up: {b1})'); ok &= b1
def stretched(lam, n):
    nn = dot(n, n); S = lambda v: tuple(v[i] + (lam - 1) * dot(v, n) * n[i] / nn for i in range(3))
    ims = {frozenset(S(act(g, v)) for v in rel) for g in OH}; P = [Poly(hull_planes(sorted(t))) for t in ims]
    H = Poly(hull_planes(sorted(set(v for t in ims for v in t))))
    ov = sum(1 for a, b in itertools.combinations(P, 2) if overlap(a, b)); vol = sum(p.volume() for p in P)
    G = lambda p: [[dot(sub(a, p.V[0]), sub(b, p.V[0])) for b in p.V] for a in p.V]
    cong = all(len(isometries(P[0], p, [[1, 0, 0], [0, 1, 0], [0, 0, 1]])) > 0 for p in P[1:]) if True else None
    cs = set(H.V) == set(tuple(-x for x in v) for v in H.V)
    good = len(ims) == 6 and ov == 0 and vol == H.volume() and H.key() == (12, (4,) * 12, 24, tuple([3] * 8 + [4] * 6)) and cs
    return good, cong, H
for lam in (Fr(1), Fr(1, 2), Fr(2), Fr(7, 3)):
    good, cong, H = stretched(lam, (1, 1, 1))
    print(f'8-V at stretch {lam} along (1,1,1): six pieces make a centrally symmetric solid with the rows of the rhombic dodecahedron: {good}; the six pieces congruent: {cong}'); ok &= good and cong
good, cong, H = stretched(Fr(2), (1, 0, 0))
print(f'control that must fail, stretch 2 along (1,0,0): union {good}; six pieces congruent: {cong}'); ok &= not cong
print('FINAL', 'ok' if ok else 'FAIL')
