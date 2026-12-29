import GoldbergRevisited.P4FamCert
/-!
# Lean gaps Parts III-VI (29 Dec 2026): completeness of the normal forms of pentagon types 3 and 5 (Part III)

`ζ` is a primitive sixth root of unity (`ζ² - ζ + 1 = 0`, the turn by 60°); `1 - ζ` is its conjugate.

* `pentType5_normalForm` (type 5: an angle of 60° with equal arms at `Q0`, an angle of 120° with equal arms at `Q2`,
  written as turns). Every such pentagon is the image of the normal form `0, 1 - ζ, c, (1 + ζ) c - 1, 1` (`t5S c1 c2`:
  `(0,0), (1/2, -√3/2), (c1, c2), (3c1/2 - √3c2/2 - 1, √3c1/2 + 3c2/2), (1, 0)`) under the similarity
  `z ↦ Q0 + (Q4 - Q0) z`.
* `pentType3_normalForm` (type 3: an angle of 120° with equal arms at `P0`; angles of 120° at `P2` and `P3`; the side
  `P2P3` as long as `P1P2` and `P3P4` together: the three sides are `s u`, `(s + t) ζ u`, `t ζ² u`). Every such pentagon is
  the image of the normal form `0, -1 + e (1 - ζ), -ζ, 1 - ζ, (1 - ζ) + e ζ` (`t3S e`: `(0,0), (e/2 - 1, -√3e/2),
  (-1/2, -√3/2), (1/2, -√3/2), (e/2 + 1/2, √3e/2 - √3/2)`) with `e = t / (s + t)` under the similarity
  `z ↦ P0 + (s + t) ζ u z`.

With Claude (Anthropic).
-/
namespace GoldbergRevisited

/-- **pentagon type 5, completeness of the normal form** -/
theorem pentType5_normalForm (Q0 Q1 Q2 Q3 Q4 ζ : ℂ) (hζ : ζ ^ 2 - ζ + 1 = 0) (h04 : Q4 ≠ Q0)
    (h1 : Q1 - Q0 = (1 - ζ) * (Q4 - Q0)) (h2 : Q3 - Q2 = -ζ * (Q1 - Q2)) :
    ∃ c : ℂ, Q1 = Q0 + (Q4 - Q0) * (1 - ζ) ∧ Q2 = Q0 + (Q4 - Q0) * c ∧
      Q3 = Q0 + (Q4 - Q0) * ((1 + ζ) * c - 1) ∧ Q4 = Q0 + (Q4 - Q0) * 1 := by
  have hs : Q4 - Q0 ≠ 0 := sub_ne_zero.2 h04
  have e : (Q4 - Q0) * ((Q2 - Q0) / (Q4 - Q0)) = Q2 - Q0 := by field_simp
  refine ⟨(Q2 - Q0) / (Q4 - Q0), ?_, ?_, ?_, by ring⟩
  · linear_combination h1
  · linear_combination -e
  · linear_combination h2 - ζ * h1 - (1 + ζ) * e + (Q4 - Q0) * hζ

/-- **pentagon type 3, completeness of the normal form** (written without the division: `w = (s + t) ζ u`, `w e = t ζ u`) -/
theorem pentType3_normalForm' (P0 P1 P2 P3 P4 ζ s t u : ℂ) (hζ : ζ ^ 2 - ζ + 1 = 0)
    (h0 : P1 - P0 = ζ * (P0 - P4)) (h1 : P2 - P1 = s * u) (h2 : P3 - P2 = (s + t) * ζ * u) (h3 : P4 - P3 = t * ζ ^ 2 * u) :
    P1 = P0 + ζ * u * (-(s + t) + t * (1 - ζ)) ∧ P2 = P0 - (s + t) * ζ ^ 2 * u ∧
      P3 = P0 + (s + t) * ζ * u * (1 - ζ) ∧ P4 = P0 + ζ * u * ((s + t) * (1 - ζ) + t * ζ) := by
  have hne : (1 : ℂ) + ζ ≠ 0 := by
    intro h
    have hz : ζ = -1 := by linear_combination h
    rw [hz] at hζ; norm_num at hζ
  refine ⟨mul_left_cancel₀ hne ?_, mul_left_cancel₀ hne ?_, mul_left_cancel₀ hne ?_, mul_left_cancel₀ hne ?_⟩
  · linear_combination h0 - ζ * h1 - ζ * h2 - ζ * h3
  · linear_combination h0 + h1 - ζ * h2 - ζ * h3 + s * u * (ζ + 1) * hζ
  · linear_combination h0 + h1 + h2 - ζ * h3 + s * u * (ζ + 1) * hζ
  · linear_combination h0 + h1 + h2 + h3 + s * u * (ζ + 1) * hζ

/-- **pentagon type 3, completeness of the normal form** -/
theorem pentType3_normalForm (P0 P1 P2 P3 P4 ζ s t u : ℂ) (hζ : ζ ^ 2 - ζ + 1 = 0) (hst : s + t ≠ 0)
    (h0 : P1 - P0 = ζ * (P0 - P4)) (h1 : P2 - P1 = s * u) (h2 : P3 - P2 = (s + t) * ζ * u) (h3 : P4 - P3 = t * ζ ^ 2 * u) :
    P1 = P0 + (s + t) * ζ * u * (-1 + t / (s + t) * (1 - ζ)) ∧ P2 = P0 + (s + t) * ζ * u * (-ζ) ∧
      P3 = P0 + (s + t) * ζ * u * (1 - ζ) ∧ P4 = P0 + (s + t) * ζ * u * ((1 - ζ) + t / (s + t) * ζ) := by
  obtain ⟨a, b, c, d⟩ := pentType3_normalForm' P0 P1 P2 P3 P4 ζ s t u hζ h0 h1 h2 h3
  have e : (s + t) * (t / (s + t)) = t := by field_simp
  refine ⟨?_, ?_, c, ?_⟩
  · rw [a]; linear_combination -(ζ * u * (1 - ζ)) * e
  · rw [b]; ring
  · rw [d]; linear_combination -(ζ * u * ζ) * e

end GoldbergRevisited
