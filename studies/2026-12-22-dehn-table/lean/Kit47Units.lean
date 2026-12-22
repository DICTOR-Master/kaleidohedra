/-
The Dehn table, Table B in Lean (DICTO, decision 1a of 21 Dec 2026): the Dehn balance of the three repeating units of
paper #47, from the invariants of `DehnTable/Kit47.lean`, and the link to the necessity theorems of
`DehnTable/Bridges.lean` and `DehnTable/Periodic.lean`.

* `P`, the half octahedron: `halfOct` (the canon's octahedron doubled, `|x| + |y| + |z| ≤ 2`, cut by `z ≥ 0`; edge `2√2`):
  **`dehn_halfOct`: `−12√2 ⊗ T`** (half the octahedron's: the cut `dehnSet_cut` and the mirror `z ↦ −z`).
* `Q`, the face pyramid of the tetrahedron: `tetPyr k` (the canon's tetrahedron, edge `2√2`, split into its four face
  pyramids by the planes through the centre: `x` goes to the face `k` with the largest `⟪n_k, x⟫`):
  `tetra_dissection`, **`dehn_tetPyr`: `3√2 ⊗ T`**; at edge 1 **`dehn_Q`: `3/2 ⊗ T`**; at edge `L = φ²/√2`
  (the icosahedron slab) **`dehn_Qp`: `(3√2 φ²/4) ⊗ T`**.
* The three units of #47 (one repeating unit each):
  - **`octetSlab_balance`**: `4 T + 4 P` and `16 Q + 4 P` (one layer of the octet slab) have Dehn sum zero;
  - **`dodSlab_balance`**: `D + S + 2X + 2Y` (the dodecahedron slab) has Dehn sum zero, for every convex dissection of the
    non-convex `S` and `X` (`IsSDissection`, `IsXDissection`);
  - **`icoSlab_balance`**: `I + 6A + 8Q′` (one (111) layer of the octet of edge `L`) has Dehn sum zero, `A` the Admiral
    Cap as its two tetrahedra.
* The link to the necessity theorems: `dodeca_similar`, `icosa_similar` (the kit's dodecahedron and icosahedron are
  similar copies of the canon's, at scales `φ/4` and `1/4`, so they are tiles of `PlatonicOrZero`); **`dod_bridges_budget`,
  `ico_bridges_budget`**: in each unit the bridges carry the `wordAlpha` reading `30`, exactly the budget
  `30 (2√5 − 2) a_D` resp. `120 a_I` that `bridges_alphaPart` / `periodic_bridges_alphaPart` demand of them; controls
  `dodSlab_without_bridges_ne`, `icoSlab_without_bridges_ne` (the units without their bridges have nonzero Dehn sum).

Not proved here (named in the study README and ROADMAP): that the units' tiles, translated by the slab lattices, have
pairwise disjoint interiors and fill the slab (`hdisj`, `hcov` of `dehn_sum_slab`); with them, `dehn_sum_slab` gives the
balances above directly and `slab_without_bridges` the necessity.

Credits: the Dehn Canon (DICTO, PALOMAR-2026-11-20-000003): `dehnSet_cut`, `dehnSet_dissection`, `dehnSet_tetra_tet`,
`dehnSet_oct`; Mix057 (#47 kit): `hyperplane_null`. With Claude (Anthropic). No `sorry`.
-/
module

public import DehnTable.Kit47
public import DehnTable.Periodic

@[expose] public section

open Set MeasureTheory TensorProduct
open scoped RealInnerProductSpace Pointwise

namespace DehnTable.Kit47

open DehnCanon.Library DictoHeptahedraProof DictoNesting DictoNesting.Mix057

/-! ### The three basis directions as vectors -/

noncomputable def uT : DehnSpace := (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle)
noncomputable def uA : DehnSpace := (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle)
noncomputable def uB : DehnSpace := (1 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle)

lemma tT (L : ℝ) : L ⊗ₜ[ℚ] (Submodule.Quotient.mk tetDihedral : Angle) = L • uT := by
  rw [uT, TensorProduct.smul_tmul', smul_eq_mul, mul_one]
lemma tA (L : ℝ) : L ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) = L • uA := by
  rw [uA, TensorProduct.smul_tmul', smul_eq_mul, mul_one]
lemma tB (L : ℝ) : L ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle) = L • uB := by
  rw [uB, TensorProduct.smul_tmul', smul_eq_mul, mul_one]
lemma eT (L : ℝ) : edgeTerm L tetDihedral = L • uT := tT L

lemma alphaPart_uT : alphaPart uT = 0 := alphaPart_edgeTerm_tet 1
lemma alphaPart_uA : alphaPart uA = 1 := alphaPart_tmul_alpha 1
lemma alphaPart_uB : alphaPart uB = 0 := alphaPart_tmul_beta 1

/-! ### Isometries and half-spaces -/

lemma image_sol (g : R3 ≃ₗᵢ[ℝ] R3) {ι : Type} (a : ι → R3) (b : ι → ℝ) :
    g '' sol a b = sol (fun i => g (a i)) b := by
  ext x
  constructor
  · rintro ⟨y, hy, rfl⟩ i
    show ⟪g (a i), g y⟫ ≤ b i
    rw [g.inner_map_map]; exact hy i
  · intro hx
    refine ⟨g.symm x, fun i => ?_, by simp⟩
    have := hx i
    show ⟪a i, g.symm x⟫ ≤ b i
    rwa [← g.inner_map_map, g.apply_symm_apply]

lemma image_hsLe (g : R3 ≃ₗᵢ[ℝ] R3) (c : R3) (d : ℝ) : g '' hsLe c d = hsLe (g c) d := by
  ext x
  constructor
  · rintro ⟨y, hy, rfl⟩
    show ⟪g c, g y⟫ ≤ d
    rw [g.inner_map_map]; exact hy
  · intro hx
    refine ⟨g.symm x, ?_, by simp⟩
    show ⟪c, g.symm x⟫ ≤ d
    have : ⟪g c, x⟫ ≤ d := hx
    rwa [← g.inner_map_map, g.apply_symm_apply]

/-! ### `P`: the half octahedron -/

/-- The unit vector `e_z`. -/
noncomputable def ez : R3 := !₂[0, 0, 1]

lemma ez_ne : ez ≠ 0 := by
  intro h; have := congrArg (fun v : R3 => v 2) h; simp [ez] at this

/-- **`P`, the half octahedron** (edge `2√2`): the doubled canon octahedron `|x| + |y| + |z| ≤ 2` cut by `z ≥ 0`. -/
noncomputable def halfOct : Set R3 := (2 : ℝ) • octSet ∩ hsGe ez 0

lemma octSet2_eq : (2 : ℝ) • octSet = piece z0 oZ (fun _ => (2, 0)) := by
  rw [octSet_eq, two_eq, smul_sol_ev _ _ _ (by decide), piece_zero]; congr 1

lemma flip_oct2 : capIso 1 '' ((2 : ℝ) • octSet) = (2 : ℝ) • octSet := by
  rw [octSet2_eq]
  exact image_piece _ _ (capIso_evV 1) (by decide) (by decide +kernel) (by decide +kernel)

lemma flip_hsGe : capIso 1 '' hsGe ez 0 = hsLe ez 0 := by
  rw [hsGe, image_hsLe, neg_zero]
  congr 1
  ext i; fin_cases i <;> simp [capIso, flipL_apply, ez]

lemma isPoly_oct2 : IsPoly ((2 : ℝ) • octSet) := isPoly_smul isPoly_oct (by norm_num)

/-- **`P` (the half octahedron of edge `2√2`) has Dehn invariant `−12√2 ⊗ T`**, half the octahedron's (`−24√2 ⊗ T`). -/
theorem dehn_halfOct : dehnSet halfOct = edgeTerm (-12 * √2) tetDihedral := by
  have hcut := dehnSet_cut isPoly_oct2 ez 0 ez_ne
  have hlow : (2 : ℝ) • octSet ∩ hsLe ez 0 = capIso 1 '' halfOct := by
    rw [halfOct, Set.image_inter (capIso 1).injective, flip_oct2, flip_hsGe]
  rw [hlow, dehnSet_limage, dehnSet_smul_set (by norm_num), dehnSet_oct, smul_edgeTerm] at hcut
  rw [← halfOct] at hcut
  have h2 : (2 : ℝ) • dehnSet halfOct = (2 : ℝ) • edgeTerm (-12 * √2) tetDihedral := by
    rw [two_smul, ← hcut, smul_edgeTerm]
  exact smul_right_injective _ (by norm_num : (2 : ℝ) ≠ 0) h2

/-! ### `Q`: the face pyramids of the tetrahedron -/

/-- The face pyramid of the canon's tetrahedron on face `k`: the points of the tetrahedron where `⟪n_k, x⟫` is largest. -/
def qN (k : Fin 4) : Fin 4 ⊕ Fin 4 → R3 := Sum.elim tetN (fun j => tetN j - tetN k)
def qB : Fin 4 ⊕ Fin 4 → ℝ := Sum.elim (fun _ => 1) (fun _ => 0)
def tetPyr (k : Fin 4) : Set R3 := sol (qN k) qB

lemma tetPyr_sub (k : Fin 4) : tetPyr k ⊆ tetraSet := fun x hx j => hx (Sum.inl j)

lemma isPoly_tetPyr (k : Fin 4) : IsPoly (tetPyr k) :=
  ⟨isPoly_tetra.1.subset (tetPyr_sub k), Fin 4 ⊕ Fin 4, inferInstance, qN k, qB, rfl⟩

lemma mem_tetPyr {k : Fin 4} {x : R3} : x ∈ tetPyr k ↔ x ∈ tetraSet ∧ ∀ j, ⟪tetN j, x⟫ ≤ ⟪tetN k, x⟫ := by
  constructor
  · intro hx
    refine ⟨tetPyr_sub k hx, fun j => ?_⟩
    have := hx (Sum.inr j)
    simp only [qN, qB, Sum.elim_inr, inner_sub_left] at this
    linarith
  · rintro ⟨hx, hj⟩ o
    rcases o with j | j
    · exact hx j
    · show ⟪tetN j - tetN k, x⟫ ≤ 0
      rw [inner_sub_left]; linarith [hj j]

lemma tetN_sub_ne (k l : Fin 4) (h : k ≠ l) : tetN l - tetN k ≠ 0 := by
  intro h0
  have h0' : ∀ i, (tetN l - tetN k) i = 0 := fun i => by rw [h0]; rfl
  have a := h0' 0; have b := h0' 1; have c := h0' 2
  fin_cases k <;> fin_cases l <;> simp [tetN] at h a b c <;> linarith

/-- **The tetrahedron is the union of its four face pyramids, with pairwise disjoint interiors.** -/
theorem tetra_dissection : (⋃ k, tetPyr k) = tetraSet ∧
    Pairwise fun k l => Disjoint (interior (tetPyr k)) (interior (tetPyr l)) := by
  refine ⟨subset_antisymm (iUnion_subset tetPyr_sub) fun x hx => ?_, fun k l h => ?_⟩
  · obtain ⟨k, -, hk⟩ := Finset.exists_max_image Finset.univ (fun k => ⟪tetN k, x⟫) Finset.univ_nonempty
    exact mem_iUnion.2 ⟨k, mem_tetPyr.2 ⟨hx, fun j => hk j (Finset.mem_univ _)⟩⟩
  · refine disjoint_interior_of_null volume (measure_mono_null (fun x hx => ?_)
      (hyperplane_null _ (tetN_sub_ne k l h) 0))
    obtain ⟨⟨-, h1⟩, ⟨-, h2⟩⟩ := And.intro (mem_tetPyr.1 hx.1) (mem_tetPyr.1 hx.2)
    show ⟪tetN l - tetN k, x⟫ = 0
    rw [inner_sub_left]; linarith [h1 l, h2 k]

/-- The flips taking face pyramid 0 to face pyramid `k` (they permute the faces). -/
noncomputable def tflip : Fin 4 → R3 ≃ₗᵢ[ℝ] R3 :=
  ![LinearIsometryEquiv.refl ℝ R3, flipL ![true, true, false], flipL ![true, false, true], flipL ![false, true, true]]
def tperm : Fin 4 → Equiv.Perm (Fin 4) :=
  ![Equiv.refl _, Equiv.swap 0 1 * Equiv.swap 2 3, Equiv.swap 0 2 * Equiv.swap 1 3, Equiv.swap 0 3 * Equiv.swap 1 2]

lemma tflip_tetN (k j : Fin 4) : tflip k (tetN j) = tetN (tperm k j) := by
  ext i
  fin_cases k <;> fin_cases j <;> fin_cases i <;>
    simp [tflip, tperm, flipL_apply, tetN, Equiv.swap_apply_def, Equiv.Perm.mul_apply]

lemma sol_reindex {ι : Type} (a : ι → R3) (b : ι → ℝ) (e : ι ≃ ι) :
    sol (fun i => a (e i)) (fun i => b (e i)) = sol a b := by
  ext x
  constructor
  · intro h i; have := h (e.symm i); simpa using this
  · intro h i; exact h (e i)

lemma tetPyr_image (k : Fin 4) : tflip k '' tetPyr 0 = tetPyr k := by
  rw [tetPyr, image_sol]
  have e : (fun o => tflip k (qN 0 o)) = fun o => qN k (Equiv.sumCongr (tperm k) (tperm k) o) := by
    funext o
    rcases o with j | j
    · simp only [qN, Sum.elim_inl, Equiv.sumCongr_apply, Sum.map_inl, tflip_tetN]
    · simp only [qN, Sum.elim_inr, Equiv.sumCongr_apply, Sum.map_inr, map_sub, tflip_tetN]
      congr 2
      fin_cases k <;> rfl
  have eb : qB = fun o => qB (Equiv.sumCongr (tperm k) (tperm k) o) := by
    funext o; rcases o with j | j <;> rfl
  rw [e, eb, sol_reindex (qN k) qB]
  rfl

/-- **The face pyramid of the tetrahedron of edge `2√2` has Dehn invariant `3√2 ⊗ T`.** -/
theorem dehn_tetPyr (k : Fin 4) : dehnSet (tetPyr k) = edgeTerm (3 * √2) tetDihedral := by
  have hall : ∀ k, dehnSet (tetPyr k) = dehnSet (tetPyr 0) := fun k => by rw [← tetPyr_image k, dehnSet_limage]
  obtain ⟨hU, hd⟩ := tetra_dissection
  have hsum := dehnSet_dissection isPoly_tetra isPoly_tetPyr hU hd
  simp only [hall, Finset.sum_const, Finset.card_univ, Fintype.card_fin, dehnSet_tetra_tet] at hsum
  rw [hall k]
  have h4 : (4 : ℝ) • dehnSet (tetPyr 0) = (4 : ℝ) • edgeTerm (3 * √2) tetDihedral := by
    rw [show (4 : ℝ) = ((4 : ℕ) : ℝ) by norm_num, Nat.cast_smul_eq_nsmul, ← hsum, smul_edgeTerm]
    congr 1; push_cast; ring
  exact smul_right_injective _ (by norm_num : (4 : ℝ) ≠ 0) h4

/-- `Q` at edge 1 (the tetrahedron of edge 1): `3/2 ⊗ T`. -/
noncomputable def pyrQ : Set R3 := (1 / (2 * √2) : ℝ) • tetPyr 0

theorem dehn_Q : dehnSet pyrQ = edgeTerm (3 / 2) tetDihedral := by
  rw [pyrQ, dehnSet_smul_set (by positivity), dehn_tetPyr, smul_edgeTerm]
  congr 1; field_simp

/-- `Q′`: `Q` at edge `L = φ²/√2` (the icosahedron slab): the face pyramid scaled by `L/(2√2) = φ²/4`. -/
noncomputable def pyrQp : Set R3 := (gold ^ 2 / 4 : ℝ) • tetPyr 0

theorem dehn_Qp : dehnSet pyrQp = edgeTerm (3 * √2 * gold ^ 2 / 4) tetDihedral := by
  rw [pyrQp, dehnSet_smul_set (by have := gold_pos'; positivity), dehn_tetPyr, smul_edgeTerm]
  congr 1; ring

/-! ### Dissections of the non-convex `X` and `S` -/

/-- A dissection of `X` into convex polytopes: with the roof pointing in they fill the cube of edge `φ`. -/
def IsXDissection {κ : Type} (x : κ → Set R3) : Prop :=
  (∀ k, IsPoly (x k)) ∧ (⋃ k, x k) ∪ roof = cubeφ ∧
    (Pairwise fun k l => Disjoint (interior (x k)) (interior (x l))) ∧
    ∀ k, Disjoint (interior (x k)) (interior roof)

/-- A dissection of the Dogstar into convex polytopes: with the six roofs pointing in they fill the cube. -/
def IsSDissection {κ : Type} (s : κ → Set R3) : Prop :=
  (∀ k, IsPoly (s k)) ∧ (⋃ k, s k) ∪ (⋃ i, (1 / 2 : ℝ) • roofs i) = cubeφ ∧
    (Pairwise fun k l => Disjoint (interior (s k)) (interior (s l))) ∧
    ∀ k i, Disjoint (interior (s k)) (interior ((1 / 2 : ℝ) • roofs i))

/-! ### The three units of #47 -/

/-- **The octet slab, one layer: `4 T + 4 P` and `16 Q + 4 P` have Dehn sum zero** (edge `2√2`). -/
theorem octetSlab_balance :
    (4 : ℝ) • dehnSet tetraSet + (4 : ℝ) • dehnSet halfOct = 0 ∧
    (16 : ℝ) • dehnSet (tetPyr 0) + (4 : ℝ) • dehnSet halfOct = 0 := by
  rw [dehnSet_tetra_tet, dehn_halfOct, dehn_tetPyr, eT, eT, eT]
  constructor <;> module

/-- **The dodecahedron slab: `D + S + 2X + 2Y` has Dehn sum zero**, for any convex dissections of `S` and of the two
`X`. -/
theorem dodSlab_balance {κ₁ κ₂ κ₃ : Type} [Fintype κ₁] [Fintype κ₂] [Fintype κ₃]
    (s : κ₁ → Set R3) (x : κ₂ → Set R3) (x' : κ₃ → Set R3)
    (hs : IsSDissection s) (hx : IsXDissection x) (hx' : IsXDissection x') :
    dehnSet dodeca + (∑ k, dehnSet (s k) + ∑ k, dehnSet (x k) + ∑ k, dehnSet (x' k) + dehnSet pieceY +
      dehnSet pieceY) = 0 := by
  obtain ⟨hs1, hs2, hs3, hs4⟩ := hs
  obtain ⟨hx1, hx2, hx3, hx4⟩ := hx
  obtain ⟨hy1, hy2, hy3, hy4⟩ := hx'
  rw [dehn_dodeca, dehn_dogstar s hs1 hs2 hs3 hs4, dehn_X x hx1 hx2 hx3 hx4, dehn_X x' hy1 hy2 hy3 hy4, dehn_Y]
  simp only [tA]
  module

/-- **The icosahedron slab, one (111) layer of the octet of edge `L`: `I + 6A + 8Q′` has Dehn sum zero.** -/
theorem icoSlab_balance :
    dehnSet icosa + (6 : ℝ) • (dehnSet (capHalf 0) + dehnSet (capHalf 1)) + (8 : ℝ) • dehnSet pyrQp = 0 := by
  rw [dehn_icosa, dehn_admiralCap, dehn_Qp, eT]
  simp only [tT, tA, tB]
  module

/-- The octahedron of edge `L` is balanced by eight `Q′` (two tetrahedra of edge `L`): the octet at edge `L`. -/
theorem octaL_Qp : dehnSet octaL + (8 : ℝ) • dehnSet pyrQp = 0 := by
  rw [dehn_octaL, dehn_Qp, eT, eT]; module

/-! ### The link to the necessity theorems -/

lemma swapL_swapL (x : R3) : swapL (swapL x) = x := by
  ext i; fin_cases i <;> simp [swapL, permL_apply, Equiv.swap_apply_def]

lemma image_half' (g : R3 ≃ₗᵢ[ℝ] R3) (c : ℝ) (S : Set R3) : g '' (c • S) = c • (g '' S) := by
  rw [← Set.image_smul, ← Set.image_smul, Set.image_image, Set.image_image]
  simp only [map_smul]

/-- The kit's dodecahedron is a similar copy of the canon's, at scale `φ/4`. -/
theorem dodeca_similar : dodeca = swapL '' ((gold / 4 : ℝ) • dodSet) ∧ IsSimilarCopy dodSet dodeca := by
  have e : swapL '' PDod.S = (gold / 2) • dodSet := by
    have := congrArg (fun S => (1 / 2 : ℝ) • S) pdod_frame
    simp only [smul_smul] at this
    rw [show (1 / 2 : ℝ) * 2 = 1 by norm_num, one_smul] at this
    rw [this]; congr 1; ring
  have h1 : swapL '' dodeca = (gold / 4 : ℝ) • dodSet := by
    rw [dodeca, image_half', e, smul_smul]; congr 1; ring
  have h2 : dodeca = swapL '' ((gold / 4 : ℝ) • dodSet) := by
    rw [← h1, Set.image_image]; simp [swapL_swapL]
  refine ⟨h2, gold / 4, by have := gold_pos'; positivity, swapL.toAffineIsometryEquiv, ?_⟩
  rw [LinearIsometryEquiv.coe_toAffineIsometryEquiv]; exact h2

/-- The kit's icosahedron is a similar copy of the canon's, at scale `1/4`. -/
theorem icosa_similar : icosa = (1 / 4 : ℝ) • icoSet ∧ IsSimilarCopy icoSet icosa := by
  have h : icosa = (1 / 4 : ℝ) • icoSet := by
    rw [icosa, ← pico_frame, smul_smul]; norm_num
  refine ⟨h, 1 / 4, by norm_num, AffineIsometryEquiv.refl ℝ R3, ?_⟩
  rw [AffineIsometryEquiv.coe_refl, Set.image_id]; exact h

theorem dodeca_platonic : PlatonicOrZero dodeca := Or.inl dodeca_similar.2
theorem icosa_platonic : PlatonicOrZero icosa := Or.inr (Or.inl icosa_similar.2)

/-- **The bridges of the dodecahedron slab meet the budget exactly**: `S`, `2X`, `2Y` carry the `wordAlpha` reading
`30 = 30 (2√5 − 2) · (φ/4)`, the budget `bridges_alphaPart` demands for one dodecahedron at scale `φ/4`. -/
theorem dod_bridges_budget {κ₁ κ₂ κ₃ : Type} [Fintype κ₁] [Fintype κ₂] [Fintype κ₃]
    (s : κ₁ → Set R3) (x : κ₂ → Set R3) (x' : κ₃ → Set R3)
    (hs : IsSDissection s) (hx : IsXDissection x) (hx' : IsXDissection x') :
    alphaPart (∑ k, dehnSet (s k) + ∑ k, dehnSet (x k) + ∑ k, dehnSet (x' k) + dehnSet pieceY + dehnSet pieceY) =
      30 ∧ alphaPart (dehnSet dodeca) = -30 ∧ 30 * (2 * √5 - 2) * (gold / 4) = 30 := by
  have hb := dodSlab_balance s x x' hs hx hx'
  have hd : alphaPart (dehnSet dodeca) = -30 := by rw [dehn_dodeca, alphaPart_tmul_alpha]
  refine ⟨?_, hd, ?_⟩
  · have := congrArg alphaPart hb
    rw [map_add, map_zero, hd] at this; linarith
  · simp only [gold]; linear_combination (15 / 2 : ℝ) * h5

/-- **The bridges of the icosahedron slab meet the budget exactly**: `6A + 8Q′` carry the reading `30 = 120 · (1/4)`, the
budget for one icosahedron at scale `1/4`. -/
theorem ico_bridges_budget :
    alphaPart ((6 : ℝ) • (dehnSet (capHalf 0) + dehnSet (capHalf 1)) + (8 : ℝ) • dehnSet pyrQp) = 30 ∧
      alphaPart (dehnSet icosa) = -30 ∧ (120 : ℝ) * (1 / 4) = 30 := by
  have hb := icoSlab_balance
  have hi : alphaPart (dehnSet icosa) = -30 := by
    rw [dehn_icosa, map_add, alphaPart_tmul_alpha, alphaPart_tmul_beta]; norm_num
  refine ⟨?_, hi, by norm_num⟩
  have := congrArg alphaPart hb
  rw [add_assoc, map_add, map_zero, hi] at this; linarith

/-- Negative control: the dodecahedron slab without its bridges (`D` alone, the cubes having invariant zero) does not
balance. -/
theorem dodSlab_without_bridges_ne : dehnSet dodeca ≠ 0 := by
  intro h; have := congrArg alphaPart h; rw [dehn_dodeca, alphaPart_tmul_alpha, map_zero] at this; norm_num at this

/-- Negative control: the icosahedron slab without its bridges does not balance. -/
theorem icoSlab_without_bridges_ne : dehnSet icosa ≠ 0 := by
  intro h; have := congrArg alphaPart h
  rw [dehn_icosa, map_add, alphaPart_tmul_alpha, alphaPart_tmul_beta, map_zero] at this; norm_num at this

/-- Negative control: without its `Q′` (only `I + 6A`) the icosahedron slab does not balance (its `T` part is the
octahedron's). -/
theorem icoSlab_without_Qp_ne :
    dehnSet icosa + (6 : ℝ) • (dehnSet (capHalf 0) + dehnSet (capHalf 1)) = dehnSet octaL ∧ dehnSet octaL ≠ 0 := by
  refine ⟨?_, ?_⟩
  · rw [dehn_icosa, dehn_admiralCap, dehn_octaL, eT]; simp only [tT, tA, tB]; module
  · intro h
    rw [dehn_octaL] at h
    have hne : (-6 * √2 * gold ^ 2) ≠ 0 := by
      have := gold_pos'
      have : 0 < √2 * gold ^ 2 := by positivity
      intro h0; linarith
    exact edgeTerm_ne_zero hne tetDihedral_not_ratPi h

end DehnTable.Kit47
