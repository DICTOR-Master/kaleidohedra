import Mathlib
import DodAngles.Lemma8cB
import DodAngles.AShift

/-!
# Lemma 8(b) for `B(n)`

As `AShift`: with the hypotheses `PSide`, `Δ_B(N) = o(N²)` for every `s₁, s₂` (`B_small`): `B(n)` differs from
`Σ_{i,j} Z^B_{ij}(n)` by at most 13500 (`B_split`), each `Z^B_{ij}` has a small mixed difference (`lemma8bB`,
`lemma8cB`), and a bounded function has a small mixed difference (Lemma 8(a)). `B_small_shift`: the same at the
residues of `𝒬₁` (`AShift.pside_shift`).

With Claude (Anthropic).
-/

open Finset Filter

namespace DodAngles.BShift

open DodAngles.AnDef DodAngles.BnDef DodAngles.Lemma8b DodAngles.Lemma8bB DodAngles.Lemma8cB DodAngles.FormulaMixed
  DodAngles.Lemma8a DodAngles.AShift

/-- **Lemma 8(b) for `B`.** -/
theorem B_small (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) :
    Small (mixD (fun n => (Bcnt n : ℝ)) p p' r1 r2 s1 s2) := by
  -- the pair terms
  have hZ : Small (mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ)) p p' r1 r2 s1 s2) := by
    have : mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ)) p p' r1 r2 s1 s2 =
        fun N => ∑ i : Fin 5, ∑ j : Fin 5, mixD (fun n => (ZB i j n : ℝ)) p p' r1 r2 s1 s2 N := by
      funext N
      rw [mixD_sum]
      exact sum_congr rfl (fun i _ => mixD_sum _ _ _ _ _ _ _ _ _)
    rw [this]
    refine small_sum _ _ (fun i _ => small_sum _ _ (fun j _ => ?_))
    by_cases hij : i = j
    · subst hij; exact lemma8cB i p p' r1 r2 s1 s2 hP
    · exact lemma8bB i j hij p p' r1 r2 s1 s2 hP
  -- the bounded difference
  have hD : Small (mixD (fun n => ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)) p p' r1 r2 s1 s2) := by
    refine lemma8a _ (small_of_bound _ 13500 0 (Eventually.of_forall fun N => ?_)) _ _ _ _ _ _
    have hb : ∀ n, |∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)| ≤ 13500 := by
      intro n
      obtain ⟨h1, h2⟩ := B_split n
      have e1 : ((∑ i : Fin 5, ∑ j : Fin 5, ZB i j n : ℕ) : ℝ) = ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) := by
        push_cast; rfl
      have h1' : (Bcnt n : ℝ) ≤ ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) := by rw [← e1]; exact_mod_cast h1
      have h2' : ∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) ≤ (Bcnt n : ℝ) + 13500 := by rw [← e1]; exact_mod_cast h2
      rw [abs_le]; constructor <;> linarith
    have hs : 0 ≤ ∑ n ∈ range N, |∑ i : Fin 5, ∑ j : Fin 5, (ZB i j n : ℝ) - (Bcnt n : ℝ)| :=
      sum_nonneg (fun _ _ => abs_nonneg _)
    rw [abs_of_nonneg hs]
    calc _ ≤ ∑ n ∈ range N, (13500 : ℝ) := sum_le_sum (fun n _ => hb n)
      _ = 13500 * N + 0 := by simp [mul_comm]
  refine (hZ.sub hD).congr' (Eventually.of_forall fun N => ?_)
  rw [← mixD_sub]
  congr 1
  funext n
  ring

/-- **`B` on `𝒬₁`**, in the shape of `GoldenSeparation.shifted`. -/
theorem B_small_shift (P p p' c c' : ℕ) (hP1 : 1 ≤ P) (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p')
    (hP : 2 * P + 5 < p) (hF : DodAngles.Theorem1.FormsAvoid p (c + P)) :
    Small (mixD (fun n => (Bcnt n : ℝ)) p p' (P % p) ((c + P) % p) ((p' - 1 + P) % p') ((c' + P) % p')) :=
  B_small p p' _ _ _ _ (pside_shift P p p' c hP1 hp hp' hpp hP hF)

end DodAngles.BShift
