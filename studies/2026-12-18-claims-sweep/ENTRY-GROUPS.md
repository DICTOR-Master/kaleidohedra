# Lean entry groups from the claims-sweep triage (records 3-82), merged, smallest first (18 Dec 2026)
Sources: triage-003-039.txt, triage-040-060.txt, triage-061-082.txt (each with its own group list). Effort: S about an
afternoon per item, M a few days, H large. "Unblocks" = papers whose corrected version can then cite Lean.

| # | group | effort | unblocks | library home |
|---|---|---|---|---|
| 1 | Stacking words: Hexagonality Law lemma on repeating c/h words; Fibonacci share 1/φ² of h; polytypes up to 8 layers; LPSO and fault hexagonalities; ANNNI linear iff J2 = J3 = 0; lithium bound | S | 041, 044, 042, 043, 046, 047, 048 | StackingGeometry / DictoStacking |
| 2 | Golden numbers: "not a power of φ" by norm; φ⁹ and volume identities; minimal polynomials (079 corrected, 080); field facts | S | 003, 004, 005, 021, 022, 034, 079, 080 | VacuusResonus/GoldenThree, FourD |
| 3 | Angles: 360° closures, rational independence (019), TI excluded from tilings with truncated tetrahedra (051), 054 totient check (018 already proved) | S | 006, 007, 018, 019, 034, 051, 054 | Dehn5Angles, Dehn8Indep, Packets |
| 4 | Golden Dehn-zero cuts (077 Prop 2.6) and the Dehn lines of the sweeps (Thms 1.1, 1.2) | S-M | 077 | DehnCanon (the Dehn entry) |
| 5 | Lattice counts by decide: index-13 sublattices, periodic thirteens, Jewel tilings | S | 012, 014, 015, 024, 028 | LoopEquality, GET |
| 6 | Harmonic silence: 076 Thms (A)-(E), Q-values of 071 and 077 | S each | 071, 076, 077 | new |
| 7 | Exact ℤ[φ] solids: golden cycle completion, PiTet chain, TI Star tables, OG family facts, kit volumes; and replace the vacuous scale_eq statements | S items, M in all | 009, 010, 011, 016, 022, 026, 034, 051-053, 055-057, 060, 071, 074 | DictoNesting (Cycle, Chains, CoreCyc, Vol) |
| 8 | 4D: golden-cut sections (079 b, c), 120-cell counts and layers (040) | S-M | 040, 079 | FourD, DehnHadwiger data |
| 9 | Narcissus and Covenant | S-M | 058, 059 | Tower, Polar, DehnCanon |
| 10 | Window Law and diamond-network counts | M | 046, 049, 073 | HaggSum, LoopEquality, NeighbourRule |
| 11 | AXE, CLEO, FUJI and the Chain of Karma | M | 005, 018, 019, 023 | Dehn4-6, Aristotle44 |
| 12 | Jewel, Sunstar, Hexa; OCD Stella and OG on stackings; zonohedra | M | 008, 012, 025, 027-031 | various |
| 13 | Octet tilings by truncated tetrahedra (positive half); HexOct; first-order locking | M (HexOct main H) | 066, 075, 077, 082 | DictoStacking window lemma |
| 14 | Large: dissection-shell framework, Swap Rule per crystal family (weight walks), packings without overlap, polar-spike fill, Dehn nonzero for the OG family, 600-cell atlas | H | 003, 004, 007, 013, 021, 023, 032-039, 051, 053, 055, 056, 071, 081 | new frameworks |

Claims that stay exact computation, not Lean (E): e.g. the "no one-piece period" half of 077 Thm 2.4 (needs SAT
proof certificates), large hull searches, mesh booleans. Wording-only claims (W): measured data, observations.
