module

public import Mathlib
public import HeptahedraLadder

@[expose] public section

/-!
# From Cube to C60 (DICTO): the statements, with their proofs

The statements of the Lean entry of *From Cube to C60* (DICTO, draft of 30 December 2026), with all the
definitions they use, stated plainly. Every theorem here is proved in `Solution.lean` (the same definitions and
statements, word for word), from the library `HeptahedraLadder`.

Paper claims and names (the Lean note of the paper lists what is formalised and what is checked by hand):
* Theorem 2 and Proposition 4(a), the lattice ladder ℤ³ ⊃ B ⊃ F: `index_B`, `index_F`, `relIndex_F_B`,
  `quotB_nonempty`, `quotF_nonempty`, `quotients_not_iso`, `B_eq_four_dual_F`, `F_eq_four_dual_B`, `no_ladder_map`,
  `bain_B_onto_F`, `bain_Z3_not_B`;
* Proposition 1 (a), (b): `TO_eq_iUnion`, `sQ_interior_disjoint`, `TO_eq_voronoi`; (c): `cube_corners`,
  `cubeZ_eq_halves`, `halves_interior_disjoint`, `TOat_eq_iUnion`, `TOat_cover`, `TOat_interior_disjoint`;
  (d): `perm_Q`, `Q_achiral`, `half_directly_congruent`;
* Corollary 1 (the grand cube): `grandCube_eq_iUnion`, `grand_interior_disjoint`, `inner_eq_sQ`, `outer_eq`,
  `vS_mem_B`, `outer_subset_TOat`;
* Theorem 1 (exactly four free-diagonal tilings are face-to-face): `F2F.theorem1_ncard`, `F2F.theorem1_eq`;
* Theorem 4 (twenty C60 Heptahedra fill the truncated icosahedron): `C60Cover.TI_eq_iUnion`,
  `C60Cover.interior_disjoint`, `C60Cover.directly_congruent`;
* Theorems 5 and 6, Dehn invariants of edge lists given as data (that each is the edge list of its solid is the
  library lemma `FlatEdges.dehnSet_*`, not compared; the no-tiling theorems are stated for the solids themselves): `Dehn.theta1_eq`, `Dehn.theta2_eq`,
  `Dehn.dehn_c60Heptahedron`, `Dehn.dehn_c60Heptahedron_ne_zero`, `Dehn.dehn_flatT`, `Dehn.dehn_flatT_ne_zero`,
  `Dehn.dehn_flatC`, `Dehn.dehn_flatC_ne_zero`, `Dehn.dehn_flatD`, `Dehn.dehn_flatD_ne_zero`, `Dehn.theta2_not_ratPi`,
  `Dehn.dehn_flatCDeep`, `Dehn.dehn_flatCDeep_ne_zero`, `Dehn.dehn_flatDDeep`, `Dehn.dehn_flatDDeep_ne_zero`;
* Theorems 5 and 6, no lattice-periodic tiling: `Tiling.c60Heptahedron_no_periodicTiling`,
  `Tiling.flatT_no_periodicTiling`, `Tiling.flatC_no_periodicTiling`, `Tiling.flatD_no_periodicTiling`,
  `Tiling.flatCDeep_no_periodicTiling`, `Tiling.flatDDeep_no_periodicTiling`;
* Proposition 1(d), all the symmetries of Q: `symm_Q_eq_perm`, `card_symm_Q`;
* Proposition 2, the count: `F2F.four_choices`, `F2F.tilings_uncountable`, `F2F.uncountable_up_to_congruence`;
* Proposition 3, the boxes: `box_eq_iUnion`, `box_halves_TO`, `box_eq_image`, `boxShift_eq`, `box_cover`,
  `box_interior_disjoint`, `box_ne_TOat`, `F2F.TO_cluster_forces`; Corollary 1: `box_lower`;
* Theorem 2, the T part: `R4_eq_union`, `R4_half2_eq_refl`, `d_basis_B`, `R4_cover`, `R4_interior_disjoint`,
  `RD_eq_iUnion`, `tHalf_interior_disjoint`, `RD_eq_voronoi`; Proposition 4(b), (c): `rd_not_regrouping`,
  `Bstar_eq`, `Z3_ne_smul_Bstar`;
* the volumes (Corollary 1, Theorem 2): `volume_Q`, `volume_halfZ`, `volume_TO`, `volume_TOat`,
  `outer_one_eighth`, `volume_box`, `volume_grandCube`, `volume_grand_sum`, `volume_tHalf`, `volume_R4`,
  `volume_RD`;
* Proposition 5, zonotope route: `no_fourth_C`, `no_fourth_I`, `no_fourth_D`, with the control `fourth_T`.
* Proposition 5, corner route: `bodyD_pitted`, `bodyD_not_convex`, `bodyD_ne_voronoi` and the same for I and C;
* Theorem 3: `theorem3_D`, `theorem3_I`, `theorem3_C`, with Lemma (i) `half_lemma_affine` and the rank bound of
  (iii) `card_le_three_of_discrete`.
Not formalised: tilings of any kind, periodic or not (Debrunner's theorem), and the claims marked by hand in CLAIMS.md.
-/

open Set Matrix

namespace DictoCubeC60

noncomputable section

/-! ## The lattices (Theorem 2, Proposition 4(a)) -/

abbrev Z3 := Fin 3 → ℤ

/-- The bcc lattice B: all three coordinates of one parity. -/
def B : AddSubgroup Z3 where
  carrier := {x | x 0 % 2 = x 1 % 2 ∧ x 1 % 2 = x 2 % 2}
  zero_mem' := ⟨rfl, rfl⟩
  add_mem' := fun {a b} ha hb => ⟨Int.ModEq.add ha.1 hb.1, Int.ModEq.add ha.2 hb.2⟩
  neg_mem' := fun {a} ha => ⟨Int.ModEq.neg ha.1, Int.ModEq.neg ha.2⟩

/-- The fcc lattice F: even coordinates with sum divisible by 4. -/
def F : AddSubgroup Z3 where
  carrier := {x | x 0 % 2 = 0 ∧ x 1 % 2 = 0 ∧ x 2 % 2 = 0 ∧ (x 0 + x 1 + x 2) % 4 = 0}
  zero_mem' := ⟨rfl, rfl, rfl, rfl⟩
  add_mem' := fun {a b} ha hb =>
    ⟨Int.ModEq.add (n := 2) (b := 0) (d := 0) ha.1 hb.1,
      Int.ModEq.add (n := 2) (b := 0) (d := 0) ha.2.1 hb.2.1,
      Int.ModEq.add (n := 2) (b := 0) (d := 0) ha.2.2.1 hb.2.2.1,
      (congrArg (· % 4) ((add_add_add_comm (a 0 + a 1) (a 2) (b 0 + b 1) (b 2)).trans
        (congrArg (· + (a 2 + b 2)) (add_add_add_comm (a 0) (a 1) (b 0) (b 1))))).symm.trans
        (Int.ModEq.add (n := 4) (b := 0) (d := 0) ha.2.2.2 hb.2.2.2)⟩
  neg_mem' := fun {a} ha =>
    ⟨Int.ModEq.neg (n := 2) (b := 0) ha.1, Int.ModEq.neg (n := 2) (b := 0) ha.2.1,
      Int.ModEq.neg (n := 2) (b := 0) ha.2.2.1,
      (congrArg (· % 4) ((neg_add (a 0 + a 1) (a 2)).trans
        (congrArg (· + -a 2) (neg_add (a 0) (a 1))))).symm.trans (Int.ModEq.neg (n := 4) (b := 0) ha.2.2.2)⟩

/-- The four body diagonals `d 0, …, d 3` = `(1,1,1), (1,−1,−1), (−1,1,−1), (−1,−1,1)` (the paper's `d₁, …, d₄`). -/
def d : Fin 4 → Z3 := ![![1, 1, 1], ![1, -1, -1], ![-1, 1, -1], ![-1, -1, 1]]

/-- Dot product on ℝ³. -/
noncomputable def dotR (x y : Fin 3 → ℝ) : ℝ := x 0 * y 0 + x 1 * y 1 + x 2 * y 2

/-- The integer points of ℝ³. -/
def castZ (x : Z3) : Fin 3 → ℝ := fun i => (x i : ℝ)

/-- The Bain map `M = [[1,1,0],[1,−1,0],[0,0,2]]`. -/
def bain (x : Z3) : Z3 := ![x 0 + x 1, x 0 - x 1, 2 * x 2]

/-- [ℤ³ : B] = 4. -/
theorem index_B : B.index = 4 := by apply HeptahedraLadder.index_B <;> assumption

/-- [ℤ³ : F] = 16. -/
theorem index_F : F.index = 16 := by apply HeptahedraLadder.index_F <;> assumption

/-- [B : F] = 4. -/
theorem relIndex_F_B : F.relIndex B = 4 := by apply HeptahedraLadder.relIndex_F_B <;> assumption

/-- ℤ³/B ≅ ℤ/2 × ℤ/2. -/
theorem quotB_nonempty : Nonempty ((Z3 ⧸ B) ≃+ ZMod 2 × ZMod 2) := by exact ⟨HeptahedraLadder.quotB⟩

/-- B/F ≅ ℤ/4. -/
theorem quotF_nonempty : Nonempty ((B ⧸ F.addSubgroupOf B) ≃+ ZMod 4) := by exact ⟨HeptahedraLadder.quotF⟩

/-- The two steps of the ladder are not isomorphic: ℤ³/B ≇ B/F. -/
theorem quotients_not_iso : IsEmpty ((Z3 ⧸ B) ≃+ (B ⧸ F.addSubgroupOf B)) := by apply HeptahedraLadder.quotients_not_iso <;> assumption

/-- B = 4F*: the points `y` of ℝ³ with `y · f ∈ 4ℤ` for all `f ∈ F` are the points of B. -/
theorem B_eq_four_dual_F (y : Fin 3 → ℝ) :
    (∀ f ∈ F, ∃ k : ℤ, dotR y (castZ f) = 4 * k) ↔ ∃ x ∈ B, y = castZ x := by apply HeptahedraLadder.B_eq_four_dual_F <;> assumption

/-- F = 4B*. -/
theorem F_eq_four_dual_B (y : Fin 3 → ℝ) :
    (∀ b ∈ B, ∃ k : ℤ, dotR (castZ b) y = 4 * k) ↔ ∃ f ∈ F, y = castZ f := by apply HeptahedraLadder.F_eq_four_dual_B <;> assumption

/-- **Proposition 4(a)**: no additive map of ℝ³ (in particular no linear map) carries the pair (ℤ³, B) onto (B, F);
only "`d 0` is the image of an integer point" and "B goes into F" are used. An affine map `x ↦ L x + t` carrying ℤ³
onto B and B onto F is excluded as well (then `t ∈ F` and `L` meets both hypotheses); that step is by hand. -/
theorem no_ladder_map (L : (Fin 3 → ℝ) →+ (Fin 3 → ℝ))
    (hZ : ∃ y : Z3, L (castZ y) = castZ (d 0))
    (hB : ∀ x ∈ B, ∃ f ∈ F, L (castZ x) = castZ f) : False := by apply HeptahedraLadder.no_ladder_map <;> assumption

/-- The Bain map carries B onto F exactly. -/
theorem bain_B_onto_F : (∀ x ∈ B, bain x ∈ F) ∧ (∀ f ∈ F, ∃ x ∈ B, bain x = f) := by apply HeptahedraLadder.bain_B_onto_F <;> assumption

/-- The Bain map does not carry ℤ³ into B. -/
theorem bain_Z3_not_B : bain ![1, 0, 0] ∉ B := by apply HeptahedraLadder.bain_Z3_not_B <;> assumption

/-! ## Half-cubes (Proposition 1, Corollary 1) -/

abbrev R3 := Fin 3 → ℝ

/-- The half-cube `Q = [0,1]³ ∩ {x + y + z ≤ 3/2}`. -/
def Q : Set R3 := {x | (∀ i, 0 ≤ x i ∧ x i ≤ 1) ∧ x 0 + x 1 + x 2 ≤ 3 / 2}

/-- The truncated octahedron `TO = [−1,1]³ ∩ {|x| + |y| + |z| ≤ 3/2}`. -/
def TO : Set R3 := {x | (∀ i, |x i| ≤ 1) ∧ |x 0| + |x 1| + |x 2| ≤ 3 / 2}

/-- The sign `−1` (true) or `+1` (false). -/
def sg (b : Bool) : ℝ := if b then -1 else 1

/-- The mirror `s ∈ {±1}³`, acting coordinatewise. -/
def sMap (s : Fin 3 → Bool) (x : R3) : R3 := fun i => sg (s i) * x i

/-- The mirror image `s · Q`. -/
def sQ (s : Fin 3 → Bool) : Set R3 := sMap s '' Q

/-- The unit cube `m + [0,1]³` of the integer point `m`. -/
def cubeZ (m : Z3) : Set R3 := {x | ∀ i, (m i : ℝ) ≤ x i ∧ x i ≤ m i + 1}

/-- `p` is a corner of the unit cube at `m`. -/
def IsCorner (m p : Z3) : Prop := ∀ i, p i = m i ∨ p i = m i + 1

/-- The half of the unit cube at `m` that holds its corner `p`: the cube cut by the hexagonal plane between `p` and
the opposite corner. -/
def halfZ (m p : Z3) : Set R3 :=
  cubeZ m ∩ {x | |x 0 - p 0| + |x 1 - p 1| + |x 2 - p 2| ≤ 3 / 2}

/-- The truncated octahedron `p + TO` at the lattice point `p`. -/
def TOat (p : Z3) : Set R3 := {x | x - castZ p ∈ TO}

/-- The cube of the grand cube `[−1,1]³` at the sign vector `s` (its corner `0`), … -/
def mS (s : Fin 3 → Bool) : Z3 := fun i => if s i then -1 else 0

/-- … and its outer corner `s ∈ {±1}³`. -/
def vS (s : Fin 3 → Bool) : Z3 := fun i => if s i then -1 else 1

/-- The sixteen halves: `(false, s)` the inner half of the cube at `s`, `(true, s)` the outer half. -/
def grandHalf : Bool × (Fin 3 → Bool) → Set R3
  | (false, s) => halfZ (mS s) 0
  | (true, s) => halfZ (mS s) (vS s)

/-- **Proposition 1(a)**: the truncated octahedron is the union of the eight mirror images `s · Q` … -/
theorem TO_eq_iUnion : TO = ⋃ s : Fin 3 → Bool, sQ s := by apply HeptahedraLadder.TO_eq_iUnion <;> assumption

/-- … with disjoint interiors. -/
theorem sQ_interior_disjoint {s t : Fin 3 → Bool} (hst : s ≠ t) :
    Disjoint (interior (sQ s)) (interior (sQ t)) := by apply HeptahedraLadder.sQ_interior_disjoint <;> assumption

/-- **Proposition 1(b)**: TO is the Voronoi cell of the bcc lattice B. -/
theorem TO_eq_voronoi : TO = {x : R3 | ∀ q ∈ B, dotR x x ≤ dotR (x - castZ q) (x - castZ q)} := by apply HeptahedraLadder.TO_eq_voronoi <;> assumption

/-- **Proposition 1(c)**: every unit cube of ℤ³ has exactly one corner in 2ℤ³ and one in 2ℤ³ + (1,1,1), and they
are opposite. -/
theorem cube_corners (m : Z3) :
    (∃! p : Z3, IsCorner m p ∧ ∀ i, p i % 2 = 0) ∧
    (∃! q : Z3, IsCorner m q ∧ ∀ i, q i % 2 = 1) ∧
    ∀ p q : Z3, IsCorner m p → (∀ i, p i % 2 = 0) → IsCorner m q → (∀ i, q i % 2 = 1) →
      ∀ i, p i + q i = 2 * m i + 1 := by apply HeptahedraLadder.cube_corners <;> assumption

/-- Proposition 1(c): the hexagonal plane between two opposite corners cuts the cube into its two halves … -/
theorem cubeZ_eq_halves {m p q : Z3} (hp : IsCorner m p) (hpq : ∀ i, p i + q i = 2 * m i + 1) :
    cubeZ m = halfZ m p ∪ halfZ m q := by apply HeptahedraLadder.cubeZ_eq_halves <;> assumption

/-- … with disjoint interiors. -/
theorem halves_interior_disjoint {m p q : Z3} (hp : IsCorner m p) (hpq : ∀ i, p i + q i = 2 * m i + 1) :
    Disjoint (interior (halfZ m p)) (interior (halfZ m q)) := by apply HeptahedraLadder.halves_interior_disjoint <;> assumption

/-- Proposition 1(c): each `TO_p` is the union of the eight halves that hold `p`. -/
theorem TOat_eq_iUnion (p : Z3) : TOat p = ⋃ (m : Z3) (_ : IsCorner m p), halfZ m p := by apply HeptahedraLadder.TOat_eq_iUnion <;> assumption

/-- Proposition 1(c): the truncated octahedra `TO_p`, `p ∈ B`, cover space … -/
theorem TOat_cover (x : R3) : ∃ p ∈ B, x ∈ TOat p := by apply HeptahedraLadder.TOat_cover <;> assumption

/-- … with disjoint interiors. -/
theorem TOat_interior_disjoint {p q : Z3} (hp : p ∈ B) (hq : q ∈ B) (hpq : p ≠ q) :
    Disjoint (interior (TOat p)) (interior (TOat q)) := by apply HeptahedraLadder.TOat_interior_disjoint <;> assumption

/-- Proposition 1(d): every permutation of the coordinates maps `Q` onto itself. -/
theorem perm_Q (σ : Equiv.Perm (Fin 3)) : (fun x : R3 => x ∘ σ) '' Q = Q := by apply HeptahedraLadder.perm_Q <;> assumption

/-- **Proposition 1(d)**: `Q` is achiral: an orthogonal map of determinant `−1` maps it onto itself. -/
theorem Q_achiral : ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ A.det = -1 ∧
    (fun x => A *ᵥ x) '' Q = Q := by apply HeptahedraLadder.Q_achiral <;> assumption

/-- **Proposition 1(d)**: every half of every unit cube (each of the four diagonals, each of the two sides) is
directly congruent to `Q`: a rotation (orthogonal, determinant `1`) and a translation carry `Q` onto it. -/
theorem half_directly_congruent {m p : Z3} (hp : IsCorner m p) :
    ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ A.det = 1 ∧
      (fun x => A *ᵥ x + castZ p) '' Q = halfZ m p := by apply HeptahedraLadder.half_directly_congruent <;> assumption

/-- **Corollary 1 (the grand cube)**: the cube `[−1,1]³` is the union of the sixteen halves of its eight unit
cubes … -/
theorem grandCube_eq_iUnion : {x : R3 | ∀ i, |x i| ≤ 1} = ⋃ k, grandHalf k := by apply HeptahedraLadder.grandCube_eq_iUnion <;> assumption

/-- … with disjoint interiors. -/
theorem grand_interior_disjoint :
    Pairwise fun k l => Disjoint (interior (grandHalf k)) (interior (grandHalf l)) := by apply HeptahedraLadder.grand_interior_disjoint <;> assumption

/-- Corollary 1: the inner half of the cube at `s` is `s · Q` (so the eight inner halves make TO) … -/
theorem inner_eq_sQ (s : Fin 3 → Bool) : halfZ (mS s) 0 = sQ s := by apply HeptahedraLadder.inner_eq_sQ <;> assumption

/-- … the outer half is `s − s · Q` … -/
theorem outer_eq (s : Fin 3 → Bool) : halfZ (mS s) (vS s) = (fun y => castZ (vS s) - sMap s y) '' Q := by apply HeptahedraLadder.outer_eq <;> assumption

/-- … its corner `s` is a point of B … -/
theorem vS_mem_B (s : Fin 3 → Bool) : vS s ∈ B := by apply HeptahedraLadder.vS_mem_B <;> assumption

/-- … and the outer half lies in the neighbouring truncated octahedron `s + TO`. -/
theorem outer_subset_TOat (s : Fin 3 → Bool) : halfZ (mS s) (vS s) ⊆ TOat (vS s) := by apply HeptahedraLadder.outer_subset_TOat <;> assumption

/-! ## Free-diagonal tilings (Theorem 1) -/

namespace F2F

abbrev Diag := Fin 4

/-- The end `c ∈ {0,1}³` (first coordinate 0) of diagonal `d`; the other end is `1 − c`. -/
def corner : Diag → Z3 := ![![0, 0, 0], ![0, 1, 0], ![0, 0, 1], ![0, 1, 1]]

/-- `e i`: the unit vector of axis `i`. -/
def e (i : Fin 3) : Z3 := Pi.single i 1

/-- The forced next diagonal across axis `i`. -/
def tau : Fin 3 → Diag → Diag := ![![3, 2, 1, 0], ![1, 0, 3, 2], ![2, 3, 0, 1]]

/-- Parity step: `d` if `n` is even, `tau i d` if `n` is odd. -/
def Tz (i : Fin 3) (n : ℤ) (d : Diag) : Diag := if n % 2 = 0 then d else tau i d

/-- The free-diagonal tiling forced by the diagonal `a` of `C_0`. -/
def pat (a : Diag) (k : Z3) : Diag := Tz 2 (k 2) (Tz 1 (k 1) (Tz 0 (k 0) a))

/-- The truncated-octahedron tiling of Proposition 1(c). -/
def toTiling : Z3 → Diag := pat 0

/-- The tiling `σ` translated by `v`: the cube `C_{k}` carries the diagonal of `C_{k−v}`. -/
def shift (v : Z3) (σ : Z3 → Diag) : Z3 → Diag := fun k => σ (k - v)

/-- The unit cube `C_k = k + [0,1]³`. -/
def cube (k : Z3) : Set R3 := {x | ∀ j, (k j : ℝ) ≤ x j ∧ x j ≤ k j + 1}

/-- The direction `u = 1 − 2c` of diagonal `d`. -/
def u (d : Diag) (j : Fin 3) : ℝ := 1 - 2 * (corner d j : ℝ)

/-- The cutting plane of `C_k` for diagonal `d`: `φ(x) = u · (x − centre)`. -/
def phi (k : Z3) (d : Diag) (x : R3) : ℝ := ∑ j, u d j * (x j - (k j + 1 / 2))

/-- The two halves of `C_k` cut perpendicular to diagonal `d` through the centre. -/
def piece (k : Z3) (d : Diag) (b : Bool) : Set R3 := {x | x ∈ cube k ∧ 0 ≤ sg b * phi k d x}

/-- The tiles of the free-diagonal tiling `σ`: the two halves of every cube. -/
def tile (σ : Z3 → Diag) (t : Z3 × Bool) : Set R3 := piece t.1 (σ t.1) t.2

/-- `A ∩ B` is a face (exposed face, possibly empty) of `A` and of `B`. -/
def MutualFace (A B : Set R3) : Prop := IsExposed ℝ A (A ∩ B) ∧ IsExposed ℝ B (A ∩ B)

/-- **Face-to-face**: any two tiles meet in a common face of both (or not at all). -/
def IsFaceToFace (σ : Z3 → Diag) : Prop := ∀ t t' : Z3 × Bool, MutualFace (tile σ t) (tile σ t')

/-- **Theorem 1**: exactly four free-diagonal tilings (a choice of diagonal `σ k` in every unit cube, each cube cut
by the plane square to its diagonal through its centre) are face-to-face … -/
theorem theorem1_ncard : {σ : Z3 → Diag | IsFaceToFace σ}.ncard = 4 := by apply HeptahedraLadder.F2F.theorem1_ncard <;> assumption

/-- … namely the truncated-octahedron tiling and its three translates by the unit vectors. -/
theorem theorem1_eq : {σ : Z3 → Diag | IsFaceToFace σ} =
    {toTiling, shift (e 0) toTiling, shift (e 1) toTiling, shift (e 2) toTiling} := by apply HeptahedraLadder.F2F.theorem1_eq <;> assumption

end F2F

/-! ## The C60 Heptahedron (Theorem 4) -/

namespace C60Cover

/-- The golden ratio. -/
noncomputable def φ : ℝ := (1 + √5) / 2

def dot (x y : R3) : ℝ := x 0 * y 0 + x 1 * y 1 + x 2 * y 2

def cross (x y : R3) : R3 := ![x 1 * y 2 - x 2 * y 1, x 2 * y 0 - x 0 * y 2, x 0 * y 1 - x 1 * y 0]

/-- The triple product `det (a, b, c)`. -/
def det3 (a b c : R3) : ℝ := dot (cross a b) c

/-- The 12 icosahedron corners: the cyclic permutations of `(0, ±1, ±φ)`. -/
noncomputable def icoV : Fin 12 → R3 := ![![0, 1, φ], ![1, φ, 0], ![φ, 0, 1], ![0, 1, -φ], ![1, -φ, 0], ![-φ, 0, 1], ![0, -1, φ], ![-1, φ, 0], ![φ, 0, -1], ![0, -1, -φ], ![-1, -φ, 0], ![-φ, 0, -1]]

/-- The 20 face normals (dodecahedron corners `(±1, ±1, ±1)` and cyclic permutations of `(0, ±φ, ±(φ − 1))`),
scaled so that `D f · X = φ + 1` on the corners `X` of face `f`. -/
noncomputable def D : Fin 20 → R3 := ![![1, 1, 1], ![1, 1, -1], ![1, -1, 1], ![1, -1, -1], ![-1, 1, 1], ![-1, 1, -1], ![-1, -1, 1], ![-1, -1, -1], ![0, φ, φ - 1], ![φ, φ - 1, 0], ![φ - 1, 0, φ], ![0, φ, 1 - φ], ![φ, 1 - φ, 0], ![1 - φ, 0, φ], ![0, -φ, φ - 1], ![-φ, φ - 1, 0], ![φ - 1, 0, -φ], ![0, -φ, 1 - φ], ![-φ, 1 - φ, 0], ![1 - φ, 0, -φ]]

/-- The corners of face `f`, ordered so that `det (X₀, X₁, X₂) > 0`. -/
def fv : Fin 20 → Fin 3 → Fin 12 := ![![1, 0, 2], ![3, 1, 8], ![4, 2, 6], ![8, 4, 9], ![5, 0, 7], ![7, 3, 11], ![6, 5, 10], ![9, 10, 11], ![0, 1, 7], ![1, 2, 8], ![2, 0, 6], ![1, 3, 7], ![2, 4, 8], ![0, 5, 6], ![4, 6, 10], ![5, 7, 11], ![3, 8, 9], ![9, 4, 10], ![10, 5, 11], ![3, 9, 11]]

/-- Corner `e` of face `f`. -/
noncomputable def X (f : Fin 20) (e : Fin 3) : R3 := icoV (fv f e)

/-- **The truncated icosahedron.** -/
def TI : Set R3 := {x | (∀ v, dot (icoV v) x ≤ φ + 4 / 3) ∧ ∀ g, dot (D g) x ≤ φ + 1}

/-- The cone from the centre over face `f`: the side of each plane `(O, X e, X (e+1))` that holds the face. -/
def cone (f : Fin 20) : Set R3 := {x | ∀ e : Fin 3, 0 ≤ det3 (X f e) (X f (e + 1)) x}

/-- **The C60 Heptahedron of face `f`**: the truncated icosahedron cut by the cone over `f`. -/
def c60Heptahedron (f : Fin 20) : Set R3 := TI ∩ cone f

/-- **Theorem 4**: the twenty C60 Heptahedra (the truncated icosahedron cut by the cones from its centre over the
twenty faces of the icosahedron) make up the truncated icosahedron … -/
theorem TI_eq_iUnion : TI = ⋃ f, c60Heptahedron f := by apply HeptahedraLadder.C60Cover.TI_eq_iUnion <;> assumption

/-- … with pairwise disjoint interiors … -/
theorem interior_disjoint {f g : Fin 20} (hfg : f ≠ g) :
    Disjoint (interior (c60Heptahedron f)) (interior (c60Heptahedron g)) := by apply HeptahedraLadder.C60Cover.interior_disjoint <;> assumption

/-- … and all are directly congruent (a rotation carries the piece of face 0 onto the piece of face `k`). -/
theorem directly_congruent (k : Fin 20) :
    ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ A.det = 1 ∧
      (fun x => A *ᵥ x) '' c60Heptahedron 0 = c60Heptahedron k := by apply HeptahedraLadder.C60Cover.directly_congruent <;> assumption

end C60Cover

/-! ## Dehn invariants from the edge lists (Theorems 5 and 6) -/

namespace Dehn

open Real TensorProduct

/-- The rational multiples of π. -/
noncomputable def ratPi : Submodule ℚ ℝ := Submodule.span ℚ {π}

/-- Angles modulo ℚπ. -/
abbrev Angle := ℝ ⧸ ratPi

/-- The Dehn space `ℝ ⊗[ℚ] (ℝ/ℚπ)`. -/
abbrev DehnSpace := ℝ ⊗[ℚ] Angle

/-- The term `L ⊗ [θ]` of an edge of length `L` and interior dihedral angle `θ`. -/
noncomputable def edgeTerm (L θ : ℝ) : DehnSpace := L ⊗ₜ[ℚ] (Submodule.Quotient.mk θ : Angle)

/-- The Dehn invariant of an edge list (length, interior dihedral angle). -/
noncomputable def dehn (E : List (ℝ × ℝ)) : DehnSpace := (E.map fun e => edgeTerm e.1 e.2).sum

/-- The tetrahedron's dihedral angle δ = arccos(1/3). -/
noncomputable def tetDihedral : ℝ := arccos (1 / 3)

/-- α = arccos(√5/5) = arccos(1/√5). -/
noncomputable def wordAlpha : ℝ := Real.arccos (√5 / 5)

/-- β, with cos² β = 1/3 − 2√5/15. -/
noncomputable def wordBeta : ℝ := Real.arccos ((3 - √5) / √(3 * (10 - 2 * √5)))

/-- The TI hexagon–pentagon dihedral angle, 142.62°. -/
noncomputable def theta1 : ℝ := arccos (-√((5 + 2 * √5) / 15))

/-- The TI hexagon–hexagon dihedral angle (the icosahedron's dihedral angle), 138.19°. -/
noncomputable def theta2 : ℝ := arccos (-(√5 / 3))

/-- The golden ratio. -/
noncomputable def φ : ℝ := (1 + √5) / 2

/-- The TI edge for icosahedron corners the cyclic permutations of `(0, ±1, ±φ)`, cut at a third. -/
noncomputable def tiEdge : ℝ := 2 / 3

/-- **The edge list of the C60 Heptahedron** (length, interior dihedral angle): 15 edges. -/
noncomputable def c60HeptahedronEdges : List (ℝ × ℝ) :=
  List.replicate 3 (tiEdge, theta1) ++ List.replicate 3 (tiEdge, theta2 / 2) ++
    List.replicate 6 (√(2 * (5 + √5) / 45), π / 2) ++ List.replicate 3 ((φ + 4 / 3) / √(φ + 2), 2 * π / 5)

/-- ρ_T: the angle between the tetrahedron's corner axis `(1,1,1)` and the neighbouring face axis `(−1,1,1)`. -/
noncomputable def rhoT : ℝ :=
  arccos ((1 * (-1) + 1 * 1 + 1 * 1) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √((-1) ^ 2 + 1 ^ 2 + 1 ^ 2)))

/-- ρ_C: the angle between the cube's corner axis `(1,1,1)` and the neighbouring face axis `(0,0,1)`. -/
noncomputable def rhoC : ℝ :=
  arccos ((1 * 0 + 1 * 0 + 1 * 1) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 0 ^ 2 + 1 ^ 2)))

/-- The edge list of the flat T piece (tetrahedron edge `a`; `ℓ₁, ℓ₂` the lengths of the edges at rational angles). -/
noncomputable def flatTEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 3 (a / 3, tetDihedral / 2) ++ List.replicate 3 (a / 3, π - rhoT) ++
    List.replicate 6 (ℓ₁, π / 2) ++ List.replicate 3 (ℓ₂, 2 * π / 3)

/-- The edge list of the flat C piece at 1/3 (cube edge `a`). -/
noncomputable def flatCEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 4 (a / 3, π / 4) ++ List.replicate 4 (√2 * a / 3, π - rhoC) ++
    List.replicate 8 (ℓ₁, π / 2) ++ List.replicate 4 (ℓ₂, 2 * π / 3)

/-- ρ_D: the angle between the dodecahedron's corner axis `(1,1,1)` and the axis `(0,1,φ)` of a face through that
corner. -/
noncomputable def rhoD : ℝ :=
  arccos ((1 * 0 + 1 * 1 + 1 * φ) / (√(1 ^ 2 + 1 ^ 2 + 1 ^ 2) * √(0 ^ 2 + 1 ^ 2 + φ ^ 2)))

/-- The dodecahedron's interior dihedral angle: π minus the angle between the outward normals `(0,1,φ)` and
`(0,−1,φ)` of two adjacent faces. -/
noncomputable def dodDihedral : ℝ :=
  π - arccos ((0 * 0 + 1 * (-1) + φ * φ) / (√(0 ^ 2 + 1 ^ 2 + φ ^ 2) * √(0 ^ 2 + (-1) ^ 2 + φ ^ 2)))

/-- The edge list of the flat D piece at 1/3 (dodecahedron edge `a`). -/
noncomputable def flatDEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 5 (a / 3, dodDihedral / 2) ++ List.replicate 5 (φ * a / 3, π - rhoD) ++
    List.replicate 10 (ℓ₁, π / 2) ++ List.replicate 5 (ℓ₂, 2 * π / 3)

/-- The edge list of the deep flat C piece (cube edge `a`, cut at `1 − √2/2`, the truncated cube). -/
noncomputable def flatCDeepEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 4 ((√2 - 1) * a, π / 4) ++ List.replicate 4 ((√2 - 1) * a, π - rhoC) ++
    List.replicate 8 (ℓ₁, π / 2) ++ List.replicate 4 (ℓ₂, 2 * π / 3)

/-- The edge list of the deep flat D piece (dodecahedron edge `a`, cut at `(5 − √5)/10`, the truncated
dodecahedron). -/
noncomputable def flatDDeepEdges (a ℓ₁ ℓ₂ : ℝ) : List (ℝ × ℝ) :=
  List.replicate 5 (√5 * a / 5, dodDihedral / 2) ++ List.replicate 5 (√5 * a / 5, π - rhoD) ++
    List.replicate 10 (ℓ₁, π / 2) ++ List.replicate 5 (ℓ₂, 2 * π / 3)

/-- θ₁ = α + β. -/
theorem theta1_eq : theta1 = wordAlpha + wordBeta := by apply HeptahedraLadder.C60.theta1_eq <;> assumption

/-- θ₂ = 2π − α − 2β. -/
theorem theta2_eq : theta2 = 2 * π - wordAlpha - 2 * wordBeta := by apply HeptahedraLadder.C60.theta2_eq <;> assumption

/-- **Theorem 5**: the Dehn invariant of the C60 Heptahedron's edge list is `1 ⊗ [α]` (`(3/2) a ⊗ α`, `a = 2/3`) … -/
theorem dehn_c60Heptahedron :
    dehn c60HeptahedronEdges = (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by apply HeptahedraLadder.C60.dehn_c60Heptahedron <;> assumption

/-- … which is not zero. -/
theorem dehn_c60Heptahedron_ne_zero : dehn c60HeptahedronEdges ≠ 0 := by apply HeptahedraLadder.C60.dehn_c60Heptahedron_ne_zero <;> assumption

/-- **Theorem 6, flat T piece**: `−(1/2) a ⊗ [δ]` … -/
theorem dehn_flatT (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatTEdges a ℓ₁ ℓ₂) = (-(1 / 2) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle) := by apply HeptahedraLadder.Flat.dehn_flatT <;> assumption

/-- … not zero for `a ≠ 0`. -/
theorem dehn_flatT_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatTEdges a ℓ₁ ℓ₂) ≠ 0 := by apply HeptahedraLadder.Flat.dehn_flatT_ne_zero <;> assumption

/-- **Theorem 6, flat C piece**: `(2√2/3) a ⊗ [δ]` … -/
theorem dehn_flatC (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatCEdges a ℓ₁ ℓ₂) = (2 * √2 / 3 * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle) := by apply HeptahedraLadder.Flat.dehn_flatC <;> assumption

/-- … not zero for `a ≠ 0`. -/
theorem dehn_flatC_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatCEdges a ℓ₁ ℓ₂) ≠ 0 := by apply HeptahedraLadder.Flat.dehn_flatC_ne_zero <;> assumption

/-- **Theorem 6, flat D piece**: `−(5/6) a ⊗ [α] + (5φ/3) a ⊗ [α + β]` … -/
theorem dehn_flatD (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatDEdges a ℓ₁ ℓ₂) =
      (-(5 / 6) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) +
        (5 * φ * a / 3) ⊗ₜ[ℚ] (Submodule.Quotient.mk (wordAlpha + wordBeta) : Angle) := by apply HeptahedraLadder.Flat.dehn_flatD <;> assumption

/-- … not zero for `a ≠ 0`. -/
theorem dehn_flatD_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatDEdges a ℓ₁ ℓ₂) ≠ 0 := by apply HeptahedraLadder.Flat.dehn_flatD_ne_zero <;> assumption

/-- The icosahedron's dihedral angle θ₂ = arccos(−√5/3) is not a rational multiple of π. -/
theorem theta2_not_ratPi : theta2 ∉ ratPi := by apply HeptahedraLadder.Flat.theta2_not_ratPi <;> assumption

/-- **Theorem 6, deep flat C piece**: `(2√2 − 2) a ⊗ [δ]` … -/
theorem dehn_flatCDeep (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatCDeepEdges a ℓ₁ ℓ₂) = ((2 * √2 - 2) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle) := by
  apply HeptahedraLadder.Flat.dehn_flatCDeep <;> assumption

/-- … not zero for `a ≠ 0`. -/
theorem dehn_flatCDeep_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatCDeepEdges a ℓ₁ ℓ₂) ≠ 0 := by apply HeptahedraLadder.Flat.dehn_flatCDeep_ne_zero <;> assumption

/-- **Theorem 6, deep flat D piece**: `−(√5/2) a ⊗ [θ₂]` … -/
theorem dehn_flatDDeep (a ℓ₁ ℓ₂ : ℝ) :
    dehn (flatDDeepEdges a ℓ₁ ℓ₂) = (-(√5 / 2) * a) ⊗ₜ[ℚ] (Submodule.Quotient.mk theta2 : Angle) := by apply HeptahedraLadder.Flat.dehn_flatDDeep <;> assumption

/-- … not zero for `a ≠ 0`. -/
theorem dehn_flatDDeep_ne_zero {a : ℝ} (ha : a ≠ 0) (ℓ₁ ℓ₂ : ℝ) : dehn (flatDDeepEdges a ℓ₁ ℓ₂) ≠ 0 := by apply HeptahedraLadder.Flat.dehn_flatDDeep_ne_zero <;> assumption

end Dehn

/-! ## No lattice-periodic tiling (Theorems 5 and 6) -/

namespace Tiling

open scoped Pointwise

/-- Euclidean 3-space -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- `P` is a convex body: compact, convex, with non-empty interior -/
def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

/-- **the isometric copies `g i '' P` tile space**: (d) `P` is a convex body (compact, convex, non-empty
interior), the index type is countable, and the copies (a) cover space, (b) have pairwise disjoint interiors, and
(c) are locally finite: every bounded set meets only finitely many of them -/
def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite

/-! The flat pieces, each the intersection of its face half-spaces `inner ℝ (N i) x ≤ b i`: faces 0 to `k − 1` the
lateral faces through the centre, then the `k` corner cuts (square to the corner axes, at a third of the edge),
then the face plane. Flat T on the tetrahedron `(1,1,1), (1,−1,−1), (−1,1,−1), (−1,−1,1)`; flat C on the cube
`[−1,1]³`; flat D on the dodecahedron with corners `(±1,±1,±1)` and the cyclic permutations of
`(0, ±φ, ±1/φ)`. -/

noncomputable def fTN : Fin 7 → Space := ![!₂[0, (-2), 2], !₂[(-2), (-2), 0], !₂[(-2), 0, 2], !₂[1, 1, 1], !₂[1, (-1), (-1)], !₂[(-1), 1, (-1)], !₂[1, 1, (-1)]]
noncomputable def fTB : Fin 7 → ℝ := ![0, 0, 0, (5 / 3), (5 / 3), (5 / 3), 1]
noncomputable def fCN : Fin 9 → Space := ![!₂[0, 2, (-2)], !₂[(-2), 0, (-2)], !₂[0, (-2), (-2)], !₂[2, 0, (-2)], !₂[1, 1, 1], !₂[(-1), 1, 1], !₂[(-1), (-1), 1], !₂[1, (-1), 1], !₂[0, 0, 1]]
noncomputable def fCB : Fin 9 → ℝ := ![0, 0, 0, 0, (7 / 3), (7 / 3), (7 / 3), (7 / 3), 1]
noncomputable def fDN : Fin 11 → Space := ![!₂[1, ((-1 / 2) + (1 / 2) * √5), ((-1 / 2) + (-1 / 2) * √5)], !₂[(-1), ((-1 / 2) + (1 / 2) * √5), ((-1 / 2) + (-1 / 2) * √5)], !₂[((-1 / 2) + (-1 / 2) * √5), (-1), ((1 / 2) + (-1 / 2) * √5)], !₂[0, (-2), 0], !₂[((1 / 2) + (1 / 2) * √5), (-1), ((1 / 2) + (-1 / 2) * √5)], !₂[1, 1, 1], !₂[0, ((1 / 2) + (1 / 2) * √5), ((-1 / 2) + (1 / 2) * √5)], !₂[(-1), 1, 1], !₂[((1 / 2) + (-1 / 2) * √5), 0, ((1 / 2) + (1 / 2) * √5)], !₂[((-1 / 2) + (1 / 2) * √5), 0, ((1 / 2) + (1 / 2) * √5)], !₂[0, 1, ((1 / 2) + (1 / 2) * √5)]]
noncomputable def fDB : Fin 11 → ℝ := ![0, 0, 0, 0, 0, (2 + (1 / 3) * √5), (2 + (1 / 3) * √5), (2 + (1 / 3) * √5), (2 + (1 / 3) * √5), (2 + (1 / 3) * √5), ((3 / 2) + (1 / 2) * √5)]
noncomputable def fC2N : Fin 9 → Space := ![!₂[0, 2, (-2)], !₂[(-2), 0, (-2)], !₂[0, (-2), (-2)], !₂[2, 0, (-2)], !₂[1, 1, 1], !₂[(-1), 1, 1], !₂[(-1), (-1), 1], !₂[1, (-1), 1], !₂[0, 0, 1]]
noncomputable def fC2B : Fin 9 → ℝ := ![0, 0, 0, 0, (1 + √2), (1 + √2), (1 + √2), (1 + √2), 1]
noncomputable def fD2N : Fin 11 → Space := ![!₂[1, ((-1 / 2) + (1 / 2) * √5), ((-1 / 2) + (-1 / 2) * √5)], !₂[(-1), ((-1 / 2) + (1 / 2) * √5), ((-1 / 2) + (-1 / 2) * √5)], !₂[((-1 / 2) + (-1 / 2) * √5), (-1), ((1 / 2) + (-1 / 2) * √5)], !₂[0, (-2), 0], !₂[((1 / 2) + (1 / 2) * √5), (-1), ((1 / 2) + (-1 / 2) * √5)], !₂[1, 1, 1], !₂[0, ((1 / 2) + (1 / 2) * √5), ((-1 / 2) + (1 / 2) * √5)], !₂[(-1), 1, 1], !₂[((1 / 2) + (-1 / 2) * √5), 0, ((1 / 2) + (1 / 2) * √5)], !₂[((-1 / 2) + (1 / 2) * √5), 0, ((1 / 2) + (1 / 2) * √5)], !₂[0, 1, ((1 / 2) + (1 / 2) * √5)]]
noncomputable def fD2B : Fin 11 → ℝ := ![0, 0, 0, 0, 0, (1 + (4 / 5) * √5), (1 + (4 / 5) * √5), (1 + (4 / 5) * √5), (1 + (4 / 5) * √5), (1 + (4 / 5) * √5), ((3 / 2) + (1 / 2) * √5)]
/-- The flat T piece. -/
def fTSet : Set Space := {x | ∀ i, inner ℝ (fTN i) x ≤ fTB i}
/-- The flat C piece. -/
def fCSet : Set Space := {x | ∀ i, inner ℝ (fCN i) x ≤ fCB i}
/-- The flat D piece. -/
def fDSet : Set Space := {x | ∀ i, inner ℝ (fDN i) x ≤ fDB i}
/-- The deep flat C piece (cube `[−1,1]³` cut at `1 − √2/2` of its edges). -/
def fC2Set : Set Space := {x | ∀ i, inner ℝ (fC2N i) x ≤ fC2B i}
/-- The deep flat D piece (dodecahedron cut at `(5 − √5)/10` of its edges). -/
def fD2Set : Set Space := {x | ∀ i, inner ℝ (fD2N i) x ≤ fD2B i}
/-- **Theorem 5, periodic case**: the C60 Heptahedron (the piece `C60Cover.c60Heptahedron 0` of Theorem 4), at
any size `a > 0` and in any position `g`, has no lattice-periodic tiling of space by congruent copies, mirror
images allowed: for no lattice basis `v` (with dual vectors `d`) and no finitely many isometries `G (k, 0)`,
`k < m`, do the copies `G (k, x) '' P`, `G (k, x)` = (translation by `∑ x r • v r`) ∘ `G (k, 0)`, tile space. -/
theorem c60Heptahedron_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) :
    ¬ IsTiling (g '' (a • {x : Space | (fun i => x i) ∈ C60Cover.c60Heptahedron 0})) G := by apply HeptahedraLadder.NoTiling.c60Heptahedron_no_periodicTiling <;> assumption

/-- **Theorem 6, periodic case, flat T piece.** -/
theorem flatT_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fTSet)) G := by
  apply HeptahedraLadder.NoTiling.flatT_no_periodicTiling <;> assumption

/-- **Theorem 6, periodic case, flat C piece.** -/
theorem flatC_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fCSet)) G := by
  apply HeptahedraLadder.NoTiling.flatC_no_periodicTiling <;> assumption

/-- **Theorem 6, periodic case, flat D piece.** -/
theorem flatD_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fDSet)) G := by
  apply HeptahedraLadder.NoTiling.flatD_no_periodicTiling <;> assumption

/-- **Theorem 6, periodic case, deep flat C piece.** -/
theorem flatCDeep_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fC2Set)) G := by
  apply HeptahedraLadder.NoTiling.flatCDeep_no_periodicTiling <;> assumption

/-- **Theorem 6, periodic case, deep flat D piece.** -/
theorem flatDDeep_no_periodicTiling {a : ℝ} (ha : 0 < a) (g : Space ≃ᵃⁱ[ℝ] Space) (v d : Fin 3 → Space)
    (hvd : ∀ r s, inner ℝ (d r) (v s) = if r = s then (1 : ℝ) else 0) {m : ℕ} (G : Fin m × (Fin 3 → ℤ) → Space ≃ᵃⁱ[ℝ] Space)
    (hG : ∀ k x z, G (k, x) z = (∑ r, (x r : ℝ) • v r) + G (k, 0) z) : ¬ IsTiling (g '' (a • fD2Set)) G := by
  apply HeptahedraLadder.NoTiling.flatDDeep_no_periodicTiling <;> assumption

end Tiling

/-! ## The symmetries of Q (Proposition 1(d)) -/

/-- **Proposition 1(d): the six permutations are all the symmetries of `Q`.** If `A` is orthogonal and
`x ↦ A x + t` maps `Q` onto `Q`, it is `x ↦ x ∘ σ` for a permutation `σ` of the coordinates. -/
theorem symm_Q_eq_perm (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3) (hA : A.transpose * A = 1)
    (h : (fun x => A *ᵥ x + t) '' Q = Q) : ∃ σ : Equiv.Perm (Fin 3), ∀ x, A *ᵥ x + t = x ∘ σ := by
  apply HeptahedraLadder.symm_Q_eq_perm <;> assumption

/-- **… and there are six of them.** -/
theorem card_symm_Q : Fintype.card (Equiv.Perm (Fin 3)) = 6 := by
  apply HeptahedraLadder.card_symm_Q <;> assumption

/-! ## Free-diagonal tilings: the count (Proposition 2) and the TO clusters (Proposition 3) -/

namespace F2F

/-- The corner `(1,1,1)`. -/
def one3 : Z3 := fun _ => 1

/-- The two ends of the diagonal `d` of the unit cube at `k`. -/
def ends (k : Z3) (d : Diag) : Set Z3 := {k + corner d, k + (one3 - corner d)}

/-- The tiling with diagonal choice `σ`, as its set of tiles. -/
def tiles (σ : Z3 → Diag) : Set (Set R3) := Set.range (tile σ)

/-- Congruent tilings: an isometry `x ↦ A x + t` (`A` orthogonal) maps the tiles of `σ` onto those of `σ'`. -/
def Congruent (σ σ' : Z3 → Diag) : Prop :=
  ∃ (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3), A.transpose * A = 1 ∧
    (fun T => (fun x => A *ᵥ x + t) '' T) '' tiles σ = tiles σ'

/-- **Proposition 2: four choices per cube** (the four diagonals give four different halves). -/
theorem four_choices (k : Z3) : Function.Injective fun d : Diag => piece k d true := by
  apply HeptahedraLadder.F2F.four_choices <;> assumption

/-- **Proposition 2: uncountably many free-diagonal tilings.** -/
theorem tilings_uncountable : ¬ (Set.range tiles).Countable := by
  apply HeptahedraLadder.F2F.tilings_uncountable <;> assumption

/-- **Proposition 2: uncountably many up to congruence**: no countable set of free-diagonal tilings holds a
congruent copy of every free-diagonal tiling. -/
theorem uncountable_up_to_congruence (S : Set (Z3 → Diag)) (hS : S.Countable) :
    ∃ σ, ∀ σ' ∈ S, ¬ Congruent σ' σ := by
  apply HeptahedraLadder.F2F.uncountable_up_to_congruence <;> assumption

/-- **Proposition 3, last part: a TO cluster `p + TO` made of tiles of a free-diagonal tiling forces every unit
cube with corner `p` to be cut on a diagonal through `p`.** -/
theorem TO_cluster_forces (σ : Z3 → Diag) (p : Z3) (S : Set (Z3 × Bool))
    (hS : TOat p = ⋃ τ ∈ S, tile σ τ) (k : Z3) (hk : IsCorner k p) : p ∈ ends k (σ k) := by
  apply HeptahedraLadder.F2F.TO_cluster_forces <;> assumption

end F2F

/-! ## The boxes (Proposition 3, Corollary 1) -/

/-- The box `[2i + k, 2i + k + 2] × [2j + k, 2j + k + 2] × [k, k + 1]`. -/
def box (i j k : ℤ) : Set R3 :=
  {x | ((2 * i + k : ℤ) : ℝ) ≤ x 0 ∧ x 0 ≤ ((2 * i + k + 2 : ℤ) : ℝ) ∧
    ((2 * j + k : ℤ) : ℝ) ≤ x 1 ∧ x 1 ≤ ((2 * j + k + 2 : ℤ) : ℝ) ∧ (k : ℝ) ≤ x 2 ∧ x 2 ≤ ((k + 1 : ℤ) : ℝ)}

/-- The unit cubes of the eight halves of the box at the origin (each cube twice). -/
def boxCube : Fin 8 → Z3 := ![![0, 0, 0], ![0, 0, 0], ![1, 0, 0], ![1, 0, 0], ![0, 1, 0], ![0, 1, 0], ![1, 1, 0], ![1, 1, 0]]

/-- The corners in `B` at which the eight halves are taken. -/
def boxCorner : Fin 8 → Z3 := ![![0, 0, 0], ![1, 1, 1], ![2, 0, 0], ![1, 1, 1], ![0, 2, 0], ![1, 1, 1], ![2, 2, 0], ![1, 1, 1]]

/-- The translation taking the box at the origin to the box at `(i, j, k)`. -/
def boxShift (i j k : ℤ) : Z3 := ![2 * i + k, 2 * j + k, k]

/-- **Proposition 3: every box is the union of eight halves** … -/
theorem box_eq_iUnion (i j k : ℤ) :
    box i j k = ⋃ n, halfZ (boxCube n + boxShift i j k) (boxCorner n + boxShift i j k) := by
  apply HeptahedraLadder.box_eq_iUnion <;> assumption

/-- … **each a half of the TO tiling** (a half of a unit cube, at a corner in `B`). -/
theorem box_halves_TO (i j k : ℤ) (n : Fin 8) :
    IsCorner (boxCube n + boxShift i j k) (boxCorner n + boxShift i j k) ∧
      boxCorner n + boxShift i j k ∈ B := by
  apply HeptahedraLadder.box_halves_TO <;> assumption

/-- **Proposition 3: every box is the image of the dissected box at the origin under a translation** … -/
theorem box_eq_image (i j k : ℤ) : box i j k = (fun x => x + castZ (boxShift i j k)) '' box 0 0 0 := by
  apply HeptahedraLadder.box_eq_image <;> assumption

/-- … **by `2ℤ³` and `(1,1,1)`.** -/
theorem boxShift_eq (i j k : ℤ) : boxShift i j k = (2 : ℤ) • ![i, j, 0] + k • ![1, 1, 1] := by
  apply HeptahedraLadder.boxShift_eq <;> assumption

/-- **Proposition 3: the boxes cover space** … -/
theorem box_cover (x : R3) : ∃ i j k : ℤ, x ∈ box i j k := by
  apply HeptahedraLadder.box_cover <;> assumption

/-- … **with disjoint interiors.** -/
theorem box_interior_disjoint {i j k i' j' k' : ℤ} (h : (i, j, k) ≠ (i', j', k')) :
    Disjoint (interior (box i j k)) (interior (box i' j' k')) := by
  apply HeptahedraLadder.box_interior_disjoint <;> assumption

/-- **Proposition 3: the box at the origin is no truncated octahedron `p + TO`** (every box is its translate by a
point of ℤ³, `box_eq_image`; that no box is a `p + TO` follows by hand). -/
theorem box_ne_TOat (p : Z3) : box 0 0 0 ≠ TOat p := by
  apply HeptahedraLadder.box_ne_TOat <;> assumption

/-- **Corollary 1: `[−1,1]² × [−1,0]` is a box of Proposition 3.** -/
theorem box_lower : box 0 0 (-1) = {x : R3 | |x 0| ≤ 1 ∧ |x 1| ≤ 1 ∧ -1 ≤ x 2 ∧ x 2 ≤ 0} := by
  apply HeptahedraLadder.box_lower <;> assumption

/-! ## The T part of Theorem 2, Proposition 4(b), (c) -/

section Halves

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The point with parameters `s, t, r`. -/
def pt (o a b c : V) (s t r : ℝ) : V := o + s • a + t • b + r • c

/-- The parallelepiped with corner `o` and edges `a, b, c`. -/
def par (o a b c : V) : Set V := {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ x = pt o a b c s t r}

/-- Its half at the corner `o`: `s + t + r ≤ 3/2`. -/
def half1 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ 0 ≤ t ∧ 0 ≤ r ∧ s + t + r ≤ 3 / 2 ∧ s ≤ 1 ∧ t ≤ 1 ∧ r ≤ 1 ∧ x = pt o a b c s t r}

/-- Its other half: `s + t + r ≥ 3/2`. -/
def half2 (o a b c : V) : Set V :=
  {x | ∃ s t r : ℝ, 0 ≤ s ∧ s ≤ 1 ∧ 0 ≤ t ∧ t ≤ 1 ∧ 0 ≤ r ∧ r ≤ 1 ∧ 3 / 2 ≤ s + t + r ∧ x = pt o a b c s t r}

/-- The point reflection through the centre `o + (a + b + c) / 2`. -/
def refl (o a b c : V) (x : V) : V := (2 : ℝ) • (o + (1 / 2 : ℝ) • (a + b + c)) - x

end Halves

/-- The body diagonals as points of `ℝ³`. -/
def dR (i : Fin 4) : R3 := castZ (d i)

/-- The three diagonals other than `d i`, in increasing order. -/
def others : Fin 4 → Fin 3 → Fin 4 := ![![1, 2, 3], ![0, 2, 3], ![0, 1, 3], ![0, 1, 2]]

/-- The rhombohedron `Rh i` (the paper's `R_(i+1)`) on the `d j`, `j ≠ i`, with corner `0`. -/
def Rh (i : Fin 4) : Set R3 := par 0 (dR (others i 0)) (dR (others i 1)) (dR (others i 2))

/-- `R4`: the rhombohedron on `d 0, d 1, d 2` (the paper's `d₁, d₂, d₃`). -/
abbrev R4 : Set R3 := Rh 3

/-- The two halves of `Rh i`: `false` at the corner `0`, `true` at the three-valent corner `−d i`. -/
def tHalf (i : Fin 4) (b : Bool) : Set R3 :=
  if b then half2 0 (dR (others i 0)) (dR (others i 1)) (dR (others i 2))
  else half1 0 (dR (others i 0)) (dR (others i 1)) (dR (others i 2))

/-- The rhombic dodecahedron `{|x_a ± x_b| ≤ 2}`. -/
def RD : Set R3 := {x | ∀ a b : Fin 3, a ≠ b → |x a + x b| ≤ 2 ∧ |x a - x b| ≤ 2}

/-- The translate `b + R4`. -/
def R4at (b : Z3) : Set R3 := {x | x - castZ b ∈ R4}

/-- The pieces of the rhombic-dodecahedron tiling, placed at `c + F`. -/
def rdPieces (c : R3) : Set (Set R3) :=
  {P | ∃ f ∈ F, ∃ (i : Fin 4) (b : Bool), P = (fun z => z + (c + castZ f)) '' tHalf i b}

/-- The pieces of T's pair-hull tiling: the halves of `b + R4`, `b ∈ B`. -/
def hullPieces : Set (Set R3) :=
  {P | ∃ q ∈ B, ∃ b : Bool, P = (fun z => z + castZ q) '' tHalf 3 b}

/-- The dual lattice `B* = {y : y · b ∈ ℤ for all b ∈ B}`. -/
def Bstar : Set R3 := {y | ∀ b ∈ B, ∃ k : ℤ, dotR (castZ b) y = k}

/-- **Theorem 2 (T): two pieces make `R4`** … -/
theorem R4_eq_union : R4 = tHalf 3 false ∪ tHalf 3 true := by
  apply HeptahedraLadder.R4_eq_union <;> assumption

/-- … **the second the point reflection of the first** … -/
theorem R4_half2_eq_refl : tHalf 3 true = refl 0 (dR 0) (dR 1) (dR 2) '' tHalf 3 false := by
  apply HeptahedraLadder.R4_half2_eq_refl <;> assumption

/-- … **`R4` is a primitive cell of `B`: its edges `d 0, d 1, d 2` are a basis of `B`** … -/
theorem d_basis_B (x : Z3) (hx : x ∈ B) : ∃! c : Fin 3 → ℤ, x = c 0 • d 0 + c 1 • d 1 + c 2 • d 2 := by
  apply HeptahedraLadder.d_basis_B <;> assumption

/-- … **its translates by `B` cover space** … -/
theorem R4_cover (x : R3) : ∃ b ∈ B, x ∈ R4at b := by
  apply HeptahedraLadder.R4_cover <;> assumption

/-- … **with disjoint interiors.** -/
theorem R4_interior_disjoint {b b' : Z3} (hb : b ∈ B) (hb' : b' ∈ B) (hne : b ≠ b') :
    Disjoint (interior (R4at b)) (interior (R4at b')) := by
  apply HeptahedraLadder.R4_interior_disjoint <;> assumption

/-- **Theorem 2 (T): the eight halves make the rhombic dodecahedron** … -/
theorem RD_eq_iUnion : RD = ⋃ (i : Fin 4) (b : Bool), tHalf i b := by
  apply HeptahedraLadder.RD_eq_iUnion <;> assumption

/-- … **with disjoint interiors** … -/
theorem tHalf_interior_disjoint {i i' : Fin 4} {b b' : Bool} (h : (i, b) ≠ (i', b')) :
    Disjoint (interior (tHalf i b)) (interior (tHalf i' b')) := by
  apply HeptahedraLadder.tHalf_interior_disjoint <;> assumption

/-- … **and RD is the Voronoi cell of `F`.** -/
theorem RD_eq_voronoi : RD = {x : R3 | ∀ q ∈ F, dotR x x ≤ dotR (x - castZ q) (x - castZ q)} := by
  apply HeptahedraLadder.RD_eq_voronoi <;> assumption

/-- **Proposition 4(b): the rhombic-dodecahedron tiling by T pieces is not a regrouping of T's pair-hull
tiling**: wherever it is placed, some of its pieces are not pieces of the pair-hull tiling. (Its pieces are the
`c + f + tHalf i b`, `f ∈ F`; that they tile space, RD being the Voronoi cell of F, is not a compared statement.) -/
theorem rd_not_regrouping (c : R3) : ¬ rdPieces c ⊆ hullPieces := by
  apply HeptahedraLadder.rd_not_regrouping <;> assumption

/-- **Proposition 4(c): `B* = F/4`** … -/
theorem Bstar_eq (y : R3) : y ∈ Bstar ↔ ∃ f ∈ F, (4 : ℝ) • y = castZ f := by
  apply HeptahedraLadder.Bstar_eq <;> assumption

/-- … **and `ℤ³` is no multiple of `B*`.** -/
theorem Z3_ne_smul_Bstar (lam : ℝ) : Set.range castZ ≠ (fun y => lam • y) '' Bstar := by
  apply HeptahedraLadder.Z3_ne_smul_Bstar <;> assumption

/-! ## The volumes (Corollary 1, Theorem 2) -/

/-- **Every half-cube has volume `1/2`**: `Q` … -/
theorem volume_Q : MeasureTheory.volume Q = ENNReal.ofReal (1 / 2) := by
  apply HeptahedraLadder.volume_Q <;> assumption

/-- … and every half of every unit cube. -/
theorem volume_halfZ {m p : Z3} (hp : IsCorner m p) :
    MeasureTheory.volume (halfZ m p) = ENNReal.ofReal (1 / 2) := by
  apply HeptahedraLadder.volume_halfZ <;> assumption

/-- **Corollary 1: the truncated octahedron has volume `4`** … -/
theorem volume_TO : MeasureTheory.volume TO = ENNReal.ofReal 4 := by
  apply HeptahedraLadder.volume_TO <;> assumption

/-- … and so has every `p + TO`. -/
theorem volume_TOat (p : Z3) : MeasureTheory.volume (TOat p) = ENNReal.ofReal 4 := by
  apply HeptahedraLadder.volume_TOat <;> assumption

/-- **Corollary 1: each outer half is one eighth of the neighbouring truncated octahedron.** -/
theorem outer_one_eighth (s : Fin 3 → Bool) :
    8 * MeasureTheory.volume (halfZ (mS s) (vS s)) = MeasureTheory.volume (TOat (vS s)) := by
  apply HeptahedraLadder.outer_one_eighth <;> assumption

/-- **Corollary 1: every box of Proposition 3 (four cubes) has volume `4`.** -/
theorem volume_box (i j k : ℤ) : MeasureTheory.volume (box i j k) = ENNReal.ofReal 4 := by
  apply HeptahedraLadder.volume_box <;> assumption

/-- **Corollary 1: the cube `[−1,1]³` has volume `8`** … -/
theorem volume_grandCube : MeasureTheory.volume {x : R3 | ∀ i, |x i| ≤ 1} = ENNReal.ofReal 8 := by
  apply HeptahedraLadder.volume_grandCube <;> assumption

/-- … **the sum of the volumes of its sixteen halves, `1/2` each.** -/
theorem volume_grand_sum :
    MeasureTheory.volume {x : R3 | ∀ i, |x i| ≤ 1} = ∑ k, MeasureTheory.volume (grandHalf k) ∧
      ∀ k, MeasureTheory.volume (grandHalf k) = ENNReal.ofReal (1 / 2) := by
  apply HeptahedraLadder.volume_grand_sum <;> assumption

/-- **Theorem 2: every T piece has volume `2`** … -/
theorem volume_tHalf (i : Fin 4) (b : Bool) : MeasureTheory.volume (tHalf i b) = ENNReal.ofReal 2 := by
  apply HeptahedraLadder.volume_tHalf <;> assumption

/-- … **`R4` has volume `4`, the covolume (index) of `B`** … -/
theorem volume_R4 : MeasureTheory.volume R4 = ENNReal.ofReal 4 ∧ (B.index : ℝ) = 4 := by
  apply HeptahedraLadder.volume_R4 <;> assumption

/-- … **and RD has volume `16 = 8 × 2`.** -/
theorem volume_RD : MeasureTheory.volume RD = ENNReal.ofReal 16 := by
  apply HeptahedraLadder.volume_RD <;> assumption

/-! ## Proposition 5, zonotope route -/

/-- `u` is congruent to `e` edge for edge: an orthogonal map carries `u i` to `± e (σ i)`. -/
def EdgeCongr (u e : Fin 3 → R3) : Prop :=
  ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ ∃ σ : Equiv.Perm (Fin 3), ∃ ε : Fin 3 → ℝ,
    (∀ i, ε i = 1 ∨ ε i = -1) ∧ ∀ i, A *ᵥ u i = ε i • e (σ i)

/-- `w` is a fourth vector for `e`: the three triples containing `w` are congruent to `e`. -/
def FourthVector (e : Fin 3 → R3) (w : R3) : Prop :=
  EdgeCongr ![e 0, e 1, w] e ∧ EdgeCongr ![e 0, e 2, w] e ∧ EdgeCongr ![e 1, e 2, w] e

/-- The golden ratio. -/
def phiG : ℝ := (1 + √5) / 2

/-- The C parallelepiped: face centre `(1,0,0)`, `(1,1,1)`, `(1,1,−1)`. -/
def cPar : Fin 3 → R3 := ![![1, 0, 0], ![1, 1, 1], ![1, 1, -1]]

/-- The I parallelepiped, the prolate golden rhombohedron on the icosahedron face `(0,1,φ)`, `(0,−1,φ)`, `(φ,0,1)`. -/
def iPar : Fin 3 → R3 := ![![0, 1, phiG], ![0, -1, phiG], ![phiG, 0, 1]]

/-- The D parallelepiped of Proposition 6: `λX₁`, `μ(X₁+X₂+X₃)`, `μ(X₁+X₂+X₄)`, `λ = (2+φ)/5`, `μ = 2−φ`. -/
def dPar : Fin 3 → R3 := ![((2 + phiG) / 5) • ![0, 1, phiG], (2 - phiG) • ![phiG, 0, 2 * phiG + 1], (2 - phiG) • ![-phiG, 0, 2 * phiG + 1]]

/-- The T parallelepiped, on three body diagonals of the cube. -/
def tPar : Fin 3 → R3 := ![![1, 1, 1], ![1, -1, -1], ![-1, 1, -1]]

/-- **Proposition 5 (zonotope route), C: no fourth vector.** -/
theorem no_fourth_C (w : R3) : ¬ FourthVector cPar w := by
  apply HeptahedraLadder.no_fourth_C <;> assumption

/-- **Proposition 5 (zonotope route), I: no fourth vector.** -/
theorem no_fourth_I (w : R3) : ¬ FourthVector iPar w := by
  apply HeptahedraLadder.no_fourth_I <;> assumption

/-- **Proposition 5 (zonotope route), D: no fourth vector.** -/
theorem no_fourth_D (w : R3) : ¬ FourthVector dPar w := by
  apply HeptahedraLadder.no_fourth_D <;> assumption

/-- **Control: the T parallelepiped has the fourth vector `d 3 = (−1,−1,1)` (the paper's `d₄`; Theorem 2).** -/
theorem fourth_T : FourthVector tPar ![-1, -1, 1] := by
  apply HeptahedraLadder.fourth_T <;> assumption

/-! ## Proposition 5, corner route -/

/-- **The piece of the tetrahedron `(O, A, B, C)`**: the three outer corners cut at 1/3, the corner `O` kept. -/
def piece (A B C : R3) : Set R3 :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 ∧ a ≤ 2 / 3 ∧ b ≤ 2 / 3 ∧ c ≤ 2 / 3 ∧
    x = a • A + b • B + c • C}

/-- Dodecahedron corners: `(±1, ±1, ±1)` and the cyclic permutations of `(0, ±φ, ±1/φ)`, `1/φ = φ − 1`. -/
def dodVert : Fin 20 → R3 := ![![1, 1, 1], ![1, 1, -1], ![1, -1, 1], ![1, -1, -1], ![-1, 1, 1], ![-1, 1, -1], ![-1, -1, 1], ![-1, -1, -1], ![0, phiG, phiG - 1], ![phiG, phiG - 1, 0], ![phiG - 1, 0, phiG], ![0, phiG, 1 - phiG], ![phiG, 1 - phiG, 0], ![1 - phiG, 0, phiG], ![0, -phiG, phiG - 1], ![-phiG, phiG - 1, 0], ![phiG - 1, 0, -phiG], ![0, -phiG, 1 - phiG], ![-phiG, 1 - phiG, 0], ![1 - phiG, 0, -phiG]]
/-- The twelve pentagons, each as its five corners in cyclic order. -/
def dodFace : Fin 12 → Fin 5 → Fin 20 := ![![13, 10, 0, 8, 4], ![11, 8, 0, 9, 1], ![12, 9, 0, 10, 2], ![5, 11, 1, 16, 19], ![3, 12, 2, 14, 17], ![6, 13, 4, 15, 18], ![6, 14, 2, 10, 13], ![5, 15, 4, 8, 11], ![3, 16, 1, 9, 12], ![19, 16, 3, 17, 7], ![17, 14, 6, 18, 7], ![18, 15, 5, 19, 7]]
/-- Icosahedron corners: the cyclic permutations of `(0, ±1, ±φ)`. -/
def icoVert : Fin 12 → R3 := ![![0, 1, phiG], ![1, phiG, 0], ![phiG, 0, 1], ![0, 1, -phiG], ![1, -phiG, 0], ![-phiG, 0, 1], ![0, -1, phiG], ![-1, phiG, 0], ![phiG, 0, -1], ![0, -1, -phiG], ![-1, -phiG, 0], ![-phiG, 0, -1]]
/-- The twenty triangles. -/
def icoFace : Fin 20 → Fin 3 → Fin 12 := ![![0, 2, 1], ![0, 1, 7], ![0, 6, 2], ![0, 5, 6], ![0, 7, 5], ![1, 2, 8], ![1, 3, 7], ![1, 8, 3], ![2, 6, 4], ![2, 4, 8], ![3, 11, 7], ![3, 8, 9], ![3, 9, 11], ![4, 6, 10], ![4, 9, 8], ![4, 10, 9], ![5, 10, 6], ![5, 7, 11], ![5, 11, 10], ![9, 10, 11]]
/-- Cube corners `(±1, ±1, ±1)`. -/
def cubeVert : Fin 8 → R3 := ![![1, 1, 1], ![1, 1, -1], ![1, -1, 1], ![1, -1, -1], ![-1, 1, 1], ![-1, 1, -1], ![-1, -1, 1], ![-1, -1, -1]]
/-- The six squares, each as its four corners in cyclic order. -/
def cubeFace : Fin 6 → Fin 4 → Fin 8 := ![![1, 0, 2, 3], ![6, 4, 5, 7], ![4, 0, 1, 5], ![3, 2, 6, 7], ![2, 0, 4, 6], ![5, 1, 3, 7]]
/-- The centre of dodecahedron face `f`. -/
def dodCentre (f : Fin 12) : R3 := (1 / 5 : ℝ) • ∑ e, dodVert (dodFace f e)

/-- The centre of cube face `f`. -/
def cubeCentre (f : Fin 6) : R3 := (1 / 4 : ℝ) • ∑ e, cubeVert (cubeFace f e)

/-- The D pieces: tetrahedron `(O; centre of face f, corners e and e + 1 of face f)`, cut. -/
def dPiece (p : Fin 12 × Fin 5) : Set R3 :=
  piece (dodCentre p.1) (dodVert (dodFace p.1 p.2)) (dodVert (dodFace p.1 (p.2 + 1)))

/-- The I pieces: tetrahedron `(O; the corners of face f)`, cut. -/
def iPiece (f : Fin 20) : Set R3 := piece (icoVert (icoFace f 0)) (icoVert (icoFace f 1)) (icoVert (icoFace f 2))

/-- The C pieces: tetrahedron `(O; centre of face f, corners e and e + 1 of face f)`, cut. -/
def cPiece (p : Fin 6 × Fin 4) : Set R3 :=
  piece (cubeCentre p.1) (cubeVert (cubeFace p.1 p.2)) (cubeVert (cubeFace p.1 (p.2 + 1)))

/-- The D body: the 60 D pieces round their kept corner. -/
def bodyD : Set R3 := ⋃ p, dPiece p
/-- The I body: the 20 I pieces round their kept corner. -/
def bodyI : Set R3 := ⋃ f, iPiece f
/-- The C body: the 24 C pieces round their kept corner. -/
def bodyC : Set R3 := ⋃ p, cPiece p

/-- The Voronoi cell of the site `c` among the sites `S`. -/
def voronoiCell (S : Set R3) (c : R3) : Set R3 := {x | ∀ q ∈ S, dotR (x - c) (x - c) ≤ dotR (x - q) (x - q)}

/-- **Proposition 5 (corner route), D: the D body is pitted** (a point of its convex hull is not in it). -/
theorem bodyD_pitted : ∃ x ∈ convexHull ℝ bodyD, x ∉ bodyD := by
  apply HeptahedraLadder.bodyD_pitted <;> assumption
/-- **… hence not convex …** -/
theorem bodyD_not_convex : ¬ Convex ℝ bodyD := by
  apply HeptahedraLadder.bodyD_not_convex <;> assumption
/-- **… and no Voronoi cell.** -/
theorem bodyD_ne_voronoi (S : Set R3) (c : R3) : bodyD ≠ voronoiCell S c := by
  apply HeptahedraLadder.bodyD_ne_voronoi <;> assumption
/-- **Proposition 5 (corner route), I.** -/
theorem bodyI_pitted : ∃ x ∈ convexHull ℝ bodyI, x ∉ bodyI := by
  apply HeptahedraLadder.bodyI_pitted <;> assumption
theorem bodyI_not_convex : ¬ Convex ℝ bodyI := by
  apply HeptahedraLadder.bodyI_not_convex <;> assumption
theorem bodyI_ne_voronoi (S : Set R3) (c : R3) : bodyI ≠ voronoiCell S c := by
  apply HeptahedraLadder.bodyI_ne_voronoi <;> assumption
/-- **Proposition 5 (corner route), C.** -/
theorem bodyC_pitted : ∃ x ∈ convexHull ℝ bodyC, x ∉ bodyC := by
  apply HeptahedraLadder.bodyC_pitted <;> assumption
theorem bodyC_not_convex : ¬ Convex ℝ bodyC := by
  apply HeptahedraLadder.bodyC_not_convex <;> assumption
theorem bodyC_ne_voronoi (S : Set R3) (c : R3) : bodyC ≠ voronoiCell S c := by
  apply HeptahedraLadder.bodyC_ne_voronoi <;> assumption

/-! ## Theorem 3 -/

/-- The unit cube. -/
def unitCube : Set R3 := {u | ∀ i, 0 ≤ u i ∧ u i ≤ 1}

/-- A parallelepiped: the image of the unit cube under an invertible affine map. -/
def IsParallelepiped (R : Set R3) : Prop :=
  ∃ M : Matrix (Fin 3) (Fin 3) ℝ, M.det ≠ 0 ∧ ∃ r : R3, R = (fun u => M *ᵥ u + r) '' unitCube

/-- The other half of the unit cube, `𝟙 − Q`. -/
def Qbar : Set R3 := {y | (∀ i, 0 ≤ y i ∧ y i ≤ 1) ∧ 3 / 2 ≤ y 0 + y 1 + y 2}

/-- **Lemma (i)** for every affine image `Ψ(Q)` of the half-cube: if `Ψ(Q) ∪ P′` is a parallelepiped, `P′` closed and
convex, interiors disjoint, then `P′ = Ψ(Qbar)`, the point reflection. Every corner-route piece `piece A B C` is such
an image, under `y ↦ (2/3)(y₀ A + y₁ B + y₂ C)` (library lemma `Q5.piece_eq_image`, not compared). -/
theorem half_lemma_affine (A : Matrix (Fin 3) (Fin 3) ℝ) (hA : A.det ≠ 0) (c : R3) {P' : Set R3}
    (hcl : IsClosed P') (hcv : Convex ℝ P')
    (hdis : Disjoint (interior ((fun y => A *ᵥ y + c) '' Q)) (interior P'))
    (hpar : IsParallelepiped ((fun y => A *ᵥ y + c) '' Q ∪ P')) :
    P' = (fun y => A *ᵥ y + c) '' Qbar := by
  apply HeptahedraLadder.half_lemma_affine <;> assumption

/-- **(iii): a discrete subgroup of ℝ³ has at most three elements independent over ℤ** (any subgroup). -/
theorem card_le_three_of_discrete (L : AddSubgroup R3) [DiscreteTopology L] {n : ℕ} (v : Fin n → R3)
    (hv : ∀ i, v i ∈ L) (hli : LinearIndependent ℤ v) : n ≤ 3 := by
  exact HeptahedraLadder.card_le_three_of_discrete L v hv hli

/-- An orthogonal matrix. -/
def Orth (g : Matrix (Fin 3) (Fin 3) ℝ) : Prop := g.transpose * g = 1

/-- The set `S` placed by the isometry `y ↦ c + g y`. -/
def place (c : R3) (g : Matrix (Fin 3) (Fin 3) ℝ) (S : Set R3) : Set R3 := (fun y => c + g *ᵥ y) '' S

/-- A tiling of space, for Theorem 3: closed tiles covering space, distinct tiles with disjoint interiors (weaker than
`Tiling.IsTiling`: no convexity, countability or local finiteness is asked). -/
def IsTiling {ι : Type} (T : ι → Set R3) : Prop :=
  (∀ i, IsClosed (T i)) ∧ ⋃ i, T i = univ ∧ ∀ i j, i ≠ j → Disjoint (interior (T i)) (interior (T j))

/-- `S` is a placed copy of one of the body pieces. -/
def IsCopy {κ : Type} (P : κ → Set R3) (S : Set R3) : Prop := ∃ c g k, Orth g ∧ S = place c g (P k)

/-- Tile `i` lies in a cluster: the whole body placed round one kept corner, all its pieces tiles. -/
def InCluster {κ ι : Type} (P : κ → Set R3) (T : ι → Set R3) (i : ι) : Prop :=
  ∃ c g, Orth g ∧ (∀ m, ∃ j, T j = place c g (P m)) ∧ ∃ k, T i = place c g (P k)

/-- Tile `i` lies in a parallelepiped made of it and one other convex tile. -/
def InParallelepiped {ι : Type} (T : ι → Set R3) (i : ι) : Prop :=
  ∃ j, j ≠ i ∧ Convex ℝ (T j) ∧ IsParallelepiped (T i ∪ T j)

/-- Every tile that is a copy of a piece lies in a cluster and in a parallelepiped. -/
def TwoGroupings {κ ι : Type} (P : κ → Set R3) (T : ι → Set R3) : Prop :=
  ∀ i, IsCopy P (T i) → InCluster P T i ∧ InParallelepiped T i

/-- **Theorem 3, D**: no tiling with a copy of a D piece (placed by any isometry, mirror images allowed) has every such
copy both in a 60-piece cluster round its kept corner and in a parallelepiped made of it and one other convex tile. -/
theorem theorem3_D {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy dPiece (T i)) :
    ¬ TwoGroupings dPiece T := by
  apply HeptahedraLadder.theorem3_D <;> assumption

/-- **Theorem 3, I** (20-piece clusters). -/
theorem theorem3_I {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy iPiece (T i)) :
    ¬ TwoGroupings iPiece T := by
  apply HeptahedraLadder.theorem3_I <;> assumption

/-- **Theorem 3, C** (24-piece clusters). -/
theorem theorem3_C {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy cPiece (T i)) :
    ¬ TwoGroupings cPiece T := by
  apply HeptahedraLadder.theorem3_C <;> assumption

end

end DictoCubeC60
