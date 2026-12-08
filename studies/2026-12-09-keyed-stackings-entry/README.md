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

## Remaining (next milestones)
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
