import Mathlib

/-!
# The octahedron's fourth harmonic: `F₄(π/4) = 3 − π`, so `c₄ = π − 3` (sonar spectrum study)

`F_k(β) = ∫₀^β cos(kψ) sec²ψ dψ` and, for the octahedron (`N = 4`), `c_k = (−1)^{k/N} cot(π/N) F_k(π/N)`.
Here: the integral, exactly, by the antiderivative `tan ψ − 4ψ + 2 sin 2ψ`; the limit measure itself (equidistribution
of the reduced pairs) is the study's hand proof and is not formalised. With Claude (Anthropic).
-/

open Real intervalIntegral

namespace HeptaCounts.Sonar

lemma cos_ne_zero_of_mem {x : ℝ} (hx : x ∈ Set.uIcc 0 (π / 4)) : cos x ≠ 0 := by
  rw [Set.uIcc_of_le (by positivity)] at hx
  apply (cos_pos_of_mem_Ioo ⟨_, _⟩).ne'
  · linarith [hx.1, pi_pos]
  · linarith [hx.2, pi_pos]

/-- `∫₀^{π/4} cos 4ψ sec²ψ dψ = 3 − π`. -/
theorem F4_octahedron : ∫ x in (0 : ℝ)..π / 4, cos (4 * x) / cos x ^ 2 = 3 - π := by
  have hderiv : ∀ x ∈ Set.uIcc 0 (π / 4),
      HasDerivAt (fun x => tan x - 4 * x + 2 * sin (2 * x)) (cos (4 * x) / cos x ^ 2) x := by
    intro x hx
    have hc := cos_ne_zero_of_mem hx
    have h1 := hasDerivAt_tan hc
    have h2 : HasDerivAt (fun x : ℝ => 4 * x) 4 x := by simpa using (hasDerivAt_id x).const_mul 4
    have h3 : HasDerivAt (fun x => 2 * sin (2 * x)) (2 * (cos (2 * x) * 2)) x := by
      have := ((hasDerivAt_id x).const_mul 2).sin
      simpa using this.const_mul 2
    have := (h1.sub h2).add h3
    convert this using 1
    have e1 : cos (4 * x) = 8 * cos x ^ 4 - 8 * cos x ^ 2 + 1 := by
      rw [show 4 * x = 2 * (2 * x) by ring, cos_two_mul, cos_two_mul]; ring
    rw [e1, cos_two_mul]; field_simp; ring
  have hcont : ContinuousOn (fun x => cos (4 * x) / cos x ^ 2) (Set.uIcc 0 (π / 4)) := by
    apply ContinuousOn.div (by fun_prop) (by fun_prop)
    intro x hx; exact pow_ne_zero 2 (cos_ne_zero_of_mem hx)
  rw [integral_eq_sub_of_hasDerivAt hderiv hcont.intervalIntegrable]
  simp only [tan_pi_div_four, tan_zero, mul_zero, sin_zero, sub_zero, add_zero]
  rw [show 2 * (π / 4) = π / 2 by ring, sin_pi_div_two]; ring

/-- `c₄ = (−1)^{4/4} cot(π/4) F₄(π/4) = π − 3`. -/
theorem c4_octahedron :
    (-1 : ℝ) ^ (4 / 4) * (cos (π / 4) / sin (π / 4)) * ∫ x in (0 : ℝ)..π / 4, cos (4 * x) / cos x ^ 2
      = π - 3 := by
  rw [F4_octahedron, cos_pi_div_four, sin_pi_div_four, div_self (by positivity)]
  norm_num

end HeptaCounts.Sonar

#print axioms HeptaCounts.Sonar.c4_octahedron
