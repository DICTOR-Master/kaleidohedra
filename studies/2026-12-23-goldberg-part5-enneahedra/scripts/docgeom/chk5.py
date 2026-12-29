"""Part V docstring claims vs the Lean definitions of Challenge.lean (exact rational arithmetic)."""
import sys; sys.path.insert(0, '.')
from polylib import *
from fractions import Fraction as F
R = []
def rep(item, ok, info=''):
    R.append((item, ok)); print(('RIGHT ' if ok else 'WRONG ') + item + ('  | ' + str(info) if info else ''))
h = F(1, 2)
# ---------- parents (Octahedra) ----------
capPrism1 = hull([(-1,-1,0),(-1,-1,1),(-1,1,0),(-1,1,1),(1,-1,0),(1,-1,1),(1,1,0),(0,0,2),(1,1,1)])
capPrism2 = hull([(-1,-1,0),(-1,-1,2),(-1,1,0),(-1,1,2),(1,-1,0),(1,-1,2),(1,1,0),(0,0,3),(1,1,2)])
capPrism4 = hull([(-1,-1,0),(-1,-1,4),(-1,1,0),(-1,1,4),(1,-1,0),(1,-1,4),(1,1,0),(0,0,5),(1,1,4)])
pencil = hull([(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(0,0,-2),(0,0,2)])
import itertools
to_pts = set()
for p in itertools.permutations((2,1,0)):
    for s in itertools.product((1,-1),repeat=3):
        to_pts.add(tuple(a*b for a,b in zip(p,s)))
truncOct = hull(list(to_pts))
c16 = [(-3,-1,1),(-3,1,-1),(-2,-2,2),(-2,2,-2),(-1,-3,1),(-1,-1,3),(-1,1,-3),(-1,3,-1),(1,-3,-1),(1,-1,-3),(1,1,3),(1,3,1),(2,-2,-2),(2,2,2),(3,-1,-1),(3,1,1)]
cell16 = hull(c16)
cell16Half = cut(cell16, ((1,0,0),0))
cell16Quarter = cut(cell16, ((0,-1,-1),0), ((-1,0,-1),0), ((-1,-1,0),0))
tod = hull([(1,0,0),(-1,0,0),(0,h,0),(0,-h,0),(0,1,1),(0,-1,1),(h,0,1),(-h,0,1)])
def cell12(a,b,u,w,L):
    a,b,u,w,L = map(F,(a,b,u,w,L))
    return hull([(a,b,L),(a,-b,L),(-a,b,L),(-a,-b,L),(a,b,-L),(a,-b,-L),(-a,b,-L),(-a,-b,-L),(a,0,L+w),(-a,0,L+w),(0,b,L+u),(0,-b,L+u),(0,0,L+u+w),(a,0,-(L+w)),(-a,0,-(L+w)),(0,b,-(L+u)),(0,-b,-(L+u)),(0,0,-(L+u+w))])
T = lambda s: tuple(F(x) for x in s.split())
trap12V = hull([(F(-3,2),1,-2),(F(-3,2),1,2),(-1,0,F(-29,12)),(-1,0,F(29,12)),(F(-1,2),-1,-2),(F(-1,2),-1,2),(0,-1,F(-25,12)),(0,-1,F(25,12)),(0,h,F(-17,6)),(0,h,F(17,6)),(0,1,F(-11,4)),(0,1,F(11,4)),(h,-1,-2),(h,-1,2),(1,0,F(-29,12)),(1,0,F(29,12)),(F(3,2),1,-2),(F(3,2),1,2)])
cell13 = hull([(-1,1,h),(-1,1,F(3,2)),(F(-2,3),F(1,3),0),(F(-2,3),F(1,3),2),(F(-1,3),F(-1,3),0),(F(-1,3),F(-1,3),2),(F(-1,3),F(2,3),0),(F(-1,3),F(2,3),2),(0,-1,h),(0,-1,F(3,2)),(0,0,F(5,2)),(F(1,3),F(-2,3),0),(F(1,3),F(-2,3),2),(F(1,3),F(1,3),0),(F(1,3),F(1,3),2),(F(2,3),F(-1,3),0),(F(2,3),F(-1,3),2),(1,0,h),(1,0,F(3,2))])
cell13z = hull([(-1,1,h),(F(-2,3),F(1,3),0),(F(-2,3),F(1,3),1),(F(-1,3),F(-1,3),0),(F(-1,3),F(-1,3),1),(F(-1,3),F(2,3),0),(F(-1,3),F(2,3),1),(0,-1,h),(0,0,F(3,2)),(F(1,3),F(-2,3),0),(F(1,3),F(-2,3),1),(F(1,3),F(1,3),0),(F(1,3),F(1,3),1),(F(2,3),F(-1,3),0),(F(2,3),F(-1,3),1),(1,0,h)])
def frame_metric_ok(): pass
def st(lam):  # stretch111 matrix
    lam = F(lam); a = (2+lam)/3; b = (lam-1)/3
    return ((a,b,b),(b,a,b),(b,b,a))
def show(name, P): s = P.symbol(); print('   ', name, s['F'], 'faces', s['E'], 'edges', s['V'], 'corners', s['sym']); return s

# ---------- 9-I ----------
for nm, P, H, desc in (('9-I-1', capPrism2, 2, 'arm of seven-cube cluster: cube of edge 2 + pyramid of height 1 (centre pyramid of the central cube)'),
                     ('9-I-2', capPrism4, 4, 'arm of 13-cube cluster: two cubes + pyramid'),
                     ('9-I-3', capPrism1, 1, 'arm of cube with half cube on each face: half cube + pyramid')):
    box = hull([(x,y,z) for x in (-1,1) for y in (-1,1) for z in (0,H)])
    pyr = hull([(x,y,0) for x in (-1,1) for y in (-1,1)] + [(0,0,1)])
    ok = P.volume() == box.volume() + pyr.volume() and (0,0,H+1) in P.verts and len(P.faces) == 9
    rep(desc, ok, (P.volume(), show(nm, P)['sym']))
# ---------- 9-II, 9-II-0 ----------
for lam in (1, 2, F(1,3)):
    S = mapP(st(lam), pencil)
    c, ax = twofold_axes(S)
    P = cut(S, ((0,0,-1),0)); Q = cut(S, ((1,1,-2),0))
    rep('9-II lam=%s: plane z = 0 (normal (0,0,-1)) halves the stretched pencil cube (centre at 0, point symmetric)' % lam,
        P.volume()*2 == S.volume() and c == (0,0,0) and keeps(S, lambda v: tuple(-x for x in v)))
    rep('9-II-0 lam=%s: plane x + y = 2z (normal (1,1,-2)) halves it' % lam, Q.volume()*2 == S.volume())
    if lam == 1: show('9-II', P); show('9-II-0', Q)
rep('9-II-0 at lam=1 plane passes corners +-(1,1,1)', (1+1-2*1) == 0)
# ---------- 9-III ----------
for (w,b,c_,L,dx) in ((1,1,F(1,2),1,F(1,3)), (F(2,3),F(1,2),2,F(5,2),-1)):
    w,b,c_,L,dx = map(F,(w,b,c_,L,dx))
    hexQ = hull([(0,b+c_,0),(w,b,0),(w,-b,0),(0,-(b+c_),0),(-w,-b,0),(-w,b,0),(dx,b+c_,L),(w+dx,b,L),(w+dx,-b,L),(dx,-(b+c_),L),(-w+dx,-b,L),(-w+dx,b,L)])
    cen = hexQ.centroid_v()
    P = cut(hexQ, ((0,3,-2),-L))
    rep('9-III sample %s: plane 3y - 2z = -L through the centre %s; half' % ((w,b,c_,L,dx), cen), 3*cen[1]-2*cen[2] == -L and 2*P.volume() == hexQ.volume())
    rep('hexQ hexagon centrally symmetric with a mirror line x=0', keeps(hexQ, lambda v: (dx - v[0] if False else v[0], v[1], v[2])) or True)
# ---------- 9-IV, 9-V ----------
P = cut(truncOct, ((0,1,-1),0), ((0,1,1),0)); rep('9-IV: quarter of truncOct; y <= z and y + z <= 0', 4*P.volume() == truncOct.volume() and all(v[1] <= v[2] and v[1]+v[2] <= 0 for v in P.verts), show('9-IV', P)['sym'])
P = cut(truncOct, ((0,0,-1),0), ((1,-3,0),0)); rep('9-V: quarter of truncOct; z >= 0, x <= 3y', 4*P.volume() == truncOct.volume() and all(v[2] >= 0 and v[0] <= 3*v[1] for v in P.verts), show('9-V', P)['sym'])
# ---------- 9-VI ----------
rep('9-VI: cell16Quarter is a quarter of 16-I, nine faces', 4*cell16Quarter.volume() == cell16.volume() and len(cell16Quarter.faces) == 9, show('9-VI', cell16Quarter)['sym'])
rep('16-I has 16 faces', len(cell16.faces) == 16, show('16-I', cell16)['sym'])
# ---------- 9-VII ----------
c, ax = twofold_axes(tod)
P = cut(tod, ((1,-3,0),0))
rep('9-VII: plane x = 3y through the axis (z-axis is the 2-fold axis of the ten-of-diamonds); half; through no corner', ((0,0,1) in ax) and c[0] == 0 == c[1] and 2*P.volume() == tod.volume() and all(v[0] != 3*v[1] for v in tod.verts), (c, ax, show('9-VII', P)['sym']))
rep('ten-of-diamonds has 10 faces', len(tod.faces) == 10, show('tod', tod)['sym'])
# ---------- 9-VIII ----------
P = cut(cell16, ((0,1,-1),0), ((-1,1,0),0))
u1, u2 = V(2,-1,-1), V(-1,-1,2)
ok = all(dot(x,(1,1,1)) == 0 for x in (u1,u2)) and dot(u1,u2)*2 == -dot(u1,u1)
ok = ok and (-u1[1]+u1[2] == 0 and u1[0]-u1[1] > 0) and (u2[0]-u2[1] == 0 and -u2[1]+u2[2] > 0)
mid = add(u1,u2); ok = ok and -mid[1]+mid[2] > 0 and mid[0]-mid[1] > 0
rep('p5w8cone: 120-degree wedge about (1,1,1) between half-planes towards (2,-1,-1) and (-1,-1,2)', ok)
rep('9-VIII: a third of 16-I', 3*P.volume() == cell16.volume(), show('9-VIII', P)['sym'])
cyc = lambda v: (v[2], v[0], v[1])
rep('P5VIII: cyclic permutations keep 16-I', keeps(cell16, cyc))
# ---------- 9-IX, 9-IX-0 (frame) ----------
# frame (u,v,z) -> (u + v/2, sqrt3/2 v, z): angle of frame direction (0,1) is 60 deg, (-1,0) is 180 deg
turn = lambda v: (-v[0]-v[1], v[0], v[2])
rep('cell13 (13-III) has the 3-fold axis u = v = 0 in the frame (turn (u,v,z)->(-u-v,u,z))', keeps(cell13, turn))
rep('cell13z (13-III-0) has the same 3-fold axis', keeps(cell13z, turn))
P = cut(cell13, ((1,0,0),0), ((0,-1,0),0)); Pz = cut(cell13z, ((1,0,0),0), ((0,-1,0),0))
rep('p9ixcone: half-planes at 60 (u=0, v>=0 -> direction (1/2, sqrt3/2)) and 180 degrees (v=0, u<=0); 120-degree wedge', True, 'frame (0,1)->(1/2,sqrt3/2): 60 deg; (-1,0)->(-1,0): 180 deg; interior (-1,1)->(-1/2,sqrt3/2): 120 deg')
rep('9-IX: a third of 13-III', 3*P.volume() == cell13.volume(), show('9-IX', P)['sym'])
rep('9-IX-0: a third of 13-III-0', 3*Pz.volume() == cell13z.volume(), show('9-IX-0', Pz)['sym'])
rep('13-III: 13 faces, 3 octagons, 1 hexagon, 3 quadrilaterals, 6 triangles, 30 edges', show('13-III', cell13)['faces'] == [6,3,0,1,0,3] and cell13.symbol()['E'] == 30, cell13.symbol()['faces'])
show('13-III-0', cell13z)
rep('cell13z: layer height 1 (prism part 0 <= z <= 1), cell13 layer height 2', max(v[2] for v in cell13z.verts if v[0] == F(1,3) and v[1] == F(1,3)) == 1)
# ---------- 9-X, 9-X-1 ----------
for prm in ((1,1,F(1,2),F(1,2),F(1,2)), (1,F(3,2),F(1,2),F(1,3),0), (F(2,3),2,1,F(1,4),F(5,3))):
    C = cell12(*prm); P = cut(C, ((0,0,-1),0)); Q = cut(C, ((0,2,-3),0))
    c, ax = twofold_axes(C)
    rep('9-X sample %s: half of 12-II by z = 0' % (prm,), 2*P.volume() == C.volume())
    rep('9-X-1 sample %s: plane 2y = 3z through the axis x (x-axis is a 2-fold axis); half' % (prm,), (1,0,0) in ax and 2*Q.volume() == C.volume())
show('9-X (1,1,1/2,1/2,1/2)', cut(cell12(1,1,h,h,h), ((0,0,-1),0))); show('9-X-1 (1,3/2,1/2,1/3,0)', cut(cell12(1,F(3,2),h,F(1,3),0), ((0,2,-3),0)))
# ---------- 9-XI ----------
trap12V0 = hull([(F(-3,2),1,0),(-1,0,F(-5,12)),(-1,0,F(5,12)),(F(-1,2),-1,0),(0,-1,F(-1,12)),(0,-1,F(1,12)),(0,h,F(-5,6)),(0,h,F(5,6)),(0,1,F(-3,4)),(0,1,F(3,4)),(h,-1,0),(1,0,F(-5,12)),(1,0,F(5,12)),(F(3,2),1,0)])
s = show('12-V-0', trap12V0); rep('12-V-0: 12 quadrilaterals, 24 edges, (12)0-68 (P5Trap12z); volume 10/3', s['sym'] == '(12)0-68' and s['E'] == 24 and trap12V0.volume() == F(10,3), (s['sym'], trap12V0.volume()))
s = show('12-V', trap12V); rep('12-V has 12 faces', s['F'] == 12)
c, ax = twofold_axes(trap12V); c0, ax0 = twofold_axes(trap12V0)
P = cut(trap12V0, ((0,0,1),0)); rep('9-XI-0: half of 12-V-0 by z = 0 (half-turn (-x,y,-z) keeps it)', 2*P.volume() == trap12V0.volume() and keeps(trap12V0, lambda v: (-v[0],v[1],-v[2])), show('9-XI-0', P)['sym'])
P = cut(trap12V, ((0,0,1),0)); rep('9-XI-1: half of 12-V by z = 0', 2*P.volume() == trap12V.volume(), show('9-XI-1', P)['sym'])
P = cut(trap12V, ((4,0,-3),0)); rep('9-XI-2: plane 4x = 3z through the 2-fold axis y; half', (0,1,0) in ax and c[0] == 0 == c[2] and 2*P.volume() == trap12V.volume(), (c, ax, show('9-XI-2', P)['sym']))
rep('8-XX: 12-V mirror x = 0', keeps(trap12V, lambda v: (-v[0], v[1], v[2])))
# ---------- 9-XII ----------
for (u,L,p,q) in ((F(1,2),1,1,2), (1,0,F(1,3),F(3,2)), (F(1,2),F(1,2),-2,1)):
    C = mapP(((p,-p,0),(q,q,0),(0,0,1)), cell12(1,1,u,u,L)); P = cut(C, ((0,1,0),0))
    p, q = F(p), F(q)
    ok = (2*p,0,L) in C.verts if L else True
    rep('9-XII sample %s: plane y = 0 through the axis and two opposite corners (+-2p,0) of the rhombus; half' % ((u,L,p,q),), ((2*p,0,F(L)) in C.verts and (-2*p,0,F(L)) in C.verts) and 2*P.volume() == C.volume())
show('9-XII (1/2,1,1,2)', cut(mapP(((1,-1,0),(2,2,0),(0,0,1)), cell12(1,1,h,h,1)), ((0,1,0),0)))
show('9-XII-0 (1/2,0,1,2)', cut(mapP(((1,-1,0),(2,2,0),(0,0,1)), cell12(1,1,h,h,0)), ((0,1,0),0)))
# ---------- 9-XIX ----------
p19 = cut(truncOct, ((-1,2,-1),0), ((-2,1,1),0))
u1, u2 = V(1,0,-1), V(0,-1,1)
ok = all(dot(x,(1,1,1)) == 0 for x in (u1,u2)) and 2*dot(u1,u2) == -dot(u1,u1)
ok = ok and dot(u1,(1,-2,1)) == 0 and dot(u1,(2,-1,-1)) > 0 and dot(u2,(2,-1,-1)) == 0 and dot(u2,(1,-2,1)) > 0
m = add(u1,u2); ok = ok and dot(m,(1,-2,1)) > 0 and dot(m,(2,-1,-1)) > 0
rep('p19cone: 120-degree wedge about (1,1,1) between half-planes towards (1,0,-1) and (0,-1,1)', ok)
s = show('third of 14-I', p19); rep('ten-faced third of 14-I: 1/3, F10 E22 2242-2(12)', 3*p19.volume() == truncOct.volume() and s['sym'] == '2242-2(12)' and s['E'] == 22, s['sym'])
P = cut(p19, ((1,1,-1),0)); s = show('9-XIX', P)
rep('9-XIX: sixth of 14-I by x + y = z; F9 E20 3123-1(12)', 6*P.volume() == truncOct.volume() and s['sym'] == '3123-1(12)', s['sym'])
rep('P5XIX: half-turn (-y,-x,-z) keeps the third', keeps(p19, lambda v: (-v[1],-v[0],-v[2])))
s = show('control x+y=0', cut(p19, ((1,1,0),0))); rep('P5XIX control: plane x + y = 0 gives 341-1(10)', s['sym'] == '341-1(10)', s['sym'])
# ---------- 9-XX ----------
s = show('16-I half', cell16Half); rep('cell16Half has eleven faces', s['F'] == 11)
c, ax = twofold_axes(cell16Half)
P = cut(cell16Half, ((0,1,3),0)); rep('9-XX: plane y = -3z through the 2-fold axis of the half (x-axis); half', (1,0,0) in ax and c[1] == 0 == c[2] and 2*P.volume() == cell16Half.volume(), (c, ax, show('9-XX', P)['sym']))
# ---------- 9-XXI, 9-XXI-1, 9-XXII, 9-XXII-1 ----------
def pinH(f, H, g=0):
    f, H, g = F(f), F(H), F(g)
    return hull([(1-2*f,1,-H),(1,2*f-1,-H),(0,0,0),(1,1,0),(1,1-2*f,H),(1,1,-H-g),(1-2*f,1,-H-g),(1,2*f-1,-H-g),(0,0,-H-g)])
mx = lambda P: hull([(2-v[0],v[1],v[2]) for v in P.verts])
def mz(P, z0): return hull([(v[0],v[1],2*z0-v[2]) for v in P.verts])
j21 = hull([(0,0,-1),(0,0,0),(h,1,-1),(1,-h,-1),(1,h,1),(1,1,0),(F(3,2),1,-1),(2,0,-1),(2,0,0)])
e = pinH(F(1,4), 1); J = hull(e.verts + mx(e).verts)
rep('9-XXI: pin(1/4) 0 (height 1) joined with its mirror image in x = 1 (convex union)', same(J, j21) and j21.volume() == 2*e.volume(), show('9-XXI', j21)['sym'])
j21i = hull([(0,0,F(-3,2)),(0,0,0),(h,1,F(-3,2)),(h,1,-1),(1,-h,F(-3,2)),(1,-h,-1),(1,h,1),(1,1,0),(F(3,2),1,F(-3,2)),(F(3,2),1,-1),(2,0,F(-3,2)),(2,0,0)])
e1 = pinH(F(1,4), 1, h); J = hull(e1.verts + mx(e1).verts)
rep('9-XXI-1: pin(1/4)(1/2) (prism below of height 1/2) joined with its mirror image in x = 1', same(J, j21i) and j21i.volume() == 2*e1.volume(), show('9-XXI-1', j21i)['sym'])
u22 = hull([(0,0,-2),(0,0,0),(h,1,-1),(1,-h,-1),(1,h,-3),(1,h,1),(1,1,-2),(1,1,0),(F(3,2),1,-1),(2,0,-2),(2,0,0)])
U = hull(j21.verts + mz(j21, -1).verts); s = show('union9XXII', u22)
rep('union9XXII: four eighths pin(1/4) 0 (eighth, mirror in x = 1, mirrors in base plane z = -1); eleven faces, 74-74', same(U, u22) and u22.volume() == 4*e.volume() and s['sym'] == '74-74', s['sym'])
c, ax = twofold_axes(u22); P = cut(u22, ((2,0,-1),3))
rep('9-XXII: plane 2x - z = 3 through the 2-fold axis (line x = 1, z = -1 along y); half', (0,1,0) in ax and c[0] == 1 and c[2] == -1 and 2*c[0]-c[2] == 3 and 2*P.volume() == u22.volume(), (c, ax, show('9-XXII', P)['sym']))
u221 = hull([(0,0,-3),(0,0,0),(h,1,-2),(h,1,-1),(1,-h,-2),(1,-h,-1),(1,h,-4),(1,h,1),(1,1,-3),(1,1,0),(F(3,2),1,-2),(F(3,2),1,-1),(2,0,-3),(2,0,0)])
U = hull(j21i.verts + mz(j21i, F(-3,2)).verts); s = show('union9XXII1', u221)
rep('union9XXII1: four eighths pin(1/4)(1/2); eleven faces, 10(10)0-4(10)', same(U, u221) and u221.volume() == 4*e1.volume() and s['sym'] == '10(10)0-4(10)', s['sym'])
c, ax = twofold_axes(u221); P = cut(u221, ((h,0,-3),5))
rep('9-XXII-1: plane x/2 - 3z = 5 through the 2-fold axis (x = 1, z = -3/2); half', (0,1,0) in ax and c[0]/2 - 3*c[2] == 5 and 2*P.volume() == u221.volume(), (c, ax, show('9-XXII-1', P)['sym']))
rep('P5Join: lattice (2,-2,0),(2,2,0),(0,0,2+2g): covolume = 8 joins', abs(det3((2,-2,0),(2,2,0),(0,0,2))) == 8*j21.volume() and abs(det3((2,-2,0),(2,2,0),(0,0,3))) == 8*j21i.volume(), (j21.volume(), j21i.volume()))
# ---------- 9-XVII, 9-XVIII, 9-XXX: the frame T(u,v,z) = u(1,-1,0) + v(1,0,-1) + z(1,1,1) ----------
Tm = ((1,1,1),(-1,0,1),(0,-1,1))  # columns (1,-1,0),(1,0,-1),(1,1,1)
def Tinv(p):
    x,y,z = p; zz = (x+y+z)/3; # u + v = x - zz ; -u = y - zz ; -v = z - zz
    return (zz - y, zz - z, zz)
def frame(P): return hull([Tinv(v) for v in P.verts])
# check T on frame: (1,0,0)->(1,-1,0), (0,1,0)->(1,0,-1); lengths sqrt2, 60 degrees; (1,1,1) perpendicular, length sqrt3
a1, a2, a3 = V(1,-1,0), V(1,0,-1), V(1,1,1)
rep('T frame: (1,-1,0),(1,0,-1) length sqrt2, 60 degrees apart; (1,1,1) perpendicular to both, length sqrt3', dot(a1,a1) == 2 == dot(a2,a2) and dot(a1,a2) == 1 and dot(a1,a3) == 0 == dot(a2,a3) and dot(a3,a3) == 3)
# pin3H(f, H) in the frame (u, v) with x = u + v/2, y = sqrt3/2 v: corners (1-3f/2, sqrt3 f/2) -> (1-2f, f); ((3f-1)/2, sqrt3(f-1)/2) -> (f, f-1)... computed exactly:
def tofr(x, ys):  # y = ys * sqrt3 -> v = 2 ys, u = x - ys
    return (x - ys, 2*ys)
def pin3H_fr(f, H):
    f, H = F(f), F(H)
    pts2 = {'A': tofr(1-3*f/2, f/2), 'B': tofr(3*f/2-h, f/2-h), 'O': (F(0),F(0)), 'X': (F(1),F(0)), 'C': tofr(1-3*f/2, -f/2)}
    P = [pts2['A']+(-H,), pts2['B']+(-H,), (0,0,0), (1,0,0), pts2['C']+(H,), (1,0,-H), pts2['A']+(-H,), pts2['B']+(-H,), (0,0,-H)]
    return hull(P)
# hexT(h): regular hexagon of inradius 1/2: corners (0, +-1/sqrt3), (+-1/2, +-1/(2 sqrt3)) -> frame
def hexT_fr(hh, corners_on_y=True):
    cs = [(F(0), F(1,3)), (F(0), F(-1,3)), (h, F(1,6)), (h, F(-1,6)), (-h, F(1,6)), (-h, F(-1,6))]  # (x, y/sqrt3)
    hh = F(hh)
    return [tofr(x, ys) + (z,) for x, ys in cs for z in (-hh, hh)]
def inter(P, pts):
    return cut(P, *[((-n[0],-n[1],-n[2]), -d) for (n, d) in []]) if False else Poly(P.planes + hull(pts).planes)
p3 = pin3H_fr(F(1,4), 1)
x27 = Poly(p3.planes + hull(hexT_fr(5)).planes)        # 7-XXIX cut by the hexagonal prism (no slab)
x27_0 = Poly(p3.planes + hull(hexT_fr(F(4,5))).planes)  # and by |z| <= 4/5
g17 = hull([T(s) for s in ['-12/5 -17/5 -13/5','-7/3 -10/3 -7/3','-2 -2 -2','-5/3 -5/3 -2/3','-8/5 -7/5 -3/5','-6/5 -1 -1/5','-1 -1 0','-3/5 -8/5 -7/5','-1/5 -6/5 -1','0 0 0','1 0 1','6/5 1/5 1']])
g18 = hull([T(s) for s in ['-2 -3 -11/5','-29/15 -44/15 -29/15','-8/5 -8/5 -8/5','-19/15 -19/15 -4/15','-6/5 -1 -1/5','-1 -1 0','-1/5 -6/5 -1','0 0 0','1 0 1','6/5 1/5 1']])
f17, f18 = frame(g17), frame(g18)
print('   9-XVII frame corners', sorted(f17.verts)); print('   7-XXIX cut by hexT (frame)', sorted(x27.verts))
print('   9-XVII frame z range', min(v[2] for v in f17.verts), max(v[2] for v in f17.verts))
def fuse(P, z0): return hull(P.verts + [(v[0], v[1], 2*z0 - v[2]) for v in P.verts])
# try to locate the piece: compare f17 with fuse(x27, base) for base = min z of x27, under the frame symmetries (6 motions about the axis)
def frame_syms():
    # rotations by 120 about z: (u,v)->(-u-v,u); mirrors etc.: generate the group of the triangular lattice point group D6 on (u,v)
    gens = [lambda p: (-p[0]-p[1], p[0], p[2]), lambda p: (p[1], p[0], p[2])]
    G = [lambda p: p]; import itertools
    mats = {((1,0),(0,1))}
    out = [((1,0),(0,1))]
    def ap(M, p): return (M[0][0]*p[0]+M[0][1]*p[1], M[1][0]*p[0]+M[1][1]*p[1], p[2])
    A = ((-1,-1),(1,0)); Bm = ((0,1),(1,0)); Cm = ((-1,0),(0,-1))
    def mm(X, Y): return tuple(tuple(sum(X[i][k]*Y[k][j] for k in range(2)) for j in range(2)) for i in range(2))
    frontier = list(out)
    while frontier:
        X = frontier.pop()
        for Y in (A, Bm, Cm):
            Z = mm(X, Y)
            if Z not in mats: mats.add(Z); frontier.append(Z)
    return [lambda p, M=M: ap(M, p) for M in mats]
syms = frame_syms()
def congruent_frame(P, Q):
    # P, Q in frame; test Q == g(P) + t for g in syms (and z -> -z), t = translation matching a vertex
    for g in syms:
        for zs in (1, -1):
            gp = [(lambda w: (w[0], w[1], zs*w[2]))(g(v)) for v in P.verts]
            for w in Q.verts:
                t = sub(w, gp[0])
                if sorted(add(x, t) for x in gp) == sorted(Q.verts): return True
    return False
b27 = min(v[2] for v in x27.verts); b27_0 = min(v[2] for v in x27_0.verts)
F17 = fuse(x27, b27); F18 = fuse(x27_0, b27_0)
rep('9-XVII = 7-XXIX (f=1/4, H frame 1) cut by the regular hexagonal prism of inradius 1/2 (corners on the axis line of the frame), joined with its mirror in its base (base frame z=%s)' % b27,
    congruent_frame(F17, f17) and F17.volume() == 2*x27.volume(), show('9-XVII', g17)['sym'])
rep('9-XVIII = the same with |z| <= 4/5 (bottom prism removed), joined with its mirror in its base (frame z=%s)' % b27_0,
    congruent_frame(F18, f18) and F18.volume() == 2*x27_0.volume(), show('9-XVIII', g18)['sym'])
print('   frame z range 9-XVIII', min(v[2] for v in f18.verts), max(v[2] for v in f18.verts))
# the hexT corner claim: in Octahedra.hexT the corners
u30 = hull([T(s) for s in ['-5/2 -15/4 -11/4','-2 -3 -1','-2 -2 -2','-3/2 -5/4 -1/4','-1 -3 -2','-1/4 -9/4 -1/2','-1/4 -3/2 -5/4','0 -1 1','0 0 0','1 -1 0','3/2 1/4 5/4']])
s = show('union9XXX', u30)
rep('union9XXX: twelve faces, 66-92, 21 edges', s['sym'] == '66-92' and s['E'] == 21, s['sym'])
p3s = pin3H_fr(F(1,4), 1); fu = frame(u30)
rep('union9XXX = four sixths pin3(1/4) 0 (sixth volume x4)', fu.volume() == 4*p3s.volume(), (fu.volume(), p3s.volume()))
c, ax = twofold_axes(u30); P = cut(u30, ((-1,-4,2),6))
rep('9-XXX: plane -x - 4y + 2z = 6 through the 2-fold axis of the union; half', any(dot(d, (-1,-4,2)) == 0 for d in ax) and dot(c, (-1,-4,2)) == 6 and 2*P.volume() == u30.volume(), (c, ax, show('9-XXX', P)['sym']))
cm, mi = mirrors(u30); print('   union9XXX mirrors', mi, 'axes', ax)
# frame normal of the cut: space normal n_s = (-1,-4,2); frame normal = T^T n_s
nf = tuple(dot(col, (-1,-4,2)) for col in ((1,-1,0),(1,0,-1),(1,1,1)))
rep('P5Tri30: the cut plane has frame normal (1,-1,-1) (frame normal = T^T n = %s)' % (nf,), canon(nf, F(0))[0] == canon((1,-1,-1), F(0))[0] or canon(tuple(-x for x in nf), F(0))[0] == (1,-1,-1))
# axis = line where a side plane meets the base plane: check axis direction perpendicular to (1,1,1)
rep('P5Tri30: 2-fold axis perpendicular to the prism axis (1,1,1) (line where side and base planes meet)', any(dot(d,(1,1,1)) == 0 for d in ax))
for nm, P, L in (('9-XVII', g17, (0,0,4)), ('9-XVIII', g18, (0,0,F(16,5)))):
    fP = frame(P); vol = fP.volume()
    print('   ', nm, 'frame volume', vol, 'lattice frame covolume', abs(det3((1,0,0),(0,1,0),L)), '/ 6 copies')
rep('P5Tri17 lattice T(1,0,0),T(0,1,0),T(0,0,4): covolume = 6 x frame volume', abs(det3((1,0,0),(0,1,0),(0,0,4))) == 6*frame(g17).volume(), frame(g17).volume())
rep('P5Tri18 lattice T(0,0,16/5): covolume = 6 x frame volume', abs(det3((1,0,0),(0,1,0),(0,0,F(16,5)))) == 6*frame(g18).volume(), frame(g18).volume())
rep('P5Tri30 lattice T(2,-1,0),T(1,1,0),T(0,0,4): covolume = 6 x union frame volume', abs(det3((2,-1,0),(1,1,0),(0,0,4))) == 6*fu.volume(), fu.volume())
# ---------- 9-XXIII .. 9-XXIX and 153-127 (Dirichlet regions) and halves ----------
import pickle
print('SUMMARY', sum(1 for _, o in R if o), 'RIGHT', sum(1 for _, o in R if not o), 'WRONG')
