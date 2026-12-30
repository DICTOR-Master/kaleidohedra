import CornerVariants.Kinds

/-!
# Section 5: the cones up to similarity, apex kept apart

The cones of the search of Section 5, for one solid given by its tables (`Pt`, `Z`, `fv`, `cf` of `SetData`): the apex
`apx Pt ia a` is the centre (`a = 0`, the origin) or a point of the table (`a = 1, 2, 3`: corner, edge midpoint, face centre,
the indices `ia`); the faces are those whose plane does not contain the apex (`farB`); a triangle face is kept (`tcone`); a
square or pentagon face is split by #126's split (centre to the edges, `Sum.inl j`) or by the fan from one corner
(`Sum.inr (j, i)`: corner `j` and the edge from corner `j + i + 1` to corner `j + i + 2`, for `i + 2 < K`) (`fcone`).

Two cones are similar apex to apex (`SSim`) when a matrix `M` with `Mᵀ M = c 1` (`c > 0`: a rotation or reflection times
a scale) and an order `s` of the base give `M (Xᵢ - A) = X'_{s i} - A'`: the map `x ↦ A' + M (x - A)` multiplies all
distances by `√c`, takes `A` to `A'` and the base onto the base. With `det M > 0` (`PSim`) mirror images are kept apart. Both
are equivalence relations.

`psim_of_pairs`, `ssim_of_pairs`: the six squared edges (apex edges `av`, opposite base edges `bv`) proportional, in an order
of the base, give the similarity (the matrix is built from the Gram matrices). `jinv` (kept by `SSim`) and `kinv` (kept by
`PSim`) are real invariants built from the six squared edges divided by their sum; `sclasses_of_inv`: representatives with
strictly increasing invariant, and every cone similar to one, give the exact number of classes (`SClasses`).

With Claude (Anthropic).
-/

register_simp_attr scr_simp

namespace CornerVariants

open Matrix Finset

lemma sqrt5_gt' : (2.2360679774 : ℝ) < √5 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)

lemma sqrt5_lt' : (√5 : ℝ) < 2.2360679775 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)

/-- `s5sign` with ten decimals of `√5`. -/
macro "s5sign'" : tactic =>
  `(tactic| (have h1 := sqrt5_gt'; have h3 := sqrt5_lt'; have h2 := sqrt5_sq; have h4 := sqrt5_cube; linarith))

/-- A cone: its apex and the three corners of its base. -/
abbrev Cn := R3 × (Fin 3 → R3)

/-- Similarity apex to apex, mirror images together. -/
def SSim (C C' : Cn) : Prop :=
  ∃ M : Matrix (Fin 3) (Fin 3) ℝ, ∃ c : ℝ, 0 < c ∧ Mᵀ * M = c • (1 : Matrix (Fin 3) (Fin 3) ℝ) ∧
    ∃ s : Fin 6, ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1

/-- Similarity apex to apex by a rotation times a scale, mirror images apart. -/
def PSim (C C' : Cn) : Prop :=
  ∃ M : Matrix (Fin 3) (Fin 3) ℝ, ∃ c : ℝ, 0 < c ∧ Mᵀ * M = c • (1 : Matrix (Fin 3) (Fin 3) ℝ) ∧ 0 < M.det ∧
    ∃ s : Fin 6, ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1

variable {C C' C'' : Cn}

lemma PSim.ssim (h : PSim C C') : SSim C C' := by
  obtain ⟨M, c, hc, hM, -, s, hs⟩ := h; exact ⟨M, c, hc, hM, s, hs⟩

/-! ### Equivalence relations -/

lemma perm3_zero (i : Fin 3) : perm3 0 i = i := by fin_cases i <;> rfl

lemma SSim.refl (C : Cn) : SSim C C := ⟨1, 1, one_pos, by simp, 0, fun i => by simp [perm3_zero]⟩

lemma PSim.refl (C : Cn) : PSim C C := ⟨1, 1, one_pos, by simp, by simp, 0, fun i => by simp [perm3_zero]⟩

private lemma conf_comm {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hc : 0 < c) (hM : Mᵀ * M = c • 1) :
    M * Mᵀ = c • 1 := by
  have h1 : (c⁻¹ • Mᵀ) * M = 1 := by rw [Matrix.smul_mul, hM, smul_smul, inv_mul_cancel₀ hc.ne', one_smul]
  have h2 : c⁻¹ • (M * Mᵀ) = 1 := by rw [← Matrix.mul_smul]; exact mul_eq_one_comm.mp h1
  calc M * Mᵀ = c • (c⁻¹ • (M * Mᵀ)) := by rw [smul_smul, mul_inv_cancel₀ hc.ne', one_smul]
    _ = c • 1 := by rw [h2]

private lemma symm_mat {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hc : 0 < c) (hM : Mᵀ * M = c • 1) :
    (c⁻¹ • Mᵀ)ᵀ * (c⁻¹ • Mᵀ) = c⁻¹ • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  rw [transpose_smul, transpose_transpose, Matrix.smul_mul, Matrix.mul_smul, conf_comm hc hM, smul_smul, smul_smul]
  congr 1; field_simp

private lemma symm_vec {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hc : 0 < c) (hM : Mᵀ * M = c • 1) {s : Fin 6}
    (hs : ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1) (i : Fin 3) :
    (c⁻¹ • Mᵀ) *ᵥ (C'.2 i - C'.1) = C.2 (perm3 (pinv s) i) - C.1 := by
  have h := hs (perm3 (pinv s) i)
  rw [perm3_pinv] at h
  rw [← h, Matrix.smul_mulVec, mulVec_mulVec, hM, Matrix.smul_mulVec, one_mulVec, smul_smul,
    inv_mul_cancel₀ hc.ne', one_smul]

lemma SSim.symm (h : SSim C C') : SSim C' C := by
  obtain ⟨M, c, hc, hM, s, hs⟩ := h
  exact ⟨c⁻¹ • Mᵀ, c⁻¹, inv_pos.mpr hc, symm_mat hc hM, pinv s, symm_vec hc hM hs⟩

lemma PSim.symm (h : PSim C C') : PSim C' C := by
  obtain ⟨M, c, hc, hM, hd, s, hs⟩ := h
  refine ⟨c⁻¹ • Mᵀ, c⁻¹, inv_pos.mpr hc, symm_mat hc hM, ?_, pinv s, symm_vec hc hM hs⟩
  rw [det_smul, det_transpose]; positivity

private lemma trans_mat {M M' : Matrix (Fin 3) (Fin 3) ℝ} {c c' : ℝ} (hM : Mᵀ * M = c • 1) (hM' : M'ᵀ * M' = c' • 1) :
    (M' * M)ᵀ * (M' * M) = (c' * c) • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  rw [transpose_mul, Matrix.mul_assoc, ← Matrix.mul_assoc M'ᵀ, hM', Matrix.smul_mul, Matrix.one_mul, Matrix.mul_smul,
    hM, smul_smul]

lemma SSim.trans (h : SSim C C') (h' : SSim C' C'') : SSim C C'' := by
  obtain ⟨M, c, hc, hM, s, hs⟩ := h
  obtain ⟨M', c', hc', hM', t, ht⟩ := h'
  obtain ⟨u, hu⟩ := perm3_comp_ex s t
  exact ⟨M' * M, c' * c, mul_pos hc' hc, trans_mat hM hM', u, fun i => by rw [← mulVec_mulVec, hs, ht, hu]⟩

lemma PSim.trans (h : PSim C C') (h' : PSim C' C'') : PSim C C'' := by
  obtain ⟨M, c, hc, hM, hd, s, hs⟩ := h
  obtain ⟨M', c', hc', hM', hd', t, ht⟩ := h'
  obtain ⟨u, hu⟩ := perm3_comp_ex s t
  exact ⟨M' * M, c' * c, mul_pos hc' hc, trans_mat hM hM', by rw [det_mul]; positivity, u,
    fun i => by rw [← mulVec_mulVec, hs, ht, hu]⟩

/-! ### Similarity from the six squared edges (Gram matrices) -/

/-- The dot product in coordinates. -/
def dt3 (x y : R3) : ℝ := x 0 * y 0 + x 1 * y 1 + x 2 * y 2

/-- The matrix with rows `u 0, u 1, u 2`. -/
def rows (u : Fin 3 → R3) : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of u

lemma det_rows (u : Fin 3 → R3) : (rows u).det = det3 (u 0) (u 1) (u 2) := by
  simp [rows, det_fin_three, det3]; ring

lemma gram_rows (u : Fin 3 → R3) (k l : Fin 3) : (rows u * (rows u)ᵀ) k l = dt3 (u k) (u l) := by
  simp [rows, mul_apply, Fin.sum_univ_three, dt3]

/-- Three independent vectors `u` and three vectors `v` with proportional dot products: a matrix `M` with `Mᵀ M = c 1`
takes each `u k` to `v k`. -/
theorem gram_map (u v : Fin 3 → R3) (c : ℝ) (hd : det3 (u 0) (u 1) (u 2) ≠ 0)
    (hg : ∀ k l, dt3 (v k) (v l) = c * dt3 (u k) (u l)) :
    ∃ M : Matrix (Fin 3) (Fin 3) ℝ, Mᵀ * M = c • 1 ∧ (∀ k, M *ᵥ u k = v k) ∧
      M.det * det3 (u 0) (u 1) (u 2) = det3 (v 0) (v 1) (v 2) := by
  have hU : IsUnit (rows u).det := by rw [det_rows]; exact isUnit_iff_ne_zero.mpr hd
  have hUt : IsUnit (rows u)ᵀ.det := by rwa [det_transpose]
  have hG : rows v * (rows v)ᵀ = c • (rows u * (rows u)ᵀ) := by
    ext k l; rw [Matrix.smul_apply, gram_rows, gram_rows, hg, smul_eq_mul]
  refine ⟨(rows v)ᵀ * ((rows u)ᵀ)⁻¹, ?_, ?_, ?_⟩
  · calc ((rows v)ᵀ * ((rows u)ᵀ)⁻¹)ᵀ * ((rows v)ᵀ * ((rows u)ᵀ)⁻¹)
        = (rows u)⁻¹ * (rows v * (rows v)ᵀ) * ((rows u)ᵀ)⁻¹ := by
          rw [transpose_mul, transpose_nonsing_inv, transpose_transpose, transpose_transpose]
          simp only [Matrix.mul_assoc]
      _ = c • (((rows u)⁻¹ * rows u) * ((rows u)ᵀ * ((rows u)ᵀ)⁻¹)) := by
          rw [hG]; simp only [Matrix.mul_smul, Matrix.smul_mul, Matrix.mul_assoc]
      _ = c • 1 := by rw [nonsing_inv_mul _ hU, mul_nonsing_inv _ hUt, Matrix.one_mul]
  · have hMU : (rows v)ᵀ * ((rows u)ᵀ)⁻¹ * (rows u)ᵀ = (rows v)ᵀ := by
      rw [Matrix.mul_assoc, nonsing_inv_mul _ hUt, Matrix.mul_one]
    intro k; funext r
    have h := congrFun (congrFun hMU r) k
    simp only [mul_apply, transpose_apply, rows, of_apply] at h
    simp only [mulVec, dotProduct]
    exact h
  · rw [det_mul, det_transpose, det_nonsing_inv, det_transpose, Ring.inverse_eq_inv', det_rows, det_rows]
    field_simp

lemma dt3_polar (x y : R3) : dt3 x y = (sqn x + sqn y - sqn (x - y)) / 2 := by
  simp only [dt3, sqn, Pi.sub_apply]; ring

lemma sqn_self_sub (x : R3) : sqn (x - x) = 0 := by simp [sqn]

/-- A permutation of the rows multiplies the determinant by its sign. -/
lemma det3_perm (w : Fin 3 → R3) (s : Fin 6) :
    det3 (w (perm3 s 0)) (w (perm3 s 1)) (w (perm3 s 2)) = psign s * det3 (w 0) (w 1) (w 2) := by
  fin_cases s <;> simp [perm3, psign, det3] <;> ring

/-- The six squared edges proportional (factor `c`, order `s` of the base) give a matrix `M` with `Mᵀ M = c 1` taking
the cone onto the cone, apex to apex. -/
theorem sim_of_pairs {C C' : Cn} (s : Fin 6) (c : ℝ)
    (ha : ∀ i, av C'.1 C'.2 (perm3 s i) = c * av C.1 C.2 i) (hb : ∀ i, bv C'.2 (perm3 s i) = c * bv C.2 i)
    (hd : det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1) ≠ 0) :
    ∃ M : Matrix (Fin 3) (Fin 3) ℝ, Mᵀ * M = c • 1 ∧ (∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1) ∧
      M.det * det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1) =
        psign s * det3 (C'.2 0 - C'.1) (C'.2 1 - C'.1) (C'.2 2 - C'.1) := by
  have key : ∀ m : Fin 3, sqn (C'.2 (perm3 s (m + 1)) - C'.2 (perm3 s (m + 2))) =
      c * sqn (C.2 (m + 1) - C.2 (m + 2)) := by
    intro m
    have h := hb m
    unfold bv at h
    rcases perm3_opp s m with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · rw [h1, h2]; exact h
    · rw [h1, h2, sqn_neg_sub]; exact h
  have k0 := key 0
  have k1 := key 1
  have k2 := key 2
  simp only [show (0 : Fin 3) + 1 = 1 from rfl, show (0 : Fin 3) + 2 = 2 from rfl, show (1 : Fin 3) + 1 = 2 from rfl,
    show (1 : Fin 3) + 2 = 0 from rfl, show (2 : Fin 3) + 1 = 0 from rfl, show (2 : Fin 3) + 2 = 1 from rfl] at k0 k1 k2
  have edge : ∀ k l : Fin 3, sqn (C'.2 (perm3 s k) - C'.2 (perm3 s l)) = c * sqn (C.2 k - C.2 l) := by
    intro k l
    fin_cases k <;> fin_cases l <;> simp only [Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Fin.isValue]
    all_goals first
      | simp only [sqn_self_sub, mul_zero]
      | exact k0 | exact k1 | exact k2
      | (rw [sqn_neg_sub, sqn_neg_sub (C.2 _)]; first | exact k0 | exact k1 | exact k2)
  obtain ⟨M, hM, hMu, hdet⟩ := gram_map (fun i => C.2 i - C.1) (fun i => C'.2 (perm3 s i) - C'.1) c hd (by
    intro k l
    rw [dt3_polar, dt3_polar]
    have e1 := ha k
    have e2 := ha l
    unfold av at e1 e2
    have e3 := edge k l
    have r1 : C'.2 (perm3 s k) - C'.1 - (C'.2 (perm3 s l) - C'.1) = C'.2 (perm3 s k) - C'.2 (perm3 s l) := by abel
    have r2 : C.2 k - C.1 - (C.2 l - C.1) = C.2 k - C.2 l := by abel
    try simp only at e1 e2 ⊢
    rw [r1, r2, e1, e2, e3]; ring)
  refine ⟨M, hM, hMu, ?_⟩
  rw [hdet]
  exact det3_perm (fun i => C'.2 i - C'.1) s

/-- **Similarity from the squared edges**, mirror images together. -/
theorem ssim_of_pairs {C C' : Cn} (s : Fin 6) (c : ℝ) (hc : 0 < c)
    (ha : ∀ i, av C'.1 C'.2 (perm3 s i) = c * av C.1 C.2 i) (hb : ∀ i, bv C'.2 (perm3 s i) = c * bv C.2 i)
    (hd : 0 < det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1)) : SSim C C' := by
  obtain ⟨M, hM, hMu, -⟩ := sim_of_pairs s c ha hb hd.ne'
  exact ⟨M, c, hc, hM, s, hMu⟩

lemma psign_even {s : Fin 6} (hs : s = 0 ∨ s = 3 ∨ s = 4) : psign s = 1 := by
  rcases hs with rfl | rfl | rfl <;> simp [psign]

/-- **Similarity from the squared edges**, mirror images apart: an even order of the base and both determinants
positive. -/
theorem psim_of_pairs {C C' : Cn} (s : Fin 6) (hs : s = 0 ∨ s = 3 ∨ s = 4) (c : ℝ) (hc : 0 < c)
    (ha : ∀ i, av C'.1 C'.2 (perm3 s i) = c * av C.1 C.2 i) (hb : ∀ i, bv C'.2 (perm3 s i) = c * bv C.2 i)
    (hd : 0 < det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1))
    (hd' : 0 < det3 (C'.2 0 - C'.1) (C'.2 1 - C'.1) (C'.2 2 - C'.1)) : PSim C C' := by
  obtain ⟨M, hM, hMu, hdet⟩ := sim_of_pairs s c ha hb hd.ne'
  rw [psign_even hs, one_mul] at hdet
  refine ⟨M, c, hc, hM, ?_, s, hMu⟩
  by_contra hn
  push Not at hn
  nlinarith [mul_nonpos_of_nonpos_of_nonneg hn hd.le]

/-! ### Invariants -/

/-- The sum of the six squared edges. -/
def ssum (C : Cn) : ℝ := ∑ i, (av C.1 C.2 i + bv C.2 i)

/-- `aᵢ + t bᵢ` divided by the sum of the six squared edges. -/
noncomputable def zz (t : ℝ) (C : Cn) (i : Fin 3) : ℝ := (av C.1 C.2 i + t * bv C.2 i) / ssum C

/-- The invariant of similarity: `∑ᵢ (w₁ zᵢ + w₂ zᵢ² + w₃ zᵢ³)`. -/
noncomputable def jinv (t w1 w2 w3 : ℝ) (C : Cn) : ℝ := ∑ i, (w1 * zz t C i + w2 * zz t C i ^ 2 + w3 * zz t C i ^ 3)

/-- The sign of a real number. -/
noncomputable def sg (x : ℝ) : ℝ := if 0 < x then 1 else if x < 0 then -1 else 0

/-- The handedness: the sign of the determinant times the alternating product of the `zᵢ`. -/
noncomputable def kch (t : ℝ) (C : Cn) : ℝ :=
  sg (det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1)) *
    ((zz t C 0 - zz t C 1) * (zz t C 1 - zz t C 2) * (zz t C 2 - zz t C 0))

/-- The invariant of similarity with mirror images apart. -/
noncomputable def kinv (t w1 w2 w3 δ : ℝ) (C : Cn) : ℝ := jinv t w1 w2 w3 C + δ * kch t C

lemma sqn_conf {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hM : Mᵀ * M = c • 1) (u : R3) :
    sqn (M *ᵥ u) = c * sqn u := by
  have e : ∀ j k, M 0 j * M 0 k + M 1 j * M 1 k + M 2 j * M 2 k = (c • (1 : Matrix (Fin 3) (Fin 3) ℝ)) j k := by
    intro j k
    rw [← hM, mul_apply, Fin.sum_univ_three]; simp [transpose_apply]
  have e00 := e 0 0; have e01 := e 0 1; have e02 := e 0 2; have e11 := e 1 1; have e12 := e 1 2
  have e22 := e 2 2
  simp only [Matrix.smul_apply, one_apply_eq, ne_eq, Fin.reduceEq, not_false_eq_true, one_apply_ne, smul_eq_mul, mul_one,
    mul_zero] at e00 e01 e02 e11 e12 e22
  simp only [sqn, mulVec, dotProduct, Fin.sum_univ_three]
  linear_combination u 0 ^ 2 * e00 + u 1 ^ 2 * e11 + u 2 ^ 2 * e22 + 2 * u 0 * u 1 * e01 + 2 * u 0 * u 2 * e02 +
    2 * u 1 * u 2 * e12

lemma ssim_pairs {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hM : Mᵀ * M = c • 1) {s : Fin 6}
    (hs : ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1) (i : Fin 3) :
    av C'.1 C'.2 (perm3 s i) = c * av C.1 C.2 i ∧ bv C'.2 (perm3 s i) = c * bv C.2 i := by
  have key : ∀ j k, sqn (C'.2 (perm3 s j) - C'.2 (perm3 s k)) = c * sqn (C.2 j - C.2 k) := by
    intro j k
    have : C'.2 (perm3 s j) - C'.2 (perm3 s k) = M *ᵥ (C.2 j - C.2 k) := by
      rw [show C.2 j - C.2 k = (C.2 j - C.1) - (C.2 k - C.1) by abel, mulVec_sub, hs, hs]; abel
    rw [this, sqn_conf hM]
  refine ⟨by rw [av, ← hs, sqn_conf hM, av], ?_⟩
  rcases perm3_opp s i with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · rw [bv, ← h1, ← h2, key, bv]
  · rw [bv, ← h1, ← h2, key, sqn_neg_sub, bv]

lemma ssum_eq {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hM : Mᵀ * M = c • 1) {s : Fin 6}
    (hs : ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1) : ssum C' = c * ssum C := by
  unfold ssum
  rw [← Equiv.sum_comp (Equiv.ofBijective _ (perm3_bij s)), Finset.mul_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  obtain ⟨h1, h2⟩ := ssim_pairs hM hs i
  simp only [Equiv.ofBijective_apply, h1, h2]; ring

lemma zz_eq {M : Matrix (Fin 3) (Fin 3) ℝ} {c : ℝ} (hc : 0 < c) (hM : Mᵀ * M = c • 1) {s : Fin 6}
    (hs : ∀ i, M *ᵥ (C.2 i - C.1) = C'.2 (perm3 s i) - C'.1) (t : ℝ) (i : Fin 3) :
    zz t C' (perm3 s i) = zz t C i := by
  obtain ⟨h1, h2⟩ := ssim_pairs hM hs i
  rw [zz, zz, h1, h2, ssum_eq hM hs, show c * av C.1 C.2 i + t * (c * bv C.2 i) = c * (av C.1 C.2 i + t * bv C.2 i)
    by ring, mul_div_mul_left _ _ hc.ne']

theorem jinv_eq (h : SSim C C') (t w1 w2 w3 : ℝ) : jinv t w1 w2 w3 C = jinv t w1 w2 w3 C' := by
  obtain ⟨M, c, hc, hM, s, hs⟩ := h
  unfold jinv
  conv_rhs => rw [← Equiv.sum_comp (Equiv.ofBijective _ (perm3_bij s))]
  refine Finset.sum_congr rfl fun i _ => ?_
  simp only [Equiv.ofBijective_apply, zz_eq hc hM hs]

lemma sg_mul_pos {p : ℝ} (hp : 0 < p) (x : ℝ) : sg (p * x) = sg x := by
  unfold sg
  rcases lt_trichotomy x 0 with h | h | h
  · have : p * x < 0 := mul_neg_of_pos_of_neg hp h
    simp [h, this, not_lt.mpr h.le, not_lt.mpr this.le]
  · simp [h]
  · have : 0 < p * x := mul_pos hp h
    simp [h, this]

lemma sg_neg (x : ℝ) : sg (-x) = -sg x := by
  unfold sg
  rcases lt_trichotomy x 0 with h | h | h
  · simp [h, not_lt.mpr h.le, neg_pos.mpr h]
  · simp [h]
  · simp [h, not_lt.mpr (neg_nonpos.mpr h.le), neg_neg_iff_pos.mpr h, not_lt.mpr h.le]

theorem kch_eq (h : PSim C C') (t : ℝ) : kch t C = kch t C' := by
  obtain ⟨M, c, hc, hM, hdM, s, hs⟩ := h
  have hz := zz_eq hc hM hs t
  have hD : det3 (C'.2 (perm3 s 0) - C'.1) (C'.2 (perm3 s 1) - C'.1) (C'.2 (perm3 s 2) - C'.1) =
      M.det * det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1) := by
    rw [← hs 0, ← hs 1, ← hs 2, det3_mulVec]
  have hP := det3_perm (fun i => C'.2 i - C'.1) s
  try simp only at hP
  rw [hP] at hD
  unfold kch
  fin_cases s <;>
  · have z0 := hz 0; have z1 := hz 1; have z2 := hz 2
    simp only [perm3, psign, Fin.isValue, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val, Matrix.cons_val_zero,
      Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons, Matrix.tail_cons, one_mul, neg_mul] at z0 z1 z2 hD
    first
      | (rw [hD, sg_mul_pos hdM, ← z0, ← z1, ← z2]; done)
      | (rw [hD, sg_mul_pos hdM, ← z0, ← z1, ← z2]; ring)
      | (rw [show det3 (C'.2 0 - C'.1) (C'.2 1 - C'.1) (C'.2 2 - C'.1) =
            -(M.det * det3 (C.2 0 - C.1) (C.2 1 - C.1) (C.2 2 - C.1)) by linarith,
          sg_neg, sg_mul_pos hdM, ← z0, ← z1, ← z2]; ring)

theorem kinv_eq (h : PSim C C') (t w1 w2 w3 δ : ℝ) : kinv t w1 w2 w3 δ C = kinv t w1 w2 w3 δ C' := by
  unfold kinv; rw [jinv_eq h.ssim, kch_eq h]

lemma sg_of_pos {x : ℝ} (hx : 0 < x) : sg x = 1 := by simp [sg, hx]

/-! ### Classes -/

/-- The cones `C` fall into exactly `k` classes of the relation `R`: `k` representatives, every cone related to one, no
two related. -/
def SClasses {ι : Type*} (C : ι → Cn) (R : Cn → Cn → Prop) (k : ℕ) : Prop :=
  ∃ r : Fin k → ι, (∀ c, ∃ j, R (C c) (C (r j))) ∧ ∀ j j', R (C (r j)) (C (r j')) → j = j'

/-- The number of classes is determined (for an equivalence relation). -/
theorem sclasses_unique {ι : Type*} {C : ι → Cn} {R : Cn → Cn → Prop}
    (htrans : ∀ {x y z}, R x y → R y z → R x z) {k k' : ℕ} (h : SClasses C R k) (h' : SClasses C R k') : k = k' := by
  obtain ⟨r, hr, hd⟩ := h
  obtain ⟨r', hr', hd'⟩ := h'
  have f : ∀ j, ∃ j', R (C (r j)) (C (r' j')) := fun j => hr' (r j)
  have g : ∀ j', ∃ j, R (C (r' j')) (C (r j)) := fun j' => hr (r' j')
  choose f hf using f
  choose g hg using g
  have hgf : ∀ j, g (f j) = j := fun j => (hd _ _ (htrans (hf j) (hg (f j)))).symm
  have hfg : ∀ j', f (g j') = j' := fun j' => (hd' _ _ (htrans (hg j') (hf (g j')))).symm
  simpa using Fintype.card_congr (⟨f, g, hgf, hfg⟩ : Fin k ≃ Fin k')

/-- Classes from an invariant: representatives whose invariant strictly increases are pairwise unrelated. -/
theorem sclasses_of_inv {ι : Type*} (C : ι → Cn) (R : Cn → Cn → Prop) (k : ℕ) (r : Fin k → ι) (inv : Cn → ℝ)
    (hinv : ∀ x y, R x y → inv x = inv y) (hcov : ∀ c, ∃ j, R (C c) (C (r j)))
    (hmono : StrictMono fun j => inv (C (r j))) : SClasses C R k :=
  ⟨r, hcov, fun j j' h => hmono.injective (hinv _ _ h)⟩

/-! ### The cones of one solid -/

section fam

variable {F nP K : ℕ}

/-- The apex: the centre (`a = 0`) or the point `ia a` of the table. -/
noncomputable def apx (Pt : Fin nP → R3) (ia : Fin 4 → Fin nP) (a : Fin 4) : R3 := if a = 0 then 0 else Pt (ia a)

/-- The face `f` does not contain the apex `a`. -/
def farB (Z : Fin F → Fin nP → Bool) (ia : Fin 4 → Fin nP) (a : Fin 4) (f : Fin F) : Bool := a == 0 || !Z f (ia a)

/-- The triangles of a face: #126's split (`Sum.inl j`) and the fans from each corner (`Sum.inr (j, i)`, `i + 2 < K`). -/
abbrev Spl (K : ℕ) := Fin K ⊕ (Fin K × Fin K)

def splOK : Spl K → Bool
  | .inl _ => true
  | .inr (_, i) => i.val + 2 < K

/-- The corners (point indices) of a triangle of the face `f`. -/
def splTri [NeZero K] (fv : Fin F → Fin K → Fin nP) (cf : Fin F → Fin nP) (f : Fin F) : Spl K → Fin 3 → Fin nP
  | .inl j => ![cf f, fv f j, fv f (j + 1)]
  | .inr (j, i) => ![fv f j, fv f (j + i + 1), fv f (j + i + 2)]

/-- The cones of a solid with triangle faces: apex, far face. -/
abbrev TIx (Z : Fin F → Fin nP → Bool) (ia : Fin 4 → Fin nP) := {x : Fin 4 × Fin F // farB Z ia x.1 x.2 = true}

noncomputable def tcone (Pt : Fin nP → R3) (Z : Fin F → Fin nP → Bool) (fv : Fin F → Fin 3 → Fin nP)
    (ia : Fin 4 → Fin nP) : TIx Z ia → Cn :=
  fun x => (apx Pt ia x.1.1, fun k => Pt (fv x.1.2 k))

/-- The cones of a solid with square or pentagon faces: apex, far face, triangle of the face. -/
abbrev FIx (K : ℕ) (Z : Fin F → Fin nP → Bool) (ia : Fin 4 → Fin nP) :=
  {x : Fin 4 × Fin F × Spl K // (farB Z ia x.1 x.2.1 && splOK x.2.2) = true}

noncomputable def fcone [NeZero K] (Pt : Fin nP → R3) (Z : Fin F → Fin nP → Bool) (fv : Fin F → Fin K → Fin nP)
    (cf : Fin F → Fin nP) (ia : Fin 4 → Fin nP) : FIx K Z ia → Cn :=
  fun x => (apx Pt ia x.1.1, fun k => Pt (splTri fv cf x.1.2.1 x.1.2.2 k))

end fam

/-! ### Signs of the determinants -/

/-- The cross product. -/
def crs (x y : R3) : R3 := ![x 1 * y 2 - x 2 * y 1, x 2 * y 0 - x 0 * y 2, x 0 * y 1 - x 1 * y 0]

/-- A cone over a triangle of a face, oriented like the outer normal, from an apex strictly inside the face plane, has
positive determinant. -/
lemma det_pos_face {N P0 P1 P2 A : R3} {H κ : ℝ} (hκ : 0 < κ) (hn : crs (P1 - P0) (P2 - P0) = κ • N)
    (hP : dotL N P0 = H) (hA : dotL N A < H) : 0 < det3 (P0 - A) (P1 - A) (P2 - A) := by
  have e : det3 (P0 - A) (P1 - A) (P2 - A) = dotL (crs (P1 - P0) (P2 - P0)) (P0 - A) := by
    simp only [det3, dotL_apply, crs, Pi.sub_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.head_cons, Matrix.tail_cons]
    ring
  rw [e, hn, dotL_smul, map_sub, hP]
  exact mul_pos hκ (by linarith)

section detpos

variable {F nP K : ℕ} {N : Fin F → R3} {H : Fin F → ℝ} {Pt : Fin nP → R3} {Z : Fin F → Fin nP → Bool}
  {ia : Fin 4 → Fin nP}

lemma apx_in (hZ : ZOK N H Pt Z) (hH : ∀ f, 0 < H f) (a : Fin 4) (f : Fin F) (h : farB Z ia a f = true) :
    dotL (N f) (apx Pt ia a) < H f := by
  by_cases ha : a = 0
  · subst ha; simp only [apx, if_true, map_zero]; exact hH f
  · have hz : Z f (ia a) = false := by simpa [farB, ha] using h
    simp only [apx, ha, ite_false]; exact hZ.lt hz

/-- Every cone of a solid with triangle faces has positive determinant (faces oriented like the outer normals). -/
theorem tdet_pos {fv : Fin F → Fin 3 → Fin nP} (hZ : ZOK N H Pt Z) (hH : ∀ f, 0 < H f)
    (hon : ∀ f, Z f (fv f 0) = true)
    (hori : ∀ f, ∃ κ : ℝ, 0 < κ ∧ crs (Pt (fv f 1) - Pt (fv f 0)) (Pt (fv f 2) - Pt (fv f 0)) = κ • N f)
    (x : TIx Z ia) : 0 < det3 ((tcone Pt Z fv ia x).2 0 - (tcone Pt Z fv ia x).1)
      ((tcone Pt Z fv ia x).2 1 - (tcone Pt Z fv ia x).1) ((tcone Pt Z fv ia x).2 2 - (tcone Pt Z fv ia x).1) := by
  obtain ⟨⟨a, f⟩, h⟩ := x
  obtain ⟨κ, hκ, hn⟩ := hori f
  exact det_pos_face hκ hn (hZ.eq (hon f)) (apx_in hZ hH a f h)

/-- Every cone of a solid with square or pentagon faces has positive determinant. -/
theorem fdet_pos [NeZero K] {fv : Fin F → Fin K → Fin nP} {cf : Fin F → Fin nP} (hZ : ZOK N H Pt Z)
    (hH : ∀ f, 0 < H f) (hon : ∀ f sp, Z f (splTri fv cf f sp 0) = true)
    (hori : ∀ f sp, splOK sp = true → ∃ κ : ℝ, 0 < κ ∧
      crs (Pt (splTri fv cf f sp 1) - Pt (splTri fv cf f sp 0)) (Pt (splTri fv cf f sp 2) - Pt (splTri fv cf f sp 0)) =
        κ • N f)
    (x : FIx K Z ia) : 0 < det3 ((fcone Pt Z fv cf ia x).2 0 - (fcone Pt Z fv cf ia x).1)
      ((fcone Pt Z fv cf ia x).2 1 - (fcone Pt Z fv cf ia x).1)
      ((fcone Pt Z fv cf ia x).2 2 - (fcone Pt Z fv cf ia x).1) := by
  obtain ⟨⟨a, f, sp⟩, h⟩ := x
  rw [Bool.and_eq_true] at h
  obtain ⟨κ, hκ, hn⟩ := hori f sp h.2
  exact det_pos_face hκ hn (hZ.eq (hon f sp)) (apx_in hZ hH a f h.1)

end detpos

end CornerVariants
