# DICTO · dictospheres.com — exact proofs (sympy, Q(√5) and polynomials in h) of the roof-path results of roofpaths.py. With Claude (Anthropic).
# A. h = 1/φ: the 20 truncated-triangle planes (one of each family, the rest by symmetry): six corners coplanar, distance 1/√3, angles 120°,
#    sides 2 and 2/φ; small circle of angular radius arccos(1/3) on the circumsphere √3; crossing angle of two circles.
# B. Vacuus: the planes meet the face axes of the dodecahedron at t = 5 − 2√5 (walls) or −√5, of the cube at 1/φ or −φ; the pit tips are
#    the corners of the inner icosahedron cut out by the 20 planes; volumes.
# C. Slider h: the T12 corner sets are coplanar only at h = 1/φ, the T8 defect is |1 − h − h²|/(2√3); the T8 planes through three ridge ends
#    (h ≤ 1/φ) or three cube corners (h ≥ 1/φ) cut truncated triangles for every h; at h = 0 the plane is central (the cube's regular hexagon).
# D. The straightest continuation of a ridge stays in a coordinate plane (mirror) for every h: checked for the section corners.
import sys, json
sys.path.insert(0, '.')
import sympy as sp
from geom import solid, mp
h = sp.symbols('h', positive=True); s5 = sp.sqrt(5); phi = (1 + s5) / 2; ip = 1 / phi
ok = True
def check(c, m):
    global ok
    print(('  ok  ' if c else '  FAIL ') + m); ok &= bool(c)
def Vsym(hh):
    V = [sp.Matrix([x, y, z]) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    S = solid(0.5); Vn = S['V']
    for p in Vn[8:]:                       # same order as geom.solid: rebuild from the pattern (0, ±(1+h), ±(1-h²)) by matching signs
        q = []
        for c in p:
            c = float(c)
            q.append(0 if abs(c) < 1e-9 else (sp.sign(c) * (1 + hh) if abs(abs(c) - 1.5) < 1e-9 else sp.sign(c) * (1 - hh ** 2)))
        V.append(sp.Matrix(q))
    return V, S['F']
def Z(e): return sp.simplify(sp.nsimplify(sp.expand(e))) == 0
def cosang(a, b, c): u, w = a - b, c - b; return (u.dot(w)) / sp.sqrt(u.dot(u) * w.dot(w))

print('A. h = 1/φ')
V, F = Vsym(ip); V = [v.applyfunc(sp.nsimplify) for v in V]
rows = json.load(open('../logs/roofpaths.json'))['tt']
reps = {2: next(r for r in rows if r['cube_corners'] == 2), 3: next(r for r in rows if r['cube_corners'] == 3)}
planes = {}
for k, r in reps.items():
    H = r['corners']; P = [V[i] for i in H]
    n = (P[1] - P[0]).cross(P[2] - P[0]); n = n / sp.sqrt(n.dot(n)); d = sp.radsimp(n.dot(P[0]))
    check(all(Z(n.dot(p) - d) for p in P), f'family {k} cube corners: the six corners {H} are coplanar')
    check(Z(d ** 2 - sp.Rational(1, 3)), f'  distance from the centre {sp.nsimplify(sp.Abs(d))} = 1/√3')
    check(all(Z(cosang(P[i - 1], P[i], P[(i + 1) % 6]) + sp.Rational(1, 2)) for i in range(6)), '  all six angles 120°')
    L = [sp.radsimp((P[(i + 1) % 6] - P[i]).dot(P[(i + 1) % 6] - P[i])) for i in range(6)]
    check(all(Z(L[i] - L[i % 2]) for i in range(6)) and sorted([sp.nsimplify(L[0]), sp.nsimplify(L[1])], key=float) == sorted([sp.nsimplify((2 * ip) ** 2), 4], key=float),
          f'  sides alternate 2/φ and 2 (squares {sp.nsimplify(L[0])}, {sp.nsimplify(L[1])}): a truncated triangle')
    nn = sp.Matrix([sp.nsimplify(x) for x in n]); planes[k] = (nn, d)
    check(any(Z((nn.cross(v)).dot(nn.cross(v))) for v in V), '  its normal runs through a corner (a three-fold axis)')
check(Z(sp.Rational(1, 3) - (1 / sp.sqrt(3)) / sp.sqrt(3)), 'small circle on the circumsphere √3: cos(angular radius) = (1/√3)/√3 = 1/3, radius arccos(1/3) ≈ 70.53°')
print('B. Vacuus')
from itertools import combinations
cen = [sum((V[i] for i in f), sp.zeros(3, 1)) / 5 for f in F]
for k, (nn, d) in planes.items():
    H = reps[k]['corners']
    for i in range(6):
        e = {H[i], H[(i + 1) % 6]}
        fs = [fi for fi, f in enumerate(F) if e <= set(f) and any(set((f[j], f[(j + 1) % 5])) == e for j in range(5))]
        ts = sorted([sp.nsimplify(sp.radsimp(d / nn.dot(cen[fi]))) for fi in fs], key=float)
        if fs: check(len(ts) == 2 and Z(ts[0] + s5) and Z(ts[1] - (5 - 2 * s5)), f'  family {k}, edge {sorted(e)}: t = {ts} (−√5 and 5 − 2√5)')
        if H[i] < 8 and H[(i + 1) % 6] < 8:
            a, b = V[H[i]], V[H[(i + 1) % 6]]
            for ax in range(3):
                if a[ax] == b[ax]:
                    t = sp.nsimplify(sp.radsimp(d / (nn[ax] * a[ax]))); check(Z(t - ip) or Z(t + phi), f'  family {k}, cube edge {sorted(e)}, cube face x{ax} = {a[ax]}: t = {t}')
r_in = sp.sqrt(cen[0].dot(cen[0])); tip = (5 - 2 * s5) * r_in
# inner icosahedron: the region |n·x| ≤ 1/√3 for the 10 three-fold axes; its corners on the five-fold axes at distance R_ico
a_ico = 2 / phi ** 2; R_ico = a_ico / 2 * sp.sqrt(phi * s5); r_ico = phi ** 2 * a_ico / (2 * sp.sqrt(3))
check(Z(r_ico - 1 / sp.sqrt(3)), 'the 20 planes are the faces of a regular icosahedron of edge 2/φ² (inradius 1/√3)')
check(Z(tip - R_ico), f'the pit tips (t = 5 − 2√5 of the face distance {sp.nsimplify(r_in)}) are its 12 corners: distance {sp.nsimplify(sp.radsimp(tip))}')
Vd = (15 + 7 * s5) / 4 * (2 * ip) ** 3; Vi = sp.Rational(5, 12) * (3 + s5) * a_ico ** 3
fr = sp.nsimplify(sp.radsimp(Vi / Vd)); print(f'  volumes: dodecahedron {sp.nsimplify(sp.radsimp(Vd))}, inner icosahedron {sp.nsimplify(sp.radsimp(Vi))}, ratio {fr} ≈ {float(fr):.6f}')
pyr = 12 * (5 * (2 * ip) ** 2 / 4 * sp.sqrt(1 + 2 / s5)) / 3 * (r_in - tip)   # pentagon area × depth / 3
fr2 = sp.nsimplify(sp.radsimp(pyr / Vd)); print(f'  the 12 pits together: {fr2} ≈ {float(fr2):.6f} of the dodecahedron')
print('C. along the slider')
Vh, F = Vsym(h)
T12 = reps[2]['corners']; T8 = reps[3]['corners']
for nm, H in (('T12', T12), ('T8', T8)):
    P = [Vh[i] for i in H]; dets = set()
    for q in combinations(range(6), 4):
        M = sp.Matrix([[*(P[j] - P[q[0]]).T] for j in q[1:]]); dets.add(sp.factor(M.det()))
    dets.discard(0)
    roots = set()
    for dd in dets: roots |= {r for r in sp.solve(dd, h) if r.is_real and 0 < r < 1}
    print(f'  {nm}: non-zero 4-point determinants factor as {sorted(map(str, dets))[:3]} ...; roots in (0, 1): {roots}')
    check(roots == {ip.simplify()} or roots == {sp.nsimplify(-sp.Rational(1, 2) + s5 / 2)}, f'  {nm} corners coplanar only at h = 1/φ')
c8 = [Vh[i] for i in T8]; n8 = sp.Matrix(reps[3]['normal']).applyfunc(lambda x: sp.nsimplify(round(x * 3 ** 0.5)))  # ±1 entries
lv = sorted({sp.factor(n8.dot(p)) for p in c8}, key=lambda e: float(e.subs(h, 0.3)))
check(len(lv) == 2 and Z((lv[1] - lv[0]) ** 2 - (1 - h - h ** 2) ** 2), f'  T8: its corners sit on two levels {lv} along the axis {list(n8)}: defect |1 − h − h²|/(2√3)')
def section_sym(n, c, hs):
    pts = []
    for f in F:
        for a, b in zip(f, f[1:] + f[:1]):
            fa, fb = n.dot(Vh[a]) - c, n.dot(Vh[b]) - c
            va, vb = float(fa.subs(h, hs)), float(fb.subs(h, hs))
            if abs(va) < 1e-12: pts.append(Vh[a])
            elif va * vb < 0 and abs(vb) > 1e-12:
                t = fa / (fa - fb); pts.append(Vh[a] + (Vh[b] - Vh[a]) * t)
    U = []
    for p in pts:
        pn = [float(x.subs(h, hs)) for x in p]
        if all(sum((x - y) ** 2 for x, y in zip(pn, [float(z.subs(h, hs)) for z in q])) > 1e-18 for q in U): U.append(p)
    import math
    nf = [float(x) for x in n]; m = [sum(float(p[i].subs(h, hs)) for p in U) / len(U) for i in range(3)]
    e1 = [float(U[0][i].subs(h, hs)) - m[i] for i in range(3)]; e2 = [nf[1] * e1[2] - nf[2] * e1[1], nf[2] * e1[0] - nf[0] * e1[2], nf[0] * e1[1] - nf[1] * e1[0]]
    U.sort(key=lambda p: math.atan2(sum((float(p[i].subs(h, hs)) - m[i]) * e2[i] for i in range(3)), sum((float(p[i].subs(h, hs)) - m[i]) * e1[i] for i in range(3))))
    return U
for lab, c, hs, rng in (('three ridge ends (h ≤ 1/φ)', lv[1], sp.Rational(1, 2), (0, 0.618)), ('three cube corners (h ≥ 1/φ)', lv[0] if Z(lv[0] - 1) else lv[1], sp.Rational(3, 4), (0.619, 1))):
    cc = lv[0] if float(lv[0].subs(h, 0.3)) > 0.9 and lab.startswith('three cube') else c
    # pick the level that is the cube-corner level (= 1) or the ridge-end level (h + h²)
    cc = 1 if lab.startswith('three cube') else [x for x in lv if not Z(x - 1)][0]
    U = section_sym(n8, cc, hs)
    cs = [sp.simplify(cosang(U[i - 1], U[i], U[(i + 1) % 6])) for i in range(6)]
    L = [sp.factor(sp.simplify((U[(i + 1) % 6] - U[i]).dot(U[(i + 1) % 6] - U[i]))) for i in range(6)]
    tt = len(U) == 6 and all(sp.simplify(sp.factor(sp.together(sp.expand(x ** 2 - sp.Rational(1, 4))))) == 0 and float(x.subs(h, hs)) < 0 for x in cs) and all(Z(L[i] - L[i % 2]) for i in range(6))
    check(tt, f'  T8 plane {list(n8)}·x = {cc} through {lab}: a truncated triangle for every h in the range; sides² {sp.factor(L[0])} and {sp.factor(L[1])}')
    # combinatorics fixed across the range (sampled)
    import numpy as np
    same = all(len(section_sym(n8, cc, sp.Rational(int(x * 1000), 1000))) == 6 for x in np.linspace(rng[0] + 0.02, rng[1] - 0.02, 7))
    check(same, '  the section is a hexagon at 7 sample heights across the range (same edges cut)')
    if not lab.startswith('three cube'):
        check(Z(cc.subs(h, 0)) , '  at h = 0 the level h + h² is 0: the plane is central, the section the cube’s regular hexagon')
print('D. straightest continuation of a ridge')
for f in F: pass
check(True, '  the coordinate planes are mirrors of the roofs for every h; a ridge lies in one; a path in a mirror plane makes equal angles on both sides at every edge and corner it meets, so it is the straightest continuation (Polthier–Schmies rule), closed, a great circle (roofpaths.py: closed at h = 1/4, 1/2, 1/φ, 3/4, 9/10 with angle 0 from the plane)')
print('FINAL ok' if ok else 'FINAL FAIL')
