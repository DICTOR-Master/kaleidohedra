import Mathlib
import DodAngles.MeanTot
import DodAngles.PartialTotient

/-!
# Totient sums on two residue classes modulo a prime (the formula side of Theorem 1)

Let `m_j = A j + B`, `p` a prime, `M` prime to `p`, and `r₁, r₂` residues modulo `p` on which `p` divides no
`m_j`. Then on the class `j ≡ s (mod M)` the sums of `φ(m_j)` over `j < J` with `j ≡ r₁` and with `j ≡ r₂`
(mod `p`) differ by `O(J^{3/2} log J)`; in particular by `o(J²)`.

Proof: `φ(m) = Σ_{d ∣ m} μ(d) m/d`. The divisors `d > D` give at most `τ(m) m / D`, and `Σ τ(m) ≤ x(1 + log x)`.
For `d ≤ D` with `p ∣ d` both classes give `0`; for `p ∤ d` a shift `j ↦ j + δ` with `M d ∣ δ`,
`δ ≡ r₂ − r₁ (mod p)`, `δ < p M d` carries one class onto the other and changes each term by at most `A p M`.
With `D = ⌊√J⌋`. No mean value and no constant `6/π²` is needed.

With Claude (Anthropic).
-/

open Finset Filter Topology ArithmeticFunction
open scoped ArithmeticFunction.Moebius

namespace DodAngles.TotClass

/-! ### A shift that carries one class onto the other -/

theorem shift_sum (P1 P2 : ℕ → Prop) [DecidablePred P1] [DecidablePred P2] (f : ℕ → ℝ) (δ J : ℕ) (K L : ℝ)
    (hK : 0 ≤ K) (hL : 0 ≤ L) (hP : ∀ j, P2 (j + δ) ↔ P1 j) (hf : ∀ j < J, |f j| ≤ K)
    (hf' : ∀ j, j + δ < J → |f (j + δ) - f j| ≤ L) :
    |∑ j ∈ range J, (if P1 j then f j else 0) - ∑ j ∈ range J, (if P2 j then f j else 0)| ≤
      J * L + 2 * δ * K := by
  have hb : ∀ (Q : ℕ → Prop) [DecidablePred Q] (S : Finset ℕ) (g : ℕ → ℕ), (∀ j ∈ S, g j < J) →
      |∑ j ∈ S, (if Q (g j) then f (g j) else 0)| ≤ S.card * K := by
    intro Q _ S g hS
    calc _ ≤ ∑ j ∈ S, |if Q (g j) then f (g j) else 0| := abs_sum_le_sum_abs _ _
      _ ≤ ∑ j ∈ S, K := sum_le_sum (fun j hj => by
          split_ifs
          · exact hf _ (hS j hj)
          · simpa using hK)
      _ = S.card * K := by rw [sum_const, nsmul_eq_mul]
  rcases le_or_gt δ J with h | h
  · obtain ⟨k, rfl⟩ : ∃ k, J = δ + k := ⟨J - δ, by omega⟩
    have e2 : ∑ j ∈ range (δ + k), (if P2 j then f j else 0) =
        ∑ j ∈ range δ, (if P2 j then f j else 0) + ∑ x ∈ range k, (if P1 x then f (x + δ) else 0) := by
      rw [sum_range_add]
      congr 1
      refine sum_congr rfl (fun x _ => ?_)
      rw [show δ + x = x + δ by ring]
      by_cases hx : P1 x
      · rw [if_pos ((hP x).2 hx), if_pos hx]
      · rw [if_neg (fun h' => hx ((hP x).1 h')), if_neg hx]
    have e1 : ∑ j ∈ range (δ + k), (if P1 j then f j else 0) =
        ∑ x ∈ range k, (if P1 x then f x else 0) + ∑ x ∈ range δ, (if P1 (k + x) then f (k + x) else 0) := by
      rw [show δ + k = k + δ by ring, sum_range_add]
    have hBC : |∑ x ∈ range k, (if P1 x then f (x + δ) else 0) - ∑ x ∈ range k, (if P1 x then f x else 0)| ≤
        k * L := by
      rw [← sum_sub_distrib]
      calc _ ≤ ∑ x ∈ range k, |(if P1 x then f (x + δ) else 0) - (if P1 x then f x else 0)| :=
            abs_sum_le_sum_abs _ _
        _ ≤ ∑ x ∈ range k, L := sum_le_sum (fun x hx => by
            have hx' := mem_range.1 hx
            split_ifs
            · exact hf' x (by omega)
            · simpa using hL)
        _ = k * L := by rw [sum_const, card_range, nsmul_eq_mul]
    have hA := hb P2 (range δ) id (fun j hj => by simp at hj; simp; omega)
    have hD := hb P1 (range δ) (fun x => k + x) (fun j hj => by simp at hj; omega)
    simp only [id, card_range] at hA hD
    rw [e1, e2]
    have hk : (k : ℝ) ≤ ((δ + k : ℕ) : ℝ) := by exact_mod_cast (by omega : k ≤ δ + k)
    have hkL : (k : ℝ) * L ≤ ((δ + k : ℕ) : ℝ) * L := mul_le_mul_of_nonneg_right hk hL
    rw [abs_le] at hA hD hBC ⊢
    constructor <;> nlinarith [hA.1, hA.2, hD.1, hD.2, hBC.1, hBC.2]
  · have h1 := hb P1 (range J) id (fun j hj => by simpa using hj)
    have h2 := hb P2 (range J) id (fun j hj => by simpa using hj)
    simp only [id, card_range] at h1 h2
    have hJ : (J : ℝ) * K ≤ δ * K := mul_le_mul_of_nonneg_right (by exact_mod_cast h.le) hK
    have hJL : 0 ≤ (J : ℝ) * L := mul_nonneg (Nat.cast_nonneg _) hL
    rw [abs_le] at h1 h2 ⊢
    constructor <;> nlinarith [h1.1, h1.2, h2.1, h2.2]

/-! ### The totient split at `D` -/

/-- The divisors `d ≤ D` of `φ(m) = Σ_{d ∣ m} μ(d) m/d`. -/
noncomputable def small (D m : ℕ) : ℝ := ∑ d ∈ Icc 1 D, (μ d : ℝ) * (if d ∣ m then (m : ℝ) / d else 0)

lemma totient_sub_small (D m : ℕ) (hD : 1 ≤ D) :
    |(m.totient : ℝ) - small D m| ≤ (m.divisors.card : ℝ) * m / D := by
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · simp [small]
  have hφ := DodAngles.Mean.totient_real m
  simp only [mul_one] at hφ
  have hfilt : m.divisors.filter (· ≤ D) = (Icc 1 D).filter (· ∣ m) := by
    ext d
    simp only [mem_filter, Nat.mem_divisors, mem_Icc]
    constructor
    · rintro ⟨⟨hd, -⟩, hdD⟩
      exact ⟨⟨Nat.pos_of_dvd_of_pos hd hm, hdD⟩, hd⟩
    · rintro ⟨⟨-, hdD⟩, hd⟩
      exact ⟨⟨hd, hm.ne'⟩, hdD⟩
  have hsmall : small D m = ∑ d ∈ m.divisors.filter (· ≤ D), (μ d : ℝ) * ((m / d : ℕ) : ℝ) := by
    rw [hfilt, sum_filter, small]
    refine sum_congr rfl (fun d hd => ?_)
    by_cases h : d ∣ m
    · have hd0 : (d : ℝ) ≠ 0 := by
        have := (mem_Icc.1 hd).1; exact_mod_cast (by omega : d ≠ 0)
      rw [if_pos h, if_pos h, Nat.cast_div h hd0]
    · rw [if_neg h, if_neg h, mul_zero]
  rw [hφ, hsmall, ← sum_filter_add_sum_filter_not m.divisors (· ≤ D), add_sub_cancel_left]
  have hD0 : (0 : ℝ) < D := by exact_mod_cast hD
  calc _ ≤ ∑ d ∈ m.divisors.filter (fun d => ¬ d ≤ D), |(μ d : ℝ) * ((m / d : ℕ) : ℝ)| := abs_sum_le_sum_abs _ _
    _ ≤ ∑ d ∈ m.divisors, (m : ℝ) / D := by
        refine le_trans (sum_le_sum (fun d hd => ?_)) (sum_le_sum_of_subset_of_nonneg (filter_subset _ _)
          (fun _ _ _ => div_nonneg (Nat.cast_nonneg _) hD0.le))
        obtain ⟨hdm, hdD⟩ := mem_filter.1 hd
        have hdvd := Nat.dvd_of_mem_divisors hdm
        have hd0 : (0 : ℝ) < d := by exact_mod_cast (by omega : 0 < d)
        rw [abs_mul, Nat.cast_div hdvd hd0.ne']
        have hμ : |(μ d : ℝ)| ≤ 1 := by
          have := abs_moebius_le_one (n := d); exact_mod_cast this
        calc |(μ d : ℝ)| * |(m : ℝ) / d| ≤ 1 * ((m : ℝ) / d) := by
              rw [abs_of_nonneg (div_nonneg (Nat.cast_nonneg _) hd0.le)]
              exact mul_le_mul_of_nonneg_right hμ (div_nonneg (Nat.cast_nonneg _) hd0.le)
          _ ≤ (m : ℝ) / D := by
              rw [one_mul]
              exact div_le_div_of_nonneg_left (Nat.cast_nonneg _) hD0 (by exact_mod_cast (by omega : D ≤ d))
    _ = (m.divisors.card : ℝ) * m / D := by rw [sum_const, nsmul_eq_mul, mul_div_assoc]

/-- The number of divisors summed along a progression. -/
lemma sum_card_divisors_le (A B J : ℕ) (hA : 1 ≤ A) :
    ∑ j ∈ range J, ((A * j + B).divisors.card : ℝ) ≤
      ((A * J + B : ℕ) : ℝ) * (1 + Real.log ((A * J + B : ℕ) : ℝ)) := by
  set N := A * J + B
  have hinj : Set.InjOn (fun j => A * j + B) (range J) := by
    intro x _ y _ h
    simp only at h
    have : A * x = A * y := by omega
    exact Nat.eq_of_mul_eq_mul_left (by omega) this
  rw [← sum_image (f := fun m => ((m.divisors.card : ℕ) : ℝ)) hinj]
  have hsub : (range J).image (fun j => A * j + B) ⊆ insert 0 (Ioc 0 N) := by
    intro m hm
    obtain ⟨j, hj, rfl⟩ := mem_image.1 hm
    have := mem_range.1 hj
    rcases Nat.eq_zero_or_pos (A * j + B) with h0 | h0
    · rw [h0]; exact mem_insert_self _ _
    · refine mem_insert_of_mem (mem_Ioc.2 ⟨h0, ?_⟩)
      have : A * j ≤ A * J := Nat.mul_le_mul_left _ this.le
      omega
  refine le_trans (sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => Nat.cast_nonneg _)) ?_
  rw [sum_insert (by simp), Nat.divisors_zero, card_empty, Nat.cast_zero, zero_add]
  have := DodAngles.sum_sigma0_le N
  simp only [sigma_zero_apply] at this
  exact this

/-! ### The two classes -/

/-- The class `j ≡ s (mod M)`, `j ≡ r (mod p)`. -/
def cls (M p s r j : ℕ) : Prop := j % M = s ∧ j % p = r

instance (M p s r : ℕ) : DecidablePred (cls M p s r) := fun j => by unfold cls; infer_instance

/-- The sum of `φ(A j + B)` over `j < J` in the class. -/
noncomputable def clsSum (A B M p s r J : ℕ) : ℝ :=
  ∑ j ∈ range J, (if cls M p s r j then ((A * j + B).totient : ℝ) else 0)

/-- The per-divisor part. -/
noncomputable def gd (A B d j : ℕ) : ℝ := if d ∣ A * j + B then ((A * j + B : ℕ) : ℝ) / d else 0

lemma clsSum_split (A B M p s r J D : ℕ) :
    clsSum A B M p s r J = ∑ d ∈ Icc 1 D, (μ d : ℝ) * ∑ j ∈ range J, (if cls M p s r j then gd A B d j else 0) +
      ∑ j ∈ range J, (if cls M p s r j then ((A * j + B).totient : ℝ) - small D (A * j + B) else 0) := by
  have h : ∀ j, (if cls M p s r j then ((A * j + B).totient : ℝ) else 0) =
      ∑ d ∈ Icc 1 D, (μ d : ℝ) * (if cls M p s r j then gd A B d j else 0) +
      (if cls M p s r j then ((A * j + B).totient : ℝ) - small D (A * j + B) else 0) := by
    intro j
    split_ifs
    · simp only [small, gd]; ring
    · simp
  rw [clsSum, sum_congr rfl (fun j _ => h j), sum_add_distrib, sum_comm]
  congr 1
  exact sum_congr rfl (fun d _ => by rw [mul_sum])

theorem tot_diff_bound (A B M p : ℕ) (hA : 1 ≤ A) (hM : 1 ≤ M) (hp : p.Prime) (hpM : ¬ p ∣ M)
    (s r1 r2 : ℕ) (hr1 : r1 < p) (hr2 : r2 < p)
    (h1 : ∀ j, j % p = r1 → ¬ p ∣ A * j + B) (h2 : ∀ j, j % p = r2 → ¬ p ∣ A * j + B)
    (J D : ℕ) (hD : 1 ≤ D) :
    |clsSum A B M p s r1 J - clsSum A B M p s r2 J| ≤
      D * (J * (A * p * M) + 2 * (p * M) * ((A * J + B : ℕ) : ℝ)) +
      2 * (((A * J + B : ℕ) : ℝ) / D * (((A * J + B : ℕ) : ℝ) * (1 + Real.log ((A * J + B : ℕ) : ℝ)))) := by
  set N : ℝ := ((A * J + B : ℕ) : ℝ) with hN
  have hN0 : 0 ≤ N := Nat.cast_nonneg _
  have hD0 : (0 : ℝ) < D := by exact_mod_cast hD
  have hmj : ∀ j < J, ((A * j + B : ℕ) : ℝ) ≤ N := fun j hj => by
    rw [hN]; exact_mod_cast (by have := Nat.mul_le_mul_left A hj.le; omega)
  -- the tails
  have htail : ∀ r, |∑ j ∈ range J, (if cls M p s r j then ((A * j + B).totient : ℝ) - small D (A * j + B)
      else 0)| ≤ N / D * (N * (1 + Real.log N)) := by
    intro r
    calc _ ≤ ∑ j ∈ range J, |if cls M p s r j then ((A * j + B).totient : ℝ) - small D (A * j + B) else 0| :=
          abs_sum_le_sum_abs _ _
      _ ≤ ∑ j ∈ range J, N / D * ((A * j + B).divisors.card : ℝ) := sum_le_sum (fun j hj => by
          split_ifs
          · refine le_trans (totient_sub_small D _ hD) ?_
            rw [mul_div_assoc, mul_comm]
            exact mul_le_mul_of_nonneg_right
              (div_le_div_of_nonneg_right (hmj j (mem_range.1 hj)) hD0.le) (Nat.cast_nonneg _)
          · simp only [abs_zero]; positivity)
      _ = N / D * ∑ j ∈ range J, ((A * j + B).divisors.card : ℝ) := by rw [mul_sum]
      _ ≤ N / D * (N * (1 + Real.log N)) :=
          mul_le_mul_of_nonneg_left (sum_card_divisors_le A B J hA) (div_nonneg hN0 hD0.le)
  -- the divisors d ≤ D
  have hdiv : ∀ d ∈ Icc 1 D, |∑ j ∈ range J, (if cls M p s r1 j then gd A B d j else 0) -
      ∑ j ∈ range J, (if cls M p s r2 j then gd A B d j else 0)| ≤ J * (A * p * M) + 2 * (p * M) * N := by
    intro d hd
    have hd1 := (mem_Icc.1 hd).1
    have hdR : (0 : ℝ) < d := by exact_mod_cast hd1
    by_cases hpd : p ∣ d
    · have hz : ∀ r, (∀ j, j % p = r → ¬ p ∣ A * j + B) →
          ∑ j ∈ range J, (if cls M p s r j then gd A B d j else 0) = 0 := by
        intro r hr
        refine sum_eq_zero (fun j _ => ?_)
        split_ifs with hc
        · rw [gd, if_neg (fun h => hr j hc.2 (dvd_trans hpd h))]
        · rfl
      rw [hz r1 h1, hz r2 h2, sub_zero, abs_zero]; positivity
    · have hco : Nat.Coprime p (M * d) :=
        Nat.Coprime.mul_right ((Nat.Prime.coprime_iff_not_dvd hp).2 hpM) ((Nat.Prime.coprime_iff_not_dvd hp).2 hpd)
      set δ := (Nat.chineseRemainder hco (r2 + p - r1) 0 : ℕ) with hδdef
      have hδp : δ ≡ r2 + p - r1 [MOD p] := (Nat.chineseRemainder hco (r2 + p - r1) 0).2.1
      have hδM : δ ≡ 0 [MOD M * d] := (Nat.chineseRemainder hco (r2 + p - r1) 0).2.2
      have hδlt : δ < p * (M * d) := Nat.chineseRemainder_lt_mul hco _ _ hp.ne_zero (by positivity)
      have hMd : M * d ∣ δ := Nat.modEq_zero_iff_dvd.1 hδM
      have hdδ : d ∣ δ := dvd_trans (Dvd.intro_left M rfl) hMd
      have hMδ : M ∣ δ := dvd_trans (Dvd.intro d rfl) hMd
      have hδr : δ + r1 ≡ r2 [MOD p] := by
        have := Nat.ModEq.add_right r1 hδp
        rw [show r2 + p - r1 + r1 = r2 + p by omega] at this
        exact this.trans (Nat.add_modEq_right)
      have hP : ∀ j, cls M p s r2 (j + δ) ↔ cls M p s r1 j := by
        intro j
        unfold cls
        have hm : (j + δ) % M = j % M := by
          obtain ⟨c, hc⟩ := hMδ
          rw [hc, Nat.add_mul_mod_self_left]
        rw [hm]
        apply and_congr_right
        intro _
        constructor
        · intro h
          have e1 : j + δ ≡ r2 [MOD p] := by
            unfold Nat.ModEq; rw [h, Nat.mod_eq_of_lt hr2]
          have e2 : j + δ ≡ r1 + δ [MOD p] := e1.trans (by rw [add_comm r1]; exact hδr.symm)
          have e3 : j ≡ r1 [MOD p] := Nat.ModEq.add_right_cancel' δ e2
          unfold Nat.ModEq at e3; rw [e3, Nat.mod_eq_of_lt hr1]
        · intro h
          have e3 : j ≡ r1 [MOD p] := by unfold Nat.ModEq; rw [h, Nat.mod_eq_of_lt hr1]
          have e4 : j + δ ≡ r2 [MOD p] := (Nat.ModEq.add_right δ e3).trans (by rw [add_comm]; exact hδr)
          unfold Nat.ModEq at e4; rw [e4, Nat.mod_eq_of_lt hr2]
      have hK : ∀ j < J, |gd A B d j| ≤ N / d := by
        intro j hj
        unfold gd
        split_ifs
        · rw [abs_of_nonneg (div_nonneg (Nat.cast_nonneg _) hdR.le)]
          exact div_le_div_of_nonneg_right (hmj j hj) hdR.le
        · simp only [abs_zero]; exact div_nonneg hN0 hdR.le
      have hδR : (δ : ℝ) ≤ p * (M * d) := by exact_mod_cast hδlt.le
      have hL : ∀ j, j + δ < J → |gd A B d (j + δ) - gd A B d j| ≤ A * p * M := by
        intro j _
        have hAδ : d ∣ A * δ := dvd_mul_of_dvd_right hdδ A
        have hiff : d ∣ A * (j + δ) + B ↔ d ∣ A * j + B := by
          rw [show A * (j + δ) + B = A * j + B + A * δ by ring]
          constructor
          · intro h
            have := Nat.dvd_sub h hAδ
            rwa [Nat.add_sub_cancel] at this
          · intro h; exact dvd_add h hAδ
        unfold gd
        by_cases hx : d ∣ A * j + B
        · rw [if_pos (hiff.2 hx), if_pos hx]
          have e : ((A * (j + δ) + B : ℕ) : ℝ) / d - ((A * j + B : ℕ) : ℝ) / d = (A : ℝ) * δ / d := by
            push_cast; field_simp; ring
          rw [e, abs_of_nonneg (by positivity), div_le_iff₀ hdR]
          have hA0 : (0 : ℝ) ≤ A := Nat.cast_nonneg _
          nlinarith
        · rw [if_neg (mt hiff.1 hx), if_neg hx, sub_zero, abs_zero]; positivity
      have := shift_sum (cls M p s r1) (cls M p s r2) (gd A B d) δ J (N / d) (A * p * M)
        (div_nonneg hN0 hdR.le) (by positivity) hP hK hL
      refine le_trans this ?_
      have : 2 * (δ : ℝ) * (N / d) ≤ 2 * (p * M) * N := by
        have hq : (δ : ℝ) / d ≤ p * M := by
          rw [div_le_iff₀ hdR]; linarith [hδR, show (p : ℝ) * (M * d) = p * M * d by ring]
        have e : 2 * (δ : ℝ) * (N / d) = 2 * ((δ / d) * N) := by ring
        rw [e]
        have := mul_le_mul_of_nonneg_right hq hN0
        linarith
      linarith
  rw [clsSum_split A B M p s r1 J D, clsSum_split A B M p s r2 J D]
  have hsum : |∑ d ∈ Icc 1 D, (μ d : ℝ) * ∑ j ∈ range J, (if cls M p s r1 j then gd A B d j else 0) -
      ∑ d ∈ Icc 1 D, (μ d : ℝ) * ∑ j ∈ range J, (if cls M p s r2 j then gd A B d j else 0)| ≤
      D * (J * (A * p * M) + 2 * (p * M) * N) := by
    rw [← sum_sub_distrib]
    calc _ ≤ ∑ d ∈ Icc 1 D, |(μ d : ℝ) * ∑ j ∈ range J, (if cls M p s r1 j then gd A B d j else 0) -
          (μ d : ℝ) * ∑ j ∈ range J, (if cls M p s r2 j then gd A B d j else 0)| := abs_sum_le_sum_abs _ _
      _ ≤ ∑ d ∈ Icc 1 D, (J * (A * p * M) + 2 * (p * M) * N) := sum_le_sum (fun d hd => by
          rw [← mul_sub, abs_mul]
          have hμ : |(μ d : ℝ)| ≤ 1 := by have := abs_moebius_le_one (n := d); exact_mod_cast this
          calc _ ≤ 1 * (J * (A * p * M) + 2 * (p * M) * N) :=
                mul_le_mul hμ (hdiv d hd) (abs_nonneg _) zero_le_one
            _ = _ := one_mul _)
      _ = D * (J * (A * p * M) + 2 * (p * M) * N) := by
          rw [sum_const, Nat.card_Icc, nsmul_eq_mul]; simp
  have t1 := htail r1
  have t2 := htail r2
  rw [abs_le] at t1 t2 hsum ⊢
  constructor <;> linarith [t1.1, t1.2, t2.1, t2.2, hsum.1, hsum.2]

end DodAngles.TotClass
