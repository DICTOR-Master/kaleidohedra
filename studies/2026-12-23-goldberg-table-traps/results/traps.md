# Goldberg tables: trap study, exact results (23 Dec 2026)

Rules tested: E exchange of two cells (or of two vertex labels), V value swap k<->m in a formula, K complement on the values present, R reversal, O rotation, H halves exchanged, X two digit positions exchanged, N value repeated from a neighbouring cell or row (not reversible), S one digit substituted, P off by one. Reversible rules: E, V, K, R, O, H, X.

## 1-2. Every table discrepancy, tested

| id | Part | table | row | field | printed | correct / nearest | class | consistent as printed | rules that map printed to correct |
|---|---|---|---|---|---|---|---|---|---|
| P1 | I | Pentahedra T.II 1972 | 5-I | angle CA | ('beta',) | ('gamma',) | A | no (contradicts his own cells) | N (angle AB (same row)) |
| P2 | I | Pentahedra T.II 1972 | 5-II-1 | angles DE, EF | ('pi-gamma', 'gamma') | ('gamma', 'pi-gamma') | A | no (contradicts his own cells) | E |
| P3 | I | Pentahedra T.II 1972 | 5-II-1 | lengths DE, FD | ('b', 'c') | ('c', 'b') | B | yes, within the printed table; impossible for the solid | E |
| P4 | I | Pentahedra T.II 1972 | 5-II-0 | angles DE, EF | ('pi-gamma', 'gamma') | ('gamma', 'pi-gamma') | A (inherited from P2) | no (contradicts his own cells) | E, N (5-II-1 (row above), same cells) |
| P5 | I | Pentahedra T.II 1972 | 5-II-0 | lengths DE, FD | ('b', 'c') | ('c', 'b') | B (inherited from P3) | yes, within the printed table; impossible for the solid | E, N (5-II-1 (row above), same cells) |
| P6 | I | Pentahedra T.II 1972 | 5-III | angles BC, DA | ('pi/4-alpha', 'pi/4+alpha') | ('pi/4+alpha', 'pi/4-alpha') | B | yes, within the printed table; impossible for the solid | E |
| P7 | I | Pentahedra T.II 1972 | 5-VI-1 | lengths DE, EF, FD | ('sqrt(3)/2', '1', 'sqrt(2)/2') | ('sqrt(a^2+1/2)', 'sqrt(1+4a^2)', 'sqrt(a^2+1/2)') | B | yes, within the printed table; impossible for the solid | N (lengths AB, BC (same row)) |
| P8 | I | Pentahedra T.II 1972 | 5-VI-0 | lengths AB, CA, EF | ('3/2', '3/2', '2') | ('sqrt(3)/2', 'sqrt(3)/2', 'sqrt(2)') | C | print unclear | none |
| P9 | I | Pentahedra T.II 1972 | 5-VI-0 | lengths DE, FD | ('6/2', '6/2') | ('sqrt(3)/2', 'sqrt(3)/2') | B | yes, within the printed table; impossible for the solid | none |
| P10 | I | Pentahedra T.II 1972 | 5-VIII-1 | angles AB, FD | ('pi/2', 'pi/2') | ('theta', 'pi-theta') | B | yes, within the printed table; impossible for the solid | E (vertex labels B<->C, E<->F; Part I) |
| P11 | I | Pentahedra T.II 1972 | 5-VIII-0 | angles AB, FD | ('pi/2', 'pi/2') | ('theta', 'pi-theta') | B (inherited from P10) | yes, within the printed table; impossible for the solid | E (vertex labels B<->C, E<->F; Part I) |
| P12 | I | Pentahedra T.II 1974 (part 3) | 5-XII | lengths DE, EF | ('b', 'c') | ('c', 'b') | B | yes, within the printed table; impossible for the solid | E |
| P13 | I | Pentahedra T.II 1972 | 5-VIII-0 | angle sum | ('48pi/12',) | ('45pi/12',) | A | no (contradicts his own cells) | N (5-VIII-1 (row above), angle sum) |
| T1 | Tet | Tetrahedra T.I 1974 | Sommerville No. 4 | angle sum | ('420',) | ('465',) | A | no (contradicts his own cells) | N (No. 3 (row above); No. 1) |
| T2 | Tet | Tetrahedra T.II 1974 | third family | angle sum | ('7pi/3-alpha',) | ('8pi/3-alpha',) | A | no (contradicts his own cells) | N (first and second families, sum) |
| T3 | Tet | Tetrahedra T.I 1974 | T2 (Baumgartner) | angles AD, BD | ('90-phi', '90+phi') | ('90+phi', '90-phi') | C | print unclear | E |
| T4 | Tet | Tetrahedra T.I 1974 | header over No. 4 | "(Not in HILL)" | Not in Hill | Hill 1895 Art. 9 (MABD) | A |  | none |
| H1 | II | Hexahedra 1977 table | 6-XIV | edges | 12 | 11 | B | yes, within the printed table (fraction and name consistent); impossible for the solid | N (6-XIII (row before; identical caption)), P (+1) |
| S1 | III | Heptahedra 1978 table | 7-XXV | edges (F30 printed, right) | 14 | 13 | A | no: printed F30 has 13 edges in Federico's table | P (+1) |
| S2 | III | Heptahedra 1978 table | 7-XXVI | Federico number and edges | (25, 15) | (22, 14) | A | no: F25 has 14 edges, printed 15 | P (+1 on edges) |
| O1 | IV | Octahedra 1981 (Section 5 row) | 7-XXXVI | vertex formula | 52-36 | 52-26 | A | no (fails the counts) | S on vertex 36->26, N (its own Federico number, printed F36) |
| O2 | IV | Octahedra 1981 table | 8-XXX | formula, Federico number | 3113-(12) | 1331-(12) | open | yes (faces, 2E, Euler, degrees); Federico F50 = 3113-(12) agrees | H on face 3113->1331, K on face 3113->1331, O on face 3113->1331, V on face 3113->1331 |
| O3 | IV | Octahedra 1981 table | 8-XXXVI | formula | 2024-28 | None | open | yes (faces, 2E, Euler, degrees); Federico F105 = 2024-28 agrees | O: 242-28 passes the counts |
| D1 | VI | Decahedra 1982 table | 10-X | face formula | 541-3(10) | None | A | no (fails the counts) | none (no rule image of either formula passes the counts) |
| D2 | VI | Decahedra 1982 table | 10-XXIV | vertex formula | 11251-(15) | 11251-1(14) | A | no (fails the counts) | none |
| D3 | VI | Decahedra 1982 text | Lockenhoff-Hellner 18-hedron | vertex formula | 6000(12)0-32 | 6000(12)0-(32) | A | no (fails the counts) | none |

- P7: printed values hold only at special members (EF, FD at a = 0; DE at a = +-1/2).
- P8: radical sign absent in our copy.
- P10: the printed angle row is the computed one with vertex labels B<->C and E<->F exchanged (alpha read as pi - theta): 5 Dec study, finding on 5-VIII.
- T2: the leading term 7pi/3 of the two rows above, with the -alpha of this row.
- T3: the value of sin phi is cut in our copy.
- O2: not shown to be an error: no solid with 3113-(12) found as a quarter of the prism; 1331-(12) (F56) is a quarter (nearest real reading).
- O3: not shown to be an error; no reading found.
- D1: no polyhedron; the correct face formula is not known; one-digit changes that pass: none; two-digit changes (three digits kept) that pass: ['361', '442', '523'].
- D3: parentheses: 32 read by his rule is 3 of degree 4 and 2 of degree 3.

Text statements (not table cells), for completeness:

| Part | where | statement | class | mechanism |
|---|---|---|---|---|
| II | 1977 Sec. 3 | the cuts "shown as 6-III-1 and 6-III-2", "6-III-3 and 6-III-4"; the table has 6-III-1 and 6-III-0 | A | - |
| II | 1977 Sec. 4 | the three-part division "shown as 6-VI", the four-part "in 6-X": the symbols exchanged | A | E (exchange of two symbols) |
| II | 1977 Sec. 4 | "face diagonals" for "edges" | B | word substitution |
| II | 1977 Sec. 6 | vertex list of the 1/24 of the truncated octahedron misses the edge midpoints | B | omission |
| II | 1977 Sec. 7 | cap height one-third for one-quarter | B | value substitution |
| II | 1977 Sec. 10 | "5-III" for the special 5-IV | B | symbol substitution |
| IV | 1981 Sec. 5 | 8-XI "one-half of the ten-of-diamonds"; the table and the solid give 1/4 | A | value substitution |
| IV | 1981 | 16-I with six hexagons; four (his own 1979 table) | A | value substitution |
| IV | 1981 Sec. 2 | 8-I-2-0 named as an octahedron; it is a heptahedron | B | - |
| IV | 1981 Secs. 4, 6 | 8-VI-0 names two solids | A | symbol reused |
| IV | 1981 | 8-V called equilateral; isosceles | B | word |
| IV | 1981 abstract | "at least 49" types; 51 symbols (count not settled) | open | - |
| V | 1982 Sec. 3 | "9-XIX" for 9-XVIII | A | P (neighbouring symbol) |
| V | 1982 Sec. 5 | "30 different polyhedron formulas" for 31 | A | P (off by one) |
| V | 1982 table | "Parallelogram honeycomb" derived from 12-II (the rectangular cell; parallelogram is 12-VII) | A | name |
| VI | 1982 | "10-XXV, 11 251-(15)" for 10-XXIV | A | P (neighbouring symbol) |
| VI | 1982 | "Four 7-XXXIX" for 7-XXIX | A | symbol (one X too many) |
| VI | 1982 table | 10-II from "two opposite-hand 7-XIII": impossible | B | - |
| VI | 1982 | halves of 66-92 called "10-XX"; the table makes them 10-XIV | A | symbol substitution |
| Tet | 1974 | header "(Not in HILL)" over No. 4 (also T4 above) | A | - |
- symbol check: XIX = 19, XVIII = 18, difference 1
- symbol check: XXV = 25, XXIV = 24, difference 1
- symbol check: XXXIX = 39, XXIX = 29, difference 10
- symbol check: XX = 20, XIV = 14, difference 6

### Tally of table discrepancies by mechanism (independent events; P4, P5, P11 are inherited copies of P2, P3, P10)

- N value from a neighbour (not reversible): 7: P1 (Pentahedra T.II 1972), P7 (Pentahedra T.II 1972), P13 (Pentahedra T.II 1972), T1 (Tetrahedra T.I 1974), T2 (Tetrahedra T.II 1974), H1 (Hexahedra 1977 table), O1 (Octahedra 1981 (Section 5 row))
- E exchange (reversible): 6: P2 (Pentahedra T.II 1972), P3 (Pentahedra T.II 1972), P6 (Pentahedra T.II 1972), P10 (Pentahedra T.II 1972), P12 (Pentahedra T.II 1974 (part 3)), T3 (Tetrahedra T.I 1974)
- print (radical or parentheses): 2: P8 (Pentahedra T.II 1972), D3 (Decahedra 1982 text)
- other (substitution, arithmetic, construction): 5: P9 (Pentahedra T.II 1972), S1 (Heptahedra 1978 table), S2 (Heptahedra 1978 table), D1 (Decahedra 1982 table), D2 (Decahedra 1982 table)
- unresolved rows (not counted): O2 8-XXX, O3 8-XXXVI
- total independent table discrepancies: 20
- tables with an exchange: 3: ['Pentahedra T.II 1972', 'Pentahedra T.II 1974 (part 3)', 'Tetrahedra T.I 1974']

### Where they fall (independent table discrepancies per table)

- Decahedra 1982 table: 2 in rows ['10-X', '10-XXIV'] (rows in the table: 26)
- Decahedra 1982 text: 1 in rows ['Lockenhoff-Hellner 18-hedron'] (rows in the table: 1)
- Heptahedra 1978 table: 2 in rows ['7-XXV', '7-XXVI'] (rows in the table: 56)
- Hexahedra 1977 table: 1 in rows ['6-XIV'] (rows in the table: 28)
- Octahedra 1981 (Section 5 row): 1 in rows ['7-XXXVI'] (rows in the table: 1)
- Pentahedra T.II 1972: 9 in rows ['5-I', '5-II-1', '5-III', '5-VI-0', '5-VI-1', '5-VIII-0', '5-VIII-1'] (rows in the table: 13)
- Pentahedra T.II 1974 (part 3): 1 in rows ['5-XII'] (rows in the table: 6)
- Tetrahedra T.I 1974: 2 in rows ['Sommerville No. 4', 'T2 (Baumgartner)'] (rows in the table: 5)
- Tetrahedra T.II 1974: 1 in rows ['third family'] (rows in the table: 3)
- Enneahedra 1982 table: 0 (41 rows)

## 3. Controls

### C1. Every rule on every correct row of the formula tables: share of altered rows that still pass the counts

Distinct printed rows only (duplicates counted once). "pass" = faces, 2E = sides, Euler, 2E = degrees all hold.

| table | rows | rule | altered rows | pass | share |
|---|---|---|---|---|---|
| octahedra (8 faces) | 21 | V | 71 | 0 | 0 |
| octahedra (8 faces) | 21 | K | 32 | 0 | 0 |
| octahedra (8 faces) | 21 | R | 31 | 2 | 2/31 |
| octahedra (8 faces) | 21 | O | 62 | 9 | 9/62 |
| octahedra (8 faces) | 21 | H | 22 | 1 | 1/22 |
| octahedra (8 faces) | 21 | X | 91 | 0 | 0 |
| octahedra (8 faces) | 21 | S | 999 | 0 | 0 |
| enneahedra (9 faces) | 31 | V | 138 | 0 | 0 |
| enneahedra (9 faces) | 31 | K | 56 | 0 | 0 |
| enneahedra (9 faces) | 31 | R | 55 | 0 | 0 |
| enneahedra (9 faces) | 31 | O | 110 | 3 | 3/110 |
| enneahedra (9 faces) | 31 | H | 34 | 0 | 0 |
| enneahedra (9 faces) | 31 | X | 175 | 0 | 0 |
| enneahedra (9 faces) | 31 | S | 1599 | 0 | 0 |
| decahedra (10 faces) | 21 | V | 92 | 1 | 1/92 |
| decahedra (10 faces) | 21 | K | 39 | 0 | 0 |
| decahedra (10 faces) | 21 | R | 37 | 0 | 0 |
| decahedra (10 faces) | 21 | O | 77 | 2 | 2/77 |
| decahedra (10 faces) | 21 | H | 29 | 2 | 2/29 |
| decahedra (10 faces) | 21 | X | 123 | 0 | 0 |
| decahedra (10 faces) | 21 | S | 1080 | 0 | 0 |
| all three | | V | 301 | 1 | 1/301 = 0.003 |
| all three | | K | 127 | 0 | 0 = 0.000 |
| all three | | R | 123 | 2 | 2/123 = 0.016 |
| all three | | O | 249 | 14 | 14/249 = 0.056 |
| all three | | H | 85 | 3 | 3/85 = 0.035 |
| all three | | X | 389 | 0 | 0 = 0.000 |
| all three | | S | 3678 | 0 | 0 = 0.000 |

### C2. The same detector on correct rows (must not find traps)

A correct row is "flagged" when some reversible rule turns it into another row that also passes the counts, i.e. the counts alone cannot tell the row from its altered reading. Flagged rows are not traps; they measure how little the counts can see.

- octahedra (8 faces): 7 of 21 distinct correct rows flagged
    - 1052-109 (16 edges) --O--> 2105-109
    - 1052-28 (16 edges) --O--> 2105-28
    - 1232-1(10) (17 edges) --O--> 2123-1(10)
    - 1412-(12) (18 edges) --O--> 2141-(12)
    - 1412-(12) (18 edges) --R--> 2141-(12)
    - 2042-1(10) (17 edges) --O--> 2204-1(10)
    - 2042-1(10) (17 edges) --O--> 422-1(10)
    - 2060-(12) (18 edges) --O--> 602-(12)
    - 2060-(12) (18 edges) --R--> 602-(12)
    - 2204-1(10) (17 edges) --H--> 422-1(10)
    - 2204-1(10) (17 edges) --O--> 2042-1(10)
    - 2204-1(10) (17 edges) --O--> 422-1(10)
- enneahedra (9 faces): 3 of 31 distinct correct rows flagged
    - 153-46 (17 edges) --O--> 315-46
    - 315-46 (17 edges) --O--> 153-46
    - 513-2(10) (19 edges) --O--> 351-2(10)
- decahedra (10 faces): 2 of 21 distinct correct rows flagged
    - 104014-(16) (24 edges) --H--> 14104-(16)
    - 104014-(16) (24 edges) --O--> 14104-(16)
    - 104014-(16) (24 edges) --V--> 14104-(16)
    - 3250-(16) (24 edges) --H--> 5032-(16)
    - 3250-(16) (24 edges) --O--> 5032-(16)
- None of these flagged readings is claimed to be a real solid; only the seed (O2) was tested geometrically (Part IV search).

### C3. The seed (8-XXX): chance of a consistent value-swap by accident

Federico's simple octahedra (all vertices of degree 3, 18 edges): 14 types, 13 distinct face formulas: ['10322', '11132', '11213', '1331', '1412', '20042', '2060', '2141', '2222', '3113', '4004', '440', '602']
- 10322: value-swap partners among them: []
- 11132: value-swap partners among them: []
- 11213: value-swap partners among them: []
- 1331: value-swap partners among them: ['3113']
- 1412: value-swap partners among them: []
- 20042: value-swap partners among them: []
- 2060: value-swap partners among them: []
- 2141: value-swap partners among them: []
- 2222: value-swap partners among them: []
- 3113: value-swap partners among them: ['1331']
- 4004: value-swap partners among them: ['440']
- 440: value-swap partners among them: ['4004']
- 602: value-swap partners among them: []
- unordered pairs of distinct simple formulas: 78; pairs related by a value swap: 2; share 1/39
- for the true quarter 1331: of the 12 other consistent formulas a wrong one could be, 1 is its value swap: chance 1/12 by accident
- every one of the other consistent formulas (3113 included) passes all the checks a reader of the table could make; the swap reading is singled out only by the geometric search of Part IV.
- the twin unresolved row 8-XXXVI (2024-28): rule images passing the counts: O: 242-28 passes the counts; the reading 242-28 is not among the cells of 16-I met in the Part IV search (Part IV study, results/exact_xxx_xxxvi_hypotheses_2026-12-23.txt), so no reversible reading of 8-XXXVI is a known quarter of 16-I

### C4. Pentahedra Table II: exchanges tested exactly against the rebuilt solids

| entry | cells | result |
|---|---|---|
| 5-I | angle | 35 exchangeable pairs; cells differing as printed: ['CA']; exchanges that give the solid: none |
| 5-I | length | 30 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-II-1 | angle | 32 exchangeable pairs; cells differing as printed: ['DE', 'EF']; exchanges that give the solid: ['DE<->EF'] |
| 5-II-1 | length | 29 exchangeable pairs; cells differing as printed: ['DE', 'FD']; exchanges that give the solid: ['DE<->FD'] |
| 5-II-0 | angle | 25 exchangeable pairs; cells differing as printed: ['DE', 'EF']; exchanges that give the solid: ['DE<->EF'] |
| 5-II-0 | length | 29 exchangeable pairs; cells differing as printed: ['DE', 'FD']; exchanges that give the solid: ['DE<->FD'] |
| 5-III | angle | 25 exchangeable pairs; cells differing as printed: ['BC', 'DA']; exchanges that give the solid: ['BC<->DA'] |
| 5-III | length | 19 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-IV | angle | 25 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-IV | length | 0 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-V | angle | 28 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-V | length | 24 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-VI-1 | angle | 33 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-VI-1 | length | 30 exchangeable pairs; cells differing as printed: ['DE', 'EF', 'FD']; exchanges that give the solid: none |
| 5-VI-0 | angle | 24 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-VI-0 | length | 31 exchangeable pairs; cells differing as printed: ['AB', 'CA', 'DE', 'EF', 'FD']; exchanges that give the solid: none |
| 5-VII | angle | 30 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-VII | length | 32 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-VIII-1 | angle | 25 exchangeable pairs; cells differing as printed: ['AB', 'FD']; exchanges that give the solid: none |
| 5-VIII-1 | length | 33 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-VIII-0 | angle | 18 exchangeable pairs; cells differing as printed: ['AB', 'FD']; exchanges that give the solid: none |
| 5-VIII-0 | length | 31 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-IX | angle | 24 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-IX | length | 32 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-X | angle | 24 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-X | length | 34 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XI | angle | 35 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XI | length | 34 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XII | angle | 30 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XII | length | 28 exchangeable pairs; cells differing as printed: ['DE', 'EF']; exchanges that give the solid: ['DE<->EF'] |
| 5-XIII-1 | angle | 32 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIII-1 | length | 34 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIII-0 | angle | 26 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIII-0 | length | 32 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIV-1 | angle | 33 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIV-1 | length | 33 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIV-0 | angle | 27 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |
| 5-XIV-0 | length | 33 exchangeable pairs; cells differing as printed: none; exchanges that give the solid: none |

The angle-sum check (the one arithmetic check printed in the table) is a sum over the row, so it is unchanged by every exchange: 531 of 531 exchangeable angle pairs pass it (computed exactly; share 1).

#### C4b. 5-VIII: the printed angle row against the solid with vertex labels B<->C and E<->F exchanged (alpha read as pi - theta, theta = the angle at AB)

- 5-VIII-1: printed cell XY equals the solid's angle at sigma(X)sigma(Y) for 9 of 9 edges
- 5-VIII-0: printed cell XY equals the solid's angle at sigma(X)sigma(Y) for 7 of 8 edges (fails at ['BE (image not an edge with an angle)'])

### C5. Must-fail controls

- O1: reversible rules that map printed to correct: none
- D1: reversible rules that map printed to correct: none
- D2: reversible rules that map printed to correct: none
- D3: reversible rules that map printed to correct: none
- S2: reversible rules that map printed to correct: none
- octahedra (8 faces): single-digit substitutions of correct face formulas that some reversible rule would also produce: 0 of 639 (0)
- enneahedra (9 faces): single-digit substitutions of correct face formulas that some reversible rule would also produce: 0 of 981 (0)
- decahedra (10 faces): single-digit substitutions of correct face formulas that some reversible rule would also produce: 0 of 667 (0)
- the seed rule V (value swap) on the other formula discrepancies: O1: no; O3: no; D1: no; D2: no; D3: no; S2: no

## 4. Addition (23 Dec 2026): DICTO's note and the inside-out picture

DICTO notes, in his words: "I made exactly that order of error recently, 3113-1331; it may hint at his ability to mentally turn things inside out." Checked exactly here, for what the slip does to a formula:
- k <-> 9 - k on side counts (triangles with hexagons, quadrilaterals with pentagons) turns 3113 into 3113: unchanged.
- triangles with quadrilaterals and pentagons with hexagons turns 3113 into 1331; with (12) it passes the counts: True; it is the same as the value swap 3 <-> 1 and the halves exchanged (rules V, H above).
- So the slip keeps the row balanced and passes every count; it is evidence that the slip is a natural one for a visualiser, not proof of how the row of 8-XXX arose.
- 8-XXXVI through the same picture (complement readings, parts of the parents' duals, the other side of every cut): results/inside_out_xxxvi.md.

FINAL ok
