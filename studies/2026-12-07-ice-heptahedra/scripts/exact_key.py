# The swap key defined on the REAL geometry of the exact cells, and checked on real contacts (DICTO 8 Dec 2026, referee item 5).
# With Claude (Anthropic). Exact (Fractions; exact_ice.py, exact_census.py).
# Rule, in each cell's own frame. Every hexagon of a cell that is not horizontal (not the face across its vertical bond) is the face across
# a sideways bond. Measured along the stacking axis (the normal of the cell's vertical-bond face), its six corners come in three pairs of
# (checked below): two corners level with the hexagon's centre (opposite each other), two on the side AWAY from the cell's
# vertical bond, two on the side TOWARD it. BUMPS go on the two corners away from the vertical bond, shaped by the cell's own letter;
# SOCKETS on the two corners toward it, shaped by its neighbour letter; the two level corners stay bare. No key on any other face.
# (A first try split the hexagon 3 + 3 by the level plane: impossible, that plane passes through two corners. No rule choosing three
# corners can work at all on the cubic cell: its mirror through the bond swaps the two level corners, so a mirror-invariant rule cannot
# pick one, and (the bond's midpoint being a centre of inversion, checked below) a handed rule puts the chosen level corner on the same side for both cells of a bond; the mirror is checked below.)
# Checks: (1) every slanted hexagon has exactly this 2 + 2 + 2 pattern (level pair opposite, the other pairs adjacent);
# (2) for EVERY sideways bond (upper atom of layer i, lower atom of layer i+1) in a random stacking the two cells' shared hexagon has the
# same six corners (the real corner-to-corner contact), every bump meets a socket of the same letter and the level corners meet each
# other; (3) for every pair of cell types and every pair of their slanted hexagons, over all 12 matchings of two hexagons, the key fits
# iff the types are (x, y) and (y, x): the 3 legal pairs fit, the 7 others never. Negative control: a rule that puts bumps on the
# UPPER pair for every cell (not tied to the cell's vertical bond) must fail on real contacts.
import random
from fractions import Fraction as Fr
from exact_ice import exact_cell, hl, dot, sub, add
random.seed(2026); word = ['A', 'B']
while len(word) < 32: word.append(random.choice([x for x in 'ABC' if x != word[-1]]))
word = ''.join(word); print('stacking:', word, '| layer letters:', ''.join(hl(word, j) for j in range(1, len(word) - 1)))
cache = {}
def meet(r1, l1, r2, l2):
    return (r1 == r2 == 'bare') or ({r1, r2} == {'bump', 'sock'} and l1 == l2)
def rep_cell(i, k):
    if (i, k) not in cache: cache[(i, k)] = exact_cell(word, i, k)
    return cache[(i, k)]
def ctype(i, k): return hl(word, i) + hl(word, i + 1 if k else i - 1)
def marks(i, k, C, q, upper_rule=False):
    """cyclic list of (corner, role, letter) on face q of the cell of atom (i, k); role bump / sock / bare."""
    f = C['faces'][q]; pts = [C['corners'][a] for a in f]
    zc = sum(p[2] for p in pts) / len(pts); t = ctype(i, k); out = []
    for p in pts:
        if p[2] == zc: out.append((p, 'bare', None)); continue
        above = p[2] > zc
        bump = above if (k == 1 or upper_rule) else not above      # upper atom: vertical bond below it -> away = above
        out.append((p, 'bump' if bump else 'sock', t[0] if bump else t[1]))
    return out, zc
def slanted_hexagons(C):
    return [q for q, f in C['faces'].items() if len(f) == 6 and (C['nbr'][q][0], C['nbr'][q][1]) != (0, 0)]
split_ok = True; bond_face = True
for (i, k) in [(i, k) for i in range(6, 26) for k in (0, 1)]:
    C = rep_cell(i, k)
    for q, f in C['faces'].items():
        if len(f) == 6: bond_face &= dot(C['nbr'][q], C['nbr'][q]) == Fr(3, 8)
    for q in slanted_hexagons(C):
        m, _ = marks(i, k, C, q); roles = [r for _, r, _ in m]
        b = [s for s in range(6) if roles[s] == 'bare']; u = [s for s in range(6) if roles[s] == 'bump']; w = [s for s in range(6) if roles[s] == 'sock']
        adj = lambda L: len(L) == 2 and (L[1] - L[0]) % 6 in (1, 5)
        split_ok &= len(b) == 2 and (b[1] - b[0]) % 6 == 3 and adj(u) and adj(w)
print('every hexagon face is a bond face:', bond_face, '| every slanted hexagon: level pair opposite, away pair and toward pair adjacent:', split_ok)
inv_cc = None; real_ok = True; ctrl_fails = False; nbonds = 0; centre_mid = True; seen = set()
for i in range(6, 25):
    U = rep_cell(i, 1); XU = U['X']
    for q in slanted_hexagons(U):
        v = U['nbr'][q]; XL = add(XU, v); assert v[2] > 0                       # upper atom's sideways bonds go up to layer i+1
        L = rep_cell(i + 1, 0); shift = sub(XL, L['X'])
        qL = next(r for r, w in enumerate(L['nbr']) if w == sub(XU, XL))
        mU, zc = marks(i, 1, U, q); mL, _ = marks(i + 1, 0, L, qL)
        absU = {add(XU, p): (r, l) for p, r, l in mU}; absL = {add(add(L['X'], shift), p): (r, l) for p, r, l in mL}
        nbonds += 1; same = set(absU) == set(absL); real_ok &= same
        mid = tuple((XU[t] + XL[t]) / 2 for t in range(3)); centre_mid &= (zc + XU[2] == mid[2])
        for p in absU:
            (r1, l1), (r2, l2) = absU[p], absL.get(p, ('?', '?')); real_ok &= meet(r1, l1, r2, l2)
        cU = marks(i, 1, U, q, True)[0]; cL = marks(i + 1, 0, L, qL, True)[0]
        aU = {add(XU, p): r for p, r, _ in cU}; aL = {add(add(L['X'], shift), p): r for p, r, _ in cL}
        ctrl_fails |= any(aU[p] == aL[p] != 'bare' for p in aU)
        seen.add((ctype(i, 1), ctype(i + 1, 0)))
        if ctype(i, 1) == ctype(i + 1, 0) == 'cc':                         # inversion through the bond midpoint maps U's cell onto L's
            inv = {tuple(2 * mid[t] - add(XU, p)[t] for t in range(3)) for p in U['corners']}
            inv_cc = (inv_cc is not False) and inv == {add(add(L['X'], shift), p) for p in L['corners']}
print(f'sideways bonds checked: {nbonds}; shared hexagon identical from both sides; every bump meets a socket of its letter, level corners meet level corners: {real_ok}')
print('hexagon centre at the height of the bond midpoint in every case:', centre_mid, '| contact types seen:', sorted(seen))
print('a cubic-cubic bond: the inversion through its midpoint maps one cell onto the other:', inv_cc)
print('negative control (bumps on the upper half for every cell) fails on some real contact:', ctrl_fails)
# (3) all 12 matchings, every pair of types, every pair of slanted hexagons
types = {}
for i in range(6, 26):
    for k in (0, 1): types.setdefault(ctype(i, k), (i, k))
seqs = {t: [[(r, l) for _, r, l in marks(i, k, rep_cell(i, k), q)[0]] for q in slanted_hexagons(rep_cell(i, k))] for t, (i, k) in types.items()}
def fits(sa, sb):
    for rev in (False, True):
        b = sb[::-1] if rev else sb
        for r in range(6):
            if all(meet(*sa[s], *b[(s + r) % 6]) for s in range(6)): return True
    return False
mat_ok = True; T = sorted(types)
for x in range(4):
    for y in range(x, 4):
        A, B = T[x], T[y]; legal = B == A[::-1]
        res = {fits(sa, sb) for sa in seqs[A] for sb in seqs[B]}
        mat_ok &= res == {legal}; print(f'  {A}|{B}: legal {legal}; fits in some matching: {sorted(res)}')
print('key fits exactly the 3 legal pairs and none of the 7 others, on every hexagon pair, over all 12 matchings:', mat_ok)
# mirror of the cubic cell through a sideways bond: reflection in the vertical plane through the atom and the bond (rational in u-coords)
Ccc = rep_cell(*types['cc']); q = slanted_hexagons(Ccc)[0]; v = Ccc['nbr'][q]
dx, dy = v[0], 3 * v[1]; nn = dx * dx + 3 * v[1] * v[1]                       # real direction (v0, sqrt3 v1); |d|^2 = nn
def refl(p):                                                                    # p in u-coords; real (p0, sqrt3 p1)
    X, Ys = p[0], p[1]                                                          # real y = sqrt3 Ys
    x2 = (2 * v[0] * v[0] / nn - 1) * X + (2 * v[0] * v[1] * 3 / nn) * Ys      # R11 X + R12 sqrt3 Ys, R12 = 2 v0 sqrt3 v1 / nn
    y2s = (2 * v[0] * v[1] / nn) * X + (2 * 3 * v[1] * v[1] / nn - 1) * Ys     # (R21 X + R22 sqrt3 Ys) / sqrt3
    return (x2, y2s, p[2])
mir = set(map(refl, Ccc['corners'])) == set(Ccc['corners'])
lev = [p for p, r, _ in marks(*types['cc'], Ccc, q)[0] if r == 'bare']
mir_swap = mir and refl(lev[0]) == lev[1]
print('cubic cell mapped to itself by the mirror through a sideways bond, which swaps the two level corners:', mir_swap)
good = inv_cc is True and mir_swap and len(types) == 4 and bond_face and split_ok and real_ok and centre_mid and ctrl_fails and mat_ok and nbonds >= 50
print('FINAL ok' if good else 'FINAL FAIL')
