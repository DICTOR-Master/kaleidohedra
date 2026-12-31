# #139: for the next version (nothing released from this note)
1. Addition (30 Dec 2026): which 8-XXVII Goldberg drew. Table 1 gives two readings of 8-XXVII with the row 341-1(10), which are not congruent: the sixth of the truncated octahedron 14-I (Section 4.2; the Lean theorem goldberg8XXVII) and the hexagonal sixth of Section 4.3. Source: study 2026-12-14-goldberg-part4-octahedra, README "8-XXVII drawing: which reading did Goldberg draw? (30 Dec)" (scripts/x27_drawinv.py, results/x27_drawinv_2026-12-30.txt, exact, FINAL ok). Lean: version 2 of the entry (branch v2-x27-drawn, commit 9ecbbc2, built and compared, not public yet; texts corrected in 2133fd3) adds `goldberg8XXVIIhex_fillsSpace`.

   Draft sentence, to end the paragraph "8-XXVII and 8-XXVII-0" of Section 4.3 (after "("bottom removed to eliminate two edges")."):

   Goldberg's figure of 8-XXVII (1981, p. 333) shows this hexagonal sixth, in its triangular prism with the hexagonal prism inside, and its seventeen edges are the edge graph of this piece corner for corner, for 0 < <i>f</i> < 1/3, where each piece is 341-1(10) (at <i>f</i> = 0 and for 1/3 ≤ <i>f</i> ≤ 1/2 the cut is another convex solid: F7, 15 edges at <i>f</i> = 0; F7, 11 edges at 1/3; 224-36 between; F7, 14 edges at 1/2); no parallel view of the sixth of the truncated octahedron of Section 4.2 draws five parallel edges on five lines, as he does. His proportions, though, are those of no member: the medium and the long vertical edges together make the height of the prism for every <i>f</i>, and drawn they make 0.72 of it. In Lean the hexagonal sixth fills space for every <i>f</i> with 0 ≤ <i>f</i> ≤ 1/2 and every height <i>H</i> > 0: <code>goldberg8XXVIIhex_fillsSpace</code> (entry version 2, pending).

   Checked 30 Dec on the built entry (p4v2build1 FINAL ok, 9ecbbc2): goldberg8XXVIIhex_fillsSpace has hypotheses 0 ≤ f, f ≤ 1/2, 0 < H. Write "for every f with 0 ≤ f ≤ 1/2 and every height H > 0", not "for every f". The face formula is not the whole range: checked exactly 30 Dec (Q(sqrt 3), h = H, H = 1 and 3/2) the piece is 341-1(10) only for 0 < f < 1/3 (final review 1 of version 2; texts corrected in 2133fd3).

- 30 Dec 2026 (tie T1, studies/2026-12-14-goldberg-part4-octahedra README "T1 TIE: 8-XXX COLUMNS", commits f032d47d7, 5dab5e519): 8-XXX. (1) Not every tiling is made of hexagonal columns: half-hexagon cross-sections laid in parallelogram strips give a tiling with no hexagonal column along any axis, for every member (Lean goldberg8XXX_tiling_strips; other axes by exact enumeration of face-normal triples and a measure argument). (2) A column has infinitely many fillings: each half-column slides independently along the axis (Lean goldberg8XXX_tiling_slid). Replace the 29 Dec wording that only whole columns slide. Open: whether every tiling is made of half-columns; whether a half-column has one filling up to slides.

- 30 Dec 2026 (tie T2, drawing sweep; studies/2026-12-28-goldberg-division-atlas README "T2 TIE: DRAWING SWEEP PARTS IV AND V", commits 2d2b2eaca, 950eefdb2; drawing-sweep.json): add one honest sentence and a column to the table on how each rebuilt piece compares with Goldberg's drawing (matched / close / not matched, rigid fit of our example member against a wrong-model control). The faces, edges and formula claims are unaffected. For family rows (adjustable members) say that "not matched" concerns the example member only. Part IV: 2 matched (8-V, 8-XXXV), 9 close, 39 not matched, 8-I-1-0 has no drawing; 8-XXX (built from his drawing) is not matched at 3.86 px against a 6.54 px control, so keep "read from the drawing" but do not imply a line-for-line match. Part V: 1 matched (9-XXIII), 9 close, 27 not matched; 9-I-3 and 9-II are one solid in our builds (congruent by a half-turn; his p. 300 remark on different derivations).

## Proposed 31 Dec: affine octahedra remark in Section 4.4 (from DICTO's octahedron kit; placement awaits DICTO, recommended here)
- Exact identity (sympy, studies/2026-12-05-goldberg-revisited/octa_exact.py): an affine image of the regular octahedron,
  corners c +- u, c +- v, c +- w, whose edges v+w, v-w, 2u have equal length and equal angles after sign changes, is exactly a
  similar copy of goldberg8V lam (L = [v+w, v-w, 2u]/2, L^T L = s^2 S(lam)^2, polar decomposition). cos(rhombohedron angle) =
  (lam^2-1)/(lam^2+2), so lam in (0, inf) covers every angle in (0 deg, 120 deg) once; lam = 2 is the yangma pair (60 deg), lam = 1
  four tetrapaks (90 deg).
- Converse (no other affine octahedron fills space alone): OPEN; DICTO's grid survey is numerical evidence only (floats; one
  cap-handling flaw in its corner search noted in the evaluation).
- Lean: small: affine-family statement from goldberg8V_fillsSpace + FillsSpace kept by similarity.
- Lean DONE 31 Dec: branch v3-affine-oct 25af8f5 (base 023280a, unpushed), module P4AffineOct.lean: affineOct_fillsSpace (every
  affine octahedron with the rhombohedral Gram condition, -1/2 < k < 1, any sign choice), affineOct_eq_sim (it is a similar copy
  of goldberg8V lam), rhombohedronAngle_existsUnique, fillsSpace_smul (new). Axioms standard; honesty scan ok. Goes into
  Solution/Challenge lists with the version.
- Credit wording (DICTO 31 Dec): the construction 8-V is Goldberg's (1981, Section 3); the characterisation (affine octahedra with
  the rhombohedral frame condition = similar copies of 8-V) is ours, proved in Lean; the converse is DICTO's conjecture (survey =
  numerical evidence only). Converse study decided, starts after the yangma paper.
