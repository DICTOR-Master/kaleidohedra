module

public import KeyedStackings.IceSites

@[expose] public section

/-!
# Keyed ice cells force the ice stackings (assuming the per-face data checks `IceChecks`)
-/

namespace KeyedStackings

open Matrix

variable {ι : Type*} {τ : ι → Cell} {M : ι → Motion}

/-- the translation by `v` as a motion -/
noncomputable def transMotion (v : E3) : Motion := ⟨1, v, by simp⟩

theorem transMotion_apply (v x : E3) : transMotion v x = x + v := by
  simp [Motion.apply, transMotion]

theorem ice_base : ∀ A ∈ iceCells, ∃ w ∈ iceWins, w.up = true ∧ iType w = A ∧ iKw w = idI ∧ idI ∈ iSym A := by
  decide

theorem sitsI_base (hτ : ∀ i, τ i ∈ iceCells) (i0 : ι) :
    ∃ w0, w0.up = true ∧ SitsI τ M ((M i0).compose (transMotion (-(⟨0, 0, 18⟩ : V3).toE))) i0 ⟨0, 0, 18⟩ w0 := by
  obtain ⟨w0, hw0, hup, ht, hK, hid⟩ := ice_base _ (hτ i0)
  refine ⟨w0, hup, hw0, ht.symm, idI, by rw [ht]; exact hid, fun y => ?_⟩
  rw [hK, idI_eq, idM_toFun, idM_toFun, Motion.comp_apply, transMotion_apply]
  congr 1; abel

theorem toFun_smul_of_t (p : RMotion) (ht : p.t = ⟨0, 0, 0⟩) (c : ℝ) (u : E3) :
    p.toFun (c • u) = c • p.toFun u := by
  simp only [RMotion.toFun, ht, zero_toE, add_zero, mulVec_smul, smul_comm c]

theorem ibond_cls : ∀ w ∈ iceWins, ∀ δ ∈ iBondVecs w,
    (12 : ℤ) ∣ δ.y - 4 * ((if δ.z = 18 ∨ δ.z = -18 then 0 else w.r2.val : ℕ) : ℤ) ∧ (24 : ℤ) ∣ δ.x - 3 * δ.y := by
  decide

theorem side_vec : ∀ w ∈ iceWins, ∃ δ ∈ iBondVecs w, δ.z = if w.up then 6 else -6 := by decide

theorem vert_vec (w : IWin) : (if w.up then (⟨0, 0, -18⟩ : V3) else ⟨0, 0, 18⟩) ∈ iBondVecs w := by
  unfold iBondVecs; cases w.up <;> simp

/-- a bond move: the new copy, at the moved point over the moved position -/
theorem moveI (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks) {Ψ : Motion} {i : ι}
    {x : V3} {w : IWin} {p : ZMod 3} {z : ℤ} (hs : SitsI τ M Ψ i x w) (hx : IsAtZ x p z) {δ : V3}
    (hδ : δ ∈ iBondVecs w) :
    ∃ j, SitsI τ M Ψ j (x.add δ) (iWnext w δ (τ j)) ∧
      IsAtZ (x.add δ) (p + ((if δ.z = 18 ∨ δ.z = -18 then 0 else w.r2.val : ℕ) : ℤ)) (z + δ.z) := by
  obtain ⟨j, hj⟩ := stepI hP hτ hC hs hδ
  have hc := ibond_cls w hs.1 δ hδ
  exact ⟨j, hj, isAtZ_shift hx hc.1 hc.2⟩

theorem cast_val (r : ZMod 3) : ((((r.val : ℕ) : ℤ)) : ZMod 3) = r := by simp

theorem iWnext_up_lower (w : IWin) (δ : V3) (B : Cell) (h : w.up = false) : (iWnext w δ B).up = true := by
  simp only [iWnext, h, Bool.false_eq_true, ↓reduceIte]
  split <;> rfl

/-- **Heights.** Upper atoms of every layer carry copies. -/
theorem exists_upper (hP : KeyedPacking τ M) (hτ : ∀ i, τ i ∈ iceCells) (hC : IceChecks) {Ψ : Motion}
    {i0 : ι} {w0 : IWin} (hup0 : w0.up = true) (h0 : SitsI τ M Ψ i0 ⟨0, 0, 18⟩ w0) (j : ℤ) :
    ∃ i x w p, SitsI τ M Ψ i x w ∧ IsAtZ x p (24 * j + 18) ∧ w.up = true := by
  induction j using Int.induction_on with
  | zero => exact ⟨i0, _, w0, 0, h0, ⟨0, 0, 0, by simp, by rw [V3.ext_iff']; simp⟩, hup0⟩
  | succ j ih =>
    obtain ⟨i, x, w, p, hs, hx, hu⟩ := ih
    obtain ⟨δ, hδ, hδz⟩ := side_vec w hs.1
    simp only [hu, ↓reduceIte] at hδz
    obtain ⟨j1, hj1, hx1⟩ := moveI hP hτ hC hs hx hδ
    have hw1 : (iWnext w δ (τ j1)).up = false := by simp [iWnext, hu, hδz]
    have hv := vert_vec (iWnext w δ (τ j1))
    rw [hw1] at hv
    simp only [Bool.false_eq_true, if_false] at hv
    obtain ⟨j2, hj2, hx2⟩ := moveI hP hτ hC hj1 hx1 hv
    rw [show 24 * (j : ℤ) + 18 + δ.z + (⟨0, 0, 18⟩ : V3).z = 24 * (j + 1) + 18 by rw [hδz]; ring] at hx2
    exact ⟨j2, _, _, _, hj2, hx2, iWnext_up_lower _ _ _ hw1⟩
  | pred j ih =>
    obtain ⟨i, x, w, p, hs, hx, hu⟩ := ih
    have hv := vert_vec w
    simp only [hu, ↓reduceIte] at hv
    obtain ⟨j1, hj1, hx1⟩ := moveI hP hτ hC hs hx hv
    have hw1 : (iWnext w ⟨0, 0, -18⟩ (τ j1)).up = false := by simp [iWnext, hu]
    obtain ⟨δ, hδ, hδz⟩ := side_vec _ hj1.1
    rw [hw1] at hδz
    simp only [Bool.false_eq_true, if_false] at hδz
    obtain ⟨j2, hj2, hx2⟩ := moveI hP hτ hC hj1 hx1 hδ
    rw [show 24 * -(j : ℤ) + 18 + (⟨0, 0, -18⟩ : V3).z + δ.z = 24 * (-(j : ℤ) - 1) + 18 by rw [hδz]; ring] at hx2
    exact ⟨j2, _, _, _, hj2, hx2, iWnext_up_lower _ _ _ hw1⟩

end KeyedStackings
