module

public import KeyedStackings.IceMain

@[expose] public section

/-!
# Keyed ice cells force the ice stackings: the stacking, the nearest atom, the cells
-/

namespace KeyedStackings

open Matrix

variable {ι : Type*} {τ : ι → Cell} {M : ι → Motion}

theorem gR_expandI (v u : E3) : gR (v - u) (v - u) = gR v v - 2 * gR u v + gR u u := by
  simp only [gR, Pi.sub_apply]; ring

/-- **The nearest atom.** -/
theorem exists_nearest_ice (P : ℤ → ZMod 3) (y : E3) :
    ∃ j m n up, ∀ j' m' n' up', gR (y - (iceSite P j m n up).toE) (y - (iceSite P j m n up).toE) ≤
      gR (y - (iceSite P j' m' n' up').toE) (y - (iceSite P j' m' n' up').toE) := by
  set f : V3 → ℝ := fun v => gR (y - v.toE) (y - v.toE)
  set S : Set V3 := {v | (∃ j m n up, v = iceSite P j m n up) ∧ f v ≤ 4}
  -- a site within distance one
  obtain ⟨k, m, n, hk⟩ := near_site P (y - ![0, 0, 3 / 4])
  have hs0 : f (iceSite P k m n true) < 1 := by
    have hv3 : (iceSite P k m n true).toE = ![0, 0, 3 / 4] + (metalSite P k m n).toE := by
      ext i; fin_cases i <;> simp [iceSite, metalSite, V3.toE] <;> ring
    have : y - (iceSite P k m n true).toE = y - ![0, 0, 3 / 4] - (metalSite P k m n).toE := by
      rw [hv3, sub_add_eq_sub_sub]
    simp only [f]; rw [this]; exact hk
  have hfin : S.Finite := by
    have hsub : S ⊆ (fun t : ℤ × ℤ × ℤ => (⟨t.1, t.2.1, t.2.2⟩ : V3)) ''
        (Set.Icc (⌊24 * y 0⌋ - 49) (⌈24 * y 0⌉ + 49) ×ˢ Set.Icc (⌊24 * y 1⌋ - 49) (⌈24 * y 1⌉ + 49) ×ˢ
          Set.Icc (⌊24 * y 2⌋ - 73) (⌈24 * y 2⌉ + 73)) := by
      rintro v ⟨-, hv⟩
      simp only [f, gR, V3.toE, Pi.sub_apply, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
        Matrix.head_cons, Matrix.tail_cons] at hv
      have h0 : (y 0 - v.x / 24) ^ 2 ≤ 4 := by nlinarith [sq_nonneg (y 1 - v.y / 24), sq_nonneg (y 2 - v.z / 24)]
      have h1 : (y 1 - v.y / 24) ^ 2 ≤ 4 := by nlinarith [sq_nonneg (y 0 - v.x / 24), sq_nonneg (y 2 - v.z / 24)]
      have h2 : (y 2 - v.z / 24) ^ 2 ≤ 9 := by nlinarith [sq_nonneg (y 0 - v.x / 24), sq_nonneg (y 1 - v.y / 24)]
      have a0 := (abs_le_of_sq_le_sq' (by nlinarith : (y 0 - v.x / 24) ^ 2 ≤ 2 ^ 2) (by norm_num))
      have a1 := (abs_le_of_sq_le_sq' (by nlinarith : (y 1 - v.y / 24) ^ 2 ≤ 2 ^ 2) (by norm_num))
      have a2 := (abs_le_of_sq_le_sq' (by nlinarith : (y 2 - v.z / 24) ^ 2 ≤ 3 ^ 2) (by norm_num))
      refine ⟨(v.x, v.y, v.z), ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩, rfl⟩
      all_goals first
        | (have := Int.floor_le (24 * y 0); have : ((⌊24 * y 0⌋ - 49 : ℤ) : ℝ) ≤ v.x := by push_cast; linarith
           exact_mod_cast this)
        | (have := Int.le_ceil (24 * y 0); have : (v.x : ℝ) ≤ ((⌈24 * y 0⌉ + 49 : ℤ) : ℝ) := by push_cast; linarith
           exact_mod_cast this)
        | (have := Int.floor_le (24 * y 1); have : ((⌊24 * y 1⌋ - 49 : ℤ) : ℝ) ≤ v.y := by push_cast; linarith
           exact_mod_cast this)
        | (have := Int.le_ceil (24 * y 1); have : (v.y : ℝ) ≤ ((⌈24 * y 1⌉ + 49 : ℤ) : ℝ) := by push_cast; linarith
           exact_mod_cast this)
        | (have := Int.floor_le (24 * y 2); have : ((⌊24 * y 2⌋ - 73 : ℤ) : ℝ) ≤ v.z := by push_cast; linarith
           exact_mod_cast this)
        | (have := Int.le_ceil (24 * y 2); have : (v.z : ℝ) ≤ ((⌈24 * y 2⌉ + 73 : ℤ) : ℝ) := by push_cast; linarith
           exact_mod_cast this)
    exact ((Set.finite_Icc _ _).prod ((Set.finite_Icc _ _).prod (Set.finite_Icc _ _))).image _ |>.subset hsub
  have hne : S.Nonempty := ⟨_, ⟨⟨k, m, n, true, rfl⟩, by linarith⟩⟩
  obtain ⟨v, ⟨⟨j, m', n', up, rfl⟩, hv4⟩, hmin⟩ := Set.exists_min_image S f hfin hne
  refine ⟨j, m', n', up, fun j' m'' n'' up' => ?_⟩
  by_cases h : f (iceSite P j' m'' n'' up') ≤ 4
  · exact hmin _ ⟨⟨j', m'', n'', up', rfl⟩, h⟩
  · have := hmin _ ⟨⟨k, m, n, true, rfl⟩, by linarith⟩
    simp only [f] at this h ⊢; linarith

theorem ikw_gR {w : IWin} (hw : w ∈ iceWins) (u v : E3) :
    gR ((iKw w).toFun u) ((iKw w).toFun v) = gR u v :=
  RMotion.gR_toFun _ (ikw_facts hw).1 (ikw_facts hw).2.1 u v

theorem ikw_sub {w : IWin} (hw : w ∈ iceWins) (u v : E3) :
    (iKw w).toFun (u - v) = (iKw w).toFun u - (iKw w).toFun v :=
  RMotion.toFun_sub_of_t _ (ikw_facts hw).2.1 u v

theorem iNbr_spec {w : IWin} (hw : w ∈ iceWins) {f : Face} (hf : f ∈ (iType w).faces) :
    (iKw w).toFun f.nu.toE = ((iKw w).ap f.nu).toE ∧ iSiteDiff w ((iKw w).ap f.nu) = true ∧
      gR f.nu.toE f.nu.toE ≤ 25 / 24 ∧ 0 < gR f.nu.toE f.nu.toE := by
  have h := iNbrOK_true
  simp only [iNbrOK, List.all_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h
  obtain ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ := h w hw f hf
  refine ⟨(RMotion.maps_iff _ (isG_q (ikw_facts hw).1) _ _).mp h1, h2, ?_, ?_⟩
  · rw [gR_toE]; have : ((f.nu.g f.nu : ℤ) : ℝ) ≤ 1800 := by exact_mod_cast h3
    linarith
  · rw [gR_toE]; have : (0 : ℝ) < ((f.nu.g f.nu : ℤ) : ℝ) := by exact_mod_cast h4
    positivity

/-- **The cell of an atom** is the cell of the atom among the atoms within squared distance `25/24`. -/
theorem cellI_eq_localCell (P : ℤ → ZMod 3) (j m n : ℤ) (up : Bool) (hW : WP P j up ∈ iceWins) :
    (fun v => (iceSite P j m n up).toE + (iKw (WP P j up)).toFun v) '' (iType (WP P j up)).set =
      localCell (iceSites P) (25 / 24) (iceSite P j m n up).toE := by
  set s := iceSite P j m n up with hs
  set W := WP P j up
  ext x; constructor
  · rintro ⟨v, hv, rfl⟩ s' ⟨j', m', n', up', rfl⟩ hd
    beta_reduce
    obtain ⟨d, hd_def⟩ : ∃ d, d = (iceSite P j' m' n' up').sub s := ⟨_, rfl⟩
    have hdE : (iceSite P j' m' n' up').toE - s.toE = d.toE := by rw [hd_def, V3.toE_sub]
    rw [hdE, gR_toE] at hd
    have hdg : d.g d ≤ 1800 := by
      have : ((d.g d : ℤ) : ℝ) ≤ 1800 := by linarith
      exact_mod_cast this
    simp only [V3.g] at hdg
    have bz : -30 ≤ d.z ∧ d.z ≤ 30 := by constructor <;> nlinarith [sq_nonneg d.x, sq_nonneg d.y]
    obtain ⟨hsd, hdz⟩ := site_siteDiff P j m n up j' m' n' up' (by rw [← hd_def]; exact bz)
    rw [← hd_def] at hsd hdz
    obtain ⟨dx, dy, dz⟩ := d
    simp only at hdg bz hdz
    have bx : -24 ≤ dx ∧ dx ≤ 24 := by constructor <;> nlinarith [sq_nonneg dy, sq_nonneg dz]
    have by' : -14 ≤ dy ∧ dy ≤ 14 := by constructor <;> nlinarith [sq_nonneg dx, sq_nonneg dz]
    have hbox := iBoxOK_true
    simp only [iBoxOK, List.all_eq_true, List.mem_range, Bool.or_eq_true, decide_eq_true_eq,
      Bool.not_eq_true', beq_iff_eq, List.contains_iff_mem] at hbox
    have := hbox W hW (dx + 24).toNat (by omega) (dy + 14).toNat (by omega) dz hdz
    have hxn : ((dx + 24).toNat : ℤ) - 24 = dx := by have := bx.1; omega
    have hyn : ((dy + 14).toNat : ℤ) - 14 = dy := by have := by'.1; omega
    simp only [hxn, hyn] at this
    have hs' : (iceSite P j' m' n' up').toE = s.toE + (⟨dx, dy, dz⟩ : V3).toE := by rw [← hdE]; abel
    rw [hs']
    have e1 : s.toE + (iKw W).toFun v - s.toE = (iKw W).toFun v := by abel
    rw [e1]
    rcases this with (((h | h) | h) | h) | h
    · exact absurd h (by simp only [V3.g]; omega)
    · rw [h] at hsd; exact absurd hsd (by decide)
    · rw [h, zero_toE, add_zero, e1]
    · obtain ⟨f, hf, hfd⟩ := List.mem_map.mp h
      rw [← hfd]
      have hK := (iNbr_spec hW hf).1
      have e2 : s.toE + (iKw W).toFun v - (s.toE + ((iKw W).ap f.nu).toE) = (iKw W).toFun (v - f.nu.toE) := by
        rw [ikw_sub hW, hK]; abel
      rw [e2, ikw_gR hW, ikw_gR hW, gR_expandI]
      have := hv f hf
      rw [gR_comm f.nu.toE v] at this ⊢
      linarith
    · simp only [iRedundant, List.mem_map, List.mem_filter, beq_iff_eq] at h
      obtain ⟨e, ⟨he, hew⟩, hed⟩ := h
      have hf := farkasAll_true
      simp only [farkasAll, List.all_eq_true] at hf
      have hfk := hf e he
      rw [hew, hed] at hfk
      have := farkas_spec hW hfk hv
      have e2 : s.toE + (iKw W).toFun v - (s.toE + (⟨dx, dy, dz⟩ : V3).toE) =
          (iKw W).toFun v - (⟨dx, dy, dz⟩ : V3).toE := by abel
      rw [e2, gR_expandI]
      linarith
  · intro hx
    refine ⟨(iKw W).inv.toFun (x - s.toE), ?_, ?_⟩
    swap
    · show s.toE + (iKw W).toFun ((iKw W).inv.toFun (x - s.toE)) = x
      rw [ikw_inv hW]; abel
    intro φ hφ
    obtain ⟨hKν, hsd, hle, -⟩ := iNbr_spec hW hφ
    obtain ⟨j', m', n', up', he⟩ := siteDiff_site P j m n up hsd
    have hsite : (s.add ((iKw W).ap φ.nu)).toE ∈ iceSites P := ⟨j', m', n', up', by rw [he]⟩
    have hδ1 : gR ((s.add ((iKw W).ap φ.nu)).toE - s.toE) ((s.add ((iKw W).ap φ.nu)).toE - s.toE) ≤ 25 / 24 := by
      rw [V3.toE_add, add_sub_cancel_left, ← hKν, ikw_gR hW]; exact hle
    have := hx _ hsite hδ1
    set v := (iKw W).inv.toFun (x - s.toE)
    have h3 : gR (x - s.toE) (x - s.toE) = gR v v := by
      conv_lhs => rw [← ikw_inv hW (x - s.toE)]
      rw [ikw_gR hW]
    have h4 : gR (x - (s.add ((iKw W).ap φ.nu)).toE) (x - (s.add ((iKw W).ap φ.nu)).toE) =
        gR (v - φ.nu.toE) (v - φ.nu.toE) := by
      have e2 : x - (s.add ((iKw W).ap φ.nu)).toE = (iKw W).toFun (v - φ.nu.toE) := by
        rw [ikw_sub hW, ikw_inv hW, hKν, V3.toE_add]; abel
      rw [e2, ikw_gR hW]
    rw [h3, h4, gR_expandI] at this
    linarith

end KeyedStackings
