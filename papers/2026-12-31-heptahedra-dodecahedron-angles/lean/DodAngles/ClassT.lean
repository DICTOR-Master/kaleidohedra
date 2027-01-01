import Mathlib
import DodAngles.PartialTotient
import DodAngles.Real

/-!
# The class 𝒯 of Theorem 1 and `F ∈ 𝒯`

A sequence `f` lies in `𝒯` if for some step `P ≥ 1` and all large `n`
`f (n + P) − f n = q n + Σ_k e_k(n) · φ_{ρ_k}(a_k n + b_k)`,
with `q` a quasi-polynomial, `e_k` periodic, `a_k > 0` and `b_k` rational, `ρ_k` rational in `(0, 1]`; a term
counts only where `a_k n + b_k` is a positive integer (paper, Section 3).

Here: the definitions; a representation with step `P` gives one with step `m P`; differences of members with a
common step; equality for large `n` carries membership; and the bound `F` of Theorem 2 has step 2, with the
explicit formula
`F(n+2) − F(n) = 12[2∣n] φ(n+2) + 12[2∤n] φ(n+3) + 12 φ(2n+5) + 12 φ(2n+7) + 864 n + 1380 − 120([3∣n+2] − [3∣n])`.
Consequently the count `a` and the coincidences `X = F − a` of Theorem 2 are in `𝒯` together.

With Claude (Anthropic).
-/

open Finset Filter Polynomial HeptaShells

namespace DodAngles.ClassT

/-! ### Definitions -/

/-- A quasi-polynomial: a polynomial for each residue class modulo a period `P ≥ 1`. -/
def QuasiPoly (q : ℕ → ℚ) : Prop :=
  ∃ P : ℕ, 0 < P ∧ ∃ p : ℕ → ℚ[X], ∀ n, q n = (p (n % P)).eval (n : ℚ)

/-- A periodic coefficient. -/
def IsPeriodic (e : ℕ → ℚ) : Prop := ∃ P : ℕ, 0 < P ∧ ∀ n, e (n + P) = e n

/-- `φ_ρ(a n + b)` where `a n + b` is a positive integer, and `0` elsewhere. -/
noncomputable def totTerm (ρ a b : ℚ) (n : ℕ) : ℚ :=
  if (a * n + b).den = 1 ∧ 0 < a * n + b then (phiRho (ρ : ℝ) (a * n + b).num.toNat : ℚ) else 0

/-- One term `e(n) φ_ρ(a n + b)` of a formula in `𝒯`. -/
structure Term where
  e : ℕ → ℚ
  ρ : ℚ
  a : ℚ
  b : ℚ

/-- The conditions of the paper on a term. -/
def Term.ok (t : Term) : Prop := IsPeriodic t.e ∧ 0 < t.a ∧ 0 < t.ρ ∧ t.ρ ≤ 1

/-- The value of a term at `n`. -/
noncomputable def Term.eval (t : Term) (n : ℕ) : ℚ := t.e n * totTerm t.ρ t.a t.b n

/-- The value of a list of terms at `n`. -/
noncomputable def evalL (L : List Term) (n : ℕ) : ℚ := (L.map (fun t => t.eval n)).sum

/-- `f` has a representation of the kind of `𝒯` with step `P`. -/
def HasStep (f : ℕ → ℚ) (P : ℕ) : Prop :=
  ∃ q : ℕ → ℚ, QuasiPoly q ∧ ∃ L : List Term, (∀ t ∈ L, t.ok) ∧
    ∀ᶠ n in atTop, f (n + P) - f n = q n + evalL L n

/-- **The class `𝒯`.** -/
def InT (f : ℕ → ℚ) : Prop := ∃ P : ℕ, 0 < P ∧ HasStep f P

/-! ### Quasi-polynomials -/

lemma quasiPoly_add {q r : ℕ → ℚ} (hq : QuasiPoly q) (hr : QuasiPoly r) : QuasiPoly (fun n => q n + r n) := by
  obtain ⟨P, hP, p, hp⟩ := hq
  obtain ⟨R, hR, s, hs⟩ := hr
  refine ⟨P * R, Nat.mul_pos hP hR, fun k => p (k % P) + s (k % R), fun n => ?_⟩
  dsimp only
  rw [eval_add, Nat.mod_mul_right_mod, Nat.mod_mul_left_mod, hp n, hs n]

lemma quasiPoly_smul (c : ℚ) {q : ℕ → ℚ} (hq : QuasiPoly q) : QuasiPoly (fun n => c * q n) := by
  obtain ⟨P, hP, p, hp⟩ := hq
  exact ⟨P, hP, fun k => C c * p k, fun n => by dsimp only; rw [eval_mul, eval_C, hp n]⟩

lemma quasiPoly_sub {q r : ℕ → ℚ} (hq : QuasiPoly q) (hr : QuasiPoly r) : QuasiPoly (fun n => q n - r n) := by
  have := quasiPoly_add hq (quasiPoly_smul (-1) hr)
  simpa [sub_eq_add_neg] using this

lemma quasiPoly_zero : QuasiPoly (fun _ => 0) := ⟨1, one_pos, fun _ => 0, fun n => by simp⟩

lemma quasiPoly_shift {q : ℕ → ℚ} (hq : QuasiPoly q) (s : ℕ) : QuasiPoly (fun n => q (n + s)) := by
  obtain ⟨P, hP, p, hp⟩ := hq
  refine ⟨P, hP, fun k => (p ((k + s) % P)).comp (Polynomial.X + C (s : ℚ)), fun n => ?_⟩
  dsimp only
  rw [hp (n + s), eval_comp, eval_add, eval_X, eval_C, Nat.mod_add_mod]
  push_cast; rfl

lemma quasiPoly_sum {ι : Type*} (S : Finset ι) (q : ι → ℕ → ℚ) (hq : ∀ i ∈ S, QuasiPoly (q i)) :
    QuasiPoly (fun n => ∑ i ∈ S, q i n) := by
  classical
  induction S using Finset.induction_on with
  | empty => simpa using quasiPoly_zero
  | insert a S ha ih =>
    have h1 := hq a (mem_insert_self a S)
    have h2 := ih (fun i hi => hq i (mem_insert_of_mem hi))
    simpa [sum_insert ha] using quasiPoly_add h1 h2

/-! ### Terms -/

lemma isPeriodic_shift {e : ℕ → ℚ} (he : IsPeriodic e) (s : ℕ) : IsPeriodic (fun n => e (n + s)) := by
  obtain ⟨P, hP, h⟩ := he
  exact ⟨P, hP, fun n => by dsimp only; rw [show n + P + s = n + s + P by ring, h]⟩

lemma isPeriodic_smul (c : ℚ) {e : ℕ → ℚ} (he : IsPeriodic e) : IsPeriodic (fun n => c * e n) := by
  obtain ⟨P, hP, h⟩ := he
  exact ⟨P, hP, fun n => by dsimp only; rw [h]⟩

lemma totTerm_shift (ρ a b : ℚ) (n s : ℕ) : totTerm ρ a b (n + s) = totTerm ρ a (b + a * s) n := by
  unfold totTerm
  have : a * ((n + s : ℕ) : ℚ) + b = a * n + (b + a * s) := by push_cast; ring
  rw [this]

/-- The term shifted by `s`. -/
def Term.shift (t : Term) (s : ℕ) : Term := ⟨fun n => t.e (n + s), t.ρ, t.a, t.b + t.a * s⟩

lemma Term.eval_shift (t : Term) (s n : ℕ) : (t.shift s).eval n = t.eval (n + s) := by
  unfold Term.eval Term.shift; rw [totTerm_shift]

lemma Term.ok_shift {t : Term} (ht : t.ok) (s : ℕ) : (t.shift s).ok :=
  ⟨isPeriodic_shift ht.1 s, ht.2.1, ht.2.2.1, ht.2.2.2⟩

/-- The term multiplied by `c`. -/
def Term.smul (c : ℚ) (t : Term) : Term := ⟨fun n => c * t.e n, t.ρ, t.a, t.b⟩

lemma Term.eval_smul (c : ℚ) (t : Term) (n : ℕ) : (t.smul c).eval n = c * t.eval n := by
  unfold Term.eval Term.smul; ring

lemma Term.ok_smul {t : Term} (ht : t.ok) (c : ℚ) : (t.smul c).ok :=
  ⟨isPeriodic_smul c ht.1, ht.2.1, ht.2.2.1, ht.2.2.2⟩

lemma evalL_append (L M : List Term) (n : ℕ) : evalL (L ++ M) n = evalL L n + evalL M n := by
  simp [evalL]

lemma evalL_smul (c : ℚ) (L : List Term) (n : ℕ) : evalL (L.map (Term.smul c)) n = c * evalL L n := by
  induction L with
  | nil => simp [evalL]
  | cons t L ih =>
    simp only [evalL, List.map_cons, List.sum_cons] at ih ⊢
    rw [ih, Term.eval_smul]; ring

lemma evalL_shift (L : List Term) (s n : ℕ) : evalL (L.map (fun t => t.shift s)) n = evalL L (n + s) := by
  induction L with
  | nil => simp [evalL]
  | cons t L ih =>
    simp only [evalL, List.map_cons, List.sum_cons] at ih ⊢
    rw [ih, Term.eval_shift]

/-! ### Closure -/

/-- Equality for large `n` carries a representation. -/
theorem HasStep.congr {f g : ℕ → ℚ} {P : ℕ} (h : HasStep f P) (hfg : ∀ᶠ n in atTop, f n = g n) :
    HasStep g P := by
  obtain ⟨q, hq, L, hL, hev⟩ := h
  refine ⟨q, hq, L, hL, ?_⟩
  have h2 : ∀ᶠ n in atTop, f (n + P) = g (n + P) :=
    (tendsto_add_atTop_nat P).eventually hfg
  filter_upwards [hev, hfg, h2] with n h1 h3 h4
  rw [← h3, ← h4, h1]

/-- A difference of two members with a common step. -/
theorem HasStep.sub {f g : ℕ → ℚ} {P : ℕ} (hf : HasStep f P) (hg : HasStep g P) :
    HasStep (fun n => f n - g n) P := by
  obtain ⟨q, hq, L, hL, hev⟩ := hf
  obtain ⟨r, hr, M, hM, hev'⟩ := hg
  refine ⟨fun n => q n - r n, quasiPoly_sub hq hr, L ++ M.map (Term.smul (-1)), ?_, ?_⟩
  · intro t ht
    rcases List.mem_append.1 ht with h | h
    · exact hL t h
    · obtain ⟨u, hu, rfl⟩ := List.mem_map.1 h
      exact Term.ok_smul (hM u hu) _
  · filter_upwards [hev, hev'] with n h1 h2
    rw [evalL_append, evalL_smul]
    linear_combination h1 - h2

/-- A representation with step `P` gives one with step `m P`. -/
theorem HasStep.mul {f : ℕ → ℚ} {P : ℕ} (hf : HasStep f P) (m : ℕ) : HasStep f (m * P) := by
  obtain ⟨q, hq, L, hL, hev⟩ := hf
  obtain ⟨N, hN⟩ := eventually_atTop.1 hev
  refine ⟨fun n => ∑ j ∈ range m, q (n + j * P),
    quasiPoly_sum _ _ (fun j _ => quasiPoly_shift hq (j * P)),
    (List.range m).flatMap (fun j => L.map (fun t => t.shift (j * P))), ?_, ?_⟩
  · intro t ht
    obtain ⟨j, -, hj⟩ := List.mem_flatMap.1 ht
    obtain ⟨u, hu, rfl⟩ := List.mem_map.1 hj
    exact Term.ok_shift (hL u hu) _
  · refine eventually_atTop.2 ⟨N, fun n hn => ?_⟩
    have key : ∀ k, evalL ((List.range k).flatMap (fun j => L.map (fun t => t.shift (j * P)))) n =
        ∑ j ∈ range k, evalL L (n + j * P) := by
      intro k
      induction k with
      | zero => simp [evalL]
      | succ k ih =>
        rw [List.range_succ, List.flatMap_append, evalL_append, ih, sum_range_succ]
        simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil]
        rw [evalL_shift]
    rw [key, ← sum_add_distrib]
    induction m with
    | zero => simp
    | succ k ih =>
      rw [sum_range_succ, ← ih, show n + (k + 1) * P = n + k * P + P by ring]
      have := hN (n + k * P) (by omega)
      linarith

/-- Two members of `𝒯` have representations with one common step. -/
theorem InT.common {f g : ℕ → ℚ} (hf : InT f) (hg : InT g) :
    ∃ P, 0 < P ∧ HasStep f P ∧ HasStep g P := by
  obtain ⟨P, hP, h1⟩ := hf
  obtain ⟨R, hR, h2⟩ := hg
  refine ⟨R * P, Nat.mul_pos hR hP, h1.mul R, ?_⟩
  rw [mul_comm]; exact h2.mul P

/-! ### The bound `F` of Theorem 2 has step 2 -/

/-- `F(n)` as a rational sequence. -/
noncomputable def Fq (n : ℕ) : ℚ := (dodecahedronBound n : ℚ)

lemma totTerm_nat (a b : ℕ) (n : ℕ) (hb : 0 < a * n + b) :
    totTerm 1 a b n = (Nat.totient (a * n + b) : ℚ) := by
  unfold totTerm
  have h : ((a : ℚ) * (n : ℚ) + (b : ℚ)) = ((a * n + b : ℕ) : ℚ) := by push_cast; ring
  rw [h, Rat.den_natCast, Rat.num_natCast, Int.toNat_natCast]
  rw [if_pos ⟨rfl, by exact_mod_cast hb⟩]
  push_cast
  rw [phiRho_one]

/-- The odd part of the totient, as a function on `ℕ`. -/
def oddTot (m : ℕ) : ℕ := if Odd m then m.totient else 0

lemma sum_filter_odd (a b : ℕ) :
    ∑ m ∈ (Icc a b).filter Odd, m.totient = ∑ m ∈ Icc a b, oddTot m := by
  rw [sum_filter]; rfl

/-- Sums over `Icc a b` as differences of sums over `range`. -/
lemma sum_Icc_eq (g : ℕ → ℚ) {a b : ℕ} (h : a ≤ b + 1) :
    ∑ m ∈ Icc a b, g m = ∑ m ∈ range (b + 1), g m - ∑ m ∈ range a, g m := by
  rw [show Icc a b = Ico a (b + 1) by ext; simp only [mem_Icc, mem_Ico]; omega, sum_Ico_eq_sub _ h]

lemma gA (g : ℕ → ℚ) (n : ℕ) :
    ∑ m ∈ Icc 2 (n + 2 + 1), g m = ∑ m ∈ Icc 2 (n + 1), g m + g (n + 2) + g (n + 3) := by
  rw [sum_Icc_eq g (by omega), sum_Icc_eq g (by omega)]
  simp only [sum_range_succ]
  ring_nf

lemma gB (g : ℕ → ℚ) (n : ℕ) :
    ∑ m ∈ Icc (n + 2 + 2) (2 * (n + 2) + 3), g m = ∑ m ∈ Icc (n + 2) (2 * n + 3), g m - g (n + 2) - g (n + 3) +
      g (2 * n + 4) + g (2 * n + 5) + g (2 * n + 6) + g (2 * n + 7) := by
  rw [sum_Icc_eq g (by omega), sum_Icc_eq g (by omega), show 2 * (n + 2) + 3 + 1 = 2 * n + 3 + 1 + 4 by ring]
  simp only [sum_range_succ]
  ring_nf

theorem F_step_formula {n : ℕ} (hn : 1 ≤ n) :
    Fq (n + 2) - Fq n =
      (if n % 2 = 0 then 12 else 0) * (Nat.totient (n + 2) : ℚ) +
      (if n % 2 = 1 then 12 else 0) * (Nat.totient (n + 3) : ℚ) +
      12 * (Nat.totient (2 * n + 5) : ℚ) + 12 * (Nat.totient (2 * n + 7) : ℚ) +
      (864 * n + 1380 - 120 * ((if 3 ∣ n + 2 then 1 else 0) - (if 3 ∣ n then 1 else 0))) := by
  unfold Fq dodecahedronBound
  rw [if_neg (show n + 2 ≠ 0 by omega), if_neg (show n ≠ 0 by omega), sum_filter_odd, sum_filter_odd]
  push_cast
  rw [gA (fun m => (m.totient : ℚ)) n, gB (fun m => ((oddTot m : ℕ) : ℚ)) n]
  have o4 : oddTot (2 * n + 4) = 0 := by
    unfold oddTot; rw [if_neg]; rw [Nat.not_odd_iff_even]; exact ⟨n + 2, by ring⟩
  have o5 : oddTot (2 * n + 5) = Nat.totient (2 * n + 5) := by
    unfold oddTot; rw [if_pos ⟨n + 2, by ring⟩]
  have o6 : oddTot (2 * n + 6) = 0 := by
    unfold oddTot; rw [if_neg]; rw [Nat.not_odd_iff_even]; exact ⟨n + 3, by ring⟩
  have o7 : oddTot (2 * n + 7) = Nat.totient (2 * n + 7) := by
    unfold oddTot; rw [if_pos ⟨n + 3, by ring⟩]
  have s1 : ((-1 : ℚ)) ^ (n + 2) = (-1) ^ n := by rw [pow_add]; norm_num
  rw [o4, o5, o6, o7, s1]
  rcases Nat.mod_two_eq_zero_or_one n with h | h
  · have hn2 : ¬ Odd (n + 2) := by rw [Nat.not_odd_iff_even]; exact Nat.even_iff.2 (by omega)
    have hn3 : Odd (n + 3) := Nat.odd_iff.2 (by omega)
    simp only [oddTot, if_neg hn2, if_pos hn3, h, if_true, show ¬ ((0 : ℕ) = 1) by decide, if_false]
    push_cast; ring
  · have hn2 : Odd (n + 2) := Nat.odd_iff.2 (by omega)
    have hn3 : ¬ Odd (n + 3) := by rw [Nat.not_odd_iff_even]; exact Nat.even_iff.2 (by omega)
    simp only [oddTot, if_pos hn2, if_neg hn3, h, if_true, show ¬ ((1 : ℕ) = 0) by decide, if_false]
    push_cast; ring

/-- The list of four terms of `F(n+2) − F(n)`. -/
def fTerms : List Term :=
  [⟨fun n => if n % 2 = 0 then 12 else 0, 1, 1, 2⟩, ⟨fun n => if n % 2 = 1 then 12 else 0, 1, 1, 3⟩,
   ⟨fun _ => 12, 1, 2, 5⟩, ⟨fun _ => 12, 1, 2, 7⟩]

/-- The quasi-polynomial part of `F(n+2) − F(n)`. -/
def fPoly (n : ℕ) : ℚ := 864 * n + 1380 - 120 * ((if 3 ∣ n + 2 then 1 else 0) - (if 3 ∣ n then 1 else 0))

lemma fPoly_quasi : QuasiPoly fPoly := by
  refine ⟨3, by norm_num, fun k => C 864 * Polynomial.X + C (1380 - 120 * ((if 3 ∣ k + 2 then 1 else 0) -
    (if 3 ∣ k then 1 else 0))), fun n => ?_⟩
  simp only [eval_add, eval_mul, eval_C, eval_X, fPoly]
  have h1 : (3 ∣ n % 3 + 2) ↔ (3 ∣ n + 2) := by omega
  have h2 : (3 ∣ n % 3) ↔ (3 ∣ n) := by omega
  simp only [h1, h2]; ring

lemma fTerms_ok : ∀ t ∈ fTerms, t.ok := by
  have p2 : ∀ c : ℕ, IsPeriodic (fun n => if n % 2 = c then (12 : ℚ) else 0) := fun c =>
    ⟨2, by norm_num, fun n => by dsimp only; rw [Nat.add_mod_right]⟩
  have pc : IsPeriodic (fun _ => (12 : ℚ)) := ⟨1, one_pos, fun _ => rfl⟩
  intro t ht
  simp only [fTerms, List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl | rfl | rfl <;> exact ⟨by first | exact p2 _ | exact pc, by norm_num, by norm_num, le_refl _⟩

/-- **`F ∈ 𝒯` with step 2.** -/
theorem F_hasStep : HasStep Fq 2 := by
  refine ⟨fPoly, fPoly_quasi, fTerms, fTerms_ok, eventually_atTop.2 ⟨1, fun n hn => ?_⟩⟩
  rw [F_step_formula hn]
  simp only [evalL, fTerms, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, Term.eval]
  have t1 := totTerm_nat 1 2 n (by omega)
  have t2 := totTerm_nat 1 3 n (by omega)
  have t3 := totTerm_nat 2 5 n (by omega)
  have t4 := totTerm_nat 2 7 n (by omega)
  push_cast at t1 t2 t3 t4
  rw [t1, t2, t3, t4]
  simp only [one_mul, fPoly]
  ring

theorem F_inT : InT Fq := ⟨2, by norm_num, F_hasStep⟩

/-! ### The count and the coincidences together -/

/-- The count `a(n)` of the dodecahedron build, as a rational sequence. -/
noncomputable def aq (n : ℕ) : ℚ := (angleCount dodecahedron n : ℚ)

/-- The coincidences `X(n)` of Theorem 2, as a rational sequence. -/
noncomputable def Xq (n : ℕ) : ℚ := (X n : ℚ)

lemma X_eq_F_sub_a : ∀ᶠ n in atTop, Fq n - aq n = Xq n := by
  refine eventually_atTop.2 ⟨1, fun n hn => ?_⟩
  have h := dodecahedron_identity hn
  unfold Fq aq Xq
  have : ((angleCount dodecahedron n : ℤ) : ℚ) = ((dodecahedronBound n - (X n : ℤ) : ℤ) : ℚ) := by rw [h]
  push_cast at this
  linarith

/-- **If `a ∈ 𝒯` then `X` has a representation of the kind of `𝒯` with a step `P ≥ 1`.** -/
theorem X_hasStep_of_a {P : ℕ} (ha : HasStep aq P) : HasStep Xq (2 * P) := by
  have h1 : HasStep Fq (2 * P) := by have := F_hasStep.mul P; rwa [mul_comm] at this
  exact (h1.sub (ha.mul 2)).congr X_eq_F_sub_a

end DodAngles.ClassT
