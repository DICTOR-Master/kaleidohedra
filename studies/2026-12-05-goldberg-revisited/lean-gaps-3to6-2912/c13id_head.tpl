import Gaps36Cell13
import Gaps36CutBase6
import @IMPORT@
@DOC@
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false

namespace GoldbergRevisited
@NS@open Set

def tx13 (k : Fin 4) : ℚ := @TX@ k
def ty13 (k : Fin 4) : ℚ := @TY@ k
/-- the orbit of `p`, in the coordinates `(x, y, z/h)`, `a = 1/6` -/
def oq13 (k : Fin 4) (l m n : ℤ) : Q3 := ![(l : ℚ) + tx13 k, (m : ℚ) + ty13 k, ((par4 k + 2 * n : ℤ) : ℚ)]
/-- the bisector plane of `p` and `o` in the metric `x² + y² + z²/20`: normal and offset -/
def bn13 (o : Q3) : Q3 := ![2 * (o 0 - @A@), 2 * (o 1 - @B@), o 2 * @D2@]
def bd13 (o : Q3) : ℚ := o 0 ^ 2 + o 1 ^ 2 + o 2 ^ 2 * @D@ - @PP@

/-- the Dirichlet region of `p` in the coordinates `(x, y, z/h)` -/
def C13 : Set Space := {x | ∀ (k : Fin 4) (l m n : ℤ), inner ℝ (toSp (bn13 (oq13 k l m n))) x ≤ ((bd13 (oq13 k l m n) : ℚ) : ℝ)}

theorem inner_toSp13 (n v : Q3) : inner ℝ (toSp n) (toSp v) = (dotQ n v : ℝ) := by
  rw [inner3]; simp only [toSp_apply, dotQ]; push_cast; ring

theorem bis13 (o : Q3) (x : Space) : inner ℝ (toSp (bn13 o)) x =
    2 * ((o 0 : ℝ) - @A@) * x 0 + 2 * ((o 1 : ℝ) - @B@) * x 1 + (o 2 : ℝ) * @D2@ * x 2 := by
  rw [inner3]; simp only [toSp_apply, bn13, Matrix.cons_val_zero, Matrix.cons_val_one]
  have e : (![2 * (o 0 - @A@), 2 * (o 1 - @B@), o 2 * @D2@] : Q3) 2 = o 2 * @D2@ := rfl
  rw [e]; push_cast; ring

theorem bd13_cast (o : Q3) : ((bd13 o : ℚ) : ℝ) = (o 0 : ℝ) ^ 2 + (o 1 : ℝ) ^ 2 + (o 2 : ℝ) ^ 2 * @D@ - @PP@ := by
  simp only [bd13]; push_cast; ring

theorem seg_coord {S : Set Space} (hS : Convex ℝ S) (c : Fin 3) {a b v : Space} (ha : a ∈ S) (hb : b ∈ S)
    (hab : a c < b c) (h1 : a c ≤ v c) (h2 : v c ≤ b c) (ho : ∀ j, j ≠ c → a j = v j ∧ b j = v j) : v ∈ S := by
  have hd : 0 < b c - a c := by linarith
  have e : v = ((b c - v c) / (b c - a c)) • a + ((v c - a c) / (b c - a c)) • b := by
    ext j
    simp only [PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
    by_cases hj : j = c
    · subst hj; field_simp; ring
    · obtain ⟨e1, e2⟩ := ho j hj
      rw [e1, e2]; field_simp; ring
  rw [e]
  exact hS ha hb (div_nonneg (by linarith) hd.le) (div_nonneg (by linarith) hd.le) (by field_simp; ring)

