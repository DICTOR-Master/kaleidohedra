"""Goldberg 1981, "On the space-filling octahedra" (Geom. Dedicata 10, 323-335), Section 9 table, transcribed (14 Dec 2026; with
Claude (Anthropic)): symbol, Federico number, edges, face formula, vertex formula, as printed. Checks on the printed numbers alone:
8 faces; 2E = sum of face sides; vertices = E - 6 (Euler, as Goldberg notes); 2E = sum of vertex degrees. Digits read right to left
(triangles / degree 3 first); '(12)' and '(10)' are one entry, as Goldberg explains. FINAL ok iff every row is consistent."""
import re
T = [('8-I, 8-II, 8-III', 54, 18, '2060', '(12)'), ('8-I-s, 8-II-s, 8-III-s', 54, 18, '2060', '(12)'),
     ('8-I-s-0, 8-II-s-0, 8-III-s-0', 74, 17, '2042', '1(10)'), ('8-I-1, 8-I-2', 54, 18, '2060', '(12)'), ('8-IV', 52, 18, '2222', '(12)'),
     ('8-V', 300, 12, '8', '60'), ('8-VI', 58, 18, '440', '(12)'), ('8-VI-0', 287, 14, '44', '44'), ('8-VII-1, -2, -3', 236, 15, '143', '36'),
     ('8-VIII', 137, 16, '1052', '28'), ('8-IX', 54, 18, '2060', '(12)'), ('8-X', 133, 16, '1052', '109'), ('8-XI', 222, 15, '143', '117'),
     ('8-XII', 282, 14, '44', '44'), ('8-XIII', 233, 15, '143', '36'), ('8-XIV', 136, 16, '1052', '28'), ('8-XV', 80, 17, '1232', '1(10)'),
     ('8-XVI', 117, 16, '1214', '28'), ('8-XVII', 55, 18, '1412', '(12)'), ('8-XVIII', 117, 16, '1214', '28'), ('8-XIX', 58, 18, '440', '(12)'),
     ('8-XX', 54, 18, '2060', '(12)'), ('8-XXI', 271, 14, '125', '44'), ('8-XXI-1', 137, 16, '1052', '28'), ('8-XXII', 271, 14, '125', '44'),
     ('8-XXII-1', 137, 16, '1052', '28'), ('8-XXIII', 271, 14, '125', '44'), ('8-XXIII-1', 137, 16, '1052', '28'), ('8-XXIV', 66, 17, '2204', '1(10)'),
     ('8-XXV', 66, 17, '2204', '1(10)'), ('8-XXVI', 66, 17, '2204', '1(10)'), ('8-XXVII', 95, 17, '341', '1(10)'), ('8-XXVII-0', 206, 15, '224', '36'),
     ('8-XXVIII', 46, 18, '11213', '(12)'), ('8-XXIX', 191, 15, '1034', '36'), ('8-XXX', 50, 18, '3113', '(12)'), ('8-XXXI', 171, 16, '161', '28'),
     ('8-XXXII', 235, 15, '143', '36'), ('8-XXXIII', 215, 15, '224', '36'), ('8-XXXIV', 265, 14, '125', '44'), ('8-XXXV', 299, 13, '26', '52'),
     ('8-XXXVI', 105, 16, '2024', '28'), ('7-XXXVI (heptahedron, Section 5)', 36, 13, None, '52-36')]
def digits(s):
    return [int(x.strip('()')) for x in re.findall(r'\(\d+\)|\d', s)][::-1]     # right to left
ok = True; nsym = 0
for sym, F, E, ff, vf in T:
    nsym += len(re.findall(r'8-[IVXL]+[-\w]*|-\d\b', sym)) if sym.startswith('8') else 0
    if ff is None:
        f, v = (digits(x) for x in vf.split('-')); faces = sum(f); V = sum(v)
        sides = sum((k + 3) * n for k, n in enumerate(f)); deg = sum((k + 3) * n for k, n in enumerate(v))
        good = faces == 7 and sides == 2 * E and V == E - 5 and deg == 2 * E
    else:
        f, v = digits(ff), digits(vf); faces = sum(f); V = sum(v)
        sides = sum((k + 3) * n for k, n in enumerate(f)); deg = sum((k + 3) * n for k, n in enumerate(v))
        good = faces == 8 and sides == 2 * E and V == E - 6 and deg == 2 * E
    ok &= good
    print(f"{sym:34s} F{F:<4d} E {E:2d}  faces {faces} sides/2 {sides / 2:4.1f}  V {V:2d}  deg/2 {deg / 2:4.1f}  {'ok' if good else 'INCONSISTENT'}")
print('FINAL ok' if ok else 'FINAL: inconsistent rows above')
