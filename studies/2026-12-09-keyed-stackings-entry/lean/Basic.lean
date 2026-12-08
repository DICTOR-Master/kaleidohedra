module

public import KeyedStackings.Statement

@[expose] public section

/-!
# Real side: casts, motions, composition and inverse, the determination of a motion by three corners
-/

namespace KeyedStackings

open Matrix

/-! ## Casts -/

/-- the real vector with the integer coordinates (not scaled) -/
noncomputable def V3.toR (p : V3) : E3 := ![(p.x : ℝ), (p.y : ℝ), (p.z : ℝ)]

theorem V3.toE_eq (p : V3) : p.toE = (1 / 24 : ℝ) • p.toR := by
  ext i; fin_cases i <;> simp [V3.toE, V3.toR] <;> ring

@[simp] theorem V3.toE_add (p q : V3) : (p.add q).toE = p.toE + q.toE := by
  ext i; fin_cases i <;> simp [V3.toE, V3.add] <;> ring

@[simp] theorem V3.toE_sub (p q : V3) : (p.sub q).toE = p.toE - q.toE := by
  ext i; fin_cases i <;> simp [V3.toE, V3.sub] <;> ring

@[simp] theorem V3.toE_smul (c : ℤ) (p : V3) : (p.smul c).toE = (c : ℝ) • p.toE := by
  ext i; fin_cases i <;> simp [V3.toE, V3.smul] <;> ring

@[simp] theorem V3.toR_add (p q : V3) : (p.add q).toR = p.toR + q.toR := by
  ext i; fin_cases i <;> simp [V3.toR, V3.add]

@[simp] theorem V3.toR_sub (p q : V3) : (p.sub q).toR = p.toR - q.toR := by
  ext i; fin_cases i <;> simp [V3.toR, V3.sub]

@[simp] theorem V3.toR_smul (c : ℤ) (p : V3) : (p.smul c).toR = (c : ℝ) • p.toR := by
  ext i; fin_cases i <;> simp [V3.toR, V3.smul]

theorem V3.toE_injective : Function.Injective V3.toE := by
  intro p q h
  have h0 := congrFun h 0
  have h1 := congrFun h 1
  have h2 := congrFun h 2
  simp only [V3.toE, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons] at h0 h1 h2
  have e0 : p.x = q.x := by exact_mod_cast (div_left_inj' (by norm_num : (24 : ℝ) ≠ 0)).mp h0
  have e1 : p.y = q.y := by exact_mod_cast (div_left_inj' (by norm_num : (24 : ℝ) ≠ 0)).mp h1
  have e2 : p.z = q.z := by exact_mod_cast (div_left_inj' (by norm_num : (24 : ℝ) ≠ 0)).mp h2
  cases p; cases q; simp_all

theorem M3.toM_mulVec_toR (A : M3) (v : V3) : A.toM *ᵥ v.toR = (A.app v).toR := by
  ext i; fin_cases i <;> simp [M3.toM, V3.toR, M3.app, V3.dot, mulVec, dotProduct, Fin.sum_univ_three]

theorem M3.toM_mulVec_toE (A : M3) (v : V3) : A.toM *ᵥ v.toE = (A.app v).toE := by
  rw [V3.toE_eq, V3.toE_eq, mulVec_smul, M3.toM_mulVec_toR]

theorem M3.toM_mul (A B : M3) : (A.mul B).toM = A.toM * B.toM := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [M3.toM, M3.mul, M3.ofCols, M3.app, M3.c0, M3.c1, M3.c2, V3.dot, Matrix.mul_apply, Fin.sum_univ_three]

theorem M3.toM_mul_adj (A : M3) : A.toM * A.adj.toM = (A.det : ℝ) • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  ext i j; fin_cases i <;> fin_cases j <;>
    simp [M3.toM, M3.adj, M3.ofCols, M3.det, V3.dot, V3.cross, Matrix.mul_apply, Fin.sum_univ_three] <;> ring

/-- the inner product: `gR` of two integer vectors -/
theorem gR_toE (p q : V3) : gR p.toE q.toE = (p.g q : ℝ) / 1728 := by
  simp [gR, V3.toE, V3.g]; ring

theorem gR_eq_dot (v w : E3) : gR v w = v ⬝ᵥ (Gm *ᵥ w) := by
  simp [gR, Gm, dotProduct, mulVec, diagonal, Fin.sum_univ_three]; ring

theorem gR_sub_left (u v w : E3) : gR (u - v) w = gR u w - gR v w := by
  simp only [gR, Pi.sub_apply]; ring

theorem gR_sub_right (u v w : E3) : gR u (v - w) = gR u v - gR u w := by
  simp only [gR, Pi.sub_apply]; ring

theorem gR_add_left (u v w : E3) : gR (u + v) w = gR u w + gR v w := by
  simp only [gR, Pi.add_apply]; ring

theorem gR_add_right (u v w : E3) : gR u (v + w) = gR u v + gR u w := by
  simp only [gR, Pi.add_apply]; ring

theorem gR_smul_left (c : ℝ) (v w : E3) : gR (c • v) w = c * gR v w := by
  simp only [gR, Pi.smul_apply, smul_eq_mul]; ring

theorem gR_smul_right (c : ℝ) (v w : E3) : gR v (c • w) = c * gR v w := by
  simp only [gR, Pi.smul_apply, smul_eq_mul]; ring

theorem gR_comm (v w : E3) : gR v w = gR w v := by simp only [gR]; ring

/-! ## The inverse metric -/

/-- `G⁻¹ = diag(1, 1/3, 3/2)` -/
noncomputable def Gi : Matrix (Fin 3) (Fin 3) ℝ := Matrix.diagonal ![1, 1 / 3, 3 / 2]

theorem Gi_mul_Gm : Gi * Gm = 1 := by
  rw [Gi, Gm, diagonal_mul_diagonal, ← diagonal_one]; congr 1; ext i; fin_cases i <;> simp <;> norm_num

theorem Gm_mul_Gi : Gm * Gi = 1 := by
  rw [Gi, Gm, diagonal_mul_diagonal, ← diagonal_one]; congr 1; ext i; fin_cases i <;> simp <;> norm_num

theorem Gm_transpose : Gmᵀ = Gm := by rw [Gm, diagonal_transpose]

theorem Gi_transpose : Giᵀ = Gi := by rw [Gi, diagonal_transpose]

theorem det_Gm : Gm.det = 2 := by
  rw [Gm, det_diagonal, Fin.prod_univ_three]; simp; norm_num

/-! ## Motions -/

namespace Motion

theorem apply (M : Motion) (x : E3) : M x = M.L *ᵥ x + M.T := rfl

theorem gR_map (M : Motion) (v w : E3) : gR (M.L *ᵥ v) (M.L *ᵥ w) = gR v w := by
  have e : ∀ i j, (M.Lᵀ * Gm * M.L) i j = Gm i j := fun i j => by rw [M.isom]
  have e00 := e 0 0
  have e01 := e 0 1
  have e02 := e 0 2
  have e10 := e 1 0
  have e11 := e 1 1
  have e12 := e 1 2
  have e20 := e 2 0
  have e21 := e 2 1
  have e22 := e 2 2
  simp [Matrix.mul_apply, Fin.sum_univ_three, Gm, diagonal, transpose_apply] at e00 e01 e02 e10 e11 e12 e20 e21 e22
  simp [gR, mulVec, dotProduct, Fin.sum_univ_three]
  linear_combination (v 0 * w 0) * e00 + (v 0 * w 1) * e01 + (v 0 * w 2) * e02 + (v 1 * w 0) * e10 +
    (v 1 * w 1) * e11 + (v 1 * w 2) * e12 + (v 2 * w 0) * e20 + (v 2 * w 1) * e21 + (v 2 * w 2) * e22

theorem gR_sub (M : Motion) (x y : E3) : gR (M x - M y) (M x - M y) = gR (x - y) (x - y) := by
  have : M x - M y = M.L *ᵥ (x - y) := by rw [apply, apply, mulVec_sub]; abel
  rw [this, gR_map]

theorem det_sq (M : Motion) : M.L.det ^ 2 = 1 := by
  have h := congrArg Matrix.det M.isom
  rw [det_mul, det_mul, det_transpose, det_Gm] at h
  nlinarith [h]

theorem left_inv (M : Motion) : (Gi * M.Lᵀ * Gm) * M.L = 1 := by
  rw [Matrix.mul_assoc, Matrix.mul_assoc, ← Matrix.mul_assoc M.Lᵀ, M.isom, Gi_mul_Gm]

theorem right_inv (M : Motion) : M.L * (Gi * M.Lᵀ * Gm) = 1 := mul_eq_one_comm.mp M.left_inv

theorem adjugate_eq (M : Motion) : adjugate M.L = M.L.det • (Gi * M.Lᵀ * Gm) := by
  have h := mul_adjugate M.L
  calc adjugate M.L = ((Gi * M.Lᵀ * Gm) * M.L) * adjugate M.L := by rw [M.left_inv, Matrix.one_mul]
    _ = (Gi * M.Lᵀ * Gm) * (M.L * adjugate M.L) := by rw [Matrix.mul_assoc]
    _ = M.L.det • (Gi * M.Lᵀ * Gm) := by rw [h, Matrix.mul_smul, Matrix.mul_one]

theorem cross_mulVec (L : Matrix (Fin 3) (Fin 3) ℝ) (u v : E3) :
    crossProduct (L *ᵥ u) (L *ᵥ v) = (adjugate L)ᵀ *ᵥ crossProduct u v := by
  ext i; fin_cases i <;>
    simp [crossProduct, mulVec, dotProduct, adjugate_fin_three, Fin.sum_univ_three] <;> ring

/-- the image of the normal `G⁻¹ (u × v)` is `± G⁻¹ (L u × L v)`, the sign the determinant -/
theorem normal_map (M : Motion) (u v : E3) :
    M.L *ᵥ (Gi *ᵥ crossProduct u v) = M.L.det • (Gi *ᵥ crossProduct (M.L *ᵥ u) (M.L *ᵥ v)) := by
  rw [cross_mulVec, M.adjugate_eq, transpose_smul, transpose_mul, transpose_mul, Gm_transpose, Gi_transpose,
    transpose_transpose, smul_mulVec, mulVec_smul, smul_smul, ← pow_two, M.det_sq, one_smul, mulVec_mulVec,
    mulVec_mulVec, ← Matrix.mul_assoc, ← Matrix.mul_assoc, Gi_mul_Gm, Matrix.one_mul]

/-- composition -/
noncomputable def compose (A B : Motion) : Motion where
  L := A.L * B.L
  T := A.L *ᵥ B.T + A.T
  isom := by
    rw [transpose_mul]
    calc B.Lᵀ * A.Lᵀ * Gm * (A.L * B.L) = B.Lᵀ * (A.Lᵀ * Gm * A.L) * B.L := by simp only [Matrix.mul_assoc]
      _ = Gm := by rw [A.isom, B.isom]

theorem comp_apply (A B : Motion) (x : E3) : A.compose B x = A (B x) := by
  simp only [apply, compose, mulVec_add, mulVec_mulVec]; abel

theorem Gi_inner (M : Motion) : M.L * Gi * M.Lᵀ = Gi := by
  have h := M.right_inv
  calc M.L * Gi * M.Lᵀ = (M.L * (Gi * M.Lᵀ * Gm)) * Gi := by
        simp only [Matrix.mul_assoc, Gm_mul_Gi, Matrix.mul_one]
    _ = Gi := by rw [h, Matrix.one_mul]

/-- inverse -/
noncomputable def inverse (M : Motion) : Motion where
  L := Gi * M.Lᵀ * Gm
  T := -((Gi * M.Lᵀ * Gm) *ᵥ M.T)
  isom := by
    rw [transpose_mul, transpose_mul, transpose_transpose, Gm_transpose, Gi_transpose]
    have h1 : Gm * (M.L * Gi) * Gm * (Gi * M.Lᵀ * Gm) = Gm * (M.L * Gi) * (Gm * Gi) * M.Lᵀ * Gm := by
      simp only [Matrix.mul_assoc]
    rw [h1, Gm_mul_Gi, Matrix.mul_one]
    have h2 : Gm * (M.L * Gi) * M.Lᵀ * Gm = Gm * (M.L * Gi * M.Lᵀ) * Gm := by simp only [Matrix.mul_assoc]
    rw [h2, Gi_inner, Matrix.mul_assoc, Gi_mul_Gm, Matrix.mul_one]

theorem inv_apply_apply (M : Motion) (x : E3) : M.inverse (M x) = x := by
  simp only [apply, inverse, mulVec_add, mulVec_mulVec, M.left_inv, one_mulVec, mulVec_neg]; abel

theorem apply_inv_apply (M : Motion) (x : E3) : M (M.inverse x) = x := by
  simp only [apply, inverse, mulVec_add, mulVec_neg, mulVec_mulVec, M.right_inv, one_mulVec]; abel

theorem injective (M : Motion) : Function.Injective M := fun x y h => by
  rw [← M.inv_apply_apply x, ← M.inv_apply_apply y, h]

theorem continuous (M : Motion) : Continuous M := by
  show Continuous fun x => M.L *ᵥ x + M.T
  exact (Continuous.matrix_mulVec continuous_const continuous_id).add continuous_const

theorem image_eq_preimage (M : Motion) (S : Set E3) : M '' S = M.inverse ⁻¹' S := by
  ext y; constructor
  · rintro ⟨x, hx, rfl⟩; simpa [Set.mem_preimage, inv_apply_apply] using hx
  · intro hy; exact ⟨M.inverse y, hy, M.apply_inv_apply y⟩

theorem isOpen_image (M : Motion) {S : Set E3} (hS : IsOpen S) : IsOpen (M '' S) := by
  rw [image_eq_preimage]; exact hS.preimage M.inverse.continuous

theorem image_comp (A B : Motion) (S : Set E3) : A.compose B '' S = A '' (B '' S) := by
  rw [Set.image_image]; congr 1; ext x; rw [comp_apply]

end Motion

/-! ## The real map of an integer motion -/

/-- the motion `x ↦ (N x + t) / q` as a `Motion`, when `isG` holds -/
noncomputable def RMotion.toMotion (p : RMotion) (h : p.isG = true) : Motion where
  L := (p.q : ℝ)⁻¹ • p.N.toM
  T := (p.q : ℝ)⁻¹ • p.t.toE
  isom := by
    simp only [RMotion.isG, Bool.and_eq_true, bne_iff_ne, ne_eq, beq_iff_eq] at h
    obtain ⟨⟨⟨⟨⟨⟨hq, h00⟩, h11⟩, h22⟩, h01⟩, h02⟩, h12⟩ := h
    have hq' : (p.q : ℝ) ≠ 0 := by exact_mod_cast hq
    have c00 : ((p.N.c0.g p.N.c0 : ℤ) : ℝ) = 3 * ((p.q : ℝ) * p.q) := by rw [h00]; push_cast; ring
    have c11 : ((p.N.c1.g p.N.c1 : ℤ) : ℝ) = 9 * ((p.q : ℝ) * p.q) := by rw [h11]; push_cast; ring
    have c22 : ((p.N.c2.g p.N.c2 : ℤ) : ℝ) = 2 * ((p.q : ℝ) * p.q) := by rw [h22]; push_cast; ring
    have c01 : ((p.N.c0.g p.N.c1 : ℤ) : ℝ) = 0 := by rw [h01]; push_cast; ring
    have c02 : ((p.N.c0.g p.N.c2 : ℤ) : ℝ) = 0 := by rw [h02]; push_cast; ring
    have c12 : ((p.N.c1.g p.N.c2 : ℤ) : ℝ) = 0 := by rw [h12]; push_cast; ring
    simp only [M3.c0, M3.c1, M3.c2, V3.g] at c00 c11 c22 c01 c02 c12
    push_cast at c00 c11 c22 c01 c02 c12
    have key : p.N.toMᵀ * Gm * p.N.toM = ((p.q : ℝ) * p.q) • Gm := by
      ext i j
      fin_cases i <;> fin_cases j
      all_goals simp [M3.toM, Gm, Matrix.mul_apply, Fin.sum_univ_three, diagonal]
      · linear_combination c00 / 3
      · linear_combination c01 / 3
      · linear_combination c02 / 3
      · linear_combination c01 / 3
      · linear_combination c11 / 3
      · linear_combination c12 / 3
      · linear_combination c02 / 3
      · linear_combination c12 / 3
      · linear_combination c22 / 3
    rw [transpose_smul, Matrix.smul_mul, Matrix.smul_mul, Matrix.mul_smul, key, smul_smul, smul_smul]
    rw [show (p.q : ℝ)⁻¹ * (p.q : ℝ)⁻¹ * ((p.q : ℝ) * p.q) = 1 by field_simp, one_smul]

theorem RMotion.toMotion_apply (p : RMotion) (h : p.isG = true) (x : E3) : p.toMotion h x = p.toFun x := by
  simp only [Motion.apply, RMotion.toMotion, RMotion.toFun, smul_mulVec, smul_add]

/-- `maps` is the real statement -/
theorem RMotion.maps_iff (p : RMotion) (hq : p.q ≠ 0) (h c : V3) : p.maps h c = true ↔ p.toFun h.toE = c.toE := by
  have hq' : (p.q : ℝ) ≠ 0 := by exact_mod_cast hq
  simp only [RMotion.maps, beq_iff_eq, RMotion.toFun, M3.toM_mulVec_toE]
  rw [← V3.toE_add, inv_smul_eq_iff₀ hq', ← V3.toE_smul]
  exact ⟨fun e => by rw [e], fun e => V3.toE_injective e⟩

theorem RMotion.toFun_0 (p : RMotion) (x : E3) :
    p.toFun x 0 = (p.q : ℝ)⁻¹ * (p.N.r0.x * x 0 + p.N.r0.y * x 1 + p.N.r0.z * x 2 + p.t.x / 24) := by
  simp [RMotion.toFun, mulVec, dotProduct, Fin.sum_univ_three, M3.toM, V3.toE]

theorem RMotion.toFun_1 (p : RMotion) (x : E3) :
    p.toFun x 1 = (p.q : ℝ)⁻¹ * (p.N.r1.x * x 0 + p.N.r1.y * x 1 + p.N.r1.z * x 2 + p.t.y / 24) := by
  simp [RMotion.toFun, mulVec, dotProduct, Fin.sum_univ_three, M3.toM, V3.toE]

theorem RMotion.toFun_2 (p : RMotion) (x : E3) :
    p.toFun x 2 = (p.q : ℝ)⁻¹ * (p.N.r2.x * x 0 + p.N.r2.y * x 1 + p.N.r2.z * x 2 + p.t.z / 24) := by
  simp [RMotion.toFun, mulVec, dotProduct, Fin.sum_univ_three, M3.toM, V3.toE]

theorem RMotion.comp_toFun (p p' : RMotion) (hq : p.q ≠ 0) (hq' : p'.q ≠ 0) (x : E3) :
    (p.comp p').toFun x = p.toFun (p'.toFun x) := by
  have h1 : (p.q : ℝ) ≠ 0 := by exact_mod_cast hq
  have h2 : (p'.q : ℝ) ≠ 0 := by exact_mod_cast hq'
  ext i; fin_cases i
  · show (p.comp p').toFun x 0 = p.toFun (p'.toFun x) 0
    rw [RMotion.toFun_0, RMotion.toFun_0, RMotion.toFun_0, RMotion.toFun_1, RMotion.toFun_2]
    simp [RMotion.comp, M3.mul, M3.app, M3.ofCols, M3.c0, M3.c1, M3.c2, V3.add, V3.smul, V3.dot]
    field_simp; ring
  · show (p.comp p').toFun x 1 = p.toFun (p'.toFun x) 1
    rw [RMotion.toFun_1, RMotion.toFun_1, RMotion.toFun_0, RMotion.toFun_1, RMotion.toFun_2]
    simp [RMotion.comp, M3.mul, M3.app, M3.ofCols, M3.c0, M3.c1, M3.c2, V3.add, V3.smul, V3.dot]
    field_simp; ring
  · show (p.comp p').toFun x 2 = p.toFun (p'.toFun x) 2
    rw [RMotion.toFun_2, RMotion.toFun_2, RMotion.toFun_0, RMotion.toFun_1, RMotion.toFun_2]
    simp [RMotion.comp, M3.mul, M3.app, M3.ofCols, M3.c0, M3.c1, M3.c2, V3.add, V3.smul, V3.dot]
    field_simp; ring

theorem scal_eq (a b q q' : ℤ) (hq : q ≠ 0) (hq' : q' ≠ 0) (h : q' * a = q * b) :
    (q : ℝ)⁻¹ * a = (q' : ℝ)⁻¹ * b := by
  have h1 : (q : ℝ) ≠ 0 := by exact_mod_cast hq
  have h2 : (q' : ℝ) ≠ 0 := by exact_mod_cast hq'
  have := congrArg (Int.cast : ℤ → ℝ) h
  push_cast at this
  field_simp
  linarith

theorem RMotion.same_toFun (p p' : RMotion) (hq : p.q ≠ 0) (hq' : p'.q ≠ 0) (h : p.same p' = true) :
    p.toFun = p'.toFun := by
  simp only [RMotion.same, Bool.and_eq_true, beq_iff_eq] at h
  obtain ⟨hN, ht⟩ := h
  simp only [M3.smul, V3.smul, M3.mk.injEq, V3.mk.injEq] at hN ht
  obtain ⟨⟨a00, a01, a02⟩, ⟨a10, a11, a12⟩, ⟨a20, a21, a22⟩⟩ := hN
  obtain ⟨b0, b1, b2⟩ := ht
  have e := fun a b (h : p'.q * a = p.q * b) => scal_eq a b p.q p'.q hq hq' h
  have := e _ _ a00; have := e _ _ a01; have := e _ _ a02; have := e _ _ a10; have := e _ _ a11
  have := e _ _ a12; have := e _ _ a20; have := e _ _ a21; have := e _ _ a22
  have := e _ _ b0; have := e _ _ b1; have := e _ _ b2
  funext x
  ext i; fin_cases i <;> simp [RMotion.toFun, mulVec, dotProduct, Fin.sum_univ_three, M3.toM, V3.toE]
  · linear_combination x 0 * e _ _ a00 + x 1 * e _ _ a01 + x 2 * e _ _ a02 + e _ _ b0 / 24
  · linear_combination x 0 * e _ _ a10 + x 1 * e _ _ a11 + x 2 * e _ _ a12 + e _ _ b1 / 24
  · linear_combination x 0 * e _ _ a20 + x 1 * e _ _ a21 + x 2 * e _ _ a22 + e _ _ b2 / 24

theorem RMotion.trans_toFun (δ : V3) (x : E3) : (RMotion.trans δ).toFun x = x + δ.toE := by
  have : (M3.one).toM = 1 := by
    ext i j; fin_cases i <;> fin_cases j <;> simp [M3.toM, M3.one]
  simp [RMotion.toFun, RMotion.trans, this]

end KeyedStackings
