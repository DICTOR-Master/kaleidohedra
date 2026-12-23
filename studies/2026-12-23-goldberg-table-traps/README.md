# Goldberg's tables: a trap study (23 Dec 2026)

PURPOSE (23 Dec 2026): DICTO proposed that Goldberg might have hidden reversible mistakes in his tables, as the UK A to Z map
books placed set mistakes (trap streets) in each edition, to stop wholesale copying. This study tests, exactly and fairly, whether
the discrepancies found in Goldberg Revisited Parts I to VI and the tetrahedra paper follow one common reversible rule. It reports
patterns only and makes no claim about intent: Goldberg's papers were refereed, and a consistent error can also come from a
construction mistake carried through. With Claude (Anthropic).

Seed case (Part IV, "A misprint?"): 8-XXX is printed F50, 3113-(12), "1/4 of regular hexagonal prism", consistent in every count,
but no quarter of the prism with that formula was found. The reading 1331-(12) (triangles and hexagons exchanged with
quadrilaterals and pentagons, Federico F56) is a quarter of the prism. The question: does a reversible rule like this one recur?

## Sources checked

Papers (the discrepancy tables and sections): Part I (pentahedra, Table 3, 25 cells and one sum), Part II (hexahedra, Table 3),
Part III (heptahedra, Section 5 and Table 2), Part IV (octahedra, Section 5 and "A misprint?"), Part V (enneahedra, Section 5),
Part VI (decahedra, Section 5), the tetrahedra paper (Goldberg 1974, Table 2). Studies: 2026-12-05-goldberg-revisited (findings
and data/pentahedra.json, the exact rebuild of every printed pentahedron cell; heptahedra findings), 2026-12-14-goldberg-part4-octahedra
(table_check.py, p4fed.py, exact_xxx_xxxvi_hypotheses.py and its results), 2026-12-23-goldberg-part5-enneahedra (table_check.py),
2026-12-23-goldberg-part6-decahedra (lean/rows6.py), 2026-12-11-goldberg-part3-heptahedra (data/table.json). Federico 1975 Table I
rows as transcribed in those studies (all 34 heptahedra; the 14 simple octahedra).

## Method

`scripts/traps.py` (exact: integers, fractions, sympy; result `results/traps.md`, last line FINAL ok) and `scripts/inside_out_xxxvi.py` (the addition below).

1. Inventory: every discrepancy of a printed table cell or row (20 independent, 3 more inherited by a "-0" row from its parent
   row, 2 rows unresolved: 8-XXX and 8-XXXVI), and the 20 statements of the texts, each with printed value, correct or nearest
   value, class (A: contradicts his own values; B: impossible for the solid; C: print unclear) and how it was found.
2. Rules tested on each: reversible: E exchange of two cells (or of two vertex labels), V value swap k <-> m in a formula, K
   complement on the values present, R reversal, O rotation, H halves exchanged, X two digit positions exchanged; not reversible:
   N value repeated from a neighbouring cell or row, S one digit substituted, P off by one.
3. Controls: C1 every rule on every correct row of the octahedron, enneahedron and decahedron tables (does the altered row still
   pass the counts?); C2 the detector on correct rows; C3 the chance that the seed's swap arises by accident; C4 every exchange of
   two cells in every pentahedron row tested exactly against the rebuilt solid, and the printed angle-sum check under exchange;
   C4b the vertex relabelling of 5-VIII tested exactly; C5 must-fail: rows with known non-swap errors, and every single-digit
   substitution of a correct row.

## Results

Mechanisms of the 20 independent table discrepancies:

| mechanism | number | where |
|---|---|---|
| N value repeated from a neighbour (not reversible) | 7 | 5-I, 5-VI-1, 5-VIII-0 sum (pentahedra 1972); Sommerville No. 4 sum, third-family sum (tetrahedra 1974); 6-XIV edges (hexahedra 1977); 7-XXXVI vertex formula = its own F36 (octahedra 1981) |
| E exchange of two cells or two labels (reversible) | 6 | 5-II-1 angles, 5-II-1 lengths, 5-III, 5-VIII relabel (pentahedra 1972); 5-XII (1974 part 3); T2 angles AD, BD (tetrahedra 1974, print unclear) |
| print (radical, parentheses) | 2 | 5-VI-0 (class C); Lockenhoff-Hellner 18-hedron |
| other (substitution, construction) | 5 | 5-VI-0 "6/2"; 7-XXV, 7-XXVI (both +1 edge); 10-X; 10-XXIV |
| V, K, R, O, H, X (the seed's kind) | 0 | none; the seed itself (8-XXX) is unresolved, not a shown error |

Self-consistency: 7 of the 20 are consistent within the printed table (class B: only the solid shows them), 11 contradict his
own values or fail the counts (class A), 2 are print (class C). Of the 6 exchanges, 4 are class B, 1 class A (5-II-1 angles), 1 class C. The inherited three (5-II-0 four cells, 5-VIII-0 two cells) and the copied sum of 5-VIII-0
show rows derived by copying their parent row: the parent's errors carried through.

The seed's rule. Value swap, complement, halves and rotation all turn 3113 into 1331, and map printed to correct in none of the 20
discrepancies. On the other formula discrepancies (7-XXXVI, 8-XXXVI, 10-X, 10-XXIV, the 18-hedron, 7-XXVI as Federico formulas
232 -> 313) the value swap gives nothing (C5). For the twin unresolved row 8-XXXVI (2024-28) the only reversible reading that
passes the counts is the rotation 242-28, which is not among the cells of 16-I met in the Part IV search. Accident rate (C3): of
the 78 pairs of distinct simple-octahedron formulas in Federico's table, 2 are value swaps, (3113, 1331) and (4004, 440) (share
1/39); for the true quarter 1331, a wrong but consistent formula would be its value swap with chance 1/12. Every one of the 12 passes all
the checks a reader could make. Over the correct rows of the three formula tables a value swap keeps the counts in 1 of 301 cases
(C1), so a value swap is rarely consistent by accident; but it occurs once only.

Exchanges. The exact detector (C4) finds exactly the printed exchanges (5-II-1 two, 5-II-0 two, 5-III, 5-XII) and no exchange in
any correct row or cell kind (10 entries with every cell right, 0 of their pairs). The relabelling B <-> C, E <-> F (alpha read as
pi - theta) gives the solid's angle at every edge of 5-VIII-1 (9 of 9) and at 7 of 8 of 5-VIII-0 (the image of BE is the vanished
edge CF there; the row is inherited). The angle sum, the one arithmetic check printed in Table II, is unchanged by every exchange:
531 of 531 exchangeable pairs pass it. So an exchange survives the table's own check with certainty, by accident or not, and its
survival is no evidence either way. Each of the five pentahedron exchanges is what a labelling slip or a symmetry taken about the
wrong axis produces: Part I derives each correct pair from the piece's half-turn or mirror (or, for 5-VIII, from the labels of
Goldberg's figure). The T2 exchange turns on the sign of phi, whose printed value is cut in our copy.

Where they fall. Pentahedra 1972 Table II: 9 independent in 7 of its 13 rows; 1974 part 3: 1 in 6; tetrahedra Table I: 2 in 5,
Table II: 1 in 3; hexahedra: 1 in 28; heptahedra: 2 in 56 (adjacent rows 7-XXV, 7-XXVI, the two halves of 7-XIV-0 and 7-XIV);
octahedra: 1 (a heptahedron in the text) plus the 2 unresolved; enneahedra: 0 in 41; decahedra: 2 in 26 plus the 18-hedron.
Not one per table: the errors cluster in the 1972-1974 tables of lengths and angles.

Controls of the counts (C1, C2): rotations and halves can keep the counts (14 of 249 rotations, 3 of 85 half exchanges); 12 of the
73 correct formula rows have such a consistent altered reading, so the counts alone cannot see every reversible change. No
single-digit substitution of a correct row is also produced by a reversible rule (0 of 2287), so the rules do not "explain"
ordinary one-digit misprints.

Side result (not part of the trap question): 10-X, 541-3(10) with 21 edges, cannot be repaired by changing one digit of the face
formula; the smallest repairs keeping three digits change two (361, 442, 523). Part VI says "A digit of the face formula is wrong".

## Conclusion

- The seed's rule (value swap k <-> m): one isolated case, and that case is itself unresolved (0 of 20 discrepancies follow it;
  a consistent swap by accident has chance 1/12 for this row).
- Exchange of two cells (or two vertex labels): pattern found across several tables: 6 independent cases in 3 tables of 1972-1974
  (pentahedra Table II 1972 and 1974, tetrahedra Table I), none in the formula tables of 1977-1982. It is reversible and invisible
  to the table's own check (531 of 531), and each of the five pentahedron cases is what a labelling or symmetry slip produces.
- As evidence of set mistakes: no pattern that separates design from error. The same tables hold 7 irreversible neighbour copies,
  errors carried from parent rows into "-0" rows, and clusters (7 of 13 rows in one table), which a fixed set of recoverable
  traps would not need.

## Addition (23 Dec 2026): DICTO's note, and 8-XXXVI through the inside-out picture

DICTO notes, in his words: "I made exactly that order of error recently, 3113-1331; it may hint at his ability to mentally turn
things inside out." What the slip does, exactly (results/traps.md, section 4): exchanging triangles with quadrilaterals and
pentagons with hexagons turns 3113 into 1331 (the same as the value swap 3 <-> 1 and the halves exchanged), and the row stays
balanced (eight faces, 36 sides, 18 edges), so it passes every count. The map k <-> 9 - k on side counts (triangles with
hexagons, quadrilaterals with pentagons) leaves 3113 unchanged, so it is not this slip. The note is evidence that the slip is a
natural one for a visualiser, not proof of how the row of 8-XXX arose.

8-XXXVI (printed F105, 16 edges, 2024-28) through the same picture: `scripts/inside_out_xxxvi.py`, run on the compute host with the
Part IV search scripts unchanged (exact_xxx_xxxvi_search.py, exact_xxx_xxxvi_hypotheses.py, p4fed.py, exact_parts.py; checksums
matched), result `results/inside_out_xxxvi.md`, FINAL ok.
- A. Readings of the formula: k <-> 9 - k on side counts gives 4202-28, the degree complement 2024-82, both 4202-82, the dual
  28-2024 (ten faces): none passes the counts of an octahedron.
- B. The parents' duals (polar about the centre): hexagonal bipyramids (duals of the prisms, four heights), tetrakis hexahedron,
  cuboctahedron, the duals of the elongated dodecahedron (L = 1, 2) and of 16-I (stretched 1, 1/2, 2). Same space as Part IV:
  one and two central planes with primitive integer normals of entries at most 4 (166,753 cells per dual), and the Dirichlet
  cells of every subgroup of order 2, 3, 4, 6, 8 (points of entries at most 3). Cells with 2024-28 occur in seven of the eleven
  duals, but none is a part whose congruent copies fill its dual: 0 parts, so no Federico row to match. Control: the dual of the
  cube gives its tetrahedral eighth.
- C. The cut taken from the other side: both sides of each of the 289 central planes of all eleven Part IV parents: 0 pieces with
  2024-28. (Part IV already took all four cells of every pair of planes and every Dirichlet cell.) The eleven-faced half of 16-I
  cut by each of the 7,138 planes through three of its 44 corners, edge midpoints and face centres, both sides, of any volume:
  0 pieces with 2024-28 (control: 224-36 and 125-44, Goldberg's 8-XXXIII and 8-XXXIV, are among the pieces).
- Outcome: no inside-out reading of 8-XXXVI is a space-filling part in these search spaces; it stays unresolved.

## Paragraph for the Goldberg papers (pattern only; no claim of intent)

Patterns in the discrepancies. DICTO proposed testing whether the discrepancies follow a common reversible rule, as the set
mistakes that map makers place in their books do. Of the twenty independent discrepancies found in Goldberg's printed tables
(Parts I to VI and the tetrahedra), six are exchanges of two cells, or of two vertex labels, all in the tables of lengths and
angles of 1972 and 1974 (pentahedra 5-II-1 twice, 5-III, 5-VIII, 5-XII; tetrahedron T2); none is in the formula tables of 1977 to
1982. An exchange leaves the printed angle sum unchanged (531 of 531 possible exchanges in the pentahedron table pass it), so the
table cannot reveal one; each of the five pentahedron exchanges is what a labelling slip, or a symmetry taken about the wrong axis,
produces. Seven others repeat a value from a
neighbouring cell or row, and three are a parent row's errors carried into its "-0" row. The value swap that would turn 8-XXX
(3113-(12)) into a quarter of the hexagonal prism (1331-(12)) occurs in no other discrepancy. DICTO notes, in his words: "I made
exactly that order of error recently, 3113-1331; it may hint at his ability to mentally turn things inside out." The slip
exchanges triangles with quadrilaterals and pentagons with hexagons; the row stays balanced and passes every count, so a table
cannot catch it. This shows the slip is a natural one for someone picturing the solid; it does not show how the row of 8-XXX
arose. Read the same way, 8-XXXVI (2024-28) gives nothing: no complement reading passes the counts, and no part of the parents'
duals, and no piece on the other side of any cut tried in Part IV, has its formula as a space-filling part. We find no pattern
that tells deliberate entries from errors (study 2026-12-23-goldberg-table-traps).
