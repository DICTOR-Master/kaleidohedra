# OEIS Entries 4 and 5: 6H cubic-layer atoms (7 Dec 2026, DICTO: "prepare a worksheet")
entry4_checks.py (FINAL ok, log entry4_checks.out): two methods agree at all 12 atoms of ABCACB to n = 200; the cubic atoms bonded to an
h bilayer are (1,0), (2,1), (4,0), (5,1) and give one sequence = ENTRIES.md Entry 4 data (n = 0..57); its g.f. matches to n = 200; the other
cubic atoms give a different sequence (negative control; = Entry 5's terms). OEIS searched 7 Dec 2026: both term lists not found.
Worksheets: papers/oeis-submissions/working/entry4-6H.html (published privately), entry5-6H.html (built; its check entry5_checks.py running).
With Claude (Anthropic).
entry5_checks.py FINAL ok (log entry5_checks.out): the cubic atoms bonded to the other cubic bilayer give one sequence = ENTRIES.md Entry 5 data; g.f. matches to n = 200; negative control (Entry 4's atoms) differs.
