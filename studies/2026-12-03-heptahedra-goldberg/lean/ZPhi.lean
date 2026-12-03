module

public import Mathlib

@[expose] public section

/-!
# Exact arithmetic in `ℤ[φ]` for the build certificates

`(a, b) : ℤ × ℤ` stands for `a + b φ`, `φ = (1 + √5)/2` (`gold`). Sums and products are computed on pairs (`φ² = φ + 1`), and
`zpPos` decides positivity exactly through the norm `a² + ab - b² = (a + b φ)(a + b (1 - φ))`; `ev_pos` proves it sound.

With Claude (Anthropic).
-/

namespace DictoHeptahedraProof

/-- `a + b φ`. -/
abbrev ZP := ℤ × ℤ

/-- A vector with entries in `ℤ[φ]`. -/
abbrev ZV := ZP × ZP × ZP

/-- A wall certificate `(A, B, G, Δ)`. -/
abbrev WCert := ZP × ZP × ZP × ZP

def zpAdd (x y : ZP) : ZP := (x.1 + y.1, x.2 + y.2)
def zpNeg (x : ZP) : ZP := (-x.1, -x.2)
def zpSub (x y : ZP) : ZP := (x.1 - y.1, x.2 - y.2)
def zpMul (x y : ZP) : ZP := (x.1 * y.1 + x.2 * y.2, x.1 * y.2 + x.2 * y.1 + x.2 * y.2)

/-- Exact positivity of `a + b φ`. -/
def zpPos (x : ZP) : Bool :=
  (decide (0 ≤ x.1) && decide (0 ≤ x.2) && decide (0 < x.1 + x.2)) ||
  (decide (0 < x.1) && decide (x.2 < 0) && decide (0 < x.1 * x.1 + x.1 * x.2 - x.2 * x.2)) ||
  (decide (x.1 < 0) && decide (0 < x.2) && decide (x.1 * x.1 + x.1 * x.2 - x.2 * x.2 < 0))

def zpNonneg (x : ZP) : Bool := decide (x = (0, 0)) || zpPos x

def zvAdd (u v : ZV) : ZV := (zpAdd u.1 v.1, zpAdd u.2.1 v.2.1, zpAdd u.2.2 v.2.2)
def zvSub (u v : ZV) : ZV := (zpSub u.1 v.1, zpSub u.2.1 v.2.1, zpSub u.2.2 v.2.2)
def zvNeg (u : ZV) : ZV := (zpNeg u.1, zpNeg u.2.1, zpNeg u.2.2)
def zvSmul (c : ZP) (u : ZV) : ZV := (zpMul c u.1, zpMul c u.2.1, zpMul c u.2.2)
def zvDot (u v : ZV) : ZP := zpAdd (zpAdd (zpMul u.1 v.1) (zpMul u.2.1 v.2.1)) (zpMul u.2.2 v.2.2)
def zvCross (u v : ZV) : ZV :=
  (zpSub (zpMul u.2.1 v.2.2) (zpMul u.2.2 v.2.1), zpSub (zpMul u.2.2 v.1) (zpMul u.1 v.2.2),
    zpSub (zpMul u.1 v.2.1) (zpMul u.2.1 v.1))
def zvDet (u v w : ZV) : ZP := zvDot u (zvCross v w)

/-- The golden ratio. -/
noncomputable def gold : ℝ := (1 + Real.sqrt 5) / 2

lemma gold_sq : gold * gold = gold + 1 := by
  have h : Real.sqrt 5 * Real.sqrt 5 = 5 := Real.mul_self_sqrt (by norm_num)
  unfold gold
  linear_combination (1 / 4 : ℝ) * h

lemma one_lt_gold : 1 < gold := by
  have h : (1 : ℝ) < Real.sqrt 5 := by
    rw [show (1 : ℝ) = Real.sqrt 1 by simp]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  unfold gold
  linarith

/-- The real number `a + b φ`. -/
noncomputable def ev (x : ZP) : ℝ := x.1 + x.2 * gold

@[simp] lemma ev_add (x y : ZP) : ev (zpAdd x y) = ev x + ev y := by
  simp only [ev, zpAdd]; push_cast; ring

@[simp] lemma ev_neg (x : ZP) : ev (zpNeg x) = - ev x := by
  simp only [ev, zpNeg]; push_cast; ring

@[simp] lemma ev_sub (x y : ZP) : ev (zpSub x y) = ev x - ev y := by
  simp only [ev, zpSub]; push_cast; ring

@[simp] lemma ev_mul (x y : ZP) : ev (zpMul x y) = ev x * ev y := by
  simp only [ev, zpMul]; push_cast
  linear_combination (-((x.2 : ℝ) * y.2)) * gold_sq

lemma ev_pos {x : ZP} (h : zpPos x = true) : 0 < ev x := by
  obtain ⟨a, b⟩ := x
  simp only [zpPos, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, and_assoc, or_assoc] at h
  have g1 := one_lt_gold
  have g2 := gold_sq
  simp only [ev]
  have key : ((a : ℝ) + b * gold) * ((a : ℝ) + b * (1 - gold)) = a * a + a * b - b * b := by
    linear_combination (-((b : ℝ) * b)) * g2
  rcases h with ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩
  · have ha : (0 : ℝ) ≤ a := by exact_mod_cast h1
    have hb : (0 : ℝ) ≤ b := by exact_mod_cast h2
    have hab : (0 : ℝ) < a + b := by exact_mod_cast h3
    nlinarith [mul_nonneg hb (sub_nonneg.mpr g1.le)]
  · have ha : (0 : ℝ) < a := by exact_mod_cast h1
    have hb : (b : ℝ) < 0 := by exact_mod_cast h2
    have hn : (0 : ℝ) < a * a + a * b - b * b := by exact_mod_cast h3
    have hq : 0 < (a : ℝ) + b * (1 - gold) := by nlinarith
    by_contra hc
    push_neg at hc
    have := mul_nonpos_of_nonpos_of_nonneg hc hq.le
    linarith
  · have ha : (a : ℝ) < 0 := by exact_mod_cast h1
    have hb : (0 : ℝ) < b := by exact_mod_cast h2
    have hn : (a : ℝ) * a + a * b - b * b < 0 := by exact_mod_cast h3
    have hq : (a : ℝ) + b * (1 - gold) < 0 := by nlinarith
    by_contra hc
    push_neg at hc
    have := mul_nonneg_of_nonpos_of_nonpos hc hq.le
    linarith

lemma ev_nonneg {x : ZP} (h : zpNonneg x = true) : 0 ≤ ev x := by
  simp only [zpNonneg, Bool.or_eq_true, decide_eq_true_eq] at h
  rcases h with h | h
  · subst h; simp [ev]
  · exact (ev_pos h).le

/-- The real vector of a `ℤ[φ]` vector. -/
noncomputable def evV (u : ZV) : Fin 3 → ℝ := ![ev u.1, ev u.2.1, ev u.2.2]

lemma evV_smul (c : ZP) (u : ZV) : evV (zvSmul c u) = ev c • evV u := by
  funext i
  fin_cases i <;> simp [evV, zvSmul]

lemma evV_add (u v : ZV) : evV (zvAdd u v) = evV u + evV v := by
  funext i
  fin_cases i <;> simp [evV, zvAdd]

lemma evV_sub (u v : ZV) : evV (zvSub u v) = evV u - evV v := by
  funext i
  fin_cases i <;> simp [evV, zvSub]

/-- The linear form `y ↦ f · y` of a `ℤ[φ]` vector `f`. -/
noncomputable def fLin (f : ZV) : (Fin 3 → ℝ) →ₗ[ℝ] ℝ where
  toFun y := ev f.1 * y 0 + ev f.2.1 * y 1 + ev f.2.2 * y 2
  map_add' x y := by simp only [Pi.add_apply]; ring
  map_smul' c x := by simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring

lemma fLin_evV (f u : ZV) : fLin f (evV u) = ev (zvDot f u) := by
  simp [fLin, evV, zvDot]

lemma fLin_neg (f : ZV) (y : Fin 3 → ℝ) : fLin (zvNeg f) y = - fLin f y := by
  simp [fLin, zvNeg] <;> ring

/-- Three `ℤ[φ]` vectors with nonzero determinant are independent over `ℝ`. -/
lemma indep_of_det {u v w : ZV} (hd : ev (zvDet u v w) ≠ 0) {c0 c1 c2 : ℝ}
    (h : c0 • evV u + c1 • evV v + c2 • evV w = 0) : c0 = 0 ∧ c1 = 0 ∧ c2 = 0 := by
  have e0 := congrFun h 0
  have e1 := congrFun h 1
  have e2 := congrFun h 2
  simp [evV] at e0 e1 e2
  have hD : ev (zvDet u v w) = ev u.1 * (ev v.2.1 * ev w.2.2 - ev v.2.2 * ev w.2.1) +
      ev u.2.1 * (ev v.2.2 * ev w.1 - ev v.1 * ev w.2.2) + ev u.2.2 * (ev v.1 * ev w.2.1 - ev v.2.1 * ev w.1) := by
    simp only [zvDet, zvDot, zvCross, ev_add, ev_sub, ev_mul]
  refine ⟨?_, ?_, ?_⟩
  · have : c0 * ev (zvDet u v w) = 0 := by
      rw [hD]
      linear_combination (ev v.2.1 * ev w.2.2 - ev v.2.2 * ev w.2.1) * e0 +
        (ev v.2.2 * ev w.1 - ev v.1 * ev w.2.2) * e1 + (ev v.1 * ev w.2.1 - ev v.2.1 * ev w.1) * e2
    exact (mul_eq_zero.mp this).resolve_right hd
  · have : c1 * ev (zvDet u v w) = 0 := by
      rw [hD]
      linear_combination (ev w.2.1 * ev u.2.2 - ev w.2.2 * ev u.2.1) * e0 +
        (ev w.2.2 * ev u.1 - ev w.1 * ev u.2.2) * e1 + (ev w.1 * ev u.2.1 - ev w.2.1 * ev u.1) * e2
    exact (mul_eq_zero.mp this).resolve_right hd
  · have : c2 * ev (zvDet u v w) = 0 := by
      rw [hD]
      linear_combination (ev u.2.1 * ev v.2.2 - ev u.2.2 * ev v.2.1) * e0 +
        (ev u.2.2 * ev v.1 - ev u.1 * ev v.2.2) * e1 + (ev u.1 * ev v.2.1 - ev u.2.1 * ev v.1) * e2
    exact (mul_eq_zero.mp this).resolve_right hd

end DictoHeptahedraProof
