"""DICTO 16 Dec 2026 ("another geometric structure subtly different to our heptahedrons"; "sounds like what im trying to build with
heptahedra"): is the Voronoi cell of an atom of cubic diamond (Goldberg's 16-faced space-filler 16-I, "the fundamental domain of the
diamond crystal") exactly the union of four of DICTO's T-heptahedra? Exact (Fractions).
Atom at 0, bonds b = (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1). Voronoi cell: x.v <= |v|^2/2 over the 4 bonded, 12 second and 12 third
neighbours (more than enough; the volume must be 8 = 64/8). T-heptahedra: the tetrahedron with faces x.b = 3/2 (corners -3/2 b) split
into its four centre pyramids; in each, the three outer corners cut at 1/3 (parallel to the opposite face), the centre corner kept.
Test: every corner of every piece satisfies the cell's inequalities, and the four volumes sum to the cell's volume (the pieces have
disjoint interiors, lying in different pyramids): then the union IS the cell. With Claude (Anthropic)."""
import itertools
from fractions import Fraction as Fr
import math
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def dot(a, b): return sum(x * y for x, y in zip(a, b))
exec(open('../../2026-12-11-heptahedron-rings/scripts/render_tet_star.py').read().split("def facets(P):")[1].split("TO = sorted")[0].join(["def facets(P):", ""]))
B = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
nbr = set(B)
for b1, b2 in itertools.permutations(B, 2): nbr.add(sub(b1, b2))                       # second neighbours (+-2,+-2,0)
for b1, b2, b3 in itertools.permutations(B, 3): nbr.add(tuple(x - y + z for x, y, z in zip(b1, b2, b3)))   # third
nbr.discard((0, 0, 0)); H = [(v, Fr(dot(v, v), 2)) for v in nbr]
exec(open('../../2026-12-14-goldberg-part4-octahedra/scripts/exact_parts.py').read().split('def faces(V, H):')[0].split('SYM =')[0])
Vc = polytope(H); Hc = [(n, d) for n, d in H if any(dot(n, v) == d for v in Vc)]
volc = vol(Vc)
O = (Fr(0),) * 3; W = [tuple(Fr(-3, 2) * x for x in b) for b in B]
pieces = []
for i in range(4):
    A, Bq, C = [W[j] for j in range(4) if j != i]
    pts = set()
    for X in (A, Bq, C): pts.add(tuple(X[k] + (O[k] - X[k]) / 3 for k in range(3)))
    for X, Y in itertools.combinations((A, Bq, C), 2):
        for t in (Fr(1, 3), Fr(2, 3)): pts.add(tuple(X[k] + t * (Y[k] - X[k]) for k in range(3)))
    pts.add(O); pieces.append(sorted(pts))
inside = all(dot(n, p) <= d for P in pieces for p in P for n, d in H)
vp = [vol(P) for P in pieces]
faces_c = facets(Vc); kinds = sorted(len(Q) for Q in faces_c.values())
ok = inside and sum(vp) == volc and volc == 8
print(f'Voronoi cell: {len(Vc)} corners, {len(faces_c)} faces (sides {kinds}), volume {volc} (expected 8)')
print(f'four T-heptahedra: volumes {vp}, sum {sum(vp)}; all corners inside the cell: {inside}')
print('FINAL ok: the atom cell of cubic diamond (16-I) = four T-heptahedra, exactly' if ok else 'FINAL FAIL: not equal')
