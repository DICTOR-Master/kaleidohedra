# DICTO's diagonal quarters of the regular hexagonal prism (29 Dec 2026): the divisions carried by a group.
# Purpose: list every division of the prism into four convex pieces that are the images of one piece under an order-4
# subgroup of the prism's symmetry group (order 24), with Goldberg's formula of the piece, and decide whether any has
# 8-XXX's row 3113-(12), 18 edges. Exact (Q(sqrt3)); controls that must pass and that must fail.
# Also family Z (found by the two-stage census of hexquarter_planes.py): the cut across the middle, then each half-height
# prism cut by a plane through its own centre.
# The list of shapes comes from the README argument (each inner face of the piece lies in a plane through the fixed set of
# a group element): prisms, right-angle wedges W1, W2, and central cones over the faces of a disphenoid (group D2).
# The formula does not depend on the height (stretching along the axis keeps the group and the incidences), so the cells
# are worked at half-height H = 1 and repeated at two other heights as a check.
import sys
from hexquarter_lib import *

TARGET = '3113-(12)'
out = []
def P(*a):
    s = ' '.join(str(x) for x in a); print(s); out.append(s)

I3 = ((ONE, ZERO, ZERO), (ZERO, ONE, ZERO), (ZERO, ZERO, ONE))
def diag(a, b, c): return ((ONE * a, ZERO, ZERO), (ZERO, ONE * b, ZERO), (ZERO, ZERO, ONE * c))
C2z, C2x, C2y = diag(-1, -1, 1), diag(1, -1, -1), diag(-1, 1, -1)
Sx, Sy, Sh, Inv = diag(-1, 1, 1), diag(1, -1, 1), diag(1, 1, -1), diag(-1, -1, -1)
GROUPS = {'C2z,sh,i': [I3, C2z, Sh, Inv], 'C2z,sx,sy': [I3, C2z, Sx, Sy], 'C2x,sx,i': [I3, C2x, Sx, Inv],
          'C2y,sy,i': [I3, C2y, Sy, Inv], 'D2': [I3, C2z, C2x, C2y]}

def vol_prism(H): return 3 * R3 * H          # hexagon area 3 sqrt3/2 times height 2H

def piece(H, normals):
    return Poly(prism_hs(H) + [cut(n) for n in normals])

def tiles(H, normals, G):
    """Exact test: volume = a quarter, and the four images have pairwise no common interior."""
    R = piece(H, normals)
    if not R.ok: return False, R
    if not (R.volume() == vol_prism(H) / 4): return False, R
    imgs = [[cut(apply(M, n)) for n in normals] for M in G]
    for i in range(4):
        for j in range(i + 1, 4):
            X = Poly(prism_hs(H) + imgs[i] + imgs[j])
            if X.ok: return False, R
    return True, R

hits = []; table = {}
def record(family, cell, H, normals, G, param):
    ok, R = tiles(H, normals, GROUPS[G])
    assert ok, ('not a quartering', family, cell, param)
    s = R.summary()
    table.setdefault((family, cell), {}).setdefault(s, []).append(param)
    if R.code() == TARGET and len(R.F) == 8: hits.append((family, cell, param))
    return R

Z = ZERO
# ---------- controls ----------
P('CONTROLS')
# pass 1: the formula routine can print the target: the 26 Dec build of 8-XXX (column along x, z9 = -3/4, L = 3, m = 1)
L = q3(3); m = q3(1); half = ONE / 2
hs = [((ONE, Z, Z), L), ((-ONE, Z, Z), Z), ((Z, -ONE, Z), Z), ((Z, ONE, Z), S),
      ((Z, half, S), S), ((Z, half, -S), S), ((-m, Z, ONE), -m * L / 4), ((m, Z, ONE), 3 * m * L / 4)]
B = Poly(hs)
P('  pass: 8-XXX as built 26 Dec:', B.summary(), ' volume = quarter of the prism of length L:', B.volume() == (3 * R3 / 2) * L / 4)
assert B.code() == TARGET and B.E == 18 and len(B.V) == 12
# pass 2: the mirror quarter x >= 0, y >= 0
ok, R = tiles(ONE, [(ONE, Z, Z), (Z, ONE, Z)], GROUPS['C2z,sx,sy']); P('  pass: mirror quarter x>=0, y>=0:', ok, R.summary()); assert ok
# fail 1: a central cone that is not over a disphenoid face (third ray lengthened along z only changes the cone)
a, b = q3(Fr(1, 4)), q3(Fr(1, 3))
def cone(r1, r2, r3):
    ns = [cross(r1, r2), cross(r2, r3), cross(r3, r1)]
    rs = [r3, r1, r2]
    return [n if sgn(dot(n, r)) > 0 else tuple(-c for c in n) for n, r in zip(ns, rs)]
bad = cone((a, b, ONE), (-a, -b, ONE), (-a, b, -2 * ONE))
ok, R = tiles(ONE, bad, GROUPS['D2']); P('  fail: cone with the third ray moved off the disphenoid:', ok, '(must be False)'); assert not ok
# fail 2: wedge of two planes through the x axis and the y axis (no third plane): overlaps its images
ok, R = tiles(ONE, [(Z, -ONE, ONE), (-ONE, Z, ONE)], GROUPS['D2']); P('  fail: two diagonal planes z>=y, z>=x under D2:', ok, '(must be False)'); assert not ok
# fail 3: right-angle wedge with the mirror replaced by a plane that is no mirror
ok, R = tiles(ONE, [(ONE, q3(Fr(1, 5)), Z), (Z, -ONE, ONE)], GROUPS['C2x,sx,i']); P('  fail: wedge on a non-mirror plane:', ok, '(must be False)'); assert not ok

HEIGHTS = [ONE, q3(Fr(1, 4)), q3(Fr(3, 2))]
# ---------- prisms ----------
for H in HEIGHTS:
    for nm, n in [('line through corners', (Z, ONE, Z)), ('line through edge midpoints', (ONE, Z, Z)),
                  ('line in general position', (ONE, q3(3), Z)), ('line in general position', (ONE, ONE, Z)),
                  ('line in general position', (q3(3), ONE, Z)), ('line in general position', (ONE, q3(-2), Z)),
                  ('line through corners', (S, -half, Z)), ('line through edge midpoints', (half, S, Z))]:
        record('P1 half-height prism over half the hexagon', nm, H, [(Z, Z, ONE), n], 'C2z,sh,i', (float(H), [float(c) for c in n]))
    record('P2 full-height prism over a quarter hexagon', 'x>=0, y>=0', H, [(ONE, Z, Z), (Z, ONE, Z)], 'C2z,sx,sy', float(H))
# ---------- right-angle wedges ----------
def cellsamples(crit):
    """points at, between and beyond the positive critical values (two per open interval)."""
    crit = sorted(set(crit), key=cmp_to_key(lambda u, v: sgn(u - v)))
    pts = [crit[0] / 2, crit[0] / 3]
    for i, c in enumerate(crit):
        pts.append(c)
        if i + 1 < len(crit):
            d = crit[i + 1] - c; pts += [c + d / 3, c + 2 * d / 3]
    pts += [crit[-1] + ONE / 2, crit[-1] + 3]
    return crit, pts
def cellname(v, crit, names):
    return ' '.join('%s%s' % (nm, '<=>'[sgn(v - c) + 1]) for c, nm in zip(crit, names))
for H in HEIGHTS:
    crit, pts = cellsamples([2 / R3])
    for t in pts:     # W1 = {x >= 0, z >= t H y}: mirror x = 0 (through edge midpoints) and a plane through the x axis (through corners)
        record('W1 mirror x=0 + plane through the corner axis, z >= t*H*y', cellname(t, crit, ['t vs 2/sqrt3: ']), H,
               [(ONE, Z, Z), (Z, -t * H, ONE)], 'C2x,sx,i', (float(H), float(t)))
    crit, pts = cellsamples([ONE, 2 * ONE])
    for t in pts:     # W2 = {y >= 0, z >= t H x}
        record('W2 mirror y=0 + plane through the edge-midpoint axis, z >= t*H*x', cellname(t, crit, ['t vs 1: ', 't vs 2: ']), H,
               [(Z, ONE, Z), (-t * H, Z, ONE)], 'C2y,sy,i', (float(H), float(t)))
# ---------- disphenoid cones (D2) ----------
# rays (a, b, H), (-a, -b, H), (-a, b, -H), a, b > 0. Critical lines in the (a, b) plane (README): b = sqrt3 a, b = sqrt3/2,
# a = 1, a = 1/2, b = sqrt3 (1 - a).
A_SAMPLES = [Fr(1, 8), Fr(1, 4), Fr(3, 8), Fr(1, 2), Fr(5, 8), Fr(3, 4), Fr(7, 8), Fr(1), Fr(5, 4), Fr(2), Fr(5)]
nD = 0
for H in HEIGHTS:
    for af in A_SAMPLES:
        a = q3(af)
        crit = [R3 * a, S] + ([R3 * (1 - a)] if af < 1 else [])
        crit, pts = cellsamples(crit)
        for b in pts:
            sv = (sgn(a - ONE / 2), sgn(a - 1), sgn(b - R3 * a), sgn(b - S), sgn(b - R3 * (1 - a)))
            cell = 'a%s1/2 a%s1 b%ssqrt3*a b%ssqrt3/2 b%ssqrt3(1-a)' % tuple('<=>'[x + 1] for x in sv)
            record('D central cone over a disphenoid face, corners (+-a, +-b, +-H)', cell, H,
                   cone((a, b, H), (-a, -b, H), (-a, b, -H)), 'D2', (float(H), str(af), float(b)))
            nD += 1
# ---------- Z: the cut across the middle, then each half-height prism cut by a plane through its own centre ----------
# (not carried by one group of the prism: the two pieces of a half are exchanged by the point reflection in the centre
# c = (0, 0, H/2) of that half.) Plane: p x + q y + (z - H/2)/(H/2) >= 0. Critical lines in the (p, q) plane: the plane
# passes through a corner of the half-height prism: p c_k + q s_k = 1, (c_k, s_k) the six hexagon corners.
def cellsamples2(crit):
    crit = sorted(set(crit), key=cmp_to_key(lambda u, v: sgn(u - v)))
    pts = [crit[0] - ONE / 2, crit[0] - 3]
    for i, c in enumerate(crit):
        pts.append(c)
        if i + 1 < len(crit):
            d = crit[i + 1] - c; pts += [c + d / 3, c + 2 * d / 3]
    pts += [crit[-1] + ONE / 2, crit[-1] + 3]
    return pts
HEXV = [(ONE, Z), (half, S), (-half, S), (-ONE, Z), (-half, -S), (half, -S)]
nZ = 0
for H in HEIGHTS:
    for pf in [Fr(-3), Fr(-5, 2), Fr(-2), Fr(-3, 2), Fr(-5, 4), Fr(-1), Fr(-1, 2), Fr(-1, 4), Fr(0), Fr(1, 4), Fr(1, 2), Fr(1), Fr(5, 4), Fr(3, 2), Fr(2), Fr(5, 2), Fr(3)]:
        p = q3(pf)
        crit = [(1 - p / 2) / S, (1 + p / 2) / S, -(1 + p / 2) / S, (p / 2 - 1) / S]
        for q in cellsamples2(crit):
            sv = tuple(sgn(p * c + q * s_ - 1) for c, s_ in HEXV)
            R = Poly(prism_hs(H) + [((Z, Z, -ONE), Z), ((-p, -q, -2 / H), -ONE)])
            R2 = Poly(prism_hs(H) + [((Z, Z, -ONE), Z), ((p, q, 2 / H), ONE)])
            assert R.ok and R2.ok and R.volume() == vol_prism(H) / 4 and R2.volume() == vol_prism(H) / 4
            cR = tuple((-x[0], -x[1], H - x[2]) for x in R.V)          # point reflection in c carries R onto the other half
            assert vkeyset(cR) == vkeyset(R2.V)
            table.setdefault(('Z mid-height cut, then each half by a plane through its own centre', 'corner signs ' + ''.join('-0+'[x + 1] for x in sv)), {}).setdefault(R.summary(), []).append((float(H), str(pf), float(q)))
            if R.code() == TARGET and len(R.F) == 8: hits.append(('Z', sv, (pf, float(q))))
            nZ += 1
P('')
P('TABLE (every sample is an exact quartering: volume = 1/4 and the four images share no interior)')
fam_codes = {}
bad_cells = 0
for (fam, cell), d in sorted(table.items()):
    codes = sorted(d)
    if len(codes) != 1: bad_cells += 1
    n = sum(len(v) for v in d.values())
    P('  %s | %s | %s | %d samples%s' % (fam, cell, ' ; '.join(codes), n, '' if len(codes) == 1 else '  <-- NOT CONSTANT'))
    for c in codes: fam_codes.setdefault(c, set()).add(fam.split()[0])
P('')
P('FORMULAS MET (formula: families):')
for c in sorted(fam_codes): P('  %s : %s' % (c, ', '.join(sorted(fam_codes[c]))))
P('cells:', len(table), ' cells with more than one formula:', bad_cells, ' disphenoid samples:', nD, ' Z samples:', nZ)
P('8-faced pieces with 3113-(12):', len(hits), hits[:5])
assert bad_cells == 0
P('FINAL ok' if True else '')
open(sys.argv[1], 'w').write('\n'.join(out) + '\n') if len(sys.argv) > 1 else None
