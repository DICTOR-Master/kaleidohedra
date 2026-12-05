"""Step 2a exact checks, integer/rational arithmetic only.
Coordinates: the shape-table corners (studies/2026-12-04-torus-sat-batch/data/shapes/shape_table.txt, hcp
distance 1) written as integers (X, Y, Z) with true point (X/2, Y/(2 sqrt3), Z/(2 sqrt6)); squared length of
a vector = X^2/4 + Y^2/12 + Z^2/24 (exact rationals).
(a) not centrally symmetric -> not an affine (hence not a similar) image of Goldberg's 8-V.
(c) truncated prism of 60-degree rhombic section, rhombic bases, two mirror planes, one lateral edge 0 -> 6-II-0.
(d) equal, corner by corner, to Goldberg's 8-XXIII construction (two 7-XXIX pieces joined at their base
    quadrilaterals) with triangle side s = sqrt3, cut fraction f = 1/3, heights h1 = h2 = 1/(2 sqrt6).
Run: python3 -I step2a_check.py"""
from fractions import Fraction as Fr
def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def add(*ps): return tuple(sum(x) for x in zip(*ps))
def dot(p, q): return Fr(p[0]*q[0], 4) + Fr(p[1]*q[1], 12) + Fr(p[2]*q[2], 24)
def d2(p, q): v = sub(p, q); return dot(v, v)
# (a): opposite (non-adjacent) corners A-F, B-E, C-D
a = dict(A=(0,0,0), B=(1,1,-1), C=(1,1,1), D=(1,-1,-2), E=(1,-1,2), F=(2,0,0))
mids = [add(a[p], a[q]) for p, q in ('AF', 'BE', 'CD')]
print('(a) sums of opposite corners:', mids, '-> centrally symmetric:', len(set(mids)) == 1)
# (c)
c = dict(A=(0,0,0), B=(0,-2,-1), C=(0,-2,1), D=(1,1,-1), E=(1,1,1), F=(1,-1,-2), G=(1,-1,2))
sec = [(0,0,0), (0,-2,0), (1,-1,0), (1,1,0)]           # normal section: corners of A, BC, FG, DE (lateral edges along Z)
print('(c) section sides^2', [d2(sec[i], sec[(i+1) % 4]) for i in range(4)],
      '; cos(angle at A) =', dot(sub(sec[1], sec[0]), sub(sec[3], sec[0])) / d2(sec[1], sec[0]))
print('(c) bases: GEAC sides^2', [d2(c[p], c[q]) for p, q in ('GE','EA','AC','CG')],
      '; BADF sides^2', [d2(c[p], c[q]) for p, q in ('BA','AD','DF','FB')])
print('(c) lateral edges^2: A 0; BC', d2(c['B'], c['C']), '; DE', d2(c['D'], c['E']), '; FG', d2(c['F'], c['G']))
mz = lambda p: (p[0], p[1], -p[2])
print('(c) mirror Z -> -Z maps corner set to itself:', {mz(p) for p in c.values()} == set(c.values()))
# second mirror: plane through A and the FG line, swaps B<->D, C<->E (checked through all distances)
sw = dict(A='A', B='D', C='E', D='B', E='C', F='F', G='G')
print('(c) map B<->D, C<->E preserves all distances:', all(d2(c[p], c[q]) == d2(c[sw[p]], c[sw[q]]) for p in c for q in c))
# (d) against the 8-XXIII construction
d = dict(c, H=(2,0,0))
corner = (0,-2,0)          # foot of the lateral edge BC in the join plane Z = 0
fsu, f1sw, fsw = (0,2,0), (2,2,0), (1,1,0)   # f*s*u, (1-f)*s*w, f*s*w
gvec, hz = (1,3,0), (0,0,1)                 # corner -> triangle centre; height h
s2 = Fr(3)
assert d2(fsu, (0,0,0)) == s2/9 and d2(f1sw, (0,0,0)) == 4*s2/9 and d2(fsw, (0,0,0)) == s2/9      # f = 1/3, s^2 = 3
assert dot(fsu, fsw) / (d2(fsu,(0,0,0))) == Fr(1,2)                                              # angle(u, w) = 60 deg
assert d2(gvec, (0,0,0)) == s2/3 and dot(gvec, fsu) == dot(gvec, fsw)                            # centroid on the bisector at s/sqrt3
assert d2(hz, (0,0,0)) == Fr(1,24)                                                               # h = 1/(2 sqrt6)
cen = add(corner, gvec)
con = dict(q1=add(corner, fsu), X=add(corner, f1sw), O1=add(cen, hz), O2=sub(cen, hz),
           m1=add(corner, hz), m2=sub(corner, hz), q21=add(corner, fsw, hz, hz), q22=sub(add(corner, fsw), add(hz, hz)))
match = dict(q1='A', X='H', O1='E', O2='D', m1='C', m2='B', q21='G', q22='F')
print('(d) corner by corner equal to 8-XXIII(s=sqrt3, f=1/3, h1=h2=1/(2 sqrt6)):', all(con[k] == d[v] for k, v in match.items()))
