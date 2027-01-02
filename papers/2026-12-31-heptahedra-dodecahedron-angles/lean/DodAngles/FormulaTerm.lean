import Mathlib
import DodAngles.ClassT
import DodAngles.FormulaSide

/-!
# The formula side of Theorem 1, part 2: one totient term of a formula in `𝒯`

For a term `e(n) φ_ρ(a n + b)` of a formula in `𝒯` (`ClassT.Term`, counted where `a n + b` is a positive integer),
primes `p ≠ p′` not dividing a period `L` of the term, residues `r₁, r₂` modulo `p` on which `p` divides no value
`a n + b`, and a residue `s` modulo `p′`: the sums of the term over `n < N` with `n ≡ r₁` and with `n ≡ r₂` (mod `p`),
both with `n ≡ s` (mod `p′`), differ by `o(N²)` (`term_row_littleO`).

Proof: for `n ≥ n₁ = L k` (where `a n + b > 0`) write `n = n₁ + v + L j`, `v < L`; on each progression the term is
`e(n₁ + v) φ_ρ(A j + m_v)` with `A = a L` or it vanishes, the residues of `n` become residues of `j`
(`FormulaSide.mod_iff_of_coprime`) and `FormulaSide.phiRho_diff_littleO` applies.

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.FormulaTerm

open DodAngles.ClassT DodAngles.TotClass DodAngles.FormulaSide

/-- The sum of `f n` over `n < N` with `n ≡ r (mod p)`, `n ≡ s (mod p′)`. -/
noncomputable def rowSum (f : ℕ → ℝ) (p p' r s N : ℕ) : ℝ :=
  ∑ n ∈ range N, (if n % p = r ∧ n % p' = s then f n else 0)

/-! ### The term on a progression -/

lemma natVal_iff (q : ℚ) : (q.den = 1 ∧ 0 < q) ↔ ∃ m : ℕ, 0 < m ∧ (m : ℚ) = q := by
  constructor
  · rintro ⟨h1, h2⟩
    have hq : (q.num : ℚ) = q := (Rat.den_eq_one_iff q).1 h1
    have hn : 0 < q.num := Rat.num_pos.2 h2
    refine ⟨q.num.toNat, by omega, ?_⟩
    rw [← hq]; exact_mod_cast Int.toNat_of_nonneg hn.le
  · rintro ⟨m, hm, rfl⟩
    exact ⟨Rat.den_natCast m, by exact_mod_cast hm⟩

lemma totTerm_of_nat (ρ a b : ℚ) (n m : ℕ) (hm : 0 < m) (h : (m : ℚ) = a * n + b) :
    totTerm ρ a b n = (phiRho (ρ : ℝ) m : ℚ) := by
  unfold totTerm
  rw [if_pos ((natVal_iff _).2 ⟨m, hm, h⟩), ← h, Rat.num_natCast, Int.toNat_natCast]

lemma totTerm_of_not_nat (ρ a b : ℚ) (n : ℕ) (h : ∀ m : ℕ, 0 < m → (m : ℚ) ≠ a * n + b) :
    totTerm ρ a b n = 0 := by
  unfold totTerm
  rw [if_neg (fun h' => by obtain ⟨m, hm, e⟩ := (natVal_iff _).1 h'; exact h m hm e)]

lemma e_prog {e : ℕ → ℚ} {L : ℕ} (hL : ∀ n, e (n + L) = e n) (u j : ℕ) : e (u + L * j) = e u := by
  induction j with
  | zero => simp
  | succ j ih => rw [show u + L * (j + 1) = u + L * j + L by ring, hL, ih]

lemma totTerm_prog_nat (ρ a b : ℚ) {L A : ℕ} (hA : (A : ℚ) = a * L) (u j m : ℕ) (hm : 0 < m)
    (h : (m : ℚ) = a * u + b) : totTerm ρ a b (u + L * j) = (phiRho (ρ : ℝ) (A * j + m) : ℚ) := by
  apply totTerm_of_nat _ _ _ _ _ (by omega)
  push_cast; rw [h, hA]; ring

lemma totTerm_prog_not (ρ a b : ℚ) {L A : ℕ} (hA : (A : ℚ) = a * L) (u j : ℕ) (hpos : 0 < a * u + b)
    (h : ∀ m : ℕ, (m : ℚ) ≠ a * u + b) : totTerm ρ a b (u + L * j) = 0 := by
  apply totTerm_of_not_nat
  intro m _ hm
  have e : ((u + L * j : ℕ) : ℚ) = u + L * j := by push_cast; ring
  rw [e] at hm
  have hAj : (A * j : ℚ) < m := by
    have : (m : ℚ) = a * u + b + A * j := by rw [hm, hA]; ring
    linarith
  have hlt : A * j < m := by exact_mod_cast hAj
  apply h (m - A * j)
  rw [Nat.cast_sub hlt.le]; push_cast; rw [hm, hA]; ring

/-! ### Progressions of a range -/

lemma filter_range_prog (c L N : ℕ) (hL : 1 ≤ L) :
    (range N).filter (fun j => c + L * j < N) = range ((N - c + L - 1) / L) := by
  ext j
  simp only [mem_filter, mem_range]
  rw [show j < (N - c + L - 1) / L ↔ j + 1 ≤ (N - c + L - 1) / L from Nat.lt_iff_add_one_le,
    Nat.le_div_iff_mul_le (by omega), add_mul, one_mul, mul_comm j L]
  have hjx : j ≤ L * j := Nat.le_mul_of_pos_left j (by omega)
  generalize L * j = x at hjx ⊢
  omega

/-- A function of `J` that is `o(J²)`, taken at `J = ⌈(N − u)/L⌉`, is `o(N²)`. -/
lemma comp_prog (g : ℕ → ℝ) (hg : Tendsto (fun J : ℕ => g J / (J : ℝ) ^ 2) atTop (𝓝 0)) (u L : ℕ) (hL : 1 ≤ L) :
    Tendsto (fun N : ℕ => g ((N - u + L - 1) / L) / (N : ℝ) ^ 2) atTop (𝓝 0) := by
  set J : ℕ → ℕ := fun N => (N - u + L - 1) / L
  have hJ : Tendsto J atTop atTop := by
    refine tendsto_atTop_atTop.2 (fun b => ⟨u + L * b, fun N hN => ?_⟩)
    simp only [J]
    rw [Nat.le_div_iff_mul_le (by omega)]
    have : b * L = L * b := mul_comm _ _
    omega
  have hgn : Tendsto (fun N => |g (J N) / (J N : ℝ) ^ 2|) atTop (𝓝 0) := by
    have := (hg.comp hJ).abs
    simpa [Function.comp] using this
  refine squeeze_zero_norm' ?_ hgn
  filter_upwards [hJ.eventually_ge_atTop 1, eventually_ge_atTop 1] with N hJ1 hN1
  rw [Real.norm_eq_abs]
  have hJN : J N ≤ N := by
    simp only [J]
    rw [Nat.div_le_iff_le_mul_add_pred (by omega)]
    have : N ≤ L * N := Nat.le_mul_of_pos_left N (by omega)
    have : N * L = L * N := mul_comm _ _
    omega
  have h1 : (0 : ℝ) < (J N : ℝ) ^ 2 := by have : (1 : ℝ) ≤ J N := by exact_mod_cast hJ1
                                          positivity
  have h2 : ((J N : ℝ)) ^ 2 ≤ (N : ℝ) ^ 2 := by
    have : (J N : ℝ) ≤ N := by exact_mod_cast hJN
    have : (0 : ℝ) ≤ J N := Nat.cast_nonneg _
    nlinarith
  rw [abs_div, abs_div, abs_of_pos h1, abs_of_pos (lt_of_lt_of_le h1 h2)]
  exact div_le_div_of_nonneg_left (abs_nonneg _) h1 h2

/-! ### One term -/

theorem term_row_littleO (t : Term) (ht : t.ok) {p p' : ℕ} (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p')
    (L : ℕ) (hL : 1 ≤ L) (hLe : ∀ n, t.e (n + L) = t.e n) (A : ℕ) (hA : (A : ℚ) = t.a * L)
    (hpL : ¬ p ∣ L) (hp'L : ¬ p' ∣ L) (r1 r2 s : ℕ) (hr1 : r1 < p) (hr2 : r2 < p) (hs : s < p')
    (hdiv : ∀ (n m : ℕ), (n % p = r1 ∨ n % p = r2) → (m : ℚ) = t.a * n + t.b → ¬ p ∣ m) :
    Tendsto (fun N : ℕ => (rowSum (fun n => (t.eval n : ℝ)) p p' r1 s N -
      rowSum (fun n => (t.eval n : ℝ)) p p' r2 s N) / (N : ℝ) ^ 2) atTop (𝓝 0) := by
  obtain ⟨he, ha, hρ0, -⟩ := ht
  have hρ : (0 : ℝ) ≤ (t.ρ : ℝ) := by exact_mod_cast hρ0.le
  have hA1 : 1 ≤ A := by
    have : (0 : ℚ) < A := by rw [hA]; exact mul_pos ha (by exact_mod_cast (by omega : 0 < L))
    exact_mod_cast this
  have hpp' : ¬ p ∣ p' := fun h => hpp ((Nat.prime_dvd_prime_iff_eq hp hp').1 h)
  -- a start n₁ = L k beyond which a n + b > 0
  obtain ⟨k, hk⟩ := exists_nat_gt (|t.b| / t.a)
  set n1 := L * k with hn1
  have hpos : ∀ n, n1 ≤ n → 0 < t.a * n + t.b := by
    intro n hn
    have hkn : (k : ℚ) ≤ n := by exact_mod_cast le_trans (Nat.le_mul_of_pos_left k (by omega)) hn
    have : |t.b| < t.a * k := by rwa [div_lt_iff₀ ha, mul_comm] at hk
    have := neg_abs_le t.b
    nlinarith
  set F : ℕ → ℕ → ℝ := fun r n => if n % p = r ∧ n % p' = s then (t.eval n : ℝ) else 0 with hF
  -- the sum on one progression, r₁ minus r₂
  set G : ℕ → ℕ → ℝ := fun v J => ∑ j ∈ range J, (F r1 (n1 + v + L * j) - F r2 (n1 + v + L * j)) with hG
  have hGlim : ∀ v ∈ range L, Tendsto (fun J : ℕ => G v J / (J : ℝ) ^ 2) atTop (𝓝 0) := by
    intro v _
    set u := n1 + v
    have hu : 0 < t.a * u + t.b := hpos u (by omega)
    obtain ⟨ρ1, hρ1, hm1⟩ := mod_iff_of_coprime hp hpL u r1 hr1
    obtain ⟨ρ2, hρ2, hm2⟩ := mod_iff_of_coprime hp hpL u r2 hr2
    obtain ⟨σ, -, hσ⟩ := mod_iff_of_coprime hp' hp'L u s hs
    by_cases hex : ∃ m : ℕ, (m : ℚ) = t.a * u + t.b
    · obtain ⟨m, hm⟩ := hex
      have hm0 : 0 < m := by have : (0 : ℚ) < m := by rw [hm]; exact hu
                             exact_mod_cast this
      have hval : ∀ j, (t.eval (u + L * j) : ℝ) = (t.e u : ℝ) * ((phiRho (t.ρ : ℝ) (A * j + m) : ℕ) : ℝ) := by
        intro j
        unfold Term.eval
        rw [e_prog hLe, totTerm_prog_nat t.ρ t.a t.b hA u j m hm0 hm]
        push_cast; ring
      have hcls : ∀ r ρ', (∀ j, (u + L * j) % p = r ↔ j % p = ρ') → ∀ j,
          F r (u + L * j) = (t.e u : ℝ) * (if cls p' p σ ρ' j then ((phiRho (t.ρ : ℝ) (A * j + m) : ℕ) : ℝ) else 0) := by
        intro r ρ' hr j
        have hc : ((u + L * j) % p = r ∧ (u + L * j) % p' = s) ↔ cls p' p σ ρ' j := by
          unfold cls; rw [hr j, hσ j, and_comm]
        simp only [hF]
        by_cases h : cls p' p σ ρ' j
        · rw [if_pos (hc.2 h), if_pos h]; exact hval j
        · rw [if_neg (fun h' => h (hc.1 h')), if_neg h]; ring
      have hGeq : ∀ J, G v J = (t.e u : ℝ) * (clsSumR (t.ρ : ℝ) A m p' p σ ρ1 J - clsSumR (t.ρ : ℝ) A m p' p σ ρ2 J) := by
        intro J
        simp only [hG, clsSumR]
        rw [← sum_sub_distrib, mul_sum]
        refine sum_congr rfl (fun j _ => ?_)
        rw [hcls r1 ρ1 hm1 j, hcls r2 ρ2 hm2 j]; ring
      have hdj : ∀ r ρ', (r = r1 ∨ r = r2) → (∀ j, (u + L * j) % p = r ↔ j % p = ρ') →
          ∀ j, j % p = ρ' → ¬ p ∣ A * j + m := by
        intro r ρ' hr hiff j hj
        apply hdiv (u + L * j) (A * j + m)
        · rcases hr with rfl | rfl
          · exact Or.inl ((hiff j).2 hj)
          · exact Or.inr ((hiff j).2 hj)
        · push_cast; rw [hA]; linear_combination hm
      have := (phiRho_diff_littleO (t.ρ : ℝ) hρ A m p' p hA1 hp'.one_lt.le hp hpp' σ ρ1 ρ2 hρ1 hρ2
        (hdj r1 ρ1 (Or.inl rfl) hm1) (hdj r2 ρ2 (Or.inr rfl) hm2)).const_mul (t.e u : ℝ)
      simp only [mul_zero] at this
      refine this.congr (fun J => ?_)
      rw [hGeq]; ring
    · simp only [not_exists] at hex
      have hz : ∀ r j, F r (u + L * j) = 0 := by
        intro r j
        simp only [hF]
        split_ifs
        · unfold Term.eval
          rw [totTerm_prog_not t.ρ t.a t.b hA u j hu hex]; simp
        · rfl
      have : ∀ J, G v J = 0 := fun J => by
        simp only [hG]
        exact sum_eq_zero (fun j _ => by
          show F r1 (u + L * j) - F r2 (u + L * j) = 0
          rw [hz r1 j, hz r2 j, sub_self])
      simp only [this, zero_div]; exact tendsto_const_nhds
  -- decomposition of the row sums for N ≥ n₁
  have hdec : ∀ r N, n1 ≤ N → rowSum (fun n => (t.eval n : ℝ)) p p' r s N =
      ∑ n ∈ range n1, F r n + ∑ v ∈ range L, ∑ j ∈ range ((N - (n1 + v) + L - 1) / L), F r (n1 + v + L * j) := by
    intro r N hN
    unfold rowSum
    rw [← sum_range_add_sum_Ico _ hN]
    congr 1
    have hpart : ∀ n ∈ Ico n1 N, F r n =
        ∑ v ∈ range L, (if n1 + v ≤ n ∧ n % L = (n1 + v) % L then F r n else 0) := by
      intro n hn
      have hnn := (mem_Ico.1 hn).1
      rw [sum_eq_single (n % L)]
      · rw [if_pos]
        refine ⟨?_, ?_⟩
        · have h1 := Nat.mod_add_div n L
          have h2 : k ≤ n / L := by rw [Nat.le_div_iff_mul_le (by omega), mul_comm]; exact hnn
          have h3 : n1 ≤ L * (n / L) := by rw [hn1]; exact Nat.mul_le_mul_left L h2
          generalize L * (n / L) = y at h1 h3
          omega
        · rw [hn1, add_comm, Nat.add_mul_mod_self_left, Nat.mod_mod]
      · intro v hv hne
        rw [if_neg]
        rintro ⟨-, h⟩
        rw [hn1, add_comm, Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt (mem_range.1 hv)] at h
        exact hne h.symm
      · intro h; exact absurd (mem_range.2 (Nat.mod_lt n (by omega))) h
    rw [sum_congr rfl hpart, sum_comm]
    refine sum_congr rfl (fun v _ => ?_)
    have e1 : ∑ n ∈ Ico n1 N, (if n1 + v ≤ n ∧ n % L = (n1 + v) % L then F r n else 0) =
        ∑ n ∈ range N, (if n1 + v ≤ n ∧ n % L = (n1 + v) % L then F r n else 0) := by
      rw [← sum_range_add_sum_Ico _ hN]
      symm
      rw [add_eq_right]
      exact sum_eq_zero (fun n hn => by rw [if_neg]; rintro ⟨h, -⟩; have := mem_range.1 hn; omega)
    rw [e1, sum_progression (F r) L (n1 + v) N hL, ← sum_filter, filter_range_prog _ _ _ hL]
  -- the boundary part is constant
  set B : ℝ := ∑ n ∈ range n1, F r1 n - ∑ n ∈ range n1, F r2 n
  have hlimB : Tendsto (fun N : ℕ => B / (N : ℝ) ^ 2) atTop (𝓝 0) := by
    have := (tendsto_const_nhds (x := B)).div_atTop
      ((tendsto_pow_atTop (by norm_num : (2 : ℕ) ≠ 0)).comp (tendsto_natCast_atTop_atTop (R := ℝ)))
    simpa using this
  have hlimV := tendsto_finset_sum (range L) (fun v hv => comp_prog (G v) (hGlim v hv) (n1 + v) L hL)
  simp only [sum_const_zero] at hlimV
  have := hlimB.add hlimV
  rw [add_zero] at this
  refine this.congr' (eventually_atTop.2 ⟨n1, fun N hN => ?_⟩)
  show _ = (rowSum (fun n => (t.eval n : ℝ)) p p' r1 s N - rowSum (fun n => (t.eval n : ℝ)) p p' r2 s N) / (N : ℝ) ^ 2
  rw [hdec r1 N hN, hdec r2 N hN, ← sum_div, ← add_div]
  have hGs : ∑ v ∈ range L, G v ((N - (n1 + v) + L - 1) / L) =
      ∑ v ∈ range L, ∑ j ∈ range ((N - (n1 + v) + L - 1) / L), F r1 (n1 + v + L * j) -
      ∑ v ∈ range L, ∑ j ∈ range ((N - (n1 + v) + L - 1) / L), F r2 (n1 + v + L * j) := by
    rw [← sum_sub_distrib]
    refine sum_congr rfl (fun v _ => ?_)
    simp only [hG]; rw [sum_sub_distrib]
  rw [hGs]
  simp only [B]
  ring

end DodAngles.FormulaTerm
