import KeyedStackings.MetalTheorem
open KeyedStackings
-- expected to FAIL: the TRD sits exactly at h layers, not at c layers
theorem neg {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i = rd ∨ τ i = trd)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ k m n, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE ∧
        (τ i = trd ↔ letter a k = false)) ∧
      ∀ k m n, ∃! i, M i '' (τ i).set = Φ '' localCell (metalSites a) 1 (metalSite a k m n).toE :=
  metal_tiling_is_stacking' τ M hτ hP i0
