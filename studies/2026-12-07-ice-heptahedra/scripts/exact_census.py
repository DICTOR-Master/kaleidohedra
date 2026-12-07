# Theorem 1 made exact by exhaustive enumeration (DICTO 8 Dec 2026, referee item 7 -> paper fix 4). With Claude (Anthropic). Exact (Fractions).
# Bound: an atom's cell, computed from a SUBSET of atoms, contains the true cell; if its squared circumradius R2 satisfies 4 R2 < d2, where
# d2 is a lower bound on the squared distance to every atom left out, no left-out bisector can cut it, so it IS the true cell.
# Window: layers i-3 .. i+3 (all atoms there within d2 = 169/24 are used); every atom of layer i+-4 or beyond is at squared distance
# >= (13c/8)^2 = 169/24 (closest pair: upper atom of i to lower atom of i+4, or lower of i to upper of i-4).
# Enumeration: by symmetry put the atom's own layer at position A and the layer on its bonded side at B (the half-turn about the
# vertical axis through an A site swaps B and C); the other five layers of the window take every allowed position (no two neighbouring
# layers equal): 32 words x 2 atoms (lower, upper) = 64 cells, all exact. Lower-atom cells are compared after z -> -z.
# Claim checked: the cell depends only on (own letter, next letter on the bonded side): 4 classes, each a single exact corner set,
# and the 4 classes differ. Controls: pure ABC -> triakis truncated tetrahedron (16 corners, 12 triangles + 4 hexagons); pure AB -> 15
# corners, 11 faces with a nine-gon; volumes agree with exact_cells.py (sympy). Negative control: with a window of layers i-1..i+1 only,
# the bound must FAIL (layer i+-2 atoms are close enough to matter), so the certificate is not vacuous.
# Also exact: coverage of the mid-plane of each layer (through its vertical-bond midpoints) by horizontal faces.
import itertools
from fractions import Fraction as Fr
from exact_ice import exact_cell, hl
words = [''.join(s) for s in itertools.product('ABC', repeat=7) if all(s[t] != s[t + 1] for t in range(6)) and s[3] == 'A']
classes = {}; ok = True; allcert = True; nb_cells = 0; maxR2 = Fr(0)
for wd in words:
    for k in (0, 1):
        bside = 4 if k else 2
        if wd[bside] != 'B': continue
        C = exact_cell(wd, 3, k); nb_cells += 1
        ok &= C['inside'] and C['euler'] and C['deg_ok']; allcert &= C['cert']; maxR2 = max(maxR2, C['R2'])
        key = hl(wd, 3) + hl(wd, bside)
        canon = frozenset((x, y, z if k else -z) for x, y, z in C['corners'])
        classes.setdefault(key, {}).setdefault(canon, []).append((wd, k, C['sizes'], C['vol'], len(C['corners'])))
print(f'cells computed exactly: {nb_cells} (32 words x 2 atoms expected 64); every corner inside every bisector, Euler, degree >= 3: {ok}')
print(f'certificate 4 R^2 < 169/24 for every cell: {allcert}; largest R^2 = {maxR2} (R = {float(maxR2) ** .5:.4f}; 2R = {2 * float(maxR2) ** .5:.4f} < 2.6536)')
single = all(len(v) == 1 for v in classes.values())
reps = {key: next(iter(v.values()))[0] for key, v in classes.items()}
distinct = len({next(iter(v)) for v in classes.values()}) == len(classes) == 4
for key in sorted(classes):
    wd, k, sizes, vol, nc = reps[key]; n = sum(len(x) for x in classes[key].values())
    print(f'  class {key}: {n} cells, {len(classes[key])} distinct corner set(s); {nc} corners, faces {len(sizes)} '
          f'({sizes.count(3)} triangles, {sizes.count(6)} hexagons, {sizes.count(9)} nine-gons, other {[s for s in sizes if s not in (3, 6, 9)]}); volume {vol} * sqrt2')
print('each class a single exact cell:', single, '| four classes, pairwise different:', distinct)
vol_ok = (reps['cc'][3], reps['hh'][3], reps['hc'][3], reps['ch'][3]) == (Fr(1, 4), Fr(1, 4), Fr(97, 384), Fr(95, 384))
print('volumes sqrt2/4, sqrt2/4, 97 sqrt2/384, 95 sqrt2/384 (as exact_cells.py):', vol_ok)
cc = reps['cc'][2]; hh = reps['hh'][2]
ctl = (reps['cc'][4] == 16 and cc.count(3) == 12 and cc.count(6) == 4 and len(cc) == 16 and reps['hh'][4] == 15 and len(hh) == 11 and hh.count(9) == 1)
ctl &= any(wd == 'ABCABCA' for v in classes['cc'].values() for wd, *_ in v) and any(wd == 'BABABAB' for v in classes['hh'].values() for wd, *_ in v)
print('controls (pure ABC = triakis truncated tetrahedron, pure AB = 11 faces with a nine-gon):', ctl)
# negative control: the bound must fail with the narrow window (layers i-1..i+1; left-out atoms of layer i+-2 from squared distance 25/24)
neg = exact_cell('BABABAB', 3, 1, w=1, d2=Fr(25, 24))
print(f'negative control, window i-1..i+1 (left-out atoms from squared distance 25/24): certificate holds = {neg["cert"]} (must be False)')
# --- exact coverage of each layer's mid-plane by horizontal faces (per lattice cell, area sqrt3/2) ---
word = 'ABCABACBCBABCAB'                                   # h and c layers, both neighbours of each kind
cov_ok = True
for i in range(4, len(word) - 4):
    z0 = Fr(i) + Fr(3, 8); area = Fr(0)
    for j in (i - 1, i, i + 1):
        for k in (0, 1):
            C = exact_cell(word, j, k, i0=0); X = C['X']
            for q, f in C['faces'].items():
                v = C['nbr'][q]
                if v[2] <= 0 or not all(C['corners'][a][2] + X[2] == z0 for a in f): continue
                if v[0] != 0 or v[1] != 0: continue
                pts = [C['corners'][a] for a in f]
                area += abs(sum(pts[t][0] * pts[(t + 1) % len(pts)][1] - pts[(t + 1) % len(pts)][0] * pts[t][1] for t in range(len(pts)))) / 2
    cov = area / Fr(1, 2)                                   # real areas carry the same factor sqrt3: (sqrt3 * area_u) / (sqrt3 / 2)
    want = Fr(1) if hl(word, i) == 'h' else Fr(3, 4); cov_ok &= cov == want
    print(f'  layer {i} ({hl(word, i)}): mid-plane covered by horizontal faces: {cov}')
print('coverage exactly 1 at every h layer and 3/4 at every c layer:', cov_ok)
good = nb_cells == 64 and ok and allcert and single and distinct and vol_ok and ctl and (not neg['cert']) and cov_ok
print('FINAL ok' if good else 'FINAL FAIL')
