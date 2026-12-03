module

public import Mathlib
public import LoopEquality.Enum

@[expose] public section

/-!
# Splitting arcs

`ext_add`: the extensions by `m + n` steps are the extensions by `n` steps of the extensions by `m` steps, in order. Used to
check long arc tables piece by piece (Data20T).

With Claude (Anthropic).
-/

namespace LoopEqualityProof

theorem ext_add (σ : ℤ → ZMod 3) (k : ℤ) (m n : ℕ) (p : List Atom) :
    ext σ k (m + n) p = (ext σ k m p).flatMap (ext σ k n) := by
  induction m generalizing p with
  | zero => simp [ext]
  | succ m ih =>
    cases p with
    | nil => rw [show m + 1 + n = (m + n) + 1 by omega]; simp [ext]
    | cons h r =>
      rw [show m + 1 + n = (m + n) + 1 by omega]
      simp only [ext, List.flatMap_assoc]
      congr 1; funext x; split_ifs <;> simp [ih]

end LoopEqualityProof
