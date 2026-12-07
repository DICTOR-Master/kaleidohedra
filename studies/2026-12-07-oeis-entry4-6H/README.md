# OEIS Entries 4 and 5: 6H cubic-layer atoms (7 Dec 2026, DICTO: "prepare a worksheet")
entry4_checks.py (FINAL ok, log entry4_checks.out): two methods agree at all 12 atoms of ABCACB to n = 200; the cubic atoms bonded to an
h bilayer are (1,0), (2,1), (4,0), (5,1) and give one sequence = ENTRIES.md Entry 4 data (n = 0..57); its g.f. matches to n = 200; the other
cubic atoms give a different sequence (negative control; = Entry 5's terms). OEIS searched 7 Dec 2026: both term lists not found.
Worksheets: papers/oeis-submissions/working/entry4-6H.html (published privately), entry5-6H.html (built; its check entry5_checks.py running).
With Claude (Anthropic).
entry5_checks.py FINAL ok (log entry5_checks.out): the cubic atoms bonded to the other cubic bilayer give one sequence = ENTRIES.md Entry 5 data; g.f. matches to n = 200; negative control (Entry 4's atoms) differs.

## 8H SiC (Zhdanov (44), ABACBABC) site sequences (sic8h.py, FINAL ok; control: 6H hexagonal = A403066 start). Four distinct sequences, 4 atoms
each; OEIS searched 8 Dec 2026 (first 10 terms): ALL FOUR NOT FOUND -> new candidates (Entries 6-9), to prepare one or two at a time after
A403066 / A403291 and Entry 5 clear: h atoms 1,4,12,24,42,64,92,124,162,208 (differs from diamond A008253 at n = 9: 208 vs 204); c atoms
beside h (two classes, lower/upper) 1,4,12,24,43,65,94,129,... and 1,4,12,25,43,66,94,127,...; middle c atoms 1,4,12,24,42,66,96,130,...
Checks still to do before any worksheet: second method (geometric count) to n = 200, g.f., the c-class bond directions.
8H checks (sic8h_checks.py, FINAL ok, log sic8h_checks.out): methods agree at all 16 atoms to n = 200; four classes of 4 atoms; each has an
empirical g.f. numerator(degree 18, palindromic) / ((1-x)^2 (1-x^16)), checked to n = 200. Bond directions: class "1,4,12,25,43,66,..." =
cubic atoms whose interlayer bonds go to the HEXAGONAL bilayer (like A403291); class "1,4,12,24,43,65,..." = cubic atoms beside h bonded to
the next CUBIC bilayer; "1,4,12,24,42,64,92,124,162,208" = hexagonal atoms; "1,4,12,24,42,66,96,130" = middle cubic atoms (both bonds to c).
Ready for worksheets once DICTO reserves four numbers.

Third method, from the heptahedron model (studies/2026-12-07-ice-heptahedra/scripts/cells_count.py, FINAL ok; control 3C = diamond
1,4,12,24,42,64,92): cells counted shell by shell, neighbours = cells sharing a face with >= 6 corners (the bond faces), no bond lengths
used. 8H: the same four classes and the same terms to n = 6 (1,4,12,24,43,65,94 / 1,4,12,25,43,66,94 / 1,4,12,24,42,64,92 /
1,4,12,24,42,66,96). Limited to n = 6 by the patch (lateral range 4); enough to confirm that the model's cells give the sequences.
