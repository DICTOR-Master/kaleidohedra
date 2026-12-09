# DICTO · dictospheres.com — Task 1: the Frustruus (cube, dodecahedron) is Euclid's six roofs; and the roof slider's symmetry.
# DICTO's definition (term settled 7 Dec 2026): Cellular-Frustruus (P, Q) = the bounded space between nested solids of incommensurable
# orders; its parts cut by the mirror planes both solids keep = Frustruus-Rooms (#132 §3); "sector" = the smallest symmetry piece;
# commensurate meetings are NOT a Frustruus. Exact in Q(√5). With Claude (Anthropic).
import itertools, json, os, sys
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from qs import *
import sympy as sp

ok = True; out = {}
def chk(name, cond):
    global ok; ok &= bool(cond); print(('ok   ' if cond else 'FAIL ') + name)

G = group_Ih()
Th = [M for M in G if in_cube0(M)]
chk('Ih has 120 elements; those keeping Euclid\'s cube: 24 (pyritohedral Th)', len(G) == 120 and len(Th) == 24)
# Oh = the 48 signed permutation matrices
Oh = []
for perm in itertools.permutations(range(3)):
    for s in itertools.product((1, -1), repeat=3):
        Oh.append(tuple(tuple(QS(s[i]) if j == perm[i] else ZERO for j in range(3)) for i in range(3)))
Gk = {mat_key(M) for M in G}; Ohk = {mat_key(M) for M in Oh}
chk('Oh ∩ Ih = Th (24): a proper subgroup of both, index 2 in Oh, 5 in Ih: incommensurable orders', len(Gk & Ohk) == 24)

# ---- the Frustruus as exact cells: the dodecahedron cut by the cube's 6 face planes (and, for the rooms, the 3 shared mirrors)
D, DF = dodeca_cell()
cubeP = [(('C', k, s), tuple(QS(s) if i == k else ZERO for i in range(3)), ONE) for k in range(3) for s in (1, -1)]
mirP = [(('M', k), tuple(ONE if i == k else ZERO for i in range(3)), ZERO) for k in range(3)]
cells = arrangement([D], cubeP + mirP)
def inside_cube(c): return all(side < 0 for pid, side in c.hs if pid[0] == 'C')
fr = [c for c in cells if not inside_cube(c)]; inner = [c for c in cells if inside_cube(c)]
vF = sum((c.volume() for c in fr), ZERO); vC = sum((c.volume() for c in inner), ZERO)
print('Frustruus volume', vF, '; cube', vC)
chk('cube volume 8; Frustruus (cube, dodecahedron) = (10 + 2√5) − 8 = 2 + 2√5', vC == 8 and vF == 2 + 2 * R5)
parts = components(fr, lambda pid: True); rooms = components(fr, lambda pid: pid[0] != 'M')
nP, nR = len(set(parts)), len(set(rooms))
pv = {}; rv = {}
for c, p, r in zip(fr, parts, rooms): pv[p] = pv.get(p, ZERO) + c.volume(); rv[r] = rv.get(r, ZERO) + c.volume()
print('parts', nP, 'volumes', set(map(str, pv.values())), '| rooms', nR, 'volumes', set(map(str, rv.values())))
chk('6 parts (the six roofs), each (1 + √5)/3', nP == 6 and set(pv.values()) == {(1 + R5) / 3})
chk('24 Frustruus-Rooms (each roof cut by the 2 shared mirror planes through its axis), each (1 + √5)/12 = one sector of Th',
    nR == 24 and set(rv.values()) == {(1 + R5) / 12})
# a roof as Euclid built it: base square 2 × 2, ridge 2/φ along one axis, height 1/φ: wedge volume b·h·(2a + c)/6
chk('wedge formula 2·(1/φ)·(4 + 2/φ)/6 = (1 + √5)/3', 2 * IPHI * (4 + 2 * IPHI) / 6 == (1 + R5) / 3)
# sectors: the Th-images of one room tile the Frustruus (each element moves the room's interior point to a different room)
c0 = next(c for c, r in zip(fr, rooms) if r == rooms[0]); p0 = c0.centroid_pt()
def room_of(p):
    for c, r in zip(fr, rooms):
        if all(((dot(n, p) - d).sign() * side) > 0 for (pid, side) in c.hs for (q, n, d) in PL if q == pid): return r
PL = cubeP + mirP + [(('D', k), n, d) for k, (n, d, _) in enumerate(DF)]
imgs = {room_of(mat_apply(M, p0)) for M in Th}
chk('the 24 elements of Th send one room onto all 24: rooms = sectors', len(imgs) == 24 and None not in imgs)
out['cube_dodeca'] = {'volume': str(vF), 'parts': nP, 'part_volume': str((1 + R5) / 3), 'rooms': nR, 'room_volume': str((1 + R5) / 12),
                      'sectors': 24, 'common_group': 'Th (24)'}

# ---- the roof slider h (euclid-roofs.js): corners (±1, ±1, ±1) and cyclic permutations of (0, ±(1 + h), ±(1 − h²))
h = sp.symbols('h', positive=True)
roofsym = lambda hv: [tuple(w[-c:] + w[:-c]) for s1, s2 in itertools.product((1, -1), repeat=2) for c in range(3) for w in [[0, s1 * (1 + hv), s2 * (1 - hv ** 2)]]]
# (i) an element of Oh outside Th is a signed permutation with an odd permutation of the axes; it maps (0, a, b) to (0, ±b, ±a)-type
#     points, so the roof points stay a set only if a = b: 1 + h = 1 − h²
sol_oh = sp.solve(sp.Eq(1 + h, 1 - h ** 2), h)
chk('odd axis swaps keep the roofs only at 1 + h = 1 − h²: no h in (0, 1] except h = 1 handled apart (b = 0)', sol_oh == [])
# (ii) a symmetry of order 5 forces regular pentagons (the 12 faces would form one orbit with a 5-fold stabiliser): ridge = slant
ridge2 = (2 * (1 - h ** 2)) ** 2; slant2 = h ** 2 + h ** 4 + 1          # slant: (1, 1, 1) to (1 + h, 1 − h², 0)
sol_ih = [s for s in sp.solve(sp.Eq(ridge2, slant2), h) if 0 < float(s) < 1]
chk('ridge = slant only at h⁴ − 3h² + 1 = 0, h = 1/φ', len(sol_ih) == 1 and sp.simplify(sol_ih[0] - (sp.sqrt(5) - 1) / 2) == 0)
# (iii) count the symmetries among Oh (48) and Ih (120 of the regular one, the only Ih containing Th) at sample h, exactly
def count(hv, mats, as_qs):
    P = [tuple(sp.nsimplify(x) for x in v) for v in itertools.product((1, -1), repeat=3)] + [tuple(sp.nsimplify(x) for x in r) for r in roofsym(hv)]
    S = {tuple(sp.simplify(x) for x in p) for p in P}
    n = 0
    for M in mats:
        Mm = sp.Matrix([[as_qs(x) for x in r] for r in M])
        if all(tuple(sp.simplify(x) for x in (Mm * sp.Matrix(p))) in S for p in P): n += 1
    return n
toS = lambda x: sp.Rational(x.a.numerator, x.a.denominator) + sp.Rational(x.b.numerator, x.b.denominator) * sp.sqrt(5)
rows = []
for hv in [sp.Integer(0), sp.Rational(1, 4), sp.Rational(1, 2), (sp.sqrt(5) - 1) / 2, sp.Rational(3, 4), sp.Rational(9, 10), sp.Integer(1)]:
    no = count(hv, Oh, toS); ni = count(hv, G, toS); rows.append((str(hv), no, ni))
    print(f'  h = {str(hv):14s}  symmetries in Oh: {no:2d}   in Ih: {ni:3d}')
expect = {'0': (48, 24), '1/4': (24, 24), '1/2': (24, 24), '-1/2 + sqrt(5)/2': (24, 120), '3/4': (24, 24), '9/10': (24, 24), '1': (48, 24)}
chk('Oh at h = 0 (cube) and h = 1 (rhombic dodecahedron); Ih only at h = 1/φ; Th (24) at every other h sampled',
    all(expect[r[0]] == (r[1], r[2]) for r in rows))
# Frustruus (cube, roofed cube) along the slider: 6 wedges b·h·(2a + c)/6 with a = b = 2, c = 2(1 − h²): 4h(3 − h²)
vol = sp.factor(6 * 2 * h * (4 + 2 * (1 - h ** 2)) / 6)
chk('roofs along the slider: 4h(3 − h²); 2 + 2√5 at 1/φ, 8 at h = 1 (rhombic dodecahedron 16 minus cube 8)',
    sp.simplify(vol.subs(h, (sp.sqrt(5) - 1) / 2) - (2 + 2 * sp.sqrt(5))) == 0 and vol.subs(h, 1) == 8)
out['slider'] = {'rows': rows, 'volume': str(vol)}

# ---- control: a commensurate pair, the cube inside the rhombic dodecahedron (h = 1): both keep Oh, so by the definition NOT a Frustruus,
#      although the same six roofs (now pyramids, 8 in all) lie between them
RD = [tuple(QS(x) for x in v) for v in itertools.product((1, -1), repeat=3)] + [tuple(QS(2 * s) if i == k else ZERO for i in range(3)) for k in range(3) for s in (1, -1)]
RDk = {key(v) for v in RD}
nOhRD = sum(all(key(mat_apply(M, v)) in RDk for v in RD) for M in Oh)
chk('control: the rhombic dodecahedron keeps all 48 of Oh = the cube\'s group: commensurate, not a Frustruus', nOhRD == 48)
# control: the test separates the two cases by group indices alone
chk('control: index of the shared group (cube, RD) = (1, 1); (cube, dodecahedron) = (2, 5)', (48 // nOhRD, 48 // nOhRD) == (1, 1) and (48 // 24, 120 // 24) == (2, 5))
json.dump(out, open(os.path.join(HERE, '..', 'logs', 'roofs.json'), 'w'), indent=1)
print('FINAL ok' if ok else 'FINAL FAIL')
