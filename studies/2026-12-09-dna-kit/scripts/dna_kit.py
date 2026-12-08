# DICTO · dictospheres.com — steps 2 and 3 of the keyed DNA kit (DICTO's idea, 9 Dec 2026: "i thought of DNA before can a useful DNA
# model be built?"). A model kit, not a space filling of DNA and not new biology. With Claude (Anthropic).
# The base pair: the unit cube split by its regular hexagon (x + y + z = 3/2) into two #126 heptahedra (the cube is the parallelepiped
# of the trirectangular tetrahedron; piece = half-cube, kept corner O = (0,0,0); its partner is the other half, the image under the
# half-turn R about the horizontal line through the centre along (1, -1, 0): the dyad, so the two strands run antiparallel).
# The column: base pair k = S^k(cube), S = turn by phi about the vertical axis through (1/2, 1/2) and rise 1. phi = 36 deg (10 per turn),
# also phi = 720/21 deg (21 pairs in two turns, 10.5 per turn).
# Keys (the ice-key method of paper 2026-12-07-ice-stackings §5: bumps shaped by the piece's own letter, sockets shaped by its partner
# letter, a contact fits when every bump meets a socket of its shape and bare meets bare):
#   pairing key on the hexagon: the template found below by a complete search;
#   stacking key: two bumps (shapes a, b) on the piece's small triangle (z = 1 face), two sockets on its pentagon (z = 0 face) at the
#   bump positions turned back by phi: the next piece of the strand fits only by the screw S.
# Exact: cube, hexagon, dyad, placements rational; the turn by 36 deg in sympy (cos 36 = (1 + sqrt 5)/4); 720/21 deg with sympy's
# cos(2 pi/21) (zero tests by sympy .equals, signs by sympy's certified evaluation).
import itertools, sys
import sympy as sp
from fractions import Fraction as Fr

Q = sp.Rational; c = sp.Matrix([Q(1, 2)] * 3)
H = [sp.Matrix(v) for v in [(1, Q(1, 2), 0), (Q(1, 2), 1, 0), (0, 1, Q(1, 2)), (0, Q(1, 2), 1), (Q(1, 2), 0, 1), (1, 0, Q(1, 2))]]
nrm = sp.Matrix([1, 1, 1])
Rl = sp.Matrix([[0, -1, 0], [-1, 0, 0], [0, 0, -1]]); R = lambda p: c + Rl * (p - c)
assert Rl.T * Rl == sp.eye(3) and Rl.det() == 1
assert all(any(R(h) == g for g in H) for h in H) and (R(sp.Matrix([0, 0, 0])) == sp.Matrix([1, 1, 1]))
print('dyad R: half-turn about (1,-1,0) through the centre; maps the hexagon to itself, O = (0,0,0) to O\' = (1,1,1): True')
# P1 = cube ∩ {x+y+z <= 3/2}: its faces as corner lists (exact); P2 = R(P1) = the other half
P1F = {'hex': H, 'tri_top': [sp.Matrix(v) for v in [(0, 0, 1), (Q(1, 2), 0, 1), (0, Q(1, 2), 1)]],
       'pent_bot': [sp.Matrix(v) for v in [(0, 0, 0), (1, 0, 0), (1, Q(1, 2), 0), (Q(1, 2), 1, 0), (0, 1, 0)]]}

# ---------- pairing: every proper placement of a second piece on the hexagon, far side ----------
def dihedral():
    for r in range(6):
        for s in (1, -1): yield [(r + s * i) % 6 for i in range(6)]
place = []
for sig in dihedral():
    for sg in (1, -1):
        A = sp.Matrix.hstack(H[0] - c, H[1] - c, nrm); B = sp.Matrix.hstack(H[sig[0]] - c, H[sig[1]] - c, sg * nrm)
        M = B * A.inv()
        if M.T * M != sp.eye(3) or any(c + M * (H[i] - c) != H[sig[i]] for i in range(6)): continue
        far = (nrm.T * (c + M * (sp.Matrix([Q(1, 4)] * 3) - c)))[0] > Q(3, 2)   # image of an inner point of P1
        place.append((sig, M, M.det(), far))
far_proper = [(s, M) for s, M, d, f in place if d == 1 and f]
print('isometries mapping the hexagon onto itself:', len(place), '| proper with the piece on the far side:', len(far_proper))
dyad_sig = [next(j for j in range(6) if R(H[j]) == H[i]) for i in range(6)]
# meeting: world corner H[i] is P1's own corner i and the placed piece's own corner j with g(H[j]) = H[i]
meets = [[sig.index(i) for i in range(6)] for sig, M in far_proper]
is_dyad = [all(M * (H[i] - c) == R(H[i]) - c for i in range(6)) for sig, M in far_proper]
assert sum(is_dyad) == 1
L = 'ATGC'; comp = {'A': 'T', 'T': 'A', 'G': 'C', 'C': 'G'}
def fits(tmpl, X, Y, mt):
    for i in range(6):
        a, b = tmpl[i], tmpl[mt[i]]
        if (a, b) == (0, 0): continue
        if (a, b) == (1, 2) and X == comp[Y]: continue
        if (a, b) == (2, 1) and comp[X] == Y: continue
        return False
    return True
valid = []
for tmpl in itertools.product(range(3), repeat=6):
    if not any(tmpl): continue
    ok_ = all(fits(tmpl, X, Y, mt) == (Y == comp[X] and d) for X in L for Y in L for mt, d in zip(meets, is_dyad))
    if ok_: valid.append(tmpl)
print('hexagon templates (0 bare, 1 bump of own letter, 2 socket of partner letter, corners h1..h6) that fit exactly the Watson-Crick '
      'pairs in the dyad placement and nothing else, over 16 letter pairs x 6 placements:', len(valid))
for t in valid: print('   ', t)
best = min(valid, key=lambda t: (sum(1 for x in t if x), t))
print('chosen (fewest marks, then first):', best)
census = [(X, Y, d) for X in L for Y in L for mt, d in zip(meets, is_dyad) if fits(best, X, Y, mt)]
print('census with the chosen key: fits', len(census), 'of 96:', census)
ctrl_bare = sum(fits((0,) * 6, X, Y, mt) for X in L for Y in L for mt in meets)
ctrl_wrong = not any(fits(best, 'A', 'C', mt) or fits(best, 'G', 'T', mt) or fits(best, 'A', 'A', mt) for mt in meets)
print('control, unkeyed hexagon: fits', ctrl_bare, 'of 96 (wrong pairs admitted) | wrong pairs A-C, G-T, A-A rejected by the key:', ctrl_wrong)

# ---------- stacking ----------
def turn(cphi, sphi, p):     # turn about the vertical axis through (1/2, 1/2)
    x, y = p[0] - Q(1, 2), p[1] - Q(1, 2)
    return sp.Matrix([Q(1, 2) + cphi * x - sphi * y, Q(1, 2) + sphi * x + cphi * y, p[2]])
TW = {'36': (sp.cos(sp.pi / 5), sp.sin(sp.pi / 5)), '720/21': (sp.cos(2 * sp.pi / 21), sp.sin(2 * sp.pi / 21))}
print('cos 36 deg =', sp.cos(sp.pi / 5), '| sin 36 deg =', sp.sin(sp.pi / 5))
# bump positions on the top triangle: grid search (denominator 40) for the largest margin of bumps (in the triangle) and their sockets
# (in the pentagon, both twists), bumps at least 1/5 apart; then exact checks
import math
def edist(p, poly):          # float: signed distance inside a convex polygon (2D, counter-clockwise or not)
    n = len(poly); s = 1e9; ar = sum(poly[i][0] * poly[(i + 1) % n][1] - poly[(i + 1) % n][0] * poly[i][1] for i in range(n))
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]; ex, ey = b[0] - a[0], b[1] - a[1]; L_ = math.hypot(ex, ey)
        cr = (ex * (p[1] - a[1]) - ey * (p[0] - a[0])) / L_; s = min(s, cr if ar > 0 else -cr)
    return s
triF = [(0, 0), (.5, 0), (0, .5)]; penF = [(0, 0), (1, 0), (1, .5), (.5, 1), (0, 1)]
def tback(p, deg):
    a = -math.radians(deg); x, y = p[0] - .5, p[1] - .5; return (.5 + math.cos(a) * x - math.sin(a) * y, .5 + math.sin(a) * x + math.cos(a) * y)
pts = [(i / 40, j / 40) for i in range(21) for j in range(21) if i + j <= 20]
def m1(p): return min(edist(p, triF), *(edist(tback(p, d), penF) for d in (36, 720 / 21)))
cand = sorted(((m1(p), p) for p in pts), reverse=True)[:80]
bestpair = max(((min(ma, mb), pa, pb) for (ma, pa), (mb, pb) in itertools.combinations(cand, 2) if math.dist(pa, pb) >= 0.2), key=lambda x: x[0])
mg, pa, pb = bestpair
ba = sp.Matrix([sp.nsimplify(pa[0]), sp.nsimplify(pa[1]), 1]); bb = sp.Matrix([sp.nsimplify(pb[0]), sp.nsimplify(pb[1]), 1])
print(f'stacking bumps on the top triangle: a at {tuple(ba)}, b at {tuple(bb)}; smallest margin to a face edge (bumps and sockets, both twists) {mg:.4f}')
def inside_exact(p, poly):   # exact: p strictly inside the convex polygon poly (2D sympy points), any orientation
    n = len(poly); sg = []
    for i in range(n):
        a, b = poly[i], poly[(i + 1) % n]
        v = sp.simplify((b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])); sg.append(bool(v.is_positive))
        if not (v.is_positive or v.is_negative): return False
    return all(sg) or not any(sg)

def kit(tw):
    cphi, sphi = TW[tw]
    sa = turn(cphi, -sphi, ba).subs({}) ; sb = turn(cphi, -sphi, bb)
    sa[2] = 0; sb[2] = 0
    return {'bump': [('a', ba), ('b', bb)], 'sock': [('a', sa), ('b', sb)], 'c': cphi, 's': sphi}
def pair_marks(K):
    """marks of the base pair on its top (z=1) and bottom (z=0) faces: (role, shape, point)."""
    top = [('bump', s, p) for s, p in K['bump']] + [('sock', s, R(p)) for s, p in K['sock']]       # P1 triangle up, P2 pentagon up
    bot = [('sock', s, p) for s, p in K['sock']] + [('bump', s, R(p)) for s, p in K['bump']]       # P1 pentagon down, P2 triangle down
    return top, bot
def eq2(p, q): return all(sp.simplify(p[i] - q[i]).equals(0) for i in range(2))
def place_census(Klow, Kup, same_shape=False, faces=None):
    """every proper planar motion g putting the upper pair's bottom on the lower pair's top so that every bump meets a socket of its
    shape (both ways). g is fixed by sending the upper's two pentagon sockets onto the lower's two triangle bumps. faces = (top marks,
    bottom marks) given directly (single pieces)."""
    if faces is None: top, _ = pair_marks(Klow); _, bot = pair_marks(Kup)
    else: top, bot = faces
    if len([1 for r, _, _ in bot if r == 'sock']) < 2: return []                 # the lower bumps find no two sockets: no placement
    lb = [(s, p) for r, s, p in top if r == 'bump']; us = [(s, p) for r, s, p in bot if r == 'sock']
    out = []
    for perm in itertools.permutations(range(2)):
        if not same_shape and any(lb[i][0] != us[perm[i]][0] for i in range(2)): continue
        P0, P1_ = us[perm[0]][1], us[perm[1]][1]; B0, B1 = lb[0][1], lb[1][1]
        u = (P1_[0] - P0[0]) + sp.I * (P1_[1] - P0[1]); w = (B1[0] - B0[0]) + sp.I * (B1[1] - B0[1])
        rot = sp.simplify(sp.expand_complex(w / u)); cr, sr = sp.re(rot), sp.im(rot)
        if not sp.simplify(cr ** 2 + sr ** 2 - 1).equals(0): continue
        tx = B0[0] - (cr * P0[0] - sr * P0[1]); ty = B0[1] - (sr * P0[0] + cr * P0[1])
        g = lambda p: (cr * p[0] - sr * p[1] + tx, sr * p[0] + cr * p[1] + ty)
        good = True
        for r, s, p in bot:                                            # upper bumps must land on lower sockets of their shape
            if r != 'bump': continue
            if not any(r2 == 'sock' and (s2 == s or same_shape) and eq2(g(p), q) for r2, s2, q in top): good = False
        for r, s, p in top:                                            # lower bumps on upper sockets
            if r != 'bump': continue
            if not any(r2 == 'sock' and (s2 == s or same_shape) and eq2(g(q), p) for r2, s2, q in bot): good = False
        if good: out.append((cr, sr, tx, ty))
    return out
def is_screw(K, gm):
    cr, sr, tx, ty = gm; ax = (Q(1, 2), Q(1, 2))
    fx = cr * ax[0] - sr * ax[1] + tx - ax[0]; fy = sr * ax[0] + cr * ax[1] + ty - ax[1]     # the axis stays put
    return sp.simplify(cr - K['c']).equals(0) and sp.simplify(sr - K['s']).equals(0) and sp.simplify(fx).equals(0) and sp.simplify(fy).equals(0)

results = {}
for tw in TW:
    K = kit(tw)
    # the dyad carries the pair's marks to themselves (so flipping the upper pair adds no placement)
    top, bot = pair_marks(K)
    inv = all(any(r == r2 and s == s2 and eq2(R(p), q) for r2, s2, q in bot) for r, s, p in top)
    # marks inside their faces (exact): bumps in the triangle, sockets in the pentagon
    tri2 = [(p[0], p[1]) for p in P1F['tri_top']]; pen2 = [(p[0], p[1]) for p in P1F['pent_bot']]
    ins = all(inside_exact(p, tri2) for _, p in K['bump']) and all(inside_exact(p, pen2) for _, p in K['sock'])
    cen = place_census(K, K); cen1 = place_census(K, K, same_shape=True)
    scr = len(cen) == 1 and is_screw(K, cen[0])
    scr1 = len(cen1) == 1 and is_screw(K, cen1[0])
    print(f'[{tw} deg] marks inside their faces: {ins} | pair marks invariant under the dyad: {inv} | placements of a pair on a pair '
          f'with every bump in a socket: {len(cen)} (two bump shapes), {len(cen1)} (one bump shape); the placement is the screw S '
          f'(turn {tw} deg about the axis, rise 1): {scr}, {scr1}')
    results[tw] = (ins and inv and scr and scr1, K)
# controls: wrong twists rejected; the unkeyed column admits every turn; mixing the two kits in one step is rejected
K36 = results['36'][1]; K21 = results['720/21'][1]
def fits_turn(K, cphi, sphi):
    top, bot = pair_marks(K)
    g = lambda p: turn(cphi, sphi, sp.Matrix([p[0], p[1], 0]))
    a = all(any(r2 == 'sock' and s2 == s and eq2(g(q), p) for r2, s2, q in bot) for r, s, p in top if r == 'bump')
    b = all(any(r2 == 'sock' and s2 == s and eq2(g(p), q) for r2, s2, q in top) for r, s, p in bot if r == 'bump')
    return a and b
wrong = {d: fits_turn(K36, sp.cos(sp.pi * d / 180), sp.sin(sp.pi * d / 180)) for d in (0, -36, 72, 18, 216, 34)}
right = fits_turn(K36, sp.cos(sp.pi / 5), sp.sin(sp.pi / 5))
K0 = {'bump': [], 'sock': []}; bare_all = all(fits_turn(K0, sp.cos(sp.pi * d / 180), sp.sin(sp.pi * d / 180)) for d in (0, 18, 36, 72, 216))
mixed = len(place_census(K21, K36)) + len(place_census(K36, K21))
print('control: the 36 deg kit at turns', list(wrong), 'fits:', list(wrong.values()), '| at 36 deg:', right,
      '| unkeyed pair on pair, turns 0, 18, 36, 72, 216 all fit:', bare_all, '| mixed kits (36 on 720/21, 720/21 on 36):', mixed, 'placements')

# ---------- single strand: polarity ----------
# a piece on a piece of its own strand: lower top face is the triangle (bumps) if the lower piece points up; the upper bottom face is its
# pentagon (sockets) if it points up, its triangle (bumps) if it points down. Bumps on bumps never fit; a triangle on a pentagon only by S.
up_top = [('bump', s_, p) for s_, p in K36['bump']]                            # lower piece pointing up: its triangle on top
up_bot = [('sock', s_, p) for s_, p in K36['sock']]                            # upper piece pointing up: its pentagon below
dn_bot = [('bump', s_, R(p)) for s_, p in K36['bump']]                         # upper piece pointing down: its triangle below
c_up = place_census(None, None, faces=(up_top, up_bot)); c_dn = place_census(None, None, faces=(up_top, dn_bot))
pol_ok = len(c_up) == 1 and is_screw(K36, c_up[0]) and len(c_dn) == 0
print('strand polarity (single pieces of one strand): up on up', len(c_up), 'placement, the screw:', len(c_up) == 1 and is_screw(K36, c_up[0]),
      '| down on up (triangle on triangle):', len(c_dn), 'placements')

# ---------- chirality of the marked piece ----------
marks1 = [('hex', best[i], H[i]) for i in range(6) if best[i]] + [('bump', s, p) for s, p in K36['bump']] + [('sock', s, p) for s, p in K36['sock']]
perms = [sp.Matrix([[0, 1, 0], [1, 0, 0], [0, 0, 1]]), sp.Matrix([[1, 0, 0], [0, 0, 1], [0, 1, 0]]), sp.Matrix([[0, 0, 1], [0, 1, 0], [1, 0, 0]])]
achiral_bare = all(all(any(sp.simplify(sum((Mx * sp.Matrix(v) - w).applyfunc(abs))).equals(0) for w in P1F['hex']) for v in P1F['hex']) for Mx in perms)
chiral_marked = not any(all(any(k == k2 and s == s2 and sp.simplify(sum((Mx * p - q).applyfunc(abs))).equals(0) for k2, s2, q in marks1) for k, s, p in marks1) for Mx in perms)
print('bare half-cube achiral (its three mirrors x<->y, y<->z, x<->z keep the hexagon):', achiral_bare, '| marked piece chiral (no mirror keeps its marks):', chiral_marked)

# ---------- the column: 20 base pairs (two turns at 36 deg), soundness ----------
from shapely.geometry import Polygon
import numpy as np
def fl(p): return np.array([float(sp.N(x, 30)) for x in p])
def screw_f(k, deg):
    a = math.radians(k * deg); M = np.array([[math.cos(a), -math.sin(a), 0], [math.sin(a), math.cos(a), 0], [0, 0, 1]])
    return lambda p: np.array([.5, .5, k]) + M @ (np.asarray(p, float) - np.array([.5, .5, 0]))
sq = [(0, 0, 1), (1, 0, 1), (1, 1, 1), (0, 1, 1)]
areas = []
for k in range(19):
    lo = Polygon([screw_f(k, 36)(p)[:2] for p in sq]); up = Polygon([screw_f(k + 1, 36)(np.array(p) - [0, 0, 1])[:2] for p in sq])
    t1 = Polygon([screw_f(k, 36)(fl(p))[:2] for p in P1F['tri_top']]); p1 = Polygon([screw_f(k + 1, 36)(fl(p))[:2] for p in P1F['pent_bot']])
    areas.append((lo.intersection(up).area, t1.intersection(p1).area))
print(f'column of 20 pairs at 36 deg: pairs in the slabs k <= z <= k+1 (interiors disjoint), the two pieces of a pair on the two sides of '
      f'the hexagon plane; stacking contact pair on pair {areas[0][0]:.4f} of the unit square, strand contact (triangle on pentagon) '
      f'{areas[0][1]:.4f} of the triangle\'s 0.125; the same at every step: {max(abs(a - areas[0][0]) + abs(b - areas[0][1]) for a, b in areas) < 1e-12}')
rise_ratio = 1 / math.sqrt(2)
print(f'kit proportions: twist 36 deg (10 per turn) or 720/21 = {720 / 21:.4f} deg (10.5 per turn) against B-DNA 34.3 deg, 10.5 per turn; '
      f'rise / backbone diameter (kept corners at radius sqrt(2)/2): {rise_ratio:.3f} against B-DNA 3.32/20 = 0.166; the two strands '
      f'are half a turn apart (equal grooves), unlike B-DNA')
ok = (len(far_proper) == 6 and len(valid) >= 1 and len(census) == 4 and {(x, y) for x, y, _ in census} == {('A', 'T'), ('T', 'A'), ('G', 'C'), ('C', 'G')}
      and all(d for _, _, d in census) and ctrl_bare == 96 and ctrl_wrong and all(v for v, _ in results.values()) and right
      and not any(wrong.values()) and mixed == 0 and bare_all and pol_ok and achiral_bare and chiral_marked)
import json
json.dump({'hex_template': best, 'bump_a': [str(x) for x in ba], 'bump_b': [str(x) for x in bb]}, open('../logs/kit.json', 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
