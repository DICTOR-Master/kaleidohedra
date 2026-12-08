module

public import KeyedStackings.MetalSites

@[expose] public section

/-!
# Keyed close-packed cells force the stackings (assuming the per-face data checks `MetalChecks`)
-/

namespace KeyedStackings

open Matrix

variable {ι : Type*} {τ : ι → Cell} {M : ι → Motion}

theorem sits_base (hτ : ∀ i, τ i = rd ∨ τ i = trd) (i0 : ι) : ∃ w0, Sits τ M (M i0) i0 ⟨0, 0, 0⟩ w0 := by
  rcases hτ i0 with h | h
  · refine ⟨(2, 1), by decide, by rw [h]; decide, idM, by decide, fun y => ?_⟩
    rw [zero_toE, zero_add, idM_toFun, show Kw (2, 1) = idM by decide, idM_toFun]
  · refine ⟨(1, 1), by decide, by rw [h]; decide, idM, by decide, fun y => ?_⟩
    rw [zero_toE, zero_add, idM_toFun, show Kw (1, 1) = idM by decide, idM_toFun]

theorem exists_up {w : Win} (hw : w ∈ windows) : ∃ δ ∈ nnList w, δ.z = 24 := by
  simp only [windows, List.mem_cons, List.not_mem_nil, or_false] at hw
  rcases hw with rfl | rfl | rfl | rfl
  · exact ⟨⟨12, 4, 24⟩, by decide, rfl⟩
  · exact ⟨⟨0, 8, 24⟩, by decide, rfl⟩
  · exact ⟨⟨12, 4, 24⟩, by decide, rfl⟩
  · exact ⟨⟨0, 8, 24⟩, by decide, rfl⟩

theorem exists_down {w : Win} (hw : w ∈ windows) : ∃ δ ∈ nnList w, δ.z = -24 := by
  simp only [windows, List.mem_cons, List.not_mem_nil, or_false] at hw
  rcases hw with rfl | rfl | rfl | rfl
  · exact ⟨⟨0, 8, -24⟩, by decide, rfl⟩
  · exact ⟨⟨12, 4, -24⟩, by decide, rfl⟩
  · exact ⟨⟨12, 4, -24⟩, by decide, rfl⟩
  · exact ⟨⟨0, 8, -24⟩, by decide, rfl⟩

theorem step_up (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks) {Ψ : Motion}
    {j : ι} {x : V3} {w : Win} {p : ZMod 3} {k : ℤ} (hs : Sits τ M Ψ j x w) (hx : IsAt x p k) :
    ∃ j' x' w', Sits τ M Ψ j' x' w' ∧ IsAt x' (p + w.2) (k + 1) := by
  obtain ⟨δ, hδ, hz⟩ := exists_up hs.1
  obtain ⟨j', hj'⟩ := step hP hτ hC hs hδ
  rcases nn_isAt hs.1 hδ hx with ⟨h, -⟩ | ⟨-, h⟩ | ⟨h, -⟩
  · rw [hz] at h; norm_num at h
  · exact ⟨j', _, _, hj', h⟩
  · rw [hz] at h; norm_num at h

theorem step_down (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks) {Ψ : Motion}
    {j : ι} {x : V3} {w : Win} {p : ZMod 3} {k : ℤ} (hs : Sits τ M Ψ j x w) (hx : IsAt x p k) :
    ∃ j' x' w', Sits τ M Ψ j' x' w' ∧ IsAt x' (p + w.1) (k + -1) := by
  obtain ⟨δ, hδ, hz⟩ := exists_down hs.1
  obtain ⟨j', hj'⟩ := step hP hτ hC hs hδ
  rcases nn_isAt hs.1 hδ hx with ⟨h, -⟩ | ⟨h, -⟩ | ⟨-, h⟩
  · rw [hz] at h; norm_num at h
  · rw [hz] at h; norm_num at h
  · exact ⟨j', _, _, hj', h⟩

theorem exists_layer (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks) {Ψ : Motion}
    {i0 : ι} {w0 : Win} (h0 : Sits τ M Ψ i0 ⟨0, 0, 0⟩ w0) (k : ℤ) :
    ∃ j x w p, Sits τ M Ψ j x w ∧ IsAt x p k := by
  induction k using Int.induction_on with
  | zero => exact ⟨i0, _, w0, 0, h0, 0, 0, 0, by simp, by rw [V3.ext_iff']; simp⟩
  | succ k ih =>
    obtain ⟨j, x, w, p, hs, hx⟩ := ih
    obtain ⟨j', x', w', h1, h2⟩ := step_up hP hτ hC hs hx
    exact ⟨j', x', w', _, h1, h2⟩
  | pred k ih =>
    obtain ⟨j, x, w, p, hs, hx⟩ := ih
    obtain ⟨j', x', w', h1, h2⟩ := step_down hP hτ hC hs hx
    exact ⟨j', x', w', _, h1, by rwa [show -(k : ℤ) - 1 = -k + -1 by ring]⟩

theorem gR_expand (v u : E3) : gR (v - u) (v - u) = gR v v - 2 * gR u v + gR u u := by
  simp only [gR, Pi.sub_apply]; ring

/-- the canonical cell of a site, moved to the site, is the cell of the site among the sites within distance one -/
theorem cell_eq_localCell {P : ℤ → ZMod 3} {W : ℤ → Win} (k m n : ℤ) (hw : W k ∈ windows)
    (hup : P (k + 1) = P k + (W k).2) (hdn : P (k + -1) = P k + (W k).1) :
    (fun v => (metalSite P k m n).toE + (Kw (W k)).toFun v) '' (cellOf (wType (W k))).set =
      localCell (metalSites P) 1 (metalSite P k m n).toE := by
  set s := metalSite P k m n with hs
  set w := W k
  have hKt := (kw_facts hw).2.1
  ext x; constructor
  · rintro ⟨v, hv, rfl⟩ s' ⟨k', m', n', rfl⟩ hd
    obtain ⟨d, hd_def⟩ : ∃ d, d = (metalSite P k' m' n').sub s := ⟨_, rfl⟩
    have hdE : (metalSite P k' m' n').toE - s.toE = d.toE := by rw [hd_def, V3.toE_sub]
    rw [hdE, gR_toE] at hd
    have hdg : d.g d ≤ 1728 := by
      have : ((d.g d : ℤ) : ℝ) ≤ 1728 := by linarith
      exact_mod_cast this
    have hdx : d.x = 24 * (m' - m) + 12 * (n' - n) + 12 * (((P k').val : ℤ) - (P k).val) := by
      rw [hd_def]; simp only [hs, V3.sub, metalSite]; ring
    have hdy : d.y = 12 * (n' - n) + 4 * (((P k').val : ℤ) - (P k).val) := by
      rw [hd_def]; simp only [hs, V3.sub, metalSite]; ring
    have hdz : d.z = 24 * (k' - k) := by rw [hd_def]; simp only [hs, V3.sub, metalSite]; ring
    have hcast : ∀ j, ((((P j).val : ℤ)) : ZMod 3) = P j := fun j => by simp
    have hcong : (12 : ℤ) ∣ d.y - 4 * rhoOf w d ∧ (24 : ℤ) ∣ d.x - 3 * d.y := by
      refine ⟨?_, ⟨m' - m - (n' - n), by rw [hdx, hdy]; ring⟩⟩
      simp only [V3.g] at hdg
      have bk : -1 ≤ k' - k ∧ k' - k ≤ 1 := by
        constructor <;> nlinarith [sq_nonneg d.x, sq_nonneg d.y, sq_nonneg (k' - k)]
      have key : (3 : ℤ) ∣ ((P k').val : ℤ) - (P k).val - rhoOf w d := by
        apply (ZMod.intCast_zmod_eq_zero_iff_dvd _ 3).mp
        rw [Int.cast_sub, Int.cast_sub, hcast, hcast, rho_cast, hdz]
        have hk : k' = k ∨ k' = k + 1 ∨ k' = k + -1 := by omega
        rcases hk with rfl | rfl | rfl
        · simp
        · rw [if_neg (by norm_num), if_pos (by norm_num), hup]; ring
        · rw [if_neg (by norm_num), if_neg (by norm_num), hdn]; ring
      obtain ⟨c, hc⟩ := key
      exact ⟨n' - n + c, by rw [hdy]; linarith⟩
    obtain ⟨dx, dy, dz⟩ := d
    simp only [V3.g] at hdg
    simp only at hdx hdy hdz hcong
    have bx : -24 ≤ dx ∧ dx ≤ 24 := by constructor <;> nlinarith [sq_nonneg dy, sq_nonneg dz]
    have by' : -13 ≤ dy ∧ dy ≤ 13 := by constructor <;> nlinarith [sq_nonneg dx, sq_nonneg dz]
    have bk : -1 ≤ k' - k ∧ k' - k ≤ 1 := by
      constructor <;> nlinarith [sq_nonneg dx, sq_nonneg dy, sq_nonneg (k' - k)]
    have hbox := boxOK_true
    simp only [boxOK, List.all_eq_true, List.mem_range, List.mem_cons, List.not_mem_nil, or_false,
      Bool.or_eq_true, decide_eq_true_eq, Bool.not_eq_true', Bool.and_eq_false_iff, decide_eq_false_iff_not,
      beq_iff_eq, List.contains_iff_mem] at hbox
    have hdz' : dz = -24 ∨ dz = 0 ∨ dz = 24 := by omega
    have := hbox w hw (dx + 24).toNat (by omega) (dy + 13).toNat (by omega) dz hdz'
    have hxn : ((dx + 24).toNat : ℤ) - 24 = dx := by have := bx.1; omega
    have hyn : ((dy + 13).toNat : ℤ) - 13 = dy := by have := by'.1; omega
    simp only [hxn, hyn] at this
    have hnn : (⟨dx, dy, dz⟩ : V3) = ⟨0, 0, 0⟩ ∨ (⟨dx, dy, dz⟩ : V3) ∈ nnList w := by
      rcases this with ((h | h) | h) | h
      · exact absurd h (by simp only [V3.g]; omega)
      · rcases h with h | h
        · exact absurd hcong.1 h
        · exact absurd hcong.2 h
      · exact Or.inl h
      · exact Or.inr h
    have hs' : (metalSite P k' m' n').toE = s.toE + (⟨dx, dy, dz⟩ : V3).toE := by rw [← hdE]; abel
    rw [hs']
    rcases hnn with h0 | hnn
    · rw [h0, zero_toE, add_zero]
    · obtain ⟨f, hf, hfd⟩ := cover_id hw hnn
      have e1 : s.toE + (Kw w).toFun v - s.toE = (Kw w).toFun v := by abel
      have e2 : s.toE + (Kw w).toFun v - (s.toE + (⟨dx, dy, dz⟩ : V3).toE) = (Kw w).toFun (v - f.nu.toE) := by
        rw [RMotion.toFun_sub_of_t _ hKt, hfd]; abel
      rw [e1, e2, kw_gR hw, kw_gR hw, gR_expand]
      have := hv f hf
      rw [gR_comm f.nu.toE v] at this ⊢
      linarith
  · intro hx
    refine ⟨(Kw w).toFun (x - s.toE), ?_, ?_⟩
    swap
    · show s.toE + (Kw w).toFun ((Kw w).toFun (x - s.toE)) = x
      rw [kw_invol hw]; abel
    intro φ hφ
    obtain ⟨hKν, hδ⟩ := kw_nu hw hφ
    set δ := (Kw w).ap φ.nu
    have hsite : (s.add δ).toE ∈ metalSites P := by
      rcases nn_isAt hw hδ (isAt_site P k m n) with ⟨-, h⟩ | ⟨-, h⟩ | ⟨-, h⟩
      · obtain ⟨m', n', e⟩ := isAt_eq_site h; exact ⟨k, m', n', by rw [e]⟩
      · rw [← hup] at h; obtain ⟨m', n', e⟩ := isAt_eq_site h; exact ⟨k + 1, m', n', by rw [e]⟩
      · rw [← hdn] at h; obtain ⟨m', n', e⟩ := isAt_eq_site h; exact ⟨k + -1, m', n', by rw [e]⟩
    have hδ1 : gR ((s.add δ).toE - s.toE) ((s.add δ).toE - s.toE) ≤ 1 := by
      rw [V3.toE_add, add_sub_cancel_left, ← hKν, kw_gR hw, unitOK_spec hφ]
    have := hx _ hsite hδ1
    set v := (Kw w).toFun (x - s.toE)
    have h3 : gR (x - s.toE) (x - s.toE) = gR v v := by
      conv_lhs => rw [← kw_invol hw (x - s.toE)]
      rw [kw_gR hw]
    have h4 : gR (x - (s.add δ).toE) (x - (s.add δ).toE) = gR (v - φ.nu.toE) (v - φ.nu.toE) := by
      have e2 : x - (s.add δ).toE = (Kw w).toFun (v - φ.nu.toE) := by
        rw [RMotion.toFun_sub_of_t _ hKt, kw_invol hw, hKν, V3.toE_add]; abel
      rw [e2, kw_gR hw]
    rw [h3, h4, gR_expand] at this
    linarith

/-- the set of a sitting copy -/
theorem sits_set {Ψ : Motion} {i : ι} {x : V3} {w : Win} (hs : Sits τ M Ψ i x w) :
    M i '' (τ i).set = Ψ '' ((fun v => x.toE + (Kw w).toFun v) '' (cellOf (wType w)).set) := by
  obtain ⟨hw, hτi, σ, hσ, hM⟩ := hs
  ext z; constructor
  · rintro ⟨y, hy, rfl⟩
    refine ⟨x.toE + (Kw w).toFun (σ.toFun y), ⟨σ.toFun y, ?_, rfl⟩, (hM y).symm⟩
    rw [hτi] at hy; exact sym_set hσ hy
  · rintro ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    rw [← sym_image_set hσ] at hv
    obtain ⟨y, hy, rfl⟩ := hv
    exact ⟨y, by rw [hτi]; exact hy, hM y⟩

/-- **The close-packed stackings are forced** (assuming the per-face data checks). -/
theorem metal_main (hP : KeyedPacking τ M) (hτ : ∀ i, τ i = rd ∨ τ i = trd) (hC : MetalChecks) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ k m n, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE ∧
        (τ i = trd ↔ letter a k = true)) ∧
      ∀ k m n, ∃! i, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE := by
  obtain ⟨w0, h0⟩ := sits_base (M := M) hτ i0
  set Ψ := M i0
  choose J X W P hS hA using exists_layer hP hτ hC h0
  have hWin : ∀ k, W k ∈ windows := fun k => (hS k).1
  have hup : ∀ k, P (k + 1) = P k + (W k).2 := by
    intro k
    obtain ⟨j', x', w', h1, h2⟩ := step_up hP hτ hC (hS k) (hA k)
    exact ((layer_unique hP hτ hC h1 h2 (hS (k + 1)) (hA (k + 1))).1).symm
  have hdn : ∀ k, P (k + -1) = P k + (W k).1 := by
    intro k
    obtain ⟨j', x', w', h1, h2⟩ := step_down hP hτ hC (hS k) (hA k)
    exact ((layer_unique hP hτ hC h1 h2 (hS (k + -1)) (hA (k + -1))).1).symm
  have hstack : IsStacking P := by
    intro k h
    rw [hup, add_eq_left] at h
    exact (windows_ne (hWin k)).2 h
  have hlet : ∀ k, wType (W k) = letter P k := by
    intro k
    have h1 := hup k
    have h2 := hdn k
    rw [show k + -1 = k - 1 by ring] at h2
    simp only [wType, letter, h1, h2, add_right_inj]
  have hsite : ∀ k m n, ∃ i, Sits τ M Ψ i (metalSite P k m n) (W k) := by
    intro k m n
    obtain ⟨M', N', e⟩ := isAt_lat (hA k) m n
    obtain ⟨i, hi⟩ := sits_inplane hP hτ hC (hS k) M' N'
    exact ⟨i, by rw [← e]; exact hi⟩
  have hall : ∀ j, ∃ k m n, Sits τ M Ψ j (metalSite P k m n) (W k) := by
    intro j
    set z := Ψ.inverse (M j 0)
    obtain ⟨k, m, n, hd⟩ := near_site P z
    set s := metalSite P k m n
    obtain ⟨i, hi⟩ := hsite k m n
    set Q : E3 := (1 / 2 : ℝ) • (z + s.toE)
    have hQs : Q - s.toE = (1 / 2 : ℝ) • (z - s.toE) := by
      simp only [Q, smul_add, smul_sub]; module
    have hQz : Q - z = (1 / 2 : ℝ) • (s.toE - z) := by simp only [Q]; module
    have hsmall : gR (Q - s.toE) (Q - s.toE) < 1 / 4 := by
      rw [hQs, gR_smul_left, gR_smul_right]; nlinarith
    -- inside the copy at the site
    have hin1 : Ψ Q ∈ interior (M i '' (τ i).set) := by
      have hv := ball_strict (wType (W k)) (v := (Kw (W k)).toFun (Q - s.toE)) (by rwa [kw_gR (hWin k)])
      have := sits_interior hi hv
      rwa [kw_invol (hWin k), add_sub_cancel] at this
    -- inside copy j
    have hin2 : Ψ Q ∈ interior (M j '' (τ j).set) := by
      set u := (M j).inverse (Ψ Q)
      have hu : M j u = Ψ Q := (M j).apply_inv_apply _
      have hz : M j 0 = Ψ z := (Ψ.apply_inv_apply _).symm
      have hgu : gR u u < 1 / 4 := by
        have := (M j).gR_sub u 0
        rw [hu, hz, Ψ.gR_sub, sub_zero, hQz, gR_smul_left, gR_smul_right] at this
        rw [← this]
        have : gR (s.toE - z) (s.toE - z) = gR (z - s.toE) (z - s.toE) := by
          rw [← neg_sub, gR_comm]; simp only [gR, Pi.neg_apply]; ring
        rw [this]; nlinarith
      have hstr : u ∈ (τ j).strict := by
        rw [← cellOf_trd _ (hτ j)]; exact ball_strict _ hgu
      rw [← hu]
      exact (M j).image_strict_subset _ ⟨u, hstr, rfl⟩
    have := same_of_interior hP hin1 hin2
    subst this
    exact ⟨k, m, n, hi⟩
  have hset : ∀ i k m n, Sits τ M Ψ i (metalSite P k m n) (W k) →
      M i '' (τ i).set = Ψ '' localCell (metalSites P) 1 (metalSite P k m n).toE := by
    intro i k m n hi
    rw [sits_set hi, cell_eq_localCell k m n (hWin k) (hup k) (hdn k)]
  refine ⟨Ψ, P, hstack, fun i => ?_, fun k m n => ?_⟩
  · obtain ⟨k, m, n, hi⟩ := hall i
    refine ⟨k, m, n, hset i k m n hi, ?_⟩
    rw [hi.2.1, hlet]
    cases letter P k <;> simp [cellOf, rd_ne_trd]
  · obtain ⟨i, hi⟩ := hsite k m n
    refine ⟨i, hset i k m n hi, fun j hj => ?_⟩
    have h1 := sits_atom_interior hi
    rw [hset i k m n hi, ← hj] at h1
    exact same_of_interior hP h1 (sits_atom_interior hi)

end KeyedStackings
