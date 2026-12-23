"""Trap study (23 Dec 2026). DICTO proposed that Goldberg might have placed reversible "set mistakes" in his tables, as map
makers place trap streets. This script tests, exactly, whether the discrepancies found in Goldberg Revisited Parts I-VI and the
tetrahedra paper follow one common reversible rule. It reports patterns only; it does not and cannot test intent.

Parts:
  1. The inventory of every discrepancy found in the papers (printed, correct or nearest reading, class, how found).
  2. For each: self-consistency as printed (exact counts where the cell is a count or formula), and every candidate rule:
     E exchange of two cells (or of two vertex labels), V value swap k<->m inside a formula, R digit reversal, O rotation,
     H half-swap, K complement d -> (min+max) - d, X exchange of two digit positions, N value repeated from a neighbouring cell or
     row (not reversible), S single-digit substitution, P off by one (number or symbol).
  3. Controls: (C1) every rule applied to every correct row of the formula tables (octahedra, enneahedra, decahedra): how often the
     altered row still passes the counts; (C2) the same detector on correct rows (false traps); (C3) the seed: chance that a wrong
     but consistent simple-octahedron formula is a value swap of the true one; (C4) pentahedra Table II: every exchange of two cells
     in a correct row tested exactly against the rebuilt solid (must find none) and in the discrepant rows (must find the printed
     exchanges); the printed angle-sum check under exchange; (C5) must-fail: rows with known non-swap errors, and every single-digit
     substitution of a correct row.
Input: the exact rebuild of the pentahedra (study 2026-12-05-goldberg-revisited, data/pentahedra.json), path as argv[1].
Transcriptions of the printed rows are copied from the Part IV-VI study scripts named at each table. Exact arithmetic throughout
(integers, Fractions, sympy); a non-zero symbolic difference is certified by a 50-digit evaluation. With Claude (Anthropic)."""
import re, sys, json, itertools
from fractions import Fraction as Fr
from collections import Counter, defaultdict

# ------------------------------------------------------------------ formula machinery (Goldberg's rule: digits right to left,
# triangles / degree 3 first; a parenthesised count is one entry)
def toks(s): return tuple(int(t.strip('()')) for t in re.findall(r'\(\d+\)|\d', s))
def fmt(ts):
    ts = list(ts)
    while len(ts) > 1 and ts[0] == 0: ts.pop(0)
    return ''.join(str(t) if t < 10 else f'({t})' for t in ts)
def wsum(ts): return sum((k + 3) * n for k, n in enumerate(reversed(ts)))
def face_ok(ts, n, E): return sum(ts) == n and wsum(ts) == 2 * E
def vert_ok(ts, n, E): return sum(ts) == E - n + 2 and wsum(ts) == 2 * E
def row_ok(ff, vf, n, E): return face_ok(toks(ff), n, E) and vert_ok(toks(vf), n, E)

def rule_images(ts):
    """rule -> set of distinct token tuples (leading zeros dropped), identity excluded."""
    ts = tuple(ts); out = defaultdict(set); vals = sorted(set(ts))
    for a, b in itertools.combinations(vals, 2):                                   # V: value swap a <-> b
        out['V'].add(tuple(b if t == a else a if t == b else t for t in ts))
    if len(vals) >= 2:                                                              # K: complement on the values present
        c = vals[0] + vals[-1]; out['K'].add(tuple(c - t for t in ts))
    out['R'].add(ts[::-1])                                                          # R: reversal
    for k in range(1, len(ts)): out['O'].add(ts[k:] + ts[:k])                       # O: rotations
    if len(ts) % 2 == 0 and len(ts) >= 2: out['H'].add(ts[len(ts) // 2:] + ts[:len(ts) // 2])   # H: halves exchanged
    for i, j in itertools.combinations(range(len(ts)), 2):                          # X: two digit positions exchanged
        l = list(ts); l[i], l[j] = l[j], l[i]; out['X'].add(tuple(l))
    norm = lambda t: toks(fmt(t))
    return {r: {norm(t) for t in s if norm(t) != norm(ts)} for r, s in out.items()}
def single_subs(ts):
    out = set()
    for i in range(len(ts)):
        for d in range(0, 10):
            if d != ts[i]: out.add(toks(fmt(ts[:i] + (d,) + ts[i + 1:])))
    out.discard(toks(fmt(ts))); return out
def rules_mapping(src, dst):
    """which rules map the formula src onto dst exactly"""
    s, d = toks(src), toks(dst); hit = sorted(r for r, imgs in rule_images(s).items() if d in imgs)
    if d in single_subs(s): hit.append('S')
    return hit

# ------------------------------------------------------------------ printed tables (transcriptions as in the Part IV-VI studies)
# octahedra, Goldberg 1981 Section 9 (Part IV study, scripts/table_check.py): symbol, Federico number, edges, face, vertex formula
OCTA = [('8-I/II/III', 54, 18, '2060', '(12)'), ('8-I-s', 54, 18, '2060', '(12)'), ('8-I-s-0', 74, 17, '2042', '1(10)'),
    ('8-I-1/2', 54, 18, '2060', '(12)'), ('8-IV', 52, 18, '2222', '(12)'), ('8-V', 300, 12, '8', '60'), ('8-VI', 58, 18, '440', '(12)'),
    ('8-VI-0', 287, 14, '44', '44'), ('8-VII', 236, 15, '143', '36'), ('8-VIII', 137, 16, '1052', '28'), ('8-IX', 54, 18, '2060', '(12)'),
    ('8-X', 133, 16, '1052', '109'), ('8-XI', 222, 15, '143', '117'), ('8-XII', 282, 14, '44', '44'), ('8-XIII', 233, 15, '143', '36'),
    ('8-XIV', 136, 16, '1052', '28'), ('8-XV', 80, 17, '1232', '1(10)'), ('8-XVI', 117, 16, '1214', '28'), ('8-XVII', 55, 18, '1412', '(12)'),
    ('8-XVIII', 117, 16, '1214', '28'), ('8-XIX', 58, 18, '440', '(12)'), ('8-XX', 54, 18, '2060', '(12)'), ('8-XXI', 271, 14, '125', '44'),
    ('8-XXI-1', 137, 16, '1052', '28'), ('8-XXII', 271, 14, '125', '44'), ('8-XXII-1', 137, 16, '1052', '28'), ('8-XXIII', 271, 14, '125', '44'),
    ('8-XXIII-1', 137, 16, '1052', '28'), ('8-XXIV', 66, 17, '2204', '1(10)'), ('8-XXV', 66, 17, '2204', '1(10)'), ('8-XXVI', 66, 17, '2204', '1(10)'),
    ('8-XXVII', 95, 17, '341', '1(10)'), ('8-XXVII-0', 206, 15, '224', '36'), ('8-XXVIII', 46, 18, '11213', '(12)'), ('8-XXIX', 191, 15, '1034', '36'),
    ('8-XXX', 50, 18, '3113', '(12)'), ('8-XXXI', 171, 16, '161', '28'), ('8-XXXII', 235, 15, '143', '36'), ('8-XXXIII', 215, 15, '224', '36'),
    ('8-XXXIV', 265, 14, '125', '44'), ('8-XXXV', 299, 13, '26', '52'), ('8-XXXVI', 105, 16, '2024', '28')]
# enneahedra, Goldberg 1982 Section 6 (Part V study, scripts/table_check.py): symbol, edges, face, vertex formula
ENNEA = [('9-I-1', 16, '54', '54'), ('9-I-2', 16, '54', '54'), ('9-I-3', 16, '54', '54'), ('9-II', 16, '54', '54'), ('9-II-0', 15, '36', '143'),
    ('9-III', 21, '110223', '(14)'), ('9-IV', 21, '630', '(14)'), ('9-V', 21, '4032', '(14)'), ('9-VI', 18, '333', '38'), ('9-VII', 17, '1044', '208'),
    ('9-VIII', 19, '3105', '2(10)'), ('9-IX', 19, '2133', '10(11)'), ('9-IX-0', 18, '333', '119'), ('9-X', 20, '450', '1(12)'), ('9-X-1', 18, '171', '38'),
    ('9-X-2', 16, '54', '54'), ('9-XI-1', 20, '450', '1(12)'), ('9-XI-2', 19, '270', '2(10)'), ('9-XI-0', 16, '54', '54'), ('9-XII', 19, '3024', '2(10)'),
    ('9-XII-0', 16, '54', '54'), ('9-XIII', 20, '10413', '1(12)'), ('9-XIV', 19, '513', '2(10)'), ('9-XV', 21, '10512', '(14)'), ('9-XVI', 21, '630', '(14)'),
    ('9-XVII', 19, '1242', '2(10)'), ('9-XVIII', 17, '315', '46'), ('9-XIX', 20, '3123', '1(12)'), ('9-XX', 17, '1125', '127'), ('9-XXI', 16, '135', '54'),
    ('9-XXI-1', 19, '270', '2(10)'), ('9-XXII', 17, '153', '46'), ('9-XXII-1', 19, '270', '2(10)'), ('9-XXIII', 17, '234', '46'), ('9-XXIV', 15, '36', '224'),
    ('9-XXV', 15, '36', '305'), ('9-XXVI', 17, '72', '127'), ('9-XXVII', 19, '1080', '2(10)'), ('9-XXVIII', 19, '10152', '2(10)'), ('9-XXIX', 18, '10134', '119'),
    ('9-XXX', 17, '1044', '46')]
# decahedra, Goldberg 1982 (Part VI study, lean/rows6.py): symbol, 'face-vertex', edges
DECA = [('10-I', '28-161', 16), ('10-II', '28-404', 16), ('10-III', '46-72', 17), ('10-IV', '64-145', 18), ('10-V', '64-226', 18),
    ('10-VI', '244-56', 19), ('10-VII', '244-137', 19), ('10-VIII', '244-137', 19), ('10-IX', '(10)0-48', 20), ('10-X', '541-3(10)', 21),
    ('10-XI', '640-1(14)', 23), ('10-XII', '1036-64', 18), ('10-XIII', '1036-64', 18), ('10-XIV', '1054-56', 19), ('10-XV', '1072-48', 20),
    ('10-XVI', '1090-3(10)', 21), ('10-XVII', '1153-48', 20), ('10-XVIII', '1630-(16)', 24), ('10-XIX', '1630-(16)', 24), ('10-XX', '2260-1(14)', 23),
    ('10-XXI', '3052-2(12)', 22), ('10-XXII', '3250-(16)', 24), ('10-XXIII', '10144-48', 20), ('10-XXIV', '11251-(15)', 23),
    ('10-XXV', '100054-20(10)', 20), ('10-XXVI', '104014-(16)', 24)]
# Federico 1975 Table I: the fourteen simple octahedra (all vertices of degree 3), F45-F58 (Part IV study, scripts/p4fed.py)
FED8S = {45: '20042', 46: '11213', 47: '11132', 48: '10322', 49: '4004', 50: '3113', 51: '2222', 52: '2222', 53: '2141',
         54: '2060', 55: '1412', 56: '1331', 57: '602', 58: '440'}
# Federico 1975 Table I, heptahedra F11-F44 (study 2026-12-05-goldberg-revisited, scripts/heptahedra.py): face, vertex formula
FED7 = {11: ('2032', '(10)'), 12: ('1303', '(10)'), 13: ('1222', '(10)'), 14: ('1123', '18'), 15: ('1123', '18'), 16: ('1042', '18'),
    17: ('1024', '107'), 18: ('1024', '26'), 19: ('1006', '1006'), 20: ('331', '(10)'), 21: ('313', '18'), 22: ('313', '18'), 23: ('250', '(10)'),
    24: ('232', '18'), 25: ('232', '18'), 26: ('214', '26'), 27: ('214', '26'), 28: ('151', '18'), 29: ('133', '107'), 30: ('133', '26'),
    31: ('133', '26'), 32: ('133', '26'), 33: ('133', '26'), 34: ('115', '115'), 35: ('115', '34'), 36: ('52', '26'), 37: ('52', '26'),
    38: ('34', '115'), 39: ('34', '34'), 40: ('34', '34'), 41: ('34', '34'), 42: ('34', '34'), 43: ('16', '123'), 44: ('16', '42')}
def fed7_edges(F): return wsum(toks(FED7[F][0])) // 2
# heptahedra, Goldberg 1978 table (Part III study, data/table.json): symbol, Federico number, edges as printed
HEPTA = [('7-I..7-IX (9 rows)', 23, 15)] * 9 + [('7-I-s..7-IX-s (5 rows)', 23, 15)] * 5 + [('7-II-s-0', 24, 14), ('7-III-s-0', 24, 14),
    ('7-IX-s-0', 24, 14), ('7-X', 20, 15), ('7-X-0', 22, 14), ('7-XI', 11, 15), ('7-XII', 23, 15), ('7-XII-0', 30, 13), ('7-XIII', 36, 13),
    ('7-XIII-0', 44, 11), ('7-XIV', 18, 13), ('7-XIV-0', 44, 11), ('7-XV', 22, 14), ('7-XV-0', 44, 11), ('7-XVI', 12, 15), ('7-XVII', 12, 15),
    ('7-XVIII', 18, 13), ('7-XVIII-0', 44, 11), ('7-XIX', 13, 15), ('7-XX', 23, 15), ('7-XX-0', 30, 13), ('7-XXI', 23, 15), ('7-XXII', 20, 15),
    ('7-XXII-0', 28, 14), ('7-XXIII', 29, 13), ('7-XXIV', 43, 11), ('7-XXV', 30, 14), ('7-XXVI', 25, 15), ('7-XXVII', 42, 12), ('7-XXVII-1', 28, 14),
    ('7-XXVIII', 42, 12), ('7-XXVIII-1', 28, 14), ('7-XXIX', 42, 12), ('7-XXIX-1', 28, 14), ('7-XXX', 11, 15), ('7-XXXI', 11, 15), ('7-XXXII', 18, 13),
    ('7-XXXIII', 22, 14), ('7-XXXIV', 36, 13), ('7-XXXIV-1', 36, 13), ('7-XXXIV-2', 36, 13), ('7-XXXV', 40, 12)]

# ------------------------------------------------------------------ 1. the inventory
# kind: 'cells' (tuple of cells, printed vs correct), 'formula' (face-vertex string), 'count', 'text'
# mech_given: the mechanism the source paper states (checked below where it is a string rule)
INV = [
 # Part I, pentahedra (Goldberg 1972 Table II parts 1-2, 1974 part 3); Part I Table 3. Found by exact rebuild, cell by cell.
 dict(id='P1', paper='I', table='Pentahedra T.II 1972', row='5-I', field='angle CA', kind='cells', printed=('beta',), correct=('gamma',), cls='A',
      neighbours={'angle AB (same row)': 'beta'}),
 dict(id='P2', paper='I', table='Pentahedra T.II 1972', row='5-II-1', field='angles DE, EF', kind='cells', printed=('pi-gamma', 'gamma'), correct=('gamma', 'pi-gamma'), cls='A'),
 dict(id='P3', paper='I', table='Pentahedra T.II 1972', row='5-II-1', field='lengths DE, FD', kind='cells', printed=('b', 'c'), correct=('c', 'b'), cls='B'),
 dict(id='P4', paper='I', table='Pentahedra T.II 1972', row='5-II-0', field='angles DE, EF', kind='cells', printed=('pi-gamma', 'gamma'), correct=('gamma', 'pi-gamma'), cls='A',
      inherited='P2', neighbours={'5-II-1 (row above), same cells': ('pi-gamma', 'gamma')}),
 dict(id='P5', paper='I', table='Pentahedra T.II 1972', row='5-II-0', field='lengths DE, FD', kind='cells', printed=('b', 'c'), correct=('c', 'b'), cls='B',
      inherited='P3', neighbours={'5-II-1 (row above), same cells': ('b', 'c')}),
 dict(id='P6', paper='I', table='Pentahedra T.II 1972', row='5-III', field='angles BC, DA', kind='cells', printed=('pi/4-alpha', 'pi/4+alpha'), correct=('pi/4+alpha', 'pi/4-alpha'), cls='B'),
 dict(id='P7', paper='I', table='Pentahedra T.II 1972', row='5-VI-1', field='lengths DE, EF, FD', kind='cells', printed=('sqrt(3)/2', '1', 'sqrt(2)/2'),
      correct=('sqrt(a^2+1/2)', 'sqrt(1+4a^2)', 'sqrt(a^2+1/2)'), cls='B', neighbours={'lengths AB, BC (same row)': ('sqrt(3)/2', '1')},
      note='printed values hold only at special members (EF, FD at a = 0; DE at a = +-1/2)'),
 dict(id='P8', paper='I', table='Pentahedra T.II 1972', row='5-VI-0', field='lengths AB, CA, EF', kind='cells', printed=('3/2', '3/2', '2'),
      correct=('sqrt(3)/2', 'sqrt(3)/2', 'sqrt(2)'), cls='C', note='radical sign absent in our copy'),
 dict(id='P9', paper='I', table='Pentahedra T.II 1972', row='5-VI-0', field='lengths DE, FD', kind='cells', printed=('6/2', '6/2'), correct=('sqrt(3)/2', 'sqrt(3)/2'), cls='B'),
 dict(id='P10', paper='I', table='Pentahedra T.II 1972', row='5-VIII-1', field='angles AB, FD', kind='cells', printed=('pi/2', 'pi/2'), correct=('theta', 'pi-theta'), cls='B',
      note='the printed angle row is the computed one with vertex labels B<->C and E<->F exchanged (alpha read as pi - theta): 5 Dec study, finding on 5-VIII', relabel=True),
 dict(id='P11', paper='I', table='Pentahedra T.II 1972', row='5-VIII-0', field='angles AB, FD', kind='cells', printed=('pi/2', 'pi/2'), correct=('theta', 'pi-theta'), cls='B',
      inherited='P10', relabel=True),
 dict(id='P12', paper='I', table='Pentahedra T.II 1974 (part 3)', row='5-XII', field='lengths DE, EF', kind='cells', printed=('b', 'c'), correct=('c', 'b'), cls='B'),
 dict(id='P13', paper='I', table='Pentahedra T.II 1972', row='5-VIII-0', field='angle sum', kind='cells', printed=('48pi/12',), correct=('45pi/12',), cls='A',
      neighbours={'5-VIII-1 (row above), angle sum': '48pi/12'}),
 # Tetrahedra paper (Goldberg 1974, Tables I and II); its Table 2. Found by exact rebuild.
 dict(id='T1', paper='Tet', table='Tetrahedra T.I 1974', row='Sommerville No. 4', field='angle sum', kind='cells', printed=('420',), correct=('465',), cls='A',
      neighbours={'No. 3 (row above)': '420', 'No. 1': '420'}),
 dict(id='T2', paper='Tet', table='Tetrahedra T.II 1974', row='third family', field='angle sum', kind='cells', printed=('7pi/3-alpha',), correct=('8pi/3-alpha',), cls='A',
      neighbours={'first and second families, sum': '7pi/3'}, note='the leading term 7pi/3 of the two rows above, with the -alpha of this row'),
 dict(id='T3', paper='Tet', table='Tetrahedra T.I 1974', row='T2 (Baumgartner)', field='angles AD, BD', kind='cells', printed=('90-phi', '90+phi'), correct=('90+phi', '90-phi'), cls='C',
      note='the value of sin phi is cut in our copy'),
 dict(id='T4', paper='Tet', table='Tetrahedra T.I 1974', row='header over No. 4', field='"(Not in HILL)"', kind='text', printed='Not in Hill', correct='Hill 1895 Art. 9 (MABD)', cls='A'),
 # Part II, hexahedra (Goldberg 1977). Table: one caption. Found by exact rebuild.
 dict(id='H1', paper='II', table='Hexahedra 1977 table', row='6-XIV', field='edges', kind='count', printed=12, correct=11, cls='B',
      neighbours={'6-XIII (row before; identical caption)': 12}),
 # Part III, heptahedra (Goldberg 1978). Two captions. Found by exact rebuild and Federico's Table I.
 dict(id='S1', paper='III', table='Heptahedra 1978 table', row='7-XXV', field='edges (F30 printed, right)', kind='count', printed=14, correct=13, cls='A',
      neighbours={'7-XXIV printed': 11, '7-XXVI printed': 15}),
 dict(id='S2', paper='III', table='Heptahedra 1978 table', row='7-XXVI', field='Federico number and edges', kind='formula7', printed=(25, 15), correct=(22, 14), cls='A',
      neighbours={'7-XXV printed': (30, 14), '7-XXVII printed': (42, 12)}),
 # Part IV, octahedra (Goldberg 1981). Found by exact rebuild (7-XXXVI) and by exact search (8-XXX, 8-XXXVI unresolved).
 dict(id='O1', paper='IV', table='Octahedra 1981 (Section 5 row)', row='7-XXXVI', field='vertex formula', kind='formula', n=7, E=13, printed='52-36', correct='52-26', cls='A',
      neighbours={'its own Federico number, printed F36': '36'}),
 dict(id='O2', paper='IV', table='Octahedra 1981 table', row='8-XXX', field='formula, Federico number', kind='formula', n=8, E=18, printed='3113-(12)', correct='1331-(12)', cls='open',
      note='not shown to be an error: no solid with 3113-(12) found as a quarter of the prism; 1331-(12) (F56) is a quarter (nearest real reading)', F=(50, 56)),
 dict(id='O3', paper='IV', table='Octahedra 1981 table', row='8-XXXVI', field='formula', kind='formula', n=8, E=16, printed='2024-28', correct=None, cls='open',
      note='not shown to be an error; no reading found'),
 # Part VI, decahedra (Goldberg 1982). Found by the counts every polyhedron obeys (kernel-checked in Part VI).
 dict(id='D1', paper='VI', table='Decahedra 1982 table', row='10-X', field='face formula', kind='formula', n=10, E=21, printed='541-3(10)', correct=None, cls='A',
      note='no polyhedron; the correct face formula is not known'),
 dict(id='D2', paper='VI', table='Decahedra 1982 table', row='10-XXIV', field='vertex formula', kind='formula', n=10, E=23, printed='11251-(15)', correct='11251-1(14)', cls='A'),
 dict(id='D3', paper='VI', table='Decahedra 1982 text', row='Lockenhoff-Hellner 18-hedron', field='vertex formula', kind='formula', n=18, E=48, printed='6000(12)0-32', correct='6000(12)0-(32)', cls='A',
      note='parentheses: 32 read by his rule is 3 of degree 4 and 2 of degree 3'),
]
TEXT = [  # statements of the text (not table cells); listed for completeness, mechanism by inspection
 ('II', '1977 Sec. 3', 'the cuts "shown as 6-III-1 and 6-III-2", "6-III-3 and 6-III-4"; the table has 6-III-1 and 6-III-0', 'A', '-'),
 ('II', '1977 Sec. 4', 'the three-part division "shown as 6-VI", the four-part "in 6-X": the symbols exchanged', 'A', 'E (exchange of two symbols)'),
 ('II', '1977 Sec. 4', '"face diagonals" for "edges"', 'B', 'word substitution'),
 ('II', '1977 Sec. 6', 'vertex list of the 1/24 of the truncated octahedron misses the edge midpoints', 'B', 'omission'),
 ('II', '1977 Sec. 7', 'cap height one-third for one-quarter', 'B', 'value substitution'),
 ('II', '1977 Sec. 10', '"5-III" for the special 5-IV', 'B', 'symbol substitution'),
 ('IV', '1981 Sec. 5', '8-XI "one-half of the ten-of-diamonds"; the table and the solid give 1/4', 'A', 'value substitution'),
 ('IV', '1981', '16-I with six hexagons; four (his own 1979 table)', 'A', 'value substitution'),
 ('IV', '1981 Sec. 2', '8-I-2-0 named as an octahedron; it is a heptahedron', 'B', '-'),
 ('IV', '1981 Secs. 4, 6', '8-VI-0 names two solids', 'A', 'symbol reused'),
 ('IV', '1981', '8-V called equilateral; isosceles', 'B', 'word'),
 ('IV', '1981 abstract', '"at least 49" types; 51 symbols (count not settled)', 'open', '-'),
 ('V', '1982 Sec. 3', '"9-XIX" for 9-XVIII', 'A', 'P (neighbouring symbol)'),
 ('V', '1982 Sec. 5', '"30 different polyhedron formulas" for 31', 'A', 'P (off by one)'),
 ('V', '1982 table', '"Parallelogram honeycomb" derived from 12-II (the rectangular cell; parallelogram is 12-VII)', 'A', 'name'),
 ('VI', '1982', '"10-XXV, 11 251-(15)" for 10-XXIV', 'A', 'P (neighbouring symbol)'),
 ('VI', '1982', '"Four 7-XXXIX" for 7-XXIX', 'A', 'symbol (one X too many)'),
 ('VI', '1982 table', '10-II from "two opposite-hand 7-XIII": impossible', 'B', '-'),
 ('VI', '1982', 'halves of 66-92 called "10-XX"; the table makes them 10-XIV', 'A', 'symbol substitution'),
 ('Tet', '1974', 'header "(Not in HILL)" over No. 4 (also T4 above)', 'A', '-'),
]

# ------------------------------------------------------------------ 2. per-discrepancy tests
def is_exchange(p, c):
    if len(p) != len(c) or len(p) < 2: return False
    diff = [i for i in range(len(p)) if p[i] != c[i]]
    return len(diff) == 2 and p[diff[0]] == c[diff[1]] and p[diff[1]] == c[diff[0]]
def copies(item):
    hits = []
    for where, v in item.get('neighbours', {}).items():
        pv = item['printed']
        if v == pv or (isinstance(pv, tuple) and (v == pv or (isinstance(v, str) and v in pv) or
                       (isinstance(v, tuple) and all(x in pv for x in v)))) or (isinstance(pv, str) and isinstance(v, str) and v in pv):
            hits.append(where)
        elif isinstance(pv, tuple) and len(pv) == 1 and isinstance(pv[0], str) and isinstance(v, str) and pv[0].startswith(v):
            hits.append(where)
    return hits
def roman(s):
    vals = {'I': 1, 'V': 5, 'X': 10, 'L': 50}; t = 0
    for i, ch in enumerate(s):
        v = vals[ch]; t += -v if i + 1 < len(s) and vals[s[i + 1]] > v else v
    return t

out = []; P = out.append
P('# Goldberg tables: trap study, exact results (23 Dec 2026)\n')
P('Rules tested: E exchange of two cells (or of two vertex labels), V value swap k<->m in a formula, K complement on the values present, '
  'R reversal, O rotation, H halves exchanged, X two digit positions exchanged, N value repeated from a neighbouring cell or row '
  '(not reversible), S one digit substituted, P off by one. Reversible rules: E, V, K, R, O, H, X.\n')
P('## 1-2. Every table discrepancy, tested\n')
P('| id | Part | table | row | field | printed | correct / nearest | class | consistent as printed | rules that map printed to correct |')
P('|---|---|---|---|---|---|---|---|---|---|')
mech = {}
for it in INV:
    rules = []; consistent = ''
    if it['kind'] == 'cells':
        if is_exchange(it['printed'], it['correct']): rules.append('E')
        if it.get('relabel'): rules.append('E (vertex labels B<->C, E<->F; Part I)')
        if copies(it): rules.append('N (' + '; '.join(copies(it)) + ')')
        consistent = {'A': 'no (contradicts his own cells)', 'B': 'yes, within the printed table; impossible for the solid', 'C': 'print unclear'}[it['cls']]
    elif it['kind'] == 'count':
        if copies(it): rules.append('N (' + '; '.join(copies(it)) + ')')
        if abs(it['printed'] - it['correct']) == 1: rules.append('P (+1)' if it['printed'] > it['correct'] else 'P (-1)')
        if it['id'] == 'S1':
            consistent = f"no: printed F30 has {fed7_edges(30)} edges in Federico's table"
        else:
            consistent = 'yes, within the printed table (fraction and name consistent); impossible for the solid'
    elif it['kind'] == 'formula7':
        (Fp, Ep), (Fc, Ec) = it['printed'], it['correct']
        consistent = f"no: F{Fp} has {fed7_edges(Fp)} edges, printed {Ep}"
        fp, fc = FED7[Fp][0], FED7[Fc][0]
        r = rules_mapping(fp, fc); rules += [f'{x} on face formula {fp}->{fc}' for x in r]
        if copies(it): rules.append('N')
        if Ep - Ec == 1: rules.append('P (+1 on edges)')
        if abs(Fp - Fc) == 1: rules.append('P (Federico number)')
    elif it['kind'] == 'formula':
        a, b = it['printed'].split('-'); c = it['correct']
        ok = row_ok(a, b, it['n'], it['E']); consistent = 'yes (faces, 2E, Euler, degrees)' if ok else 'no (fails the counts)'
        if it['id'] == 'O2': consistent += f"; Federico F50 = {FED8S[50]}-(12) agrees"
        if it['id'] == 'O3': consistent += '; Federico F105 = 2024-28 agrees'
        if c:
            ca, cb = c.split('-')
            for part, (s, d) in (('face', (a, ca)), ('vertex', (b, cb))):
                if s != d: rules += [f'{x} on {part} {s}->{d}' for x in rules_mapping(s, d)]
            if copies(it): rules.append('N (' + '; '.join(copies(it)) + ')')
        else:
            # no known correct value: list every rule image that passes the counts
            for part, s in (('face', a), ('vertex', b)):
                imgs = rule_images(toks(s))
                for r, S in sorted(imgs.items()):
                    for t in sorted(S):
                        ff, vf = (fmt(t), b) if part == 'face' else (a, fmt(t))
                        if row_ok(ff, vf, it['n'], it['E']): rules.append(f'{r}: {ff}-{vf} passes the counts')
            if not rules: rules.append('none (no rule image of either formula passes the counts)')
    if it['kind'] == 'formula' and it['correct'] is None and it['id'] == 'D1':
        # smallest repairs of 10-X: every one- and two-digit change of the face formula that passes
        s = toks('541'); one = [fmt(t) for t in single_subs(s) if row_ok(fmt(t), '3(10)', 10, 21)]
        two = sorted({fmt(u) for t in single_subs(s) for u in single_subs(t) if row_ok(fmt(u), '3(10)', 10, 21)
                      and len(fmt(u)) == 3})
        it['note'] += f'; one-digit changes that pass: {one or "none"}; two-digit changes (three digits kept) that pass: {two}'
    mech[it['id']] = rules
    inh = f" (inherited from {it['inherited']})" if it.get('inherited') else ''
    P(f"| {it['id']} | {it['paper']} | {it['table']} | {it['row']} | {it['field']} | {it['printed']} | {it['correct']} | {it['cls']}{inh} | "
      f"{consistent} | {', '.join(rules) or 'none'} |")
P('')
for it in INV:
    if it.get('note'): P(f"- {it['id']}: {it['note']}.")
P('\nText statements (not table cells), for completeness:\n')
P('| Part | where | statement | class | mechanism |'); P('|---|---|---|---|---|')
for t in TEXT: P('| ' + ' | '.join(t) + ' |')
# symbol off-by-one checks of the text items, exact
for a, b in (('XIX', 'XVIII'), ('XXV', 'XXIV'), ('XXXIX', 'XXIX'), ('XX', 'XIV')):
    P(f'- symbol check: {a} = {roman(a)}, {b} = {roman(b)}, difference {roman(a) - roman(b)}')

# tally (independent events: inherited rows merged)
P('\n### Tally of table discrepancies by mechanism (independent events; P4, P5, P11 are inherited copies of P2, P3, P10)\n')
indep = [it for it in INV if not it.get('inherited') and it['kind'] != 'text' and it['cls'] != 'open']
cat = {}
for it in indep:
    m = mech[it['id']]
    if any(x.startswith('E') for x in m): k = 'E exchange (reversible)'
    elif any(x.startswith(('V', 'K', 'R', 'O', 'H', 'X')) for x in m): k = 'other reversible rule'
    elif any(x.startswith('N') for x in m): k = 'N value from a neighbour (not reversible)'
    elif it['cls'] == 'C' or it['id'] == 'D3': k = 'print (radical or parentheses)'
    else: k = 'other (substitution, arithmetic, construction)'
    cat.setdefault(k, []).append(f"{it['id']} ({it['table']})")
for k, v in cat.items(): P(f'- {k}: {len(v)}: ' + ', '.join(v))
P(f'- unresolved rows (not counted): O2 8-XXX, O3 8-XXXVI')
P(f'- total independent table discrepancies: {len(indep)}')
tables_E = sorted({it['table'] for it in indep if any(x.startswith('E') for x in mech[it['id']])})
P(f'- tables with an exchange: {len(tables_E)}: {tables_E}')

# positions
P('\n### Where they fall (independent table discrepancies per table)\n')
pos = Counter(it['table'] for it in indep)
rows_per = {'Pentahedra T.II 1972': 13, 'Pentahedra T.II 1974 (part 3)': 6, 'Tetrahedra T.I 1974': 5, 'Tetrahedra T.II 1974': 3,
            'Hexahedra 1977 table': 28, 'Heptahedra 1978 table': 56, 'Octahedra 1981 (Section 5 row)': 1, 'Decahedra 1982 table': 26,
            'Decahedra 1982 text': 1}
for t, n in sorted(pos.items()):
    rws = sorted({it['row'] for it in indep if it['table'] == t})
    P(f'- {t}: {n} in rows {rws} (rows in the table: {rows_per.get(t, "?")})')
P('- Enneahedra 1982 table: 0 (41 rows)')

# ------------------------------------------------------------------ 3. controls
P('\n## 3. Controls\n')
P('### C1. Every rule on every correct row of the formula tables: share of altered rows that still pass the counts\n')
tables = {
  'octahedra (8 faces)': [(ff, vf, 8, E) for s, F, E, ff, vf in OCTA if s not in ('8-XXX', '8-XXXVI')],
  'enneahedra (9 faces)': [(ff, vf, 9, E) for s, E, ff, vf in ENNEA],
  'decahedra (10 faces)': [(r.split('-')[0], r.split('-')[1], 10, E) for s, r, E in DECA if s not in ('10-X', '10-XXIV')]}
P('Distinct printed rows only (duplicates counted once). "pass" = faces, 2E = sides, Euler, 2E = degrees all hold.\n')
P('| table | rows | rule | altered rows | pass | share |'); P('|---|---|---|---|---|---|')
flag_rows = defaultdict(set); totals = defaultdict(lambda: [0, 0])
for name, rows in tables.items():
    rows = sorted(set(rows)); cnt = defaultdict(lambda: [0, 0])
    for ff, vf, n, E in rows:
        assert row_ok(ff, vf, n, E), (name, ff, vf)
        for part in ('face', 'vertex'):
            s = toks(ff if part == 'face' else vf)
            for r, S in rule_images(s).items():
                for t in S:
                    a, b = (fmt(t), vf) if part == 'face' else (ff, fmt(t))
                    ok = row_ok(a, b, n, E); cnt[r][0] += 1; cnt[r][1] += ok
                    if ok and r in 'VKRHOX': flag_rows[name].add((ff, vf, E, r, a + '-' + b))
            for t in single_subs(s):
                a, b = (fmt(t), vf) if part == 'face' else (ff, fmt(t))
                ok = row_ok(a, b, n, E); cnt['S'][0] += 1; cnt['S'][1] += ok
    for r in ('V', 'K', 'R', 'O', 'H', 'X', 'S'):
        m, k = cnt[r]; totals[r][0] += m; totals[r][1] += k
        P(f'| {name} | {len(rows)} | {r} | {m} | {k} | {Fr(k, m) if m else "-"} |')
for r in ('V', 'K', 'R', 'O', 'H', 'X', 'S'):
    m, k = totals[r]; P(f'| all three | | {r} | {m} | {k} | {Fr(k, m)} = {float(Fr(k, m)):.3f} |')

P('\n### C2. The same detector on correct rows (must not find traps)\n')
P('A correct row is "flagged" when some reversible rule turns it into another row that also passes the counts, i.e. the counts alone '
  'cannot tell the row from its altered reading. Flagged rows are not traps; they measure how little the counts can see.\n')
for name, rows in tables.items():
    rows = sorted(set(rows)); fl = {(a, b, E) for a, b, E, r, x in flag_rows[name]}
    P(f'- {name}: {len(fl)} of {len(rows)} distinct correct rows flagged')
    for a, b, E, r, x in sorted(flag_rows[name])[:60]: P(f'    - {a}-{b} ({E} edges) --{r}--> {x}')
P('- None of these flagged readings is claimed to be a real solid; only the seed (O2) was tested geometrically (Part IV search).')

P('\n### C3. The seed (8-XXX): chance of a consistent value-swap by accident\n')
simple = sorted(set(FED8S.values()))
P(f"Federico's simple octahedra (all vertices of degree 3, 18 edges): {len(FED8S)} types, {len(simple)} distinct face formulas: {simple}")
assert all(face_ok(toks(f), 8, 18) for f in simple)
partners = {}
for f in simple:
    imgs = rule_images(toks(f)); partners[f] = sorted({fmt(t) for t in imgs.get('V', set()) if fmt(t) in simple}
                                                      | {g for g in simple if toks(f) in rule_images(toks(g)).get('V', set())})
    P(f'- {f}: value-swap partners among them: {partners[f]}')
pairs = len({frozenset((f, g)) for f, v in partners.items() for g in v})
tot = len(simple) * (len(simple) - 1) // 2
P(f'- unordered pairs of distinct simple formulas: {tot}; pairs related by a value swap: {pairs}; share {Fr(pairs, tot)}')
P(f'- for the true quarter 1331: of the {len(simple) - 1} other consistent formulas a wrong one could be, '
  f'{len(partners["1331"])} is its value swap: chance {Fr(len(partners["1331"]), len(simple) - 1)} by accident')
P('- every one of the other consistent formulas (3113 included) passes all the checks a reader of the table could make; the swap reading '
  'is singled out only by the geometric search of Part IV.')
P('- the twin unresolved row 8-XXXVI (2024-28): rule images passing the counts: ' + ', '.join(m for m in mech['O3'])
  + '; the reading 242-28 is not among the cells of 16-I met in the Part IV search (Part IV study, results/exact_xxx_xxxvi_hypotheses_2026-12-23.txt), so no reversible reading of 8-XXXVI is a known quarter of 16-I')

P('\n### C4. Pentahedra Table II: exchanges tested exactly against the rebuilt solids\n')
import sympy as sp, mpmath
mpmath.mp.dps = 50
D = json.load(open(sys.argv[1]))
def val(expr, syms):
    e = sp.sympify(expr.replace('^', '**'), locals={k: sp.Symbol(k) for k in ['beta', 'gamma', 'alpha', 'xi', 'eta', 'theta', 'phi', 'pi', 'a', 'b', 'c', 'd', 'u', 's', 'f', 'g', 'h', 'k', 'e', 'r']})
    e = e.subs(sp.Symbol('pi'), sp.pi)
    for _ in range(3): e = e.subs(syms)
    return e
def same(x, y, angle):
    if angle: d = sp.expand_trig(sp.cos(x)) - sp.expand_trig(sp.cos(y))
    else: d = x**2 - y**2
    if sp.simplify(d) == 0: return True
    v = abs(complex(sp.N(d, 50)))
    assert v > 1e-30, ('undecided', x, y)
    return False
def asd(x): return x if isinstance(x, dict) else eval(x)
summary = []; sum_ok = 0; sum_tot = 0
for key, ent in D.items():
    if not isinstance(ent, dict) or 'table_check' not in ent: continue
    tc = ent['table_check'][0]
    basis = {sp.Symbol(k): sp.sympify(v) for k, v in asd(tc['basis']).items()}
    sa = {sp.Symbol(k): sp.sympify(v) for k, v in asd(tc['symbols_angles']).items()}
    sl = {sp.Symbol(k): sp.sympify(v) for k, v in asd(tc['symbols_lengths']).items()}
    rows = tc['rows']; nd = int(tc['n_differ'])
    for kind, pk, ok_, vk in (('angle', 'printed_angle', 'angle_ours', 'angle_verdict'), ('length', 'printed_length', 'length_ours', 'length_verdict')):
        syms = {**sa, **basis} if kind == 'angle' else {**sl}
        cells = [(r['edge'], r[pk], r[ok_], r[vk]) for r in rows if r[pk] not in (None, '', '-', 'None')]
        try:
            pv = [val(p, syms) for _, p, _, _ in cells]; ov = [sp.sympify(o).subs(basis) for _, _, o, _ in cells]
        except Exception as ex:
            summary.append((key, kind, 'skipped: ' + str(ex)[:60])); continue
        found = []; npairs = 0
        for i, j in itertools.combinations(range(len(cells)), 2):
            if same(pv[i], pv[j], kind == 'angle'): continue      # equal values: an exchange changes nothing
            npairs += 1
            if kind == 'angle':
                s2 = list(pv); s2[i], s2[j] = s2[j], s2[i]; sum_tot += 1; sum_ok += sp.simplify(sum(s2) - sum(pv)) == 0
            if same(pv[j], ov[i], kind == 'angle') and same(pv[i], ov[j], kind == 'angle'):
                found.append(f'{cells[i][0]}<->{cells[j][0]}')
        differ = [c[0] for c in cells if c[3].startswith('DIFFERS')]
        summary.append((key, kind, f'{npairs} exchangeable pairs; cells differing as printed: {differ or "none"}; exchanges that give the solid: {found or "none"}'))
P('| entry | cells | result |'); P('|---|---|---|')
for k, kind, s in summary: P(f'| {k} | {kind} | {s} |')
P(f'\nThe angle-sum check (the one arithmetic check printed in the table) is a sum over the row, so it is unchanged by every exchange: '
  f'{sum_ok} of {sum_tot} exchangeable angle pairs pass it (computed exactly; share {Fr(sum_ok, sum_tot)}).')
P('\n#### C4b. 5-VIII: the printed angle row against the solid with vertex labels B<->C and E<->F exchanged (alpha read as pi - theta, theta = the angle at AB)\n')
sig = {'A': 'A', 'B': 'C', 'C': 'B', 'D': 'D', 'E': 'F', 'F': 'E'}
for key in ('5-VIII-1', '5-VIII-0'):
    tc = D[key]['table_check'][0]; rows = tc['rows']
    basis = {sp.Symbol(k): sp.sympify(v) for k, v in asd(tc['basis']).items()}
    bad = lambda x: x in (None, '', '-', 'None')
    rows = [r for r in rows if not bad(r['angle_ours']) and not bad(r['printed_angle'])]
    ours = {frozenset(r['edge']): sp.sympify(r['angle_ours']).subs(basis) for r in rows}
    theta = ours[frozenset('AB')]
    syms = {sp.Symbol('alpha'): sp.pi - theta, sp.Symbol('beta'): sp.sympify(asd(tc['symbols_angles'])['beta']).subs(basis)}
    res = []
    for r in rows:
        e = r['edge']; tgt = ours.get(frozenset(sig[e[0]] + sig[e[1]]))
        if tgt is None: res.append((e + ' (image not an edge with an angle)', False)); continue
        res.append((e, same(val(r['printed_angle'], syms), tgt, True)))
    P(f"- {key}: printed cell XY equals the solid's angle at sigma(X)sigma(Y) for {sum(ok for _, ok in res)} of {len(res)} edges"
      + ('' if all(ok for _, ok in res) else f" (fails at {[e for e, ok in res if not ok]})"))

P('\n### C5. Must-fail controls\n')
for iid in ('O1', 'D1', 'D2', 'D3', 'S2'):
    P(f'- {iid}: reversible rules that map printed to correct: ' + (', '.join(x for x in mech[iid] if x[0] in 'EVKROHX' and 'passes' not in x) or 'none'))
for name, rows in tables.items():
    rows = sorted(set(rows)); n_sub = n_expl = 0
    for ff, vf, n, E in rows:
        s = toks(ff); V = rule_images(s)
        allrev = set().union(*[V[r] for r in V if r in 'VKRHOX'])
        for t in single_subs(s):
            n_sub += 1; n_expl += t in allrev
    P(f'- {name}: single-digit substitutions of correct face formulas that some reversible rule would also produce: {n_expl} of {n_sub} ({Fr(n_expl, n_sub)})')
P('- the seed rule V (value swap) on the other formula discrepancies: ' + '; '.join(f"{i}: {'yes' if any(x.startswith('V') for x in mech[i]) else 'no'}" for i in ('O1', 'O3', 'D1', 'D2', 'D3', 'S2')))
P('\n## 4. Addition (23 Dec 2026): DICTO\'s note and the inside-out picture\n')
P('DICTO notes, in his words: "I made exactly that order of error recently, 3113-1331; it may hint at his ability to mentally turn '
  'things inside out." Checked exactly here, for what the slip does to a formula:')
def side_map(s, m):
    c = {k + 3: n for k, n in enumerate(reversed(toks(s)))}; d = Counter()
    for k, n in c.items(): d[m(k)] += n
    return fmt(tuple(d.get(k, 0) for k in range(max(d), 2, -1)))
a = side_map('3113', lambda k: 9 - k); b = side_map('3113', lambda k: {3: 4, 4: 3, 5: 6, 6: 5}[k])
P(f'- k <-> 9 - k on side counts (triangles with hexagons, quadrilaterals with pentagons) turns 3113 into {a}: unchanged.')
P(f'- triangles with quadrilaterals and pentagons with hexagons turns 3113 into {b}; with (12) it passes the counts: {row_ok(b, "(12)", 8, 18)}; '
  f'it is the same as the value swap 3 <-> 1 and the halves exchanged (rules V, H above).')
P('- So the slip keeps the row balanced and passes every count; it is evidence that the slip is a natural one for a visualiser, '
  'not proof of how the row of 8-XXX arose.')
P('- 8-XXXVI through the same picture (complement readings, parts of the parents\' duals, the other side of every cut): '
  'results/inside_out_xxxvi.md.')

P('\nFINAL ok')
open(sys.argv[2] if len(sys.argv) > 2 else 'traps.md', 'w').write('\n'.join(out) + '\n')
print('\n'.join(out))
