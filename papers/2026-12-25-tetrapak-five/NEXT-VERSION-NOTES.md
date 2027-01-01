# Tetrapak-five: notes for the next version

## Proposed 31 Dec: new section "The five-tetrapak solid as a shadow of the tesseract" (from DICTO's five-24ths kit; placement awaits DICTO, recommended here)
All exact (scripts in kit-evaluation-3112/):
- Parallelepiped: five = {0 <= x+y, x-y, x+z <= 2} cut by x - z <= 2; the parallelepiped (volume 4) is six tetrapaks in exactly one
  way, the five pieces plus the corner tetrapak conv{(1,-1,-1),(1,1,-1),(2,0,-2),(2,0,0)} (volume 2/3).
- Shadow: projecting [0,1]^4 along (1,1,1,1) (rows (1,1,-1,-1),(1,-1,1,-1),(1,-1,-1,1)) sends the 24 order simplices onto the
  24 tetrapaks of the rhombic dodecahedron; the shadow of the order polytope O(P) is a convex union of e(P) tetrapaks.
  Table: chain -> tetrapak; e = 2 -> two; e = 3 -> three; 3-chain + point -> fourA; 2+2 -> fourB; N -> five.
- Liu Hui's qiandu, yangma, bienao are the three-element order polytopes (1/2, 1/3, 1/6).
- O(N) (volume 5/24) cannot tile the tesseract in any position (n * 5/24 = 1 impossible); says nothing about 4-space (open).
- Goldberg: five is not an affine image of 7-XXXV (same type; five has three pairs of parallel faces, 7-XXXV two); no other
  heptahedron of Part III has its type (all parameters for prisms, 7-XVI, 7-XVII and fixed solids; grid members for the rest).
- A second periodic six-copy tiling (DICTO's kit): neighbours 7,7,8,8,8,8, whole faces 7,7,5,5,5,5 (two copies completely face to
  face); our Theorem 5 tiling: 8,8,8,8,10,10 and 5,5,4,4,3,3. The paper's Section 7 sentence describes ours only; keep it so.
- Prior art: Stanley 1986 (order polytopes, triangulation); tesseract vertex-first projection = rhombic dodecahedron (known);
  "shadow of an order polytope" and its link to tetrapak complexes not found in the sources checked (seven web searches,
  arXiv 2304.10186, 1811.12176 abstracts, Wikipedia, MathWorld). Not yet read: Stanley 1986 itself; Goldberg, Geom. Dedicata 9 (1980).
- Lean, in order: five_parallelepiped (small); shadow_orderPolytope_N (medium); second tiling as a Cert (only if the paper states it).

## Lean done 31 Dec (branch v2-shadow of tetrapak-five-lean, 54c13a8 on base 99e18a7; unpushed; two new files only)
- `five_parallelepiped`: five = ppd ∩ {x0 − x2 ≤ 2}, cornerC is a tetrapak (half turn (x,y,z) ↦ (2−x, y, −z)), ppd = five ∪ cornerC,
  disjoint interiors (plane x − z = 2). Parallelepiped.lean.
- `shadow_orderPolytope_N`: shadowMap '' O(N) = five, rows (−1,−1,1,1), (−1,1,−1,1), (−1,1,1,−1); with the evaluation's rows
  (1,1,−1,−1), (1,−1,1,−1), (1,−1,−1,1) the image is −five (`shadow_orderPolytope_N_eval`). Shadow.lean.
- Axioms propext, Classical.choice, Quot.sound; honesty scan ok. Challenge/comparator untouched (go in with the version).

## Palomar automated review of v1 (99e18a7), received 1 Jan 2027
No blocking problems. One comment, checked and correct: the submission notes list 15 compared theorems, but comparator.json at 99e18a7 compares 17; `five_tiles` (the five-piece solid tiles space without the face-to-face condition) and `enum_le4` (finite enumeration of convex unions of generated cells, up to four) were left out of the notes. Next version: the notes list all 17, and keep the stated limitation that the reduction from arbitrary complexes, needed for minimality, is not formalised.
