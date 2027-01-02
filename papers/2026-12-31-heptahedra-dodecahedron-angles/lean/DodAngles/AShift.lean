import Mathlib
import DodAngles.Lemma8c
import DodAngles.Lemma8a

/-!
# Lemma 8(b) for `A(n)`

With the hypotheses `PSide` (different primes `p, p′`, `p > 3`, residues `r₁, r₂ < p` at which no form vanishes
modulo `p`), `Δ_A(N) = o(N²)` for every `s₁, s₂` (`A_small`): `A(n)` differs from `Σ_{i,j} Z_{ij}(n)` by at most
6912 (`A_split`), each `Z_{ij}` has a small mixed difference (`lemma8b`, `lemma8c`), and a bounded function has a
small mixed difference (Lemma 8(a)).

With Claude (Anthropic).
-/

open Finset Filter

namespace DodAngles.AShift

open DodAngles.AnDef DodAngles.Lemma8b DodAngles.Lemma8c DodAngles.FormulaMixed DodAngles.Lemma8a

lemma mixD_sum {ι : Type*} (s : Finset ι) (f : ι → ℕ → ℝ) (p p' r1 r2 s1 s2 N : ℕ) :
    mixD (fun n => ∑ k ∈ s, f k n) p p' r1 r2 s1 s2 N = ∑ k ∈ s, mixD (f k) p p' r1 r2 s1 s2 N := by
  simp only [mixD_weight, mul_sum]
  exact sum_comm

lemma mixD_sub (f g : ℕ → ℝ) (p p' r1 r2 s1 s2 N : ℕ) :
    mixD (fun n => f n - g n) p p' r1 r2 s1 s2 N = mixD f p p' r1 r2 s1 s2 N - mixD g p p' r1 r2 s1 s2 N := by
  simp only [mixD_weight, ← sum_sub_distrib]
  refine sum_congr rfl (fun n _ => by ring)

/-- **Lemma 8(b) for `A`.** -/
theorem A_small (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) :
    Small (mixD (fun n => (Acnt n : ℝ)) p p' r1 r2 s1 s2) := by
  -- the pair terms
  have hZ : Small (mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ)) p p' r1 r2 s1 s2) := by
    have : mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ)) p p' r1 r2 s1 s2 =
        fun N => ∑ i : Fin 5, ∑ j : Fin 5, mixD (fun n => (Z i j n : ℝ)) p p' r1 r2 s1 s2 N := by
      funext N
      rw [mixD_sum]
      exact sum_congr rfl (fun i _ => mixD_sum _ _ _ _ _ _ _ _ _)
    rw [this]
    refine small_sum _ _ (fun i _ => small_sum _ _ (fun j _ => ?_))
    by_cases hij : i = j
    · subst hij; exact lemma8c i p p' r1 r2 s1 s2 hP
    · exact lemma8b i j hij p p' r1 r2 s1 s2 hP
  -- the bounded difference
  have hD : Small (mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)) p p' r1 r2 s1 s2) := by
    refine lemma8a _ (small_of_bound _ 6912 0 (Eventually.of_forall fun N => ?_)) _ _ _ _ _ _
    have hb : ∀ n, |∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)| ≤ 6912 := by
      intro n
      obtain ⟨h1, h2⟩ := A_split n
      have e1 : ((∑ i : Fin 5, ∑ j : Fin 5, Z i j n : ℕ) : ℝ) = ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) := by
        push_cast; rfl
      have h1' : (Acnt n : ℝ) ≤ ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) := by rw [← e1]; exact_mod_cast h1
      have h2' : ∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) ≤ (Acnt n : ℝ) + 6912 := by rw [← e1]; exact_mod_cast h2
      rw [abs_le]; constructor <;> linarith
    have hs : 0 ≤ ∑ n ∈ range N, |∑ i : Fin 5, ∑ j : Fin 5, (Z i j n : ℝ) - (Acnt n : ℝ)| :=
      sum_nonneg (fun _ _ => abs_nonneg _)
    rw [abs_of_nonneg hs]
    calc _ ≤ ∑ n ∈ range N, (6912 : ℝ) := sum_le_sum (fun n _ => hb n)
      _ = 6912 * N + 0 := by simp [mul_comm]
  refine (hZ.sub hD).congr' (Eventually.of_forall fun N => ?_)
  rw [← mixD_sub]
  congr 1
  funext n
  ring

end DodAngles.AShift
