/-- a pair of copies is the image of the pair (cell, one copy) under a motion -/
theorem xreduce (k k' k'' : Fin 6) (x : Fin 3 → ℤ) (y0 y1 y2 : ℝ)
    (h : ∀ z, xFam L k (xT L y0 y1 y2 + xFam L k'' z) = latR (xB L) x + xFam L k' z)
    (hb : volume (cellX a b L d ∩ xCopy a b L d k'' y0 y1 y2) = 0) :
    volume (xFam L k '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L k' '' cellX a b L d)) = 0 := by
  have e1 : xCopy a b L d k'' y0 y1 y2 = (fun z => xT L y0 y1 y2 + xFam L k'' z) '' cellX a b L d := by
    unfold xCopy cellX
    have : (fun z => xT L y0 y1 y2 + xFam L k'' z)
        = ((xFam L k'').trans (AffineIsometryEquiv.constVAdd ℝ Space (xT L y0 y1 y2))) := by
      funext z; rfl
    rw [this, image_hull]
  have e2 : latR (xB L) x +ᵥ xFam L k' '' cellX a b L d = xFam L k '' xCopy a b L d k'' y0 y1 y2 := by
    rw [e1, image_image]
    simp only [h]
    ext w; constructor
    · rintro ⟨_, ⟨z, hz, rfl⟩, rfl⟩; exact ⟨z, hz, rfl⟩
    · rintro ⟨z, hz, rfl⟩; exact ⟨_, ⟨z, hz, rfl⟩, rfl⟩
  rw [e2, ← image_inter (xFam L k).injective, volume_isometry_image]; exact hb

