# DICTO · dictospheres.com — Step 1, exact: the two close-packed cells (DICTO 8 Dec 2026, metal additions point 1). With Claude (Anthropic).
# The cell of a site depends only on the positions of its own layer and the two layers next to it: a c layer gives the rhombic
# dodecahedron (RD), an h layer the trapezo-rhombic dodecahedron (TRD) (classical). Here, exactly in rational coordinates (cpx.py):
#  - corners solved from three bisector planes, checked inside all twelve; faces ordered by shared planes; Euler's formula;
#  - window check: the circumradius R of each cell; every site of layers -2..2 within distance 2R, for every choice of the outer layers,
#    satisfies the cell (so the twelve nearest neighbours decide the cell); control: a window of the own layer alone gives a larger,
#    wrong cell (must FAIL the equality);
#  - face classes (in-plane / between layers) and shapes (squared side and diagonal lengths), the pole corner of every between face
#    (unique; it is an obtuse corner, on the short diagonal), and the edge pairs of the RD's in-plane rhombi with their axial components;
#  - coordinate volume 1 for both (real volume √2/2 at the ideal ratio, the volume per site).
import itertools, sys
from fractions import Fraction as Fr
from cpx import *

ok = True
P = {k: prototype(k) for k in ('RD', 'TRD')}
for k, c in P.items():
    V, F = c['corners'], c['faces']; E = {tuple(sorted((f[i], f[(i + 1) % len(f)]))) for _, f in F for i in range(len(f))}
    euler = len(V) - len(E) + len(F); g = G()
    R2 = max(dot(x, x, g) for x in V)
    # window: all sites of layers -2..2 within squared distance 4 R2, every choice of outer layers
    win_ok = True
    for p2, n2 in itertools.product('ABC', repeat=2):
        if p2 == c['prev'] or n2 == c['nxt']: continue
        for kk, X in ((-2, p2), (-1, c['prev']), (0, 'A'), (1, c['nxt']), (2, n2)):
            o = sub(POS[X] + (Fr(0),), POS['A'] + (Fr(0),))
            for m in range(-4, 5):
                for n in range(-4, 5):
                    w = (o[0] + m, o[1] + n, Fr(kk)); d = dot(w, w, g)
                    if d == 0 or d > 4 * R2: continue
                    if any(dot(x, w, g) > d / 2 for x in V): win_ok = False
    # coordinate volume: cone over each face from the origin, fan triangulation
    vol = sum(abs(det3(f[0], f[i], f[i + 1])) / 6 for _, f in F for i in range(1, len(f) - 1))
    cls = {}
    for w, f in F:
        kind = 'in-plane' if is_inplane(w) else 'between'
        d2 = tuple(sorted(dot(sub(a, b), sub(a, b), g) for a, b in itertools.combinations(f, 2)))
        cls.setdefault((kind, len(f), d2), 0); cls[(kind, len(f), d2)] += 1
    print(f'{k}: {len(V)} corners, {len(E)} edges, {len(F)} faces, Euler {euler}; circumradius^2 {R2}; window check {win_ok}; coordinate volume {vol}')
    for (kind, nc, d2), cnt in sorted(cls.items()): print(f'   {cnt} {kind} faces with {nc} corners, squared sides/diagonals {[str(x) for x in d2]}')
    ok &= euler == 2 and win_ok and vol == 1 and len(F) == 12
    # pole corners of between faces; axial components of the RD in-plane edges
    for w, f in F:
        if not is_inplane(w):
            ks = [abs(x[2]) for x in f]; i = ks.index(max(ks)); uniq = ks.count(max(ks)) == 1
            ang = dot(sub(f[(i + 1) % 4], f[i]), sub(f[(i - 1) % 4], f[i]), g)   # < 0: obtuse corner
            ok &= uniq and ang < 0 and sorted(ks) == [Fr(1, 4), Fr(1, 2), Fr(1, 2), Fr(3, 4)]
        elif k == 'RD':
            dk = [abs(f[(i + 1) % 4][2] - f[i][2]) for i in range(4)]
            ok &= dk[0] == dk[2] and dk[1] == dk[3] and dk[0] != dk[1]
    print(f'   between faces: pole corner (farthest from the equatorial plane) unique and OBTUSE (|k| = 3/4; opposite 1/4; acute corners level at 1/2); RD in-plane rhombi: the two pairs of opposite edges have different axial components')
    if k == 'RD':
        w, f = next((w, f) for w, f in F if is_inplane(w))
        print(f'   e.g. in-plane rhombus toward {tuple(map(str, w))}: corners {[tuple(map(str, x)) for x in f]}')
# negative control: the cell against the own layer alone is not the RD (must differ)
nb0 = [w for w in neighbours('C', 'A', 'B') if w[2] == 0]
try:
    C0, F0 = cell(nb0); ctrl = len(F0) == 12 and sorted(C0) == sorted(P['RD']['corners'])
except Exception:
    ctrl = False
print(f'control (own layer only gives the RD): {ctrl} (must be False)')
ok &= not ctrl
print('FINAL ok' if ok else 'FINAL FAIL')
