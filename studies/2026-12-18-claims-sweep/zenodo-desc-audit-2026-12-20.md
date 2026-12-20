# Zenodo description audit, versions of 20 December 2026

Method: each meta.json description (HTML stripped) read sentence by sentence against the
new version's "Version N corrects" paragraph, its abstract, and a text diff of the previous
version's paper.html against the new paper.html. Only sentences that contradict or overstate
the new version are changed. Fixed copies: meta-fixed.json next to meta.json (description
only; all other fields identical). Nothing written to Zenodo. Machine names / home paths:
none found in any of the eight descriptions (ocd-chorus names the public GitHub study path, which is fine).

## 25431888 face-to-face/v3 — no change
Checked: Table 2 caption claim and the loose three-pyramid set are not in the description;
"screening, complete to two pieces and restricted beyond" matches v3.

## 25431901 2026-11-05-keyed-narcissus/v2 — 1 change
- OLD: We check both theorems on the actual solids (sampling, and a SAT search over all six-layer sequences).
- NEW: We check both theorems on the actual solids (sampling, and a SAT search on finite blocks over all six-layer sequences).
  (v2 abstract wording)

## 25431906 2026-11-04-hexoct-narcissus/v2 — 1 change
- OLD: We also give the Dehn invariants of every HexOct piece exactly: 36(5/24 − λ) ⊗ β for the h pieces (zero from λ = 5/24 on) and 24(3/8 − λ) ⊗ β for the c pieces, with β = arccos(1/√3).
- NEW: We also give the Dehn invariants of every HexOct piece, computed exactly along the walk: for λ ≥ −1/8 they are 36(5/24 − λ) ⊗ β for the h pieces (zero from λ = 5/24 on) and 24(3/8 − λ) ⊗ β for the c pieces, with β = arccos(1/√3); below −1/8 they follow two other lines, down to zero at the start of the walk.
  (v2 abstract wording; the old sentence is what Theorem (d) corrected)

## 25431912 golden-cuts-beyond-plato/v3 — 1 change
- OLD: Slice a four-dimensional cube, the tesseract, straight across its longest diagonal and every slice is a tetrahedron with its corners cut off.
- NEW: Slice a four-dimensional cube, the tesseract, straight across its longest diagonal and every slice between its two middle layers of corners is a tetrahedron with its corners cut off.
  (v3 body wording; this is the opening sentence v3 says it limits)
- Note, not changed (title field, not description): the record title "All Five Golden Pairs Are Slices of Four-Dimensional Solids" while the description says four of five are slices of regular solids and the cubes come from the rectified tesseract. The paper's own title is the same, so left as is.

## 25431918 golden-bodhi-pyrochlore/v5 — 1 change
- OLD: But it has no face-to-face tiling by golden rhombohedra: for one size, its walls fix the edge at a rational multiple of φ and a Galois-conjugate count then demands a negative number of oblate rhombohedra (exact; the counting step checked independently); and a face-to-face tiling cannot mix sizes.
- NEW: But it has no periodic face-to-face tiling by golden rhombohedra of one size: its walls fix the edge at a rational multiple of φ and a Galois-conjugate count then demands a negative number of oblate rhombohedra (exact; the counting step checked independently; for tilings that are not periodic the averaging argument is a sketch); and, if the region is connected (checked in floating point), a face-to-face tiling cannot mix sizes.
  (the "if the region is connected" clause is the v5 abstract's wording; "periodic ... of one size" and "the averaging argument ... is a sketch" are from v5 §7)
- Flag for the paper: the v5 ABSTRACT still says "it has no face-to-face tiling by golden rhombohedra: for one size ..." without "periodic", although the v5 note and body limit it to periodic tilings. If the description should match the abstract word for word, drop the "periodic"/"sketch" part and keep only the connected clause.

## 25431932 ocd-chorus/v5 — 1 change
- OLD: Minimal removal therefore thins the spine to a three-gap chain beyond |h| = 12.81, and staying pure Fibonacci costs at least one extra ring at each such point.
- NEW: At these first four departure points (computed) minimal removal therefore thins the spine to a three-gap chain beyond |h| = 12.81, and staying pure Fibonacci costs at least one extra ring at each such point.
  (v5 abstract wording; the 53/54-point counts are not in the description)

## 25431947 2026-10-23-exact-vs-dissection/v2 — no change
All sentences agree with v2 (v2 adds detail and Lean; no claim narrowed).

## 25432170 magnets/v3 — 3 changes
- OLD: ... while the shells of neighbours differ by up to 5%.
- NEW: ... while the shells of neighbours differ by up to 4.8% (to six bonds).
  (v3 abstract)
- OLD: We call this the Loop Equality (computed, conjecture for all lengths).
- NEW: We call this the Loop Equality; computed here through length 34, it is proved for every length, at every site and on every stacking in #102 (DICTO DOI 10.5281/zenodo.24037664).
  (v3 abstract; stale since v2, which made it a theorem via #102)
- OLD: Theorems 1 and 2 are proved in the paper and checked from explicit coordinates; the Loop Equality is computed through length 34 and stated as a conjecture for all lengths; sources are listed.
- NEW: Theorems 1 and 2 are proved in the paper and checked from explicit coordinates; the Loop Equality is computed here through length 34 and is a theorem since #102; sources are listed.
  (v3 heading "Loop Equality (computed here; a theorem since #102)")
