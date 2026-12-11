# Bag of tricks (DICTO's methods toolkit, started 21 November 2026)

What we reach for, cheapest decisive test first. Each line: the trick, what it decides, where it was used.

## Tests that decide quickly
- **Dehn packet** (Σ length ⊗ angle mod Qπ): a solid that fills space alone has packet zero; a mixed tiling needs packets cancelling in proportion. Studies 2026-11-04-dehn-screen, 2026-11-21-packet-screen; #113, #116.
- **Edge-ring (local angle) test**: around every edge the angles must sum to 2π (π on a face). Kills tilings the packet allows (B3 permutohedron; the 12:1 and 20:1 icosahedral pairs, 540° rings). 2026-11-21-packet-leads-tiling.
- **Vertex ledger** (solid angles, Gauss–Bonnet on the vertex figure): what is left to fill at a corner. 2026-11-21-scutoid-stand-in.
- **Rationality of arccos(c)/π**: minimal polynomial of c divides Tₙ(x) − 1 (Chebyshev test). 2026-11-21-gap-study.
- **Galois twin rule**: two golden cuts are twins iff an automorphism sends K ↦ −K and √5 ↦ −√5. 2026-11-21-twin-rule-check.
- **Swap Corollary**: a kind-exchanging isometry forces a single switch at λ = 0. #53 v4.

## Exact machinery
- **PSLQ then proof**: find integer relations at high precision, then prove each exactly (sympy, minimal polynomials).
- **python-flint (FLINT 3)**: exact algebraic numbers and certified root isolation. 2026-11-21-flint-windows.
- **Normaliz with e-antic**: exact polytopes over Q(√5). 2026-11-21-normaliz-queens.
- **Interval arithmetic / separating-axis overlap tests** for placements (rigorous, not bare float).
- **SAT tiling search** (Kaplan's method): periodic patches on tori; proves "no periodic tiling with this lattice" or returns one. 2026-11-21-rt-pyramids-sat.
- **Lean 4 + Palomar**: machine-checked proofs, registered (Dehn Canon, Grünbaum, Yantra).

## How we search
- **Tree search with exact scoring** (after Language Agent Tree Search, Zhou et al. 2023): several rival approaches as branches, each scored by exact checks (not by self-judgement), expand the best, drop the rest. First used on the scutoid stand-in, 21 Nov 2026.
- **Pilot first** (≤ 5 min), then a watched job (dbbjob.sh: plan, PROGRESS lines, FINAL ok) on the compute hosts.
- **Controls that pass and fail** in every run (the octet must pass; a known non-filler must fail).
- **Survey map and gap triage**: every Concordance gap marked closed / closable / new paper / not a gap. 2026-11-21-survey-map, 2026-11-21-gap-study.
- **New-tools scan** of recent papers for methods matched to named gaps. 2026-11-21-new-tools.

## How we tell it
- **House style**: papers/HOUSE-STYLE.md (Winston: promise in a sober tone, cycling, fence, signposts, contributions close; Pledge, Turn, Prestige as backbone).

## Integer codes for exact polyhedral data in Lean (#119, 25 Nov 2026)
Code numbers in Z[sqrt d] as integer pairs with correctness lemmas (ev_add, ev_mul, inner_evv, zpos_spec); then all edge data and sign facts are checked by kernel integer computation (`decide +kernel`). Small proofs, fast builds; this let the truncated icosidodecahedron build (GenTID.lean, 135 decides) where slack lemmas had hit the 800,000-heartbeat limit. Source: dehn-packets-lean, Packets/Exact.lean. Use it for any worked example with coordinates.

## Palomar preflight request_id (25 Nov 2026)
The workflow request_id must be exactly 12 lowercase alphanumeric characters (e.g. dehnpacket01, fairdicelean); it is fixed in .github/workflows/palomar-preflight.yml, not a dispatch input. Set it when packaging each new entry.

## Face-pattern distance and floating resin (Scutoid-Frusta shells, 27 Nov 2026)
Treat two solids' face patterns as triangulations; a pairing of faces keeps some neighbour pairs; each dual edge flip gains at most
one, so edges - kept bounds the swaps from below. Find pairings two ways: enumerate all orbit assignments and equivariant pairings
(symmetric), and floating resin (random turns, Hungarian best-facing assignment + Procrustes refit until stable). C116 -> Minana #377:
symmetric best 144/174 (30 swaps, one floor), floating best 156/174 (18 swaps, one floor, symmetry S6). Study 2026-11-24-aequi-vacuus-scutoids.

## Palomar pipeline pin vs Lean version (27 Nov 2026)
The workflow pins a PalomarSubmission commit (uses: ...@SHA and pipeline_commit). An old pin refuses a newer Lean (diagnostic palomar.toolchain_unrecognised, "Do not change the repository"): the fix is on their side, so move the pin to the current PalomarSubmission main before the first preflight of an entry on a new toolchain.

## Sector build (27 Nov 2026, DICTO)
DICTO: "getting the build right for a representative sector of the overall and then replicating it into the whole shape ... to save
computational time and energy". Build one fundamental sector of a symmetric construction exactly; copy it by the exact symmetry group
(found as the orthogonal maps permuting the corners); control ONCE that the copied whole equals a direct full build (or that the copies
tile exactly); afterwards measure on the sector only and multiply by orbit sizes. First use: studies/2026-11-27-protocol-vacuus-solids
(scripts/protocol.py sym_group, sector vs direct walls for the eleven special Vacuus-Solids).

## Kernel computation at scale (Loop Equality, Theorem 5 (b) at 18; 30 Nov 2026)
- Enumerate once, read many times: build each table of arcs from the origin once per letter pattern, check it with one
  `decide +kernel` against the enumerator, and read every other start point by translation (a proved lemma), instead of
  re-enumerating per query. Far checks: ~100 s -> ~2 s at length 16.
- Find meetings from the common element, not by trying every shift: two arcs meet after a shift only if an atom of one
  equals a shifted atom of the other, which fixes the shift. Completeness check: 59 min / 18 GB -> 11 min / 6 GB.
- Compare sets as integers: sort the point codes and pack them into one integer; set membership becomes an integer lookup
  in a list (proof: sorting is a permutation, packing is injective on the range).
- Module-system trap: `decide +kernel` cannot unfold imported definitions that are not exported; use own definitions for
  anything the kernel must evaluate, and test evaluation inside a `module` file, not a plain file.

## Exact kind count for #126 heptahedra (8 Dec 2026)
A #126 heptahedron is fixed by its cone tetrahedron (O, A, B, C) with O kept; two are congruent (mirror images together) exactly when the
Gram matrices of (A-O, B-O, C-O) agree up to a simultaneous permutation. Compute the Gram entries exactly (sympy, Q(sqrt5)) instead of
rounding float distances: rounding after a frame rotation split equal values (DICTO FCC 12 -> 16 at 7 digits). Also: before applying a
named map (shear, Bain stretch) to a built structure, CHECK the map does what it is named for on that structure (neighbours onto the target
lattice; bcc has 8 + 6 neighbours) - a frame mix-up voided a whole table (studies/2026-12-07-parallelohedra-map/scripts/exact_*.py).

## Generated parametric separation table (Goldberg Part III, 12 Dec 2026)
To prove in Lean that a parametric solid P(g) tiles space (for every value of the parameters, not one rational
member), use `tiling_of_cells` with explicit motions and a lattice, and close every overlap by a separating plane:
1. List the facets of P(g) once as inequalities with g-independent normals and offsets affine in g (`augDS_ineq`,
   `gab_ineq`); prove them from the corners by `hull_inner_le`.
2. Far lattice vectors: a coordinate plane (piece boxes; split on the integer lattice coordinates by `omega`).
3. Near vectors: a generator (scripts/gen_aug.py) finds for every pair (k, k', x) a facet normal of either piece and
   an affine offset valid at g = 0 and on the slopes, and writes one Lean branch per case; every inequality is
   closed by `linarith` from the facets (LP duality: a supported plane is a nonnegative combination of facets).
4. Covering for free: volume >= covolume (pieces on the corners, a.e. disjoint by planes) and `tiling_of_cells`.
Inserting a slab (Goldberg's augmentation) keeps the motions if each fixes the slab direction: copy k moves by g l_k,
the lattice is stretched by 1 + g. Pitfalls met: invert lattice coordinates exactly (check the inversion on a box);
`ring` inside `first` does not fail (use `ring1`); simp can leave `1 + 1 = 2 ∨ g = 0`.
First uses: studies/2026-12-11-goldberg-part3-heptahedra/lean/Hepta7XIX.lean (by hand), Hepta7XIV.lean (generated).
