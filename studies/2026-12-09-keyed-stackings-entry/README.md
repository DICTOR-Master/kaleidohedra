# Keyed cells force the stackings: a stronger Palomar entry (DICTO 9 Dec 2026, "all ok go ahead")

With Claude (Anthropic). Answer to Palomar's automated review of the ice entry (dicto-ice-stacking-lean d83aeb7, rejected:
"classifies auxiliary labels on a graph whose stacking is already prescribed … a result connecting the contact rules to
which assemblies or stackings can occur would supply mathematical content"); the metal entry (cf5b069) had the same
weakness (contact geometry as hypotheses). Here the contact geometry is computed and proved in Lean from the cells'
exact coordinates, and the stacking is a conclusion, not a hypothesis. Nothing pushed public, nothing submitted.

Local entry repository: host `~/lean/keyed-stackings-entry` (git, branch main). Lean 4 v4.35.0-rc2, Mathlib v4.35.0-rc2.
Snapshot of the Lean sources at each milestone: `lean/` here.

## Decision: one entry for both (ice and metal)
One entry, namespace `KeyedStackings`. The general part is shared and independent of the cells: exact frame, motions,
the determination of a motion by three corners, the census theorem, contacts in a keyed packing (`Basic`, `Census`,
`Contact`). Each family adds its cell data, per-face kernel checks and its global step. If the ice part grows beyond the
CI budget it can be split off without changing the shared statements.

## Model (what "tiling" and "face-to-face" mean in Lean)
- Frame: point `x` = real point `(x₀, √3 x₁, √(2/3) x₂)`, metric `G = diag(1, 3, 2/3)` (the frame of #131/#133).
  Exact data are integers in units of 1/24 (kernel arithmetic on ℤ is ~5x faster than on ℚ; ℚ version measured and
  dropped).
- `Motion`: `x ↦ L x + T`, real `L` with `Lᵀ G L = G` — exactly the Euclidean isometries of the real points.
- A keyed `Cell` is a list of faces; the cell is the set of points at least as close to the atom (origin) as to each
  face's neighbour `ν` (bisector half-spaces). A `Face` has its corners (cyclic), a class, corner marks and edge marks.
- `KeyedPacking τ M` (copies `M i '' (τ i).set`): distinct copies have disjoint interiors; every face of every copy is
  a face of another copy, corner for corner (`M j '' g.cornerSet = M i '' f.cornerSet`); wherever corner `k` of `g` lies
  on corner `corr k` of `f`, the key fits (`keyFits`: same class, every corner mark meets its partner, marked edges on
  marked edges). `KeyedTiling` adds covering; the theorems need only the packing (so they are stronger).

## Milestone 1 (close-packed cells, #133) — DONE, 9 Dec
All in Lean, standard axioms only (`propext, Classical.choice, Quot.sound`), no `sorry`; host commit 62ddf13.

| theorem | content |
|---|---|
| `determine` | a motion carrying corners 0,1,2 of `g` to corners of `f` is `cand f g p0 p1 p2 (±1)` (cofactor identity, `adj L = det L · G⁻¹LᵀG`) |
| `census` (generic) | a motion carrying the corner set of `g` onto that of `f` is one of `placementsBoth f g` (an algorithm in the statement file) |
| `metal_census` | for the RD/TRD: `R '' g.cornerSet = f.cornerSet ↔ R` is a listed placement (both directions) |
| `metal_counts_*` | placements beyond the face / tilted / admitted / admitted tilted: RD·RD 576/432/144/0, RD·TRD 288/216/72/0, TRD·RD 288/216/72/0, TRD·TRD 216/72/144/0 — totals 1368 / 936 / 432 / 0, as exact_key.py and #133 Theorem 2 |
| `contact`, `metal_contact` | in any keyed face-to-face packing, across every face the neighbour is `M i ∘ p` with `p` an admitted placement (near-side placements excluded by a witness point in both interiors, checked exactly) |
| `metal_tiling_is_stacking` | every keyed face-to-face packing by RD/TRD copies is, up to a motion `Φ`, the cell complex of a close-packed stacking `a`: each copy is `Φ` of the cell of a site (points at least as close to it as to every site within distance one), TRD exactly at h layers, each site's cell exactly one copy |

How (c) is proved (no hypothesis left): per-face kernel checks (`faceOK`, 48 theorems, 4 modules) give census + far side
+ key + a closure check (for every window, keyed symmetry and admitted placement: `Kw w ∘ σ ∘ p = (δ +) ∘ Kw w' ∘ σ'`,
10368 cases, replayed in Python first: logs/metal_closure.log); `step`: a copy sitting at a site has copies sitting at
all 12 neighbours; `layer_unique`: two copies in one layer lie over one position with one window (else a midpoint lies
in both interiors); layers exist up and down; the positions form a stacking; every copy sits at a site (nearest site
within distance < 1 by rounding, ball of radius 1/2 inside every cell by Cauchy–Schwarz, midpoint in both
interiors); the sitting cell equals the local Voronoi cell (box enumeration of site differences within distance one).

Memory/time (host, `build.sh`: 280 s cap, 10 GB cage): per-face check modules 31–57 s, peak 3.6–3.8 GB; counts module
(MetalTheorem) ~35 s, 4.9 GB; all other modules < 10 s, ~3 GB.

## Milestone 2 (ice, #131 + study 2026-12-08-ice-rigidity) — DONE, 9-10 Dec
Data (scripts/ice_data.py, FINAL ok): the four keyed oxygen cells (upper atoms; classes 1 nine-gon, 2 bare hexagon,
3 slanted hexagon, 4 triangle; bump/socket codes 1/2 (h), 3/4 (c)); 16 windows `(up, r1, r2, r3)` (positions of the
layers j-1, j+1, j+2, or j-2, j-1, j+1, relative to the atom's layer) with canonical motions (identity for the four
prototype windows); keyed symmetry groups (6 each); closure across bond faces (2880 checks); the 24 eclipsed placements
excluded: for each, a triangle face of A such that every placement of any cell on it has its atom elsewhere and the
point 2/3 of the way from p's atom to q's atom lies strictly inside both placed cells (found in Python, checked by the
kernel in `excluded`). scripts/ice_local.py (FINAL ok): local cells need squared radius 25/24 (one face neighbour lies at
that distance); 48 redundant near sites, each with a Farkas certificate (three faces), checked in Lean (`farkasOK`).

Lean (all standard axioms): `ice_census`, `ice_counts_*` (16 pairs, totals 3696 placements, 1464 admitted; on bond faces
144 admitted, of which exactly 24 are excluded — cc·cc, cc·ch, ch·cc, ch·ch, 6 each, as ice_place.py), `ice_contact`,
`ice_tiling_is_stacking`. Global argument: `stepI` (bond neighbours, the eclipsed placements refuted by
`excluded_false`), bilayer lattice steps, `height_unique`, heights up and down, windows forced to
`UwP/DwP` (chains of length two, as #131's proof), every copy sits at the nearest atom (finite search + the segment
from the atom of the copy to its nearest atom), the cell equals the local cell (box enumeration + Farkas).
Per-face kernel checks: 16 modules, 11-36 s, ≤ 4.4 GB (logs/ks-icechecks.log); full rebuild 34 modules ≤ 4.9 GB
(logs/ks-rebuild.log); counts 2 modules, 46 s, ≤ 4.8 GB.

## Milestone 3 (Palomar layout, Gate A)
Layout as the Goldberg entry: library `KeyedStackings` with the one definitions module `KeyedStackings/Statement.lean`
(verbatim copy of Challenge's block; `Motion.comp` renamed `compose` to avoid a name clash the compare script
detects), Challenge.lean (768 lines, 26 theorems), Solution.lean (restates each theorem, proved by the library's
primed theorem), comparator.json, formalization.yaml v0.4, README (with "Why it is of interest" answering the review,
"Literature", the modelling notes), CI from the published Goldberg repository (memory headroom: swap + overcommit).
Local commits on the host: faf563e, 8dcc50b. Gate A: scripts/ks-gate.sh (palomar_gate.sh + compare_statements +
expected-fail checks lean/checks/*.lean + git clean); 5 comparator controls in scripts/ks-gate-controls.txt.

**Gate A at 8dcc50b: FINAL ok** (logs/ks-gateA.log): Palomar metadata parser ok, README link ok, source rules ok
(Challenge 768 lines), no native_decide; clean build 173 s on 6 cores (largest process 7.1 GB, cage peak 23.9 GB with
Lake's parallel jobs); axioms 26/26 standard; comparator 1040 s, con-ron, NanoDa and the Lean kernel all accept;
5/5 comparator controls rejected; compare_statements ok; 5/5 expected-fail checks fail (keyless tilted placements
exist, the key alone admits eclipsed placements, a changed count, letters flipped/swapped); git clean.

## Interest-check fixes (Fable's check of 8dcc50b, coordinator 9-10 Dec) — DONE
M2(a) compared `cells_corners_on_faces` (every corner of every face in its cell and on its face's plane, kernel-checked).
M2(b) not built (a KeyedPacking witness needs the disjointness of all cells, i.e. the Voronoi machinery of the
converse); README and yaml say that existence rests on the papers and the exact Python replays, naming the logs.
M3 build.sh (machine details) removed and history squashed to one commit, 49a2abd (helper kept outside the repo).
S1 #133 cited by its version DOI 10.5281/zenodo.24973586. S2 "#133 Theorem 6, first sentence, ideal ratio, proof steps
(1)-(3)"; yaml: Theorem 2 only the counts. S3 compared `ice_eclipsed` (48 admitted on bare hexagons, 24 excluded):
`excluded` and its helpers moved into the statement block (Motion.inv renamed `inverse` in the library to avoid a name
clash). S4 converse and Voronoi wording ("the papers' statement/computation, not formalised"; for packings the converse
needs disjointness against all sites, not covering). S5 "Why it is of interest" leads with the mathematics, review quoted
once; related_formalizations lists the two earlier entries. S6 Jagodzinski, Zhdanov, Ramsdell in full (from #131
refs [1], [2]); no new sources opened. S7 wall_time 9 Dec; CI comment and README memory as recorded (7.1 GB largest
process). M1 wording until #131 v2: "#133 states this as Theorem 6; for ice, #131 v1 left it open (§5) and it is proved
here". O1/O2: not identified in the message I received; not done.

**Gate A at 49a2abd: FINAL ok** (logs/ks-gateA2.log): metadata, sources (Challenge 841 lines), no native_decide; clean
build 183 s (largest process 7.1 GB, cage peak 24.3 GB); axioms 28/28 standard; comparator 1053 s, con-ron, NanoDa and
Lean kernel accept; 7/7 comparator controls rejected; compare_statements ok; 5/5 expected-fail checks fail; git clean.

## Modelling notes (stated in README and formalization.yaml)
- Face-to-face = every face of every copy is a face of another copy corner for corner (corner sets coincide); the
  topological definition and the step from it are not formalised. Covering is not used (theorems hold for packings).
- The conclusions use `localCell S ρ s` (sites within squared distance ρ: 1 metals, 25/24 ice); equality with the full
  Voronoi cell is not formalised.
- The converse "every stacking occurs" is NOT formalised. Precise blocker: it needs the Voronoi property of the cells
  against all sites (Farkas certificates for the near sites of every 5-6-layer window and a bound for far ones), the
  contacts across the ice cells' triangle faces for every window, and covering — a separate project of this size;
  stopped as the coordinator allowed (9 Dec).

## Earlier plan (milestone 1 notes)
1. ICE (#131 + study 2026-12-08-ice-rigidity): cell data of the four keyed oxygen cells (16 windows), census
   (3696 placements, 432 real; 24 eclipsed bare-hexagon placements admitted), the exclusion of the 24 by interior
   witness points (ice_close.py's argument as kernel checks), bilayer step and the global theorem (nearest-site argument
   via cells of the nearest site, since the ball/midpoint bound is tight for ice: covering radius = bond length).
2. Converse ("every stacking occurs"): the cells of every stacking form a keyed face-to-face tiling — needs the Voronoi
   property for non-neighbour sites (Farkas certificates for near sites, box bound for far ones) and covering.
3. Palomar layout: Challenge.lean (definitions block + statements), Solution.lean, comparator.json, formalization.yaml
   v0.4 (with "Why it is of interest" answering the review, and "Literature" in README), CI, Gate A.

## Files
scripts/metal_data.py (cells in the frame), metal_census.py (replay of the Lean census algorithm: 1368/936/432, every
near-side candidate has a witness; FINAL ok), metal_closure.py (keyed symmetry groups, 12 each; closure 10368 checks;
FINAL ok), lean_cells.py (Lean literals), denoms.py (denominators: corners 1/24, matrices 1/54); data/ (generated Lean
literals); lean/ (snapshot); logs/.
