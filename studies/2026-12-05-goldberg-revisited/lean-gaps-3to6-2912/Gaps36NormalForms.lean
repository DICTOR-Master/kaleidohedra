import GoldbergRevisited.P4FamCert
/-!
# Lean gaps Parts III-VI (29 Dec 2026): completeness of three normal forms (Parts III and IV)

The entries prove "every member" for polygons in a normal form. Here: every polygon of the family is an image of the
normal form, for the three families whose defining conditions are equalities of vectors or turns by a fixed angle.

* `hexFam1_normalForm` (Part IV, first hexagon family: two opposite sides parallel and equal). Every strictly convex
  hexagon `V 0 … V 5` (counter-clockwise) with `V 3 - V 2 = V 5 - V 0` is the image of the gabled unit square
  `(0,0), (q,-e2), (1,0), (1,1), (p,1+e1), (0,1)` under the affine map `(x, y) ↦ V 0 + x (V 2 - V 0) + y (V 5 - V 0)`, which
  is invertible (positive determinant), with `0 < p, q < 1` and `e1, e2 > 0`: exactly the hypotheses of
  `goldberg8Ifam_image`.
* `hexFam3_normalForm` (Part IV, third family: `B = D = F = 120°`, `AB = BC`, `CD = DE`, `EF = FA`, written as: `C` is `A`
  turned by a third about `B`, `E` is `C` turned about `D`, `A` is `E` turned about `F`; `ζ` a primitive cube root of
  unity). Then `B, D, F` is an equilateral triangle, `F - B = -ζ (D - B)`, and in its frame the corners are those of
  `hex3Pts a1 a2`: `A = (a1, a2)`, `C = (a2, -a1 - a2)`, `E = (1 - a1 - a2, a1 + 1)`.
* `pentType4_normalForm` (Part III, pentagon type 4: two right angles with equal arms, written as quarter turns). Every
  such pentagon is the image of the normal form `0, b, 1, 1 - i (b - 1), i b` (`t4Pts`: `(0,0), (b1,b2), (1,0),
  (b2+1, 1-b1), (-b2, b1)`) under the similarity `z ↦ P0 + (P2 - P0) z`.

The families defined by a sum of angles (pentagon types 1, 2, 6 to 9, hexagon family 2) are not treated: see the README.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-- the gabled unit square, counter-clockwise (the base of `Octahedra.hexGableFam p q e1 e2`) -/
def gabledSquare (p q e1 e2 : ℝ) : Fin 6 → ℝ × ℝ := ![(0, 0), (q, -e2), (1, 0), (1, 1), (p, 1 + e1), (0, 1)]

/-- **first hexagon family, completeness of the normal form** -/
theorem hexFam1_normalForm (V : Fin 6 → ℝ × ℝ) (hpar : V 3 - V 2 = V 5 - V 0) (hc : Octahedra.ConvexPos6 V) :
    0 < ((V 2).1 - (V 0).1) * ((V 5).2 - (V 0).2) - ((V 2).2 - (V 0).2) * ((V 5).1 - (V 0).1) ∧
    ∃ p q e1 e2 : ℝ, 0 < p ∧ p < 1 ∧ 0 < q ∧ q < 1 ∧ 0 < e1 ∧ 0 < e2 ∧
      ∀ k, V k = V 0 + (gabledSquare p q e1 e2 k).1 • (V 2 - V 0) + (gabledSquare p q e1 e2 k).2 • (V 5 - V 0) := by
  have h3x : (V 3).1 = (V 2).1 + (V 5).1 - (V 0).1 := by
    have := congrArg Prod.fst hpar; simp only [Prod.fst_sub] at this; linarith
  have h3y : (V 3).2 = (V 2).2 + (V 5).2 - (V 0).2 := by
    have := congrArg Prod.snd hpar; simp only [Prod.snd_sub] at this; linarith
  have c02 := hc 0 2 (by decide) (by decide)
  have c05 := hc 0 5 (by decide) (by decide)
  have c13 := hc 1 3 (by decide) (by decide)
  have c32 := hc 3 2 (by decide) (by decide)
  have c40 := hc 4 0 (by decide) (by decide)
  have c43 := hc 4 3 (by decide) (by decide)
  have c52 := hc 5 2 (by decide) (by decide)
  simp only [Prod.fst_sub, Prod.snd_sub, Fin.isValue, zero_add, Fin.reduceAdd] at c02 c05 c13 c32 c40 c43 c52
  rw [h3x, h3y] at c13 c32 c43
  set D : ℝ := ((V 2).1 - (V 0).1) * ((V 5).2 - (V 0).2) - ((V 2).2 - (V 0).2) * ((V 5).1 - (V 0).1) with hD
  have hDpos : 0 < D := by rw [hD]; linarith
  refine ⟨hDpos, ?_⟩
  refine ⟨(((V 4).1 - (V 0).1) * ((V 5).2 - (V 0).2) - ((V 4).2 - (V 0).2) * ((V 5).1 - (V 0).1)) / D,
    (((V 1).1 - (V 0).1) * ((V 5).2 - (V 0).2) - ((V 1).2 - (V 0).2) * ((V 5).1 - (V 0).1)) / D,
    (((V 2).1 - (V 0).1) * ((V 4).2 - (V 0).2) - ((V 2).2 - (V 0).2) * ((V 4).1 - (V 0).1)) / D - 1,
    (((V 1).1 - (V 0).1) * ((V 2).2 - (V 0).2) - ((V 1).2 - (V 0).2) * ((V 2).1 - (V 0).1)) / D, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact div_pos (by linarith) hDpos
  · rw [div_lt_one hDpos, hD]; linarith
  · exact div_pos (by linarith) hDpos
  · rw [div_lt_one hDpos, hD]; linarith
  · rw [sub_pos, one_lt_div hDpos, hD]; linarith
  · exact div_pos (by linarith) hDpos
  · intro k
    have hD0 : D ≠ 0 := hDpos.ne'
    fin_cases k <;> ext <;> simp [gabledSquare, h3x, h3y] <;> (try field_simp) <;> (try rw [hD]) <;> ring

/-- **third hexagon family, completeness of the normal form** -/
theorem hexFam3_normalForm (A B C D E F ζ : ℂ) (hζ : ζ ^ 2 + ζ + 1 = 0)
    (h1 : C - B = ζ * (A - B)) (h2 : E - D = ζ * (C - D)) (h3 : A - F = ζ * (E - F))
    (a1 a2 : ℂ) (hA : A = B + a1 * (D - B) + a2 * (F - B)) :
    F - B = -ζ * (D - B) ∧ C = B + a2 * (D - B) + (-a1 - a2) * (F - B) ∧
      E = B + (1 - a1 - a2) * (D - B) + (a1 + 1) * (F - B) := by
  have hne : (1 : ℂ) - ζ ≠ 0 := by
    intro h
    have hz : ζ = 1 := by linear_combination -h
    rw [hz] at hζ; norm_num at hζ
  have key : (1 - ζ) * (F + ζ * D + ζ ^ 2 * B) = 0 := by
    linear_combination (-1 : ℂ) * h3 - ζ * h2 - ζ ^ 2 * h1 + A * (1 - ζ) * hζ
  have key' : F + ζ * D + ζ ^ 2 * B = 0 := (mul_eq_zero.1 key).resolve_left hne
  have hF : F - B = -ζ * (D - B) := by linear_combination key' - B * hζ
  have hC : C = B + a2 * (D - B) + (-a1 - a2) * (F - B) := by
    linear_combination h1 + ζ * hA - a2 * (D - B) * hζ + (ζ * a2 + a1 + a2) * hF
  refine ⟨hF, hC, ?_⟩
  linear_combination h2 + ζ * hC + (a1 + a2) * (D - B) * hζ - (ζ * (a1 + a2) + a1 + 1) * hF

/-- **pentagon type 4, completeness of the normal form** -/
theorem pentType4_normalForm (P0 P1 P2 P3 P4 : ℂ) (h02 : P2 ≠ P0)
    (hA : P4 - P0 = Complex.I * (P1 - P0)) (hC : P3 - P2 = -Complex.I * (P1 - P2)) :
    ∃ b : ℂ, P1 = P0 + (P2 - P0) * b ∧ P2 = P0 + (P2 - P0) * 1 ∧
      P3 = P0 + (P2 - P0) * (1 - Complex.I * (b - 1)) ∧ P4 = P0 + (P2 - P0) * (Complex.I * b) := by
  have hs : P2 - P0 ≠ 0 := sub_ne_zero.2 h02
  refine ⟨(P1 - P0) / (P2 - P0), ?_, by ring, ?_, ?_⟩
  · field_simp; ring
  · have e : (P2 - P0) * ((P1 - P0) / (P2 - P0)) = P1 - P0 := by field_simp
    linear_combination hC + Complex.I * e
  · have e : (P2 - P0) * ((P1 - P0) / (P2 - P0)) = P1 - P0 := by field_simp
    linear_combination hA - Complex.I * e

/-- control: without the parallel sides the conclusion fails (the corner `V 3` is not `V 2 + V 5 - V 0`) -/
theorem hexFam1_control : ¬ ∀ V : Fin 6 → ℝ × ℝ, Octahedra.ConvexPos6 V →
    V 3 = V 0 + (1 : ℝ) • (V 2 - V 0) + (1 : ℝ) • (V 5 - V 0) := by
  intro h
  have hc : Octahedra.ConvexPos6 ![(0, 0), (1, -1), (2, 0), (3, 2), (1, 3), (0, 1)] := by
    intro i j h1 h2
    fin_cases i <;> fin_cases j <;> first | (exfalso; exact h1 rfl) | (exfalso; exact h2 rfl) | (simp <;> norm_num)
  have := congrArg Prod.fst (h _ hc)
  simp at this

end GoldbergRevisited
