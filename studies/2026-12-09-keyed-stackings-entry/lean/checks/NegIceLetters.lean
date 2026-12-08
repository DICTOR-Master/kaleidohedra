import KeyedStackings.IceTheorem
open KeyedStackings
-- expected to FAIL: the letters of an atom's cell in the wrong order
theorem neg {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a (if up then j + 1 else j - 1), letter a j)) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE :=
  ice_tiling_is_stacking' τ M hτ hP i0
