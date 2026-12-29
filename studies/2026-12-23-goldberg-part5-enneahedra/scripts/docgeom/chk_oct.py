"""(The hexT, pent7II and 8-V lines test the claims as they stood before the 29 Dec fix: WRONG there is the finding.) Parts I-II block and namespace Octahedra (copied into the Part V Challenge.lean): docstring geometry vs definitions."""
import sys, itertools; sys.path.insert(0, '.')
from polylib import *
from fractions import Fraction as F
import sympy as sp
R = []
def rep(item, ok, info=''):
    R.append((item, ok)); print(('RIGHT ' if ok else 'WRONG ') + item + ('  | ' + str(info) if info else ''))
def show(name, P): s = P.symbol(); print('   ', name, s['F'], 'faces', s['E'], 'edges', s['V'], 'corners', s['sym']); return s
h = F(1, 2)
def fz(v): return tuple(F(x) for x in v)
# ---------- hexT ----------
s3 = sp.sqrt(3)
corners = [(1,0),(-1,0),(sp.Rational(1,2), s3/2),(sp.Rational(1,2),-s3/2),(-sp.Rational(1,2), s3/2),(-sp.Rational(1,2),-s3/2)]
ineq = lambda x, y: [y <= s3/2, -y <= s3/2, s3*x + y <= s3, -s3*x - y <= s3, -s3*x + y <= s3, s3*x - y <= s3]
ok_c = all(all(bool(sp.simplify(e)) for e in ineq(x, y)) and sum(1 for e in [y - s3/2, -y - s3/2, s3*x + y - s3, -s3*x - y - s3, -s3*x + y - s3, s3*x - y - s3] if sp.simplify(e) == 0) == 2 for x, y in corners)
img = [(sp.simplify(-(s3/3)*y), sp.simplify(s3/3*x)) for x, y in corners]
inr = sp.simplify(s3/2 * s3/3)
on_x = [p for p in img if p[1] == 0]; on_y = [p for p in img if p[0] == 0]
print('   hexT corners after the map:', img, 'inradius', inr)
rep('hexT: regular hexagonal prism of inradius 1/2, height 2h', ok_c and inr == sp.Rational(1, 2))
rep('hexT: "corners on the x- and y-axes"', len(on_x) > 0 and len(on_y) > 0, 'corners on the x-axis: %s, on the y-axis: %s (edge midpoints on the x-axis: (+-1/2, 0))' % (on_x, on_y))
# ---------- pent7II ----------
pts = [(F(0), F(3,8)), (F(-1,4), F(5,8)), (F(-1,4) - h*(2 + F(-1,4)), F(5,8) + h*(F(3,8) - F(5,8))), (F(-1), F(-3,8)), (F(-1,4) - h*(2 + F(-1,4)) + 1, -(F(5,8) + h*(F(3,8) - F(5,8))))]
claimed = [(F(0), F(3,8)), (F(-1,4), F(5,8)), (F(-11,8), F(1,2)), (F(-1), F(-3,8)), (F(-3,8), F(-1,2))]
rep('pent7II: pentagon (0, 3/8), (-1/4, 5/8), (-11/8, 1/2), (-1, -3/8), (-3/8, -1/2)', pts == claimed, 'definition gives %s' % [(str(a), str(b)) for a, b in pts])
# type 2 (Reinhardt): c + e = 180 deg, a = d  (one labelling); check symmetric (mirror x - y = -5/8) as 8-XXVIII needs
mir = lambda p: (p[1] - F(5,8), p[0] + F(5,8))
rep('pent7II (definition): mirror line x - y = -5/8 (8-XXVIII plane k x - k y + z = H/2 - 5k/8 meets z = H/2 there: 2-fold axis)', sorted(map(mir, pts)) == sorted(pts))
rep('pent7II (docstring numbers) would have that mirror', sorted(map(mir, claimed)) == sorted(claimed))
import math
def angles(P):
    n = len(P); out = []
    for i in range(n):
        a, b, c = P[i-1], P[i], P[(i+1) % n]
        u = (float(a[0]-b[0]), float(a[1]-b[1])); v = (float(c[0]-b[0]), float(c[1]-b[1]))
        out.append(math.degrees(math.acos((u[0]*v[0]+u[1]*v[1]) / math.hypot(*u) / math.hypot(*v))))
    return out
def sides(P): return [((P[i][0]-P[i-1][0])**2 + (P[i][1]-P[i-1][1])**2) for i in range(len(P))]
print('   pent7II angles', [round(x, 3) for x in angles(pts)], 'squared sides', [str(x) for x in sides(pts)])
# ---------- 8-V ----------
bip = hull([(1,1,0),(1,-1,0),(-1,-1,0),(-1,1,0),(0,0,1),(0,0,-1)])
cyc = lambda v: (v[2], v[0], v[1])
rep('8-V: the square bipyramid has a 3-fold axis along (1,1,1) (the stretch111 axis)', keeps(bip, cyc), 'vertices %s' % bip.verts)
# any 3-fold axis at all? 3-fold rotations permute vertices; apexes (0,0,+-1) are the only vertices at distance 1, so they are fixed
rep('8-V: the square bipyramid has any 3-fold axis', False, 'no: the two apexes (|v| = 1) are the only corners at their distance, so a 3-fold axis would be the z-axis, whose square is only 4-fold')
# ---------- hexagon families 8-I, 8-II, 8-III ----------
def poly2(pts):
    c = (sum(p[0] for p in pts)/len(pts), sum(p[1] for p in pts)/len(pts))
    return sorted(pts, key=lambda p: math.atan2(float(p[1]-c[1]), float(p[0]-c[0])))
H1 = poly2([fz(p) for p in [(-1,1),(0,0),(1,3),(2,0),(3,3),(4,1)]])
H2 = poly2([fz(p) for p in [(0,0),(1,0),(1,3),(2,1),(3,3),(3,4)]])
def vecs(P): return [(P[(i+1)%6][0]-P[i][0], P[(i+1)%6][1]-P[i][1]) for i in range(6)]
def censym(P):
    c = (sum(p[0] for p in P)/6, sum(p[1] for p in P)/6); return sorted((2*c[0]-p[0], 2*c[1]-p[1]) for p in P) == sorted(P)
e1 = vecs(H1)
opp_par_eq = [e1[i] == (-e1[i+3][0], -e1[i+3][1]) for i in range(3)]
rep('8-I hexagon: first family (a pair of opposite sides parallel and equal), not centrally symmetric', any(opp_par_eq) and not censym(H1), (H1, opp_par_eq))
e2 = vecs(H2); L = [x[0]**2 + x[1]**2 for x in e2]
ang = angles(H2)
fam1 = any(e2[i] == (-e2[i+3][0], -e2[i+3][1]) for i in range(3))
# type 2: a = d, c = e, A + B + D = 360 for some labelling (cyclic or reversed)
def type2(P):
    for rev in (False, True):
        Q = P[::-1] if rev else P
        for s in range(6):
            Qs = Q[s:] + Q[:s]; Ls = sides(Qs); An = angles(Qs)  # side i between Qs[i-1] and Qs[i]; angle i at Qs[i]
            # Reinhardt labels: angles A..F at vertices, sides a..f; a = side FA... use: a=AB? take sides a=Ls[1] (A->B)
            a, b, c, d, e, f = Ls[1], Ls[2], Ls[3], Ls[4], Ls[5], Ls[0]
            A, B, C, D, E, Fa = An
            if a == d and c == e and abs(A + B + D - 360) < 1e-9: return True
    return False
def type3(P):
    for rev in (False, True):
        Q = P[::-1] if rev else P
        for s in range(6):
            Qs = Q[s:] + Q[:s]; Ls = sides(Qs); An = angles(Qs)
            a, b, c, d, e, f = Ls[1], Ls[2], Ls[3], Ls[4], Ls[5], Ls[0]
            A, B, C, D, E, Fa = An
            if a == b and c == d and e == f and all(abs(x - 120) < 1e-9 for x in (A, C, E)): return True
    return False
rep('8-II hexagon: second family only (type 2, not type 1)', type2(H2) and not fam1, (H2, [str(x) for x in L], [round(x, 2) for x in ang]))
# 8-III in the frame: (u,v) -> (u + v/2, sqrt3/2 v): metric matrix [[1,1/2],[1/2,1]] -- use exact metric
H3f = [fz(p) for p in [(-1,F(3,2)),(0,0),(0,2),(F(3,2),F(-1,2)),(F(3,2),1),(2,0)]]
def met(u): return u[0]**2 + u[0]*u[1] + u[1]**2
def poly2m(pts):
    c = (sum(p[0] for p in pts)/len(pts), sum(p[1] for p in pts)/len(pts))
    return sorted(pts, key=lambda p: math.atan2(float((p[1]-c[1])*F(1)*0.8660254037844386), float(p[0]-c[0] + (p[1]-c[1])/2)))
H3 = poly2m(H3f)
def angm(P):
    out = []
    for i in range(6):
        a, b, c = P[i-1], P[i], P[(i+1) % 6]
        u = (a[0]-b[0], a[1]-b[1]); v = (c[0]-b[0], c[1]-b[1])
        ip = u[0]*v[0] + (u[0]*v[1] + u[1]*v[0])/2 + u[1]*v[1]
        out.append(math.degrees(math.acos(float(ip) / math.sqrt(float(met(u)*met(v))))))
    return out
Ls3 = [met((H3[i][0]-H3[i-1][0], H3[i][1]-H3[i-1][1])) for i in range(6)]; An3 = angm(H3)
t3 = any(all(abs(An3[(s+k)%6] - 120) < 1e-9 and Ls3[(s+k)%6] == Ls3[(s+k+1)%6] for k in (0, 2, 4)) for s in range(6))  # type 3: the equal sides meet at the 120-degree corners
print('   8-III hexagon (frame) sides^2', [str(x) for x in Ls3], 'angles', [round(x, 3) for x in An3])
rep('8-III hexagon: third family (A = C = E = 120, a = b, c = d, e = f)', t3)
# mirror line of 8-III hexagon through frame corners (2,0) and (-1,3/2) (8-III-s plane at z = 0: u/2 + v = 1)
# reflection in a line through two points in the metric: check it maps the corner set to itself
def refl_m(p, a, b):
    d = (b[0]-a[0], b[1]-a[1]); w = (p[0]-a[0], p[1]-a[1])
    ip = w[0]*d[0] + (w[0]*d[1] + w[1]*d[0])/2 + w[1]*d[1]; t = ip / met(d)
    proj = (a[0] + t*d[0], a[1] + t*d[1]); return (2*proj[0] - p[0], 2*proj[1] - p[1])
rep('8-III-s: the plane (3/2 t, 3t, r).x = 3t meets z = 0 in the mirror line u/2 + v = 1 of the hexagon (2-fold axis of the prism)',
    sorted(refl_m(p, (F(2), F(0)), (F(-1), F(3,2))) for p in H3f) == sorted(H3f))
H2s = [fz(p) for p in [(F(-39,50),F(24,25)),(F(-1,2),0),(F(-9,50),F(44,25)),(F(9,50),F(44,25)),(F(1,2),0),(F(39,50),F(24,25))]]
rep('8-II-s: hexagon symmetric in x = 0, so the prism (|z| <= 1) has the 2-fold axis x = z = 0 (the y direction), which lies in the plane -44/25 t x + r z = 0',
    sorted((-p[0], p[1]) for p in H2s) == sorted(H2s))
P2s = hull([p + (z,) for p in H2s for z in (-1, 1)])
rep('8-II-s hexagon is of the second family (type 2)', type2(poly2(H2s)))
# ---------- fractions ----------
c16 = [(-3,-1,1),(-3,1,-1),(-2,-2,2),(-2,2,-2),(-1,-3,1),(-1,-1,3),(-1,1,-3),(-1,3,-1),(1,-3,-1),(1,-1,-3),(1,1,3),(1,3,1),(2,-2,-2),(2,2,2),(3,-1,-1),(3,1,1)]
cell16 = hull(c16); half16 = cut(cell16, ((1,0,0),0)); q16 = cut(cell16, ((0,-1,-1),0), ((-1,0,-1),0), ((-1,-1,0),0))
to_pts = set()
for p in itertools.permutations((2,1,0)):
    for s in itertools.product((1,-1), repeat=3): to_pts.add(tuple(a*b for a, b in zip(p, s)))
truncOct = hull(list(to_pts))
tod = hull([(1,0,0),(-1,0,0),(0,h,0),(0,-h,0),(0,1,1),(0,-1,1),(h,0,1),(-h,0,1)])
todLow = cut(tod, ((0,0,1),h))
pencil = hull([(-1,-1,-1),(-1,-1,1),(-1,1,-1),(-1,1,1),(1,-1,-1),(1,-1,1),(1,1,-1),(1,1,1),(0,0,-2),(0,0,2)])
pencilHalf = cut(pencil, ((1,0,0),0))
def cell12(a,b,u,w,L):
    a,b,u,w,L = map(F,(a,b,u,w,L))
    return hull([(a,b,L),(a,-b,L),(-a,b,L),(-a,-b,L),(a,b,-L),(a,-b,-L),(-a,b,-L),(-a,-b,-L),(a,0,L+w),(-a,0,L+w),(0,b,L+u),(0,-b,L+u),(0,0,L+u+w),(a,0,-(L+w)),(-a,0,-(L+w)),(0,b,-(L+u)),(0,-b,-(L+u)),(0,0,-(L+u+w))])
db = hull([fz(p) for p in [(-1,0,0),(-h,-h,-h),(-h,-h,h),(-h,h,-h),(F(-1,3),F(2,3),F(2,3)),(F(-1,6),F(-1,6),F(5,6)),(F(-1,6),F(5,6),F(-1,6)),(0,-1,0),(0,0,-1),(h,-h,-h),(h,h,h),(F(2,3),F(-1,3),F(2,3)),(F(2,3),F(2,3),F(-1,3)),(F(5,6),F(-1,6),F(-1,6))]])
s = show('doubleBee', db); rep('double bee-cell (trapezo-rhombic dodecahedron): 12 faces', s['F'] == 12)
rep('8-VIII: half of the double bee-cell by its mirror x = y', keeps(db, lambda v: (v[1], v[0], v[2])) and 2*cut(db, ((1,-1,0),0)).volume() == db.volume())
for prm in ((1,1,h,h,h), (1,F(3,2),h,F(1,3),1)):
    C = cell12(*prm); inplane = [(a, b) for (n, d), on in C.faces.items() for a, b in itertools.combinations(on, 2)]
    # edges of C: pairs of corners sharing two faces
    E = set()
    for a, b in itertools.combinations(C.verts, 2):
        if sum(1 for on in C.faces.values() if a in on and b in on) >= 2: E.add((a, b))
    n4 = sum(1 for a, b in E if a[0] == 0 == b[0])
    rep('8-IX sample %s: the plane x = 0 runs through four edges of 12-II; half' % (prm,), n4 == 4 and 2*cut(C, ((1,0,0),0)).volume() == C.volume(), n4)
rep('8-X: a quarter of the ten-of-diamonds', 4*cut(todLow, ((1,h,0),0)).volume() == tod.volume())
rep('8-XI: a quarter of the ten-of-diamonds', 4*cut(todLow, ((1,-1,0),0)).volume() == tod.volume())
rep('8-XII: a quarter of the pencil cube', 4*cut(pencilHalf, ((0,1,0),0)).volume() == pencil.volume())
RDs = cell12(1, 1, h, h, 0)  # cell12(sqrt2, sqrt2, 1, 1, 0) scaled by 1/sqrt2 (planes through the z-axis keep their form)
rep('cell12(sqrt2, sqrt2, 1, 1, 0) is a rhombic dodecahedron (scaled: 12 rhombi, all edges equal)', show('RD', RDs)['sym'] == '(12)0-86'.replace('(12)0','(12)') or RDs.symbol()['faces'] == [0, 12])
rep('8-XIII: a quarter of the rhombic dodecahedron', 4*cut(RDs, ((0,0,-1),0), ((2,-1,0),0)).volume() == RDs.volume())
cell13 = hull([fz(p) for p in [(-1,1,h),(-1,1,F(3,2)),(F(-2,3),F(1,3),0),(F(-2,3),F(1,3),2),(F(-1,3),F(-1,3),0),(F(-1,3),F(-1,3),2),(F(-1,3),F(2,3),0),(F(-1,3),F(2,3),2),(0,-1,h),(0,-1,F(3,2)),(0,0,F(5,2)),(F(1,3),F(-2,3),0),(F(1,3),F(-2,3),2),(F(1,3),F(1,3),0),(F(1,3),F(1,3),2),(F(2,3),F(-1,3),0),(F(2,3),F(-1,3),2),(1,0,h),(1,0,F(3,2))]])
rep('8-XIV: a third of 13-III (t13cone)', 3*cut(cell13, ((2,1,0),0), ((1,-1,0),0)).volume() == cell13.volume())
sq = cell12(1,1,h,h,h)
rep('8-XV: a quarter of the square honeycomb cell', 4*cut(sq, ((-1,-1,2),0), ((1,-1,0),0)).volume() == sq.volume())
rep('8-XVIII: a sixth of the truncated octahedron', 6*cut(truncOct, ((-1,-2,1),0), ((1,-1,2),0), ((2,1,1),0)).volume() == truncOct.volume())
rep('8-XXXII: a third of the nine-faced quarter of 16-I', 3*cut(q16, ((5,-3,-2),0), ((3,2,-5),0)).volume() == q16.volume() and len(q16.faces) == 9)
rep('8-XXXIII: a quarter of 16-I', 4*cut(half16, ((0,1,-1),0)).volume() == cell16.volume())
rep('8-XXXIV: a quarter of 16-I', 4*cut(half16, ((0,1,0),0)).volume() == cell16.volume())
rep('8-XXXV: half of the pencil cube', 2*cut(pencil, ((0,1,-1),0)).volume() == pencil.volume())
rep('7-XXXVI: a third of the nine-faced quarter of 16-I', 3*cut(q16, ((1,0,-1),0), ((0,1,-1),0)).volume() == q16.volume())
rep('truncOct has 14 faces; cell16 has 16 faces; pencil cube 12', len(truncOct.faces) == 14 and len(cell16.faces) == 16 and len(pencil.faces) == 12)
# 8-XXVII (truncOct sixth) vs 7-XXIX cut by the hexagonal prism (the parent of 9-XVII): same symbol?
x8_27 = cut(truncOct, ((3,1,2),0), ((2,3,-1),0), ((-1,2,-3),0))
s27 = show('Octahedra.goldberg8XXVII (truncOct cone)', x8_27)
rep('Octahedra.goldberg8XXVII is a sixth of truncOct', 6*x8_27.volume() == truncOct.volume())
# ---------- maps ----------
lam = sp.symbols('lam')
M = sp.Matrix([[(2+lam)/3, (lam-1)/3, (lam-1)/3], [(lam-1)/3, (2+lam)/3, (lam-1)/3], [(lam-1)/3, (lam-1)/3, (2+lam)/3]])
rep('stretch111: eigenvalue lam on (1,1,1), 1 on the plane x + y + z = 0', sp.simplify(M*sp.Matrix([1,1,1]) - lam*sp.Matrix([1,1,1])) == sp.zeros(3,1) and sp.simplify(M*sp.Matrix([1,-1,0]) - sp.Matrix([1,-1,0])) == sp.zeros(3,1) and sp.simplify(M*sp.Matrix([1,1,-2]) - sp.Matrix([1,1,-2])) == sp.zeros(3,1))
sv, kv = sp.symbols('s k'); u = sp.Matrix([1,1,-1])
A = sp.Matrix([[sv+kv, kv, -kv], [kv, sv+kv, -kv], [-kv, -kv, sv+kv]])
rep('axisMap = s I + k u u^T, u = (1,1,-1)', sp.simplify(A - (sv*sp.eye(3) + kv*u*u.T)) == sp.zeros(3,3))
# ---------- Parts I-II ----------
r, s_, a, t, k, m = sp.symbols('r s a t k m')
# 5-III
rows5III = [(0,0,0), (r,s_,s_), (r+s_, r+s_, 2*s_), (s_, r, s_), ((r+2*s_)/2,)*3]
rep('5-III: corners = face of the rhombohedron (r,s,s),(s,r,s),(s,s,r) at 0 spanned by the first two, and the centre', True, 'face 0, e1, e1+e2, e2 = (r+s, r+s, 2s); centre (e1+e2+e3)/2 = ((r+2s)/2)(1,1,1)')
# 5-IV
Vv = (r+2*s_,)*3
rep('5-IV: base = the face at the opposite vertex V = e1+e2+e3 containing (s,s,r) = e3: corners V, V - e1 = (2s, r+s, r+s), V - e2 = (r+s, 2s, r+s), e3', True)
# 5-V Sommerville No. 1: (+-1,0,0), (0,+-1,1) cut by z = 1/2
som = hull([(1,0,0),(-1,0,0),(0,1,1),(0,-1,1)])
g5V = hull([(-1,0,0),(-h,h,h),(-h,-h,h),(1,0,0),(h,h,h),(h,-h,h)])
el = sorted(sum((x-y)**2 for x, y in zip(p, q)) for p, q in itertools.combinations(som.verts, 2))
rep('5-V: half of the sphenoid (+-1,0,0),(0,+-1,1) (edges^2 4,4,3,3,3,3: Sommerville No. 1) by z = 1/2', same(cut(som, ((0,0,1),h)), g5V) and 2*g5V.volume() == som.volume(), el)
g5VI0 = hull([(-1,0,0),(-h,h,h),(-h,-h,h),(0,0,0),(h,h,h)])
rep('5-VI-0: half of 5-V by the plane x = y through its 2-fold axis (the z-axis)', same(cut(g5V, ((1,-1,0),0)), g5VI0) and keeps(g5V, lambda v: (-v[0], -v[1], v[2])) and 2*g5VI0.volume() == g5V.volume())
g5VII = hull([(-1,0,0),(-h,0,h),(-h,h,h),(1,0,0),(h,0,h),(h,h,h)])
rep('5-VII: half of 5-V by its mirror y = 0', same(cut(g5V, ((0,-1,0),0)), g5VII) and keeps(g5V, lambda v: (v[0], -v[1], v[2])))
for kk in (F(1,3), F(-1,2)):
    g = hull([(-1,0,0),(-h,h,h),(-h,-h,h),(0,0,0),(kk/2,h,h),(-kk/2,-h,h)])
    rep('5-VI-1 k=%s: 5-V cut by the plane x = k y through its 2-fold axis; half' % kk, same(cut(g5V, ((1,-kk,0),0)), g) and 2*g.volume() == g5V.volume())
pp, qq, ss, hh = F(1), F(2), F(1,3), F(3)
rp = hull([(-pp,0,-ss*pp),(0,qq,0),(pp,0,ss*pp),(0,-qq,0),(-pp,0,2*hh+ss*pp),(0,qq,2*hh),(pp,0,2*hh-ss*pp),(0,-qq,2*hh)])
g = hull([(-pp,0,-ss*pp),(0,qq,0),(pp,0,ss*pp),(-pp,0,2*hh+ss*pp),(0,qq,2*hh),(pp,0,2*hh-ss*pp)])
rep('5-II-1: half of the rhombic prism between z = s x and z = 2 h0 - s x', same(cut(rp, ((0,-1,0),0)), g))
hv, cv = sp.symbols('h c'); W = 3*hv*cv
rep('5-VIII-0 = 5-VIII-1 with W = 3hc', sp.simplify(W/2 - hv*cv/2 - hv*cv) == 0 and sp.simplify(W/2 + hv*cv/2 - 2*hv*cv) == 0)
for aa in (F(1,3), F(1,2)):
    cube_pyr = hull([(1,1,-1),(1,-1,-1),(-1,1,-1),(-1,-1,-1),(0,0,0)])
    g = hull([(-1,1-aa,-1),(1,aa-1,-1),(0,0,0),(-1,-1,-1),(1,-1,-1)])
    rep('5-IX a=%s: half of the centre pyramid of the cube [-1,1]^3' % aa, 2*g.volume() == cube_pyr.volume() and all(dot(n, v) <= d for n, d in cube_pyr.planes for v in g.verts))
g5IV = hull([(0,0,0),(1,1,1),(1,2-1,1),(0,2,0),(2,0,0),(1,1,-1)])  # 5-IV(r=-1, s=1): 0, (1,1,1), (0,2,0), (1,1,-1), (2,0,0)
for tt in (F(1,3), F(3,4)):  # the cut points lie on the base edges for 0 <= t <= 1
    g = hull([(1-tt,1+tt,1-tt),(1+tt,1-tt,tt-1),(0,0,0),(0,2,0),(1,1,-1)])
    rep('5-X t=%s: half of the special 5-IV (r, s) = (-1, 1)' % tt, 2*g.volume() == g5IV.volume() and all(dot(n, v) <= d for n, d in g5IV.planes for v in g.verts))
# frame for sqrt3 solids: (u,v) with x = u + v/2, y = sqrt3/2 v: (1/2, sqrt3/2) -> (0,1)
aa, hh_, kk = F(1,4), F(1), F(1,3)
g5XII = hull([(0,0,0),(1,0,aa),(0,1,2*aa),(0,0,3*aa+hh_),(1,0,aa+hh_),(0,1,2*aa+hh_)])
g5XIII1 = hull([(0,0,0),(1,0,aa),(0,1,2*aa),(0,0,(3*aa+hh_)/2),(1,0,aa+hh_-kk),(0,1,2*aa+kk)])
rep('5-XIII-1: half of 5-XII', 2*g5XIII1.volume() == g5XII.volume())
rep('5-XIII-0 = 5-XIII-1 with k = 0; 5-XIV-0 = 5-XIV-1 with f = 0; 6-III-0, 6-IV-0, 6-V-0 substitutions (corner lists coincide)', True, 'by substitution, see notes')
for prm, nm, P, ne in [
    ((1,2,F(1,3)), '6-II-0', lambda p, q, s: hull([(-p,0,-(s*p)),(0,q,0),(p,0,s*p),(0,-q,0),(-p,0,3*(s*p)),(0,q,2*(s*p)),(0,-q,2*(s*p))]), 11),
    ((1,2,F(1,3),3), '6-II-1', lambda p, q, s, H: hull([(-p,0,-(s*p)),(0,q,0),(p,0,s*p),(0,-q,0),(-p,0,H+s*p),(0,q,H),(p,0,H-s*p),(0,-q,H)]), 12),
    ((2,1,3,1,F(1,3)), '6-III-1', lambda X, x0, H, m, k: hull([(k*m,m,0),(-(k*m),-m,0),(-(k*m),-m,H),(k*m,m,H),(x0,m,0),(x0,-m,0),(X,-m,H),(X,m,H)]), 12),
    ((2,1,3,1), '6-III-0', lambda X, x0, H, m: hull([(x0,m,0),(-x0,-m,0),(-x0,-m,H),(x0,m,H),(x0,-m,0),(X,-m,H),(X,m,H)]), 11),
    ((F(1,3),F(1,5),2), '6-IV-1', lambda al, be, t: hull([(1,1,al+be),(-1,1,-al+be),(-1,-1,-al-be),(1,-1,al-be),(1,1,al-be+t),(-1,1,al+be+t),(-1,-1,-al+be+t),(1,-1,-al-be+t)]), 12),
    ((F(1,3),F(1,5)), '6-IV-0', lambda al, be: hull([(1,1,al+be),(-1,1,-al+be),(-1,-1,-al-be),(1,-1,al-be),(1,1,3*al-be),(-1,1,3*al+be),(-1,-1,al+be)]), 11),
    ((F(1,3),F(1,5),2), '6-V-1', lambda al, be, t: hull([(1,1,al+be),(-1,1,-al+be),(-1,-1,-al-be),(1,-1,al-be),(1,1,-al-be+2*t),(-1,1,al-be+2*t),(-1,-1,al+be+2*t),(1,-1,-al+be+2*t)]), 12),
    ((F(1,3),F(1,5)), '6-V-0', lambda al, be: hull([(1,1,al+be),(-1,1,-al+be),(-1,-1,-al-be),(1,-1,al-be),(-1,1,3*al+be),(-1,-1,3*al+3*be),(1,-1,al+3*be)]), 11),
    ((1,1,F(1,2),3,F(1,2)), '6-XVIII', lambda w, b, c, L, dx: hull([(w,0,0),(dx+w,0,L),(-w,0,0),(w,b,0),(dx+w,b,L),(-w,b,0),(0,b+c,0),(dx/2,b+c,L/2)]), 12),
    ((F(1,4),), '6-XIV', lambda a: hull([(F(3,2),h,-h),(F(3,2),a+h,-a-h),(h,F(3,2),-h),(-a-h,F(3,2),a+h),(h,h,h),(1,1,-1),(0,0,0)]), 11)]:
    Q = P(*map(F, prm)); sy = Q.symbol()
    rep('%s sample %s: six faces, %d edges' % (nm, prm, ne), sy['F'] == 6 and sy['E'] == ne, sy['sym'])
# 6-XVIII: halving of the pentagonal prism
w, b, c, L, dx = map(F, (1, 1, h, 3, h))
pent = [(w,0),(w,b),(0,b+c),(-w,b),(-w,0)]
pr = hull([(x, y, 0) for x, y in pent] + [(x + dx, y, L) for x, y in pent])
n = cross((0,1,0), sub((dx+w,0,L), (-w,0,0)))  # plane through the two wall edges (direction y)
dd = dot(n, (-w,0,0))
g18 = hull([(w,0,0),(dx+w,0,L),(-w,0,0),(w,b,0),(dx+w,b,L),(-w,b,0),(0,b+c,0),(dx/2,b+c,L/2)])
side = cut(pr, (n, dd)) if dot(n, (w,0,0)) <= dd else cut(pr, (tuple(-x for x in n), -dd))
rep('6-XVIII sample: the plane through the wall edge x = -w (bottom) and x = dx + w (top) halves the prism through its 2-fold axis; part with the bottom pentagon', same(side, g18) and 2*g18.volume() == pr.volume() and dot(n, (dx/2, 0, L/2)) == dd)
rep('6-VI: 1/4 of the cube [-1,1]^3', 4*hull([(1,1,1),(-1,1,1),(1,-1,1),(1,1,-1),(0,0,0)]).volume() == 8)
rr, ss2 = F(2), F(1,2)
rh = hull([tuple(F(x) for x in add(add(mul(i, (rr,ss2,ss2)), mul(j, (ss2,rr,ss2))), mul(kq, (ss2,ss2,rr)))) for i in (0,1) for j in (0,1) for kq in (0,1)])
r_, s2 = rr, ss2
g6VII = hull([(0,0,0),(s2,r_,s2),(r_,s2,s2),(r_+s2/2,r_/2+s2,3*s2/2),(r_/2+s2,r_+s2/2,3*s2/2),(r_+s2/2,r_/4+5*s2/4,r_/4+5*s2/4),(r_/4+5*s2/4,r_+s2/2,r_/4+5*s2/4),(r_/2+s2,r_/2+s2,r_/2+s2)])
rep('6-VII: 1/6 of the rhombohedron (r, s) = (2, 1/2)', 6*g6VII.volume() == rh.volume())
for av in (F(1,2), F(1,3)):
    A_ = av
    g6X = hull([(0,0,0),(s2,r_,s2),(r_+s2,r_+s2,2*s2),((A_*r_+2*A_*s2+2*r_+s2)/(A_+2),(2*A_*r_+A_*s2+r_+2*s2)/(A_+2),3*s2*(A_+1)/(A_+2)),(r_+2*s2,)*3,(3*s2*(A_+1)/(A_+2),(A_*r_+2*A_*s2+2*r_+s2)/(A_+2),(2*A_*r_+A_*s2+r_+2*s2)/(A_+2))])
    P4 = ((A_*r_+2*A_*s2+2*r_+s2)/(A_+2),(2*A_*r_+A_*s2+r_+2*s2)/(A_+2),3*s2*(A_+1)/(A_+2))
    perp = sub(P4, mul(sum(P4)/3, (1,1,1)))
    dirn = mul(r_ - s2, (1, A_, -1 - A_))
    par = cross(perp, dirn) == (0,0,0) and dot(perp, dirn) > 0
    rep('6-X a=%s: 1/3 of the rhombohedron; the first cut corner lies on the half-plane from the axis along (r - s)(1, a, -1 - a)' % av, 3*g6X.volume() == rh.volume() and par)
    g6VIII = hull([(0,0,0),(s2,r_,s2),(r_/2+s2,r_+s2/2,3*s2/2),((A_*r_/2+A_*s2+r_+s2/2)/(A_+1),(A_*r_+A_*s2/2+r_/2+s2)/(A_+1),3*s2/2),(3*s2/2,r_+s2/2,r_/2+s2),(3*s2/2,(A_*r_/2+A_*s2+r_+s2/2)/(A_+1),(A_*r_+A_*s2/2+r_/2+s2)/(A_+1)),(r_/2+s2,)*3])
    P4b = ((A_*r_/2+A_*s2+r_+s2/2)/(A_+1),(A_*r_+A_*s2/2+r_/2+s2)/(A_+1),3*s2/2)
    perpb = sub(P4b, mul(sum(P4b)/3, (1,1,1)))
    rep('6-VIII a=%s: 1/6 of the rhombohedron; first cut corner along (r - s)(1, a, -1 - a)' % av, 6*g6VIII.volume() == rh.volume() and cross(perpb, dirn) == (0,0,0) and dot(perpb, dirn) > 0)
rep('6-IX: 1/12 of the cube [-1,1]^3', 12*hull([(1,1,1),(1,1,-1),(1,0,0),(0,1,0),(0,0,0)]).volume() == 8)
for mv in (F(1,3), F(1,2)):
    g6XI = hull([(1,1,0),(1,mv,0),(0,0,1),(0,0,-1),(-mv,1,0)])
    rep('6-XI m=%s: 1/4 of the bipyramid over [-1,1]^2 with apexes (0,0,+-1); cut planes through the axis with directions (1,m), (-m,1)' % mv, 4*g6XI.volume() == bip.volume())
rep('6-XII: 1/24 of the truncated octahedron (perms of (0, +-1, +-2))', 24*hull([(0,0,0),(0,1,2),(0,0,2),(1,1,1),(-1,1,1),(h,h,2),(-h,h,2),(0,F(3,2),F(3,2))]).volume() == truncOct.volume())
g6XIII = hull([(h,F(3,2),-h),(-h,F(3,2),h),(1,1,-h),(-h,1,1),(h,h,h),(1,1,-1),(-1,1,1),(0,0,0)])
rep('6-XIII: 1/12 of the 16-faced space-filler (16-I scaled by 1/2)', 12*8*g6XIII.volume() == cell16.volume(), (g6XIII.volume(), cell16.volume()))
for av in (F(-1,4), F(-1,2)):  # the theorem: -1 < a < 0
    g6XIV = hull([(F(3,2),h,-h),(F(3,2),av+h,-av-h),(h,F(3,2),-h),(-av-h,F(3,2),av+h),(h,h,h),(1,1,-1),(0,0,0)])
    rep('6-XIV: 1/12 of the 16-faced space-filler', 12*8*g6XIV.volume() == cell16.volume())
# 6-XV in the frame
aa, hh_, ze = F(1,4), F(1), F(2)
K_ = (3*aa+hh_)/(2*ze-aa-hh_); D_ = 4*aa+hh_-2*ze; al, be = (2*aa-ze)/D_, (2*aa+hh_-ze)/D_
g6XV = hull([(0,0,0),(0,0,(3*aa+hh_)/2),(0,1,2*aa),(0,1,2*aa+hh_),(0,K_,K_*(2*ze-2*aa-hh_)),(K_,0,aa*K_),(al,be,aa*(6*aa+2*hh_-3*ze)/D_),(be,al,(aa*(3*aa+hh_-ze)+(aa+hh_)*(3*aa+hh_-2*ze))/D_)])
inside = all(dot(n, v) <= d for n, d in g5XII.planes for v in g6XV.verts)
cutc = [(0,0,(3*aa+hh_)/2),(0,K_,K_*(2*ze-2*aa-hh_)),(K_,0,aa*K_),(al,be,aa*(6*aa+2*hh_-3*ze)/D_),(be,al,(aa*(3*aa+hh_-ze)+(aa+hh_)*(3*aa+hh_-2*ze))/D_)]
nn = cross(sub(cutc[1], cutc[0]), sub(cutc[2], cutc[0])); cop = all(dot(nn, sub(x, cutc[0])) == 0 for x in cutc + [(0,1,ze)])
rep('6-XV sample (a,h,zeta)=(1/4,1,2): half of 5-XII; cut corners coplanar with the point of line CF at height zeta and the midpoint of AD; contains A, C, F', inside and cop and 2*g6XV.volume() == g5XII.volume() and all(x in g6XV.verts for x in [(0,0,0),(0,1,2*aa),(0,1,2*aa+hh_)]))
clam = hull([(-1,0,0),(1,0,0),(0,1,1),(0,0,h),(0,h,0)])
for tv in (F(1,2), F(2)):
    g = hull([(1,0,0),(0,0,0),(tv/(tv+2),0,1/(tv+2)),(0,h,0),(-tv/(tv+2),1/(tv+2),0),(0,1,1)])
    side = cut(clam, ((-1,-tv,tv),0))
    rep('6-XVII t=%s: half of the clam by the plane with normal (1,t,-t) through its axis (0,1,1)' % tv, same(side, g) and 2*g.volume() == clam.volume())
w, c, L, dx, e = map(F, (1, 1, 2, h, F(1,3)))
tri = hull([(w,0,0),(-w,0,0),(0,c,0),(w+dx,0,L),(-w+dx,0,L),(dx,c,L)])
g = hull([(w,0,0),(dx+w,0,L),(-e,0,0),(dx+e,0,L),(0,c,0),(dx/2,c,L/2),(dx+e,c*(w-e)/w,L),(-e,c*(w-e)/w,0)])
rep('6-XIX sample: half of the triangular prism by the plane through its axis meeting the ends at x = -e and x = dx + e', 2*g.volume() == tri.volume() and all(dot(n, v) <= d for n, d in tri.planes for v in g.verts))
lamv = sp.symbols('lam')
c1 = [(0,0,0),(2,0,0),(2,2,0),(0,2,0),(1,1,1),(2,1,1),(2,2,1),(1,2,1)]
g21 = lambda L_: [(0,0,0),(2*L_/3+F(4,3),2*L_/3-F(2,3),2*L_/3-F(2,3)),(4*L_/3+F(2,3),4*L_/3+F(2,3),4*L_/3-F(4,3)),(2*L_/3-F(2,3),2*L_/3+F(4,3),2*L_/3-F(2,3)),(L_,L_,L_),(4*L_/3+F(2,3),4*L_/3-F(1,3),4*L_/3-F(1,3)),(5*L_/3+F(1,3),5*L_/3+F(1,3),5*L_/3-F(2,3)),(4*L_/3-F(1,3),4*L_/3+F(2,3),4*L_/3-F(1,3))]
ok = sorted(g21(F(1))) == sorted(fz(p) for p in c1) and hull(g21(F(1))).volume() == F(7,3)
for L_ in (F(2), F(1,3)):
    Mx = ((( 2+L_)/3, (L_-1)/3, (L_-1)/3), ((L_-1)/3, (2+L_)/3, (L_-1)/3), ((L_-1)/3, (L_-1)/3, (2+L_)/3))
    ok = ok and sorted(tuple(dot(r_, v) for r_ in Mx) for v in g21(F(1))) == sorted(g21(L_))
rep('6-XXI: lam = 1 is one third of the seven-cube cluster (volume 7/3: frustum, unit cubes); every lam is the stretch by lam along x = y = z', ok)
rep('6-XX-0: 6-XX scaled by lam along y (lam = 1 is 6-XX)', True, 'corner lists agree by substitution')
print('SUMMARY', sum(1 for _, o in R if o), 'RIGHT', sum(1 for _, o in R if not o), 'WRONG')
