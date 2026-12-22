module

public import Mathlib
public import HaggSum
public import CellContact
public import CellContactLaw

@[expose] public section

/-!
# Cell-contact sequences in closed form: general lemmas, cubic diamond (3C) and lonsdaleite (2H)

`CellContactLaw` gives, for every c/h stacking, the number of atoms at each cell-contact distance as an expression in the
sums of the arrival steps (`four_count_succ`). For a periodic word the table of arrival steps and costs (`run`) is periodic
up to added constants (`run_periodic`, from `next_shift`: the step of the table commutes with adding constants), so the
layers first reached at step `m`, their costs and Hägg sums are known for every `m`, and the count is a polynomial in the
distance on each residue class.

* General: `hagg_unique`, `run_eq`, `shift`, `next_shift`, `run_periodic`, `New_zero`, `sums_of_four`, `sums_of_list`.
* `count_3C` (cubic diamond, every atom): `20 n² − 10 n + 6` atoms at cell-contact distance `n ≥ 1`.
* `count_2H` (lonsdaleite, every atom): `12 n² − 6 n + 5`.

The statements for the atoms as points of space are in `CellContactClosed`.

With Claude (Anthropic).
-/

open Finset

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false

namespace CellContact

open HaggSum

/-! ## General lemmas -/

theorem hagg_zero (e : ℤ → Bool) : hagg e 0 = 0 := by simp [hagg]

/-- The running Hägg sum is fixed by its value `0` at `0` and its steps. -/
theorem hagg_unique (e : ℤ → Bool) (f : ℤ → ℤ) (h0 : f 0 = 0) (hs : ∀ k, f (k + 1) = f k + sgn (e k)) (k : ℤ) :
    hagg e k = f k := by
  induction k using Int.induction_on with
  | zero => rw [hagg_zero, h0]
  | succ i ih => rw [hagg_succ, hs, ih]
  | pred i ih =>
    have h1 := hagg_succ e (-(i : ℤ) - 1)
    have h2 := hs (-(i : ℤ) - 1)
    rw [sub_add_cancel] at h1 h2
    linarith

/-- A table `F` that starts at `s0` and is closed under `next` along the word is the table of the word. -/
theorem run_eq (u : ℕ → Bool) (s0 : St) (F : ℕ → St) (h0 : F 0 = s0)
    (hs : ∀ n, next (F n) (u n) (u (n + 1)) = F (n + 1)) (n : ℕ) : run u s0 n = F n := by
  induction n with
  | zero => exact h0.symm
  | succ n ih =>
    rw [← hs n, ← ih]
    rfl

theorem run_succ (u : ℕ → Bool) (s0 : St) (n : ℕ) : run u s0 (n + 1) = next (run u s0 n) (u n) (u (n + 1)) := rfl

/-- A row of the table with the constants `a`, `b` added to its arrival steps and its costs. -/
def shift (a b : ℕ) (s : St) : St := ⟨s.x1 + a, s.x2 + b, s.y1 + a, s.y2 + b, s.z1 + a, s.z2 + b⟩

/-- The step of the table commutes with adding constants. -/
theorem next_shift (a b : ℕ) (s : St) (l l2 : Bool) : next (shift a b s) l l2 = shift a b (next s l l2) := by
  obtain ⟨x1, x2, y1, y2, z1, z2⟩ := s
  cases l <;> cases l2 <;> simp [next, nL1, nL2, nU1, nU2, shift] <;> omega

theorem run_add_period (u : ℕ → Bool) (s0 : St) (N0 P a b : ℕ) (hu : ∀ n, N0 ≤ n → u (n + P) = u n)
    (h : run u s0 (N0 + P) = shift a b (run u s0 N0)) (k : ℕ) :
    run u s0 (N0 + k + P) = shift a b (run u s0 (N0 + k)) := by
  induction k with
  | zero => exact h
  | succ k ih =>
    rw [show N0 + (k + 1) + P = (N0 + k + P) + 1 from by omega, show N0 + (k + 1) = (N0 + k) + 1 from by omega]
    rw [run_succ, run_succ, ih, next_shift, hu (N0 + k) (by omega)]
    rw [show N0 + k + P + 1 = N0 + k + 1 + P from by omega, hu (N0 + k + 1) (by omega)]

theorem run_mul_period (u : ℕ → Bool) (s0 : St) (N0 P a b : ℕ) (hu : ∀ n, N0 ≤ n → u (n + P) = u n)
    (h : run u s0 (N0 + P) = shift a b (run u s0 N0)) (q r : ℕ) :
    run u s0 (N0 + r + q * P) = shift (a * q) (b * q) (run u s0 (N0 + r)) := by
  induction q with
  | zero =>
    rw [Nat.zero_mul, Nat.add_zero]
    rfl
  | succ q ih =>
    rw [show N0 + r + (q + 1) * P = N0 + (r + q * P) + P from by ring, run_add_period u s0 N0 P a b hu h (r + q * P),
      show N0 + (r + q * P) = N0 + r + q * P from by ring, ih]
    simp only [shift, St.mk.injEq]
    refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> ring

/-- **A periodic word has a table that is periodic up to added constants.** If the word has period `P` from row `N0` on and
row `N0 + P` is row `N0` with `a` added to the arrival steps and `b` to the costs, then every later row is a row of the
first period with multiples of `a` and `b` added. -/
theorem run_periodic (u : ℕ → Bool) (s0 : St) (N0 P a b : ℕ) (hu : ∀ n, N0 ≤ n → u (n + P) = u n)
    (h : run u s0 (N0 + P) = shift a b (run u s0 N0)) (n : ℕ) (hn : N0 ≤ n) :
    run u s0 n = shift (a * ((n - N0) / P)) (b * ((n - N0) / P)) (run u s0 (N0 + (n - N0) % P)) := by
  have h1 := run_mul_period u s0 N0 P a b hu h ((n - N0) / P) ((n - N0) % P)
  have h2 : N0 + (n - N0) % P + (n - N0) / P * P = n := by
    have h3 := Nat.mod_add_div (n - N0) P
    rw [Nat.mul_comm ((n - N0) / P) P]
    omega
  rw [h2] at h1
  exact h1

/-- For a word with every letter alike, the arrival step from layer `t0` depends on the signed layer difference. -/
theorem arriveC_const (b : Bool) (t0 t : ℤ) :
    arriveC (fun _ => b) t0 t = d0 (fun _ => b) (if t0 % 2 = 0 then t - t0 else t0 - t) := by
  unfold arriveC
  split_ifs <;> rfl

theorem costC_const (b : Bool) (t0 t : ℤ) :
    costC (fun _ => b) t0 t = k0 (fun _ => b) (if t0 % 2 = 0 then t - t0 else t0 - t) := by
  unfold costC
  split_ifs <;> rfl

/-- Only the start is reached in `0` steps. -/
theorem New_zero (e : ℤ → Bool) (t0 : ℤ) : New e t0 0 = {t0} := by
  ext t
  rw [mem_New, mem_singleton]
  obtain ⟨h1, -, -, -, h5⟩ := certificate e t0
  constructor
  · intro h
    by_contra hne
    obtain ⟨t', a, b, -, h6, -⟩ := h5 t hne
    omega
  · rintro rfl
    exact h1

theorem Nm_zero (e : ℤ → Bool) (t0 : ℤ) : Nm e t0 0 = 1 := by simp [Nm, New_zero]

theorem Km_zero (e : ℤ → Bool) (t0 : ℤ) : Km e t0 0 = 0 := by simp [Km, New_zero, (certificate e t0).2.1]

theorem Qm_zero (e : ℤ → Bool) (t0 : ℤ) : Qm e t0 0 = 0 := by simp [Qm, New_zero, (certificate e t0).2.1]

theorem sq_of {x v : ℤ} (h : x = v ∨ x = -v) : x ^ 2 = v ^ 2 := by
  rcases h with rfl | rfl <;> ring

/-- The three sums of an arrival step with four layers. -/
theorem sums_of_four (e : ℤ → Bool) (t0 : ℤ) (m : ℕ) {a b c d : ℤ} (hab : a ≠ b) (hac : a ≠ c) (had : a ≠ d)
    (hbc : b ≠ c) (hbd : b ≠ d) (hcd : c ≠ d) (hN : New e t0 m = {a, b, c, d}) :
    Nm e t0 m = 4 ∧
    Km e t0 m = (cost e t0 a : ℤ) + cost e t0 b + cost e t0 c + cost e t0 d ∧
    Qm e t0 m = (3 * (cost e t0 a : ℤ) * ((cost e t0 a : ℤ) - 2) - (w e a - w e t0) ^ 2) +
      (3 * (cost e t0 b : ℤ) * ((cost e t0 b : ℤ) - 2) - (w e b - w e t0) ^ 2) +
      (3 * (cost e t0 c : ℤ) * ((cost e t0 c : ℤ) - 2) - (w e c - w e t0) ^ 2) +
      (3 * (cost e t0 d : ℤ) * ((cost e t0 d : ℤ) - 2) - (w e d - w e t0) ^ 2) := by
  have h1 : a ∉ ({b, c, d} : Finset ℤ) := by simp [hab, hac, had]
  have h2 : b ∉ ({c, d} : Finset ℤ) := by simp [hbc, hbd]
  have h3 : c ∉ ({d} : Finset ℤ) := by simp [hcd]
  refine ⟨?_, ?_, ?_⟩
  · unfold Nm
    rw [hN, Finset.card_insert_of_notMem h1, Finset.card_insert_of_notMem h2, Finset.card_insert_of_notMem h3,
      Finset.card_singleton]
    norm_num
  · unfold Km
    rw [hN, Finset.sum_insert h1, Finset.sum_insert h2, Finset.sum_insert h3, Finset.sum_singleton]
    ring
  · unfold Qm
    rw [hN, Finset.sum_insert h1, Finset.sum_insert h2, Finset.sum_insert h3, Finset.sum_singleton]
    ring

/-- The three sums of an arrival step with three layers. -/
theorem sums_of_three (e : ℤ → Bool) (t0 : ℤ) (m : ℕ) {a b c : ℤ} (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c)
    (hN : New e t0 m = {a, b, c}) :
    Nm e t0 m = 3 ∧
    Km e t0 m = (cost e t0 a : ℤ) + cost e t0 b + cost e t0 c ∧
    Qm e t0 m = (3 * (cost e t0 a : ℤ) * ((cost e t0 a : ℤ) - 2) - (w e a - w e t0) ^ 2) +
      (3 * (cost e t0 b : ℤ) * ((cost e t0 b : ℤ) - 2) - (w e b - w e t0) ^ 2) +
      (3 * (cost e t0 c : ℤ) * ((cost e t0 c : ℤ) - 2) - (w e c - w e t0) ^ 2) := by
  have h1 : a ∉ ({b, c} : Finset ℤ) := by simp [hab, hac]
  have h2 : b ∉ ({c} : Finset ℤ) := by simp [hbc]
  refine ⟨?_, ?_, ?_⟩
  · unfold Nm
    rw [hN, Finset.card_insert_of_notMem h1, Finset.card_insert_of_notMem h2, Finset.card_singleton]
    norm_num
  · unfold Km
    rw [hN, Finset.sum_insert h1, Finset.sum_insert h2, Finset.sum_singleton]
    ring
  · unfold Qm
    rw [hN, Finset.sum_insert h1, Finset.sum_insert h2, Finset.sum_singleton]
    ring

/-- The three sums of an arrival step whose layers are listed. -/
theorem sums_of_list (e : ℤ → Bool) (t0 : ℤ) (m : ℕ) (l : List ℤ) (hl : l.Nodup) (hN : New e t0 m = l.toFinset) :
    Nm e t0 m = (l.length : ℤ) ∧
    Km e t0 m = (l.map (fun t => (cost e t0 t : ℤ))).sum ∧
    Qm e t0 m = (l.map (fun t => 3 * (cost e t0 t : ℤ) * ((cost e t0 t : ℤ) - 2) - (w e t - w e t0) ^ 2)).sum := by
  refine ⟨?_, ?_, ?_⟩
  · unfold Nm
    rw [hN, List.toFinset_card_of_nodup hl]
  · unfold Km
    rw [hN, List.sum_toFinset _ hl]
  · unfold Qm
    rw [hN, List.sum_toFinset _ hl]

theorem sum_pre1 (f : ℕ → ℤ) (n : ℕ) : ∑ m ∈ range (n + 1), f m = ∑ m ∈ range n, f m + f n :=
  Finset.sum_range_succ f n

theorem sum_pre2 (f : ℕ → ℤ) (n : ℕ) : ∑ m ∈ range (n + 2), f m = ∑ m ∈ range n, f m + (f n + f (n + 1)) := by
  show ∑ m ∈ range (n + 1 + 1), f m = _
  simp only [Finset.sum_range_succ]
  ring

theorem sum_pre3 (f : ℕ → ℤ) (n : ℕ) :
    ∑ m ∈ range (n + 3), f m = ∑ m ∈ range n, f m + (f n + f (n + 1) + f (n + 2)) := by
  show ∑ m ∈ range (n + 1 + 1 + 1), f m = _
  simp only [Finset.sum_range_succ]
  ring

theorem sum_block4 (f : ℕ → ℤ) (n : ℕ) :
    ∑ m ∈ range (n + 4), f m = ∑ m ∈ range n, f m + (f n + f (n + 1) + f (n + 2) + f (n + 3)) := by
  show ∑ m ∈ range (n + 1 + 1 + 1 + 1), f m = _
  simp only [Finset.sum_range_succ]
  ring

theorem sum_pre4 (f : ℕ → ℤ) (n : ℕ) :
    ∑ m ∈ range (n + 4), f m = ∑ m ∈ range n, f m + (f n + f (n + 1) + f (n + 2) + f (n + 3)) := sum_block4 f n

theorem sum_pre5 (f : ℕ → ℤ) (n : ℕ) :
    ∑ m ∈ range (n + 5), f m = ∑ m ∈ range n, f m + (f n + f (n + 1) + f (n + 2) + f (n + 3) + f (n + 4)) := by
  show ∑ m ∈ range (n + 1 + 1 + 1 + 1 + 1), f m = _
  simp only [Finset.sum_range_succ]
  ring

theorem sum_block6 (f : ℕ → ℤ) (n : ℕ) :
    ∑ m ∈ range (n + 6), f m =
      ∑ m ∈ range n, f m + (f n + f (n + 1) + f (n + 2) + f (n + 3) + f (n + 4) + f (n + 5)) := by
  show ∑ m ∈ range (n + 1 + 1 + 1 + 1 + 1 + 1), f m = _
  simp only [Finset.sum_range_succ]
  ring

/-! ## 3C, cubic diamond: every sign alike -/

/-- The Hägg signs of cubic diamond (3C): every sign `+`. -/
def e3C : ℤ → Bool := fun _ => true

theorem isC_3C : isC e3C = fun _ => true := by
  funext k
  simp [isC, e3C]

/-- The table of 3C going up. -/
def FA3 (n : ℕ) : St := ⟨if n = 0 then 1 else n, n + 1, n, n, n + 1, n + 2⟩

/-- The table of 3C going down. -/
def FB3 (n : ℕ) : St :=
  ⟨if n = 0 then 1 else n - 1, if n = 0 then 1 else n - 1, if n = 0 then 1 else n, if n = 0 then 2 else n, n, n⟩

theorem runA_3C (n : ℕ) : runA (fun _ => true) n = FA3 n := by
  unfold runA
  refine run_eq _ _ FA3 rfl (fun n => ?_) n
  simp only [next, nL1, nL2, nU1, nU2, FA3, St.mk.injEq, eq_self, ite_true, ite_false]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try split_ifs) <;> (first | omega | contradiction | trivial)

theorem runB_3C (n : ℕ) : runB (fun _ => true) n = FB3 n := by
  unfold runB
  refine run_eq _ _ FB3 rfl (fun n => ?_) n
  simp only [next, nL1, nL2, nU1, nU2, FB3, St.mk.injEq, eq_self, ite_true, ite_false]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try split_ifs) <;> (first | omega | contradiction | trivial)

theorem d0_3C (s : ℤ) : d0 (fun _ => true) s = (if 0 ≤ s then (s + 1) / 2 else (1 - s) / 2).toNat := by
  simp only [d0, dL, dU, runA_3C, runB_3C, FA3, FB3]
  split_ifs <;> omega

theorem k0_3C (s : ℤ) :
    k0 (fun _ => true) s = (if 0 ≤ s then (s + 1) / 2 + (if s % 2 = 1 then 1 else 0) else (1 - s) / 2).toNat := by
  simp only [k0, kL, kU, runA_3C, runB_3C, FA3, FB3]
  split_ifs <;> omega

theorem arrive_3C (t0 t : ℤ) : arrive e3C t0 t = d0 (fun _ => true) (if t0 % 2 = 0 then t - t0 else t0 - t) := by
  unfold arrive
  rw [isC_3C, arriveC_const]

theorem cost_3C (t0 t : ℤ) : cost e3C t0 t = k0 (fun _ => true) (if t0 % 2 = 0 then t - t0 else t0 - t) := by
  unfold cost
  rw [isC_3C, costC_const]

theorem w_3C (t : ℤ) : w e3C t = t / 2 := by
  unfold w
  exact hagg_unique e3C (fun k => k) rfl (fun k => by simp [sgn, e3C]) _

/-- The four layers first reached at step `j + 1` in 3C, their costs and Hägg sums. -/
theorem data_3C (t0 : ℤ) (j : ℕ) : ∃ a b c d : ℤ,
    a ≠ b ∧ a ≠ c ∧ a ≠ d ∧ b ≠ c ∧ b ≠ d ∧ c ≠ d ∧ New e3C t0 (j + 1) = {a, b, c, d} ∧
    cost e3C t0 a = j + 1 ∧ cost e3C t0 b = j + 1 ∧ cost e3C t0 c = j + 1 ∧ cost e3C t0 d = j + 2 ∧
    (w e3C a - w e3C t0 = (j : ℤ) + 1 ∨ w e3C a - w e3C t0 = -((j : ℤ) + 1)) ∧
    (w e3C b - w e3C t0 = (j : ℤ) + 1 ∨ w e3C b - w e3C t0 = -((j : ℤ) + 1)) ∧
    (w e3C c - w e3C t0 = (j : ℤ) + 1 ∨ w e3C c - w e3C t0 = -((j : ℤ) + 1)) ∧
    (w e3C d - w e3C t0 = (j : ℤ) ∨ w e3C d - w e3C t0 = -(j : ℤ)) := by
  rcases Int.emod_two_eq_zero_or_one t0 with h | h
  · refine ⟨t0 + 2 * (j + 1), t0 - 2 * (j + 1), t0 - 2 * j - 1, t0 + 2 * j + 1, by omega, by omega, by omega,
      by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_3C, d0_3C]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_3C, k0_3C]; split_ifs <;> omega)
      | (simp only [w_3C]; omega)
  · refine ⟨t0 - 2 * (j + 1), t0 + 2 * (j + 1), t0 + 2 * j + 1, t0 - 2 * j - 1, by omega, by omega, by omega,
      by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_3C, d0_3C]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_3C, k0_3C]; split_ifs <;> omega)
      | (simp only [w_3C]; omega)

theorem NKQ_3C (t0 : ℤ) (j : ℕ) :
    Nm e3C t0 (j + 1) = 4 ∧ Km e3C t0 (j + 1) = 4 * ((j : ℤ) + 1) + 1 ∧
    Qm e3C t0 (j + 1) = 8 * ((j : ℤ) + 1) ^ 2 - 16 * ((j : ℤ) + 1) - 4 := by
  obtain ⟨a, b, c, d, hab, hac, had, hbc, hbd, hcd, hN, ca, cb, cc, cd, wa, wb, wc, wd⟩ := data_3C t0 j
  obtain ⟨h1, h2, h3⟩ := sums_of_four e3C t0 (j + 1) hab hac had hbc hbd hcd hN
  rw [ca, cb, cc, cd] at h2 h3
  rw [sq_of wa, sq_of wb, sq_of wc, sq_of wd] at h3
  refine ⟨h1, ?_, ?_⟩
  · rw [h2]; push_cast; ring
  · rw [h3]; push_cast; ring

theorem sumN_3C (t0 : ℤ) (n : ℕ) : ∑ m ∈ range (n + 1), Nm e3C t0 m = 4 * (n : ℤ) + 1 := by
  induction n with
  | zero => simp [Nm_zero]
  | succ n ih => rw [Finset.sum_range_succ, ih, (NKQ_3C t0 n).1]; push_cast; ring

theorem sumK_3C (t0 : ℤ) (n : ℕ) : ∑ m ∈ range (n + 1), Km e3C t0 m = 2 * (n : ℤ) ^ 2 + 3 * n := by
  induction n with
  | zero => simp [Km_zero]
  | succ n ih => rw [Finset.sum_range_succ, ih, (NKQ_3C t0 n).2.1]; push_cast; ring

/-- **Cubic diamond (3C): `20 n² − 10 n + 6` atoms at cell-contact distance `n ≥ 1`** (stated at `n + 1`), from every
atom. -/
theorem count_3C (t0 : ℤ) (n : ℕ) :
    ((Ball e3C t0 (n + 1) \ Ball e3C t0 n).ncard : ℤ) = 20 * ((n : ℤ) + 1) ^ 2 - 10 * ((n : ℤ) + 1) + 6 := by
  have h := four_count_succ e3C t0 n
  unfold arrivalForm at h
  obtain ⟨h1, h2, h3⟩ := NKQ_3C t0 n
  rw [sumN_3C, sumK_3C, h1, h2, h3] at h
  linarith

/-! ## 2H, lonsdaleite: the signs alternate -/

/-- The Hägg signs of lonsdaleite (2H): `+` and `−` in turn. -/
def e2H : ℤ → Bool := fun k => decide (k % 2 = 0)

theorem isC_2H : isC e2H = fun _ => false := by
  funext k
  simp only [isC, e2H, decide_eq_false_iff_not, decide_eq_decide]
  omega

/-- The table of 2H going up. -/
def FA2 (n : ℕ) : St :=
  ⟨if n % 2 = 0 then n + 1 else n, if n % 2 = 0 then 2 * n + 1 else 2 * n, if n % 2 = 0 then n else n + 1,
    if n % 2 = 0 then 2 * n else 2 * n + 1, if n % 2 = 0 then n + 1 else n + 2,
    if n % 2 = 0 then 2 * n + 2 else 2 * n + 3⟩

/-- The table of 2H going down. -/
def FB2 (n : ℕ) : St :=
  ⟨if n = 0 then 2 else if n % 2 = 1 then n - 1 else n, if n = 0 then 3 else if n % 2 = 1 then 2 * n - 2 else 2 * n - 1,
    if n = 0 then 1 else if n % 2 = 1 then n else n - 1, if n = 0 then 2 else if n % 2 = 1 then 2 * n - 1 else 2 * n - 2,
    if n % 2 = 1 then n + 1 else n, if n % 2 = 1 then 2 * n + 1 else 2 * n⟩

theorem runA_2H (n : ℕ) : runA (fun _ => false) n = FA2 n := by
  unfold runA
  refine run_eq _ _ FA2 rfl (fun n => ?_) n
  simp only [next, nL1, nL2, nU1, nU2, FA2, St.mk.injEq, Bool.false_eq_true, ite_true, ite_false]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try split_ifs) <;> (first | omega | contradiction | trivial)

theorem runB_2H (n : ℕ) : runB (fun _ => false) n = FB2 n := by
  unfold runB
  refine run_eq _ _ FB2 rfl (fun n => ?_) n
  simp only [next, nL1, nL2, nU1, nU2, FB2, St.mk.injEq, Bool.false_eq_true, ite_true, ite_false]
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try split_ifs) <;> (first | omega | contradiction | trivial)

theorem d0_2H (s : ℤ) : d0 (fun _ => false) s =
    (if s % 2 = 0 then (if 0 ≤ s then s / 2 else -(s / 2)) + (s / 2) % 2
      else if 0 ≤ s then s / 2 + 1 + (s / 2) % 2 else -(s / 2) - 1 + (s / 2) % 2).toNat := by
  simp only [d0, dL, dU, runA_2H, runB_2H, FA2, FB2]
  split_ifs <;> omega

theorem k0_2H (s : ℤ) : k0 (fun _ => false) s =
    (if s % 2 = 0 then (if 0 ≤ s then s else -s) + (s / 2) % 2
      else if 0 ≤ s then s + 1 + (s / 2) % 2 else -s - 1 + (s / 2) % 2).toNat := by
  simp only [k0, kL, kU, runA_2H, runB_2H, FA2, FB2]
  split_ifs <;> omega

theorem arrive_2H (t0 t : ℤ) : arrive e2H t0 t = d0 (fun _ => false) (if t0 % 2 = 0 then t - t0 else t0 - t) := by
  unfold arrive
  rw [isC_2H, arriveC_const]

theorem cost_2H (t0 t : ℤ) : cost e2H t0 t = k0 (fun _ => false) (if t0 % 2 = 0 then t - t0 else t0 - t) := by
  unfold cost
  rw [isC_2H, costC_const]

theorem w_2H (t : ℤ) : w e2H t = (t / 2) % 2 := by
  unfold w
  refine hagg_unique e2H (fun k => k % 2) rfl (fun k => ?_) _
  by_cases h : k % 2 = 0 <;> simp [sgn, e2H, h] <;> omega

/-- The three layers first reached at step `1` in 2H. -/
theorem data1_2H (t0 : ℤ) : ∃ a b c : ℤ,
    a ≠ b ∧ a ≠ c ∧ b ≠ c ∧ New e2H t0 1 = {a, b, c} ∧
    cost e2H t0 a = 2 ∧ cost e2H t0 b = 2 ∧ cost e2H t0 c = 1 ∧
    w e2H a - w e2H t0 = 0 ∧ w e2H b - w e2H t0 = 0 ∧ (w e2H c - w e2H t0 = 1 ∨ w e2H c - w e2H t0 = -1) := by
  rcases Int.emod_two_eq_zero_or_one t0 with h | h
  · refine ⟨t0 + 1, t0 - 3, t0 - 1, by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_2H, d0_2H]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_2H, k0_2H]; split_ifs <;> omega)
      | (simp only [w_2H]; omega)
  · refine ⟨t0 - 1, t0 + 3, t0 + 1, by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_2H, d0_2H]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_2H, k0_2H]; split_ifs <;> omega)
      | (simp only [w_2H]; omega)

/-- The four layers first reached at step `j + 2` in 2H. -/
theorem data_2H (t0 : ℤ) (j : ℕ) : ∃ a b c d : ℤ,
    a ≠ b ∧ a ≠ c ∧ a ≠ d ∧ b ≠ c ∧ b ≠ d ∧ c ≠ d ∧ New e2H t0 (j + 2) = {a, b, c, d} ∧
    cost e2H t0 a = 2 * j + 4 ∧ cost e2H t0 b = 2 * j + 4 ∧ cost e2H t0 c = 2 * j + 3 ∧ cost e2H t0 d = 2 * j + 3 ∧
    w e2H a - w e2H t0 = 0 ∧ w e2H b - w e2H t0 = 0 ∧
    (w e2H c - w e2H t0 = 1 ∨ w e2H c - w e2H t0 = -1) ∧ (w e2H d - w e2H t0 = 1 ∨ w e2H d - w e2H t0 = -1) := by
  rcases Int.emod_two_eq_zero_or_one t0 with h | h <;> rcases Nat.mod_two_eq_zero_or_one j with hj | hj
  · refine ⟨t0 + 2 * (j + 2), t0 - 2 * (j + 2), t0 + 2 * (j + 2) - 2, t0 - 2 * (j + 2) + 2, by omega, by omega,
      by omega, by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_2H, d0_2H]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_2H, k0_2H]; split_ifs <;> omega)
      | (simp only [w_2H]; omega)
  · refine ⟨t0 + 2 * (j + 2) - 1, t0 - 2 * (j + 2) - 1, t0 + 2 * (j + 2) - 3, t0 - 2 * (j + 2) + 1, by omega, by omega,
      by omega, by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_2H, d0_2H]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_2H, k0_2H]; split_ifs <;> omega)
      | (simp only [w_2H]; omega)
  · refine ⟨t0 - 2 * (j + 2), t0 + 2 * (j + 2), t0 - 2 * (j + 2) + 2, t0 + 2 * (j + 2) - 2, by omega, by omega,
      by omega, by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_2H, d0_2H]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_2H, k0_2H]; split_ifs <;> omega)
      | (simp only [w_2H]; omega)
  · refine ⟨t0 - 2 * (j + 2) + 1, t0 + 2 * (j + 2) + 1, t0 - 2 * (j + 2) + 3, t0 + 2 * (j + 2) - 1, by omega, by omega,
      by omega, by omega, by omega, by omega, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    first
      | (ext t; rw [mem_New, arrive_2H, d0_2H]; simp only [mem_insert, mem_singleton]; split_ifs <;> omega)
      | (rw [cost_2H, k0_2H]; split_ifs <;> omega)
      | (simp only [w_2H]; omega)

theorem NKQ1_2H (t0 : ℤ) : Nm e2H t0 1 = 3 ∧ Km e2H t0 1 = 5 ∧ Qm e2H t0 1 = -4 := by
  obtain ⟨a, b, c, hab, hac, hbc, hN, ca, cb, cc, wa, wb, wc⟩ := data1_2H t0
  obtain ⟨h1, h2, h3⟩ := sums_of_three e2H t0 1 hab hac hbc hN
  rw [ca, cb, cc] at h2 h3
  rw [wa, wb, sq_of wc] at h3
  refine ⟨h1, ?_, ?_⟩
  · rw [h2]; norm_num
  · rw [h3]; norm_num

theorem NKQ_2H (t0 : ℤ) (j : ℕ) :
    Nm e2H t0 (j + 2) = 4 ∧ Km e2H t0 (j + 2) = 8 * ((j : ℤ) + 2) - 2 ∧
    Qm e2H t0 (j + 2) = 48 * ((j : ℤ) + 2) ^ 2 - 72 * ((j : ℤ) + 2) + 16 := by
  obtain ⟨a, b, c, d, hab, hac, had, hbc, hbd, hcd, hN, ca, cb, cc, cd, wa, wb, wc, wd⟩ := data_2H t0 j
  obtain ⟨h1, h2, h3⟩ := sums_of_four e2H t0 (j + 2) hab hac had hbc hbd hcd hN
  rw [ca, cb, cc, cd] at h2 h3
  rw [wa, wb, sq_of wc, sq_of wd] at h3
  refine ⟨h1, ?_, ?_⟩
  · rw [h2]; push_cast; ring
  · rw [h3]; push_cast; ring

theorem sumN_2H (t0 : ℤ) (n : ℕ) : ∑ m ∈ range (n + 2), Nm e2H t0 m = 4 * ((n : ℤ) + 1) := by
  induction n with
  | zero => simp [Finset.sum_range_succ, Nm_zero, (NKQ1_2H t0).1]
  | succ n ih => rw [Finset.sum_range_succ, ih, (NKQ_2H t0 n).1]; push_cast; ring

theorem sumK_2H (t0 : ℤ) (n : ℕ) :
    ∑ m ∈ range (n + 2), Km e2H t0 m = 4 * ((n : ℤ) + 1) ^ 2 + 2 * ((n : ℤ) + 1) - 1 := by
  induction n with
  | zero => simp [Finset.sum_range_succ, Km_zero, (NKQ1_2H t0).2.1]
  | succ n ih => rw [Finset.sum_range_succ, ih, (NKQ_2H t0 n).2.1]; push_cast; ring

/-- **Lonsdaleite (2H): `12 n² − 6 n + 5` atoms at cell-contact distance `n ≥ 1`** (stated at `n + 1`), from every atom. -/
theorem count_2H (t0 : ℤ) (n : ℕ) :
    ((Ball e2H t0 (n + 1) \ Ball e2H t0 n).ncard : ℤ) = 12 * ((n : ℤ) + 1) ^ 2 - 6 * ((n : ℤ) + 1) + 5 := by
  have h := four_count_succ e2H t0 n
  unfold arrivalForm at h
  cases n with
  | zero =>
    obtain ⟨h1, h2, h3⟩ := NKQ1_2H t0
    simp only [zero_add, Finset.sum_range_one, Nm_zero, Km_zero, h1, h2, h3] at h
    push_cast at h ⊢
    linarith
  | succ n =>
    obtain ⟨h1, h2, h3⟩ := NKQ_2H t0 n
    rw [sumN_2H, sumK_2H, h1, h2, h3] at h
    push_cast at h ⊢
    linarith

end CellContact
