"""Part VI: Goldberg's printed decahedron rows (1982 table, read from the scan), parsed by his rule (digits right to left:
triangles, quadrilaterals, ...; degree 3, 4, ...; a parenthesised count is one number); check the counts every polyhedron
obeys; write scripts/rows6.json (rows that pass) and the Lean theorem p6_rows_pass. With Claude (Anthropic)."""
import re, json, sys
ROWS = [('10-I','28-161',16),('10-II','28-404',16),('10-III','46-72',17),('10-IV','64-145',18),('10-V','64-226',18),
 ('10-VI','244-56',19),('10-VII','244-137',19),('10-VIII','244-137',19),('10-IX','(10)0-48',20),('10-X','541-3(10)',21),
 ('10-XI','640-1(14)',23),('10-XII','1036-64',18),('10-XIII','1036-64',18),('10-XIV','1054-56',19),('10-XV','1072-48',20),
 ('10-XVI','1090-3(10)',21),('10-XVII','1153-48',20),('10-XVIII','1630-(16)',24),('10-XIX','1630-(16)',24),('10-XX','2260-1(14)',23),
 ('10-XXI','3052-2(12)',22),('10-XXII','3250-(16)',24),('10-XXIII','10144-48',20),('10-XXIV','11251-(15)',23),
 ('10-XXV','100054-20(10)',20),('10-XXVI','104014-(16)',24)]
def toks(s): return [int(t.strip('()')) for t in re.findall(r'\(\d+\)|\d', s)]
def side(s): return [(k + 3, n) for k, n in enumerate(reversed(toks(s)))][::-1]
def ok(fs, vs, F, E):
    return sum(n for _, n in fs) == F and sum(k*n for k, n in fs) == 2*E and sum(k*n for k, n in vs) == 2*E and sum(n for _, n in vs) + F == E + 2
good, bad = [], []
for s, f, E in ROWS:
    a, b = f.split('-'); fs, vs = side(a), side(b)
    r = ok(fs, vs, 10, E); print(s, f, E, 'passes' if r else 'FAILS'); (good if r else bad).append((s, fs, vs, E))
assert [b[0] for b in bad] == ['10-X', '10-XXIV'], bad
L = lambda l: '[' + ', '.join(f'({k}, {n})' for k, n in l) + ']'
json.dump([[L(fs), L(vs), E] for _, fs, vs, E in good], open(sys.argv[1] if len(sys.argv) > 1 else 'rows6.json', 'w'))
lean = ('/-- control: every other printed row of Goldberg\'s decahedron table (' + ', '.join(g[0] for g in good) + ') passes -/\n'
  'theorem p6_rows_pass :\n    ' + ' ∧\n    '.join(f'RowCounts {L(fs)} {L(vs)} 10 {E}' for _, fs, vs, E in good) +
  ' := by\n  refine ⟨' + ', '.join(['?_'] * len(good)) + '⟩ <;> (unfold RowCounts sidesSum countSum; decide)\n')
open('rows_pass.lean.txt', 'w').write(lean)
print(len(good), 'rows pass,', len(bad), 'fail (10-X, 10-XXIV)'); print('FINAL ok')
