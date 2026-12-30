module

public import Mathlib
public import HeptahedraLadder.Theorem3

@[expose] public section

/-!
# Theorem 3 for the D, I and C bodies

DICTO, *From Cube to C60* (draft of 30 December 2026), Theorem 3 (statement in `Theorem3`). The generic proof
`no_twoGroupings` is applied to the exact data of the three bodies: their certificates (`BodyData*.K_ok`), the
partner translations in the frame of piece 0 (`BodyData*.tp_ok`, `tp_anti_*`), and a non-zero translation that
moves a point of the open half-cube to another: from the rank-6 certificates for D and I (`small_D`, `small_I`),
explicitly `(0, 1/2, 1/2)` for C.

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set

set_option maxRecDepth 100000 in
theorem tp_anti_D : ∀ k, BodyDataD.tp5 (BodyDataD.K.anti k) = neg5 (BodyDataD.tp5 k) := by decide +kernel
set_option maxRecDepth 100000 in
theorem tp_anti_I : ∀ k, BodyDataI.tp5 (BodyDataI.K.anti k) = neg5 (BodyDataI.tp5 k) := by decide +kernel
set_option maxRecDepth 100000 in
theorem tp_anti_C : ∀ k, BodyDataC.tp5 (BodyDataC.K.anti k) = neg5 (BodyDataC.tp5 k) := by decide +kernel

/-- C: two partner translations differ by `(0, 1/2, 1/2)` in the frame of piece 0. -/
theorem dC_val : add5 (BodyDataC.tp5 BodyDataC.dA) (neg5 (BodyDataC.tp5 BodyDataC.dB)) =
    ![⟨0, 0⟩, ⟨1 / 2, 0⟩, ⟨1 / 2, 0⟩] := by decide +kernel

lemma small_mem {δ : R3} (h : ‖δ‖ < 1 / 10) : ∃ y ∈ Qo, y - δ ∈ Qo := by
  have hb : ∀ i, |δ i| < 1 / 10 := fun i => by
    have := norm_le_pi_norm δ i; rw [Real.norm_eq_abs] at this; linarith
  have b0 := abs_lt.1 (hb 0); have b1 := abs_lt.1 (hb 1); have b2 := abs_lt.1 (hb 2)
  refine ⟨fun _ => 2 / 5, ⟨fun i => by norm_num, by norm_num⟩, ⟨fun i => ?_, ?_⟩⟩
  · have := abs_lt.1 (hb i); simp only [Pi.sub_apply]; constructor <;> linarith [this.1, this.2]
  · simp only [Pi.sub_apply]; linarith [b0.1, b1.1, b2.1]

/-- **Theorem 3, D**: in a tiling with a copy of a D piece among its tiles, not every such copy lies both in a
60-piece cluster round its kept corner and in a parallelepiped made of it and one other convex tile. -/
theorem theorem3_D {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy dPiece (T i)) :
    ¬ TwoGroupings dPiece T := by
  have e : dPiece = BodyDataD.K.PK := funext dPiece_eq
  rw [e] at h1 ⊢
  refine no_twoGroupings BodyDataD.K BodyDataD.K_ok (fun k => toV (BodyDataD.tp5 k))
    (tvec_eq _ _ BodyDataD.tp_ok) (fun k => by simp only [tp_anti_D, toV_neg5]) ?_ T hT h1
  obtain ⟨δ, hm, h0, hn⟩ := small_D (by norm_num : (0 : ℝ) < 1 / 10)
  exact ⟨δ, hm, h0, small_mem hn⟩

/-- **Theorem 3, I**: the same with 20-piece clusters. -/
theorem theorem3_I {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy iPiece (T i)) :
    ¬ TwoGroupings iPiece T := by
  have e : iPiece = BodyDataI.K.PK := funext iPiece_eq
  rw [e] at h1 ⊢
  refine no_twoGroupings BodyDataI.K BodyDataI.K_ok (fun k => toV (BodyDataI.tp5 k))
    (tvec_eq _ _ BodyDataI.tp_ok) (fun k => by simp only [tp_anti_I, toV_neg5]) ?_ T hT h1
  obtain ⟨δ, hm, h0, hn⟩ := small_I (by norm_num : (0 : ℝ) < 1 / 10)
  exact ⟨δ, hm, h0, small_mem hn⟩

/-- **Theorem 3, C**: the same with 24-piece clusters. -/
theorem theorem3_C {ι : Type} (T : ι → Set R3) (hT : IsTiling T) (h1 : ∃ i, IsCopy cPiece (T i)) :
    ¬ TwoGroupings cPiece T := by
  have e : cPiece = BodyDataC.K.PK := funext cPiece_eq
  rw [e] at h1 ⊢
  refine no_twoGroupings BodyDataC.K BodyDataC.K_ok (fun k => toV (BodyDataC.tp5 k))
    (tvec_eq _ _ BodyDataC.tp_ok) (fun k => by simp only [tp_anti_C, toV_neg5]) ?_ T hT h1
  have hv : toV (BodyDataC.tp5 BodyDataC.dA) - toV (BodyDataC.tp5 BodyDataC.dB) = ![0, 1 / 2, 1 / 2] := by
    rw [sub_eq_add_neg, ← toV_neg5, ← toV_add5, dC_val]
    funext i; fin_cases i <;> simp [toV, Q5.toR]
  refine ⟨_, sub_mem (AddSubgroup.subset_closure ⟨BodyDataC.dA, rfl⟩)
    (AddSubgroup.subset_closure ⟨BodyDataC.dB, rfl⟩), ?_, ![1 / 10, 3 / 5, 3 / 5], ?_, ?_⟩
  · rw [hv]; intro h; have := congrFun h 1; norm_num at this
  · refine ⟨fun i => ?_, ?_⟩
    · fin_cases i <;> norm_num
    · norm_num
  · rw [hv]; refine ⟨fun i => ?_, ?_⟩
    · fin_cases i <;> norm_num
    · norm_num

end HeptahedraLadder
