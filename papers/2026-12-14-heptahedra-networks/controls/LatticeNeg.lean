import DictoHeptahedra.Lattice
namespace DictoHeptahedra.Shadow
open Real Lift Props Tied Walls
/-- **which integer points are selected**: exactly those whose nonzero coordinates lie on the axes of the corners of one
face, each with that corner's sign -/
theorem sel_iff_neg (m : Fin 6 → ℤ) : m ∈ Sel ↔ ∃ f ∈ faces, ∀ k, m k ≠ 0 →
    ∃ i : Fin 3, (f.getD i (true, 0)).2 = k := by
  constructor
  · rintro ⟨f, hf, n, hn, rfl⟩
    refine ⟨f, hf, fun k hk => ?_⟩
    by_cases h : ∃ i, (cr f i).2 = k
    · obtain ⟨i, rfl⟩ := h
      refine ⟨i, rfl, ?_⟩
      have := sel_on hf n i
      change 0 < if (cr f i).1 then sel f n (cr f i).2 else -sel f n (cr f i).2
      rw [this] at hk ⊢
      cases hb : (cr f i).1 <;> simp only [hb, if_true, if_false, Bool.false_eq_true, neg_neg] at hk ⊢ <;>
        rcases lt_or_eq_of_le (hn i) with h | h <;> [exact h; exact absurd h.symm (by simpa using hk);
          exact h; exact absurd h.symm (by simpa using hk)]
    · push_neg at h; exact absurd (sel_off n k h) hk
  · rintro ⟨f, hf, hm⟩
    refine ⟨f, hf, fun i => if (cr f i).1 then m (cr f i).2 else -m (cr f i).2, fun i => ?_, ?_⟩
    · by_cases h0 : m (cr f i).2 = 0
      · simp [h0]
      · obtain ⟨j, hj, hpos⟩ := hm _ h0
        have := face_axes f hf j i hj
        subst this; exact hpos.le
    · funext k
      by_cases h : ∃ i, (cr f i).2 = k
      · obtain ⟨i, rfl⟩ := h
        rw [sel_on hf]
        cases (cr f i).1 <;> simp
      · push_neg at h
        rw [sel_off _ k h]
        by_contra hk
        obtain ⟨j, hj, -⟩ := hm k hk
        exact h j hj

end DictoHeptahedra.Shadow
