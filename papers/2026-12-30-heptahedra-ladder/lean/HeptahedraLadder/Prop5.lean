module

public import Mathlib
public import HeptahedraLadder.QSymm

@[expose] public section

/-!
# Proposition 5, zonotope route: no fourth vector for the C, I and D parallelepipeds

DICTO, *From Cube to C60* (draft of 30 December 2026), Proposition 5: "Zonotope route, exhaustive: no fourth
vector makes all four triples congruent to the C, I or D parallelepiped."

A triple `(u₀, u₁, u₂)` is congruent to the triple `(e₀, e₁, e₂)` spanning a parallelepiped (`EdgeCongr`) when an
orthogonal map carries each `uᵢ` to `± e_{σ i}` for a permutation `σ`: the edges at a corner, up to order and
direction. A fourth vector `w` for `e` (`FourthVector`) makes the three new triples `(e₀, e₁, w)`, `(e₀, e₂, w)`,
`(e₁, e₂, w)` congruent to `e` (the fourth triple is `e` itself).

* `cPar`: the C parallelepiped (face centre `(1,0,0)`, `(1,1,1)`, `(1,1,−1)`; Proposition 6 with `c = 0`);
* `iPar`: the I parallelepiped, the prolate golden rhombohedron on the icosahedron face `(0,1,φ)`, `(0,−1,φ)`,
  `(φ,0,1)`;
* `dPar`: the D parallelepiped of Proposition 6, `C = λX₁`, `v = μ(X₁+X₂+X₃)`, `v′ = μ(X₁+X₂+X₄)`, with
  `λ = (5+√5)/10 = (2+φ)/5`, `μ = 1/φ² = 2−φ`, `X₄ = (1/φ)(X₁+X₂) − X₃ = (−φ,0,1)`.

Theorems `no_fourth_C`, `no_fourth_I`, `no_fourth_D`; control `fourth_T`: the T parallelepiped (three of the
four body diagonals `d`) has the fourth vector `d₃` (Theorem 2's `R4`).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Matrix

/-- `u` is congruent to `e` edge for edge: an orthogonal map carries `u i` to `± e (σ i)`. -/
def EdgeCongr (u e : Fin 3 → R3) : Prop :=
  ∃ A : Matrix (Fin 3) (Fin 3) ℝ, A.transpose * A = 1 ∧ ∃ σ : Equiv.Perm (Fin 3), ∃ ε : Fin 3 → ℝ,
    (∀ i, ε i = 1 ∨ ε i = -1) ∧ ∀ i, A *ᵥ u i = ε i • e (σ i)

/-- `w` is a fourth vector for `e`: the three triples containing `w` are congruent to `e`. -/
def FourthVector (e : Fin 3 → R3) (w : R3) : Prop :=
  EdgeCongr ![e 0, e 1, w] e ∧ EdgeCongr ![e 0, e 2, w] e ∧ EdgeCongr ![e 1, e 2, w] e

/-- The golden ratio. -/
noncomputable def phiG : ℝ := (1 + √5) / 2

lemma phiG_sq : phiG ^ 2 = phiG + 1 := by
  have h := Real.sq_sqrt (show (0 : ℝ) ≤ 5 by norm_num)
  simp only [phiG]; linear_combination h / 4

lemma phiG_bounds : 1 < phiG ∧ phiG < 2 := by
  have h5 : (2 : ℝ) < √5 := by
    rw [show (2 : ℝ) = √4 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  have h5' : √5 < 3 := by
    rw [show (3 : ℝ) = √9 by rw [show (9 : ℝ) = 3 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  simp only [phiG]; constructor <;> linarith

/-- The C parallelepiped. -/
def cPar : Fin 3 → R3 := ![![1, 0, 0], ![1, 1, 1], ![1, 1, -1]]

/-- The I parallelepiped (prolate golden rhombohedron). -/
noncomputable def iPar : Fin 3 → R3 := ![![0, 1, phiG], ![0, -1, phiG], ![phiG, 0, 1]]

/-- The D parallelepiped of Proposition 6. -/
noncomputable def dPar : Fin 3 → R3 :=
  ![((2 + phiG) / 5) • ![0, 1, phiG], (2 - phiG) • ![phiG, 0, 2 * phiG + 1], (2 - phiG) • ![-phiG, 0, 2 * phiG + 1]]

lemma dotR_smul' (a b : ℝ) (x y : R3) : dotR (a • x) (b • y) = a * b * dotR x y := by
  simp only [dotR, Pi.smul_apply, smul_eq_mul]; ring

/-- What a congruence keeps: the dot products up to the signs `ε`. -/
lemma congr_dots {u e : Fin 3 → R3} (h : EdgeCongr u e) :
    ∃ σ : Equiv.Perm (Fin 3), ∃ ε : Fin 3 → ℝ, (∀ i, ε i * ε i = 1) ∧
      ∀ i j, dotR (u i) (u j) = ε i * ε j * dotR (e (σ i)) (e (σ j)) := by
  obtain ⟨A, hA, σ, ε, hε, he⟩ := h
  refine ⟨σ, ε, fun i => by rcases hε i with h | h <;> rw [h] <;> norm_num, fun i j => ?_⟩
  rw [← orth_dot hA, he, he, dotR_smul']

lemma congr_norms {u e : Fin 3 → R3} (h : EdgeCongr u e) :
    ∃ σ : Equiv.Perm (Fin 3), ∀ i, dotR (u i) (u i) = dotR (e (σ i)) (e (σ i)) := by
  obtain ⟨σ, ε, hε, hd⟩ := congr_dots h
  exact ⟨σ, fun i => by rw [hd, hε, one_mul]⟩

/-- Norms alone: if `|e₁| = |e₂| ≠ |e₀|`, no fourth vector exists. -/
theorem no_fourth_of_norms (e : Fin 3 → R3) (hbc : dotR (e 1) (e 1) = dotR (e 2) (e 2))
    (ha : dotR (e 0) (e 0) ≠ dotR (e 1) (e 1)) (w : R3) : ¬ FourthVector e w := by
  rintro ⟨h1, -, h3⟩
  -- triple `(e₁, e₂, w)`: `w` carries the norm of `e₀`
  have hw : dotR w w = dotR (e 0) (e 0) := by
    obtain ⟨σ, hN⟩ := congr_norms h3
    obtain ⟨i, hi⟩ : ∃ i, σ i = 0 := ⟨σ.symm 0, by simp⟩
    have := hN i
    rw [hi] at this
    fin_cases i
    · exact absurd this.symm (by simpa using ha)
    · exact absurd this.symm (by simpa [hbc] using ha)
    · simpa using this
  -- triple `(e₀, e₁, w)`: two of its norms must be `|e₁|²`, but only `e₁` has it
  obtain ⟨σ, hN⟩ := congr_norms h1
  obtain ⟨i, hi⟩ : ∃ i, σ i = 1 := ⟨σ.symm 1, by simp⟩
  obtain ⟨j, hj⟩ : ∃ j, σ j = 2 := ⟨σ.symm 2, by simp⟩
  have hij : i ≠ j := by rintro rfl; rw [hi] at hj; exact absurd hj (by decide)
  have hNi := hN i
  have hNj := hN j
  rw [hi] at hNi
  rw [hj, ← hbc] at hNj
  fin_cases i <;> fin_cases j <;> simp at hNi hNj hij <;>
    first | exact ha hNi | exact ha hNj | exact ha (hw ▸ hNi) | exact ha (hw ▸ hNj)

/-- **Proposition 5 (zonotope route), C: no fourth vector makes the three new triples congruent to the C
parallelepiped.** -/
theorem no_fourth_C (w : R3) : ¬ FourthVector cPar w :=
  no_fourth_of_norms cPar (by norm_num [cPar, dotR]) (by norm_num [cPar, dotR]) w

/-- **Proposition 5 (zonotope route), D: no fourth vector for the D parallelepiped.** Its edge norms are
`|C|² = (3 + 4φ)/5 = (5 + 2√5)/5` and `|v|² = |v′|² = 3`. -/
theorem no_fourth_D (w : R3) : ¬ FourthVector dPar w := by
  have hq := phiG_sq
  have hb := phiG_bounds
  have nb : dotR (dPar 1) (dPar 1) = 3 := by
    simp only [dPar, dotR, Matrix.cons_val_one, Matrix.head_cons, Pi.smul_apply, smul_eq_mul,
      Matrix.cons_val_zero, Matrix.cons_val_two, Matrix.tail_cons]
    linear_combination (5 * phiG ^ 2 - 11 * phiG - 1) * hq
  have na : dotR (dPar 0) (dPar 0) = (3 + 4 * phiG) / 5 := by
    simp only [dPar, dotR, Matrix.cons_val_one, Matrix.head_cons, Pi.smul_apply, smul_eq_mul,
      Matrix.cons_val_zero, Matrix.cons_val_two, Matrix.tail_cons]
    linear_combination ((phiG ^ 2 + 5 * phiG + 11) / 25) * hq
  refine no_fourth_of_norms dPar ?_ ?_ w
  · simp only [dPar, dotR, Matrix.cons_val_one, Matrix.head_cons, Pi.smul_apply, smul_eq_mul,
      Matrix.cons_val_zero, Matrix.cons_val_two, Matrix.tail_cons]
    ring
  · rw [na, nb]; intro h; linarith

/-- **Proposition 5 (zonotope route), I: no fourth vector for the I parallelepiped** (the prolate golden
rhombohedron). Norms and the sign of the product of the three dot products are kept by a congruence: they force
`w · Xᵢ` equal for all three `i`, and then `|w|² = 1 + 1/φ⁴ ≠ φ + 2`. -/
theorem no_fourth_I (w : R3) : ¬ FourthVector iPar w := by
  have hq := phiG_sq
  have hb := phiG_bounds
  have hn : ∀ i, dotR (iPar i) (iPar i) = phiG + 2 := by
    intro i; fin_cases i <;> simp [iPar, dotR] <;> linear_combination hq
  have hoff : ∀ i j, i ≠ j → dotR (iPar i) (iPar j) = phiG := by
    intro i j hij; fin_cases i <;> fin_cases j <;> simp [iPar, dotR] at hij ⊢ <;> first | ring1 | linear_combination hq
  -- from one triple `(Xᵢ, Xⱼ, w)` with `Xᵢ · Xⱼ = φ`: `(Xᵢ·w)² = φ²`, `(Xᵢ·w)(Xⱼ·w) = φ²`, `|w|² = φ + 2`
  have key : ∀ u : Fin 3 → R3, EdgeCongr u iPar → dotR (u 0) (u 1) = phiG →
      dotR (u 0) (u 2) ^ 2 = phiG ^ 2 ∧ dotR (u 0) (u 2) * dotR (u 1) (u 2) = phiG ^ 2 ∧
        dotR (u 2) (u 2) = phiG + 2 := by
    intro u hu h01
    obtain ⟨σ, ε, hε, hd⟩ := congr_dots hu
    have s01 : σ 0 ≠ σ 1 := fun h => absurd (σ.injective h) (by decide)
    have s02 : σ 0 ≠ σ 2 := fun h => absurd (σ.injective h) (by decide)
    have s12 : σ 1 ≠ σ 2 := fun h => absurd (σ.injective h) (by decide)
    have e01 : ε 0 * ε 1 = 1 := by
      have := hd 0 1; rw [h01, hoff _ _ s01] at this
      have hp : 0 < phiG := by linarith
      field_simp at this; nlinarith
    refine ⟨?_, ?_, ?_⟩
    · rw [hd 0 2, hoff _ _ s02]
      calc (ε 0 * ε 2 * phiG) ^ 2 = (ε 0 * ε 0) * (ε 2 * ε 2) * phiG ^ 2 := by ring
        _ = phiG ^ 2 := by rw [hε, hε]; ring
    · rw [hd 0 2, hd 1 2, hoff _ _ s02, hoff _ _ s12]
      calc ε 0 * ε 2 * phiG * (ε 1 * ε 2 * phiG) = (ε 0 * ε 1) * (ε 2 * ε 2) * phiG ^ 2 := by ring
        _ = phiG ^ 2 := by rw [e01, hε]; ring
    · rw [hd 2 2, hε, one_mul, hn]
  rintro ⟨h1, h2, h3⟩
  obtain ⟨a1sq, a12, hw⟩ := key _ h1 (by simpa using hoff 0 1 (by decide))
  obtain ⟨-, a13, -⟩ := key _ h2 (by simpa using hoff 0 2 (by decide))
  obtain ⟨-, a23, -⟩ := key _ h3 (by simpa using hoff 1 2 (by decide))
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons] at a1sq a12 a13 a23 hw
  set a1 := dotR (iPar 0) w
  set a2 := dotR (iPar 1) w
  set a3 := dotR (iPar 2) w
  have hp : 0 < phiG := by linarith
  have ha1 : a1 ≠ 0 := by intro h; rw [h] at a1sq; nlinarith
  have e12 : a2 = a1 := by
    have : a1 * (a2 - a1) = 0 := by linear_combination a12 - a1sq
    exact sub_eq_zero.mp ((mul_eq_zero.mp this).resolve_left ha1)
  have e13 : a3 = a1 := by
    have : a1 * (a3 - a1) = 0 := by linear_combination a13 - a1sq
    exact sub_eq_zero.mp ((mul_eq_zero.mp this).resolve_left ha1)
  have d1 : a1 = w 1 + phiG * w 2 := by simp [a1, iPar, dotR]
  have d2 : a2 = -w 1 + phiG * w 2 := by simp [a2, iPar, dotR]
  have d3 : a3 = phiG * w 0 + w 2 := by simp [a3, iPar, dotR]
  have hw' : w 0 ^ 2 + w 1 ^ 2 + w 2 ^ 2 = phiG + 2 := by simp only [dotR] at hw; linear_combination hw
  have w1 : w 1 = 0 := by linarith
  have w2 : phiG * w 2 = a1 := by linarith
  have w0 : phiG * w 0 = a1 - w 2 := by linarith
  have w2sq : w 2 ^ 2 = 1 := by
    have : phiG ^ 2 * (w 2 ^ 2 - 1) = 0 := by linear_combination (phiG * w 2 + a1) * w2 + a1sq
    rcases mul_eq_zero.mp this with h | h
    · nlinarith
    · linarith
  have aw : a1 * w 2 = phiG := by linear_combination (-(w 2)) * w2 + phiG * w2sq
  -- `φ²|w|² = (a₁ − w₂)² + a₁² = 2φ² − 2φ + 1`, against `φ²(φ + 2)`
  have : phiG ^ 3 + 2 * phiG - 1 = 0 := by
    linear_combination (-(phiG ^ 2)) * hw' + (phiG * w 0 + a1 - w 2) * w0 + a1sq - 2 * aw + w2sq +
      phiG ^ 2 * w2sq + phiG ^ 2 * w 1 * w1
  nlinarith

/-- **Control: the T parallelepiped, on three body diagonals of the cube, has the fourth vector `d₃`.** -/
def tPar : Fin 3 → R3 := ![![1, 1, 1], ![1, -1, -1], ![-1, 1, -1]]

theorem fourth_T : FourthVector tPar ![-1, -1, 1] := by
  refine ⟨⟨!![1, 0, 0; 0, 0, 1; 0, 1, 0], ?_, 1, fun _ => 1, fun _ => Or.inl rfl, ?_⟩,
    ⟨!![0, 1, 0; 0, 0, 1; 1, 0, 0], ?_, 1, fun _ => 1, fun _ => Or.inl rfl, ?_⟩,
    ⟨!![-1, 0, 0; 0, -1, 0; 0, 0, 1], ?_, Equiv.swap 0 2, fun _ => 1, fun _ => Or.inl rfl, ?_⟩⟩ <;>
  first
  | (ext i j; fin_cases i <;> fin_cases j <;> simp [Matrix.mul_apply, Fin.sum_univ_three])
  | (intro i; fin_cases i <;> ext k <;> fin_cases k <;>
      simp [tPar, Matrix.mulVec, dotProduct, Fin.sum_univ_three, Equiv.swap_apply_def])

end HeptahedraLadder
