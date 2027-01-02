import Mathlib
import DodAngles.Theorem1

/-!
# The plane family `L(n)` (Theorem 5(b)) in the mixed differences of Theorem 1

`L(n) = Σ_{N ∈ {n, n+1, n+2}, N even, N ≥ 6} [(N/2 − 1 − [4 | N])/2 − [4 | N] c′(N/2)]`, with
`c′(M) = #{1 ≤ b < M/2 : gcd(b, M) = 1, 3 ∤ b}` (`Lf`, `cprime`). For `M ≥ 3`,
`c′(M) = φ_{1/2}(M) − [3 ∤ M] φ_{1/6}(M)` (`cprime_eq`), so `12 L(n)` is, for `n ≥ 6`, a quasi-linear function plus
six terms of the class `𝒯` (`L_rep`). Hence its mixed difference is `o(N²)` on `𝒬₀ = {0, c} × {−1, c′}`
(`L_small_base`, with `FormulaMixed.terms_mixD`) and on `𝒬₁ = 𝒬₀ + P` (`L_small_shift`, every term on the side of `p`).

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.GoldenL

open DodAngles.ClassT DodAngles.FormulaTerm DodAngles.FormulaMixed DodAngles.Theorem1

/-- `c′(M)`. -/
def cprime (M : ℕ) : ℕ := ((Icc 1 M).filter (fun b => 2 * b < M ∧ Nat.Coprime b M ∧ ¬ 3 ∣ b)).card

/-- One summand of `L(n)`. -/
noncomputable def Lterm (N : ℕ) : ℝ :=
  if N % 2 = 0 ∧ 6 ≤ N then
    (((N / 2 : ℕ) : ℝ) - 1 - (if N % 4 = 0 then 1 else 0)) / 2 - (if N % 4 = 0 then (cprime (N / 2) : ℝ) else 0)
  else 0

/-- **`L(n)`** (Theorem 5(b)). -/
noncomputable def Lf (n : ℕ) : ℝ := Lterm n + Lterm (n + 1) + Lterm (n + 2)

/-! ### `c′` as partial totients -/

lemma floor_half (M : ℕ) : ⌊((1 / 2 : ℚ) : ℝ) * M⌋₊ = M / 2 := by
  rw [show ((1 / 2 : ℚ) : ℝ) * M = (M : ℝ) / (2 : ℕ) by push_cast; ring]
  exact Nat.floor_div_eq_div M 2

lemma floor_sixth (M : ℕ) : ⌊((1 / 6 : ℚ) : ℝ) * M⌋₊ = M / 6 := by
  rw [show ((1 / 6 : ℚ) : ℝ) * M = (M : ℝ) / (6 : ℕ) by push_cast; ring]
  exact Nat.floor_div_eq_div M 6

lemma cprime_add (M : ℕ) (hM : 3 ≤ M) :
    cprime M + (if 3 ∣ M then 0 else phiRho ((1 / 6 : ℚ) : ℝ) M) = phiRho ((1 / 2 : ℚ) : ℝ) M := by
  unfold phiRho coprimeUpTo
  rw [floor_half, floor_sixth]
  set Sh := (Icc 1 (M / 2)).filter (fun r => Nat.Coprime r M)
  have hsplit := card_filter_add_card_filter_not (s := Sh) (p := fun b => ¬ 3 ∣ b)
  have h1 : Sh.filter (fun b => ¬ 3 ∣ b) = (Icc 1 M).filter (fun b => 2 * b < M ∧ Nat.Coprime b M ∧ ¬ 3 ∣ b) := by
    ext b
    simp only [Sh, mem_filter, mem_Icc]
    constructor
    · rintro ⟨⟨⟨h1, h2⟩, hc⟩, h3⟩
      refine ⟨⟨h1, by omega⟩, ?_, hc, h3⟩
      by_contra hb
      have hbM : M = 2 * b := by omega
      rw [hbM] at hc
      have := Nat.Coprime.coprime_mul_left_right hc
      rw [Nat.coprime_self] at this
      omega
    · rintro ⟨⟨h1, -⟩, h2, hc, h3⟩
      exact ⟨⟨⟨h1, by omega⟩, hc⟩, h3⟩
  rw [h1] at hsplit
  unfold cprime
  rw [← hsplit]
  congr 1
  split_ifs with h3
  · rw [eq_comm, card_eq_zero, filter_eq_empty_iff]
    intro b hb hb3
    simp only [Sh, mem_filter] at hb
    have := Nat.Coprime.coprime_dvd_left (not_not.1 hb3) hb.2
    have h33 : ¬ Nat.Coprime 3 M := fun hc => by
      have := Nat.Coprime.coprime_dvd_right h3 hc; simp at this
    exact h33 (Nat.Coprime.coprime_dvd_left (dvd_refl 3) (Nat.Coprime.coprime_dvd_left (dvd_refl 3) this))
  · have h3M : Nat.Coprime 3 M := (Nat.Prime.coprime_iff_not_dvd Nat.prime_three).2 h3
    refine (card_nbij' (fun b => b / 3) (fun b => 3 * b) ?_ ?_ ?_ ?_).symm
    · intro b hb
      simp only [Sh, mem_filter, mem_Icc, not_not, coe_filter, Set.mem_setOf_eq] at hb ⊢
      obtain ⟨⟨⟨h1, h2⟩, hc⟩, ⟨k, rfl⟩⟩ := hb
      refine ⟨⟨by omega, by omega⟩, ?_⟩
      rw [show 3 * k / 3 = k by omega]
      exact Nat.Coprime.coprime_dvd_left (dvd_mul_left k 3) hc
    · intro b hb
      simp only [Sh, mem_filter, mem_Icc, not_not, coe_filter, Set.mem_setOf_eq] at hb ⊢
      obtain ⟨⟨h1, h2⟩, hc⟩ := hb
      exact ⟨⟨⟨by omega, by omega⟩, Nat.coprime_mul_iff_left.2 ⟨h3M, hc⟩⟩, dvd_mul_right 3 b⟩
    · intro b hb
      simp only [Sh, mem_filter, not_not, coe_filter, Set.mem_setOf_eq] at hb
      obtain ⟨k, rfl⟩ := hb.2
      dsimp only; omega
    · intro b _
      dsimp only; omega

/-! ### `12 L(n)` in the form of `𝒯` -/

/-- The coefficient of `φ_{1/2}((n + i)/2)`. -/
def eA (i n : ℕ) : ℚ := if (n + i) % 4 = 0 then -12 else 0
/-- The coefficient of `φ_{1/6}((n + i)/2)`. -/
def eB (i n : ℕ) : ℚ := if (n + i) % 4 = 0 ∧ ¬ 3 ∣ (n + i) / 2 then 12 else 0

/-- The six terms. -/
def TL : List Term :=
  [⟨eA 0, 1 / 2, 1 / 2, 0⟩, ⟨eB 0, 1 / 6, 1 / 2, 0⟩, ⟨eA 1, 1 / 2, 1 / 2, 1 / 2⟩, ⟨eB 1, 1 / 6, 1 / 2, 1 / 2⟩,
    ⟨eA 2, 1 / 2, 1 / 2, 1⟩, ⟨eB 2, 1 / 6, 1 / 2, 1⟩]

lemma eA_per (i n : ℕ) : eA i (n + 4) = eA i n := by
  unfold eA; rw [show (n + 4 + i) % 4 = (n + i) % 4 by omega]

lemma eB_per (i n : ℕ) : eB i (n + 12) = eB i n := by
  unfold eB
  have h1 : (n + 12 + i) % 4 = (n + i) % 4 := by omega
  have h2 : (3 ∣ (n + 12 + i) / 2) ↔ (3 ∣ (n + i) / 2) := by omega
  simp only [h1, h2]

lemma TL_ok : ∀ t ∈ TL, t.ok := by
  intro t ht
  simp only [TL, List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl | rfl | rfl | rfl | rfl <;>
    first
    | exact ⟨⟨4, by norm_num, eA_per _⟩, by norm_num, by norm_num, by norm_num⟩
    | exact ⟨⟨12, by norm_num, eB_per _⟩, by norm_num, by norm_num, by norm_num⟩

/-- The slope and the intercept of one summand. -/
noncomputable def qa (i n : ℕ) : ℝ := if (n + i) % 2 = 0 then 3 else 0
noncomputable def qb (i n : ℕ) : ℝ :=
  if (n + i) % 2 = 0 then (3 * (i : ℝ) - 6 - (if (n + i) % 4 = 0 then 6 else 0)) else 0
noncomputable def eL (n : ℕ) : ℝ := qa 0 n + qa 1 n + qa 2 n
noncomputable def eL' (n : ℕ) : ℝ := qb 0 n + qb 1 n + qb 2 n

lemma qa_per (i n : ℕ) : qa i (n + 4) = qa i n := by
  unfold qa; rw [show (n + 4 + i) % 2 = (n + i) % 2 by omega]
lemma qb_per (i n : ℕ) : qb i (n + 4) = qb i n := by
  unfold qb; rw [show (n + 4 + i) % 2 = (n + i) % 2 by omega, show (n + 4 + i) % 4 = (n + i) % 4 by omega]
lemma eL_per (n : ℕ) : eL (n + 4) = eL n := by simp only [eL, qa_per]
lemma eL'_per (n : ℕ) : eL' (n + 4) = eL' n := by simp only [eL', qb_per]

lemma tot_half (ρ : ℚ) (i n : ℕ) (hev : (n + i) % 2 = 0) (hpos : 2 ≤ n + i) :
    totTerm ρ (1 / 2) ((i : ℚ) / 2) n = (phiRho (ρ : ℝ) ((n + i) / 2) : ℚ) := by
  apply totTerm_of_nat _ _ _ _ _ (by omega)
  have h2 : (2 : ℕ) ∣ n + i := Nat.dvd_of_mod_eq_zero hev
  rw [Nat.cast_div h2 (by norm_num)]; push_cast; ring

/-- One summand. -/
lemma Lterm_rep (i n : ℕ) (b : ℚ) (hb : b = (i : ℚ) / 2) (hn : 6 ≤ n + i) :
    12 * Lterm (n + i) = qa i n * n + qb i n +
      ((eA i n : ℝ) * (totTerm (1 / 2) (1 / 2) b n : ℝ) + (eB i n : ℝ) * (totTerm (1 / 6) (1 / 2) b n : ℝ)) := by
  subst hb
  unfold qa qb
  unfold Lterm eA eB
  by_cases hev : (n + i) % 2 = 0
  · have hh : (((n + i) / 2 : ℕ) : ℝ) = ((n : ℝ) + i) / 2 := by
      rw [Nat.cast_div (Nat.dvd_of_mod_eq_zero hev) (by norm_num)]; push_cast; ring
    rw [tot_half _ i n hev (by omega), tot_half _ i n hev (by omega)]
    by_cases h4 : (n + i) % 4 = 0
    · have hc := cprime_add ((n + i) / 2) (by omega)
      have hc' : (cprime ((n + i) / 2) : ℝ) = (phiRho ((1 / 2 : ℚ) : ℝ) ((n + i) / 2) : ℝ) -
          (if 3 ∣ (n + i) / 2 then 0 else (phiRho ((1 / 6 : ℚ) : ℝ) ((n + i) / 2) : ℝ)) := by
        rw [← hc]; split_ifs <;> push_cast <;> ring
      simp only [hev, h4, true_and, if_true, show 6 ≤ n + i from hn, and_self]
      rw [hh, hc']
      by_cases h3 : 3 ∣ (n + i) / 2
      · simp only [h3, if_true, not_true_eq_false, if_false]; push_cast; ring
      · simp only [h3, if_false, not_false_eq_true, if_true]; push_cast; ring
    · simp only [hev, h4, true_and, if_true, if_false, show 6 ≤ n + i from hn, and_self, false_and]
      rw [hh]; push_cast; ring
  · have h4 : ¬ (n + i) % 4 = 0 := by omega
    simp only [hev, h4, false_and, if_false]; push_cast; ring

/-- **`12 L(n)` in the form of `𝒯`**, for `n ≥ 6`. -/
theorem L_rep (n : ℕ) (hn : 6 ≤ n) : 12 * Lf n = (eL n * n + eL' n) + (evalL TL n : ℝ) := by
  have r0 := Lterm_rep 0 n 0 (by norm_num) (by omega)
  have r1 := Lterm_rep 1 n (1 / 2) (by norm_num) (by omega)
  have r2 := Lterm_rep 2 n 1 (by norm_num) (by omega)
  simp only [Nat.add_zero] at r0
  simp only [Lf, eL, eL', evalL, TL, Term.eval, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil]
  push_cast
  linarith

/-! ### The mixed differences -/

lemma avoid_TL (p c : ℕ) (hp : p.Prime) (hc0 : ¬ p ∣ c) (hc1 : ¬ p ∣ c + 1) (hc2 : ¬ p ∣ c + 2) :
    ∀ t ∈ TL, FormulaMixed.Avoid t p (c % p) := by
  have key : ∀ i : ℕ, i < 3 → ¬ p ∣ c + i → ∀ n m : ℕ, n % p = c % p → (m : ℚ) = 1 / 2 * n + (i : ℚ) / 2 →
      ¬ p ∣ m := by
    intro i hi hci n m hn hm hpm
    have h2m : 2 * m = n + i := by
      have : (2 * m : ℚ) = n + i := by rw [show (2 * m : ℚ) = 2 * (m : ℚ) by push_cast; ring, hm]; ring
      exact_mod_cast this
    have hd : p ∣ n + i := h2m ▸ dvd_mul_of_dvd_right hpm 2
    have hmod : n + i ≡ c + i [MOD p] := Nat.ModEq.add_right i hn
    exact hci ((Nat.ModEq.dvd_iff hmod (dvd_refl p)).1 hd)
  intro t ht
  simp only [TL, List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl | rfl | rfl | rfl | rfl
  · exact fun n m hn hm => key 0 (by norm_num) (by simpa using hc0) n m hn (by simpa using hm)
  · exact fun n m hn hm => key 0 (by norm_num) (by simpa using hc0) n m hn (by simpa using hm)
  · exact fun n m hn hm => key 1 (by norm_num) hc1 n m hn (by simpa using hm)
  · exact fun n m hn hm => key 1 (by norm_num) hc1 n m hn (by simpa using hm)
  · exact fun n m hn hm => key 2 (by norm_num) hc2 n m hn (by norm_num at hm ⊢; linarith)
  · exact fun n m hn hm => key 2 (by norm_num) hc2 n m hn (by norm_num at hm ⊢; linarith)

/-- Terms on the side of `p` at two residues. -/
theorem terms_mixD_pside (L : List Term) (hL : ∀ t ∈ L, t.ok) :
    ∃ B : ℕ, ∀ p p' r1 r2 s1 s2 : ℕ, p.Prime → p'.Prime → p ≠ p' → B < p → B < p' → r1 < p → r2 < p →
      s1 < p' → s2 < p' → (∀ t ∈ L, FormulaMixed.Avoid t p r1 ∧ FormulaMixed.Avoid t p r2) →
      Small (mixD (fun n => (evalL L n : ℝ)) p p' r1 r2 s1 s2) := by
  induction L with
  | nil =>
    refine ⟨0, fun p p' r1 r2 s1 s2 _ _ _ _ _ _ _ _ _ _ => small_of_bound _ 0 0 (Eventually.of_forall fun N => ?_)⟩
    simp [mixD, rowSum, evalL]
  | cons t L ih =>
    obtain ⟨BL, hBL⟩ := ih (fun t' ht' => hL t' (List.mem_cons_of_mem _ ht'))
    have ht := hL t List.mem_cons_self
    obtain ⟨Lt, hLt1, hLe, A, hA⟩ := term_period t ht
    refine ⟨BL + Lt, fun p p' r1 r2 s1 s2 hp hp' hpp hBp hBp' hr1 hr2 hs1 hs2 hav => ?_⟩
    have hsplit : mixD (fun n => (evalL (t :: L) n : ℝ)) p p' r1 r2 s1 s2 =
        fun N => mixD (fun n => (t.eval n : ℝ)) p p' r1 r2 s1 s2 N +
          mixD (fun n => (evalL L n : ℝ)) p p' r1 r2 s1 s2 N := by
      funext N
      rw [← mixD_add]
      congr 1
      funext n
      simp only [evalL, List.map_cons, List.sum_cons]; push_cast; ring
    rw [hsplit]
    refine Small.add ?_ (hBL p p' r1 r2 s1 s2 hp hp' hpp (by omega) (by omega) hr1 hr2 hs1 hs2
      (fun t' ht' => hav t' (List.mem_cons_of_mem _ ht')))
    refine term_mixD_p t ht hp hp' hpp Lt hLt1 hLe A hA (by omega) (by omega) r1 r2 s1 s2 hr1 hr2 hs1 hs2 ?_
    rintro n m (hn | hn) hm
    · exact (hav t List.mem_cons_self).1 n m hn hm
    · exact (hav t List.mem_cons_self).2 n m hn hm

lemma Lq_small (p p' r1 r2 s1 s2 : ℕ) (hp : p.Prime) (hp' : p'.Prime) (hpp : p ≠ p') (h4 : 4 < p)
    (hr1 : r1 < p) (hr2 : r2 < p) :
    Small (mixD (fun n => eL n * n + eL' n) p p' r1 r2 s1 s2) :=
  mixD_of_rows _ _ _ _ _ _ _
    (row_periodic_linear eL eL' 4 (by norm_num) eL_per eL'_per hp hp' hpp (ndvd_of_lt (by norm_num) h4) r1 r2 s1 hr1 hr2)
    (row_periodic_linear eL eL' 4 (by norm_num) eL_per eL'_per hp hp' hpp (ndvd_of_lt (by norm_num) h4) r1 r2 s2 hr1 hr2)

lemma L_split (p p' r1 r2 s1 s2 : ℕ) (hq : Small (mixD (fun n => eL n * n + eL' n) p p' r1 r2 s1 s2))
    (ht : Small (mixD (fun n => (evalL TL n : ℝ)) p p' r1 r2 s1 s2)) :
    Small (mixD (fun n => 12 * Lf n) p p' r1 r2 s1 s2) := by
  refine mixD_congr _ (fun n => (eL n * n + eL' n) + (evalL TL n : ℝ)) 6 (fun n hn => L_rep n hn) _ _ _ _ _ _ ?_
  have : mixD (fun n => (eL n * n + eL' n) + (evalL TL n : ℝ)) p p' r1 r2 s1 s2 =
      fun N => mixD (fun n => eL n * n + eL' n) p p' r1 r2 s1 s2 N +
        mixD (fun n => (evalL TL n : ℝ)) p p' r1 r2 s1 s2 N := funext fun N => mixD_add _ _ _ _ _ _ _ _ N
  rw [this]; exact hq.add ht

/-- **`L` on `𝒬₀`.** -/
theorem L_small_base : ∃ B : ℕ, ∀ p p' c c' : ℕ, p.Prime → p'.Prime → p ≠ p' → B < p → B < p' → c < p → c' < p' →
    FormsAvoid p c → FormsAvoid p' c' → Small (mixD (fun n => 12 * Lf n) p p' 0 c (p' - 1) c') := by
  obtain ⟨B, hB⟩ := terms_mixD TL TL_ok
  refine ⟨B + 4, fun p p' c c' hp hp' hpp hBp hBp' hc hc' hF hF' => ?_⟩
  refine L_split _ _ _ _ _ _ (Lq_small _ _ _ _ _ _ hp hp' hpp (by omega) hp.pos hc) ?_
  refine hB p p' c c' hp hp' hpp (by omega) (by omega) hc hc' (fun t ht => ⟨?_, ?_⟩)
  · have := avoid_TL p c hp hF.1 hF.2.1 hF.2.2.1 t ht; rwa [Nat.mod_eq_of_lt hc] at this
  · have := avoid_TL p' c' hp' hF'.1 hF'.2.1 hF'.2.2.1 t ht; rwa [Nat.mod_eq_of_lt hc'] at this

/-- **`L` on `𝒬₁ = 𝒬₀ + P`.** -/
theorem L_small_shift (P : ℕ) (hP1 : 1 ≤ P) : ∃ B : ℕ, ∀ p p' c c' : ℕ, p.Prime → p'.Prime → p ≠ p' → B < p → B < p' →
    2 * P + 5 < p → c < p → c' < p' → FormsAvoid p (c + P) →
    Small (mixD (fun n => 12 * Lf n) p p' (P % p) ((c + P) % p) ((p' - 1 + P) % p') ((c' + P) % p')) := by
  obtain ⟨B, hB⟩ := terms_mixD_pside TL TL_ok
  refine ⟨B + 4, fun p p' c c' hp hp' hpp hBp hBp' hP hc hc' hF => ?_⟩
  have hp'0 := hp'.pos
  refine L_split _ _ _ _ _ _ (Lq_small _ _ _ _ _ _ hp hp' hpp (by omega) (Nat.mod_lt _ hp.pos)
    (Nat.mod_lt _ hp.pos)) ?_
  refine hB p p' _ _ _ _ hp hp' hpp (by omega) (by omega) (Nat.mod_lt _ hp.pos) (Nat.mod_lt _ hp.pos)
    (Nat.mod_lt _ hp'0) (Nat.mod_lt _ hp'0) (fun t ht => ⟨?_, avoid_TL p (c + P) hp hF.1 hF.2.1 hF.2.2.1 t ht⟩)
  have hPd : ∀ i < 3, ¬ p ∣ P + i := fun i hi hd => by
    have := Nat.le_of_dvd (by omega) hd; omega
  exact avoid_TL p P hp (by simpa using hPd 0 (by norm_num)) (hPd 1 (by norm_num)) (hPd 2 (by norm_num)) t ht

end DodAngles.GoldenL
