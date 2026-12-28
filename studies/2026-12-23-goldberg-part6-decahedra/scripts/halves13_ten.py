"""Part VI (28 Dec 2026): 10-X and 10-XI, "1/2 of 13-I" (Goldberg 1982, table; text p. 40: "If a space-filler has an axis of
symmetry, then a plane cut containing this axis will divide the polyhedron into two congruent parts. Sometimes this can be done
in several ways ... Examples ... 10-X, 10-XI"). Parent: 13-I (and 13-I-0) as rebuilt exactly in Part V on 25 Dec 2026
(studies/2026-12-23-goldberg-part5-enneahedra/scripts/attempt13b.py, check13b.py: Dirichlet cell of the point (a, 1/2 - a, 0) of the
p4g orbit with the 4_2 screw stacking; coordinates (x, y, z/h), all exact rationals).
Steps, exact:
 (1) the cell's symmetries among the 16 signed permutations of the axes (u, w, z), u = x + y, w = x - y, about the corner centroid;
 (2) every plane containing the 2-fold axis (x + y = 1/2, z = 0): normal (p, p, q), i.e. slope s = q/p, plus s = infinity
     (horizontal mirror). The combinatorial type of the halves can change only at slopes where the plane meets a corner, so the
     halves are computed at every such critical slope and at a slope between each two consecutive ones: the full list of types.
     Each half: Goldberg's formula, volume, and the exact check that the half-turn about the axis carries it onto the other half.
 (3) controls: the mirrors must give Part V's recorded 9-XV / 9-XVI (13-I) and 9-XIII / 9-XIV (13-I-0); the central plane
     perpendicular to the axis must NOT give congruent halves.
Usage: halves13_ten.py (members: list MEMBERS below; results/halves13_ten.out); halves13_ten.py grid a_num a_den (results/halves13_grid.out). With Claude (Anthropic)."""
import os, sys
from fractions import Fraction as Fr
K = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
P5 = os.path.join(K, '2026-12-23-goldberg-part5-enneahedra', 'scripts')
__file__ = os.path.join(P5, 'attempt13b.py'); HERE = P5
src = open(os.path.join(P5, 'attempt13b.py')).read(); exec(src[:src.index('seen = {}')])
src = open(os.path.join(P5, 'check13b.py')).read(); exec(src[src.index('def cellVH'):src.index('ok = True')])

def clean(act):
    W = polyF(act); act = [nd for nd in act if sum(1 for v in W if dot(nd[0], v) == nd[1]) >= 3]; return polyF(act), act
def centroid(V): return tuple(sum(v[k] for v in V) / len(V) for k in range(3))
def op(c, perm, su, sw, sz):
    def f(v):
        dx, dy, dz = v[0] - c[0], v[1] - c[1], v[2] - c[2]; uw = ((dx + dy) / 2, (dx - dy) / 2)
        u2, w2 = (uw[0], uw[1]) if perm == 0 else (uw[1], uw[0]); u2, w2 = su * u2, sw * w2
        return (c[0] + u2 + w2, c[1] + u2 - w2, c[2] + sz * dz)
    return f
OPS = [(perm, su, sw, sz) for perm in (0, 1) for su in (1, -1) for sw in (1, -1) for sz in (1, -1)]
NAMES = {(0, 1, 1, 1): 'identity', (0, -1, 1, 1): 'vertical mirror (u -> -u)', (0, 1, 1, -1): 'horizontal mirror z -> -z',
         (0, -1, 1, -1): 'half-turn about the axis (w)', (0, 1, -1, 1): 'mirror w -> -w', (0, -1, -1, -1): 'inversion'}
ok = True
def check(nm, c):
    global ok; print(('ok   ' if c else 'FAIL ') + nm, flush=True); ok &= bool(c)

def halves(V, Hh, n, d, half_turn):
    A = clean(Hh + [(n, d)]); B = clean(Hh + [(tuple(-x for x in n), -d)])
    sa, sb = sig(*A), sig(*B); va, vb = vol(*A), vol(*B)
    cong = sorted(half_turn(v) for v in A[0]) == sorted(B[0])
    return sa, sb, va, vb, cong, A

GRID = len(sys.argv) > 1 and sys.argv[1] == 'grid'
# (4) grid of members (run with arguments 'grid a_num a_den', one a per run to stay short): the sequence of half types over the slopes, for every member with the 13-I row
if GRID:
    print('\nGrid of members (a, h^2): cell row; types of the halves at the test slopes s >= 0 (s < 0 are the mirror images)')
    for A_ in [Fr(int(sys.argv[2]), int(sys.argv[3]))]:
        for H2_ in (Fr(1, 100), Fr(1, 20), Fr(1, 10)):
            V, Hh = cellVH((A_, Fr(1, 2) - A_, 0), A_, H2_); s0 = sig(V, Hh); c = centroid(V); ht = op(c, 0, -1, 1, -1)
            if s0 != 'F13 E32 1(10)20-1(20)': print(f'  a = {A_}, h^2 = {H2_}: {s0} (not the 13-I row; skipped)'); continue
            crit = sorted({-(v[0] + v[1] - Fr(1, 2)) / v[2] for v in V if v[2] != 0 and -(v[0] + v[1] - Fr(1, 2)) / v[2] >= 0})
            tests = []
            for i, sv in enumerate(crit):
                tests.append(sv)
                tests.append((sv + crit[i + 1]) / 2 if i + 1 < len(crit) else sv + 1)
            seq = []
            for sv in tests:
                r = halves(V, Hh, (Fr(1), Fr(1), sv), Fr(1, 2), ht)
                assert r[4] and r[0] == r[1] and r[2] == r[3]
                seq.append(f'{sv}: {r[0][4:]}')
            print(f'  a = {A_}, h^2 = {H2_}: ' + ' | '.join(seq), flush=True)
    sys.exit(0)

MEMBERS = [('13-I', Fr(1, 6), Fr(1, 20), 'F13 E32 1(10)20-1(20)', 'F9 E21 630-(14)', 'F9 E21 10512-(14)'),
           ('13-I', Fr(1, 8), Fr(1, 40), 'F13 E32 1(10)20-1(20)', 'F9 E21 630-(14)', 'F9 E21 10512-(14)'),
           ('13-I', Fr(1, 5), Fr(1, 40), 'F13 E32 1(10)20-1(20)', 'F9 E21 630-(14)', 'F9 E21 10512-(14)'),
           ('13-I-0', Fr(1, 8), Fr(1, 4), 'F13 E30 850-3(16)', 'F9 E19 513-2(10)', 'F9 E20 10413-1(12)'),
           ('13-I-0', Fr(1, 5), Fr(1, 10), 'F13 E30 850-3(16)', 'F9 E19 513-2(10)', 'F9 E20 10413-1(12)')]
GOLD = {'F10 E21 541-3(10)': '10-X as printed', 'F10 E23 640-1(14)': '10-XI as printed'}
allfound = {}
for nm, A_, H2_, row, vrow, hrow in MEMBERS:
    print(f'\n== {nm} member a = {A_}, h^2 = {H2_}')
    V, Hh = cellVH((A_, Fr(1, 2) - A_, 0), A_, H2_); s = sig(V, Hh)
    check(f'cell formula {s} = Goldberg row {row}', s == row)
    c = centroid(V); print('   corner centroid', tuple(str(x) for x in c))
    S = sorted(V); grp = [o for o in OPS if sorted(op(c, *o)(v) for v in V) == S]
    print('   symmetries found:', [NAMES.get(o, str(o)) for o in grp])
    check('symmetry group (of the 16 tested) = {identity, both mirrors, half-turn about their common axis}',
          set(grp) == {(0, 1, 1, 1), (0, -1, 1, 1), (0, 1, 1, -1), (0, -1, 1, -1)})
    check('centroid lies on the axis x + y = 1/2, z = 0', c[0] + c[1] == Fr(1, 2) and c[2] == 0)
    ht = op(c, 0, -1, 1, -1)
    # controls: mirrors
    r = halves(V, Hh, (Fr(1), Fr(1), Fr(0)), Fr(1, 2), op(c, 0, -1, 1, 1))
    check(f'control: vertical mirror halves {r[0]} = recorded {vrow}, congruent (by the mirror), volume 1/4', r[0] == vrow == r[1] and r[4] and r[2] == r[3] == Fr(1, 4))
    r = halves(V, Hh, (Fr(0), Fr(0), Fr(1)), Fr(0), op(c, 0, 1, 1, -1))
    check(f'control: horizontal mirror halves {r[0]} = recorded {hrow}, congruent, volume 1/4', r[0] == hrow == r[1] and r[4] and r[2] == r[3] == Fr(1, 4))
    n = (Fr(1), Fr(-1), Fr(0)); d = dot(n, c)
    A1 = clean(Hh + [(n, d)]); B1 = clean(Hh + [(tuple(-x for x in n), -d)])
    congB = any(sorted(op(c, *o)(v) for v in A1[0]) == sorted(B1[0]) for o in grp)
    print(f'   control cut (central plane perpendicular to the axis): {sig(*A1)} vol {vol(*A1)} | {sig(*B1)} vol {vol(*B1)}')
    check('control: that cut is NOT a halving by a symmetry of the cell (must fail)', not congB)
    # all planes through the axis: p(x + y - 1/2) + q z = 0, slope s = q/p (p = 1), s = None for the horizontal plane
    crit = sorted({-(v[0] + v[1] - Fr(1, 2)) / v[2] for v in V if v[2] != 0})
    tests = []
    for i, sv in enumerate(crit):
        tests.append(('at corner', sv))
        if i + 1 < len(crit): tests.append(('between', (sv + crit[i + 1]) / 2))
    tests = [('between', crit[0] - 1)] + tests + [('between', crit[-1] + 1)]
    types = []
    for kind, sv in tests:
        r = halves(V, Hh, (Fr(1), Fr(1), sv), Fr(1, 2), ht)
        assert r[4] and r[2] == r[3] == Fr(1, 4) and r[0] == r[1], ('half-turn check failed', sv, r[:5])
        types.append((kind, sv, r[0]))
        allfound.setdefault(r[0], []).append((nm, str(A_), str(H2_), str(sv), kind))
    print(f'   critical slopes q/p ({len(crit)}):', [str(x) for x in crit])
    print('   every plane through the axis: half-turn carries one half onto the other, both volume 1/4: ok (asserted at every test slope)')
    for kind, sv, t in types:
        print(f'     slope {str(sv):>12} ({kind:9}): {t}' + (f'   <-- {GOLD[t]}' if t in GOLD else ''))
print('\nDistinct half types over all members:')
for t, L in sorted(allfound.items()):
    print(f'  {t}: {len(L)} test slopes, e.g. {L[0]}' + (f'   <-- {GOLD[t]}' if t in GOLD else ''))
print('\n10-XI row F10 E23 640-1(14) found:', 'F10 E23 640-1(14)' in allfound)
print('10-X row as printed found:', 'F10 E21 541-3(10)' in allfound)
print('FINAL ok (controls and symmetry checks)' if ok else 'FINAL FAIL')
