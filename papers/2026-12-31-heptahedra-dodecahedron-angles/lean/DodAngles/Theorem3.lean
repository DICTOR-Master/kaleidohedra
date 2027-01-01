import DodAngles.Shares
import DodAngles.Real

/-!
# Theorem 3, Half 1: the growth of the dodecahedron bound, and the limit it gives

`F(n) = dodecahedronBound n` is the bound of the entry (`Challenge.lean`):
`F(n) = 12 Ψ(n) + 216 n² + 258 n + 129 + 3(-1)^n − 120 [3 ∣ n]`, with
`Ψ(n) = Σ_{2 ≤ m ≤ n+1} φ(m) + Σ_{n+2 ≤ m ≤ 2n+3, m odd} φ(m)`.

From the mean value of the totient and the share of the odd moduli (`DodAngles.Shares`),
`Ψ(n)/n² → 3/π² + 2/π²·(2² − 1²) = 9/π²`, so `F(n)/n² → 216 + 108/π²`.

With `a(n) = F(n) − X(n)` and `X(n) ≥ 0` (`dodecahedron_identity`) this gives at once
`limsup a(n)/n² ≤ 216 + 108/π²`, and the exact limit `a(n)/n² → 216 + 108/π²` under the single
named hypothesis `XSmall`, that is `X(n) = o(n²)`.

Nothing here depends on Pila's theorem, and nothing here proves `XSmall`.

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles

open HeptaShells

/-- `Ψ(n)`, the totient sum of the dodecahedron bound, exactly as it stands in `dodecahedronBound`. -/
def psiD (n : ℕ) : ℕ :=
  (∑ m ∈ Finset.Icc 2 (n + 1), m.totient) + ∑ m ∈ (Finset.Icc (n + 2) (2 * n + 3)).filter Odd, m.totient

/-- `Ψ(n)/n² → 9/π²`. -/
theorem psiD_tendsto :
    Tendsto (fun n : ℕ => (psiD n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 (9 / Real.pi ^ 2)) := by
  have h1 := Mean.tot_icc (fun _ => 1) _ Mean.F_one_tendsto 0 2 1 1 (by norm_num)
    (Eventually.of_forall fun n => by omega)
  have h2 := Mean.tot_icc Mean.od _ Mean.F_od_tendsto 1 2 2 3 (by norm_num)
    (Eventually.of_forall fun n => by omega)
  have h := h1.add h2
  have hv : (3 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2 - 3 / Real.pi ^ 2 * ((0 : ℕ) : ℝ) ^ 2)
      + (2 / Real.pi ^ 2 * ((2 : ℕ) : ℝ) ^ 2 - 2 / Real.pi ^ 2 * ((1 : ℕ) : ℝ) ^ 2)
      = 9 / Real.pi ^ 2 := by
    push_cast; ring
  rw [hv] at h
  refine h.congr fun n => ?_
  simp only [zero_mul, zero_add, one_mul, mul_one, psiD]
  push_cast
  simp only [Mean.filter_real, Mean.od]
  ring

/-- `F(n)` in real form, for `n ≥ 1`. -/
lemma bound_eq {n : ℕ} (hn : 1 ≤ n) :
    ((dodecahedronBound n : ℤ) : ℝ)
      = 12 * (psiD n : ℝ) + 216 * (n : ℝ) ^ 2
        + (258 * (n : ℝ) + 129 + 3 * (-1 : ℝ) ^ n - 120 * (if 3 ∣ n then (1 : ℝ) else 0)) := by
  unfold dodecahedronBound
  rw [if_neg (show n ≠ 0 by omega)]
  simp only [psiD]
  split_ifs <;> push_cast <;> ring

/-- The lower-order part of `F(n)`, divided by `n²`, tends to `0`. -/
lemma rem_tendsto : Tendsto (fun n : ℕ =>
    (258 * (n : ℝ) + 129 + 3 * (-1 : ℝ) ^ n - 120 * (if 3 ∣ n then (1 : ℝ) else 0)) / (n : ℝ) ^ 2)
    atTop (𝓝 0) := by
  have hg : Tendsto (fun n : ℕ => 258 * (1 / (n : ℝ)) + 252 / (n : ℝ) ^ 2) atTop (𝓝 0) := by
    have h := (tendsto_one_div_atTop_nhds_zero_nat.const_mul (258 : ℝ)).add (Mean.const_tendsto 252)
    simpa using h
  refine squeeze_zero_norm ?_ hg
  intro n
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · norm_num
  have hn0 : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
  have h1 : (-1 : ℝ) ≤ (-1 : ℝ) ^ n ∧ (-1 : ℝ) ^ n ≤ 1 := by
    rcases neg_one_pow_eq_or ℝ n with h | h <;> rw [h] <;> norm_num
  have h2 : (0 : ℝ) ≤ (if 3 ∣ n then (1 : ℝ) else 0) ∧ (if 3 ∣ n then (1 : ℝ) else 0) ≤ 1 := by
    constructor <;> split_ifs <;> norm_num
  have habs : |258 * (n : ℝ) + 129 + 3 * (-1 : ℝ) ^ n - 120 * (if 3 ∣ n then (1 : ℝ) else 0)|
      ≤ 258 * (n : ℝ) + 252 := by
    rw [abs_le]
    constructor <;> nlinarith [h1.1, h1.2, h2.1, h2.2]
  have hsq : (0 : ℝ) < (n : ℝ) ^ 2 := by positivity
  have hrhs : (258 * (1 / (n : ℝ)) + 252 / (n : ℝ) ^ 2) * (n : ℝ) ^ 2 = 258 * (n : ℝ) + 252 := by
    field_simp
  rw [Real.norm_eq_abs, abs_div, abs_of_pos hsq, div_le_iff₀ hsq, hrhs]
  exact habs

/-- **Part 1: `F(n)/n² → 216 + 108/π²`.** The bound of the entry, with no geometry and no Pila. -/
theorem dodecahedronBound_growth :
    Tendsto (fun n : ℕ => ((dodecahedronBound n : ℤ) : ℝ) / (n : ℝ) ^ 2) atTop
      (𝓝 (216 + 108 / Real.pi ^ 2)) := by
  have h := ((psiD_tendsto.const_mul (12 : ℝ)).add (tendsto_const_nhds (x := (216 : ℝ)))).add rem_tendsto
  have hv : 12 * (9 / Real.pi ^ 2) + 216 + 0 = 216 + 108 / Real.pi ^ 2 := by ring
  rw [hv] at h
  refine h.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with n hn
  have hsq : (0 : ℝ) < (n : ℝ) ^ 2 := by
    have : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
    positivity
  rw [bound_eq hn]
  field_simp


/-- **The one statement that is left open**: `X(n) = o(n²)`, the coincidence count is of smaller
order than `n²`. Theorem 3 of the paper proves much more (`X(n) = O(n^{3/2+ε})`, by Pila's
theorem); only this is needed for the limit. -/
def XSmall : Prop := Tendsto (fun n : ℕ => (X n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 0)

/-- `a(n) ≤ F(n)` for `n ≥ 1`, in real form. -/
lemma count_le_bound {n : ℕ} (hn : 1 ≤ n) :
    ((angleCount dodecahedron n : ℕ) : ℝ) ≤ ((dodecahedronBound n : ℤ) : ℝ) := by
  have h := dodecahedron_identity hn
  have hz : (angleCount dodecahedron n : ℤ) ≤ dodecahedronBound n := by
    rw [h]; have : (0 : ℤ) ≤ (X n : ℤ) := Int.natCast_nonneg _; omega
  exact_mod_cast hz

/-- **Unconditional: `limsup a(n)/n² ≤ 216 + 108/π²`.** -/
theorem dodecahedron_limsup_le :
    limsup (fun n : ℕ => ((angleCount dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2) atTop
      ≤ 216 + 108 / Real.pi ^ 2 := by
  have hF := dodecahedronBound_growth
  have hle : (fun n : ℕ => ((angleCount dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2) ≤ᶠ[atTop]
      (fun n : ℕ => ((dodecahedronBound n : ℤ) : ℝ) / (n : ℝ) ^ 2) := by
    filter_upwards [eventually_ge_atTop 1] with n hn
    have hsq : (0 : ℝ) < (n : ℝ) ^ 2 := by
      have : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn
      positivity
    gcongr
    exact count_le_bound hn
  have hcob : IsCoboundedUnder (· ≤ ·) atTop
      (fun n : ℕ => ((angleCount dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2) :=
    IsCoboundedUnder.of_frequently_ge (a := (0:ℝ))
      (Eventually.frequently (Eventually.of_forall fun n => by positivity))
  calc limsup (fun n : ℕ => ((angleCount dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2) atTop
      ≤ limsup (fun n : ℕ => ((dodecahedronBound n : ℤ) : ℝ) / (n : ℝ) ^ 2) atTop :=
        limsup_le_limsup hle hcob hF.isBoundedUnder_le
    _ = 216 + 108 / Real.pi ^ 2 := hF.limsup_eq

/-- **The limit, conditional on the single named statement `XSmall`:**
`a(n)/n² → 216 + 108/π²`. -/
theorem dodecahedron_growth (hX : XSmall) :
    Tendsto (fun n : ℕ => ((angleCount dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2) atTop
      (𝓝 (216 + 108 / Real.pi ^ 2)) := by
  have h := dodecahedronBound_growth.sub hX
  rw [sub_zero] at h
  refine h.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with n hn
  have hid := dodecahedron_identity hn
  rw [← sub_div]
  congr 1
  have : ((angleCount dodecahedron n : ℕ) : ℝ)
      = ((dodecahedronBound n : ℤ) : ℝ) - ((X n : ℕ) : ℝ) := by
    have : ((angleCount dodecahedron n : ℤ) : ℝ) = ((dodecahedronBound n - (X n : ℤ) : ℤ) : ℝ) := by
      rw [hid]
    push_cast at this ⊢
    linarith [this]
  exact this.symm

end DodAngles

#print axioms DodAngles.psiD_tendsto
#print axioms DodAngles.dodecahedronBound_growth
#print axioms DodAngles.dodecahedron_limsup_le
#print axioms DodAngles.dodecahedron_growth
