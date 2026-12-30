# From Cube to C60 in Lean

A Lean 4 / Mathlib formalisation of DICTO's paper *From Cube to C60: Heptahedra That Fill the Truncated Octahedron and
the Truncated Icosahedron* (draft of 30 December 2026; paper number, version and DICTO DOI to be added at release).

**Known, new, and the question answered.** Known: the truncated octahedron and the rhombic dodecahedron are the
Voronoi cells of the body-centred (bcc) and face-centred (fcc) cubic lattices (Fedorov 1885, Voronoi 1908); the two
lattices are reciprocal; Bain's map (1924) carries bcc onto fcc. The half-cube `Q`, the unit cube cut by the
hexagonal plane square to a body diagonal, is Goldberg's space-filler 7-XVII in its cube case (Geom. Dedicata 7
(1978) 175–184), and a DICTO Heptahedron of #126 (each is half of a parallelepiped, the other half its point
reflection). That eight half-cubes make the truncated octahedron is reported, second-hand, in Steinhaus's
*Mathematical Snapshots* and in a hinged dissection attributed to Loeb (neither read); if so, that assembly is
theirs. New: machine-checked proofs of the paper's statements on the half-cube and the lattice ladder ℤ³ ⊃ B ⊃ F
(the cube tiling cut toward the bcc corners is the truncated-octahedron tiling; exactly four free-diagonal tilings
are face-to-face; a second grouping into boxes; the tetrahedron's pieces make the primitive cell of B and the
rhombic dodecahedron; no map between the two groupings), of the impossibility results for the cube, icosahedron and
dodecahedron pieces (Proposition 5 by both routes, Theorem 3), of Theorem 4 (twenty directly congruent C60
Heptahedra fill the truncated icosahedron), and of the Dehn invariants of Theorems 5 and 6 with the consequence
that the C60 Heptahedron and the flat T, C and D pieces have no lattice-periodic tiling of space by congruent
copies, at any size, mirror images allowed. Questions answered: do the paper's exact statements hold as stated?
Yes, with the scope set out below; that these pieces fill space in no way at all, periodic or not, rests on
Debrunner's theorem (1980), which is not formalised.

109 compared theorems (namespace `DictoCubeC60`), standard axioms only (`propext`, `Classical.choice`,
`Quot.sound`).

## Definitions carried from other DICTO entries

* `Space`, `IsConvexBody` and `IsTiling` of the namespace `DictoCubeC60.Tiling` are, word for word, the definitions
  of DICTO's Goldberg Revisited Part II entry (goldberg-revisited-part2-lean, PALOMAR-2026-12-12-000015), which
  carries them unchanged from the Part I entry (PALOMAR-2026-12-06-000062). The six no-tiling theorems take the
  hypotheses of that entry's `periodicTiling_dehnSet` word for word (`hvd`, `hG`).
* `HeptahedraLadder/DehnPeriodic.lean` is that entry's `periodicTiling_dehnSet` with the definitions it needs, copied
  unchanged (ten library theorems; compared there, not here).
* `DehnCanon/` holds seventeen modules of DICTO's entry on Hilbert's third problem (dehn-canon-lean,
  PALOMAR-2026-11-20-000003), unchanged: the Dehn invariant of a set and its edge reading, used in the library.
* `HeptahedraLadder/Halves.lean` carries over the module of the same name from DICTO's #126 entry (heptahedra-carbon-cages-lean,
  PALOMAR-2026-12-04-000069): a parallelepiped is the union of its two halves, the second the point reflection of
  the first. Same definitions and proofs; only the namespace differs (`DictoHeptahedra` here).

```lean
abbrev Space := EuclideanSpace ℝ (Fin 3)

def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite
```

Theorem 3 uses its own, weaker notion of tiling (`DictoCubeC60.IsTiling`): any family of closed sets covering space,
distinct members with disjoint interiors; no convexity, countability or local finiteness is assumed, so the
impossibility is stated for more tilings. The other statements work in `R3 = Fin 3 → ℝ` with the dot product
`dotR`; the C60 Heptahedron is carried to `Space` by `x ↦ (fun i => x i)`.

## The result

Two statements, as examples:

```lean
theorem C60Cover.TI_eq_iUnion : TI = ⋃ f, c60Heptahedron f
theorem Tiling.c60Heptahedron_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) :
    ¬ IsTiling (g '' (a • {x : Space | (fun i => x i) ∈ C60Cover.c60Heptahedron 0})) G
```

`hvd` says that `v` is a basis (with dual basis `d`); `hG` that the copies are the `m` placed pieces `G (k, 0)`
moved by every lattice vector. The isometries are any isometries of space, mirror images included.

## Correspondence with the paper

Every name below is a compared statement of `Challenge.lean`; the hypotheses are those of the statement.

| Paper | Lean (`DictoCubeC60`) | Scope and hypotheses |
|---|---|---|
| Prop. 1(a): TO is the union of the eight `s·Q`, interiors disjoint | `TO_eq_iUnion`, `sQ_interior_disjoint` | `TO = [−1,1]³ ∩ {‖x‖₁ ≤ 3/2}`, `Q = [0,1]³ ∩ {x + y + z ≤ 3/2}`; any `s ≠ t` |
| Prop. 1(b): TO is the Voronoi cell of B | `TO_eq_voronoi` | B = all coordinates of one parity |
| Prop. 1(c): corners in 2ℤ³ and 2ℤ³ + (1,1,1); the two halves; the TO tiling | `cube_corners`, `cubeZ_eq_halves`, `halves_interior_disjoint`, `TOat_eq_iUnion`, `TOat_cover`, `TOat_interior_disjoint` | every unit cube `m + [0,1]³`; every corner `p` and its opposite `q`; every `p` (union of the eight halves holding `p`); the `p + TO`, `p ∈ B`, cover space, distinct ones with disjoint interiors |
| Prop. 1(d): symmetries and chirality of Q | `perm_Q`, `Q_achiral`, `half_directly_congruent`, `symm_Q_eq_perm`, `card_symm_Q` | every permutation keeps `Q`; an orthogonal map of determinant −1 keeps `Q`; every half of every unit cube is `Q` moved by a rotation and a translation; every `x ↦ A x + t` with `AᵀA = 1` mapping `Q` onto `Q` is a coordinate permutation; six of them |
| Prop. 2: free-diagonal tilings | `F2F.four_choices`, `F2F.tilings_uncountable`, `F2F.uncountable_up_to_congruence` | a tiling = a choice `σ k` of one of the four diagonals in every unit cube `k`, each cube cut by the plane square to it through its centre; four different halves per cube; uncountably many tilings; no countable set of tilings holds a congruent copy (an isometry carrying the tiles onto the tiles) of every tiling |
| Theorem 1: exactly four are face-to-face | `F2F.theorem1_ncard`, `F2F.theorem1_eq` | face-to-face: any two tiles meet in a set that is an exposed face of both (possibly empty); the four are the TO tiling and its translates by the unit vectors |
| Prop. 3: a second grouping into boxes | `box_eq_iUnion`, `box_halves_TO`, `box_eq_image`, `boxShift_eq`, `box_cover`, `box_interior_disjoint`, `box_ne_TOat`, `F2F.TO_cluster_forces` | every box `[2i+k, 2i+k+2] × [2j+k, 2j+k+2] × [k, k+1]` is the union of eight halves of the TO tiling and the image of the box at 0 under a translation by `2ℤ³` and `(1,1,1)`; the boxes cover space with disjoint interiors; the box at 0 is no `p + TO`; for every free-diagonal tiling `σ`, point `p` and set of tiles whose union is `p + TO`, every cube with corner `p` is cut on a diagonal through `p` |
| Corollary 1 (the grand cube) | `grandCube_eq_iUnion`, `grand_interior_disjoint`, `inner_eq_sQ`, `outer_eq`, `vS_mem_B`, `outer_subset_TOat`, `box_lower` | `[−1,1]³` is the union of the sixteen halves of its eight unit cubes, disjoint interiors; inner half `s·Q`, outer half `s − s·Q` inside `s + TO`, `s ∈ B`; `[−1,1]² × [−1,0]` is a box of Prop. 3 |
| Corollary 1, Theorem 2: volumes | `volume_Q`, `volume_halfZ`, `volume_TO`, `volume_TOat`, `outer_one_eighth`, `volume_box`, `volume_grandCube`, `volume_grand_sum`, `volume_tHalf`, `volume_R4`, `volume_RD` | Lebesgue measure: every half 1/2; every `p + TO` 4; each outer half one eighth of its TO; every box 4; `[−1,1]³` 8, the sum of its sixteen halves; every T piece 2; `R4` 4 = `[ℤ³ : B]`; RD 16 |
| Theorem 2: the ladder ℤ³ ⊃ B ⊃ F | `index_B`, `index_F`, `relIndex_F_B`, `quotB_nonempty`, `quotF_nonempty`, `quotients_not_iso`, `B_eq_four_dual_F`, `F_eq_four_dual_B` | indices 4, 16, 4; ℤ³/B ≅ (ℤ/2)², B/F ≅ ℤ/4, not isomorphic; `B = 4F*`, `F = 4B*` as subsets of ℝ³ |
| Theorem 2, T part | `R4_eq_union`, `R4_half2_eq_refl`, `d_basis_B`, `R4_cover`, `R4_interior_disjoint`, `RD_eq_iUnion`, `tHalf_interior_disjoint`, `RD_eq_voronoi` | two T pieces make `R4`, the second the point reflection of the first; its edges `d 0, d 1, d 2` (the paper's d₁, d₂, d₃) are a basis of B; the `b + R4`, `b ∈ B`, cover space with disjoint interiors; the eight halves make `RD = {|x_a ± x_b| ≤ 2}`, disjoint interiors; RD is the Voronoi cell of F |
| Prop. 4(a): no map between the groupings; the Bain map | `no_ladder_map`, `bain_B_onto_F`, `bain_Z3_not_B` | no additive map `L` of ℝ³ with `L(y) = d 0` for some integer `y` and `L(B) ⊆ F`; the Bain map carries B onto F, not ℤ³ into B |
| Prop. 4(b), (c) | `rd_not_regrouping`, `Bstar_eq`, `Z3_ne_smul_Bstar` | for every placement `c`, some piece `c + f + tHalf i b` (`f ∈ F`) is not a piece of T's pair-hull tiling (the halves of `b + R4`, `b ∈ B`); `B* = F/4`; for every `λ`, ℤ³ ≠ `λ B*` |
| Prop. 5, zonotope route | `no_fourth_C`, `no_fourth_I`, `no_fourth_D`, `fourth_T` | for every `w`, the three triples containing `w` are not all congruent (an orthogonal map carrying each vector to ± an edge, in some order) to the C, I or D parallelepiped; control: T has the fourth vector `d 3` |
| Prop. 5, corner route | `bodyD_pitted`, `bodyD_not_convex`, `bodyD_ne_voronoi`, `bodyI_pitted`, `bodyI_not_convex`, `bodyI_ne_voronoi`, `bodyC_pitted`, `bodyC_not_convex`, `bodyC_ne_voronoi` | the D, I, C bodies (60, 20, 24 pieces round the kept corner, in the paper's coordinates): a point of the convex hull is not in the body; not convex; for every set of sites `S` and site `c`, not the Voronoi cell of `c` |
| Theorem 3 | `theorem3_D`, `theorem3_I`, `theorem3_C`, `half_lemma_affine`, `card_le_three_of_discrete` | for every family of tiles (closed, covering space, distinct ones with disjoint interiors) with at least one tile a copy of a piece (any isometry, mirror images allowed), not every such copy lies both in a whole body placed round its kept corner (60, 20, 24 pieces, all tiles) and in a parallelepiped made of it and one other convex tile. Lemma (i): for every invertible affine `Ψ`, closed convex `P′` with interiors disjoint from `Ψ(Q)` and `Ψ(Q) ∪ P′` a parallelepiped, `P′ = Ψ(𝟙 − Q)`. (iii): every discrete subgroup of ℝ³ has at most three ℤ-independent elements |
| Theorem 4 | `C60Cover.TI_eq_iUnion`, `C60Cover.interior_disjoint`, `C60Cover.directly_congruent` | TI = the solid cut out by the 12 pentagon and 20 hexagon planes of the truncated icosahedron; the C60 Heptahedron of face `f` = TI ∩ the cone from the centre over the icosahedron face `f`; the twenty make TI, disjoint interiors; each is the piece of face 0 under a rotation |
| Theorems 5, 6: Dehn invariants | `Dehn.theta1_eq`, `Dehn.theta2_eq`, `Dehn.dehn_c60Heptahedron`, `Dehn.dehn_c60Heptahedron_ne_zero`, `Dehn.dehn_flatT`, `Dehn.dehn_flatT_ne_zero`, `Dehn.dehn_flatC`, `Dehn.dehn_flatC_ne_zero`, `Dehn.dehn_flatD`, `Dehn.dehn_flatD_ne_zero`, `Dehn.theta2_not_ratPi`, `Dehn.dehn_flatCDeep`, `Dehn.dehn_flatCDeep_ne_zero`, `Dehn.dehn_flatDDeep`, `Dehn.dehn_flatDDeep_ne_zero` | θ₁ = α + β, θ₂ = 2π − α − 2β; the Dehn invariant in `ℝ ⊗[ℚ] (ℝ/ℚπ)` of each edge list (given as data: length, interior dihedral angle), for every edge `a` and every length of the edges at rational angles, and its non-vanishing for `a ≠ 0`; θ₂ ∉ ℚπ |
| Theorems 5, 6: no lattice-periodic tiling | `Tiling.c60Heptahedron_no_periodicTiling`, `Tiling.flatT_no_periodicTiling`, `Tiling.flatC_no_periodicTiling`, `Tiling.flatD_no_periodicTiling`, `Tiling.flatCDeep_no_periodicTiling`, `Tiling.flatDDeep_no_periodicTiling` | for the solids themselves (the C60 Heptahedron of Theorem 4; the flat pieces cut out by their face planes), at every size `a > 0`, in every position `g`: for no lattice basis `v` and no finitely many placed copies `G (k, 0)` do the lattice translates form a tiling (`IsTiling` above) |

**Not formalised** (by hand or by exact computation in the paper; `CLAIMS.md` marks each claim):

* tilings of any kind, periodic or not: that the C60 Heptahedron and the flat T, C, D pieces fill space in no way
  rests on Debrunner's theorem (H. E. Debrunner, Arch. Math. 35 (1980) 583–587), not formalised; Theorems 5 and 6
  are formalised for lattice-periodic tilings only. `DEBRUNNER-SCOPE.md` sizes a formalisation (not started);
* that each edge list is the edge list of its solid is proved in the library (`FlatEdges.dehnSet_c60`,
  `dehnSet_fT`, `dehnSet_fC`, `dehnSet_fC2`, `dehnSet_fD`, `dehnSet_fD2`, and `c60Set_eq_c60Heptahedron`: the solid
  is the piece of Theorem 4) and used in the proofs of the six compared no-tiling theorems, which are stated for the
  solids; it is not itself a compared statement;
* that the tile `F2F.piece k d b` of a free-diagonal tiling is the half `halfZ k p` at an end `p` of its diagonal
  (library, `F2F.piece_true_eq_halfZ`, `F2F.piece_false_eq_halfZ`), which gives Proposition 2's "directly
  congruent copies of Q" from `half_directly_congruent`;
* that no box of Proposition 3 is a truncated octahedron (from `box_ne_TOat` and `box_eq_image`, by hand); that
  `[−1,1]² × [0,1]` is the image of the box `[0,2]² × [0,1]` under the tiling symmetry `x ↦ (x₀ − 1, x₁ − 1, 1 − x₂)`
  (it is none of the boxes of Proposition 3: library lemma `box_ne_upper`);
* Proposition 4(a) for affine maps: an affine map `x ↦ L x + t` carrying ℤ³ onto B and B onto F has `t ∈ F`, so `L`
  meets the hypotheses of `no_ladder_map` (by hand); Proposition 4(b): that the pieces `c + f + tHalf i b`, `f ∈ F`,
  tile space;
* the corner, face and edge counts of the truncated octahedron and the rhombic dodecahedron; the face count (7) and
  corner count (10), the volume and the mirrors of the C60 Heptahedron;
* Propositions 6, 7 and 8 (the D parallelepiped from golden edges; the hulls, pits and volumes of the bodies; no
  golden half for the D body); the flat dissections of Section 6 beyond the Dehn invariants; other groupings of
  eight for C, I, D (open in the paper).

## Proof account

The proofs are in the library `HeptahedraLadder` (with `DehnCanon/`). `Solution.lean` restates each theorem of
`Challenge.lean` word for word, with the same definitions, and proves it by the library theorem of the same name.

* `Lattice`: explicit coset representatives with uniqueness for the indices; explicit additive equivalences `quotB`,
  `quotF` for the quotients; the dualities in ℝ³; `no_ladder_map`: `d 0 = L(y)`, `2y ∈ B`, and `L(2y) = (2,2,2)` is
  not in F.
* `HalfCube`, `Regroup`, `QSymm`, `Volumes`: Proposition 1 and Corollary 1 by coordinates; `Q` is #126's first half
  of the unit cube (`Halves`); the symmetries of `Q` through its extreme points (the ten corners; a symmetry fixes
  the origin and permutes its three neighbours); volumes by Lebesgue measure.
* `FaceToFace`, `FreeDiag`: Theorem 1 with face-to-face defined by exposed faces; the four diagonals of a cube are
  forced across each face, so a face-to-face tiling is fixed by the diagonal of one cube. Proposition 2: different
  choices give different tilings, so there are uncountably many; each tiling is congruent to only countably many
  others, since an isometry carrying a tile onto a given tile is one of six (the symmetries of `Q`,
  `symm_Q_eq_perm`) and there are countably many tiles.
* `Boxes`, `TLadder`: Proposition 3, the T part of Theorem 2 and Proposition 4(b), (c), with #126's halves of a
  parallelepiped.
* `Prop5`: no fourth vector, by the norms and inner products an orthogonal map keeps. `CornerRoute`, `Q5Core`,
  `BodyDataC`, `BodyDataI`, `BodyDataD`: the bodies built from the paper's coordinates; the pit point is the
  midpoint of two points of the body, and its non-membership in every piece is an exact certificate over ℚ(√5),
  checked by `decide +kernel`; a Voronoi cell is convex.
* `HalfLemma`, `PieceSymm`, `DiscreteRank`, `Theorem3`, `Theorem3Bodies`: Theorem 3 as in the paper. (i) the
  partner of a piece in a parallelepiped is its point reflection (`half_lemma_affine`: separation of the interiors by
  a plane, the seven face constraints of `Q` matched one to one, opposite pairs only for the six square faces);
  (ii) the cluster centres are closed under adding each partner translation, in one orientation (an isometry between
  pieces fixes the kept corner and permutes the body, exact certificates); (iii) for D and I the translations
  include six ℤ-independent elements (an exact 6 × 6 inverse over ℚ in the basis `1, √5`), and a subgroup of ℝ³
  with four ℤ-independent elements is not discrete, so two corner tiles overlap; for C two translations differ by
  `(0, 1/2, 1/2)` in the frame of a piece, again an overlap.
* `C60Cover`: the cone over a face is the set where its face normal has the largest dot product (the normal fan of
  the dodecahedron), which gives the cover and the disjoint interiors; the rotations are words in three generators
  permuting the corners and face normals. The face data were generated exactly by `ico_data.py` and every fact used
  is proved from φ² = φ + 1.
* `C60Dehn`, `FlatDehn`: the Dehn invariants of the edge lists by angle relations (the Dehn Canon's `wordAlpha`,
  `wordBeta`, `tetDihedral`) and the irrationality of the angles over π. `C60Edges`, `FlatEdges`, `FlatEdgesD`,
  `FlatEdgesDeep`, `EdgeTools`: each solid, cut out by its face planes, has the Dehn invariant of its list as a set
  (`dehnSet`, the Dehn Canon's edge reading from exact edge certificates generated by `gen/gen_flat.py`).
* `NoTiling`: each solid is a convex polytope of non-zero Dehn invariant, and `periodicTiling_dehnSet` (Part II,
  `DehnPeriodic`) excludes a lattice-periodic tiling; scaling and isometries keep the invariant non-zero.
* `Controls`: negative controls (listed in `CLAIMS.md`), proved in the build.

## Why it is of interest

* **One piece, two groupings, exact.** The half-cube tiles as cubes and as truncated octahedra in one tiling, and
  the T piece as rhombohedra and as rhombic dodecahedra; the entry proves both ladders and the absence of a map
  between them.
* **Impossibility with full hypotheses.** Theorem 3 holds for every tiling by closed tiles, periodic or not, with
  any other tiles; Proposition 5 for every set of Voronoi sites; the no-tiling theorems for every lattice, size and
  position, mirror images included.
* **Reusable tools.** Exact certificates over ℚ(√5) checked by the kernel, the half lemma for every affine image of
  the half-cube, the rank bound for discrete subgroups of ℝ³, and the edge reading of the Dehn invariant for six new
  solids.

## Files

- `Challenge.lean`: the statement surface (definitions and statements, every proof `sorry`), 109 compared theorems;
  read this first.
- `Solution.lean`: the same definitions and statements with proofs.
- `HeptahedraLadder/`, `HeptahedraLadder.lean`: the proof library; `DehnCanon/`: the Dehn Canon modules (above).
- `comparator.json`: the 109 compared theorems and the permitted axioms.
- `CLAIMS.md`: every claim of the paper with its Lean names, formalised, library or by hand.
- `DEBRUNNER-SCOPE.md`: what a formalisation of Debrunner's theorem would need (not started).
- `Axioms.lean`, `SolutionAxioms.lean`: `#print axioms` for 280 library theorems and for the 109 statements.
- `gen/gen_flat.py`, `gen/gen_t3.py`, `gen/mkdata.sh`, `ico_data.py`: generators of the exact certificates.
- `scripts/check-lean-sources.py`, `scripts/verify-comparator.sh` (Palomar template).
- `formalization.yaml`: metadata (v0.4).

## Build and check

```text
lake exe cache get
lake build
lake env lean SolutionAxioms.lean
python3 scripts/check-lean-sources.py
./scripts/verify-comparator.sh
```

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`. `scripts/verify-comparator.sh` runs the toolchain's
`lake comparator` with Lean's kernel and the independent kernels NanoDa and con-ron; it needs the packages as real
directories in `.lake/packages` (as `lake exe cache get` makes them). Axioms: `propext`, `Classical.choice`,
`Quot.sound` only; no `sorry` outside `Challenge.lean`, no `native_decide`, no `axiom`.

## Authorship

DICTO: the project, its questions and the names (the C60 Heptahedron; the title). The constructions credited above
are those of their authors (Goldberg's 7-XVII; the Voronoi cells; Bain's map; #126's halves). The paper has not had
human peer review; no independent human line-by-line audit of the Lean code has been made. The Lean code was written
with Claude (Anthropic), as declared in formalization.yaml.

## Licence

Apache-2.0 (`LICENSE`). The paper is CC BY-SA 4.0.
