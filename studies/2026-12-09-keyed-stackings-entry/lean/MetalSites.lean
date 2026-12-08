module

public import KeyedStackings.MetalLayers

@[expose] public section

/-!
# Sites of a close-packed stacking: positions, the nearest site, the ball inside a cell, the cell of a site
-/

namespace KeyedStackings

open Matrix

theorem nnOK_true : nnOK = true := by decide +kernel
theorem boxOK_true : boxOK = true := by decide +kernel

theorem windows_ne {w : Win} (hw : w ∈ windows) : w.1 ≠ 0 ∧ w.2 ≠ 0 := by
  simp only [windows, List.mem_cons, List.not_mem_nil, or_false] at hw
  rcases hw with rfl | rfl | rfl | rfl <;> decide

theorem isAt_shift {x δ : V3} {p : ZMod 3} {k ρ : ℤ} (hx : IsAt x p k) (h1 : (12 : ℤ) ∣ δ.y - 4 * ρ)
    (h2 : (24 : ℤ) ∣ δ.x - 3 * δ.y) (K : ℤ) (h3 : δ.z = 24 * K) : IsAt (x.add δ) (p + ρ) (k + K) := by
  obtain ⟨m, n, r, hr, rfl⟩ := hx
  obtain ⟨N, hN⟩ := h1
  obtain ⟨c, hc⟩ := h2
  refine ⟨m + c + N, n + N, r + ρ, by push_cast; rw [hr], ?_⟩
  rw [V3.ext_iff']; simp only [V3.add]
  refine ⟨by linarith, by linarith, by linarith⟩

theorem rho_cast (w : Win) (δ : V3) :
    ((rhoOf w δ : ℤ) : ZMod 3) = if δ.z = 0 then 0 else if 0 < δ.z then w.2 else w.1 := by
  unfold rhoOf; split_ifs <;> simp

/-- a neighbour moves a site of layer `k` over `p` to a site of layer `k`, `k + 1` or `k - 1` -/
theorem nn_isAt {w : Win} (hw : w ∈ windows) {δ : V3} (hδ : δ ∈ nnList w) {x : V3} {p : ZMod 3} {k : ℤ}
    (hx : IsAt x p k) :
    (δ.z = 0 ∧ IsAt (x.add δ) p k) ∨ (δ.z = 24 ∧ IsAt (x.add δ) (p + w.2) (k + 1)) ∨
      (δ.z = -24 ∧ IsAt (x.add δ) (p + w.1) (k + -1)) := by
  have h := nnOK_true
  simp only [nnOK, List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq, Bool.or_eq_true, beq_iff_eq] at h
  obtain ⟨⟨h1, h2⟩, h3⟩ := (h w hw).1 δ hδ
  rcases h3 with (h3 | h3) | h3
  · left; refine ⟨h3, ?_⟩
    have := isAt_shift hx h1 h2 0 (by rw [h3]; ring)
    rwa [rho_cast, if_pos h3, add_zero, add_zero] at this
  · right; left; refine ⟨h3, ?_⟩
    have := isAt_shift hx h1 h2 1 (by rw [h3]; ring)
    rwa [rho_cast, if_neg (by rw [h3]; norm_num), if_pos (by rw [h3]; norm_num)] at this
  · right; right; refine ⟨h3, ?_⟩
    have := isAt_shift hx h1 h2 (-1) (by rw [h3]; ring)
    rwa [rho_cast, if_neg (by rw [h3]; norm_num), if_neg (by rw [h3]; norm_num)] at this

theorem isAt_site (a : ℤ → ZMod 3) (k m n : ℤ) : IsAt (metalSite a k m n) (a k) k :=
  ⟨m, n, (a k).val, by simp, rfl⟩

/-- a point at a site of layer `k` over `a k` is one of the sites `metalSite a k m n`, and every such site is the
point moved by a lattice vector -/
theorem isAt_lat {a : ℤ → ZMod 3} {x : V3} {k : ℤ} (hx : IsAt x (a k) k) (m n : ℤ) :
    ∃ M N, x.add (lat M N) = metalSite a k m n := by
  obtain ⟨m0, n0, r, hr, rfl⟩ := hx
  obtain ⟨t, ht⟩ : ∃ t, ((a k).val : ℤ) = r + 3 * t := by
    have h3 : (3 : ℤ) ∣ ((a k).val : ℤ) - r := by
      have : ((((a k).val : ℤ) - r : ℤ) : ZMod 3) = 0 := by push_cast; rw [hr]; simp
      exact (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp this
    obtain ⟨t, ht⟩ := h3
    exact ⟨t, by linarith⟩
  refine ⟨m + t - m0, n + t - n0, ?_⟩
  rw [V3.ext_iff']; simp only [V3.add, lat, metalSite]
  refine ⟨by rw [ht]; ring, by rw [ht]; ring, by ring⟩

theorem isAt_eq_site {a : ℤ → ZMod 3} {x : V3} {k : ℤ} (hx : IsAt x (a k) k) : ∃ m n, x = metalSite a k m n := by
  obtain ⟨m0, n0, r, hr, rfl⟩ := hx
  obtain ⟨M, N, h⟩ := isAt_lat ⟨m0, n0, r, hr, rfl⟩ 0 0
  obtain ⟨t, ht⟩ : ∃ t, ((a k).val : ℤ) = r + 3 * t := by
    have h3 : (3 : ℤ) ∣ ((a k).val : ℤ) - r := by
      have : ((((a k).val : ℤ) - r : ℤ) : ZMod 3) = 0 := by push_cast; rw [hr]; simp
      exact (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp this
    obtain ⟨t, ht⟩ := h3
    exact ⟨t, by linarith⟩
  refine ⟨m0 - t, n0 - t, ?_⟩
  rw [V3.ext_iff']; simp only [metalSite]
  refine ⟨by rw [ht]; ring, by rw [ht]; ring, by first | trivial | rfl | ring⟩

/-- the Cauchy–Schwarz inequality for the metric of the frame -/
theorem gR_cs (u v : E3) : gR u v ^ 2 ≤ gR u u * gR v v := by
  have : gR u u * gR v v - gR u v ^ 2 = 3 * (u 0 * v 1 - u 1 * v 0) ^ 2 + 2 / 3 * (u 0 * v 2 - u 2 * v 0) ^ 2 +
      2 * (u 1 * v 2 - u 2 * v 1) ^ 2 := by simp only [gR]; ring
  nlinarith [sq_nonneg (u 0 * v 1 - u 1 * v 0), sq_nonneg (u 0 * v 2 - u 2 * v 0), sq_nonneg (u 1 * v 2 - u 2 * v 1)]

theorem unitOK_spec {b : Bool} {φ : Face} (hφ : φ ∈ (cellOf b).faces) : gR φ.nu.toE φ.nu.toE = 1 := by
  have h := unitOK_true
  simp only [unitOK, List.all_eq_true, List.mem_cons, List.not_mem_nil, or_false, beq_iff_eq] at h
  have := h b (by cases b <;> simp) φ hφ
  rw [gR_toE, this]; norm_num

/-- the open ball of radius `1/2` about the atom lies in the open cell -/
theorem ball_strict (b : Bool) {v : E3} (hv : gR v v < 1 / 4) : v ∈ (cellOf b).strict := by
  intro φ hφ
  rw [unitOK_spec hφ]
  have hcs := gR_cs φ.nu.toE v
  rw [unitOK_spec hφ, one_mul] at hcs
  nlinarith [sq_nonneg (gR φ.nu.toE v - 1 / 2)]

theorem gR_nonneg (v : E3) : 0 ≤ gR v v := by
  simp only [gR]; nlinarith [sq_nonneg (v 0), sq_nonneg (v 1), sq_nonneg (v 2)]

/-- **The nearest site.** Every point of space is within distance less than one of a site of the stacking. -/
theorem near_site (a : ℤ → ZMod 3) (z : E3) :
    ∃ k m n : ℤ, gR (z - (metalSite a k m n).toE) (z - (metalSite a k m n).toE) < 1 := by
  set k := round (z 2)
  set p : ℝ := ((a k).val : ℝ)
  set n := round (2 * (z 1 - p / 6))
  set m := round (z 0 - n / 2 - p / 2)
  refine ⟨k, m, n, ?_⟩
  have e0 := abs_sub_round (z 0 - n / 2 - p / 2)
  have e1 := abs_sub_round (2 * (z 1 - p / 6))
  have e2 := abs_sub_round (z 2)
  rw [abs_le] at e0 e1 e2
  simp only [gR, metalSite, V3.toE, Pi.sub_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
    Matrix.head_cons, Matrix.tail_cons]
  push_cast
  have h0 : (z 0 - (24 * (m : ℝ) + 12 * n + 12 * p) / 24) ^ 2 ≤ 1 / 4 := by
    have : z 0 - (24 * (m : ℝ) + 12 * n + 12 * p) / 24 = z 0 - n / 2 - p / 2 - m := by ring
    rw [this]; nlinarith [e0.1, e0.2]
  have h1 : 3 * (z 1 - (12 * (n : ℝ) + 4 * p) / 24) ^ 2 ≤ 3 / 16 := by
    have : z 1 - (12 * (n : ℝ) + 4 * p) / 24 = (2 * (z 1 - p / 6) - n) / 2 := by ring
    rw [this]; nlinarith [e1.1, e1.2]
  have h2 : 2 / 3 * (z 2 - 24 * (k : ℝ) / 24) ^ 2 ≤ 1 / 6 := by
    have : z 2 - 24 * (k : ℝ) / 24 = z 2 - k := by ring
    rw [this]; nlinarith [e2.1, e2.2]
  nlinarith [h0, h1, h2]

/-- the canonical motions and the keyed symmetries are linear: `t = 0` -/
theorem RMotion.toFun_sub_of_t (p : RMotion) (ht : p.t = ⟨0, 0, 0⟩) (u v : E3) :
    p.toFun (u - v) = p.toFun u - p.toFun v := by
  simp only [RMotion.toFun, ht, zero_toE, add_zero, mulVec_sub, smul_sub]

theorem RMotion.toFun_add_of_t (p : RMotion) (ht : p.t = ⟨0, 0, 0⟩) (u v : E3) :
    p.toFun (u + v) = p.toFun u + p.toFun v := by
  simp only [RMotion.toFun, ht, zero_toE, add_zero, mulVec_add, smul_add]

theorem sym_set {b : Bool} {σ : RMotion} (hσ : σ ∈ symOf b) {v : E3} (hv : v ∈ (cellOf b).set) :
    σ.toFun v ∈ (cellOf b).set := by
  obtain ⟨hG, ht, ⟨σ', hσ', hsame⟩, -⟩ := sym_facts hσ
  obtain ⟨hG', -, -, hmap'⟩ := sym_facts hσ'
  intro φ hφ
  obtain ⟨φ'', hφ'', hm⟩ := hmap' φ hφ
  have e : σ.toFun φ''.nu.toE = φ.nu.toE := by
    rw [← (RMotion.maps_iff _ (isG_q hG') _ _).mp hm, sym_inv hσ hσ' hsame]
  rw [← e, RMotion.gR_toFun σ hG ht, RMotion.gR_toFun σ hG ht]
  exact hv φ'' hφ''

theorem sym_image_set {b : Bool} {σ : RMotion} (hσ : σ ∈ symOf b) : σ.toFun '' (cellOf b).set = (cellOf b).set := by
  obtain ⟨-, -, ⟨σ', hσ', hsame⟩, -⟩ := sym_facts hσ
  ext v; constructor
  · rintro ⟨u, hu, rfl⟩; exact sym_set hσ hu
  · intro hv; exact ⟨σ'.toFun v, sym_set hσ' hv, sym_inv hσ hσ' hsame v⟩

theorem kw_gR {w : Win} (hw : w ∈ windows) (u v : E3) : gR ((Kw w).toFun u) ((Kw w).toFun v) = gR u v :=
  RMotion.gR_toFun _ (kw_facts hw).1 (kw_facts hw).2.1 u v

theorem kw_nu {w : Win} (hw : w ∈ windows) {f : Face} (hf : f ∈ (cellOf (wType w)).faces) :
    (Kw w).toFun f.nu.toE = ((Kw w).ap f.nu).toE ∧ (Kw w).ap f.nu ∈ nnList w := by
  have h := nnOK_true
  simp only [nnOK, List.all_eq_true, Bool.and_eq_true, List.contains_iff_mem] at h
  obtain ⟨h1, h2⟩ := (h w hw).2 f hf
  exact ⟨(RMotion.maps_iff _ (isG_q (kw_facts hw).1) _ _).mp h1, h2⟩

theorem cover_id {w : Win} (hw : w ∈ windows) {δ : V3} (hδ : δ ∈ nnList w) :
    ∃ f ∈ (cellOf (wType w)).faces, (Kw w).toFun f.nu.toE = δ.toE := by
  have hcov := coverOK_true
  simp only [coverOK, List.all_eq_true, List.any_eq_true] at hcov
  have hid : idM ∈ symOf (wType w) := by cases wType w <;> decide
  obtain ⟨f, hf, hm⟩ := hcov w hw idM hid δ hδ
  refine ⟨f, hf, ?_⟩
  have hq : ((Kw w).comp idM).q ≠ 0 := by simp [RMotion.comp, (kw_facts hw).2.2.1, idM]
  rw [← (RMotion.maps_iff _ hq _ _).mp hm, RMotion.comp_toFun _ _ (by rw [(kw_facts hw).2.2.1]; exact one_ne_zero)
    (by decide), idM_toFun]

end KeyedStackings
