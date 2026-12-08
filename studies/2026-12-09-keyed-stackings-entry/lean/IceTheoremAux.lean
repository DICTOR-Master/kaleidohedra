module

public import KeyedStackings.IceFinal

@[expose] public section

/-!
# Keyed ice cells force the ice stackings (assuming the per-face data checks)
-/

namespace KeyedStackings

open Matrix

variable {ι : Type*} {τ : ι → Cell} {M : ι → Motion}

theorem iwin_ne : ∀ w ∈ iceWins, (w.up = true → w.r2 ≠ 0) := by decide

theorem iLetters_WP (P : ℤ → ZMod 3) (j : ℤ) (up : Bool) :
    iLetters (WP P j up) = (letter P j, letter P (if up then j + 1 else j - 1)) := by
  cases up
  · simp only [WP, DwP, iLetters, letter, Bool.false_eq_true, if_false, sub_left_inj, sub_eq_zero,
      show j - 1 - 1 = j - 2 by ring, show j - 1 + 1 = j by ring]
  · simp only [WP, UwP, iLetters, letter, if_true, sub_left_inj, sub_eq_zero,
      show j + 1 - 1 = j by ring, show j + 1 + 1 = j + 2 by ring, Prod.mk.injEq, true_and]
    exact decide_eq_decide.mpr eq_comm

theorem IWin.ext' (a b : IWin) (h0 : a.up = b.up) (h1 : a.r1 = b.r1) (h2 : a.r2 = b.r2) (h3 : a.r3 = b.r3) :
    a = b := by
  cases a; cases b; simp_all

theorem ice_main (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a j, letter a (if up then j + 1 else j - 1))) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE := by
  obtain ⟨w0, hup0, h0⟩ := sitsI_base (M := M) hτ i0
  set Ψ := (M i0).compose (transMotion (-(⟨0, 0, 18⟩ : V3).toE))
  choose Ui Ux Uw Up hUS hUA hUup using exists_upper hP hτ hC hup0 h0
  have hlow : ∀ j, ∃ i x, SitsI τ M Ψ i x (iWnext (Uw j) ⟨0, 0, -18⟩ (τ i)) ∧ IsAtZ x (Up j) (24 * j) := by
    intro j
    have hv := vert_vec (Uw j)
    simp only [hUup j, ↓reduceIte] at hv
    obtain ⟨i, hi, hx⟩ := moveI hP hτ hC (hUS j) (hUA j) hv
    refine ⟨i, _, hi, ?_⟩
    convert hx using 1
    · simp
    · ring
  choose Di Dx hDS hDA using hlow
  set Dw := fun j => iWnext (Uw j) ⟨0, 0, -18⟩ (τ (Di j)) with hDwdef
  have hD : ∀ j, (Dw j).up = false ∧ (Dw j).r2 = (Uw j).r1 ∧ (Dw j).r3 = (Uw j).r2 := by
    intro j; simp [hDwdef, iWnext, hUup j]
  have hs1 : ∀ j, Up (j + 1) = Up j + (Uw j).r2 ∧
      Dw (j + 1) = ⟨false, (Uw j).r1 - (Uw j).r2, -(Uw j).r2, (Uw j).r3 - (Uw j).r2⟩ := by
    intro j
    obtain ⟨δ, hδ, hδz⟩ := side_vec _ (hUS j).1
    simp only [hUup j, ↓reduceIte] at hδz
    obtain ⟨i1, hi1, hx1⟩ := moveI hP hτ hC (hUS j) (hUA j) hδ
    have hz : ¬(δ.z = 18 ∨ δ.z = -18) := by rw [hδz]; norm_num
    simp only [hz, if_false] at hx1
    rw [cast_val, hδz, show 24 * j + 18 + 6 = 24 * (j + 1) by ring] at hx1
    have := height_unique hP hτ hC hi1 hx1 (hDS (j + 1)) (hDA (j + 1))
    refine ⟨this.1.symm, ?_⟩
    rw [hDwdef]; dsimp only; rw [← this.2]; simp [iWnext, hUup j, hδz]
  have hs2 : ∀ j, Up (j - 1) = Up j + (Dw j).r2 ∧
      Uw (j - 1) = ⟨true, (Dw j).r1 - (Dw j).r2, -(Dw j).r2, (Dw j).r3 - (Dw j).r2⟩ := by
    intro j
    obtain ⟨δ, hδ, hδz⟩ := side_vec _ (hDS j).1
    rw [(hD j).1] at hδz
    simp only [Bool.false_eq_true, if_false] at hδz
    obtain ⟨i1, hi1, hx1⟩ := moveI hP hτ hC (hDS j) (hDA j) hδ
    have hz : ¬(δ.z = 18 ∨ δ.z = -18) := by rw [hδz]; norm_num
    simp only [hz, if_false] at hx1
    rw [cast_val, hδz, show 24 * j + -6 = 24 * (j - 1) + 18 by ring] at hx1
    have := height_unique hP hτ hC hi1 hx1 (hUS (j - 1)) (hUA (j - 1))
    refine ⟨this.1.symm, ?_⟩
    rw [← this.2]; simp [hDwdef, iWnext, hδz, hUup j]
  have hU : ∀ j, Uw j = UwP Up j := by
    intro j
    have e1 := (hs2 j).1
    have e2 := (hs1 j).1
    have e3 := congrArg IWin.r3 (hs1 j).2
    have e4 := (hD (j + 1)).2.2
    have e5 := (hs1 (j + 1)).1
    rw [e3] at e4
    simp only at e4
    rw [(hD j).2.1] at e1
    have hj : j + 1 + 1 = j + 2 := by ring
    rw [hj] at e5
    apply IWin.ext'
    · simp [UwP, hUup j]
    · simp only [UwP]; rw [e1]; ring
    · simp only [UwP]; rw [e2]; ring
    · simp only [UwP]; rw [e5, e2]; linear_combination e4
  have hDW : ∀ j, Dw j = DwP Up j := by
    intro j
    have e1 := congrArg IWin.r1 (hs2 j).2
    have hU1 := congrArg IWin.r1 (hU (j - 1))
    rw [e1] at hU1
    simp only [UwP] at hU1
    obtain ⟨hup, hr2, hr3⟩ := hD j
    have hu2 := hU j
    rw [hu2] at hr2 hr3
    simp only [UwP] at hr2 hr3
    apply IWin.ext'
    · simp [DwP, hup]
    · simp only [DwP]
      rw [show j - 1 - 1 = j - 2 by ring] at hU1
      rw [hr2] at hU1
      linear_combination hU1
    · simp only [DwP]; exact hr2
    · simp only [DwP]; exact hr3
  have hstack : IsStacking Up := by
    intro j h
    have := iwin_ne _ (hUS j).1 (hUup j)
    rw [(hs1 j).1, add_eq_left] at h
    exact this h
  have hsite : ∀ j m n up, ∃ i, SitsI τ M Ψ i (iceSite Up j m n up) (WP Up j up) := by
    intro j m n up
    cases up
    · obtain ⟨M', N', e⟩ := isAtZ_lat (hDA j) (by simpa using site_isAtZ Up j m n false)
      obtain ⟨i, hi⟩ := sitsI_lat hP hτ hC (hDS j) M' N'
      refine ⟨i, ?_⟩
      rw [← e]; convert hi using 1; simp only [WP, Bool.false_eq_true, if_false]; exact (hDW j).symm
    · obtain ⟨M', N', e⟩ := isAtZ_lat (hUA j) (by simpa using site_isAtZ Up j m n true)
      obtain ⟨i, hi⟩ := sitsI_lat hP hτ hC (hUS j) M' N'
      refine ⟨i, ?_⟩
      rw [← e]; convert hi using 1; simp only [WP, if_true]; exact (hU j).symm
  -- every copy sits at an atom
  have hall : ∀ k, ∃ j m n up, SitsI τ M Ψ k (iceSite Up j m n up) (WP Up j up) := by
    intro k
    set y := Ψ.inverse (M k 0)
    obtain ⟨j, m, n, up, hnear⟩ := exists_nearest_ice Up y
    set s := iceSite Up j m n up
    obtain ⟨i, hi⟩ := hsite j m n up
    set W := WP Up j up
    have hW := hi.1
    set v := (iKw W).inv.toFun (y - s.toE)
    have hyv : y - s.toE = (iKw W).toFun v := (ikw_inv hW _).symm
    -- y lies in the cell of its nearest atom
    have hv : ∀ φ ∈ (iType W).faces, 2 * gR φ.nu.toE v ≤ gR φ.nu.toE φ.nu.toE := by
      intro φ hφ
      obtain ⟨hKν, hsd, -, -⟩ := iNbr_spec hW hφ
      obtain ⟨j', m', n', up', he⟩ := siteDiff_site Up j m n up hsd
      have := hnear j' m' n' up'
      rw [← he, V3.toE_add, show y - (s.toE + ((iKw W).ap φ.nu).toE) = (y - s.toE) - ((iKw W).ap φ.nu).toE by abel,
        hyv, ← hKν, ← ikw_sub hW, ikw_gR hW, ikw_gR hW, gR_expandI] at this
      linarith
    -- the path from y to s
    have hstrict : ∀ t : ℝ, 0 < t → t ≤ 1 → Ψ ((1 - t) • y + t • s.toE) ∈ interior (M i '' (τ i).set) := by
      intro t ht0 ht1
      have hin : (1 - t) • v ∈ (iType W).strict := by
        intro φ hφ
        have h1 := hv φ hφ
        have h2 := (iNbr_spec hW hφ).2.2.2
        rw [gR_smul_right]; nlinarith
      have := sitsI_interior hi hin
      convert this using 2
      rw [toFun_smul_of_t _ (ikw_facts hW).2.1, ← hyv]; module
    -- the atom of copy k is inside copy k
    have hk0 : M k 0 ∈ interior (M k '' (τ k).set) := by
      obtain ⟨w, hw, -, ht, -, -⟩ := ice_base _ (hτ k)
      have := (iMid_spec hw).1
      rw [zero_toE, ht] at this
      exact (M k).image_strict_subset _ ⟨0, this, rfl⟩
    have hcont : Continuous fun t : ℝ => Ψ ((1 - t) • y + t • s.toE) :=
      Ψ.continuous.comp (by fun_prop)
    have hopen : IsOpen ((fun t : ℝ => Ψ ((1 - t) • y + t • s.toE)) ⁻¹' interior (M k '' (τ k).set)) :=
      isOpen_interior.preimage hcont
    have h0mem : (0 : ℝ) ∈ (fun t : ℝ => Ψ ((1 - t) • y + t • s.toE)) ⁻¹' interior (M k '' (τ k).set) := by
      simp only [Set.mem_preimage, sub_zero, one_smul, zero_smul, add_zero]
      rw [Ψ.apply_inv_apply]; exact hk0
    obtain ⟨ε, hε, hball⟩ := Metric.isOpen_iff.mp hopen 0 h0mem
    set t := min (ε / 2) 1
    have ht0 : 0 < t := lt_min (by linarith) one_pos
    have hmem := hball (show t ∈ Metric.ball (0 : ℝ) ε by
      rw [Metric.mem_ball, Real.dist_eq, sub_zero, abs_of_pos ht0]
      exact lt_of_le_of_lt (min_le_left _ _) (by linarith))
    have := same_of_interior hP (hstrict t ht0 (min_le_right _ _)) hmem
    subst this
    exact ⟨j, m, n, up, hi⟩
  have hset : ∀ i j m n up, SitsI τ M Ψ i (iceSite Up j m n up) (WP Up j up) →
      M i '' (τ i).set = Ψ '' localCell (iceSites Up) (25 / 24) (iceSite Up j m n up).toE := by
    intro i j m n up hi
    rw [sitsI_set hi, cellI_eq_localCell Up j m n up hi.1]
  refine ⟨Ψ, Up, hstack, fun i => ?_, fun j m n up => ?_⟩
  · obtain ⟨j, m, n, up, hi⟩ := hall i
    refine ⟨j, m, n, up, hset i j m n up hi, ?_⟩
    rw [hi.2.1, iType, iLetters_WP]
  · obtain ⟨i, hi⟩ := hsite j m n up
    refine ⟨i, hset i j m n up hi, fun k hk => ?_⟩
    have h1 := sitsI_atom_interior hi
    rw [hset i j m n up hi, ← hk] at h1
    exact same_of_interior hP h1 (sitsI_atom_interior hi)

end KeyedStackings
