import Mathlib
/-! Negative control (must FAIL): the dimension-5 impossibility transplanted to dimension 3, where a simplex exists. -/
namespace DictoDiamondNeg
def dot {n : ℕ} (v w : Fin n → ℤ) : ℤ := ∑ i, v i * w i
def three : List (Fin 3 → ℤ) :=
  ((List.finRange 8).filter fun m => (List.finRange 3).countP (fun i => m.val.testBit i.val) = 2).map
    fun m i => if m.val.testBit i.val then -1 else 1
theorem no_simplex_three_FALSE :
    ∀ S ∈ three.sublistsLen 3, ¬ (S.Pairwise fun a b => dot a b = -1) := by
  decide +kernel
end DictoDiamondNeg
