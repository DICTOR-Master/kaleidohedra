# Keyed Cells Force the Stackings: Ice and the Close-Packed Metals in Lean

A Lean 4 / Mathlib formalisation: **every keyed face-to-face tiling of space by the keyed cells of DICTO's papers #131
(ice) and #133 (close-packed metals) is a stacking**, proved from the cells' exact coordinates and the key. The contact
geometry is computed and checked in Lean; the stacking is a conclusion, not a hypothesis.

Sources: DICTO, *A Key for the Close-Packed Stackings* (paper #133: the counts of Theorem 2; Theorem 6, first
sentence, at the ideal ratio, with its proof steps (1)–(3)), DICTO DOI:
[10.5281/zenodo.24973586](https://doi.org/10.5281/zenodo.24973586); DICTO, *Four Cells Build Every Ice Stacking*
(paper #131, Version 1: the four keyed oxygen cells and their key, Section 5), DICTO DOI:
[10.5281/zenodo.24962889](https://doi.org/10.5281/zenodo.24962889). #133 states the rigidity as Theorem 6; for ice,
#131 v1 left it open (Section 5) and it is proved here.

Author and maintainer: DICTO. The statements and proofs were written with Claude (Anthropic); see `formalization.yaml`,
section `automation`.

To submit an entry to Palomar, use the form at <https://submit.palomar-registry.org/>.

**Known, new, and the question answered.** The stackings of close-packed metals and of ice are written as words in h
and c (Jagodzinski's notation); their atoms' Voronoi cells are the rhombic and trapezo-rhombic dodecahedra (metals) and
four oxygen cells (ice). Papers #133 and #131 mark these cells with a key (marks on faces, corners and edges) and claim
that the key forces the stacking. New here: a machine-checked proof that **in every face-to-face packing by copies of
the keyed cells in which the key fits wherever two faces meet, the copies are, up to one isometry, exactly the cells of
the sites of a stacking**, together with the exact census of all placements of one cell on another. Question answered:
do the contact rules alone decide which assemblies occur? Yes: only the stackings, each with every cell in its place.

## Why it is of interest

The mathematics: a classification of all keyed face-to-face packings of explicit polyhedra. For two families of
explicit polyhedra with marked faces (the rhombic and trapezo-rhombic dodecahedra of the close-packed metals, and the
four oxygen cells of ice), every face-to-face packing in which the marks fit is, up to one isometry, the cell complex
of a stacking — and the proof starts from the exact coordinates: the complete census of placements of one cell on
another (1368 and 3696), which of them the key admits, and the global argument that turns local contacts into layers.
The ice case contains a step the key alone does not settle: 24 of the 48 placements it admits on bare hexagons occur in
no stacking (two c-cells eclipsed), and they are excluded only by the geometry (a copy covering an adjacent triangle
would overlap); `ice_eclipsed` counts them and `ice_tiling_is_stacking` uses their exclusion. This entry proves from
coordinates what the two earlier entries (dicto-ice-stacking-lean, dicto-metal-stacking-lean) assumed, answering
Palomar's review of the first, which asked for "a result connecting the contact rules to which assemblies or
stackings can occur".

## The results

```lean
theorem metal_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ k m n, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE ∧
        (τ i = trd ↔ letter a k = true)) ∧
      ∀ k m n, ∃! i, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE

theorem ice_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a j, letter a (if up then j + 1 else j - 1))) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE
```

28 compared theorems (namespace `KeyedStackings`):

| Lean | Statement |
|---|---|
| `cells_corners_on_faces` | sanity of the data: every corner of every face lies in its cell and on its face's bisector plane |
| `metal_census`, `ice_census` | a motion carries the corners of face `g` onto those of face `f` iff it is a listed placement |
| `metal_counts_*` (4) | placements / tilted / admitted / admitted and tilted, per pair: RD·RD 576/432/144/0, RD·TRD 288/216/72/0, TRD·RD 288/216/72/0, TRD·TRD 216/72/144/0 (totals 1368/936/432/0, #133 Theorem 2) |
| `ice_counts_*` (16) | placements / admitted per pair of ice cells (totals 3696 / 1464) |
| `ice_eclipsed` | 48 placements admitted on the bare hexagons of the ice cells, of which exactly 24 are excluded geometrically |
| `metal_contact`, `ice_contact` | in a keyed packing every face is covered by a copy placed by an admitted placement |
| `metal_tiling_is_stacking` | keyed RD/TRD packings are close-packed stackings, TRD exactly at h layers, every site's cell one copy (#133 Theorem 6, first sentence, ideal ratio, proof steps (1)–(3)) |
| `ice_tiling_is_stacking` | keyed ice packings are ice stackings, each atom's cell of its two letters, every atom's cell one copy (left open in #131 v1, Section 5; proved here) |

## The model, and what is and is not formalised

- **Space and motions.** Points are written in the frame `(x₀, √3 x₁, √(2/3) x₂)` with Gram matrix `G = diag(1, 3, 2/3)`;
  a `Motion` is `x ↦ L x + T` with `Lᵀ G L = G`, i.e. a Euclidean isometry written in the frame.
- **Cells.** A cell is the set of points at least as close to its atom as to the neighbour of each of its faces; its
  faces, corners and marks are exact data (integers in units of 1/24); `cells_corners_on_faces` checks that every
  listed corner lies in its cell and on its face's plane. That these are the Voronoi cells of the stackings is the
  papers' computation (#131 Theorem 1; classical for close packings), not formalised here; the theorems are about
  these explicit cells.
- **Face-to-face** is stated as: every face of every copy is a face of another copy *corner for corner* (the corner
  sets coincide). For convex polygons this is the same as the faces coinciding; the usual topological definition of a
  face-to-face tiling (intersections are faces) is not used, and the step from it to corner-for-corner coincidence is
  not formalised. Disjoint interiors are used; covering is not needed (so the theorems hold for packings).
- **The cell of a site** in the conclusions is `localCell S ρ s`: the points at least as close to `s` as to every site
  within squared distance `ρ` (`ρ = 1`, the twelve nearest neighbours, for the metals; `ρ = 25/24` for ice). That this
  local cell is the Voronoi cell of the site is the papers' computation (#131 Theorem 1; classical for close
  packings), not formalised here.
- **Existence.** No keyed packing is constructed in Lean: that keyed packings exist (the stacking tilings themselves)
  rests on the papers and on DICTO's exact Python replays of the true contacts (exact_key.py and ice_place.py:
  every true contact of every stacking window is an admitted placement; logs metal_census.log, metal_closure.log,
  ice_place.log, ice_data.log). The theorems say what any keyed packing must be.
- **Not formalised: the converse.** That every stacking occurs is the papers' statement, not formalised here. For
  packings (as here) it would need the disjointness of each cell from the cells of *all* other sites (the Voronoi
  property beyond distance `ρ`: Farkas certificates for the near sites of every five- or six-layer window and a bound
  for the far ones) and the contacts across the ice cells' triangle faces for every window; covering is not needed.

## Proof structure

Exact data are integers; the finite checks run in the kernel (`decide +kernel`, standard axioms only), split per face
to keep memory below 5 GB per module. `determine`: a motion is fixed by three corners of a face (cofactor identity).
`census`: the listed placements are all of them. `contact`: in a packing, census + witness points + the key.
Per-face kernel checks (`faceOK`) also verify a *closure* property: for every window of a site, every keyed symmetry
and every admitted placement across a bond face, the neighbour is the canonical cell of the neighbouring site. The
global argument (`MetalMain`, `IceTheoremAux`): copies sit at sites; every neighbour of a sitting copy sits; one
position and one window per height (midpoints of nearest points of different positions lie inside both cells); the
positions form a stacking; every copy sits at a site (metals: a site within distance < 1 and a ball of radius 1/2 in
every cell; ice: the nearest atom, found in a finite set); the sitting cell equals the local cell (box enumeration and,
for ice, 48 Farkas certificates).

## Building

```
lake exe cache get   # Mathlib v4.35.0-rc2
lake build           # KeyedStackings, Challenge, Solution
./scripts/verify-comparator.sh
python3 scripts/compare_statements.py Challenge.lean Solution.lean .
```

Recorded in a clean build (Gate A, 6 cores): 173 s; largest process 7.1 GB; with Lake's parallel jobs the whole
build peaked at 24 GB. Built one at a time, each module stays below 5 GB and the slowest (kernel checks) take about
one minute.

## Literature

- DICTO, *A Key for the Close-Packed Stackings* (paper #133), DICTO DOI 10.5281/zenodo.24973586 — the key; the
  counts of Theorem 2 and Theorem 6 (first sentence, ideal ratio, proof steps (1)–(3)) are formalised here.
- DICTO, *Four Cells Build Every Ice Stacking* (paper #131, Version 1), DICTO DOI 10.5281/zenodo.24962889 — the four
  keyed oxygen cells and their key; Version 1 left their rigidity open (Section 5); it is proved here.
- DICTO, earlier Lean entries dicto-ice-stacking-lean and dicto-metal-stacking-lean (the combinatorial word/stacking
  correspondence on a prescribed stacking); this entry proves from coordinates what those entries assumed.
- H. Jagodzinski, Eindimensionale Fehlordnung in Kristallen und ihr Einfluss auf die Röntgeninterferenzen, Acta
  Crystallographica 2 (1949) 201–207 — the h/c notation.
- G. S. Zhdanov, Doklady Akademii Nauk SSSR 48 (1945); L. S. Ramsdell, Studies on silicon carbide, American
  Mineralogist 32 (1947) 64–82 — the numerical stacking symbols.

## Licence

Apache-2.0 (see `LICENSE`).
