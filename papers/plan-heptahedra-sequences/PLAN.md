# PLAN: the COUNTS paper of the DICTO Heptahedra (whole shells) — one paper with every count (DICTO 21 Dec 2026, decisions 1a, then 1a again: everything in one counts paper; #126 only cites it)

Purpose: the counting of #126's construction, in its own paper, so #126 stays simple (#126 Version 5 only cites this paper). This paper is the source the OEIS entries and the Palomar entry cite.

Title (advised options to DICTO when drafting; recommended first):
1. Counting the DICTO Heptahedra: Whole Shells, Directions and Corners
2. The DICTO Heptahedra, Shell by Shell: Platonic and Catalan Angle Sequences
3. How Many Directions? The Whole Shells of the DICTO Heptahedra

Lead theorem (theorem-driven): for each one-piece centre set (the five Platonic, then the seven triangle-faced Catalan solids), the number of distinct directions round the solid's axis of the corners of whole shell n (#126 Theorems 7(b), 8: shell n with the window pieces that come in with it) is given by exact formulas: O and C proved for every n (Lean); I and T formulas proved or stated as conjectures with terms proved; D terms proved to a stated shell.

First paragraph (KNOWN / NEW, rule): Known: #126 (the construction, whole shells, Catalan builds, Section 6); Conway and Torquato (2006) for the regular piece; the totient sums that appear (Euler's phi). New: the sequences, their proofs, and the definition of the count on whole shells.

Sections:
1. The construction recalled in one paragraph (#126's sentence quoted), the whole-shell definition (Theorems 7(b), 8), reading R1 (nodes = all corners; angle = direction of the projection to the plane perpendicular to the axis; axis nodes left out). Axes: D (φ,0,1/φ), I (φ,0,1), C and T (1,1,1), O (1,0,0).
2. The Platonic sequences: terms table (shells 0-12), formulas, proofs (Lean module + Palomar entry), the T formula's two residue classes, D without closed form.
3. The gnomon counts of whole shells: corners, edges, faces, chi, per solid; closed forms and proofs.
4. The seven Catalan solids: angle sequences and gnomon counts (same exact method; one kind of piece each, #126 Section 6).
5. Exact checks: no overlaps, no gaps (#126 Th 7(c)), controls; regression against the shells-without-fillers count (method check only, not presented as terms).
6. OEIS: searches (windows from terms 1 and 3, offsets 0/1, symmetry factors, first differences) and the entries proposed; only one-piece centre sets (DICTO 21 Dec).
7. Open directions (rule 21 Dec): closable by us next / open for others; also to Concordance.
Sources checked list; credit line; version line; DICTO mark.

Status of results (21 Dec 2026):
- Whole-shell terms: computed exactly (study 2026-12-21-heptahedra-whole-shells, d3860433d): D to shell 80, I 100, C 120, T and O 200; overlaps 0, gaps 0, controls fail; 88 OEIS searches, no hit.
- Lean: agent running (C, O carry-over; I, T formulas; D terms) — entry heptahedra-angle-shells-lean (private), to cite THIS paper (not #126 v5).
- Catalan: not computed yet.
- Gnomon counts on whole shells (corners, edges, faces, Euler characteristic, the shared polynomial): IN this paper (DICTO 1a); to recompute on whole shells (old worksheet withdrawn), Platonic then Catalan; OEIS search for each.

Order: (1) Lean for Platonic finishes; (2) Catalan terms + checks + OEIS search; (3) draft (obvious-next-questions check first); (4) reading folder (UNFINISHED- if any open item); (5) read ok -> release, then Palomar entry submission, then OEIS worksheets (one entry at a time, complete).

Not in this paper: corner/edge/face apex variants (balance paper), bottle lengths, the film (rebuilt from the proved terms).

LEAN AND PALOMAR (DICTO 21 Dec: "and that would be lean and palomar"): the whole counts paper is a unified blueprint release — every count it states is proved in Lean (formulas for every n where possible; exact terms otherwise, labelled), and it gets ONE Palomar entry covering the angle sequences and the gnomon counts (the heptahedra-angle-shells-lean entry grows into it; rename on DICTO's choice when drafting). Paper and Lean released together; the entry is submitted after the paper's DOI exists.

## Euler (DICTO 22 Dec 2026)
Use the built Euler proof (Michal Wallace's eulers-gem, main proof; Kim Morrison's euler-polyhedron, final layers; Apache-2.0;
studies/2026-12-21-euler-build: standard axioms) for the face, edge and corner counts of the Platonic, Catalan and
(later) Archimedean bodies in this paper, credited in full. Shares the bridge built for #126's PlatonicTypes
(faces with p edges, corners meeting q faces, each edge on two faces, from the convex-hull face sets).

## DECISION CHANGED (DICTO, 24 Dec 2026, "1a two papers, citation table first")
Two papers instead of one: (a) this COUNTS paper = the home of every Platonic heptahedra sequence (T, C, O, I angle formulas, gnomon counts, Catalan solids, distances/corners/faces, Penta-die family) except the dodecahedron's angles; drafted first and released first; (b) a separate DODECAHEDRON paper led by the impossibility theorem (Theorem 15.6), the limit 216 + 108/pi^2 and Theorem 14.2, drafted after round 16; the counts paper cites it. The carbon-cage (Goldberg GP) theorem goes with #126, not in either. First step: exact table of the papers and DOIs cited by every existing DICTO OEIS entry.
