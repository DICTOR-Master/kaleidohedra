module

public import Mathlib
public import DictoHeptahedra.Stars
public import DictoHeptahedra.Corollary
public import DictoHeptahedra.Tiling
public import DehnCanon.Dehn4Similar

@[expose] public section

/-!
# The cuts must sum to one (Proposition 4 of #126)

Cut the three outer corners `X₁, X₂, X₃` of a tetrahedron `T = O X₁ X₂ X₃` at fractions `c₁, c₂, c₃`
(`cᵢ ≥ 0`, `cᵢ + cⱼ ≤ 1`) by planes parallel to the opposite faces: `cutTetC` (at thirds it is `cutTet`, with all
fractions `0` it is `T`). `dehn_cut`: the Dehn invariant of the piece is `(1 − c₁ − c₂ − c₃) D(T)`. `dehn_cut_zero_iff`:
when `D(T) ≠ 0`, the invariant of the piece is zero exactly when `c₁ + c₂ + c₃ = 1`. With Debrunner's theorem (a
polyhedron that tiles space has Dehn invariant zero; cited by the paper, not proved here) this is the paper's "can
fill space only if". `regular_cut_zero_iff`: the regular tetrahedron, whose invariant is not zero.

The Dehn invariant is `dehnSet` of DICTO's own library *The Dehn Canon* (DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003; twelve of its
modules are included in `DictoHeptahedra/Canon/`): it is defined from the solid as a set of points, is additive over
dissections into convex polytopes (`dehnSet_dissection`), unchanged by rigid motions (`dehnSet_image`) and multiplied
by `a` under scaling by `a > 0` (`dehnSet_smul_set`). The proof here: in the coordinates of the three edges from `O`,
the tetrahedron is the piece and three corners; corner `i` is the tetrahedron scaled by `cᵢ` and translated (a single
point when `cᵢ = 0`, of invariant zero because it has no interior); two of the four parts lie on opposite sides of a
coordinate plane.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

open scoped RealInnerProductSpace Pointwise
open Set Module DehnCanon.Library

section Def

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The tetrahedron `O, X₁, X₂, X₃` with its outer corners `X₁, X₂, X₃` cut at fractions `c₁, c₂, c₃` by planes parallel
to the opposite faces: barycentric coordinate at `Xᵢ` at most `1 - cᵢ`. -/
def cutTetC (O X₁ X₂ X₃ : V) (c₁ c₂ c₃ : ℝ) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ l₁ + l₂ + l₃ ≤ 1 ∧ l₁ ≤ 1 - c₁ ∧ l₂ ≤ 1 - c₂ ∧ l₃ ≤ 1 - c₃ ∧
    x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

/-- Cut at thirds, it is the piece `cutTet` of Corollary 2. -/
theorem cutTetC_third (O X₁ X₂ X₃ : V) : cutTetC O X₁ X₂ X₃ (1 / 3) (1 / 3) (1 / 3) = cutTet O X₁ X₂ X₃ := by
  have e : (1 - 1 / 3 : ℝ) = 2 / 3 := by norm_num
  simp only [cutTetC, cutTet, e]

/-- Not cut, it is the tetrahedron. -/
theorem cutTetC_zero (O X₁ X₂ X₃ : V) : cutTetC O X₁ X₂ X₃ 0 0 0 = tetra O X₁ X₂ X₃ := by
  ext x; constructor
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, -, -, -, rfl⟩
    exact ⟨l₁, l₂, l₃, h1, h2, h3, h4, rfl⟩
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, rfl⟩
    exact ⟨l₁, l₂, l₃, h1, h2, h3, h4, by linarith, by linarith, by linarith, rfl⟩

end Def

namespace DehnCut

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  (b : Basis (Fin 3) ℝ E) (O : E)

private lemma fin3 : ∀ j : Fin 3, j = 0 ∨ j = 1 ∨ j = 2 := by decide

/-- Coordinate `j` of `x` in the frame with origin `O` and basis `b`. -/
def lam (x : E) (j : Fin 3) : ℝ := b.repr (x - O) j

/-- The vector whose inner product is coordinate `j`. -/
noncomputable def nrm (j : Fin 3) : E :=
  (InnerProductSpace.toDual ℝ E).symm (LinearMap.toContinuousLinearMap (b.coord j))

omit O in
lemma inner_nrm (j : Fin 3) (x : E) : ⟪nrm b j, x⟫ = b.repr x j := by
  rw [nrm, InnerProductSpace.toDual_symm_apply]; rfl

lemma lam_eq (x : E) (j : Fin 3) : lam b O x j = ⟪nrm b j, x⟫ - ⟪nrm b j, O⟫ := by
  rw [inner_nrm, inner_nrm, lam, map_sub]; rfl

omit [FiniteDimensional ℝ E] in
lemma lam_add_smul (x : E) (ε : ℝ) (i j : Fin 3) :
    lam b O (x + ε • b i) j = lam b O x j + if i = j then ε else 0 := by
  simp only [lam, add_sub_right_comm, map_add, map_smul, b.repr_self, Finsupp.coe_add, Pi.add_apply,
    Finsupp.coe_smul, Pi.smul_apply, Finsupp.single_apply, smul_eq_mul]
  split_ifs <;> simp

omit [FiniteDimensional ℝ E] in
lemma lam_out (a r : ℝ) (i : Fin 3) (y : E) (j : Fin 3) :
    lam b O (O + a • b i + r • y) j = (if i = j then a else 0) + r * lam b 0 y j := by
  simp only [lam, sub_zero, add_assoc, add_sub_cancel_left, map_add, map_smul, b.repr_self, Finsupp.coe_add,
    Pi.add_apply, Finsupp.coe_smul, Pi.smul_apply, Finsupp.single_apply, smul_eq_mul]
  split_ifs <;> simp

omit [FiniteDimensional ℝ E] in
lemma lam_in (a r : ℝ) (i : Fin 3) (x : E) (j : Fin 3) :
    lam b 0 (r • (x - O - a • b i)) j = r * (lam b O x j - if i = j then a else 0) := by
  simp only [lam, sub_zero, map_sub, map_smul, b.repr_self, Finsupp.coe_sub, Pi.sub_apply,
    Finsupp.coe_smul, Pi.smul_apply, Finsupp.single_apply, smul_eq_mul]
  split_ifs <;> simp

omit [FiniteDimensional ℝ E] in
lemma lam_param (l₁ l₂ l₃ : ℝ) (j : Fin 3) :
    lam b O (O + l₁ • b 0 + l₂ • b 1 + l₃ • b 2) j = ![l₁, l₂, l₃] j := by
  simp only [lam, add_assoc, add_sub_cancel_left, map_add, map_smul, b.repr_self, Finsupp.coe_add,
    Pi.add_apply, Finsupp.coe_smul, Pi.smul_apply, Finsupp.single_apply, smul_eq_mul]
  rcases fin3 j with rfl | rfl | rfl <;> simp

omit [FiniteDimensional ℝ E] in
lemma eq_sum (x : E) : x = O + ∑ j, lam b O x j • b j := by
  have h : ∑ j, lam b O x j • b j = x - O := b.sum_repr (x - O)
  rw [h]; abel

/-- The tetrahedron in coordinates. -/
def TT : Set E := {x | (∀ j, 0 ≤ lam b O x j) ∧ ∑ j, lam b O x j ≤ 1}

/-- The piece in coordinates. -/
def PP (c : Fin 3 → ℝ) : Set E := {x | x ∈ TT b O ∧ ∀ j, lam b O x j ≤ 1 - c j}

/-- The corner cut at `Xᵢ`, in coordinates. -/
def KK (c : Fin 3 → ℝ) (i : Fin 3) : Set E := {x | x ∈ TT b O ∧ 1 - c i ≤ lam b O x i}

omit [FiniteDimensional ℝ E] in
lemma TT_le {x : E} (hx : x ∈ TT b O) (j : Fin 3) : lam b O x j ≤ 1 :=
  (Finset.single_le_sum (fun k _ => hx.1 k) (Finset.mem_univ j)).trans hx.2

omit [FiniteDimensional ℝ E] in
lemma TT_bdd : Bornology.IsBounded (TT b O) := by
  refine (Metric.isBounded_closedBall (x := O) (r := ∑ j, ‖b j‖)).subset fun x hx => ?_
  rw [Metric.mem_closedBall, dist_eq_norm]
  have e : x - O = ∑ j, lam b O x j • b j := (b.sum_repr (x - O)).symm
  rw [e]
  refine (norm_sum_le _ _).trans (Finset.sum_le_sum fun j _ => ?_)
  rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (hx.1 j)]
  exact mul_le_of_le_one_left (norm_nonneg _) (TT_le b O hx j)

lemma TT_poly : IsPoly (TT b O) := by
  refine ⟨TT_bdd b O, Option (Fin 3), inferInstance, fun o => o.elim (∑ j, nrm b j) fun j => -nrm b j,
    fun o => o.elim (1 + ∑ j, ⟪nrm b j, O⟫) fun j => -⟪nrm b j, O⟫, ?_⟩
  ext x
  simp only [TT, sol, mem_ofPred_eq, lam_eq]
  constructor
  · rintro ⟨h1, h2⟩ (_ | j)
    · simp only [Option.elim, sum_inner]
      rw [Finset.sum_sub_distrib] at h2; linarith
    · simp only [Option.elim, inner_neg_left]
      linarith [h1 j]
  · intro h
    refine ⟨fun j => ?_, ?_⟩
    · have := h (some j)
      simp only [Option.elim, inner_neg_left] at this
      linarith
    · have := h none
      simp only [Option.elim, sum_inner] at this
      rw [Finset.sum_sub_distrib]; linarith

lemma PP_poly (c : Fin 3 → ℝ) : IsPoly (PP b O c) := by
  have e : PP b O c = ((TT b O ∩ hsLe (nrm b 0) (1 - c 0 + ⟪nrm b 0, O⟫)) ∩
      hsLe (nrm b 1) (1 - c 1 + ⟪nrm b 1, O⟫)) ∩ hsLe (nrm b 2) (1 - c 2 + ⟪nrm b 2, O⟫) := by
    ext x; constructor
    · rintro ⟨hT, h⟩
      have h0 := h 0
      have h1 := h 1
      have h2 := h 2
      rw [lam_eq] at h0 h1 h2
      exact ⟨⟨⟨hT, mem_hsLe.2 (by linarith)⟩, mem_hsLe.2 (by linarith)⟩, mem_hsLe.2 (by linarith)⟩
    · rintro ⟨⟨⟨hT, h0⟩, h1⟩, h2⟩
      have h0 := mem_hsLe.1 h0
      have h1 := mem_hsLe.1 h1
      have h2 := mem_hsLe.1 h2
      refine ⟨hT, fun j => ?_⟩
      rw [lam_eq]
      rcases fin3 j with rfl | rfl | rfl <;> linarith
  rw [e]
  exact (((TT_poly b O).inter_hsLe _ _).inter_hsLe _ _).inter_hsLe _ _

lemma KK_poly (c : Fin 3 → ℝ) (i : Fin 3) : IsPoly (KK b O c i) := by
  have e : KK b O c i = TT b O ∩ hsGe (nrm b i) (1 - c i + ⟪nrm b i, O⟫) := by
    ext x; constructor
    · rintro ⟨hT, h⟩
      rw [lam_eq] at h
      exact ⟨hT, mem_hsGe.2 (by linarith)⟩
    · rintro ⟨hT, h⟩
      have h := mem_hsGe.1 h
      refine ⟨hT, ?_⟩
      rw [lam_eq]; linarith
  rw [e]
  exact (TT_poly b O).inter_hsGe _ _

omit [FiniteDimensional ℝ E] in
/-- Two sets on opposite sides of a coordinate plane have disjoint interiors. -/
lemma disj_of_sep {A B : Set E} (i : Fin 3) (r : ℝ) (hA : ∀ x ∈ A, lam b O x i ≤ r)
    (hB : ∀ x ∈ B, r ≤ lam b O x i) : Disjoint (interior A) (interior B) := by
  rw [Set.disjoint_left]
  intro x hxA hxB
  have hx : x ∈ interior (interior A ∩ interior B) := by
    rw [(isOpen_interior.inter isOpen_interior).interior_eq]; exact ⟨hxA, hxB⟩
  obtain ⟨ε, hε, hy⟩ := step_of_interior hx (b i)
  have h1 := hA _ (interior_subset hy.1)
  have h2 := hB _ (interior_subset hxB)
  simp only [lam_add_smul, ite_true] at h1
  linarith

omit [FiniteDimensional ℝ E] in
lemma TT_eq : TT b O = AffineIsometryEquiv.constVAdd ℝ E O '' TT b 0 := by
  ext x; constructor
  · intro hx
    refine ⟨x - O, ?_, by simp [AffineIsometryEquiv.coe_constVAdd]⟩
    simpa only [TT, lam, sub_zero, mem_ofPred_eq] using hx
  · rintro ⟨y, hy, rfl⟩
    simpa only [TT, lam, sub_zero, mem_ofPred_eq, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add,
      add_sub_cancel_left] using hy

omit [FiniteDimensional ℝ E] in
/-- A corner is the tetrahedron scaled by its fraction and translated. -/
lemma KK_eq (c : Fin 3 → ℝ) (i : Fin 3) (hci : 0 < c i) (hc1 : c i ≤ 1) :
    KK b O c i = AffineIsometryEquiv.constVAdd ℝ E (O + (1 - c i) • b i) '' (c i • TT b 0) := by
  ext x; constructor
  · rintro ⟨⟨h0, h1⟩, h2⟩
    refine ⟨c i • ((c i)⁻¹ • (x - O - (1 - c i) • b i)), Set.smul_mem_smul_set ⟨fun j => ?_, ?_⟩, ?_⟩
    · rw [lam_in]
      refine mul_nonneg (inv_nonneg.2 hci.le) ?_
      split_ifs with h
      · subst h; linarith
      · have := h0 j; linarith
    · simp only [lam_in]
      rw [← Finset.mul_sum, Finset.sum_sub_distrib, Finset.sum_ite_eq]
      simp only [Finset.mem_univ, ite_true]
      rw [inv_mul_le_iff₀ hci]
      linarith
    · simp only [AffineIsometryEquiv.coe_constVAdd, vadd_eq_add, smul_inv_smul₀ hci.ne']
      abel
  · rintro ⟨z, ⟨y, ⟨h0, h1⟩, rfl⟩, rfl⟩
    simp only [AffineIsometryEquiv.coe_constVAdd, vadd_eq_add]
    refine ⟨⟨fun j => ?_, ?_⟩, ?_⟩
    · rw [lam_out]
      have := mul_nonneg hci.le (h0 j)
      split_ifs <;> linarith
    · simp only [lam_out]
      rw [Finset.sum_add_distrib, Finset.sum_ite_eq, ← Finset.mul_sum]
      simp only [Finset.mem_univ, ite_true]
      nlinarith
    · simp only [lam_out, ite_true]
      have := mul_nonneg hci.le (h0 i)
      linarith

omit [FiniteDimensional ℝ E] in
lemma union_eq (c : Fin 3 → ℝ) : (⋃ o : Option (Fin 3), o.elim (PP b O c) (KK b O c)) = TT b O := by
  ext x
  simp only [mem_iUnion]
  constructor
  · rintro ⟨_ | i, hx⟩
    · exact hx.1
    · exact hx.1
  · intro hx
    by_cases h : ∀ j, lam b O x j ≤ 1 - c j
    · exact ⟨none, hx, h⟩
    · simp only [not_forall, not_le] at h
      obtain ⟨i, hi⟩ := h
      exact ⟨some i, hx, hi.le⟩

omit [FiniteDimensional ℝ E] in
lemma pieces_disj (c : Fin 3 → ℝ) (hc : ∀ i j, i ≠ j → c i + c j ≤ 1) :
    Pairwise fun o o' : Option (Fin 3) => Disjoint (interior (o.elim (PP b O c) (KK b O c)))
      (interior (o'.elim (PP b O c) (KK b O c))) := by
  have hPK : ∀ i, Disjoint (interior (PP b O c)) (interior (KK b O c i)) := fun i =>
    disj_of_sep b O i (1 - c i) (fun x hx => hx.2 i) (fun x hx => hx.2)
  have hKK : ∀ i j, i ≠ j → Disjoint (interior (KK b O c j)) (interior (KK b O c i)) := fun i j hij => by
    refine disj_of_sep b O i (1 - c i) (fun x hx => ?_) (fun x hx => hx.2)
    have h2 : lam b O x i + lam b O x j ≤ ∑ k, lam b O x k := by
      rw [← Finset.sum_pair hij]
      exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _) (fun k _ _ => hx.1.1 k)
    linarith [hx.1.2, hx.2, hc i j hij]
  rintro (_ | i) (_ | j) hne
  · exact absurd rfl hne
  · exact hPK j
  · exact (hPK i).symm
  · exact hKK j i (fun h => hne (by rw [h]))

variable [MeasurableSpace E] [BorelSpace E] [Fact (finrank ℝ E = 3)]

omit [Fact (finrank ℝ E = 3)] in
lemma dehn_TT : dehnSet (TT b O) = dehnSet (TT b 0) := by
  rw [TT_eq b O, dehnSet_image]

/-- The Dehn invariant of a corner is its fraction times that of the tetrahedron. -/
lemma dehn_KK (c : Fin 3 → ℝ) (i : Fin 3) (h0 : 0 ≤ c i) (h1 : c i ≤ 1) :
    dehnSet (KK b O c i) = c i • dehnSet (TT b 0) := by
  rcases h0.eq_or_lt with h | h
  · rw [← h, zero_smul]
    have : Nontrivial E := Module.nontrivial_of_finrank_pos (R := ℝ)
      (by rw [Fact.out (p := finrank ℝ E = 3)]; norm_num)
    refine flat_of_cut dehnSet (fun Q hQ n d hn => dehnSet_cut hQ n d hn) (KK_poly b O c i) ?_
    have hd : Disjoint (interior (KK b O c i)) (interior (KK b O c i)) :=
      disj_of_sep b O i 1 (fun x hx => TT_le b O hx.1 i) (fun x hx => by
        have := hx.2
        rw [← h] at this
        linarith)
    exact disjoint_self.mp hd
  · rw [KK_eq b O c i h h1, dehnSet_image, dehnSet_smul_set h]

/-- **Proposition 4 in coordinates.** -/
theorem dehn_PP (c : Fin 3 → ℝ) (hc0 : ∀ i, 0 ≤ c i) (hc : ∀ i j, i ≠ j → c i + c j ≤ 1) :
    dehnSet (PP b O c) = (1 - c 0 - c 1 - c 2) • dehnSet (TT b O) := by
  have hc1 : ∀ i, c i ≤ 1 := fun i => by
    obtain ⟨j, hj⟩ := exists_ne i
    linarith [hc i j hj.symm, hc0 j]
  have h := dehnSet_dissection (TT_poly b O) (p := fun o : Option (Fin 3) => o.elim (PP b O c) (KK b O c))
    (fun o => by
      cases o
      · exact PP_poly b O c
      · exact KK_poly b O c _) (union_eq b O c) (pieces_disj b O c hc)
  rw [Fintype.sum_option, Fin.sum_univ_three] at h
  simp only [Option.elim] at h
  rw [dehn_KK b O c 0 (hc0 0) (hc1 0), dehn_KK b O c 1 (hc0 1) (hc1 1), dehn_KK b O c 2 (hc0 2) (hc1 2),
    ← dehn_TT b O] at h
  have e : dehnSet (PP b O c) = dehnSet (TT b O) - (c 0 • dehnSet (TT b O) + c 1 • dehnSet (TT b O) +
      c 2 • dehnSet (TT b O)) := eq_sub_of_add_eq h.symm
  rw [e]
  module

end DehnCut

section Main

open DehnCut

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E] [Fact (finrank ℝ E = 3)]

/-- **Proposition 4 of #126 (the cuts must sum to one): the Dehn invariant of the cut piece.** For a tetrahedron
`T = O X₁ X₂ X₃` (three independent edges from `O`) with its outer corners cut at fractions `c₁, c₂, c₃ ≥ 0`,
`cᵢ + cⱼ ≤ 1`, the Dehn invariant of the piece is `(1 − c₁ − c₂ − c₃) D(T)`. -/
theorem dehn_cut (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) {c₁ c₂ c₃ : ℝ}
    (h₁ : 0 ≤ c₁) (h₂ : 0 ≤ c₂) (h₃ : 0 ≤ c₃) (h₁₂ : c₁ + c₂ ≤ 1) (h₁₃ : c₁ + c₃ ≤ 1) (h₂₃ : c₂ + c₃ ≤ 1) :
    dehnSet (cutTetC O X₁ X₂ X₃ c₁ c₂ c₃) = (1 - c₁ - c₂ - c₃) • dehnSet (tetra O X₁ X₂ X₃) := by
  let b : Basis (Fin 3) ℝ E := basisOfLinearIndependentOfCardEqFinrank h
    (by rw [Fintype.card_fin, Fact.out (p := finrank ℝ E = 3)])
  have hb : ⇑b = ![X₁ - O, X₂ - O, X₃ - O] := coe_basisOfLinearIndependentOfCardEqFinrank h _
  have hb0 : b 0 = X₁ - O := by rw [hb]; rfl
  have hb1 : b 1 = X₂ - O := by rw [hb]; rfl
  have hb2 : b 2 = X₃ - O := by rw [hb]; rfl
  have e1 : ∀ c : Fin 3 → ℝ, cutTetC O X₁ X₂ X₃ (c 0) (c 1) (c 2) = PP b O c := by
    intro c
    ext x; constructor
    · rintro ⟨l₁, l₂, l₃, a1, a2, a3, a4, a5, a6, a7, rfl⟩
      rw [← hb0, ← hb1, ← hb2]
      refine ⟨⟨fun j => ?_, ?_⟩, fun j => ?_⟩
      · rw [lam_param]
        rcases fin3 j with rfl | rfl | rfl <;> simpa
      · simp only [lam_param, Fin.sum_univ_three]
        simpa using a4
      · rw [lam_param]
        rcases fin3 j with rfl | rfl | rfl <;> simpa
    · rintro ⟨⟨g0, g1⟩, g2⟩
      rw [Fin.sum_univ_three] at g1
      refine ⟨lam b O x 0, lam b O x 1, lam b O x 2, g0 0, g0 1, g0 2, g1, g2 0, g2 1, g2 2, ?_⟩
      have := eq_sum b O x
      rw [Fin.sum_univ_three, hb0, hb1, hb2] at this
      exact this.trans (by abel)
  have e2 : tetra O X₁ X₂ X₃ = TT b O := by
    rw [← cutTetC_zero]
    rw [show cutTetC O X₁ X₂ X₃ 0 0 0 = PP b O fun _ => 0 from e1 fun _ => 0]
    ext x
    exact ⟨fun hx => hx.1, fun hx => ⟨hx, fun j => by simpa using TT_le b O hx j⟩⟩
  have e3 : cutTetC O X₁ X₂ X₃ c₁ c₂ c₃ = PP b O ![c₁, c₂, c₃] := e1 ![c₁, c₂, c₃]
  have key : dehnSet (PP b O ![c₁, c₂, c₃]) = (1 - c₁ - c₂ - c₃) • dehnSet (TT b O) := dehn_PP b O ![c₁, c₂, c₃]
    (fun i => by rcases fin3 i with rfl | rfl | rfl <;> simpa)
    (fun i j hij => by
      rcases fin3 i with rfl | rfl | rfl <;> rcases fin3 j with rfl | rfl | rfl <;>
        first | exact absurd rfl hij | (simp; linarith))
  rw [e3, e2]
  exact key

/-- **Proposition 4 of #126, the condition on the cuts.** When the Dehn invariant of the tetrahedron is not zero, the Dehn
invariant of the cut piece is zero exactly when `c₁ + c₂ + c₃ = 1` (with equal cuts: exactly at a third). By Debrunner's
theorem (cited, not proved here) a polyhedron that fills space has Dehn invariant zero, so the piece can fill space only
if `c₁ + c₂ + c₃ = 1`. -/
theorem dehn_cut_zero_iff (O X₁ X₂ X₃ : E) (h : LinearIndependent ℝ ![X₁ - O, X₂ - O, X₃ - O]) {c₁ c₂ c₃ : ℝ}
    (h₁ : 0 ≤ c₁) (h₂ : 0 ≤ c₂) (h₃ : 0 ≤ c₃) (h₁₂ : c₁ + c₂ ≤ 1) (h₁₃ : c₁ + c₃ ≤ 1) (h₂₃ : c₂ + c₃ ≤ 1)
    (hT : dehnSet (tetra O X₁ X₂ X₃) ≠ 0) :
    dehnSet (cutTetC O X₁ X₂ X₃ c₁ c₂ c₃) = 0 ↔ c₁ + c₂ + c₃ = 1 := by
  rw [dehn_cut O X₁ X₂ X₃ h h₁ h₂ h₃ h₁₂ h₁₃ h₂₃, smul_eq_zero]
  constructor
  · rintro (h | h)
    · linarith
    · exact absurd h hT
  · intro h
    left; linarith

end Main

/-! ## The regular tetrahedron -/

section Regular

/-- The regular tetrahedron of the Dehn library, `tetraSet`, is the tetrahedron on its four corners. -/
theorem regular_tetra : tetra (!₂[-1, -1, -1] : R3) !₂[1, 1, -1] !₂[1, -1, 1] !₂[-1, 1, 1] = tetraSet := by
  ext x; constructor
  · rintro ⟨a, b, d, ha, hb, hd, hs, rfl⟩ m
    fin_cases m <;> simp [tetN, inner3] <;> linarith
  · intro hx
    have h0 : ⟪(!₂[1, 1, 1] : R3), x⟫ ≤ 1 := hx 0
    have h1 : ⟪(!₂[-1, -1, 1] : R3), x⟫ ≤ 1 := hx 1
    have h2 : ⟪(!₂[-1, 1, -1] : R3), x⟫ ≤ 1 := hx 2
    have h3 : ⟪(!₂[1, -1, -1] : R3), x⟫ ≤ 1 := hx 3
    rw [inner3] at h0 h1 h2 h3
    refine ⟨(1 + x 0 + x 1 - x 2) / 4, (1 + x 0 - x 1 + x 2) / 4, (1 - x 0 + x 1 + x 2) / 4, by linarith, by linarith,
      by linarith, by linarith, ?_⟩
    ext i
    fin_cases i <;> simp <;> ring

/-- Its three edges from the first corner are independent. -/
theorem regular_indep : LinearIndependent ℝ ![(!₂[1, 1, -1] : R3) - !₂[-1, -1, -1], !₂[1, -1, 1] - !₂[-1, -1, -1],
    !₂[-1, 1, 1] - !₂[-1, -1, -1]] := by
  rw [Fintype.linearIndependent_iff]
  intro g hg
  have h0 := congrArg (fun v : R3 => v 0) hg
  have h1 := congrArg (fun v : R3 => v 1) hg
  have h2 := congrArg (fun v : R3 => v 2) hg
  simp [Fin.sum_univ_three] at h0 h1 h2
  intro i
  fin_cases i <;> simp <;> linarith

/-- **Proposition 4 for the regular tetrahedron** (corners `(-1,-1,-1)`, `(1,1,-1)`, `(1,-1,1)`, `(-1,1,1)`; its Dehn
invariant is not zero, `dehnSet_tetra_ne_zero` of the Dehn library): the Dehn invariant of the cut piece is zero exactly
when `c₁ + c₂ + c₃ = 1`. -/
theorem regular_cut_zero_iff {c₁ c₂ c₃ : ℝ} (h₁ : 0 ≤ c₁) (h₂ : 0 ≤ c₂) (h₃ : 0 ≤ c₃) (h₁₂ : c₁ + c₂ ≤ 1)
    (h₁₃ : c₁ + c₃ ≤ 1) (h₂₃ : c₂ + c₃ ≤ 1) :
    dehnSet (cutTetC (!₂[-1, -1, -1] : R3) !₂[1, 1, -1] !₂[1, -1, 1] !₂[-1, 1, 1] c₁ c₂ c₃) = 0 ↔ c₁ + c₂ + c₃ = 1 :=
  dehn_cut_zero_iff _ _ _ _ regular_indep h₁ h₂ h₃ h₁₂ h₁₃ h₂₃ (by rw [regular_tetra]; exact dehnSet_tetra_ne_zero)

end Regular

end DictoHeptahedraProof
