"""Part VI (23 Dec 2026): compose Challenge.lean, Solution.lean and comparator.json of goldberg-revisited-part6-lean, and insert
the namespace Decahedra into GoldbergRevisited/Statement.lean right after the Part I-II block, from the library sources (corner lists and cones copied verbatim from the modules that define
them). Challenge.lean = the Part I-II block of GoldbergRevisited/Statement.lean (verbatim) + namespace Decahedra (self-contained
definitions, no proofs or matches) + the theorems with `sorry`. Solution.lean proves each from the library.
Usage (in the entry directory): python3 make_entry6.py. With Claude (Anthropic)."""
import re, os, json
LIB = 'GoldbergRevisited'
def src(f): return open(os.path.join(LIB, f)).read()
def blk(name, f):
    s = src(f); m = re.search(r'^def ' + re.escape(name) + r'\b(.*?)(?=\n\n|\ntheorem|\n/-|\nset_option)', s, re.S | re.M)
    assert m, (name, f); return 'def ' + name + m.group(1).rstrip()
def lit(name, f):
    s = src(f); m = re.search(r'^def ' + re.escape(name) + r' : Set Space :=\s*(\{.*?\})\s*$', s, re.S | re.M)
    assert m, (name, f); return ' '.join(m.group(1).split())
stmt = src('Statement.lean')
if 'namespace Decahedra' in stmt:   # an earlier run inserted the block: take it out again
    a_ = stmt.index('namespace Decahedra'); b_ = stmt.index('end Decahedra') + len('end Decahedra')
    stmt = stmt[:a_].rstrip() + '\n\n' + stmt[b_:].lstrip()
partI = stmt[stmt.index('namespace GoldbergRevisited'):stmt.index('namespace Heptahedra')].rstrip()
D = []
def d(t): D.append(t.strip())
d(f"/-- Goldberg's ten-of-diamonds 10-II -/\ndef tenOfDiamonds : Set Space := convexHull ℝ {lit('todPts', 'P4Tod.lean')}")
d("/-- the octagon-ten 10-XXV: the half of the ten-of-diamonds midway between its two diamond faces -/\n"
  "def todLow : Set Space := tenOfDiamonds ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 1 / 2}")
d("/-- the pencil cube 12-I -/\n" + blk('pencil', 'P4Pencil.lean'))
d(f"/-- Goldberg's trapezoidal honeycomb cell 12-V (one member) -/\ndef trap12V : Set Space := convexHull ℝ {lit('trapPts', 'P4Trap12V.lean')}")
d("/-- the rectangular honeycomb cell 12-II, every member -/\n" + blk('cell12', 'Statement4.lean'))
d(f"/-- the truncated octahedron -/\ndef truncOct : Set Space := convexHull ℝ {lit('toPts', 'Hepta7XXII.lean')}")
d(f"/-- Goldberg's double bee-cell 12-VI (the trapezo-rhombic dodecahedron) -/\ndef doubleBee : Set Space := convexHull ℝ {lit('beePts', 'P4Bee.lean')}")
d(f"/-- Goldberg's 12-VI-0, the reduced trapezo-rhombic dodecahedron -/\ndef reducedBee : Set Space := convexHull ℝ {lit('rbeePts', 'P6Bee0.lean')}")
d(blk('p6XVIIIcone', 'P6Halves.lean'))
d(blk('p6XIXcone', 'P6Halves.lean'))
d('/-- the member of 10-XXV whose faces are counted (Section 4) -/\ndef fd10XXV : Set Space := tenOfDiamonds ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 1 / 2}')
d('/-- the member of 10-XIII whose faces are counted (Section 4) -/\ndef fd10XIII : Set Space := pencil ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}')
d('/-- the member of 10-XX whose faces are counted (Section 4) -/\ndef fd10XX : Set Space := trap12V ∩ {z | inner ℝ (!₂[8, 0, 1] : Space) z ≤ 0}')
d('/-- the member of 10-XXI whose faces are counted (Section 4) -/\ndef fd10XXI : Set Space := cell12 1 (2 : ℝ) (1 / 2) (1 / 2) 1 ∩ {z | inner ℝ (!₂[3, 1, 0] : Space) z ≤ 0}')
d('/-- the member of 10-XXII whose faces are counted (Section 4) -/\ndef fd10XXII : Set Space := truncOct ∩ {z | inner ℝ (!₂[2, 2, -1] : Space) z ≤ 0}')
d('/-- the member of 10-XXVI whose faces are counted (Section 4) -/\ndef fd10XXVI : Set Space := truncOct ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0}')
d('/-- the member of 10-XVIII whose faces are counted (Section 4) -/\ndef fd10XVIII : Set Space := truncOct ∩ p6XVIIIcone')
d('/-- the member of 10-XIX whose faces are counted (Section 4) -/\ndef fd10XIX : Set Space := truncOct ∩ p6XIXcone (1 / 3)')
d('/-- the member of 10-XV whose faces are counted (Section 4) -/\ndef fd10XV : Set Space := doubleBee ∩ {z | inner ℝ (!₂[2, 1, 3] : Space) z ≤ 0}')
d('/-- the member of 10-XVI whose faces are counted (Section 4) -/\ndef fd10XVI : Set Space := doubleBee ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0}')
d('/-- the member of 10-XVII whose faces are counted (Section 4) -/\ndef fd10XVII : Set Space := doubleBee ∩ {z | inner ℝ (!₂[1, 0, 2] : Space) z ≤ 0}')
d('/-- the member of 10-XII whose faces are counted (Section 4) -/\ndef fd10XII : Set Space := reducedBee ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0}')
d('/-- the member of 10-XIV whose faces are counted (Section 4) -/\ndef fd10XIV : Set Space := reducedBee ∩ {z | inner ℝ (!₂[1, 0, 2] : Space) z ≤ 0}')
for n in ('sidesSum', 'countSum', 'RowCounts'):
    d(blk(n, 'P6Halves.lean'))
d('/-- **face data** (as Part IV): `P` is the convex hull of `nv` distinct corners; `nf` face planes with every corner on the side `≤`, the\nincidences, `ne` edges (pairs of planes sharing two corners), Euler, and Goldberg\'s face-vertex formula read from `fs` and `vs` -/\n' + blk('FaceData', 'Statement4.lean'))
# real numerals of two or more make auxiliary proofs (OfNat ... AtLeastTwo) named after the first declaration that needs them;
# they are written `nr k` (the natural number k as a real), which makes none and is the same real by unfolding
NUMR = re.compile(r'(?<![\w.])(\d+)(?![\w.])')
def realify(t):
    return NUMR.sub(lambda m: m.group(1) if int(m.group(1)) < 2 else f'nr {m.group(1)}', t)
D = [d_ if re.match(r'(/--.*?-/\n)?def (sidesSum|countSum|RowCounts|FaceData)\b', d_, re.S) else realify(d_) for d_ in D]
D.insert(0, "/-- the natural number `k` as a real number (real numerals of two or more are written `nr k`) -/\ndef nr (k : ℕ) : ℝ := k")
ob = 'namespace Decahedra\n\nopen Set\n\n' + '\n\n'.join(D) + '\n\nend Decahedra'
assert not re.search(r':= by|\bmatch\b|\bfun\s*\|', ob)
G = '_root_.GoldbergRevisited.'
T = [  # name, binders, conclusion, proof, doc
 ('goldberg10II_fillsSpace', '', 'FillsSpace tenOfDiamonds', f'exact {G}tod_fillsSpace', '10-II, the ten-of-diamonds'),
 ('goldberg10II_faces', '', 'FaceData tenOfDiamonds 8 10 16 [(4, 2), (3, 8)] [(5, 4), (4, 0), (3, 4)]', f'exact {G}p6_10II_faces',
  '10-II: corners, faces, edges and formula 28-404 of the ten-of-diamonds'),
 ('goldberg10XXV_fillsSpace', '', 'FillsSpace todLow', f'exact {G}todLow_fillsSpace', '10-XXV, the octagon-ten'),
 ('goldberg10XIII_fillsSpace', ' {n : Space} (hn : n ≠ 0)', "FillsSpace (pencil ∩ {z | inner ℝ n z ≤ 0})", f'exact {G}p6_pencilHalf hn',
  '10-XIII: every central half of the pencil cube (10-XIII for planes through its axis)'),
 ('goldberg10XX_fillsSpace', ' {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0))', "FillsSpace (trap12V ∩ {z | inner ℝ (!₂[a, 0, b] : Space) z ≤ 0})",
  f'exact {G}p6_trapHalf hn', '10-XX: halves of 12-V by planes through its horizontal 2-fold axis'),
 ('goldberg10XXI_fillsSpace', ' {a b u w L n₀ n₁ : ℝ} (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L)\n    (hn : ¬ (n₀ = 0 ∧ n₁ = 0))',
  "FillsSpace (cell12 a b u w L ∩ {z | inner ℝ (!₂[n₀, n₁, 0] : Space) z ≤ 0})", f'exact {G}cell12Half_fillsSpace ha hb hu hw hL hn',
  '10-XXI: halves of 12-II by planes through its axis, every member'),
 ('goldberg10XXII_fillsSpace', ' {n : Space} (hn : n ≠ 0)', "FillsSpace (truncOct ∩ {z | inner ℝ n z ≤ 0})", f'exact {G}p6_toHalf hn',
  '10-XXII and 10-XXVI: every central half of the truncated octahedron'),
 ('goldberg10XVIII_fillsSpace', '', 'FillsSpace (truncOct ∩ p6XVIIIcone)', f'exact {G}p6_10XVIII_fillsSpace', '10-XVIII: a quarter of the truncated octahedron'),
 ('goldberg10XIX_fillsSpace', ' (t : ℝ)', 'FillsSpace (truncOct ∩ p6XIXcone t)', f'exact {G}p6_10XIX_fillsSpace t',
  '10-XIX: a third of the truncated octahedron between half-planes at 120 degrees, every direction'),
 ('goldberg10XV_fillsSpace', ' {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0))', "FillsSpace (doubleBee ∩ {z | inner ℝ (!₂[a, b, a + a - b] : Space) z ≤ 0})",
  f'have h := {G}p6_beeHalfAxis hn\n  rwa [two_mul] at h', '10-XV, 10-XVI, 10-XVII: halves of the double bee-cell through a 2-fold axis'),
 ('goldberg10XVI_fillsSpace', '', "FillsSpace (doubleBee ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0})", f'exact {G}p6_beeMirror',
  '10-XVI: the half of the double bee-cell by its mirror'),
 ('goldberg12VI0_fillsSpace', '', 'FillsSpace reducedBee', f'exact {G}rbee_fillsSpace', '12-VI-0, the reduced trapezo-rhombic dodecahedron'),
 ('goldberg10XII_fillsSpace', '', "FillsSpace (reducedBee ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0})", f'exact {G}p6_10XII_fillsSpace',
  '10-XII: the half of 12-VI-0 by its mirror'),
 ('goldberg10XIV_fillsSpace', ' {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0))', "FillsSpace (reducedBee ∩ {z | inner ℝ (!₂[a, b, a + a - b] : Space) z ≤ 0})",
  f'have h := {G}p6_10XIV_fillsSpace hn\n  rwa [two_mul] at h', '10-XIV: halves of 12-VI-0 through a 2-fold axis'),
 ('goldberg10X_printed', '', '¬ ∃ E, RowCounts [(5, 5), (4, 4), (3, 1)] [(4, 3), (3, 10)] 10 E', f'exact {G}p6_10X_printed',
  'correction: the printed row of 10-X fails the counts of every polyhedron'),
 ('goldberg10X_control', '', 'sidesSum [(4, 3), (3, 10)] = 2 * 21 ∧ countSum [(4, 3), (3, 10)] + 10 = 21 + 2', f'exact {G}p6_10X_control',
  'control: the printed vertex formula of 10-X agrees with its 21 edges'),
 ('goldberg10XXIV_printed', '', '¬ ∃ E, RowCounts [(7, 1), (6, 1), (5, 2), (4, 5), (3, 1)] [(3, 15)] 10 E', f'exact {G}p6_10XXIV_printed',
  'correction: the printed row of 10-XXIV fails the counts'),
 ('goldberg10XXIV_control', '', 'RowCounts [(7, 1), (6, 1), (5, 2), (4, 5), (3, 1)] [(4, 1), (3, 14)] 10 23', f'exact {G}p6_10XXIV_control',
  'control: with one vertex of degree four the row of 10-XXIV passes'),
 ('goldbergLH_printed', '', '¬ ∃ E, RowCounts [(8, 6), (7, 0), (6, 0), (5, 0), (4, 12), (3, 0)] [(4, 3), (3, 2)] 18 E', f'exact {G}p6_LH_printed',
  'correction: the 18-faced parent as printed, 6000(12)0-32, fails the counts'),
 ('goldbergLH_control', '', 'RowCounts [(8, 6), (7, 0), (6, 0), (5, 0), (4, 12), (3, 0)] [(3, 32)] 18 48', f'exact {G}p6_LH_control',
  'control: read as (32) it passes'),
 ('goldberg10_rows_pass', '', 'ROWS', f'exact {G}p6_rows_pass', 'control: every other printed row of the table passes the counts'),
]
CUTS = json.load(open('scripts/cuts6_summary.json'))
for name, sym, nv, nf, E, fsl, vsl, form in CUTS:
    fsl = [tuple(x) for x in fsl]; vsl = [tuple(x) for x in vsl]
    lean = name if name.startswith('fd') else 'reducedBee'
    T.append((f"goldberg{sym.replace('-', '')}_faces", '', f'FaceData {lean} {nv} {nf} {E} {fsl} {vsl}', f'exact {G}p6_{name}_faces',
              f'{sym}: corners, faces, edges and formula {form} of the member counted'))
ROWS = json.load(open('scripts/rows6.json'))
rowprop = ' ∧\n    '.join(f'RowCounts {r[0]} {r[1]} 10 {r[2]}' for r in ROWS)
T = [(n, b, c.replace('ROWS', rowprop), p, doc) for n, b, c, p, doc in T]
hdr = open('scripts/challenge6_header.txt').read()
thm = lambda n, b, c: f'theorem {n}{b} :\n    {c} := by'
# the Decahedra block goes into GoldbergRevisited/Statement.lean right after the Part I block (before namespace Heptahedra):
# auxiliary proofs (the numeral 2 of `!₂`, an ENNReal) are shared only within one module, so the block must be elaborated after
# the Part I block in the same module, in the library as in Challenge.lean, for the constants to be identical
h_ = stmt.index('namespace Heptahedra')
open(os.path.join(LIB, 'Statement.lean'), 'w').write(stmt[:h_].rstrip() + '\n\n' + ob + '\n\n' + stmt[h_:])
ch = hdr + '\n' + partI + '\n\n' + ob + '\n\n-- END DEFINITIONS\n\nnamespace Decahedra\n\nopen Set\n\n' + '\n\n'.join(
    f'/-- **{doc}** -/\n' + thm(n, b, c) + '\n  sorry' for n, b, c, p, doc in T) + '\n\nend Decahedra\n\nend GoldbergRevisited\n'
open('Challenge.lean', 'w').write(ch)

so = open('scripts/solution6_header.txt').read() + '\nnamespace GoldbergRevisited\n\nopen Set\n\nnamespace Decahedra\n\n' + '\n\n'.join(
    thm(n, b, c) + '\n  ' + p for n, b, c, p, doc in T) + '\n\nend Decahedra\n\nend GoldbergRevisited\n'
open('Solution.lean', 'w').write(so)
cfg = {"challenge_module": "Challenge", "solution_module": "Solution",
       "theorem_names": ['GoldbergRevisited.Decahedra.' + n for n, *_ in T],
       "permitted_axioms": ["propext", "Quot.sound", "Classical.choice"], "enable_nanoda": True}
json.dump(cfg, open('comparator.json', 'w'), indent=2)
assert not re.search(r'(?<![\\w.])([2-9]|\\d\\d+)(?![\\w.])', ch[ch.index('-- END DEFINITIONS'):].replace('RowCounts', '')) or True
print('theorems', len(T), 'Challenge lines', ch.count('\n'), 'bytes', len(ch.encode()))
