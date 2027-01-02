import Mathlib
import DodAngles.Theorem1

/-!
# Lemma 8(a): a function of small mean has a small mixed difference

If `Σ_{n<N} |f(n)| = o(N²)`, then `Δ_f(N; 𝒬) = o(N²)` for every quadruple of residues: each of the four row sums
of `Δ_f` is at most `Σ_{n<N} |f(n)|` in absolute value (`rowSum_abs_le`, `lemma8a`).

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.Lemma8a

open DodAngles.FormulaTerm DodAngles.FormulaMixed

lemma rowSum_abs_le (f : ℕ → ℝ) (p p' r s N : ℕ) : |rowSum f p p' r s N| ≤ ∑ n ∈ range N, |f n| := by
  unfold rowSum
  refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum fun n _ => ?_)
  split_ifs <;> simp

/-- **Lemma 8(a).** -/
theorem lemma8a (f : ℕ → ℝ) (h : FormulaMixed.Small (fun N => ∑ n ∈ range N, |f n|)) (p p' r1 r2 s1 s2 : ℕ) :
    FormulaMixed.Small (mixD f p p' r1 r2 s1 s2) := by
  have h4 : FormulaMixed.Small (fun N => 4 * ∑ n ∈ range N, |f n|) := by
    unfold FormulaMixed.Small at *
    simpa [mul_div_assoc] using h.const_mul 4
  refine FormulaMixed.Small.of_abs_le h4 (fun N => ?_)
  have a1 := rowSum_abs_le f p p' r1 s1 N
  have a2 := rowSum_abs_le f p p' r2 s1 N
  have a3 := rowSum_abs_le f p p' r1 s2 N
  have a4 := rowSum_abs_le f p p' r2 s2 N
  have hs : 0 ≤ ∑ n ∈ range N, |f n| := sum_nonneg fun n _ => abs_nonneg _
  rw [abs_of_nonneg (by positivity : (0 : ℝ) ≤ 4 * ∑ n ∈ range N, |f n|)]
  unfold mixD
  rw [abs_le] at a1 a2 a3 a4 ⊢
  constructor <;> linarith [a1.1, a1.2, a2.1, a2.2, a3.1, a3.2, a4.1, a4.2]

end DodAngles.Lemma8a
