module

public import Mathlib
public import LoopEquality.Law16

@[expose] public section

/-!
# The change of the polygon count under one flip

`flip_of_sum` (Law16) keeps the count when the sum of the root-count times far-asymmetry terms vanishes. For
Theorem 5 (b) the count changes, and `flip_change` gives the change itself: minus that sum, at every length.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Classical

/-- **The change under one flip** is minus the sum of the terms `W · A_f`. -/
theorem flip_change (σ : ℤ → ZMod 3) (k : ℤ) {v : Atom} (hv : ¬ IsFar k v) (l : ℕ) :
    ((Polys (flipAt σ k) v l).ncard : ℤ) - (Polys σ v l).ncard =
      - ∑ P ∈ famP σ v l k (cDefault σ k), ∑ x ∈ idxSet l P P (OneCycleRel P),
        Wc σ v k P x.1.1 x.2.1 * Af σ k (cDefault σ k) P x.1.2 x.2.2 := by
  set c := cDefault σ k
  have hc : GoodCentre σ k c := goodCentre_cDefault σ k
  have h := theoremB_sym (σ := σ) (v := v) (l := l) hc hv
  set K := ∑ P ∈ famP σ v l k c, ∑ x ∈ idxSet l P P (OneCycleRel P), Wc σ v k P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2
  have h2 : ∑ P ∈ famP σ v l k c, ∑ x ∈ idxSet l P P (OneCycleRel P),
      Wc σ v k (gP c P) (gM c x.1.1) x.2.1 * Af σ k c P x.1.2 x.2.2 = - K := by
    have e : ∀ P, ∑ x ∈ idxSet l P P (OneCycleRel P), Wc σ v k (gP c P) (gM c x.1.1) x.2.1 * Af σ k c P x.1.2 x.2.2 =
        - ∑ x ∈ idxSet l (gP c P) (gP c P) (OneCycleRel (gP c P)),
          Wc σ v k (gP c P) x.1.1 x.2.1 * Af σ k c (gP c P) x.1.2 x.2.2 := fun P => by rw [sum_g]; ring
    rw [Finset.sum_congr rfl (fun P _ => e P), Finset.sum_neg_distrib, neg_inj]
    apply Finset.sum_nbij' (gP c) (gP c)
    · intro P hP; exact famP_g hc hP
    · intro P hP; exact famP_g hc hP
    · intro P _; exact gP_gP c P
    · intro P _; exact gP_gP c P
    · intro P _; rfl
  have hz : ∑ P ∈ famP σ v l k c, ∑ x ∈ idxSet l P P (OneCycleRel P),
      Aw σ v k c P x.1.1 x.2.1 * Af σ k c P x.1.2 x.2.2 = 2 * K := by
    simp only [Aw, sub_mul, Finset.sum_sub_distrib]
    rw [h2]; ring
  rw [hz] at h; linarith

/-- The old form follows: a zero sum keeps the count. -/
example (σ : ℤ → ZMod 3) (k : ℤ) {v : Atom} (hv : ¬ IsFar k v) (l : ℕ)
    (hK : ∑ P ∈ famP σ v l k (cDefault σ k), ∑ x ∈ idxSet l P P (OneCycleRel P),
      Wc σ v k P x.1.1 x.2.1 * Af σ k (cDefault σ k) P x.1.2 x.2.2 = 0) :
    (Polys (flipAt σ k) v l).ncard = (Polys σ v l).ncard := by
  have := flip_change σ k hv l; rw [hK, neg_zero] at this; omega

end LoopEqualityProof
