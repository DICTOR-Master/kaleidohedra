"""10-XXIII drawing invariant (30 Dec 2026). Purpose: a statement about Goldberg's figure (1982, p. 44, page g10m-6-6) that holds for
every member of the family (pinwheel fraction f, any cutting plane through the 2-fold axis) and in every parallel view, so that no
fit can be bought with free parameters. 74-74 (x23_halves.py: Part III's eighth pin f of the cube with its mirror images in x = 1,
z = -1 and both) has its two apexes (1, 1 - 2f, 1), (1, 1 - 2f, -3) on one line parallel to z, and edges parallel to z; the ratio
of parallel segments (edge length : apex span) is kept by every parallel view and every affine map. His dashed-and-solid parent
draws the apexes at (1258, 5) and (1257, 238) on one vertical line and three vertical edges (dsweep_readpose_rows.json, row
10-XXIII, hand corners read off a 4x gridded enlargement). Exact (Fractions). With Claude (Anthropic)."""
import os, sys, itertools, json, math
from fractions import Fraction as R
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from exact_cuts import hullH, piece, signature
def P0(f):
    return sorted({tuple(R(x) for x in p) for p in [(1-2*f, 1, -1), (1, 2*f-1, -1), (0, 0, 0), (1, 1, 0), (1, 1-2*f, 1), (1, 1, -1), (0, 0, -1)]})
sx = lambda p: (2 - p[0], p[1], p[2]); sz = lambda p: (p[0], p[1], -2 - p[2]); ht = lambda p: sx(sz(p))
ok = True
for f in (R(1, 16), R(1, 8), R(1, 6), R(1, 4), R(1, 3), R(3, 8), R(9, 20)):
    P = P0(f); U = sorted(set(P) | {sx(p) for p in P} | {sz(p) for p in P} | {ht(p) for p in P})
    V, F = piece(hullH(U)); s = signature(V, F)
    Fl = [set(fc) for fc in F]
    E = [(a, b) for a, b in itertools.combinations(V, 2) if sum(a in fc and b in fc for fc in Fl) >= 2]
    zs = [(a, b) for a, b in E if a[0] == b[0] and a[1] == b[1]]
    top = max(V, key=lambda p: p[2]); bot = min(V, key=lambda p: p[2]); span = top[2] - bot[2]
    rat = sorted({abs(a[2] - b[2]) / span for a, b in zs})
    jn = (R(1), R(1), R(0)) in V and (R(1), R(1), R(-2)) in V   # the two Y junctions of his figure: corners on one line parallel to z, 2 apart
    good = s[2] == '74-74' and top[:2] == bot[:2] and rat == [R(1, 2)] and len(zs) == 2 and jn
    ok &= good
    print(f'f = {f}: {s[2]}; apexes {tuple(map(str, top))}, {tuple(map(str, bot))} (same x, y: {top[:2] == bot[:2]}); edges parallel to z: '
          f'{len(zs)}, each : apex span = {[str(r) for r in rat]}; corners (1, 1, 0), (1, 1, -2) present (segment : apex span = 1/2): {jn}')
H = json.load(open(os.path.join(HERE, '..', '..', '2026-12-28-goldberg-division-atlas', 'scripts', 'dsweep_readpose_rows.json')))['10-XXIII']['hand']
d = lambda i, j: math.dist(H[i], H[j])
span = d(3, 1)
print(f'drawn: apex span {span:.1f} px; left side {d(4, 2):.1f} px ({d(4, 2) / span:.3f}), right side {d(5, 7):.1f} px ({d(5, 7) / span:.3f}), '
      f'segment between the Y junctions (corners (1, 1, 0), (1, 1, -2)) {d(6, 11):.1f} px ({d(6, 11) / span:.3f}); ours 1/2 for every member: the drawn edges are '
      f'{d(4, 2) - span / 2:.1f}, {d(5, 7) - span / 2:.1f}, {d(6, 11) - span / 2:.1f} px longer than ours')
print('FINAL ok' if ok else 'FINAL FAIL')
