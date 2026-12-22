module

public import Mathlib
public import HaggSum
public import CellContact
public import CellContactLaw
public import CellContactClosed.Base

@[expose] public section

/-!
# The cell-contact sequences of 6H in closed form, part 1

The Hägg signs of 6H are `+ + + − − −` in turn (letters c, c, h). `count_6H_0`, `count_6H_3`: the lower atoms of the
first c bilayer and the upper atoms of the second.

This file is written by the script `gen_closed.py` (study 2026-12-22-cellcontact-closed-forms): the tables, the layers first
reached at each step, their costs and Hägg sums were found by computation and are checked here, line by line, by `omega`,
`ring` and `rfl`. Scheme (general lemmas in `CellContactClosed.Base`): `tbl*` the first rows of the table of the word;
`per*` its period up to added constants (`run_periodic`); `f*` every row in closed form; `dat*` the layers first reached at
a step with their costs and Hägg sums; `nkq*` the three sums of the step; `sumN*`, `sumK*` their partial sums; `cnt*` the
count (`four_count_succ`); `count_*` the closed form.

With Claude (Anthropic).
-/

open Finset

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false

namespace CellContact

open HaggSum

/-! ## 6H -/

/-- The Hägg signs of 6H. -/
def e6H : ℤ → Bool := fun k => decide ((k + 1) % 6 < 3)

theorem w_6H (t : ℤ) : w e6H t = (fun k : ℤ => if k % 6 = 0 then 0 else if k % 6 = 1 then 1 else if k % 6 = 2 then 2 else if k % 6 = 3 then 1 else if k % 6 = 4 then 0 else (-1)) (t / 2) := by
  unfold w
  refine hagg_unique e6H (fun k : ℤ => if k % 6 = 0 then 0 else if k % 6 = 1 then 1 else if k % 6 = 2 then 2 else if k % 6 = 3 then 1 else if k % 6 = 4 then 0 else (-1)) (by simp) (fun k => ?_) _
  simp only [sgn, e6H, decide_eq_true_eq]
  split_ifs <;> omega

/-- A word of 6H as it is read from a start: letter `i` is c when `i` is in the residues [0, 1] modulo 3. -/
def c6H_01 : ℤ → Bool := fun i => decide (i % 3 = 0 ∨ i % 3 = 1)

/-! The table of `c6H_01` going up: its first 10 rows (each from the one before by `next`), and the period. -/

theorem tblA_c6H_01_0 : runA c6H_01 0 = ⟨1, 1, 0, 0, 1, 2⟩ := rfl

theorem tblA_c6H_01_1 : runA c6H_01 1 = ⟨1, 2, 1, 1, 2, 3⟩ := by
  have h := tblA_c6H_01_0
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_2 : runA c6H_01 2 = ⟨2, 3, 2, 2, 3, 4⟩ := by
  have h := tblA_c6H_01_1
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_3 : runA c6H_01 3 = ⟨3, 4, 3, 5, 4, 5⟩ := by
  have h := tblA_c6H_01_2
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_4 : runA c6H_01 4 = ⟨4, 5, 4, 6, 5, 6⟩ := by
  have h := tblA_c6H_01_3
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_5 : runA c6H_01 5 = ⟨5, 6, 5, 7, 6, 9⟩ := by
  have h := tblA_c6H_01_4
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_6 : runA c6H_01 6 = ⟨6, 9, 6, 8, 7, 10⟩ := by
  have h := tblA_c6H_01_5
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_7 : runA c6H_01 7 = ⟨7, 10, 7, 9, 8, 11⟩ := by
  have h := tblA_c6H_01_6
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_8 : runA c6H_01 8 = ⟨8, 11, 8, 10, 9, 12⟩ := by
  have h := tblA_c6H_01_7
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblA_c6H_01_9 : runA c6H_01 9 = ⟨9, 12, 9, 13, 10, 13⟩ := by
  have h := tblA_c6H_01_8
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem perA_c6H_01 (n : ℕ) (hn : 3 ≤ n) :
    runA c6H_01 n = shift (6 * ((n - 3) / 6)) (8 * ((n - 3) / 6)) (runA c6H_01 (3 + (n - 3) % 6)) := by
  have h1 := tblA_c6H_01_9
  have h0 := tblA_c6H_01_3
  unfold runA at h1 h0 ⊢
  refine run_periodic _ _ 3 6 6 8 (fun n _ => ?_) ?_ n hn
  · simp only [c6H_01, decide_eq_decide]
    omega
  · rw [show (3 : ℕ) + 6 = 9 from rfl, h1, h0]
    rfl

theorem fA_c6H_01_y1 (n : ℕ) :
    (n = 0 ∧ (runA c6H_01 n).y1 = 0) ∨
    (n = 1 ∧ (runA c6H_01 n).y1 = 1) ∨
    (n = 2 ∧ (runA c6H_01 n).y1 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runA c6H_01 n).y1 = 3 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runA c6H_01 n).y1 = 4 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runA c6H_01 n).y1 = 5 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runA c6H_01 n).y1 = 6 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runA c6H_01 n).y1 = 7 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runA c6H_01 n).y1 = 8 + 6 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c6H_01_0]; decide
    · rw [tblA_c6H_01_1]; decide
    · rw [tblA_c6H_01_2]; decide
  · have hp := perA_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runA c6H_01 (3 + 0) = ⟨3, 4, 3, 5, 4, 5⟩ from tblA_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 1) = ⟨4, 5, 4, 6, 5, 6⟩ from tblA_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 2) = ⟨5, 6, 5, 7, 6, 9⟩ from tblA_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 3) = ⟨6, 9, 6, 8, 7, 10⟩ from tblA_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 4) = ⟨7, 10, 7, 9, 8, 11⟩ from tblA_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 5) = ⟨8, 11, 8, 10, 9, 12⟩ from tblA_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c6H_01_y2 (n : ℕ) :
    (n = 0 ∧ (runA c6H_01 n).y2 = 0) ∨
    (n = 1 ∧ (runA c6H_01 n).y2 = 1) ∨
    (n = 2 ∧ (runA c6H_01 n).y2 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runA c6H_01 n).y2 = 5 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runA c6H_01 n).y2 = 6 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runA c6H_01 n).y2 = 7 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runA c6H_01 n).y2 = 8 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runA c6H_01 n).y2 = 9 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runA c6H_01 n).y2 = 10 + 8 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c6H_01_0]; decide
    · rw [tblA_c6H_01_1]; decide
    · rw [tblA_c6H_01_2]; decide
  · have hp := perA_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runA c6H_01 (3 + 0) = ⟨3, 4, 3, 5, 4, 5⟩ from tblA_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 1) = ⟨4, 5, 4, 6, 5, 6⟩ from tblA_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 2) = ⟨5, 6, 5, 7, 6, 9⟩ from tblA_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 3) = ⟨6, 9, 6, 8, 7, 10⟩ from tblA_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 4) = ⟨7, 10, 7, 9, 8, 11⟩ from tblA_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 5) = ⟨8, 11, 8, 10, 9, 12⟩ from tblA_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c6H_01_z1 (n : ℕ) :
    (n = 0 ∧ (runA c6H_01 n).z1 = 1) ∨
    (n = 1 ∧ (runA c6H_01 n).z1 = 2) ∨
    (n = 2 ∧ (runA c6H_01 n).z1 = 3) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runA c6H_01 n).z1 = 4 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runA c6H_01 n).z1 = 5 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runA c6H_01 n).z1 = 6 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runA c6H_01 n).z1 = 7 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runA c6H_01 n).z1 = 8 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runA c6H_01 n).z1 = 9 + 6 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c6H_01_0]; decide
    · rw [tblA_c6H_01_1]; decide
    · rw [tblA_c6H_01_2]; decide
  · have hp := perA_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runA c6H_01 (3 + 0) = ⟨3, 4, 3, 5, 4, 5⟩ from tblA_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 1) = ⟨4, 5, 4, 6, 5, 6⟩ from tblA_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 2) = ⟨5, 6, 5, 7, 6, 9⟩ from tblA_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 3) = ⟨6, 9, 6, 8, 7, 10⟩ from tblA_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 4) = ⟨7, 10, 7, 9, 8, 11⟩ from tblA_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 5) = ⟨8, 11, 8, 10, 9, 12⟩ from tblA_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c6H_01_z2 (n : ℕ) :
    (n = 0 ∧ (runA c6H_01 n).z2 = 2) ∨
    (n = 1 ∧ (runA c6H_01 n).z2 = 3) ∨
    (n = 2 ∧ (runA c6H_01 n).z2 = 4) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runA c6H_01 n).z2 = 5 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runA c6H_01 n).z2 = 6 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runA c6H_01 n).z2 = 9 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runA c6H_01 n).z2 = 10 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runA c6H_01 n).z2 = 11 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runA c6H_01 n).z2 = 12 + 8 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c6H_01_0]; decide
    · rw [tblA_c6H_01_1]; decide
    · rw [tblA_c6H_01_2]; decide
  · have hp := perA_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runA c6H_01 (3 + 0) = ⟨3, 4, 3, 5, 4, 5⟩ from tblA_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 1) = ⟨4, 5, 4, 6, 5, 6⟩ from tblA_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 2) = ⟨5, 6, 5, 7, 6, 9⟩ from tblA_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 3) = ⟨6, 9, 6, 8, 7, 10⟩ from tblA_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 4) = ⟨7, 10, 7, 9, 8, 11⟩ from tblA_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c6H_01 (3 + 5) = ⟨8, 11, 8, 10, 9, 12⟩ from tblA_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

/-! The table of `c6H_01` going down: its first 10 rows (each from the one before by `next`), and the period. -/

theorem tblB_c6H_01_0 : runB c6H_01 0 = ⟨1, 1, 1, 2, 0, 0⟩ := rfl

theorem tblB_c6H_01_1 : runB c6H_01 1 = ⟨0, 0, 1, 1, 2, 3⟩ := by
  have h := tblB_c6H_01_0
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_2 : runB c6H_01 2 = ⟨2, 3, 1, 2, 2, 4⟩ := by
  have h := tblB_c6H_01_1
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_3 : runB c6H_01 3 = ⟨2, 4, 2, 3, 3, 5⟩ := by
  have h := tblB_c6H_01_2
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_4 : runB c6H_01 4 = ⟨3, 5, 3, 4, 4, 6⟩ := by
  have h := tblB_c6H_01_3
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_5 : runB c6H_01 5 = ⟨4, 6, 4, 7, 5, 7⟩ := by
  have h := tblB_c6H_01_4
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_6 : runB c6H_01 6 = ⟨5, 7, 5, 8, 6, 8⟩ := by
  have h := tblB_c6H_01_5
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_7 : runB c6H_01 7 = ⟨6, 8, 6, 9, 7, 11⟩ := by
  have h := tblB_c6H_01_6
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_8 : runB c6H_01 8 = ⟨7, 11, 7, 10, 8, 12⟩ := by
  have h := tblB_c6H_01_7
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem tblB_c6H_01_9 : runB c6H_01 9 = ⟨8, 12, 8, 11, 9, 13⟩ := by
  have h := tblB_c6H_01_8
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c6H_01]

theorem perB_c6H_01 (n : ℕ) (hn : 3 ≤ n) :
    runB c6H_01 n = shift (6 * ((n - 3) / 6)) (8 * ((n - 3) / 6)) (runB c6H_01 (3 + (n - 3) % 6)) := by
  have h1 := tblB_c6H_01_9
  have h0 := tblB_c6H_01_3
  unfold runB at h1 h0 ⊢
  refine run_periodic _ _ 3 6 6 8 (fun n _ => ?_) ?_ n hn
  · simp only [c6H_01, decide_eq_decide]
    omega
  · rw [show (3 : ℕ) + 6 = 9 from rfl, h1, h0]
    rfl

theorem fB_c6H_01_y1 (n : ℕ) :
    (n = 0 ∧ (runB c6H_01 n).y1 = 1) ∨
    (n = 1 ∧ (runB c6H_01 n).y1 = 1) ∨
    (n = 2 ∧ (runB c6H_01 n).y1 = 1) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runB c6H_01 n).y1 = 2 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runB c6H_01 n).y1 = 3 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runB c6H_01 n).y1 = 4 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runB c6H_01 n).y1 = 5 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runB c6H_01 n).y1 = 6 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runB c6H_01 n).y1 = 7 + 6 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c6H_01_0]; decide
    · rw [tblB_c6H_01_1]; decide
    · rw [tblB_c6H_01_2]; decide
  · have hp := perB_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runB c6H_01 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 1) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 2) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 3) = ⟨5, 7, 5, 8, 6, 8⟩ from tblB_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 4) = ⟨6, 8, 6, 9, 7, 11⟩ from tblB_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 5) = ⟨7, 11, 7, 10, 8, 12⟩ from tblB_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c6H_01_y2 (n : ℕ) :
    (n = 0 ∧ (runB c6H_01 n).y2 = 2) ∨
    (n = 1 ∧ (runB c6H_01 n).y2 = 1) ∨
    (n = 2 ∧ (runB c6H_01 n).y2 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runB c6H_01 n).y2 = 3 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runB c6H_01 n).y2 = 4 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runB c6H_01 n).y2 = 7 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runB c6H_01 n).y2 = 8 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runB c6H_01 n).y2 = 9 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runB c6H_01 n).y2 = 10 + 8 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c6H_01_0]; decide
    · rw [tblB_c6H_01_1]; decide
    · rw [tblB_c6H_01_2]; decide
  · have hp := perB_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runB c6H_01 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 1) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 2) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 3) = ⟨5, 7, 5, 8, 6, 8⟩ from tblB_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 4) = ⟨6, 8, 6, 9, 7, 11⟩ from tblB_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 5) = ⟨7, 11, 7, 10, 8, 12⟩ from tblB_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c6H_01_z1 (n : ℕ) :
    (n = 0 ∧ (runB c6H_01 n).z1 = 0) ∨
    (n = 1 ∧ (runB c6H_01 n).z1 = 2) ∨
    (n = 2 ∧ (runB c6H_01 n).z1 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runB c6H_01 n).z1 = 3 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runB c6H_01 n).z1 = 4 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runB c6H_01 n).z1 = 5 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runB c6H_01 n).z1 = 6 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runB c6H_01 n).z1 = 7 + 6 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runB c6H_01 n).z1 = 8 + 6 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c6H_01_0]; decide
    · rw [tblB_c6H_01_1]; decide
    · rw [tblB_c6H_01_2]; decide
  · have hp := perB_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runB c6H_01 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 1) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 2) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 3) = ⟨5, 7, 5, 8, 6, 8⟩ from tblB_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 4) = ⟨6, 8, 6, 9, 7, 11⟩ from tblB_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 5) = ⟨7, 11, 7, 10, 8, 12⟩ from tblB_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c6H_01_z2 (n : ℕ) :
    (n = 0 ∧ (runB c6H_01 n).z2 = 0) ∨
    (n = 1 ∧ (runB c6H_01 n).z2 = 3) ∨
    (n = 2 ∧ (runB c6H_01 n).z2 = 4) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 0 ∧ (runB c6H_01 n).z2 = 5 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 1 ∧ (runB c6H_01 n).z2 = 6 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 2 ∧ (runB c6H_01 n).z2 = 7 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 3 ∧ (runB c6H_01 n).z2 = 8 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 4 ∧ (runB c6H_01 n).z2 = 11 + 8 * ((n - 3) / 6)) ∨
    (3 ≤ n ∧ (n - 3) % 6 = 5 ∧ (runB c6H_01 n).z2 = 12 + 8 * ((n - 3) / 6)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c6H_01_0]; decide
    · rw [tblB_c6H_01_1]; decide
    · rw [tblB_c6H_01_2]; decide
  · have hp := perB_c6H_01 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 6 by norm_num)
    rcases (show (n - 3) % 6 = 0 ∨ (n - 3) % 6 = 1 ∨ (n - 3) % 6 = 2 ∨ (n - 3) % 6 = 3 ∨ (n - 3) % 6 = 4 ∨ (n - 3) % 6 = 5 from by omega) with hr | hr | hr | hr | hr | hr
    · rw [hr, show runB c6H_01 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c6H_01_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 1) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c6H_01_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 2) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c6H_01_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 3) = ⟨5, 7, 5, 8, 6, 8⟩ from tblB_c6H_01_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 4) = ⟨6, 8, 6, 9, 7, 11⟩ from tblB_c6H_01_7] at hp
      iterate 7 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c6H_01 (3 + 5) = ⟨7, 11, 7, 10, 8, 12⟩ from tblB_c6H_01_8] at hp
      iterate 8 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

/-! ### 6H, atoms of the layers `t0 ≡ 0 (mod 6)` -/

theorem arrive_6H_0 (t0 t : ℤ) (ht : t0 % 6 = 0) : arrive e6H t0 t = d0 c6H_01 (t - t0) := by
  unfold arrive arriveC
  rw [ite_eq_left (by omega)]
  congr 1
  funext i
  simp only [isC, e6H, c6H_01, decide_eq_decide]
  omega

theorem cost_6H_0 (t0 t : ℤ) (ht : t0 % 6 = 0) : cost e6H t0 t = k0 c6H_01 (t - t0) := by
  unfold cost costC
  rw [ite_eq_left (by omega)]
  congr 1
  funext i
  simp only [isC, e6H, c6H_01, decide_eq_decide]
  omega

theorem dats_6H_0_1 (t0 : ℤ) (ht : t0 % 6 = 0) :
    New e6H t0 (1) = ([t0 - 3, t0 - 1, t0 + 1, t0 + 2] : List ℤ).toFinset ∧
    ([t0 - 3, t0 - 1, t0 + 1, t0 + 2] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 3) = 2 ∧
    cost e6H t0 (t0 - 1) = 1 ∧
    cost e6H t0 (t0 + 1) = 2 ∧
    cost e6H t0 (t0 + 2) = 1 ∧
    (w e6H (t0 - 3) - w e6H t0 = 0 ∨ w e6H (t0 - 3) - w e6H t0 = -0) ∧
    (w e6H (t0 - 1) - w e6H t0 = 1 ∨ w e6H (t0 - 1) - w e6H t0 = -1) ∧
    (w e6H (t0 + 1) - w e6H t0 = 0 ∨ w e6H (t0 + 1) - w e6H t0 = -0) ∧
    (w e6H (t0 + 2) - w e6H t0 = 1 ∨ w e6H (t0 + 2) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 3 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 3 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 3 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 3 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 1 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 1 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 1 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 1 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 1 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 1 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 1 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 1 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 2 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 2 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 2 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 2 - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkqs_6H_0_1 (t0 : ℤ) (ht : t0 % 6 = 0) :
    Nm e6H t0 (1) = 4 ∧ Km e6H t0 (1) = 6 ∧
    Qm e6H t0 (1) = (-8) := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dats_6H_0_1 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_6H_0_2 (t0 : ℤ) (ht : t0 % 6 = 0) :
    New e6H t0 (2) = ([t0 - 5, t0 - 4, t0 - 2, t0 + 3, t0 + 4] : List ℤ).toFinset ∧
    ([t0 - 5, t0 - 4, t0 - 2, t0 + 3, t0 + 4] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 5) = 3 ∧
    cost e6H t0 (t0 - 4) = 4 ∧
    cost e6H t0 (t0 - 2) = 3 ∧
    cost e6H t0 (t0 + 3) = 3 ∧
    cost e6H t0 (t0 + 4) = 2 ∧
    (w e6H (t0 - 5) - w e6H t0 = 1 ∨ w e6H (t0 - 5) - w e6H t0 = -1) ∧
    (w e6H (t0 - 4) - w e6H t0 = 0 ∨ w e6H (t0 - 4) - w e6H t0 = -0) ∧
    (w e6H (t0 - 2) - w e6H t0 = 1 ∨ w e6H (t0 - 2) - w e6H t0 = -1) ∧
    (w e6H (t0 + 3) - w e6H t0 = 1 ∨ w e6H (t0 + 3) - w e6H t0 = -1) ∧
    (w e6H (t0 + 4) - w e6H t0 = 2 ∨ w e6H (t0 + 4) - w e6H t0 = -2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 5 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 5 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 5 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 5 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 4 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 4 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 4 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 4 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 2 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 2 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 2 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 2 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 3 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 3 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 3 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 3 - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 4 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 4 - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 4 - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 4 - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkqs_6H_0_2 (t0 : ℤ) (ht : t0 % 6 = 0) :
    Nm e6H t0 (2) = 5 ∧ Km e6H t0 (2) = 15 ∧
    Qm e6H t0 (2) = 44 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_6H_0_2 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_0_0 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1) = ([t0 - 7 - 12 * (j : ℤ), t0 - 6 - 12 * (j : ℤ), t0 + 5 + 12 * (j : ℤ), t0 + 6 + 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 7 - 12 * (j : ℤ), t0 - 6 - 12 * (j : ℤ), t0 + 5 + 12 * (j : ℤ), t0 + 6 + 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 7 - 12 * (j : ℤ)) = 4 + 8 * j ∧
    cost e6H t0 (t0 - 6 - 12 * (j : ℤ)) = 5 + 8 * j ∧
    cost e6H t0 (t0 + 5 + 12 * (j : ℤ)) = 4 + 8 * j ∧
    cost e6H t0 (t0 + 6 + 12 * (j : ℤ)) = 5 + 8 * j ∧
    (w e6H (t0 - 7 - 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 - 7 - 12 * (j : ℤ)) - w e6H t0 = -2) ∧
    (w e6H (t0 - 6 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 6 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 5 + 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 + 5 + 12 * (j : ℤ)) - w e6H t0 = -2) ∧
    (w e6H (t0 + 6 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 6 + 12 * (j : ℤ)) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 7 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 7 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 7 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 7 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 6 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 6 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 6 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 6 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 5 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 5 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 5 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 5 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 6 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 6 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 6 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 6 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_0_0 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1) = 4 ∧ Km e6H t0 (2 + 6 * j + 1) = 18 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1) = 128 + 672 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_0_0 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_0_1 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 1) = ([t0 - 9 - 12 * (j : ℤ), t0 - 8 - 12 * (j : ℤ), t0 + 7 + 12 * (j : ℤ), t0 + 8 + 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 9 - 12 * (j : ℤ), t0 - 8 - 12 * (j : ℤ), t0 + 7 + 12 * (j : ℤ), t0 + 8 + 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 9 - 12 * (j : ℤ)) = 7 + 8 * j ∧
    cost e6H t0 (t0 - 8 - 12 * (j : ℤ)) = 6 + 8 * j ∧
    cost e6H t0 (t0 + 7 + 12 * (j : ℤ)) = 5 + 8 * j ∧
    cost e6H t0 (t0 + 8 + 12 * (j : ℤ)) = 6 + 8 * j ∧
    (w e6H (t0 - 9 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 9 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 8 - 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 - 8 - 12 * (j : ℤ)) - w e6H t0 = -2) ∧
    (w e6H (t0 + 7 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 7 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 8 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 8 + 12 * (j : ℤ)) - w e6H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 9 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 9 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 9 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 9 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 8 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 8 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 8 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 8 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 7 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 7 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 7 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 7 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 8 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 8 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 8 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 8 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_0_1 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 1) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 1) = 24 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 1) = 288 + 960 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_0_1 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_0_2 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 2) = ([t0 - 11 - 12 * (j : ℤ), t0 - 10 - 12 * (j : ℤ), t0 + 9 + 12 * (j : ℤ), t0 + 10 + 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 11 - 12 * (j : ℤ), t0 - 10 - 12 * (j : ℤ), t0 + 9 + 12 * (j : ℤ), t0 + 10 + 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 11 - 12 * (j : ℤ)) = 8 + 8 * j ∧
    cost e6H t0 (t0 - 10 - 12 * (j : ℤ)) = 7 + 8 * j ∧
    cost e6H t0 (t0 + 9 + 12 * (j : ℤ)) = 6 + 8 * j ∧
    cost e6H t0 (t0 + 10 + 12 * (j : ℤ)) = 7 + 8 * j ∧
    (w e6H (t0 - 11 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 11 - 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 - 10 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 10 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 9 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 9 + 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 + 10 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 10 + 12 * (j : ℤ)) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 11 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 11 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 11 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 11 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 10 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 10 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 10 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 10 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 9 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 9 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 9 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 9 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 10 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 10 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 10 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 10 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_0_2 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 2) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 2) = 28 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 2) = 424 + 1152 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_0_2 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_0_3 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 3) = ([t0 - 13 - 12 * (j : ℤ), t0 - 12 - 12 * (j : ℤ), t0 + 11 + 12 * (j : ℤ), t0 + 12 + 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 13 - 12 * (j : ℤ), t0 - 12 - 12 * (j : ℤ), t0 + 11 + 12 * (j : ℤ), t0 + 12 + 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 13 - 12 * (j : ℤ)) = 9 + 8 * j ∧
    cost e6H t0 (t0 - 12 - 12 * (j : ℤ)) = 8 + 8 * j ∧
    cost e6H t0 (t0 + 11 + 12 * (j : ℤ)) = 9 + 8 * j ∧
    cost e6H t0 (t0 + 12 + 12 * (j : ℤ)) = 8 + 8 * j ∧
    (w e6H (t0 - 13 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 13 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 12 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 12 - 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 + 11 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 11 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 12 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 12 + 12 * (j : ℤ)) - w e6H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 13 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 13 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 13 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 13 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 12 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 12 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 12 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 12 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 11 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 11 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 11 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 11 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 12 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 12 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 12 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 12 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_0_3 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 3) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 3) = 34 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 3) = 664 + 1440 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_0_3 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_0_4 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 4) = ([t0 - 15 - 12 * (j : ℤ), t0 - 14 - 12 * (j : ℤ), t0 + 13 + 12 * (j : ℤ), t0 + 14 + 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 15 - 12 * (j : ℤ), t0 - 14 - 12 * (j : ℤ), t0 + 13 + 12 * (j : ℤ), t0 + 14 + 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 15 - 12 * (j : ℤ)) = 10 + 8 * j ∧
    cost e6H t0 (t0 - 14 - 12 * (j : ℤ)) = 11 + 8 * j ∧
    cost e6H t0 (t0 + 13 + 12 * (j : ℤ)) = 10 + 8 * j ∧
    cost e6H t0 (t0 + 14 + 12 * (j : ℤ)) = 9 + 8 * j ∧
    (w e6H (t0 - 15 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 15 - 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 - 14 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 14 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 13 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 13 + 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 + 14 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 14 + 12 * (j : ℤ)) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 15 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 15 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 15 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 15 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 14 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 14 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 14 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 14 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 13 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 13 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 13 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 13 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 14 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 14 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 14 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 14 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_0_4 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 4) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 4) = 40 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 4) = 964 + 1728 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_0_4 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_0_5 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 5) = ([t0 - 17 - 12 * (j : ℤ), t0 - 16 - 12 * (j : ℤ), t0 + 15 + 12 * (j : ℤ), t0 + 16 + 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 17 - 12 * (j : ℤ), t0 - 16 - 12 * (j : ℤ), t0 + 15 + 12 * (j : ℤ), t0 + 16 + 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 - 17 - 12 * (j : ℤ)) = 11 + 8 * j ∧
    cost e6H t0 (t0 - 16 - 12 * (j : ℤ)) = 12 + 8 * j ∧
    cost e6H t0 (t0 + 15 + 12 * (j : ℤ)) = 11 + 8 * j ∧
    cost e6H t0 (t0 + 16 + 12 * (j : ℤ)) = 10 + 8 * j ∧
    (w e6H (t0 - 17 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 17 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 16 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 16 - 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 + 15 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 15 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 16 + 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 + 16 + 12 * (j : ℤ)) - w e6H t0 = -2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 17 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 17 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 17 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 17 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - 16 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - 16 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - 16 - 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - 16 - 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 15 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 15 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 15 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 15 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_6H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 + 16 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 + 16 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 + 16 + 12 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 + 16 + 12 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_0_5 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 5) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 5) = 44 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 5) = 1188 + 1920 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_0_5 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem sumN_6H_0 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    ∑ m ∈ range (2 + 6 * j + 1), Nm e6H t0 m = 10 + 24 * (j : ℤ) + 0 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Nm_zero, (nkqs_6H_0_1 t0 ht).1, (nkqs_6H_0_2 t0 ht).1]
  | succ j ih =>
    rw [show 2 + 6 * (j + 1) + 1 = 2 + 6 * j + 1 + 6 from by ring, sum_block6, ih, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_1 t0 ht j).1, (nkq_6H_0_2 t0 ht j).1, (nkq_6H_0_3 t0 ht j).1, (nkq_6H_0_4 t0 ht j).1, (nkq_6H_0_5 t0 ht j).1]
    push_cast; ring

theorem sumK_6H_0 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    ∑ m ∈ range (2 + 6 * j + 1), Km e6H t0 m = 21 + 92 * (j : ℤ) + 96 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Km_zero, (nkqs_6H_0_1 t0 ht).2.1, (nkqs_6H_0_2 t0 ht).2.1]
  | succ j ih =>
    rw [show 2 + 6 * (j + 1) + 1 = 2 + 6 * j + 1 + 6 from by ring, sum_block6, ih, (nkq_6H_0_0 t0 ht j).2.1, (nkq_6H_0_1 t0 ht j).2.1, (nkq_6H_0_2 t0 ht j).2.1, (nkq_6H_0_3 t0 ht j).2.1, (nkq_6H_0_4 t0 ht j).2.1, (nkq_6H_0_5 t0 ht j).2.1]
    push_cast; ring

theorem cnts_6H_0_0 (t0 : ℤ) (ht : t0 % 6 = 0) :
    4 * ((Ball e6H t0 (0 + 1) \ Ball e6H t0 0).ncard : ℤ) = 56 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_6H_0_1 t0 ht).1, (nkqs_6H_0_1 t0 ht).2.1, (nkqs_6H_0_1 t0 ht).2.2]

theorem cnts_6H_0_1 (t0 : ℤ) (ht : t0 % 6 = 0) :
    4 * ((Ball e6H t0 (1 + 1) \ Ball e6H t0 1).ncard : ℤ) = 232 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_6H_0_1 t0 ht).1, (nkqs_6H_0_1 t0 ht).2.1, (nkqs_6H_0_1 t0 ht).2.2, (nkqs_6H_0_2 t0 ht).1, (nkqs_6H_0_2 t0 ht).2.1, (nkqs_6H_0_2 t0 ht).2.2]

theorem cnt_6H_0_0 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 1) \ Ball e6H t0 (2 + 6 * j)).ncard : ℤ) =
      540 + 2304 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [sumN_6H_0 t0 ht, sumK_6H_0 t0 ht, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_0 t0 ht j).2.1, (nkq_6H_0_0 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_0_1 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 1 + 1) \ Ball e6H t0 (2 + 6 * j + 1)).ncard : ℤ) =
      988 + 3120 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 1 + 1 = 2 + 6 * j + 1 + 1 from by ring]
  rw [sum_pre1 (Nm e6H t0) (2 + 6 * j + 1), sum_pre1 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_0 t0 ht, sumK_6H_0 t0 ht, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_0 t0 ht j).2.1]
  rw [(nkq_6H_0_1 t0 ht j).1, (nkq_6H_0_1 t0 ht j).2.1, (nkq_6H_0_1 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_0_2 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 2 + 1) \ Ball e6H t0 (2 + 6 * j + 2)).ncard : ℤ) =
      1604 + 3984 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 2 + 1 = 2 + 6 * j + 1 + 2 from by ring]
  rw [sum_pre2 (Nm e6H t0) (2 + 6 * j + 1), sum_pre2 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_0 t0 ht, sumK_6H_0 t0 ht, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_0 t0 ht j).2.1, (nkq_6H_0_1 t0 ht j).1, (nkq_6H_0_1 t0 ht j).2.1]
  rw [(nkq_6H_0_2 t0 ht j).1, (nkq_6H_0_2 t0 ht j).2.1, (nkq_6H_0_2 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_0_3 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 3 + 1) \ Ball e6H t0 (2 + 6 * j + 3)).ncard : ℤ) =
      2324 + 4800 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 3 + 1 = 2 + 6 * j + 1 + 3 from by ring]
  rw [sum_pre3 (Nm e6H t0) (2 + 6 * j + 1), sum_pre3 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_0 t0 ht, sumK_6H_0 t0 ht, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_0 t0 ht j).2.1, (nkq_6H_0_1 t0 ht j).1, (nkq_6H_0_1 t0 ht j).2.1, (nkq_6H_0_2 t0 ht j).1, (nkq_6H_0_2 t0 ht j).2.1]
  rw [(nkq_6H_0_3 t0 ht j).1, (nkq_6H_0_3 t0 ht j).2.1, (nkq_6H_0_3 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_0_4 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 4 + 1) \ Ball e6H t0 (2 + 6 * j + 4)).ncard : ℤ) =
      3176 + 5616 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 4 + 1 = 2 + 6 * j + 1 + 4 from by ring]
  rw [sum_pre4 (Nm e6H t0) (2 + 6 * j + 1), sum_pre4 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_0 t0 ht, sumK_6H_0 t0 ht, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_0 t0 ht j).2.1, (nkq_6H_0_1 t0 ht j).1, (nkq_6H_0_1 t0 ht j).2.1, (nkq_6H_0_2 t0 ht j).1, (nkq_6H_0_2 t0 ht j).2.1, (nkq_6H_0_3 t0 ht j).1, (nkq_6H_0_3 t0 ht j).2.1]
  rw [(nkq_6H_0_4 t0 ht j).1, (nkq_6H_0_4 t0 ht j).2.1, (nkq_6H_0_4 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_0_5 (t0 : ℤ) (ht : t0 % 6 = 0) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 5 + 1) \ Ball e6H t0 (2 + 6 * j + 5)).ncard : ℤ) =
      4216 + 6480 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 5 + 1 = 2 + 6 * j + 1 + 5 from by ring]
  rw [sum_pre5 (Nm e6H t0) (2 + 6 * j + 1), sum_pre5 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_0 t0 ht, sumK_6H_0 t0 ht, (nkq_6H_0_0 t0 ht j).1, (nkq_6H_0_0 t0 ht j).2.1, (nkq_6H_0_1 t0 ht j).1, (nkq_6H_0_1 t0 ht j).2.1, (nkq_6H_0_2 t0 ht j).1, (nkq_6H_0_2 t0 ht j).2.1, (nkq_6H_0_3 t0 ht j).1, (nkq_6H_0_3 t0 ht j).2.1, (nkq_6H_0_4 t0 ht j).1, (nkq_6H_0_4 t0 ht j).2.1]
  rw [(nkq_6H_0_5 t0 ht j).1, (nkq_6H_0_5 t0 ht j).2.1, (nkq_6H_0_5 t0 ht j).2.2]
  push_cast; ring

/-! ### 6H, atoms of the layers `t0 ≡ 3 (mod 6)` -/

theorem arrive_6H_3 (t0 t : ℤ) (ht : t0 % 6 = 3) : arrive e6H t0 t = d0 c6H_01 (t0 - t) := by
  unfold arrive arriveC
  rw [ite_eq_right (by omega)]
  congr 1
  funext i
  simp only [isC, e6H, c6H_01, decide_eq_decide]
  omega

theorem cost_6H_3 (t0 t : ℤ) (ht : t0 % 6 = 3) : cost e6H t0 t = k0 c6H_01 (t0 - t) := by
  unfold cost costC
  rw [ite_eq_right (by omega)]
  congr 1
  funext i
  simp only [isC, e6H, c6H_01, decide_eq_decide]
  omega

theorem dats_6H_3_1 (t0 : ℤ) (ht : t0 % 6 = 3) :
    New e6H t0 (1) = ([t0 + 3, t0 + 1, t0 - 1, t0 - 2] : List ℤ).toFinset ∧
    ([t0 + 3, t0 + 1, t0 - 1, t0 - 2] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 3) = 2 ∧
    cost e6H t0 (t0 + 1) = 1 ∧
    cost e6H t0 (t0 - 1) = 2 ∧
    cost e6H t0 (t0 - 2) = 1 ∧
    (w e6H (t0 + 3) - w e6H t0 = 0 ∨ w e6H (t0 + 3) - w e6H t0 = -0) ∧
    (w e6H (t0 + 1) - w e6H t0 = 1 ∨ w e6H (t0 + 1) - w e6H t0 = -1) ∧
    (w e6H (t0 - 1) - w e6H t0 = 0 ∨ w e6H (t0 - 1) - w e6H t0 = -0) ∧
    (w e6H (t0 - 2) - w e6H t0 = 1 ∨ w e6H (t0 - 2) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 3)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 3)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 3)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 3)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 1)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 1)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 1)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 1)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 1)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 1)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 1)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 1)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 2)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 2)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 2)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 2)) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkqs_6H_3_1 (t0 : ℤ) (ht : t0 % 6 = 3) :
    Nm e6H t0 (1) = 4 ∧ Km e6H t0 (1) = 6 ∧
    Qm e6H t0 (1) = (-8) := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dats_6H_3_1 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_6H_3_2 (t0 : ℤ) (ht : t0 % 6 = 3) :
    New e6H t0 (2) = ([t0 + 5, t0 + 4, t0 + 2, t0 - 3, t0 - 4] : List ℤ).toFinset ∧
    ([t0 + 5, t0 + 4, t0 + 2, t0 - 3, t0 - 4] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 5) = 3 ∧
    cost e6H t0 (t0 + 4) = 4 ∧
    cost e6H t0 (t0 + 2) = 3 ∧
    cost e6H t0 (t0 - 3) = 3 ∧
    cost e6H t0 (t0 - 4) = 2 ∧
    (w e6H (t0 + 5) - w e6H t0 = 1 ∨ w e6H (t0 + 5) - w e6H t0 = -1) ∧
    (w e6H (t0 + 4) - w e6H t0 = 0 ∨ w e6H (t0 + 4) - w e6H t0 = -0) ∧
    (w e6H (t0 + 2) - w e6H t0 = 1 ∨ w e6H (t0 + 2) - w e6H t0 = -1) ∧
    (w e6H (t0 - 3) - w e6H t0 = 1 ∨ w e6H (t0 - 3) - w e6H t0 = -1) ∧
    (w e6H (t0 - 4) - w e6H t0 = 2 ∨ w e6H (t0 - 4) - w e6H t0 = -2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 5)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 5)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 5)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 5)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 4)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 4)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 4)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 4)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 2)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 2)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 2)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 2)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 3)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 3)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 3)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 3)) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 4)) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 4)) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 4)) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 4)) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkqs_6H_3_2 (t0 : ℤ) (ht : t0 % 6 = 3) :
    Nm e6H t0 (2) = 5 ∧ Km e6H t0 (2) = 15 ∧
    Qm e6H t0 (2) = 44 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_6H_3_2 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_3_0 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1) = ([t0 + 7 + 12 * (j : ℤ), t0 + 6 + 12 * (j : ℤ), t0 - 5 - 12 * (j : ℤ), t0 - 6 - 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 7 + 12 * (j : ℤ), t0 + 6 + 12 * (j : ℤ), t0 - 5 - 12 * (j : ℤ), t0 - 6 - 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 7 + 12 * (j : ℤ)) = 4 + 8 * j ∧
    cost e6H t0 (t0 + 6 + 12 * (j : ℤ)) = 5 + 8 * j ∧
    cost e6H t0 (t0 - 5 - 12 * (j : ℤ)) = 4 + 8 * j ∧
    cost e6H t0 (t0 - 6 - 12 * (j : ℤ)) = 5 + 8 * j ∧
    (w e6H (t0 + 7 + 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 + 7 + 12 * (j : ℤ)) - w e6H t0 = -2) ∧
    (w e6H (t0 + 6 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 6 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 5 - 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 - 5 - 12 * (j : ℤ)) - w e6H t0 = -2) ∧
    (w e6H (t0 - 6 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 6 - 12 * (j : ℤ)) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 7 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 7 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 7 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 7 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 6 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 6 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 6 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 6 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 5 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 5 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 5 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 5 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 6 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 6 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 6 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 6 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_3_0 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1) = 4 ∧ Km e6H t0 (2 + 6 * j + 1) = 18 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1) = 128 + 672 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_3_0 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_3_1 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 1) = ([t0 + 9 + 12 * (j : ℤ), t0 + 8 + 12 * (j : ℤ), t0 - 7 - 12 * (j : ℤ), t0 - 8 - 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 9 + 12 * (j : ℤ), t0 + 8 + 12 * (j : ℤ), t0 - 7 - 12 * (j : ℤ), t0 - 8 - 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 9 + 12 * (j : ℤ)) = 7 + 8 * j ∧
    cost e6H t0 (t0 + 8 + 12 * (j : ℤ)) = 6 + 8 * j ∧
    cost e6H t0 (t0 - 7 - 12 * (j : ℤ)) = 5 + 8 * j ∧
    cost e6H t0 (t0 - 8 - 12 * (j : ℤ)) = 6 + 8 * j ∧
    (w e6H (t0 + 9 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 9 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 8 + 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 + 8 + 12 * (j : ℤ)) - w e6H t0 = -2) ∧
    (w e6H (t0 - 7 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 7 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 8 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 8 - 12 * (j : ℤ)) - w e6H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 9 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 9 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 9 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 9 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 8 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 8 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 8 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 8 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 7 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 7 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 7 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 7 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 8 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 8 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 8 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 8 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_3_1 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 1) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 1) = 24 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 1) = 288 + 960 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_3_1 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_3_2 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 2) = ([t0 + 11 + 12 * (j : ℤ), t0 + 10 + 12 * (j : ℤ), t0 - 9 - 12 * (j : ℤ), t0 - 10 - 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 11 + 12 * (j : ℤ), t0 + 10 + 12 * (j : ℤ), t0 - 9 - 12 * (j : ℤ), t0 - 10 - 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 11 + 12 * (j : ℤ)) = 8 + 8 * j ∧
    cost e6H t0 (t0 + 10 + 12 * (j : ℤ)) = 7 + 8 * j ∧
    cost e6H t0 (t0 - 9 - 12 * (j : ℤ)) = 6 + 8 * j ∧
    cost e6H t0 (t0 - 10 - 12 * (j : ℤ)) = 7 + 8 * j ∧
    (w e6H (t0 + 11 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 11 + 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 + 10 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 10 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 9 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 9 - 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 - 10 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 10 - 12 * (j : ℤ)) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 11 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 11 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 11 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 11 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 10 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 10 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 10 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 10 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 9 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 9 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 9 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 9 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 10 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 10 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 10 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 10 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_3_2 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 2) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 2) = 28 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 2) = 424 + 1152 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_3_2 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_3_3 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 3) = ([t0 + 13 + 12 * (j : ℤ), t0 + 12 + 12 * (j : ℤ), t0 - 11 - 12 * (j : ℤ), t0 - 12 - 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 13 + 12 * (j : ℤ), t0 + 12 + 12 * (j : ℤ), t0 - 11 - 12 * (j : ℤ), t0 - 12 - 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 13 + 12 * (j : ℤ)) = 9 + 8 * j ∧
    cost e6H t0 (t0 + 12 + 12 * (j : ℤ)) = 8 + 8 * j ∧
    cost e6H t0 (t0 - 11 - 12 * (j : ℤ)) = 9 + 8 * j ∧
    cost e6H t0 (t0 - 12 - 12 * (j : ℤ)) = 8 + 8 * j ∧
    (w e6H (t0 + 13 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 13 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 12 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 12 + 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 - 11 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 11 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 12 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 12 - 12 * (j : ℤ)) - w e6H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 13 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 13 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 13 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 13 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 12 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 12 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 12 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 12 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 11 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 11 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 11 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 11 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 12 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 12 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 12 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 12 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_3_3 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 3) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 3) = 34 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 3) = 664 + 1440 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_3_3 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_3_4 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 4) = ([t0 + 15 + 12 * (j : ℤ), t0 + 14 + 12 * (j : ℤ), t0 - 13 - 12 * (j : ℤ), t0 - 14 - 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 15 + 12 * (j : ℤ), t0 + 14 + 12 * (j : ℤ), t0 - 13 - 12 * (j : ℤ), t0 - 14 - 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 15 + 12 * (j : ℤ)) = 10 + 8 * j ∧
    cost e6H t0 (t0 + 14 + 12 * (j : ℤ)) = 11 + 8 * j ∧
    cost e6H t0 (t0 - 13 - 12 * (j : ℤ)) = 10 + 8 * j ∧
    cost e6H t0 (t0 - 14 - 12 * (j : ℤ)) = 9 + 8 * j ∧
    (w e6H (t0 + 15 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 15 + 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 + 14 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 14 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 13 - 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 - 13 - 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 - 14 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 14 - 12 * (j : ℤ)) - w e6H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 15 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 15 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 15 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 15 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 14 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 14 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 14 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 14 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 13 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 13 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 13 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 13 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 14 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 14 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 14 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 14 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_3_4 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 4) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 4) = 40 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 4) = 964 + 1728 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_3_4 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_6H_3_5 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    New e6H t0 (2 + 6 * j + 1 + 5) = ([t0 + 17 + 12 * (j : ℤ), t0 + 16 + 12 * (j : ℤ), t0 - 15 - 12 * (j : ℤ), t0 - 16 - 12 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 17 + 12 * (j : ℤ), t0 + 16 + 12 * (j : ℤ), t0 - 15 - 12 * (j : ℤ), t0 - 16 - 12 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e6H t0 (t0 + 17 + 12 * (j : ℤ)) = 11 + 8 * j ∧
    cost e6H t0 (t0 + 16 + 12 * (j : ℤ)) = 12 + 8 * j ∧
    cost e6H t0 (t0 - 15 - 12 * (j : ℤ)) = 11 + 8 * j ∧
    cost e6H t0 (t0 - 16 - 12 * (j : ℤ)) = 10 + 8 * j ∧
    (w e6H (t0 + 17 + 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 + 17 + 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 + 16 + 12 * (j : ℤ)) - w e6H t0 = 0 ∨ w e6H (t0 + 16 + 12 * (j : ℤ)) - w e6H t0 = -0) ∧
    (w e6H (t0 - 15 - 12 * (j : ℤ)) - w e6H t0 = 1 ∨ w e6H (t0 - 15 - 12 * (j : ℤ)) - w e6H t0 = -1) ∧
    (w e6H (t0 - 16 - 12 * (j : ℤ)) - w e6H t0 = 2 ∨ w e6H (t0 - 16 - 12 * (j : ℤ)) - w e6H t0 = -2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_6H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c6H_01_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c6H_01_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 17 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 17 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 17 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 17 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 + 16 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 + 16 + 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 + 16 + 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 + 16 + 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 15 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 15 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 15 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 15 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_6H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c6H_01_y2 ((t0 - (t0 - 16 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_z2 (-((t0 - (t0 - 16 - 12 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c6H_01_z2 ((t0 - (t0 - 16 - 12 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c6H_01_y2 (-((t0 - (t0 - 16 - 12 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega
  · simp only [w_6H]
    split_ifs <;> omega

theorem nkq_6H_3_5 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    Nm e6H t0 (2 + 6 * j + 1 + 5) = 4 ∧ Km e6H t0 (2 + 6 * j + 1 + 5) = 44 + 32 * (j : ℤ) ∧
    Qm e6H t0 (2 + 6 * j + 1 + 5) = 1188 + 1920 * (j : ℤ) + 768 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_6H_3_5 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e6H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem sumN_6H_3 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    ∑ m ∈ range (2 + 6 * j + 1), Nm e6H t0 m = 10 + 24 * (j : ℤ) + 0 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Nm_zero, (nkqs_6H_3_1 t0 ht).1, (nkqs_6H_3_2 t0 ht).1]
  | succ j ih =>
    rw [show 2 + 6 * (j + 1) + 1 = 2 + 6 * j + 1 + 6 from by ring, sum_block6, ih, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_1 t0 ht j).1, (nkq_6H_3_2 t0 ht j).1, (nkq_6H_3_3 t0 ht j).1, (nkq_6H_3_4 t0 ht j).1, (nkq_6H_3_5 t0 ht j).1]
    push_cast; ring

theorem sumK_6H_3 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    ∑ m ∈ range (2 + 6 * j + 1), Km e6H t0 m = 21 + 92 * (j : ℤ) + 96 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Km_zero, (nkqs_6H_3_1 t0 ht).2.1, (nkqs_6H_3_2 t0 ht).2.1]
  | succ j ih =>
    rw [show 2 + 6 * (j + 1) + 1 = 2 + 6 * j + 1 + 6 from by ring, sum_block6, ih, (nkq_6H_3_0 t0 ht j).2.1, (nkq_6H_3_1 t0 ht j).2.1, (nkq_6H_3_2 t0 ht j).2.1, (nkq_6H_3_3 t0 ht j).2.1, (nkq_6H_3_4 t0 ht j).2.1, (nkq_6H_3_5 t0 ht j).2.1]
    push_cast; ring

theorem cnts_6H_3_0 (t0 : ℤ) (ht : t0 % 6 = 3) :
    4 * ((Ball e6H t0 (0 + 1) \ Ball e6H t0 0).ncard : ℤ) = 56 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_6H_3_1 t0 ht).1, (nkqs_6H_3_1 t0 ht).2.1, (nkqs_6H_3_1 t0 ht).2.2]

theorem cnts_6H_3_1 (t0 : ℤ) (ht : t0 % 6 = 3) :
    4 * ((Ball e6H t0 (1 + 1) \ Ball e6H t0 1).ncard : ℤ) = 232 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_6H_3_1 t0 ht).1, (nkqs_6H_3_1 t0 ht).2.1, (nkqs_6H_3_1 t0 ht).2.2, (nkqs_6H_3_2 t0 ht).1, (nkqs_6H_3_2 t0 ht).2.1, (nkqs_6H_3_2 t0 ht).2.2]

theorem cnt_6H_3_0 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 1) \ Ball e6H t0 (2 + 6 * j)).ncard : ℤ) =
      540 + 2304 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [sumN_6H_3 t0 ht, sumK_6H_3 t0 ht, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_0 t0 ht j).2.1, (nkq_6H_3_0 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_3_1 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 1 + 1) \ Ball e6H t0 (2 + 6 * j + 1)).ncard : ℤ) =
      988 + 3120 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 1 + 1 = 2 + 6 * j + 1 + 1 from by ring]
  rw [sum_pre1 (Nm e6H t0) (2 + 6 * j + 1), sum_pre1 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_3 t0 ht, sumK_6H_3 t0 ht, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_0 t0 ht j).2.1]
  rw [(nkq_6H_3_1 t0 ht j).1, (nkq_6H_3_1 t0 ht j).2.1, (nkq_6H_3_1 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_3_2 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 2 + 1) \ Ball e6H t0 (2 + 6 * j + 2)).ncard : ℤ) =
      1604 + 3984 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 2 + 1 = 2 + 6 * j + 1 + 2 from by ring]
  rw [sum_pre2 (Nm e6H t0) (2 + 6 * j + 1), sum_pre2 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_3 t0 ht, sumK_6H_3 t0 ht, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_0 t0 ht j).2.1, (nkq_6H_3_1 t0 ht j).1, (nkq_6H_3_1 t0 ht j).2.1]
  rw [(nkq_6H_3_2 t0 ht j).1, (nkq_6H_3_2 t0 ht j).2.1, (nkq_6H_3_2 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_3_3 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 3 + 1) \ Ball e6H t0 (2 + 6 * j + 3)).ncard : ℤ) =
      2324 + 4800 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 3 + 1 = 2 + 6 * j + 1 + 3 from by ring]
  rw [sum_pre3 (Nm e6H t0) (2 + 6 * j + 1), sum_pre3 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_3 t0 ht, sumK_6H_3 t0 ht, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_0 t0 ht j).2.1, (nkq_6H_3_1 t0 ht j).1, (nkq_6H_3_1 t0 ht j).2.1, (nkq_6H_3_2 t0 ht j).1, (nkq_6H_3_2 t0 ht j).2.1]
  rw [(nkq_6H_3_3 t0 ht j).1, (nkq_6H_3_3 t0 ht j).2.1, (nkq_6H_3_3 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_3_4 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 4 + 1) \ Ball e6H t0 (2 + 6 * j + 4)).ncard : ℤ) =
      3176 + 5616 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 4 + 1 = 2 + 6 * j + 1 + 4 from by ring]
  rw [sum_pre4 (Nm e6H t0) (2 + 6 * j + 1), sum_pre4 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_3 t0 ht, sumK_6H_3 t0 ht, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_0 t0 ht j).2.1, (nkq_6H_3_1 t0 ht j).1, (nkq_6H_3_1 t0 ht j).2.1, (nkq_6H_3_2 t0 ht j).1, (nkq_6H_3_2 t0 ht j).2.1, (nkq_6H_3_3 t0 ht j).1, (nkq_6H_3_3 t0 ht j).2.1]
  rw [(nkq_6H_3_4 t0 ht j).1, (nkq_6H_3_4 t0 ht j).2.1, (nkq_6H_3_4 t0 ht j).2.2]
  push_cast; ring

theorem cnt_6H_3_5 (t0 : ℤ) (ht : t0 % 6 = 3) (j : ℕ) :
    4 * ((Ball e6H t0 (2 + 6 * j + 5 + 1) \ Ball e6H t0 (2 + 6 * j + 5)).ncard : ℤ) =
      4216 + 6480 * (j : ℤ) + 2496 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 6 * j + 5 + 1 = 2 + 6 * j + 1 + 5 from by ring]
  rw [sum_pre5 (Nm e6H t0) (2 + 6 * j + 1), sum_pre5 (Km e6H t0) (2 + 6 * j + 1), sumN_6H_3 t0 ht, sumK_6H_3 t0 ht, (nkq_6H_3_0 t0 ht j).1, (nkq_6H_3_0 t0 ht j).2.1, (nkq_6H_3_1 t0 ht j).1, (nkq_6H_3_1 t0 ht j).2.1, (nkq_6H_3_2 t0 ht j).1, (nkq_6H_3_2 t0 ht j).2.1, (nkq_6H_3_3 t0 ht j).1, (nkq_6H_3_3 t0 ht j).2.1, (nkq_6H_3_4 t0 ht j).1, (nkq_6H_3_4 t0 ht j).2.1]
  rw [(nkq_6H_3_5 t0 ht j).1, (nkq_6H_3_5 t0 ht j).2.1, (nkq_6H_3_5 t0 ht j).2.2]
  push_cast; ring

/-- The closed form of the cell-contact sequence of 6H, lower atoms of the first c bilayer and upper atoms of the second, times 3: a quadratic in the distance `n` for each residue of `n` modulo 6. -/
def form_a6H (n : ℕ) : ℤ :=
    if n % 6 = 0 then 52 * (n : ℤ) ^ 2 + (-24) * (n : ℤ) + 15
    else if n % 6 = 1 then 52 * (n : ℤ) ^ 2 + (-26) * (n : ℤ) + 16
    else if n % 6 = 2 then 52 * (n : ℤ) ^ 2 + (-22) * (n : ℤ) + 10
    else if n % 6 = 3 then 52 * (n : ℤ) ^ 2 + (-24) * (n : ℤ) + 9
    else if n % 6 = 4 then 52 * (n : ℤ) ^ 2 + (-26) * (n : ℤ) + 13
    else 52 * (n : ℤ) ^ 2 + (-22) * (n : ℤ) + 13

theorem count_6H_0 (t0 : ℤ) (ht : t0 % 6 = 0) (n : ℕ) :
    3 * ((Ball e6H t0 (n + 1) \ Ball e6H t0 n).ncard : ℤ) = form_a6H (n + 1) := by
  rcases (show n = 0 ∨ n = 1 ∨ 2 ≤ n from by omega) with rfl | rfl | hB
  · have h := cnts_6H_0_0 t0 ht
    norm_num [form_a6H] at h ⊢
    linarith
  · have h := cnts_6H_0_1 t0 ht
    norm_num [form_a6H] at h ⊢
    linarith
  · obtain ⟨j, hj⟩ : ∃ j : ℕ, n = 2 + 6 * j ∨ n = 2 + 6 * j + 1 ∨ n = 2 + 6 * j + 2 ∨ n = 2 + 6 * j + 3 ∨ n = 2 + 6 * j + 4 ∨ n = 2 + 6 * j + 5 :=
      ⟨(n - 2) / 6, by omega⟩
    rcases hj with rfl | rfl | rfl | rfl | rfl | rfl
    · have h := cnt_6H_0_0 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_0_1 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_0_2 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_0_3 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_0_4 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_0_5 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)

theorem count_6H_3 (t0 : ℤ) (ht : t0 % 6 = 3) (n : ℕ) :
    3 * ((Ball e6H t0 (n + 1) \ Ball e6H t0 n).ncard : ℤ) = form_a6H (n + 1) := by
  rcases (show n = 0 ∨ n = 1 ∨ 2 ≤ n from by omega) with rfl | rfl | hB
  · have h := cnts_6H_3_0 t0 ht
    norm_num [form_a6H] at h ⊢
    linarith
  · have h := cnts_6H_3_1 t0 ht
    norm_num [form_a6H] at h ⊢
    linarith
  · obtain ⟨j, hj⟩ : ∃ j : ℕ, n = 2 + 6 * j ∨ n = 2 + 6 * j + 1 ∨ n = 2 + 6 * j + 2 ∨ n = 2 + 6 * j + 3 ∨ n = 2 + 6 * j + 4 ∨ n = 2 + 6 * j + 5 :=
      ⟨(n - 2) / 6, by omega⟩
    rcases hj with rfl | rfl | rfl | rfl | rfl | rfl
    · have h := cnt_6H_3_0 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_3_1 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_3_2 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_3_3 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_3_4 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_6H_3_5 t0 ht j
      unfold form_a6H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)

end CellContact
