module

public import Mathlib
public import LoopEquality.Law18c
public import LoopEquality.FlipChange

@[expose] public section

/-!
# #102's law at length 18: every flip

The change of the number of polygons of length 18 through a site under a flip of a bilayer at or above it is minus the
coefficient of #102's law times the change of that bilayer's c/h letter (`flip18`). Hence the count plus the law term,
`F18 σ v = p₁₈(v) + Phi σ v`, does not change under any flip (`F18_flipFor`, `F18_flipRun`).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

/-- **One flip at bilayer `0` (letter `0`).** -/
theorem flip18_norm {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (h0 : σ 0 = 0) {v : Atom} (hv : ¬ IsFar 0 v)
    (hs : IsSite σ v) :
    ((Polys (flipAt σ 0) v 18).ncard : ℤ) - (Polys σ v 18).ncard =
      -(coefK v.1 v.2.2 * (hexI (flipAt σ 0) 0 - hexI σ 0)) := by
  rw [flip_change σ 0 hv 18, sumWc_18_iff (goodCentre_cDefault σ 0) hv, sumG18_val hσ h0 hv hs, dHex_eq h0]

theorem isStacking_shiftL {τ : ℤ → ZMod 3} (hτ : IsStacking τ) (k : ℤ) : IsStacking (fun j => τ (j - -k)) := by
  intro i h
  apply hτ (i - -k)
  have h' : τ (i + 1 - -k) = τ (i - -k) := h
  rwa [show i + 1 - -k = i - -k + 1 by ring] at h'

theorem isStacking_addL {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (s : ZMod 3) : IsStacking (fun j => σ j + s) :=
  fun i h => hσ i (add_right_cancel h)

theorem hexI_shift_add (f : ℤ → ZMod 3) (k : ℤ) (s : ZMod 3) (j : ℤ) :
    hexI (fun i => f (i - -k) + s) j = hexI f (j + k) := by
  have h : IsHex (fun i => f (i - -k) + s) j ↔ IsHex f (j + k) := by
    unfold IsHex
    simp only [add_left_inj, show j - 1 - -k = j + k - 1 by ring, show j + 1 - -k = j + k + 1 by ring]
  unfold hexI
  split_ifs with h1 h2 h2 <;> simp_all

/-- **One flip at any bilayer `k` at or above the site.** -/
theorem flip18 {τ : ℤ → ZMod 3} (hτ : IsStacking τ) (k : ℤ) {w : Atom} (hw : ¬ IsFar k w) (hs : IsSite τ w) :
    ((Polys (flipAt τ k) w 18).ncard : ℤ) - (Polys τ w 18).ncard =
      -(coefK (w.1 - k) w.2.2 * (hexI (flipAt τ k) k - hexI τ k)) := by
  rw [← polysQ_true, ← polysQ_true]
  rw [ncard_true_shift τ (-k) w 18, ncard_true_shift (flipAt τ k) (-k) w 18, flipAt_shift]
  set σ₁ : ℤ → ZMod 3 := fun j => τ (j - -k) with hσ₁
  set w₁ := shiftA (-k) w with hw₁def
  have hw₁ : ¬ IsFar 0 w₁ := by
    unfold IsFar at hw ⊢; simp only [w₁, shiftA]; omega
  set s : ZMod 3 := -σ₁ 0
  have hd : (((s.val : ℤ), (s.val : ℤ)).1 : ZMod 3) = s ∧ (((s.val : ℤ), (s.val : ℤ)).2 : ZMod 3) = s := by simp
  rw [ncard_true_pos σ₁ hd w₁ 18, ncard_true_pos (flipAt σ₁ 0) hd w₁ 18, flipAt_add]
  set σ₂ : ℤ → ZMod 3 := fun j => σ₁ j + s with hσ₂
  have h0 : σ₂ 0 = 0 := add_neg_cancel (σ₁ 0)
  set w₂ := posA ((s.val : ℤ), (s.val : ℤ)) w₁ with hw₂def
  have hw₂ : ¬ IsFar 0 w₂ := by unfold IsFar at hw₁ ⊢; simp only [w₂, posA]; exact hw₁
  have hσ₂s : IsStacking σ₂ := isStacking_addL (isStacking_shiftL hτ k) s
  have hs₂ : IsSite σ₂ w₂ := by
    obtain ⟨s1, s2⟩ := hs
    have hj : w₂.1 - -k = w.1 := by simp [w₂, w₁, posA, shiftA]
    refine ⟨?_, ?_⟩
    · show ((w.2.1.1 + (s.val : ℤ) : ℤ) : ZMod 3) = τ (w₂.1 - -k) + s
      rw [hj]; push_cast; rw [ZMod.natCast_zmod_val, s1]
    · show ((w.2.1.2 + (s.val : ℤ) : ℤ) : ZMod 3) = τ (w₂.1 - -k) + s
      rw [hj]; push_cast; rw [ZMod.natCast_zmod_val, s2]
  rw [polysQ_true, polysQ_true, flip18_norm hσ₂s h0 hw₂ hs₂]
  have e1 : w₂.1 = w.1 - k := by simp [w₂, w₁, posA, shiftA]; ring
  have e2 : w₂.2.2 = w.2.2 := by simp [w₂, w₁, posA, shiftA]
  have e3 : hexI σ₂ 0 = hexI τ k := by
    rw [hσ₂, hσ₁]; rw [hexI_shift_add τ k s 0, zero_add]
  have e4 : hexI (flipAt σ₂ 0) 0 = hexI (flipAt τ k) k := by
    rw [hσ₂, ← flipAt_add, hσ₁, ← flipAt_shift, hexI_shift_add (flipAt τ k) k s 0, zero_add]
  rw [e1, e2, e3, e4]

/-- The count plus #102's law term. -/
noncomputable def F18 (σ : ℤ → ZMod 3) (v : Atom) : ℤ := ((Polys σ v 18).ncard : ℤ) + Phi σ v

theorem F18_flipAt {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} {w : Atom} (hw : ¬ IsFar k w) (hs : IsSite σ w) :
    F18 (flipAt σ k) w = F18 σ w := by
  unfold F18
  have h1 := flip18 hσ k hw hs
  have h2 := Phi_flipAt hσ hw
  linarith

theorem F18_mir (σ : ℤ → ZMod 3) (v : Atom) : F18 (mirS σ) (mirA v) = F18 σ v := by
  unfold F18
  rw [Phi_mir, ← polysQ_true, ← polysQ_true, ncard_polysQ_mirror (fun _ => True) σ v 18, mirQ_true]

theorem F18_flipBelow {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} {v : Atom} (hv : IsFar k v) (hs : IsSite σ v) :
    F18 (flipBelow σ k) v = F18 σ v := by
  rw [← F18_mir (flipBelow σ k) v, mirS_flipBelow, ← F18_mir σ v]
  have hroot : ¬ IsFar (-k) (mirA v) := fun h => (isFar_mirA.mp h) hv
  exact F18_flipAt (mirS_isStacking hσ) hroot (isSite_mirA hs)

theorem isSite_of_at {σ τ : ℤ → ZMod 3} {v : Atom} (h : τ v.1 = σ v.1) (hs : IsSite σ v) : IsSite τ v := by
  unfold IsSite at *; rw [h]; exact hs

theorem F18_flipFor {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {v : Atom} (hs : IsSite σ v) (k : ℤ) :
    F18 (flipFor v σ k) v = F18 σ v := by
  unfold flipFor; split
  · next h => exact F18_flipBelow hσ h hs
  · next h => exact F18_flipAt hσ h hs

theorem F18_flipRun {v : Atom} : ∀ (ks : List ℤ) (σ : ℤ → ZMod 3), IsStacking σ → IsSite σ v →
    F18 (flipRun v σ ks) v = F18 σ v
  | [], _, _, _ => rfl
  | k :: ks, σ, hσ, hs => by
    show F18 (flipRun v (flipFor v σ k) ks) v = _
    rw [F18_flipRun ks _ (flipFor_isStacking hσ k) (isSite_of_at (flipFor_at_v v σ k) hs), F18_flipFor hσ hs]

end LoopEqualityProof
