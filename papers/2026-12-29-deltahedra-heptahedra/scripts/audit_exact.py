"""Number audit of the paper "The DICTO Heptahedra of the Deltahedra" (29 Dec 2026; with Claude (Anthropic)).
Every number in the paper is derived again here, from the study's stored results (results/*.json, *.log), from the study's
exact number fields (solids.py, field.py: the closed forms of Table 1 are compared as field elements, exactly), and from the
formulas of Theorem 2; each derived value must then be found, as written, in the text of paper.html.
Exact arithmetic only (fractions, integers, field elements); decimals are compared as the rounded strings the paper prints.
Usage: audit_exact.py <study dir> <paper.html>"""
import sys, json, re, itertools
from fractions import Fraction as Fr
STUDY, PAPER = sys.argv[1], sys.argv[2]
sys.path.insert(0, STUDY + '/scripts')
import solids as SOL
from field import sub, dot

raw = open(PAPER).read()
text = re.sub(r'<[^>]+>', '', raw.replace('</td>', ' | ').replace('</th>', ' | '))
text = re.sub(r'[ \t]+', ' ', text)
G = json.load(open(STUDY + '/results/geometry.json'))
C = json.load(open(STUDY + '/results/counts.json'))
OE = json.load(open(STUDY + '/results/oeis_search.json'))
CMP = open(STUDY + '/results/compare-earlier.log').read()
NAMES = [k for k in G if not k.startswith('_')]
assert len(NAMES) == 8 and G['_final'] == 'ok' and C['_final'] == 'ok'
nchk = 0; bad = []


def ok(what, cond):
    global nchk
    nchk += 1
    if not cond:
        bad.append(what); print('FAIL', what, flush=True)


def inpaper(what, s):
    ok('in paper: %s: "%s"' % (what, s), s in text)


seq = lambda L, k: ', '.join(str(x) for x in L[:k])
# ---------- Table 1: structure
ROW = {'tetrahedron': ('tetrahedron', 'Td (24)', '4', '1', '4'),
       'triangular bipyramid (J12)': ('triangular bipyramid J12', 'D3h (12)', '6', '1', '6'),
       'octahedron': ('octahedron', 'Oh (48)', '8', '1', '8'),
       'pentagonal bipyramid (J13)': ('pentagonal bipyramid J13', 'D5h (20)', '10', '1', '10'),
       'snub disphenoid (J84)': ('snub disphenoid J84', 'D2d (8)', '8 + 4', '2', '8 and 4'),
       'triaugmented triangular prism (J51)': ('triaugmented triangular prism J51', 'D3h (12)', '2 + 6 + 6', '2', '2 and 12'),
       'gyroelongated square bipyramid (J17)': ('gyroelongated square bipyramid J17', 'D4d (16)', '8 + 8', '2', '8 and 8'),
       'icosahedron': ('icosahedron', 'Ih (120)', '20', '1', '20')}
for nm in NAMES:
    g = G[nm]; lab, sym, orb, nsh, fsh = ROW[nm]
    ok(nm + ' symmetry order', '(%d)' % g['symmetry_order'] in sym)
    ok(nm + ' face orbits', ' + '.join(str(x) for x in g['face_orbits']) == orb)
    ok(nm + ' shapes', str(g['n_shapes']) == nsh and ' and '.join(str(s['faces']) for s in g['shapes']) == fsh)
    ok(nm + ' mirror', g['all_pieces_have_mirror_plane'] and all(s['equal_distances'] >= 2 for s in g['shapes']))
    ok(nm + ' Euler', g['V'] - g['E'] + g['F'] == 2 and 2 * g['E'] == 3 * g['F'] and 2 * g['V'] == g['F'] + 4)
    inpaper(nm + ' Table 1 row', '%s | %d, %d, %d | %s | %s | %s | %s |' % (lab, g['V'], g['E'], g['F'], sym, orb, nsh, fsh))
ok('shape counts 1,1,1,1,2,2,2,1 = 11', [G[n]['n_shapes'] for n in NAMES] == [1, 1, 1, 1, 2, 2, 2, 1])
inpaper('shape list', '1, 1, 1, 1, 2, 2, 2, 1')
ok('centrally symmetric: octahedron and icosahedron only',
   [n for n in NAMES if G[n]['centrally_symmetric']] == ['octahedron', 'icosahedron'])
# ---------- Table 1: the closed forms of the squared distances, exactly, in each solid's field
def dist2(make):
    S = make(); F = S['F']; V = S['V']; n = len(V)
    O = tuple(sum((v[k] for v in V), F.const(0)) * Fr(1, n) for k in range(3))
    e2 = S['elen'] * S['elen']
    return S, sorted({dot(sub(v, O), sub(v, O)) / e2 for v in V}, key=lambda x: x.num())


exp = {}
S, d = dist2(SOL.tetrahedron); exp['tetrahedron'] = (d, [S['F'].const(Fr(3, 8))])
S, d = dist2(SOL.triangular_bipyramid); exp['J12'] = (d, [S['F'].const(Fr(1, 3)), S['F'].const(Fr(2, 3))])
S, d = dist2(SOL.octahedron); exp['octahedron'] = (d, [S['F'].const(Fr(1, 2))])
S, d = dist2(SOL.pentagonal_bipyramid); r5 = S['F'].gen(0)
exp['J13'] = (d, [(S['F'].const(5) - r5) * Fr(1, 10), (S['F'].const(5) + r5) * Fr(1, 10)])
S, d = dist2(SOL.snub_disphenoid); Fq = S['F']; q = Fq.gen(0)
qinv = q * q * 2 + q * 11 + 4
ok('q is a root of 2x^3 + 11x^2 + 4x - 1 and 1/q = 2q^2 + 11q + 4',
   (q * q * q * 2 + q * q * 11 + q * 4 - 1).is_zero() and q * qinv == Fq.const(1) and q.sign() > 0)
s2 = (Fq.const(1) - q) * qinv * Fr(1, 2)
w = q * q * Fr(1, 2) + q * Fr(9, 4) + Fr(1, 4)
ok('sqrt((1 - q)/2) = q^2/2 + 9q/4 + 1/4', w * w * 2 == Fq.const(1) - q and w.sign() > 0)
exp['J84'] = (d, [(Fq.const(2) - q) * Fr(1, 4), (Fq.const(1) + s2) * Fr(1, 4)])
ok('J84 a, b decimals', str(exp['J84'][1][0].num())[:8] == '0.457744' and str(exp['J84'][1][1].num())[:8] == '0.864547')
inpaper('a', 'a = 0.457744…'); inpaper('b', 'b = 0.864547…')
S, d = dist2(SOL.triaugmented_triangular_prism); r2, r3 = S['F'].gen(0), S['F'].gen(1)
exp['J51'] = (d, [S['F'].const(Fr(7, 12)), S['F'].const(Fr(7, 12)) + r2 * r3 * Fr(1, 6)])
S, d = dist2(SOL.gyroelongated_square_bipyramid); gg = S['F'].gen(0)
cc = S['F'].const(Fr(1, 2)) + gg * gg * Fr(1, 8)
exp['J17'] = (d, [cc, cc + gg * Fr(1, 2)])
S, d = dist2(SOL.icosahedron); r5 = S['F'].gen(0); exp['icosahedron'] = (d, [(S['F'].const(5) + r5) * Fr(1, 8)])
for k, (d, e) in exp.items():
    ok('Table 1 closed form, exact: ' + k, len(d) == len(e) and all(a == b for a, b in zip(d, e)))
for s in ['(3/8, 3/8, 3/8)', '(1/3, 1/3, 2/3)', '(1/2, 1/2, 1/2)', '((5 + √5)/10, (5 + √5)/10, (5 − √5)/10)', '(a, a, b) and (a, b, b)',
          '(7/12, 7/12, 7/12) and (7/12, 7/12, 7/12 + √6/6)', 'c = 1/2 + √2/8', '((5 + √5)/8, (5 + √5)/8, (5 + √5)/8)']:
    inpaper('Table 1 distances', s)
# which distance is doubled in each shape (from the stored shapes)
dbl = {nm: [tuple(s['centre_corner_dist2_over_edge2']) for s in G[nm]['shapes']] for nm in NAMES}
ok('J12: girdle 1/3 twice, apex 2/3', dbl['triangular bipyramid (J12)'][0][0] == dbl['triangular bipyramid (J12)'][0][1] < dbl['triangular bipyramid (J12)'][0][2])
ok('J13: apex (5 - √5)/10 once, girdle twice', dbl['pentagonal bipyramid (J13)'][0][1] == dbl['pentagonal bipyramid (J13)'][0][2] > dbl['pentagonal bipyramid (J13)'][0][0])
t = dbl['snub disphenoid (J84)']; ok('J84 (a, a, b) on 8 faces, (a, b, b) on 4', t[0][0] == t[0][1] and t[1][1] == t[1][2] and t[0][0] == t[1][0])
t = dbl['triaugmented triangular prism (J51)']; ok('J51 shapes', len(set(t[0])) == 1 and t[1][0] == t[1][1] == t[0][0] and t[1][2] > t[1][1])
t = dbl['gyroelongated square bipyramid (J17)']; ok('J17 shapes', len(set(t[0])) == 1 and t[1][0] == t[1][1] == t[0][0] and t[1][2] > t[1][1])
# ---------- Proposition 4: degrees and markings, recomputed from the exact face lists
for nm in NAMES:
    fl = G[nm]['faces']; nV = G[nm]['V']
    deg = [sum(1 for f in fl if v in f) for v in range(nV)]
    col2 = sum(1 for bits in range(1, 2 ** nV - 1) if all(sum((bits >> i) & 1 for i in f) == 1 for f in fl))
    col3 = sum(1 for colr in itertools.product(range(3), repeat=nV - 1) if all(len({((0,) + colr)[i] for i in f}) == 3 for f in fl))
    st = G[nm]['one_shape_colourings']
    ok(nm + ' markings recomputed', col2 == st['one_odd_corner_per_face'] and col3 == st['three_distinct_per_face'])
    if nm.split('(')[-1][:3] in ('J84', 'J51', 'J17'):
        ok(nm + ': a vertex in five faces; no marking (ii), (iii); two distances from O',
           5 in deg and col2 == 0 and col3 == 0 and len(G[nm]['centre_vertex_dist2_over_edge2']) == 2
           and not G[nm]['one_shape_possible_for_some_centre'])
    if 'bipyramid (J12)' in nm or 'bipyramid (J13)' in nm:
        apex = [v for v in range(nV) if deg[v] == max(deg)] if 'J13' in nm else [v for v in range(nV) if deg[v] == min(deg)]
        ok(nm + ': exactly one marking (ii), the two apices', col2 == 1 and len(apex) == 2 and all(sum(1 for v in apex if v in f) == 1 for f in fl))
# ---------- Table 2
T2 = {'tetrahedron': ([(6, '1/3')], '6α', '70.529', (12, 0), 6),
      'triangular bipyramid (J12)': ([(6, '1/3'), (3, '-7/9')], '12α', '70.529, 141.058', (24, 0), 12),
      'octahedron': ([(12, '-1/3')], '−12α', '109.471', (24, 0), -12),
      'pentagonal bipyramid (J13)': ([(5, '-1/3 + 4/15*r5'), (10, '-1/3*r5')], 'not reduced', '74.755, 138.190', (60, 10), None),
      'snub disphenoid (J84)': ([(6, '-1/3 + 4/3*q'), (8, '-3*q - 2/3*q^2'), (4, '-1/3 - 11/3*q - 2/3*q^2')], 'not reduced',
                                '96.198, 121.743, 166.441', (108, 0), None),
      'triaugmented triangular prism (J51)': ([(12, '-1/3'), (6, '-1/3*r2*r3'), (3, '-1/6 - 1/3*r2*r3')], '−18α',
                                              '109.471, 144.736, 169.471', (36, 0), -18),
      'gyroelongated square bipyramid (J17)': ([(8, '-1/3'), (8, '1/3 - 2/3*g^2'), (8, '1/3 - 2/3*g - 1/3*g^2')], 'not reduced',
                                               '109.471, 127.552, 158.572', (96, 0), None),
      'icosahedron': ([(30, '-1/3*r5')], 'not reduced', '138.190', (60, 0), None)}
PAPER_S = {'tetrahedron': '6 arccos(1/3)', 'triangular bipyramid (J12)': '6 arccos(1/3) + 3 arccos(−7/9)',
           'octahedron': '12 arccos(−1/3)', 'pentagonal bipyramid (J13)': '5 arccos((4√5 − 5)/15) + 10 arccos(−√5/3)',
           'snub disphenoid (J84)': '6 arccos((4q − 1)/3) + 8 arccos(−3q − 2q²/3) + 4 arccos(−(1 + 11q + 2q²)/3)',
           'triaugmented triangular prism (J51)': '12 arccos(−1/3) + 6 arccos(−√6/3) + 3 arccos(−1/6 − √6/3)',
           'gyroelongated square bipyramid (J17)': '8 arccos(−1/3) + 8 arccos((1 − 2√2)/3) + 8 arccos((1 − 2·21/4 − √2)/3)',
           'icosahedron': '30 arccos(−√5/3)'}
for nm in NAMES:
    g = G[nm]; cls, red, degs, (p3, p5), mult = T2[nm]
    ok(nm + ' dihedral classes (count, cos)', [(c['count'], c['cos']) for c in g['dihedral_classes']] == cls)
    ok(nm + ' edges', sum(c['count'] for c in g['dihedral_classes']) == g['E'])
    ok(nm + ' degrees', ', '.join('%.3f' % float(c['theta_deg']) for c in g['dihedral_classes']) == degs)
    ok(nm + ' leading coefficient', int(g['minpoly_2cos2S_leading']) == 3 ** p3 * 5 ** p5 and 3 ** p3 * 5 ** p5 != 1)
    ok(nm + ' not a root of unity, bound', g['Z_root_of_unity_order'] == 0 and not g['dehn_zero']
       and g['unity_bound'] == {2: 12, 4: 30, 6: 42}[g['field_degree']])
    ok(nm + ' multiple of alpha', g.get('S_as_multiple_of_alpha_mod_piQ') == mult)
    lab = ROW[nm][0]
    lead = '3%d' % p3 + (' · 5%d' % p5 if p5 else '')        # superscripts lose their tags in the text
    inpaper(nm + ' Table 2 row', '%s | %s | %s | %s | %s |' % (lab, PAPER_S[nm], red, degs, lead))
# the paper's cosines against the stored ones: the same numbers (the paper writes (4√5 − 5)/15 for -1/3 + 4/15 r5, and so on)
import mpmath as mp
mp.mp.dps = 40
r5 = mp.sqrt(5); r6 = mp.sqrt(6); r2 = mp.sqrt(2); g4 = mp.mpf(2) ** mp.mpf('0.25'); qv = exp['J84'][1][0].F.gen(0).num()
PC = {'pentagonal bipyramid (J13)': [(4 * r5 - 5) / 15, -r5 / 3],
      'snub disphenoid (J84)': [(4 * qv - 1) / 3, -3 * qv - 2 * qv ** 2 / 3, -(1 + 11 * qv + 2 * qv ** 2) / 3],
      'triaugmented triangular prism (J51)': [mp.mpf(-1) / 3, -r6 / 3, mp.mpf(-1) / 6 - r6 / 3],
      'gyroelongated square bipyramid (J17)': [mp.mpf(-1) / 3, (1 - 2 * r2) / 3, (1 - 2 * g4 - r2) / 3], 'icosahedron': [-r5 / 3]}
for nm, L in PC.items():
    ok(nm + ' cosines as printed = stored (15 digits)',
       all(abs(v - mp.mpf(c['cos_decimal'])) < mp.mpf(10) ** -13 for v, c in zip(L, G[nm]['dihedral_classes'])))
# field degrees with i adjoined, and the bounds
ok('degrees 4, 8, 12 and bounds 12, 30, 42', sorted({2 * G[n]['field_degree'] for n in NAMES}) == [4, 8, 12])
def phi(n): return sum(1 for k in range(1, n + 1) if __import__('math').gcd(k, n) == 1)
ok('largest k with phi(k) <= 4, 8, 12 is 12, 30, 42', [max(k for k in range(1, 400) if phi(k) <= d) for d in (4, 8, 12)] == [12, 30, 42])
inpaper('bounds', 'k ≤ 12, 30 or 42')
# ---------- Proposition 6: pieces
ncl = []
for nm in NAMES:
    for p in G[nm]['pieces']:
        h = p['heptahedron']
        ok(nm + ' piece: 7 faces, 10 corners, 15 edges, all coefficients 0',
           h['faces'] == [3, 3, 3, 5, 5, 5, 6] and h['n_vertices'] == 10 and h['n_edges'] == 15 and h['all_zero'] and set(h['coefficients']) == {'0'})
        ncl.append(len(h['coefficients']))
        ok(nm + ' control quarter: sums ±1/3, ±1/2', set(c.lstrip('-') for c in p['control_cut_quarter']['coefficients']) <= {'1/3', '1/2'}
           and not p['control_cut_quarter']['all_zero'])
        ok(nm + ' control uncut: sums ±1', set(c.lstrip('-') for c in p['control_uncut']['coefficients']) == {'1'})
ok('eleven pieces, 3 to 6 classes', len(ncl) == 11 and min(ncl) == 3 and max(ncl) == 6)
inpaper('classes', '3 to 6 classes')
# ---------- Theorem 2 and Table 3
def f_shell_p(F, n): return F * (n + 1) ** 2
def f_fill_p(F, n): return Fr(F * (n + 1) * (n + 2) * (2 * n + 3), 6)
def f_shell_c(F, n): return Fr(F * (9 * n * n + 15 * n + 7), 2) + 4 if n >= 1 else Fr(7 * F, 2) + 3
def f_fill_c(F, n): return Fr(F * (8 * n ** 3 + 51 * n * n + 85 * n + 42), 12) + 2 * n + 3
SHORT = {'tetrahedron': 'tetrahedron (4)', 'triangular bipyramid (J12)': 'triangular bipyramid (6)', 'octahedron': 'octahedron (8)',
         'pentagonal bipyramid (J13)': 'pentagonal bipyramid (10)', 'snub disphenoid (J84)': 'snub disphenoid (12)',
         'triaugmented triangular prism (J51)': 'triaugmented triangular prism (14)',
         'gyroelongated square bipyramid (J17)': 'gyroelongated square bipyramid (16)', 'icosahedron': 'icosahedron (20)'}
for nm in NAMES:
    c = C[nm]; F, E, V = c['F'], c['E'], c['V']
    ok(nm + ' counts 0..40 = formulas', len(c['pieces_per_whole_shell']) >= 41 and all(
        c['pieces_per_whole_shell'][n] == f_shell_p(F, n) and c['pieces_filled_build'][n] == f_fill_p(F, n)
        and c['corners_per_whole_shell'][n] == f_shell_c(F, n) and c['corners_filled_build'][n] == f_fill_c(F, n) for n in range(41)))
    # the cone, wall and ray counts of the proof (the Lean theorems), put together
    for n in range(41):
        cc_, ww, rr = Fr(4 * n ** 3 + 39 * n * n + 89 * n + 60, 6), Fr((n + 2) * (3 * n + 5), 2), n + 2
        ok(nm + ' filled assembly n=%d' % n, F * cc_ - E * ww + V * rr - 1 == f_fill_c(F, n)) if n in (0, 1, 7, 40) else None
        cs, ws = Fr(9 * n * n + 33 * n + 20, 2), 6 * n + 5
        ok(nm + ' shell assembly n=%d' % n, F * cs - E * ws + V * 2 - (1 if n == 0 else 0) == f_shell_c(F, n)) if n in (0, 1, 7, 40) else None
    ok(nm + ' recount in exact coordinates 0..8', G[nm]['recount_corners_per_whole_shell'] == c['corners_per_whole_shell'][:9]
       and G[nm]['recount_corners_cumulative'] == c['corners_filled_build'][:9])
    inpaper(nm + ' Table 3 row', '%s | %s | %s | %s | %s |' % (SHORT[nm], seq(c['pieces_per_whole_shell'], 6), seq(c['pieces_filled_build'], 6),
                                                      seq(c['corners_per_whole_shell'], 6), seq(c['corners_filled_build'], 6)))
    ok(nm + ' by shape', all(c['pieces_per_whole_shell_by_shape'][i][n] == f * (n + 1) ** 2 for i, f in enumerate(c['faces_by_shape']) for n in range(41)))
ok('by-shape faces', [C[n]['faces_by_shape'] for n in NAMES[4:7]] == [[8, 4], [2, 12], [8, 8]])
ok('Lean first terms (cone, wall, ray; filled and shell), n = 0..3',
   [(Fr(4 * n ** 3 + 39 * n * n + 89 * n + 60, 6), Fr((n + 2) * (3 * n + 5), 2), n + 2, Fr(9 * n * n + 33 * n + 20, 2), 6 * n + 5, 2) for n in range(4)]
   == [(10, 5, 2, 10, 5, 2), (32, 12, 3, 31, 11, 2), (71, 22, 4, 61, 17, 2), (131, 35, 5, 100, 23, 2)])
for s in ['F (n + 1)²', 'F (n + 1)(n + 2)(2n + 3)/6', 'F (9n² + 15n + 7)/2 + 4', '7F/2 + 3', 'F (8n³ + 51n² + 85n + 42)/12 + 2n + 3',
          'c = (4n³ + 39n² + 89n + 60)/6', 'w = (n + 2)(3n + 5)/2', 'r = n + 2', 'c = (9n² + 33n + 20)/2', 'w = 6n + 5', 'r = 2',
          'c (9n² + 15n + 5)/2 + 2r', '(n + 1)(n + 2)/2', 'n(n + 1)/2']:
    inpaper('formula', s)
ok('24 Dec formula with c = F, r = V is (c)', all(Fr(F * (9 * n * n + 15 * n + 5), 2) + 2 * (F // 2 + 2) == f_shell_c(F, n) for F in (4, 6, 8, 10, 12, 14, 16, 20) for n in range(1, 41)))
# the double-ended tetrahedron
c = C['triangular bipyramid (J12)']
ok('J12 formulas', all(c['corners_per_whole_shell'][n] == 27 * n * n + 45 * n + 25 for n in range(1, 41))
   and all(2 * c['corners_filled_build'][n] == 8 * n ** 3 + 51 * n * n + 89 * n + 48 for n in range(41))
   and all(c['pieces_per_whole_shell'][n] == 6 * (n + 1) ** 2 and c['pieces_filled_build'][n] == (n + 1) * (n + 2) * (2 * n + 3) for n in range(41)))
inpaper('J12 shell', '24, 97, 223, 403, 637, 925, … (27n² + 45n + 25 for n ≥ 1)')
inpaper('J12 filled', '24, 98, 247, 495, 866, 1384, … ((8n³ + 51n² + 89n + 48)/2)')
ok('totals to depth 3: 120, 240, 600', [C[n]['pieces_filled_build'][3] for n in ('tetrahedron', 'octahedron', 'icosahedron')] == [120, 240, 600])
inpaper('totals', '120, 240, 600')
ok('icosahedron running totals 20, 100, 280, 600', C['icosahedron']['pieces_filled_build'][:4] == [20, 100, 280, 600])
# ---------- Table 4 and the observations
T4 = {'triangular bipyramid (J12)': 'triangular bipyramid', 'pentagonal bipyramid (J13)': 'pentagonal bipyramid', 'snub disphenoid (J84)': 'snub disphenoid',
      'triaugmented triangular prism (J51)': 'triaugmented triangular prism', 'gyroelongated square bipyramid (J17)': 'gyroelongated square bipyramid'}
for nm, lab in T4.items():
    d = G[nm]['distinct_distances_per_whole_shell']; ok(nm + ' distances 0..24', len(d) == 25)
    inpaper(nm + ' Table 4 row', '%s | %s |' % (lab, seq(d, 12)))
a, b = G['triaugmented triangular prism (J51)']['distinct_distances_per_whole_shell'], G['gyroelongated square bipyramid (J17)']['distinct_distances_per_whole_shell']
diff = [n for n in range(25) if a[n] != b[n]]
ok('Observation 7', diff == [5, 8, 11, 14, 17, 20, 23] and 25 - len(diff) == 18)
inpaper('Observation 7', 'agree at 18 of the first 25 whole shells; they differ only at n = 5, 8, 11, 14, 17, 20, 23')
m = re.search(r'pentagonal bipyramid distances equal the 24 Dec dodecahedron terms at n = \[([0-9, ]+)\] and differ at n = \[([0-9, ]+)\]', CMP)
eq = [int(x) for x in m.group(1).split(',')]
ok('Observation 8', len(eq) == 17 and eq[:7] == [0, 1, 2, 3, 4, 5, 6] and 7 not in eq and 'FINAL ok' in CMP)
inpaper('Observation 8', 'for n = 0 to 6 and at 17 of the first 25 whole shells')
ok('controls against 24 Dec terms', all(('%s: distances (whole shells 0..24) equal, corners (0..40) equal, pieces (0..40) equal' % s) in CMP for s in ('tetrahedron', 'octahedron', 'icosahedron')))
log = open(STUDY + '/results/geometry.log').read(); clog = open(STUDY + '/results/counts.log').read()
ok('Observation 9 (J17: no whole multiple, |k| <= 30)', 'gyroelongated' in log and 'S = no whole multiple with |k| <= 30' in log)
ok('wall tests depths 0..6, 1060 points', clog.count('the same for each whole shell 0..6 alone') == 8 and '(1060 points)' in clog and 'd = 0..3' in clog)
inpaper('1060', '1060 points')
# ---------- Table 5 (OEIS)
ok('84 searches', len(OE) == 84)
inpaper('84', '84 searches')
T5 = {'pieces per whole shell': ['A016742', 'A033581', 'A139098', 'A033583', 'A135453', 'A144555', 'A016802', 'A195322'],
      'pieces, filled build': ['A002492', 'A055112', None, None, 'A300758', None, None, 'A188050'],
      'corners per whole shell': [None] * 8, 'corners, filled build': [None] * 8, 'distinct distances per whole shell': [None] * 8}
ROWLAB = {'pieces per whole shell': 'pieces, whole shell: F n²', 'pieces, filled build': 'pieces, filled build: F times the square pyramidal numbers',
          'corners per whole shell': 'corners, whole shell', 'corners, filled build': 'corners, filled build',
          'distinct distances per whole shell': 'distinct distances, whole shell'}
for sq, row in T5.items():
    for nm, want in zip(NAMES, row):
        for how in ('from n=0', 'n=1..7'):
            hits = [h['number'] for h in OE['%s | %s | %s' % (nm, sq, how)]['hits']]
            ok('OEIS %s | %s | %s' % (nm, sq, how), (want in hits) if want else hits == [])
    inpaper('Table 5 row ' + sq, '%s | %s |' % (ROWLAB[sq], ' | '.join(w or 'no hits' for w in row)))
ok('A001105 for 2(n+1)^2', all('A001105' in [h['number'] for h in OE['shape count 2(n+1)^2 (J51 end faces) | ' + how]['hits']] for how in ('from n=0', 'n=1..7')))
ok('control A000290', all('A000290' in [h['number'] for h in OE['control: squares A000290 | ' + how]['hits']] for how in ('from n=0', 'n=1..7')))
anum = set(re.findall(r'A\d{6}', text))
ok('every A-number in the paper is accounted for', anum == {x for r in T5.values() for x in r if x} | {'A001105', 'A000290', 'A000330'})
# ---------- every number of the status of the study
ok('study FINAL ok lines', 'FINAL ok' in log and 'FINAL ok' in clog and '0 not as expected' in log and '0 not as expected' in clog)
print('%d checks, %d failed' % (nchk, len(bad)))
print('FINAL ok' if not bad else 'FINAL FAIL')
