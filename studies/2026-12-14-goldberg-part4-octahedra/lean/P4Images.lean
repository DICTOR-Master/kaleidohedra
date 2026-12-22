module

public import GoldbergRevisited.P4HexPrisms
public import GoldbergRevisited.P4Fused
public import GoldbergRevisited.P4Bee
public import GoldbergRevisited.P4Trap12V
public import GoldbergRevisited.P4Join21
public import GoldbergRevisited.P4Join21i
public import GoldbergRevisited.P4Cell12Asym
public import GoldbergRevisited.P4Gable
public import GoldbergRevisited.HeptaStretch
public import GoldbergRevisited.Hepta7XXXII

@[expose] public section

/-!
# Part IV: the one-member tilings carried by linear maps (families of 8-VI, 8-VI-0, 8-VIII, 8-IX, 8-XIV, 8-XX, 8-XXI, 8-XXI-1)

Eight of Part IV's octahedra were proved for one member of their construction, by a tiling with isometries `x ↦ M x + t` and a
lattice. A linear map `A` that commutes with every linear part `M` carries such a tiling to a tiling of `A '' P`
(`fillsSpace_image_of_conj`, with `isTiling_conj` of Part III): the motion `x ↦ M x + A t`, the lattice `A b`. An affine image has
the same faces, edges and face-vertex formula, so every image is a member of the same symbol. The maps that commute with the
motions, case by case (the largest such families):

* 8-VI-0 (motions `±I`): every invertible linear map; 8-VIII (the double bee-cell, motions `±I`, halved by the mirror `x ↔ y`):
  every invertible linear map that commutes with the mirror (five parameters, among them the stretch along `x = y = z`).
* 8-IX with unequal caps (motions `I`, `diag(1, -1, -1)`, halved by `x ↦ -x`): `x ↦ a x` times any invertible map of the
  `(y, z)`-plane (five parameters).
* 8-XX, 8-XXI, 8-XXI-1 and 8-XIV (motions with quarter- or third-turns about the z-axis): `diag(a, a, c)`: scale and the stretch
  along the axis (two parameters); 8-XIV through the cover of 13-III in the triangular frame.
* 8-VI (the gabled rhombohedron, motions with a 3-fold axis along `(1, 1, -1)`): `s I + k u uᵀ`, `u = (1, 1, -1)`: scale and the
  stretch along the 3-fold axis (two parameters).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- **a lattice tiling by isometries, carried by a linear map that commutes with the motions** -/
theorem fillsSpace_image_of_conj {n : ℕ} {P : Set Space} (g g' : Fin n → Space ≃ᵃⁱ[ℝ] Space) (b : Fin 3 → Space)
    (A : Space ≃L[ℝ] Space)
    (hP : IsTiling P (fun p : Fin n × (Fin 3 → ℤ) => (g p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR b p.2))))
    (hc : ∀ k z, A (g k z) = g' k (A z)) : FillsSpace (A '' P) := by
  refine ⟨_, _, isTiling_conj A hP (g' := fun p : Fin n × (Fin 3 → ℤ) =>
    (g' p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (A (latR b p.2)))) ?_⟩
  intro p z
  simp only [AffineIsometryEquiv.coe_trans, Function.comp_apply, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add, map_add, hc]

/-- an isometry `x ↦ M x + t` conjugated by a linear map that commutes with `M` -/
theorem isoR_conj (A : Space ≃L[ℝ] Space) (M : Fin 3 → Fin 3 → ℝ) (h : OrthoR M) (t z : Space)
    (hA : ∀ w, A (matL M w) = matL M (A w)) : A (isoR M h t z) = isoR M h (A (isoR M h t 0)) (A z) := by
  simp only [isoR_apply, map_zero, add_zero, map_add, hA]

theorem matL_one' (w : Space) : matL ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]] w = w := by
  ext i; fin_cases i <;> simp [matL_apply]

theorem matL_neg' (w : Space) : matL ![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]] w = -w := by
  ext i; fin_cases i <;> simp [matL_apply]

/-! ## The maps -/

/-- `diag(a, a, c)`: scale and stretch along the z-axis -/
noncomputable def dF (a c : ℝ) : Space →ₗ[ℝ] Space := colMap !₂[a, 0, 0] !₂[0, a, 0] !₂[0, 0, c]

theorem dF_det {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : LinearMap.det (dF a c) ≠ 0 := by
  rw [dF, det_colMap]
  have e : rdet !₂[a, 0, 0] !₂[0, a, 0] !₂[0, 0, c] = a * a * c := by first | (simp [rdet]; ring) | simp [rdet]
  rw [e]; exact mul_ne_zero (mul_ne_zero ha ha) hc

noncomputable def dE {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero (dF a c) (dF_det ha hc)).toContinuousLinearEquiv

theorem dE_apply {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) (z : Space) : dE ha hc z = !₂[a * z 0, a * z 1, c * z 2] := by
  show dF a c z = _
  ext i; fin_cases i <;> simp [dF, colMap] <;> ring

/-- `x ↦ a x` times the map `[[p, q], [r, s]]` of the `(y, z)`-plane -/
noncomputable def gF (a p q r s : ℝ) : Space →ₗ[ℝ] Space := colMap !₂[a, 0, 0] !₂[0, p, r] !₂[0, q, s]

theorem gF_det {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0) : LinearMap.det (gF a p q r s) ≠ 0 := by
  rw [gF, det_colMap]
  have e : rdet !₂[a, 0, 0] !₂[0, p, r] !₂[0, q, s] = a * p * s - a * q * r := by simp [rdet]; ring
  rw [e]; intro h0; apply h; linear_combination h0

noncomputable def gE {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0) : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero (gF a p q r s) (gF_det h)).toContinuousLinearEquiv

theorem gE_apply {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0) (z : Space) :
    gE h z = !₂[a * z 0, p * z 1 + q * z 2, r * z 1 + s * z 2] := by
  show gF a p q r s z = _
  ext i; fin_cases i <;> simp [gF, colMap] <;> ring

/-- `s I + k u uᵀ`, `u = (1, 1, -1)`: scale and stretch along the 3-fold axis of the gabled rhombohedron -/
noncomputable def uF (s k : ℝ) : Space →ₗ[ℝ] Space := colMap !₂[s + k, k, -k] !₂[k, s + k, -k] !₂[-k, -k, s + k]

theorem uF_det {s k : ℝ} (h : s * s * (s + 3 * k) ≠ 0) : LinearMap.det (uF s k) ≠ 0 := by
  rw [uF, det_colMap]
  have e : rdet !₂[s + k, k, -k] !₂[k, s + k, -k] !₂[-k, -k, s + k] = s * s * (s + 3 * k) := by first | (simp [rdet]; ring) | simp [rdet] | (simp [rdet]; tauto)
  rw [e]; exact h

noncomputable def uE {s k : ℝ} (h : s * s * (s + 3 * k) ≠ 0) : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero (uF s k) (uF_det h)).toContinuousLinearEquiv

theorem uE_apply {s k : ℝ} (h : s * s * (s + 3 * k) ≠ 0) (z : Space) :
    uE h z = !₂[(s + k) * z 0 + k * z 1 - k * z 2, k * z 0 + (s + k) * z 1 - k * z 2, -k * z 0 - k * z 1 + (s + k) * z 2] := by
  show uF s k z = _
  ext i; fin_cases i <;> simp [uF, colMap] <;> ring

/-! ## 8-VI-0 and 8-VIII: every (commuting) linear image -/

/-- **every linear image of the fused prisms fills space** (8-VI-0) -/
theorem goldberg8VI0_image (A : Space ≃L[ℝ] Space) : FillsSpace (A '' goldberg8VI0) := by
  refine fillsSpace_image_of_conj fuFam ![isoR fuM0 fuM0_ortho (A (fuG0 0)), isoR fuM1 fuM1_ortho (A (fuG1 0))] fuB A
    fused_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj A fuM0 fuM0_ortho _ z (fun w => by rw [fuM0, matL_one', matL_one'])
  · exact isoR_conj A fuM1 fuM1_ortho _ z (fun w => by rw [fuM1, matL_neg', matL_neg', map_neg])

/-- **every linear image of the double bee-cell fills space** -/
theorem bee_image (A : Space ≃L[ℝ] Space) : FillsSpace (A '' bee) := by
  refine fillsSpace_image_of_conj beeFam ![isoR beeM0 beeM0_ortho (A (beeG0 0)), isoR beeM1 beeM1_ortho (A (beeG1 0))] beeB A
    bee_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj A beeM0 beeM0_ortho _ z (fun w => by rw [beeM0, matL_one', matL_one'])
  · exact isoR_conj A beeM1 beeM1_ortho _ z (fun w => by rw [beeM1, matL_neg', matL_neg', map_neg])

/-- **8-VIII: every image under a linear map that commutes with the mirror `x ↔ y` fills space** -/
theorem goldberg8VIII_image (A : Space ≃L[ℝ] Space) (hA : ∀ z, A (sigXY z) = sigXY (A z)) :
    FillsSpace (A '' goldberg8VIII) :=
  fillsSpace_half_frame A.toLinearEquiv (P := bee) (bee_image A) isCompact_bee convex_bee sigXY.toAffineEquiv sigXY
    (fun z => (hA z).symm) (image_eq_of_invol sigXY_sigXY sigXY_bee) sigXY_sigXY (n := !₂[1, -1, 0])
    (ne_zero_of_coord 0 (by simp)) 0 (by intro z; rw [AffineIsometryEquiv.coe_toAffineEquiv, sigXY_apply]; simp [inner3])

/-- the stretch along `x = y = z` commutes with the mirror `x ↔ y`, so every stretched 8-VIII fills space -/
theorem goldberg8VIII_stretch (lam : ℝ) (hl : 0 < lam) : FillsSpace (pcMap lam hl '' goldberg8VIII) := by
  refine goldberg8VIII_image _ (fun z => ?_)
  rw [pcMap, circE_apply, circE_apply, sigXY_apply, sigXY_apply]
  ext i; fin_cases i <;> simp [circL_apply] <;> ring_nf <;> simp

/-! ## 8-IX with unequal caps -/

theorem c12a_image {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0) : FillsSpace (gE h '' c12a) := by
  refine fillsSpace_image_of_conj q12aFam ![isoR q12aM0 q12aM0_ortho (gE h (q12aG0 0)), isoR q12aM1 q12aM1_ortho (gE h (q12aG1 0))]
    q12aB (gE h) c12a_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj _ q12aM0 q12aM0_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, q12aM0, gE_apply])
  · exact isoR_conj _ q12aM1 q12aM1_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, q12aM1, gE_apply] <;> ring)

/-- **8-IX (unequal caps): every image under `x ↦ a x` times an invertible map of the `(y, z)`-plane fills space** -/
theorem goldberg8IXa_image {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0) : FillsSpace (gE h '' goldberg8IXa) :=
  fillsSpace_half_frame (gE h).toLinearEquiv (P := c12a) (c12a_image h) isCompact_c12a convex_c12a q12aSX.toAffineEquiv q12aSX
    (fun z => by ext i; fin_cases i <;> simp [q12aSX_apply, gE_apply])
    (image_eq_of_invol q12aSX_q12aSX q12aSX_c12a) q12aSX_q12aSX (n := !₂[1, 0, 0])
    (ne_zero_of_coord 0 (by simp)) 0 (by intro z; rw [AffineIsometryEquiv.coe_toAffineEquiv, q12aSX_apply]; simp [inner3])

/-! ## 8-XX, 8-XXI, 8-XXI-1: scale and stretch along the axis -/

theorem trap12V_image {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : FillsSpace (dE ha hc '' trap12V) := by
  refine fillsSpace_image_of_conj trapFam ![isoR trapM0 trapM0_ortho (dE ha hc (trapG0 0)), isoR trapM1 trapM1_ortho (dE ha hc (trapG1 0)),
    isoR trapM2 trapM2_ortho (dE ha hc (trapG2 0)), isoR trapM3 trapM3_ortho (dE ha hc (trapG3 0))] trapB (dE ha hc) trap12V_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj _ trapM0 trapM0_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, trapM0, dE_apply])
  · exact isoR_conj _ trapM1 trapM1_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, trapM1, dE_apply])
  · exact isoR_conj _ trapM2 trapM2_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, trapM2, dE_apply])
  · exact isoR_conj _ trapM3 trapM3_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, trapM3, dE_apply])

/-- **8-XX: every image under `diag(a, a, c)` fills space** -/
theorem goldberg8XX_image {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : FillsSpace (dE ha hc '' goldberg8XX) :=
  fillsSpace_half_frame (dE ha hc).toLinearEquiv (P := trap12V) (trap12V_image ha hc) isCompact_trap12V convex_trap12V
    trapSigX.toAffineEquiv trapSigX (fun z => by ext i; fin_cases i <;> simp [trapSigX_apply, dE_apply])
    (image_eq_of_invol trapSigX_trapSigX trapSigX_trap12V) trapSigX_trapSigX (n := !₂[1, 0, 0])
    (ne_zero_of_coord 0 (by simp)) 0 (by intro z; rw [AffineIsometryEquiv.coe_toAffineEquiv, trapSigX_apply]; simp [inner3])

/-- **8-XXI: every image under `diag(a, a, c)` fills space** -/
theorem goldberg8XXI_image {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : FillsSpace (dE ha hc '' goldberg8XXI) := by
  refine fillsSpace_image_of_conj jnFam ![isoR jnM0 jnM0_ortho (dE ha hc (jnG0 0)), isoR jnM1 jnM1_ortho (dE ha hc (jnG1 0)),
    isoR jnM2 jnM2_ortho (dE ha hc (jnG2 0)), isoR jnM3 jnM3_ortho (dE ha hc (jnG3 0)), isoR jnM4 jnM4_ortho (dE ha hc (jnG4 0)),
    isoR jnM5 jnM5_ortho (dE ha hc (jnG5 0)), isoR jnM6 jnM6_ortho (dE ha hc (jnG6 0)), isoR jnM7 jnM7_ortho (dE ha hc (jnG7 0))]
    jnB (dE ha hc) jnCell_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj _ jnM0 jnM0_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM0, dE_apply])
  · exact isoR_conj _ jnM1 jnM1_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM1, dE_apply])
  · exact isoR_conj _ jnM2 jnM2_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM2, dE_apply])
  · exact isoR_conj _ jnM3 jnM3_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM3, dE_apply])
  · exact isoR_conj _ jnM4 jnM4_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM4, dE_apply])
  · exact isoR_conj _ jnM5 jnM5_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM5, dE_apply])
  · exact isoR_conj _ jnM6 jnM6_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM6, dE_apply])
  · exact isoR_conj _ jnM7 jnM7_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jnM7, dE_apply])

/-- **8-XXI-1: every image under `diag(a, a, c)` fills space** -/
theorem goldberg8XXI1_image {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : FillsSpace (dE ha hc '' goldberg8XXI1) := by
  refine fillsSpace_image_of_conj jniFam ![isoR jniM0 jniM0_ortho (dE ha hc (jniG0 0)), isoR jniM1 jniM1_ortho (dE ha hc (jniG1 0)),
    isoR jniM2 jniM2_ortho (dE ha hc (jniG2 0)), isoR jniM3 jniM3_ortho (dE ha hc (jniG3 0)), isoR jniM4 jniM4_ortho (dE ha hc (jniG4 0)),
    isoR jniM5 jniM5_ortho (dE ha hc (jniG5 0)), isoR jniM6 jniM6_ortho (dE ha hc (jniG6 0)), isoR jniM7 jniM7_ortho (dE ha hc (jniG7 0))]
    jniB (dE ha hc) jniCell_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj _ jniM0 jniM0_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM0, dE_apply])
  · exact isoR_conj _ jniM1 jniM1_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM1, dE_apply])
  · exact isoR_conj _ jniM2 jniM2_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM2, dE_apply])
  · exact isoR_conj _ jniM3 jniM3_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM3, dE_apply])
  · exact isoR_conj _ jniM4 jniM4_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM4, dE_apply])
  · exact isoR_conj _ jniM5 jniM5_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM5, dE_apply])
  · exact isoR_conj _ jniM6 jniM6_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM6, dE_apply])
  · exact isoR_conj _ jniM7 jniM7_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, jniM7, dE_apply])

/-! ## 13-III and 8-XIV: scale and stretch along the axis, through the triangular frame -/

theorem c13_image {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : FillsSpace (dE ha hc '' goldberg13III) := by
  refine fillsSpace_image_of_conj q13RFam ![isoR q13RM0 q13RM0_ortho (dE ha hc (q13R0 0)), isoR q13RM1 q13RM1_ortho (dE ha hc (q13R1 0))]
    (fun i => hexF (q13B i)) (dE ha hc) c13_isTiling ?_
  intro k z
  fin_cases k
  · exact isoR_conj _ q13RM0 q13RM0_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, q13RM0, dE_apply])
  · exact isoR_conj _ q13RM1 q13RM1_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, q13RM1, dE_apply])

/-- **8-XIV: every image under `diag(a, a, c)` fills space** (the cover of 13-III by the three turns, in the frame) -/
theorem goldberg8XIV_image {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : FillsSpace (dE ha hc '' goldberg8XIV) := by
  have hQ : FillsSpace ((hexF.trans (dE ha hc).toLinearEquiv) '' c13) := by
    have h := c13_image ha hc
    rw [goldberg13III, Set.image_image] at h
    exact h
  have h := fillsSpace_frame_inter_of_cover (hexF.trans (dE ha hc).toLinearEquiv) hQ isCompact_c13 convex_c13
    isClosed_t13cone convex_t13cone t13tau' t13tau (fun j z => by
      have e := t13_conj j z
      simp only [LinearEquiv.trans_apply, ContinuousLinearEquiv.coe_toLinearEquiv]
      rw [← e]
      fin_cases j <;> (ext i; fin_cases i <;> simp [t13tau, isoR_coord, t13I, t13S1, t13S2, dE_apply] <;> ring))
    t13_sub t13_cover t13_disj
  rw [goldberg8XIV, Set.image_image]
  exact h

/-! ## 8-VI: scale and stretch along the 3-fold axis -/

/-- **8-VI: every image under `s I + k u uᵀ` (`u = (1, 1, -1)`) fills space** -/
theorem goldberg8VI_image {s k : ℝ} (h : s * s * (s + 3 * k) ≠ 0) : FillsSpace (uE h '' goldberg8VI) := by
  refine fillsSpace_image_of_conj gbFam ![isoR gbM0 gbM0_ortho (uE h (gbG0 0)), isoR gbM1 gbM1_ortho (uE h (gbG1 0)),
    isoR gbM2 gbM2_ortho (uE h (gbG2 0)), isoR gbM3 gbM3_ortho (uE h (gbG3 0)), isoR gbM4 gbM4_ortho (uE h (gbG4 0)),
    isoR gbM5 gbM5_ortho (uE h (gbG5 0))] gbB (uE h) gable_isTiling ?_
  intro j z
  fin_cases j
  · exact isoR_conj _ gbM0 gbM0_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, gbM0, uE_apply] <;> ring)
  · exact isoR_conj _ gbM1 gbM1_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, gbM1, uE_apply] <;> ring)
  · exact isoR_conj _ gbM2 gbM2_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, gbM2, uE_apply] <;> ring)
  · exact isoR_conj _ gbM3 gbM3_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, gbM3, uE_apply] <;> ring)
  · exact isoR_conj _ gbM4 gbM4_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, gbM4, uE_apply] <;> ring)
  · exact isoR_conj _ gbM5 gbM5_ortho _ z (fun w => by ext i; fin_cases i <;> simp [matL_apply, gbM5, uE_apply] <;> ring)

end GoldbergRevisited
