import Mathlib

/-!
# Counting a periodic condition on an interval (for Lemma 7(ii))

`cnt P m = #{i < m : P i}`. If `P` has period `G ≥ 1`, then `cnt P (qG) = q · cnt P G` (`cnt_mul`) and
`|cnt P m − m · cnt P G / G| ≤ 2G` (`cnt_approx`). In Lemma 7(ii) the points of a golden line in the window are the
`c` of an interval, and the conditions on content, parities and primitivity are periodic in `c`; this is the count.
For the map `A`, the window on the line `3b + 2c = R` is `1 ≤ c`, `5c < R`, `c + R + 3 ≤ 3S` (`lineA_iff`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.PerCount

/-- `#{i < m : P i}`. -/
def cnt (P : ℕ → Prop) [DecidablePred P] (m : ℕ) : ℕ := ∑ i ∈ range m, if P i then 1 else 0

variable (P : ℕ → Prop) [DecidablePred P]

lemma cnt_add (m r : ℕ) : cnt P (m + r) = cnt P m + ∑ i ∈ range r, if P (m + i) then 1 else 0 := by
  unfold cnt; rw [sum_range_add]

lemma cnt_add_le (m r : ℕ) : cnt P (m + r) ≤ cnt P m + r := by
  rw [cnt_add]
  have : ∑ i ∈ range r, (if P (m + i) then 1 else 0) ≤ ∑ _i ∈ range r, 1 :=
    sum_le_sum fun i _ => by split_ifs <;> norm_num
  simp only [sum_const, card_range, smul_eq_mul, mul_one] at this
  omega

lemma cnt_le_add (m r : ℕ) : cnt P m ≤ cnt P (m + r) := by rw [cnt_add]; omega

lemma cnt_le (m : ℕ) : cnt P m ≤ m := by simpa [cnt] using cnt_add_le P 0 m

lemma cnt_mul (G : ℕ) (hP : ∀ i, P (i + G) ↔ P i) (q : ℕ) : cnt P (q * G) = q * cnt P G := by
  have hper : ∀ k i, P (k * G + i) ↔ P i := by
    intro k; induction k with
    | zero => simp
    | succ k ih => intro i; rw [show (k + 1) * G + i = (k * G + i) + G by ring, hP, ih]
  induction q with
  | zero => simp [cnt]
  | succ q ih =>
    rw [show (q + 1) * G = q * G + G by ring, cnt_add, ih]
    simp only [hper]
    unfold cnt; ring

/-- **The count of a periodic condition on `[0, m)`.** -/
theorem cnt_approx (G : ℕ) (hG : 1 ≤ G) (hP : ∀ i, P (i + G) ↔ P i) (m : ℕ) :
    |(cnt P m : ℝ) - m * (cnt P G : ℝ) / G| ≤ 2 * G := by
  set q := m / G; set r := m % G
  have hm : m = q * G + r := by rw [Nat.div_add_mod' m G]
  have hr : r < G := Nat.mod_lt _ (by omega)
  have h1 := cnt_add_le P (q * G) r
  have h2 := cnt_le_add P (q * G) r
  rw [← hm, cnt_mul P G hP] at h1 h2
  have hcG := cnt_le P G
  have hGr : (0 : ℝ) < G := by exact_mod_cast hG
  have hmr : (m : ℝ) = q * G + r := by exact_mod_cast hm
  have e : (m : ℝ) * (cnt P G : ℝ) / G = q * cnt P G + r * cnt P G / G := by
    rw [hmr]; field_simp
  rw [e, abs_le]
  have h1' : (cnt P m : ℝ) ≤ q * cnt P G + r := by exact_mod_cast h1
  have h2' : (q * cnt P G : ℝ) ≤ cnt P m := by exact_mod_cast h2
  have hr' : (r : ℝ) ≤ G := by exact_mod_cast hr.le
  have hc' : (cnt P G : ℝ) ≤ G := by exact_mod_cast hcG
  have h0 : (0 : ℝ) ≤ r * cnt P G / G := by positivity
  have h3 : r * (cnt P G : ℝ) / G ≤ r := by
    rw [div_le_iff₀ hGr]; exact mul_le_mul_of_nonneg_left hc' (by positivity)
  constructor <;> nlinarith

/-- **The window of the map `A` on the line `3b + 2c = R`, `a + b + c = S`.** For `3 ∣ R − 2c`, the triple
`(S − b − c, b, c)`, `b = (R − 2c)/3`, is in the window (`a, c ≥ 1`, `b > c`) iff `c` lies in an interval. -/
lemma lineA_iff (S R c : ℕ) (h3 : 3 * ((R - 2 * c) / 3) = R - 2 * c) (h2c : 2 * c ≤ R) :
    (1 ≤ c ∧ c < (R - 2 * c) / 3 ∧ 1 + (R - 2 * c) / 3 + c ≤ S) ↔ (1 ≤ c ∧ 5 * c < R ∧ c + R + 3 ≤ 3 * S) := by
  omega

end DodAngles.PerCount
