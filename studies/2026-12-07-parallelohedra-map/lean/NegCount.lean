import Mathlib

/-! Negative control for `Count.lean`: without freeness the bound fails. The trivial action of a group of order two on one point,
with the kind map constant: one kind, |G| = 2, one piece, and 1 × 2 ≤ 1 is false. With Claude (Anthropic). -/

theorem neg_without_free :
    ¬ ∀ (f : Unit → Unit), (Finset.univ.image f).card * Fintype.card (Multiplicative (ZMod 2)) ≤ Fintype.card Unit := by
  intro h; have := h id; simp at this
