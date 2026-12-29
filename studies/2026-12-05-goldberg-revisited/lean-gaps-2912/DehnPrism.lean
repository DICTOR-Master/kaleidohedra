module

public import GoldbergRevisited.DehnPeriodic
public import GoldbergRevisited.TruncPrism

@[expose] public section

/-!
# Dehn invariants of truncated triangular prisms

`tp O d u v` (module `TruncPrism`) is the prism over the triangle `O 0, O 1, O 2` with lateral direction `d`, cut by
the planes through the points at heights `u` and at heights `v`. In a non-degenerate frame and for `u ≤ v`:

* `tp_isPoly`: it is a convex polytope in the sense of the DehnCanon library (five half-spaces: the three lateral
  planes and the two cutting planes), from the two descriptions `fr_mem_tp`, `tp_sub`;
* `dehnSet_tp_prism`: **a prism with parallel ends has Dehn invariant zero** (`tp O d u (u + T)`, `T > 0`): it is
  the image of the standard prism of the certificate `prismCert` under an affine map whose linear part commutes
  with the point reflection, so `Cert.dehnSet_conj` applies;
* `dehnSet_tp_slice`: for `u ≤ v ≤ w`, `dehnSet (tp u w) = dehnSet (tp u v) + dehnSet (tp v w)`;
* `dehnSet_tp_split`, `dehnSet_tp_stack3`: the Dehn forms of `tp_split_fillsSpace` and `tp_stack3_fillsSpace`:
  a truncated prism of Dehn invariant zero cut into two or three congruent truncated prisms.
-/

namespace GoldbergRevisited

open Set
open scoped RealInnerProductSpace
open DehnCanon.Library (dehnSet IsPoly sol dehnSet_dissection dehnSet_image)

theorem rdet_cyc (x y z : Space) : rdet y z x = rdet x y z := by simp only [rdet]; ring
theorem rdet_cyc' (x y z : Space) : rdet z x y = rdet x y z := by simp only [rdet]; ring
theorem rdet_self12 (x z : Space) : rdet x x z = 0 := by simp only [rdet]; ring
theorem rdet_self13 (x y : Space) : rdet x y x = 0 := by simp only [rdet]; ring
theorem rdet_self23 (x y : Space) : rdet x y y = 0 := by simp only [rdet]; ring

/-- the frame `O 1 - O 0, O 2 - O 0, d` of a truncated prism, with its dual vectors -/
noncomputable def tpFrame (O : Fin 3 → Space) (d : Space) (hO : rdet (O 1 - O 0) (O 2 - O 0) d ≠ 0) : Frame where
  v := ![O 1 - O 0, O 2 - O 0, d]
  d := ![(rdet (O 1 - O 0) (O 2 - O 0) d)⁻¹ • crossR (O 2 - O 0) d,
    (rdet (O 1 - O 0) (O 2 - O 0) d)⁻¹ • crossR d (O 1 - O 0),
    (rdet (O 1 - O 0) (O 2 - O 0) d)⁻¹ • crossR (O 1 - O 0) (O 2 - O 0)]
  dual r s := by
    have hO1 : rdet d (O 1 - O 0) (O 2 - O 0) ≠ 0 := by rwa [rdet_cyc']
    fin_cases r <;> fin_cases s <;>
      simp [inner_smul_left, inner_crossR, rdet_cyc, rdet_cyc', rdet_self12, rdet_self23, hO1]

theorem forall_fin5 {p : Fin 5 → Prop} : (∀ i, p i) ↔ p 0 ∧ p 1 ∧ p 2 ∧ p 3 ∧ p 4 := by
  constructor
  · intro h; exact ⟨h 0, h 1, h 2, h 3, h 4⟩
  · rintro ⟨h0, h1, h2, h3, h4⟩ i
    fin_cases i
    · exact h0
    · exact h1
    · exact h2
    · exact h3
    · exact h4

section

variable (O : Fin 3 → Space) (d : Space) (hO : rdet (O 1 - O 0) (O 2 - O 0) d ≠ 0)

include hO

theorem tpFrame_fr (a b t : ℝ) (r : Fin 3) :
    ⟪(tpFrame O d hO).d r, fr O d a b t - O 0⟫ = ![a, b, t] r := by
  have e : fr O d a b t - O 0 = a • (tpFrame O d hO).v 0 + b • (tpFrame O d hO).v 1 + t • (tpFrame O d hO).v 2 := by
    simp only [fr, tpFrame, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
    module
  rw [e]
  simp only [inner_add_right, inner_smul_right, (tpFrame O d hO).dual]
  fin_cases r <;> simp

theorem tpFrame_expand (z : Space) :
    z = fr O d ⟪(tpFrame O d hO).d 0, z - O 0⟫ ⟪(tpFrame O d hO).d 1, z - O 0⟫ ⟪(tpFrame O d hO).d 2, z - O 0⟫ := by
  have e := (tpFrame O d hO).expand (z - O 0)
  rw [Fin.sum_univ_three] at e
  have e' : z = O 0 + (⟪(tpFrame O d hO).d 0, z - O 0⟫ • (tpFrame O d hO).v 0 +
      ⟪(tpFrame O d hO).d 1, z - O 0⟫ • (tpFrame O d hO).v 1 +
      ⟪(tpFrame O d hO).d 2, z - O 0⟫ • (tpFrame O d hO).v 2) := by
    rw [← e]; abel
  conv_lhs => rw [e']
  simp only [fr, tpFrame, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
  module

/-- **the truncated prism by its coordinates** (`u ≤ v`) -/
theorem mem_tp_iff {u v : Fin 3 → ℝ} (huv : ∀ i, u i ≤ v i) (z : Space) :
    z ∈ tp O d u v ↔ InTP u v ⟪(tpFrame O d hO).d 0, z - O 0⟫ ⟪(tpFrame O d hO).d 1, z - O 0⟫
      ⟪(tpFrame O d hO).d 2, z - O 0⟫ := by
  constructor
  · intro hz
    obtain ⟨a, b, t, h, rfl⟩ := tp_sub huv hz
    rw [tpFrame_fr, tpFrame_fr, tpFrame_fr]
    simpa using h
  · intro h
    rw [tpFrame_expand O d hO z]
    exact fr_mem_tp h

/-- the five face normals of a truncated prism -/
noncomputable def tpN (u v : Fin 3 → ℝ) : Fin 5 → Space :=
  ![-(tpFrame O d hO).d 0, -(tpFrame O d hO).d 1, (tpFrame O d hO).d 0 + (tpFrame O d hO).d 1,
    (u 1 - u 0) • (tpFrame O d hO).d 0 + (u 2 - u 0) • (tpFrame O d hO).d 1 - (tpFrame O d hO).d 2,
    (tpFrame O d hO).d 2 - (v 1 - v 0) • (tpFrame O d hO).d 0 - (v 2 - v 0) • (tpFrame O d hO).d 1]

/-- the five face constants of a truncated prism -/
noncomputable def tpB (u v : Fin 3 → ℝ) : Fin 5 → ℝ :=
  fun i => (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) i + ⟪tpN O d hO u v i, O 0⟫

theorem tp_eq_sol {u v : Fin 3 → ℝ} (huv : ∀ i, u i ≤ v i) :
    tp O d u v = sol (tpN O d hO u v) (tpB O d hO u v) := by
  ext z
  rw [mem_tp_iff O d hO huv]
  have key : ∀ i, ⟪tpN O d hO u v i, z⟫ ≤ tpB O d hO u v i ↔
      ⟪tpN O d hO u v i, z - O 0⟫ ≤ (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) i := by
    intro i
    rw [inner_sub_right, tpB]
    constructor <;> intro h <;> linarith
  have v0 : ⟪tpN O d hO u v 0, z - O 0⟫ = -⟪(tpFrame O d hO).d 0, z - O 0⟫ := by simp [tpN, inner_neg_left]
  have v1 : ⟪tpN O d hO u v 1, z - O 0⟫ = -⟪(tpFrame O d hO).d 1, z - O 0⟫ := by simp [tpN, inner_neg_left]
  have v2 : ⟪tpN O d hO u v 2, z - O 0⟫ =
      ⟪(tpFrame O d hO).d 0, z - O 0⟫ + ⟪(tpFrame O d hO).d 1, z - O 0⟫ := by simp [tpN, inner_add_left]
  have v3 : ⟪tpN O d hO u v 3, z - O 0⟫ = (u 1 - u 0) * ⟪(tpFrame O d hO).d 0, z - O 0⟫ +
      (u 2 - u 0) * ⟪(tpFrame O d hO).d 1, z - O 0⟫ - ⟪(tpFrame O d hO).d 2, z - O 0⟫ := by
    simp [tpN, inner_add_left, inner_sub_left, inner_smul_left]
  have v4 : ⟪tpN O d hO u v 4, z - O 0⟫ = ⟪(tpFrame O d hO).d 2, z - O 0⟫ -
      (v 1 - v 0) * ⟪(tpFrame O d hO).d 0, z - O 0⟫ - (v 2 - v 0) * ⟪(tpFrame O d hO).d 1, z - O 0⟫ := by
    simp [tpN, inner_sub_left, inner_smul_left]
  have c0 : (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) 0 = 0 := rfl
  have c1 : (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) 1 = 0 := rfl
  have c2 : (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) 2 = 1 := rfl
  have c3 : (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) 3 = -u 0 := rfl
  have c4 : (![0, 0, 1, -u 0, v 0] : Fin 5 → ℝ) 4 = v 0 := rfl
  simp only [sol, mem_ofPred_eq, key, forall_fin5, v0, v1, v2, v3, v4, c0, c1, c2, c3, c4, InTP, lo]
  constructor
  · rintro ⟨h1, h2, h3, h4, h5⟩
    refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> linarith
  · rintro ⟨h1, h2, h3, h4, h5⟩
    refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> linarith

/-- **a truncated prism is a convex polytope** (non-degenerate frame, `u ≤ v`) -/
theorem tp_isPoly {u v : Fin 3 → ℝ} (huv : ∀ i, u i ≤ v i) : IsPoly (tp O d u v) :=
  ⟨(isCompact_tp O d u v).isBounded, Fin 5, inferInstance, tpN O d hO u v, tpB O d hO u v, tp_eq_sol O d hO huv⟩

/-- the prism with parallel ends as the image of the standard prism -/
theorem tp_prism_eq (u : Fin 3 → ℝ) {T : ℝ} (hT : T ≠ 0) :
    ∃ L : Space ≃L[ℝ] Space, (∀ k z, (prismCert.mot k).linR (L z) = L ((prismCert.mot k).linR z)) ∧
      tp O d u (fun i => u i + T) =
        AffineIsometryEquiv.constVAdd ℝ Space (O 0 + u 0 • d) '' (L '' prismCert.piece) := by
  have hdet : LinearMap.det (prismL O d u T) ≠ 0 := by rw [det_prismL]; exact mul_ne_zero hT hO
  set L : Space ≃L[ℝ] Space := (LinearMap.equivOfDetNeZero _ hdet).toContinuousLinearEquiv
  have hL : ∀ z, L z = prismL O d u T z := fun z => rfl
  have hcomm : ∀ k z, (prismCert.mot k).linR (L z) = L ((prismCert.mot k).linR z) := by
    intro k z
    rw [Mot.linR_scal _ (prismCert_scal k), Mot.linR_scal _ (prismCert_scal k), map_smul]
  refine ⟨L, hcomm, ?_⟩
  rw [Cert.piece, hullL, ← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap,
    LinearMap.image_convexHull, image_hull, tp]
  congr 1
  ext z
  simp only [mem_union, mem_range, mem_image, cornerSet, mem_ofPred_eq, LinearEquiv.coe_toLinearMap,
    ContinuousLinearEquiv.coe_toLinearEquiv, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add, hL]
  have hc : ∀ x : Q3, prismL O d u T (toSp x) = (x 0 : ℝ) • (O 1 - O 0 + (u 1 - u 0) • d) +
      (x 1 : ℝ) • (O 2 - O 0 + (u 2 - u 0) • d) + (x 2 : ℝ) • (T • d) := fun x => rfl
  constructor
  · rintro (⟨i, rfl⟩ | ⟨i, rfl⟩)
    · fin_cases i
      · exact ⟨_, ⟨toSp ![0, 0, 0], ⟨_, by simp [prismCert, prismCorners], rfl⟩, rfl⟩, by rw [hc]; simp⟩
      · exact ⟨_, ⟨toSp ![1, 0, 0], ⟨_, by simp [prismCert, prismCorners], rfl⟩, rfl⟩, by rw [hc]; simp; module⟩
      · exact ⟨_, ⟨toSp ![0, 1, 0], ⟨_, by simp [prismCert, prismCorners], rfl⟩, rfl⟩, by rw [hc]; simp; module⟩
    · fin_cases i
      · exact ⟨_, ⟨toSp ![0, 0, 1], ⟨_, by simp [prismCert, prismCorners], rfl⟩, rfl⟩, by rw [hc]; simp; module⟩
      · exact ⟨_, ⟨toSp ![1, 0, 1], ⟨_, by simp [prismCert, prismCorners], rfl⟩, rfl⟩, by rw [hc]; simp; module⟩
      · exact ⟨_, ⟨toSp ![0, 1, 1], ⟨_, by simp [prismCert, prismCorners], rfl⟩, rfl⟩, by rw [hc]; simp; module⟩
  · rintro ⟨_, ⟨_, ⟨x, hx, rfl⟩, rfl⟩, rfl⟩
    simp only [prismCert, prismCorners, List.mem_cons, List.not_mem_nil, or_false] at hx
    rw [hc]
    rcases hx with rfl | rfl | rfl | rfl | rfl | rfl
    · exact Or.inl ⟨0, by simp⟩
    · exact Or.inl ⟨1, by simp; module⟩
    · exact Or.inl ⟨2, by simp; module⟩
    · exact Or.inr ⟨0, by simp; module⟩
    · exact Or.inr ⟨1, by simp; module⟩
    · exact Or.inr ⟨2, by simp; module⟩

/-- **a prism with parallel ends has Dehn invariant zero** (every triangle, every lateral direction, every pair
of parallel cutting planes) -/
theorem dehnSet_tp_prism (u : Fin 3 → ℝ) {T : ℝ} (hT : 0 < T) : dehnSet (tp O d u (fun i => u i + T)) = 0 := by
  obtain ⟨L, hcomm, e⟩ := tp_prism_eq O d hO u hT.ne'
  have hp : IsPoly (tp O d u (fun i => u i + T)) := tp_isPoly O d hO (fun i => by linarith)
  set τ := AffineIsometryEquiv.constVAdd ℝ Space (O 0 + u 0 • d) with hτ
  have e2 : L '' prismCert.piece = τ.symm '' tp O d u (fun i => u i + T) := by
    rw [e, ← image_comp]
    simp
  rw [e, dehnSet_image]
  exact Cert.dehnSet_conj prismCert_check L hcomm (e2 ▸ DehnCanon.Library.IsPoly.image hp τ.symm)

/-- **slicing**: the Dehn invariant is additive when a truncated prism is cut at intermediate heights -/
theorem dehnSet_tp_slice {u v w : Fin 3 → ℝ} (huv : ∀ i, u i ≤ v i) (hvw : ∀ i, v i ≤ w i) :
    dehnSet (tp O d u w) = dehnSet (tp O d u v) + dehnSet (tp O d v w) := by
  have h := dehnSet_dissection (tp_isPoly O d hO fun i => (huv i).trans (hvw i))
    (p := fun k : Fin 2 => if k = 0 then tp O d u v else tp O d v w)
    (fun k => by
      fin_cases k
      · simpa using tp_isPoly O d hO huv
      · simpa using tp_isPoly O d hO hvw)
    (by
      rw [tp_slice O d huv hvw]
      ext z
      simp only [mem_iUnion, mem_union, Fin.exists_fin_two]
      simp)
    (by
      intro i j hij
      fin_cases i <;> fin_cases j
      · exact absurd rfl hij
      · simpa using tp_disjoint O d hO huv (fun i => le_rfl) hvw
      · simpa using (tp_disjoint O d hO huv (fun i => le_rfl) hvw).symm
      · exact absurd rfl hij)
  rw [h, Fin.sum_univ_two]
  simp

/-- **a truncated prism of Dehn invariant zero cut into two congruent truncated prisms** (the Dehn form of
`tp_split_fillsSpace`) -/
theorem dehnSet_tp_split {u v w : Fin 3 → ℝ} (huv : ∀ i, u i ≤ v i) (hvw : ∀ i, v i ≤ w i)
    (hQ : dehnSet (tp O d u w) = 0) (σ : Space ≃ᵃⁱ[ℝ] Space) (hσ : σ '' tp O d u v = tp O d v w) :
    dehnSet (tp O d u v) = 0 := by
  have h := dehnSet_tp_slice O d hO huv hvw
  rw [hQ, ← hσ, dehnSet_image, ← two_nsmul] at h
  exact dehn_nsmul_eq_zero (by norm_num) h.symm

/-- **a column of three congruent truncated prisms of total Dehn invariant zero** (the Dehn form of
`tp_stack3_fillsSpace`) -/
theorem dehnSet_tp_stack3 {ℓ₀ ℓ₁ ℓ₂ ℓ₃ : Fin 3 → ℝ} (h₀ : ∀ i, ℓ₀ i ≤ ℓ₁ i) (h₁ : ∀ i, ℓ₁ i ≤ ℓ₂ i)
    (h₂ : ∀ i, ℓ₂ i ≤ ℓ₃ i) (hQ : dehnSet (tp O d ℓ₀ ℓ₃) = 0) (S : Space ≃ᵃⁱ[ℝ] Space)
    (hS₁ : S '' tp O d ℓ₀ ℓ₁ = tp O d ℓ₁ ℓ₂) (hS₂ : S '' tp O d ℓ₁ ℓ₂ = tp O d ℓ₂ ℓ₃) :
    dehnSet (tp O d ℓ₀ ℓ₁) = 0 := by
  have ha := dehnSet_tp_slice O d hO h₀ (fun i => (h₁ i).trans (h₂ i))
  have hb := dehnSet_tp_slice O d hO h₁ h₂
  rw [hQ, hb, ← hS₂, dehnSet_image, ← hS₁, dehnSet_image] at ha
  have h3 : (3 : ℕ) • dehnSet (tp O d ℓ₀ ℓ₁) = 0 := by
    rw [ha]; simp only [succ_nsmul, zero_nsmul, zero_add]; abel
  exact dehn_nsmul_eq_zero (by norm_num) h3

end

/-- **two congruent parts of a polytope of Dehn invariant zero** (the Dehn form of `fillsSpace_of_split2`) -/
theorem dehnSet_split2 {Q P : Set Space} (hQ : dehnSet Q = 0) (hQp : IsPoly Q) (hPp : IsPoly P)
    (σ : Space ≃ᵃⁱ[ℝ] Space) (h₁ : P ⊆ Q) (h₂ : σ '' P ⊆ Q) (hcov : Q ⊆ P ∪ σ '' P)
    (hdis : Disjoint (interior P) (interior (σ '' P))) : dehnSet P = 0 := by
  refine dehnSet_eq_zero_of_parts (n := 2) (by norm_num) hPp hQp ![AffineIsometryEquiv.refl ℝ Space, σ] ?_ ?_ hQ
  · apply Subset.antisymm
    · intro z hz
      obtain ⟨i, hi⟩ := mem_iUnion.1 hz
      fin_cases i
      · exact h₁ (by simpa using hi)
      · exact h₂ (by simpa using hi)
    · intro z hz
      rcases hcov hz with h | h
      · exact mem_iUnion.2 ⟨0, by simpa using h⟩
      · exact mem_iUnion.2 ⟨1, by simpa using h⟩
  · intro i j hij
    fin_cases i <;> fin_cases j
    · exact absurd rfl hij
    · simpa using hdis
    · simpa using hdis.symm
    · exact absurd rfl hij

end GoldbergRevisited
