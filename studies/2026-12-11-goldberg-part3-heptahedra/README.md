# Goldberg Revisited, Part III: the heptahedra (7-I to 7-XXXV) — study, step 1

For DICTO, not for publication. 11 December 2026. Source: M. Goldberg, *On the space-filling heptahedra*, Geom. Dedicata 7
(1978) 175–184 (received 9 Nov 1976), read page by page from the page images (OCR checked by eye; e.g. "~r" is π).
Order of work (DICTO 10 Dec): Goldberg in his own order; Part III after the Lean roadmap L1–L5 (done 11 Dec). Computation,
checking and drafting with Claude (Anthropic).

> **Status box.** Step 1 DONE: the table transcribed (data/table.json): 56 symbols (35 classes 7-I … 7-XXXV and their
> variants -s, -s-0, -0, -1, -2), each with Federico number, edges and Goldberg's derivation. Constructions are in the text
> (Sections 4–5) for all but the prisms 7-I … 7-IX (the pentagon types of Kershner and James).
> Step 3 begun (Lean, on the Part II library, branch part3-dev of a copy of the Part II entry): lean/HeptaHalf.lean
> `fillsSpace_half` (a half of a space-filler by a plane whose sides a symmetry of it exchanges fills space);
> lean/Hepta7XVI.lean `goldberg7XVI_fillsSpace`: every half of every parallelepiped by every plane through its centre
> fills space (7-XVI; 7-XVII, the half of a rhombohedron, is a member); axioms propext, Classical.choice, Quot.sound.

## Points to settle (not claims; decided by the exact constructions of step 2)

1. Federico types: the text (Section 3) says "of the 34 possible types of heptahedra, only 16 types have been found"; the
   table carries 17 distinct Federico numbers (11, 12, 13, 18, 20, 22, 23, 24, 25, 28, 29, 30, 36, 40, 42, 43, 44).
2. The text says "the 13 space-fillers of this type [F23]"; the table has 17 symbols with F23 (7-I … 7-IX, the five -s,
   7-XII, 7-XX, 7-XXI).
3. The text (Section 4) names "7-XI and 7-XI-0"; the table has 7-XI only.
4. Each symbol's edge count fixes its corner count (E − 5, as Goldberg notes); the Federico number fixes the combinatorial
   type: both are checked on each exact piece. Federico's own list (Geom. Dedicata 3 (1975) 468–481) is needed for item 1.

## Plan (small steps, as Parts I and II)

1. Transcription (done).
2. Exact construction of each class in Goldberg's free parameters (as Part II: a convex hull of corners), with face count,
   edges, combinatorial type, and a check that the stated number of copies rebuilds the stated parent solid.
3. Lean, class by class, reusing the Part I/II library (`FillsSpace`): first the prisms 7-I … 7-IX (a prism over a plane tiler
   fills space), then the halvings and quarterings of solids already proved to fill space in Parts I and II.
4. Draft, scope check, his read.
