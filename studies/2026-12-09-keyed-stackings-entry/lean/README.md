# Keyed Cells Force the Stackings: Ice and the Close-Packed Metals in Lean

A Lean 4 / Mathlib formalisation: **every keyed face-to-face tiling of space by the keyed cells of DICTO's papers #131
(ice) and #133 (close-packed metals) is a stacking**, proved from the cells' exact coordinates and the key. The contact
geometry is computed and checked in Lean; the stacking is a conclusion, not a hypothesis.

Sources: DICTO, *A Key for the Close-Packed Stackings* (paper #133, Theorems 2 and 6), DICTO DOI:
[10.5281/zenodo.24973585](https://doi.org/10.5281/zenodo.24973585); DICTO, *Four Cells Build Every Ice Stacking*
(paper #131, Section 5 and the rigidity of the keyed cells), DICTO DOI:
[10.5281/zenodo.24962889](https://doi.org/10.5281/zenodo.24962889).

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

Palomar's review of the earlier ice entry (dicto-ice-stacking-lean) found that its main theorem "classifies auxiliary
labels on a graph whose stacking is already prescribed" and asked for "a result connecting the contact rules to which
assemblies or stackings can occur", where "a compared result could establish which physical contacts realize the
abstract matchings". This entry does exactly that, for ice and for the close-packed metals:

1. **Which physical contacts exist** (`metal_census`, `ice_census`, `*_counts_*`): from the exact corners, a motion of
   space carries one face onto another corner for corner if and only if it is one of the listed placements, so the
   census is proved complete, not assumed: 1368 placements of one close-packed cell on another (936 tilting the
   layers), 3696 for the ice cells. The counts of placements the key admits are kernel-checked: 432 for the metals,
   none tilted; 1464 for ice.
2. **Which contacts a packing can use** (`metal_contact`, `ice_contact`): in any keyed face-to-face packing, across every
   face the neighbour is placed by an admitted placement (placements on the wrong side are excluded by exact witness
   points in both interiors).
3. **Which assemblies occur** (`metal_tiling_is_stacking`, `ice_tiling_is_stacking`): the packing is the cell complex of
   a stacking. For ice this includes the step the key alone does not settle: the 24 placements it admits on bare
   hexagons that occur in no stacking (two c-cells eclipsed) cannot occur, because the copy covering an adjacent
   triangle would overlap (kernel-checked witness points); and the layer indexing that the papers presupposed is proved
   (one position and one window per height, every copy at a site, nearest-site argument).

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

26 compared theorems (namespace `KeyedStackings`):

| Lean | Statement |
|---|---|
| `metal_census`, `ice_census` | a motion carries the corners of face `g` onto those of face `f` iff it is a listed placement |
| `metal_counts_*` (4) | placements / tilted / admitted / admitted and tilted, per pair: RD·RD 576/432/144/0, RD·TRD 288/216/72/0, TRD·RD 288/216/72/0, TRD·TRD 216/72/144/0 (totals 1368/936/432/0, #133 Theorem 2) |
| `ice_counts_*` (16) | placements / admitted per pair of ice cells (totals 3696 / 1464) |
| `metal_contact`, `ice_contact` | in a keyed packing every face is covered by a copy placed by an admitted placement |
| `metal_tiling_is_stacking` | keyed RD/TRD packings are close-packed stackings, TRD exactly at h layers, every site's cell one copy (#133 Theorem 6, all steps) |
| `ice_tiling_is_stacking` | keyed ice packings are ice stackings, each atom's cell of its two letters, every atom's cell one copy (#131 rigidity) |

## The model, and what is and is not formalised

- **Space and motions.** Points are written in the frame `(x₀, √3 x₁, √(2/3) x₂)` with Gram matrix `G = diag(1, 3, 2/3)`;
  a `Motion` is `x ↦ L x + T` with `Lᵀ G L = G`, i.e. a Euclidean isometry written in the frame.
- **Cells.** A cell is the set of points at least as close to its atom as to the neighbour of each of its faces; its
  faces, corners and marks are exact data (integers in units of 1/24). That these are the Voronoi cells of the
  stackings is the papers' (classical) input and is not re-derived here; the theorems are about these explicit cells.
- **Face-to-face** is stated as: every face of every copy is a face of another copy *corner for corner* (the corner
  sets coincide). For convex polygons this is the same as the faces coinciding; the usual topological definition of a
  face-to-face tiling (intersections are faces) is not used, and the step from it to corner-for-corner coincidence is
  not formalised. Disjoint interiors are used; covering is not needed (so the theorems hold for packings).
- **The cell of a site** in the conclusions is `localCell S ρ s`: the points at least as close to `s` as to every site
  within squared distance `ρ` (`ρ = 1`, the twelve nearest neighbours, for the metals; `ρ = 25/24` for ice). That this
  local cell equals the full Voronoi cell (all sites) is true but not formalised.
- **Not formalised: the converse** ("every stacking occurs", i.e. the cells of every stacking form a keyed face-to-face
  tiling). The blocker is precise: it needs the Voronoi property of the cells against all sites, not only those within
  distance `ρ` (Farkas certificates for the near sites of every five- or six-layer window plus a bound for the far ones),
  the contacts across the triangle faces of the ice cells for every window, and covering; none of it is hard in
  principle, but it is a separate project of the same size as this one. The papers state the converse; this entry
  proves the direction the review asked for.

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

Peak memory per module ≤ 5 GB; the slowest modules (kernel checks) take ≤ 1 minute each.

## Literature

- DICTO, *A Key for the Close-Packed Stackings* (paper #133), DICTO DOI 10.5281/zenodo.24973585 — the key, the
  placement census (Theorem 2) and the rigidity theorem (Theorem 6) formalised here.
- DICTO, *Four Cells Build Every Ice Stacking* (paper #131), DICTO DOI 10.5281/zenodo.24962889 — the four keyed oxygen
  cells and their key; the rigidity of the keyed cells (study of 8 December 2026, for the paper's next version).
- DICTO, earlier Lean entries dicto-ice-stacking-lean and dicto-metal-stacking-lean (the combinatorial word/stacking
  correspondence; superseded in scope by this entry, which derives their hypotheses).
- The h/c notation is Jagodzinski's (1949); the numerical symbols are Zhdanov's (1945) and Ramsdell's (1947).

## Licence

Apache-2.0 (see `LICENSE`).
