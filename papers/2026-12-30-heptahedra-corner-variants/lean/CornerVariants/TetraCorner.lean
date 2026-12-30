import CornerVariants.Corollary2
import CornerVariants.Shared

/-!
# Corollary 2 applied: the tetrahedron's corner variant

The regular tetrahedron with corners `(1, 1, 1), e₁, e₂, e₃` (Shared.lean) by its four face planes
`x + y + z ≥ 1`, `x + y - z ≤ 1`, `x - y + z ≤ 1`, `-x + y + z ≤ 1`; apex the corner `(1, 1, 1)`. The only face not containing it
is `e₁e₂e₃`, one triangle. Every hypothesis of `corollary2` is checked from the face planes (`tetra_corner`), so the conclusions
hold for this set: one cone, the whole solid, and Theorem 1 for its growth. A check that the hypotheses of Corollary 2 can be
met by a solid of the paper, and the corner variant of T in full.

With Claude (Anthropic).
-/

namespace CornerVariants

open Finset

/-- The linear form `x ↦ n · x`. -/
noncomputable def dotL (n : R3) : R3 →ₗ[ℝ] ℝ where
  toFun x := n 0 * x 0 + n 1 * x 1 + n 2 * x 2
  map_add' x y := by simp only [Pi.add_apply]; ring
  map_smul' r x := by simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring

/-- Outer normals of the four faces. -/
noncomputable def tN : Fin 4 → R3 := ![P3 (-1) (-1) (-1), P3 1 1 (-1), P3 1 (-1) 1, P3 (-1) 1 1]

noncomputable def tL (f : Fin 4) : R3 →ₗ[ℝ] ℝ := dotL (tN f)

def tH : Fin 4 → ℝ := ![-1, 1, 1, 1]

lemma tL_apply (f : Fin 4) (x : R3) : tL f x = tN f 0 * x 0 + tN f 1 * x 1 + tN f 2 * x 2 := rfl

lemma mem_tpoly {x : R3} : x ∈ poly tL tH ↔ -x 0 - x 1 - x 2 ≤ -1 ∧ x 0 + x 1 - x 2 ≤ 1 ∧ x 0 - x 1 + x 2 ≤ 1 ∧
    -x 0 + x 1 + x 2 ≤ 1 := by
  constructor
  · intro hx
    have h0 := hx 0; have h1 := hx 1; have h2 := hx 2; have h3 := hx 3
    simp only [tL_apply, tN, tH, P3, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons] at h0 h1 h2 h3
    refine ⟨by linarith, by linarith, by linarith, by linarith⟩
  · rintro ⟨h0, h1, h2, h3⟩ f
    fin_cases f <;>
      simp only [tL_apply, tN, tH, P3, Fin.zero_eta, Fin.mk_one, Fin.reduceFinMk, Matrix.cons_val_zero,
        Matrix.cons_val_one, Matrix.cons_val_two, Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons] <;>
      linarith

/-- The triangle `e₁e₂e₃`. -/
noncomputable def tX : Unit → Fin 3 → R3 := fun _ => ![P3 1 0 0, P3 0 1 0, P3 0 0 1]

/-- **The tetrahedron's corner variant satisfies Corollary 2**, so it is one cone, the whole solid, and grows by Theorem 1. -/
theorem tetra_corner :
    (poly tL tH = ⋃ k, tet (P3 1 1 1) (tX k)) ∧
    (∀ k k' x, x ∈ scone (P3 1 1 1) (tX k) → x ∈ scone (P3 1 1 1) (tX k') → k = k') ∧
    (∀ k, ∀ s t r : ℝ, s • stp (P3 1 1 1) (tX k) 0 + t • stp (P3 1 1 1) (tX k) 1 + r • stp (P3 1 1 1) (tX k) 2 = 0 →
      s = 0 ∧ t = 0 ∧ r = 0) ∧
    (∀ (p p' : Piece Unit) (x : R3), x ∈ pieceOpen (P3 1 1 1) tX p → x ∈ pieceOpen (P3 1 1 1) tX p' → p = p') ∧
    (∀ (d : ℕ) (y : R3), y ∈ poly tL tH → ∀ μ : ℝ, 0 ≤ μ → μ ≤ 2 * (d + 1) / 3 →
      ∃ q : Piece Unit, q.shell ≤ d ∧ P3 1 1 1 + μ • (y - P3 1 1 1) ∈ pieceSet (P3 1 1 1) tX q) := by
  refine corollary2 tL tH ?bdd (P3 1 1 1) ?hA tX (fun _ => 0) ?far ?on ?inP ?cov ?rel ?aff ?span ?facet
  case bdd =>
    intro v hv
    have h0 := hv 0; have h1 := hv 1; have h2 := hv 2; have h3 := hv 3
    simp only [tL_apply, tN, P3, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
      Matrix.cons_val_three, Matrix.tail_cons, Matrix.head_cons] at h0 h1 h2 h3
    ext i; fin_cases i <;> simp <;> linarith
  case hA => rw [mem_tpoly]; simp [P3]
  case far => intro _; simp [tL_apply, tN, tH, P3]
  case on =>
    intro _ i; fin_cases i <;> simp [tL_apply, tN, tH, tX, P3]
  case inP =>
    intro _ i; fin_cases i <;> simp only [tX] <;> rw [mem_tpoly] <;> simp [P3]
  case cov =>
    intro f hf y hy hyf
    rw [mem_tpoly] at hy
    fin_cases f
    · refine ⟨(), rfl, ![y 0, y 1, y 2], ?_, ?_, ?_⟩
      · simp only [tL_apply, tN, tH, P3, Fin.zero_eta, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons] at hyf
        intro i; fin_cases i <;> simp <;> linarith
      · simp only [tL_apply, tN, tH, P3, Fin.zero_eta, Matrix.cons_val_zero, Matrix.cons_val_one,
          Matrix.cons_val_two, Matrix.tail_cons, Matrix.head_cons] at hyf
        simp only [Fin.sum_univ_three, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
          Matrix.tail_cons, Matrix.head_cons]
        linarith
      · ext i; fin_cases i <;> simp [Fin.sum_univ_three, tX, P3]
    all_goals (exfalso; simp [tL_apply, tN, tH, P3] at hf)
  case rel => intro k k' _ _ _ _; rfl
  case aff =>
    intro _ w hw hw0 i
    have e0 := congrFun hw0 0; have e1 := congrFun hw0 1; have e2 := congrFun hw0 2
    simp [Fin.sum_univ_three, tX, P3] at e0 e1 e2
    fin_cases i <;> simpa
  case span =>
    intro _ v
    refine ⟨![v 0 + -((v 0 + v 1 + v 2) / 2), v 1 + -((v 0 + v 1 + v 2) / 2), v 2 + -((v 0 + v 1 + v 2) / 2)], ?_⟩
    ext i; fin_cases i <;> simp [Fin.sum_univ_three, tX, P3] <;> ring
  case facet =>
    intro f g hf hg hne
    exfalso
    fin_cases f <;> fin_cases g <;> simp_all [tL_apply, tN, tH, P3]

end CornerVariants
