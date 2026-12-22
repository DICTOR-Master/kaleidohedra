module

public import Mathlib
public import HaggSum
public import CellContact
public import CellContactLaw
public import CellContactClosed.Base

@[expose] public section

/-!
# The cell-contact sequences of 4H in closed form

The Hägg signs of 4H are `+ + − −` in turn (letters c, h). `count_4H_2`, `count_4H_3`: the atoms of the h bilayers;
`count_4H_0`, `count_4H_1`: the atoms of the c bilayers.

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

/-! ## 4H -/

/-- The Hägg signs of 4H. -/
def e4H : ℤ → Bool := fun k => decide ((k + 1) % 4 < 2)

theorem w_4H (t : ℤ) : w e4H t = (fun k : ℤ => if k % 4 = 0 then 0 else if k % 4 = 1 then 1 else if k % 4 = 2 then 0 else (-1)) (t / 2) := by
  unfold w
  refine hagg_unique e4H (fun k : ℤ => if k % 4 = 0 then 0 else if k % 4 = 1 then 1 else if k % 4 = 2 then 0 else (-1)) (by simp) (fun k => ?_) _
  simp only [sgn, e4H, decide_eq_true_eq]
  split_ifs <;> omega

/-- A word of 4H as it is read from a start: letter `i` is c when `i` is in the residues [1] modulo 2. -/
def c4H_1 : ℤ → Bool := fun i => decide (i % 2 = 1)

/-! The table of `c4H_1` going up: its first 9 rows (each from the one before by `next`), and the period. -/

theorem tblA_c4H_1_0 : runA c4H_1 0 = ⟨1, 1, 0, 0, 1, 2⟩ := rfl

theorem tblA_c4H_1_1 : runA c4H_1 1 = ⟨1, 2, 2, 3, 2, 3⟩ := by
  have h := tblA_c4H_1_0
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_2 : runA c4H_1 2 = ⟨2, 3, 3, 4, 4, 6⟩ := by
  have h := tblA_c4H_1_1
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_3 : runA c4H_1 3 = ⟨4, 6, 3, 5, 4, 7⟩ := by
  have h := tblA_c4H_1_2
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_4 : runA c4H_1 4 = ⟨4, 7, 4, 6, 5, 8⟩ := by
  have h := tblA_c4H_1_3
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_5 : runA c4H_1 5 = ⟨5, 8, 5, 9, 6, 9⟩ := by
  have h := tblA_c4H_1_4
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_6 : runA c4H_1 6 = ⟨6, 9, 6, 10, 7, 12⟩ := by
  have h := tblA_c4H_1_5
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_7 : runA c4H_1 7 = ⟨7, 12, 7, 11, 8, 13⟩ := by
  have h := tblA_c4H_1_6
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblA_c4H_1_8 : runA c4H_1 8 = ⟨8, 13, 8, 12, 9, 14⟩ := by
  have h := tblA_c4H_1_7
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem perA_c4H_1 (n : ℕ) (hn : 4 ≤ n) :
    runA c4H_1 n = shift (4 * ((n - 4) / 4)) (6 * ((n - 4) / 4)) (runA c4H_1 (4 + (n - 4) % 4)) := by
  have h1 := tblA_c4H_1_8
  have h0 := tblA_c4H_1_4
  unfold runA at h1 h0 ⊢
  refine run_periodic _ _ 4 4 4 6 (fun n _ => ?_) ?_ n hn
  · simp only [c4H_1, decide_eq_decide]
    omega
  · rw [show (4 : ℕ) + 4 = 8 from rfl, h1, h0]
    rfl

theorem fA_c4H_1_y1 (n : ℕ) :
    (n = 0 ∧ (runA c4H_1 n).y1 = 0) ∨
    (n = 1 ∧ (runA c4H_1 n).y1 = 2) ∨
    (n = 2 ∧ (runA c4H_1 n).y1 = 3) ∨
    (n = 3 ∧ (runA c4H_1 n).y1 = 3) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runA c4H_1 n).y1 = 4 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runA c4H_1 n).y1 = 5 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runA c4H_1 n).y1 = 6 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runA c4H_1 n).y1 = 7 + 4 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_1_0]; decide
    · rw [tblA_c4H_1_1]; decide
    · rw [tblA_c4H_1_2]; decide
    · rw [tblA_c4H_1_3]; decide
  · have hp := perA_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_1 (4 + 0) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 1) = ⟨5, 8, 5, 9, 6, 9⟩ from tblA_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 2) = ⟨6, 9, 6, 10, 7, 12⟩ from tblA_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 3) = ⟨7, 12, 7, 11, 8, 13⟩ from tblA_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c4H_1_y2 (n : ℕ) :
    (n = 0 ∧ (runA c4H_1 n).y2 = 0) ∨
    (n = 1 ∧ (runA c4H_1 n).y2 = 3) ∨
    (n = 2 ∧ (runA c4H_1 n).y2 = 4) ∨
    (n = 3 ∧ (runA c4H_1 n).y2 = 5) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runA c4H_1 n).y2 = 6 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runA c4H_1 n).y2 = 9 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runA c4H_1 n).y2 = 10 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runA c4H_1 n).y2 = 11 + 6 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_1_0]; decide
    · rw [tblA_c4H_1_1]; decide
    · rw [tblA_c4H_1_2]; decide
    · rw [tblA_c4H_1_3]; decide
  · have hp := perA_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_1 (4 + 0) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 1) = ⟨5, 8, 5, 9, 6, 9⟩ from tblA_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 2) = ⟨6, 9, 6, 10, 7, 12⟩ from tblA_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 3) = ⟨7, 12, 7, 11, 8, 13⟩ from tblA_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c4H_1_z1 (n : ℕ) :
    (n = 0 ∧ (runA c4H_1 n).z1 = 1) ∨
    (n = 1 ∧ (runA c4H_1 n).z1 = 2) ∨
    (n = 2 ∧ (runA c4H_1 n).z1 = 4) ∨
    (n = 3 ∧ (runA c4H_1 n).z1 = 4) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runA c4H_1 n).z1 = 5 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runA c4H_1 n).z1 = 6 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runA c4H_1 n).z1 = 7 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runA c4H_1 n).z1 = 8 + 4 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_1_0]; decide
    · rw [tblA_c4H_1_1]; decide
    · rw [tblA_c4H_1_2]; decide
    · rw [tblA_c4H_1_3]; decide
  · have hp := perA_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_1 (4 + 0) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 1) = ⟨5, 8, 5, 9, 6, 9⟩ from tblA_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 2) = ⟨6, 9, 6, 10, 7, 12⟩ from tblA_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 3) = ⟨7, 12, 7, 11, 8, 13⟩ from tblA_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c4H_1_z2 (n : ℕ) :
    (n = 0 ∧ (runA c4H_1 n).z2 = 2) ∨
    (n = 1 ∧ (runA c4H_1 n).z2 = 3) ∨
    (n = 2 ∧ (runA c4H_1 n).z2 = 6) ∨
    (n = 3 ∧ (runA c4H_1 n).z2 = 7) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runA c4H_1 n).z2 = 8 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runA c4H_1 n).z2 = 9 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runA c4H_1 n).z2 = 12 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runA c4H_1 n).z2 = 13 + 6 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_1_0]; decide
    · rw [tblA_c4H_1_1]; decide
    · rw [tblA_c4H_1_2]; decide
    · rw [tblA_c4H_1_3]; decide
  · have hp := perA_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_1 (4 + 0) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 1) = ⟨5, 8, 5, 9, 6, 9⟩ from tblA_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 2) = ⟨6, 9, 6, 10, 7, 12⟩ from tblA_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_1 (4 + 3) = ⟨7, 12, 7, 11, 8, 13⟩ from tblA_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

/-! The table of `c4H_1` going down: its first 9 rows (each from the one before by `next`), and the period. -/

theorem tblB_c4H_1_0 : runB c4H_1 0 = ⟨2, 3, 1, 2, 0, 0⟩ := rfl

theorem tblB_c4H_1_1 : runB c4H_1 1 = ⟨0, 0, 1, 1, 1, 1⟩ := by
  have h := tblB_c4H_1_0
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_2 : runB c4H_1 2 = ⟨1, 1, 2, 2, 3, 4⟩ := by
  have h := tblB_c4H_1_1
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_3 : runB c4H_1 3 = ⟨3, 4, 2, 3, 3, 5⟩ := by
  have h := tblB_c4H_1_2
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_4 : runB c4H_1 4 = ⟨3, 5, 3, 4, 4, 6⟩ := by
  have h := tblB_c4H_1_3
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_5 : runB c4H_1 5 = ⟨4, 6, 4, 7, 5, 7⟩ := by
  have h := tblB_c4H_1_4
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_6 : runB c4H_1 6 = ⟨5, 7, 5, 8, 6, 10⟩ := by
  have h := tblB_c4H_1_5
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_7 : runB c4H_1 7 = ⟨6, 10, 6, 9, 7, 11⟩ := by
  have h := tblB_c4H_1_6
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem tblB_c4H_1_8 : runB c4H_1 8 = ⟨7, 11, 7, 10, 8, 12⟩ := by
  have h := tblB_c4H_1_7
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_1]

theorem perB_c4H_1 (n : ℕ) (hn : 4 ≤ n) :
    runB c4H_1 n = shift (4 * ((n - 4) / 4)) (6 * ((n - 4) / 4)) (runB c4H_1 (4 + (n - 4) % 4)) := by
  have h1 := tblB_c4H_1_8
  have h0 := tblB_c4H_1_4
  unfold runB at h1 h0 ⊢
  refine run_periodic _ _ 4 4 4 6 (fun n _ => ?_) ?_ n hn
  · simp only [c4H_1, decide_eq_decide]
    omega
  · rw [show (4 : ℕ) + 4 = 8 from rfl, h1, h0]
    rfl

theorem fB_c4H_1_y1 (n : ℕ) :
    (n = 0 ∧ (runB c4H_1 n).y1 = 1) ∨
    (n = 1 ∧ (runB c4H_1 n).y1 = 1) ∨
    (n = 2 ∧ (runB c4H_1 n).y1 = 2) ∨
    (n = 3 ∧ (runB c4H_1 n).y1 = 2) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runB c4H_1 n).y1 = 3 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runB c4H_1 n).y1 = 4 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runB c4H_1 n).y1 = 5 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runB c4H_1 n).y1 = 6 + 4 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_1_0]; decide
    · rw [tblB_c4H_1_1]; decide
    · rw [tblB_c4H_1_2]; decide
    · rw [tblB_c4H_1_3]; decide
  · have hp := perB_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_1 (4 + 0) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 1) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 2) = ⟨5, 7, 5, 8, 6, 10⟩ from tblB_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 3) = ⟨6, 10, 6, 9, 7, 11⟩ from tblB_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c4H_1_y2 (n : ℕ) :
    (n = 0 ∧ (runB c4H_1 n).y2 = 2) ∨
    (n = 1 ∧ (runB c4H_1 n).y2 = 1) ∨
    (n = 2 ∧ (runB c4H_1 n).y2 = 2) ∨
    (n = 3 ∧ (runB c4H_1 n).y2 = 3) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runB c4H_1 n).y2 = 4 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runB c4H_1 n).y2 = 7 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runB c4H_1 n).y2 = 8 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runB c4H_1 n).y2 = 9 + 6 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_1_0]; decide
    · rw [tblB_c4H_1_1]; decide
    · rw [tblB_c4H_1_2]; decide
    · rw [tblB_c4H_1_3]; decide
  · have hp := perB_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_1 (4 + 0) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 1) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 2) = ⟨5, 7, 5, 8, 6, 10⟩ from tblB_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 3) = ⟨6, 10, 6, 9, 7, 11⟩ from tblB_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c4H_1_z1 (n : ℕ) :
    (n = 0 ∧ (runB c4H_1 n).z1 = 0) ∨
    (n = 1 ∧ (runB c4H_1 n).z1 = 1) ∨
    (n = 2 ∧ (runB c4H_1 n).z1 = 3) ∨
    (n = 3 ∧ (runB c4H_1 n).z1 = 3) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runB c4H_1 n).z1 = 4 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runB c4H_1 n).z1 = 5 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runB c4H_1 n).z1 = 6 + 4 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runB c4H_1 n).z1 = 7 + 4 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_1_0]; decide
    · rw [tblB_c4H_1_1]; decide
    · rw [tblB_c4H_1_2]; decide
    · rw [tblB_c4H_1_3]; decide
  · have hp := perB_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_1 (4 + 0) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 1) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 2) = ⟨5, 7, 5, 8, 6, 10⟩ from tblB_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 3) = ⟨6, 10, 6, 9, 7, 11⟩ from tblB_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c4H_1_z2 (n : ℕ) :
    (n = 0 ∧ (runB c4H_1 n).z2 = 0) ∨
    (n = 1 ∧ (runB c4H_1 n).z2 = 1) ∨
    (n = 2 ∧ (runB c4H_1 n).z2 = 4) ∨
    (n = 3 ∧ (runB c4H_1 n).z2 = 5) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 0 ∧ (runB c4H_1 n).z2 = 6 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 1 ∧ (runB c4H_1 n).z2 = 7 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 2 ∧ (runB c4H_1 n).z2 = 10 + 6 * ((n - 4) / 4)) ∨
    (4 ≤ n ∧ (n - 4) % 4 = 3 ∧ (runB c4H_1 n).z2 = 11 + 6 * ((n - 4) / 4)) := by
  rcases Nat.lt_or_ge n 4 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_1_0]; decide
    · rw [tblB_c4H_1_1]; decide
    · rw [tblB_c4H_1_2]; decide
    · rw [tblB_c4H_1_3]; decide
  · have hp := perB_c4H_1 n hn
    have hr := Nat.mod_lt (n - 4) (show 0 < 4 by norm_num)
    rcases (show (n - 4) % 4 = 0 ∨ (n - 4) % 4 = 1 ∨ (n - 4) % 4 = 2 ∨ (n - 4) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_1 (4 + 0) = ⟨3, 5, 3, 4, 4, 6⟩ from tblB_c4H_1_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 1) = ⟨4, 6, 4, 7, 5, 7⟩ from tblB_c4H_1_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 2) = ⟨5, 7, 5, 8, 6, 10⟩ from tblB_c4H_1_6] at hp
      iterate 6 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_1 (4 + 3) = ⟨6, 10, 6, 9, 7, 11⟩ from tblB_c4H_1_7] at hp
      iterate 7 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

/-! ### 4H, atoms of the layers `t0 ≡ 2 (mod 4)` -/

theorem arrive_4H_2 (t0 t : ℤ) (ht : t0 % 4 = 2) : arrive e4H t0 t = d0 c4H_1 (t - t0) := by
  unfold arrive arriveC
  rw [ite_eq_left (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_1, decide_eq_decide]
  omega

theorem cost_4H_2 (t0 t : ℤ) (ht : t0 % 4 = 2) : cost e4H t0 t = k0 c4H_1 (t - t0) := by
  unfold cost costC
  rw [ite_eq_left (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_1, decide_eq_decide]
  omega

theorem dats_4H_2_1 (t0 : ℤ) (ht : t0 % 4 = 2) :
    New e4H t0 (1) = ([t0 - 2, t0 - 1, t0 + 1] : List ℤ).toFinset ∧
    ([t0 - 2, t0 - 1, t0 + 1] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 2) = 1 ∧
    cost e4H t0 (t0 - 1) = 1 ∧
    cost e4H t0 (t0 + 1) = 2 ∧
    (w e4H (t0 - 2) - w e4H t0 = 1 ∨ w e4H (t0 - 2) - w e4H t0 = -1) ∧
    (w e4H (t0 - 1) - w e4H t0 = 1 ∨ w e4H (t0 - 1) - w e4H t0 = -1) ∧
    (w e4H (t0 + 1) - w e4H t0 = 0 ∨ w e4H (t0 + 1) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 2 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 2 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 1 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 1 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 1 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 1 - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_2_1 (t0 : ℤ) (ht : t0 % 4 = 2) :
    Nm e4H t0 (1) = 3 ∧ Km e4H t0 (1) = 4 ∧
    Qm e4H t0 (1) = (-8) := by
  obtain ⟨hN, hnd, c0, c1, c2, w0, w1, w2⟩ := dats_4H_2_1 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, sq_of w0, sq_of w1, sq_of w2] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_2_2 (t0 : ℤ) (ht : t0 % 4 = 2) :
    New e4H t0 (2) = ([t0 - 5, t0 - 3, t0 + 2, t0 + 3] : List ℤ).toFinset ∧
    ([t0 - 5, t0 - 3, t0 + 2, t0 + 3] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 5) = 3 ∧
    cost e4H t0 (t0 - 3) = 2 ∧
    cost e4H t0 (t0 + 2) = 3 ∧
    cost e4H t0 (t0 + 3) = 3 ∧
    (w e4H (t0 - 5) - w e4H t0 = 1 ∨ w e4H (t0 - 5) - w e4H t0 = -1) ∧
    (w e4H (t0 - 3) - w e4H t0 = 2 ∨ w e4H (t0 - 3) - w e4H t0 = -2) ∧
    (w e4H (t0 + 2) - w e4H t0 = 1 ∨ w e4H (t0 + 2) - w e4H t0 = -1) ∧
    (w e4H (t0 + 3) - w e4H t0 = 1 ∨ w e4H (t0 + 3) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 5 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 5 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 5 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 5 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 3 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 3 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 2 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 2 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 3 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 3 - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_2_2 (t0 : ℤ) (ht : t0 % 4 = 2) :
    Nm e4H t0 (2) = 4 ∧ Km e4H t0 (2) = 11 ∧
    Qm e4H t0 (2) = 20 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dats_4H_2_2 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_2_3 (t0 : ℤ) (ht : t0 % 4 = 2) :
    New e4H t0 (3) = ([t0 - 7, t0 - 6, t0 - 4, t0 + 4, t0 + 6] : List ℤ).toFinset ∧
    ([t0 - 7, t0 - 6, t0 - 4, t0 + 4, t0 + 6] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 7) = 4 ∧
    cost e4H t0 (t0 - 6) = 5 ∧
    cost e4H t0 (t0 - 4) = 4 ∧
    cost e4H t0 (t0 + 4) = 4 ∧
    cost e4H t0 (t0 + 6) = 5 ∧
    (w e4H (t0 - 7) - w e4H t0 = 0 ∨ w e4H (t0 - 7) - w e4H t0 = -0) ∧
    (w e4H (t0 - 6) - w e4H t0 = 1 ∨ w e4H (t0 - 6) - w e4H t0 = -1) ∧
    (w e4H (t0 - 4) - w e4H t0 = 2 ∨ w e4H (t0 - 4) - w e4H t0 = -2) ∧
    (w e4H (t0 + 4) - w e4H t0 = 2 ∨ w e4H (t0 + 4) - w e4H t0 = -2) ∧
    (w e4H (t0 + 6) - w e4H t0 = 1 ∨ w e4H (t0 + 6) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 7 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 7 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 7 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 7 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 6 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 6 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 6 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 6 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 4 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 4 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 4 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 4 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 6 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 6 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 6 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 6 - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_2_3 (t0 : ℤ) (ht : t0 % 4 = 2) :
    Nm e4H t0 (3) = 5 ∧ Km e4H t0 (3) = 22 ∧
    Qm e4H t0 (3) = 152 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_4H_2_3 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_2_4 (t0 : ℤ) (ht : t0 % 4 = 2) :
    New e4H t0 (4) = ([t0 - 9, t0 - 8, t0 + 5, t0 + 7, t0 + 8] : List ℤ).toFinset ∧
    ([t0 - 9, t0 - 8, t0 + 5, t0 + 7, t0 + 8] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 9) = 7 ∧
    cost e4H t0 (t0 - 8) = 6 ∧
    cost e4H t0 (t0 + 5) = 6 ∧
    cost e4H t0 (t0 + 7) = 7 ∧
    cost e4H t0 (t0 + 8) = 6 ∧
    (w e4H (t0 - 9) - w e4H t0 = 1 ∨ w e4H (t0 - 9) - w e4H t0 = -1) ∧
    (w e4H (t0 - 8) - w e4H t0 = 0 ∨ w e4H (t0 - 8) - w e4H t0 = -0) ∧
    (w e4H (t0 + 5) - w e4H t0 = 2 ∨ w e4H (t0 + 5) - w e4H t0 = -2) ∧
    (w e4H (t0 + 7) - w e4H t0 = 1 ∨ w e4H (t0 + 7) - w e4H t0 = -1) ∧
    (w e4H (t0 + 8) - w e4H t0 = 0 ∨ w e4H (t0 + 8) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 9 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 9 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 9 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 9 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 8 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 8 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 8 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 8 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 5 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 5 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 5 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 5 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 7 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 7 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 7 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 7 - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 8 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 8 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 8 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 8 - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_2_4 (t0 : ℤ) (ht : t0 % 4 = 2) :
    Nm e4H t0 (4) = 5 ∧ Km e4H t0 (4) = 32 ∧
    Qm e4H t0 (4) = 420 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_4H_2_4 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_2_0 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1) = ([t0 - 11 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ), t0 + 9 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 11 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ), t0 + 9 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 11 - 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 - 10 - 8 * (j : ℤ)) = 7 + 6 * j ∧
    cost e4H t0 (t0 + 9 + 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 + 10 + 8 * (j : ℤ)) = 9 + 6 * j ∧
    (w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = -2) ∧
    (w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 9 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 9 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 11 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 11 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 11 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 11 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 10 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 10 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 10 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 10 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 9 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 9 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 9 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 9 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 10 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 10 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 10 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 10 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_2_0 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1) = 4 ∧ Km e4H t0 (4 + 4 * j + 1) = 32 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1) = 576 + 1008 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_2_0 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_2_1 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1 + 1) = ([t0 - 13 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ), t0 + 11 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 13 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ), t0 + 11 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 13 - 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 - 12 - 8 * (j : ℤ)) = 10 + 6 * j ∧
    cost e4H t0 (t0 + 11 + 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 + 12 + 8 * (j : ℤ)) = 10 + 6 * j ∧
    (w e4H (t0 - 13 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 13 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = -2) ∧
    (w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = -2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 13 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 13 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 13 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 13 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 12 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 12 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 12 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 12 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 11 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 11 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 11 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 11 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 12 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 12 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 12 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 12 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_2_1 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1 + 1) = 4 ∧ Km e4H t0 (4 + 4 * j + 1 + 1) = 38 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1 + 1) = 848 + 1224 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_2_1 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_2_2 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1 + 2) = ([t0 - 15 - 8 * (j : ℤ), t0 - 14 - 8 * (j : ℤ), t0 + 13 + 8 * (j : ℤ), t0 + 14 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 15 - 8 * (j : ℤ), t0 - 14 - 8 * (j : ℤ), t0 + 13 + 8 * (j : ℤ), t0 + 14 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 15 - 8 * (j : ℤ)) = 10 + 6 * j ∧
    cost e4H t0 (t0 - 14 - 8 * (j : ℤ)) = 11 + 6 * j ∧
    cost e4H t0 (t0 + 13 + 8 * (j : ℤ)) = 12 + 6 * j ∧
    cost e4H t0 (t0 + 14 + 8 * (j : ℤ)) = 11 + 6 * j ∧
    (w e4H (t0 - 15 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 15 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 14 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 14 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 13 + 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 + 13 + 8 * (j : ℤ)) - w e4H t0 = -2) ∧
    (w e4H (t0 + 14 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 14 + 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 15 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 15 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 15 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 15 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 14 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 14 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 14 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 14 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 13 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 13 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 13 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 13 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 14 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 14 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 14 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 14 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_2_2 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1 + 2) = 4 ∧ Km e4H t0 (4 + 4 * j + 1 + 2) = 44 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1 + 2) = 1188 + 1440 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_2_2 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_2_3 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1 + 3) = ([t0 - 17 - 8 * (j : ℤ), t0 - 16 - 8 * (j : ℤ), t0 + 15 + 8 * (j : ℤ), t0 + 16 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 17 - 8 * (j : ℤ), t0 - 16 - 8 * (j : ℤ), t0 + 15 + 8 * (j : ℤ), t0 + 16 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 17 - 8 * (j : ℤ)) = 13 + 6 * j ∧
    cost e4H t0 (t0 - 16 - 8 * (j : ℤ)) = 12 + 6 * j ∧
    cost e4H t0 (t0 + 15 + 8 * (j : ℤ)) = 13 + 6 * j ∧
    cost e4H t0 (t0 + 16 + 8 * (j : ℤ)) = 12 + 6 * j ∧
    (w e4H (t0 - 17 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 17 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 16 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 16 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 15 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 15 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 16 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 16 + 8 * (j : ℤ)) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_2 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 17 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 17 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 17 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 17 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - 16 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - 16 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - 16 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - 16 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 15 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 15 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 15 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 15 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_2 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 + 16 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 + 16 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 + 16 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 + 16 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_2_3 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1 + 3) = 4 ∧ Km e4H t0 (4 + 4 * j + 1 + 3) = 50 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1 + 3) = 1576 + 1656 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_2_3 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem sumN_4H_2 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    ∑ m ∈ range (4 + 4 * j + 1), Nm e4H t0 m = 18 + 16 * (j : ℤ) + 0 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Nm_zero, (nkqs_4H_2_1 t0 ht).1, (nkqs_4H_2_2 t0 ht).1, (nkqs_4H_2_3 t0 ht).1, (nkqs_4H_2_4 t0 ht).1]
  | succ j ih =>
    rw [show 4 + 4 * (j + 1) + 1 = 4 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_2_0 t0 ht j).1, (nkq_4H_2_1 t0 ht j).1, (nkq_4H_2_2 t0 ht j).1, (nkq_4H_2_3 t0 ht j).1]
    push_cast; ring

theorem sumK_4H_2 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    ∑ m ∈ range (4 + 4 * j + 1), Km e4H t0 m = 69 + 116 * (j : ℤ) + 48 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Km_zero, (nkqs_4H_2_1 t0 ht).2.1, (nkqs_4H_2_2 t0 ht).2.1, (nkqs_4H_2_3 t0 ht).2.1, (nkqs_4H_2_4 t0 ht).2.1]
  | succ j ih =>
    rw [show 4 + 4 * (j + 1) + 1 = 4 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_2_0 t0 ht j).2.1, (nkq_4H_2_1 t0 ht j).2.1, (nkq_4H_2_2 t0 ht j).2.1, (nkq_4H_2_3 t0 ht j).2.1]
    push_cast; ring

theorem cnts_4H_2_0 (t0 : ℤ) (ht : t0 % 4 = 2) :
    4 * ((Ball e4H t0 (0 + 1) \ Ball e4H t0 0).ncard : ℤ) = 52 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_2_1 t0 ht).1, (nkqs_4H_2_1 t0 ht).2.1, (nkqs_4H_2_1 t0 ht).2.2]

theorem cnts_4H_2_1 (t0 : ℤ) (ht : t0 % 4 = 2) :
    4 * ((Ball e4H t0 (1 + 1) \ Ball e4H t0 1).ncard : ℤ) = 204 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_2_1 t0 ht).1, (nkqs_4H_2_1 t0 ht).2.1, (nkqs_4H_2_1 t0 ht).2.2, (nkqs_4H_2_2 t0 ht).1, (nkqs_4H_2_2 t0 ht).2.1, (nkqs_4H_2_2 t0 ht).2.2]

theorem cnts_4H_2_2 (t0 : ℤ) (ht : t0 % 4 = 2) :
    4 * ((Ball e4H t0 (2 + 1) \ Ball e4H t0 2).ncard : ℤ) = 496 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_2_1 t0 ht).1, (nkqs_4H_2_1 t0 ht).2.1, (nkqs_4H_2_1 t0 ht).2.2, (nkqs_4H_2_2 t0 ht).1, (nkqs_4H_2_2 t0 ht).2.1, (nkqs_4H_2_2 t0 ht).2.2, (nkqs_4H_2_3 t0 ht).1, (nkqs_4H_2_3 t0 ht).2.1, (nkqs_4H_2_3 t0 ht).2.2]

theorem cnts_4H_2_3 (t0 : ℤ) (ht : t0 % 4 = 2) :
    4 * ((Ball e4H t0 (3 + 1) \ Ball e4H t0 3).ncard : ℤ) = 908 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_2_1 t0 ht).1, (nkqs_4H_2_1 t0 ht).2.1, (nkqs_4H_2_1 t0 ht).2.2, (nkqs_4H_2_2 t0 ht).1, (nkqs_4H_2_2 t0 ht).2.1, (nkqs_4H_2_2 t0 ht).2.2, (nkqs_4H_2_3 t0 ht).1, (nkqs_4H_2_3 t0 ht).2.1, (nkqs_4H_2_3 t0 ht).2.2, (nkqs_4H_2_4 t0 ht).1, (nkqs_4H_2_4 t0 ht).2.1, (nkqs_4H_2_4 t0 ht).2.2]

theorem cnt_4H_2_0 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 1) \ Ball e4H t0 (4 + 4 * j)).ncard : ℤ) =
      1444 + 2400 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [sumN_4H_2 t0 ht, sumK_4H_2 t0 ht, (nkq_4H_2_0 t0 ht j).1, (nkq_4H_2_0 t0 ht j).2.1, (nkq_4H_2_0 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_2_1 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 1 + 1) \ Ball e4H t0 (4 + 4 * j + 1)).ncard : ℤ) =
      2100 + 2904 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 4 + 4 * j + 1 + 1 = 4 + 4 * j + 1 + 1 from by ring]
  rw [sum_pre1 (Nm e4H t0) (4 + 4 * j + 1), sum_pre1 (Km e4H t0) (4 + 4 * j + 1), sumN_4H_2 t0 ht, sumK_4H_2 t0 ht, (nkq_4H_2_0 t0 ht j).1, (nkq_4H_2_0 t0 ht j).2.1]
  rw [(nkq_4H_2_1 t0 ht j).1, (nkq_4H_2_1 t0 ht j).2.1, (nkq_4H_2_1 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_2_2 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 2 + 1) \ Ball e4H t0 (4 + 4 * j + 2)).ncard : ℤ) =
      2896 + 3408 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 4 + 4 * j + 2 + 1 = 4 + 4 * j + 1 + 2 from by ring]
  rw [sum_pre2 (Nm e4H t0) (4 + 4 * j + 1), sum_pre2 (Km e4H t0) (4 + 4 * j + 1), sumN_4H_2 t0 ht, sumK_4H_2 t0 ht, (nkq_4H_2_0 t0 ht j).1, (nkq_4H_2_0 t0 ht j).2.1, (nkq_4H_2_1 t0 ht j).1, (nkq_4H_2_1 t0 ht j).2.1]
  rw [(nkq_4H_2_2 t0 ht j).1, (nkq_4H_2_2 t0 ht j).2.1, (nkq_4H_2_2 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_2_3 (t0 : ℤ) (ht : t0 % 4 = 2) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 3 + 1) \ Ball e4H t0 (4 + 4 * j + 3)).ncard : ℤ) =
      3812 + 3912 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 4 + 4 * j + 3 + 1 = 4 + 4 * j + 1 + 3 from by ring]
  rw [sum_pre3 (Nm e4H t0) (4 + 4 * j + 1), sum_pre3 (Km e4H t0) (4 + 4 * j + 1), sumN_4H_2 t0 ht, sumK_4H_2 t0 ht, (nkq_4H_2_0 t0 ht j).1, (nkq_4H_2_0 t0 ht j).2.1, (nkq_4H_2_1 t0 ht j).1, (nkq_4H_2_1 t0 ht j).2.1, (nkq_4H_2_2 t0 ht j).1, (nkq_4H_2_2 t0 ht j).2.1]
  rw [(nkq_4H_2_3 t0 ht j).1, (nkq_4H_2_3 t0 ht j).2.1, (nkq_4H_2_3 t0 ht j).2.2]
  push_cast; ring

/-! ### 4H, atoms of the layers `t0 ≡ 3 (mod 4)` -/

theorem arrive_4H_3 (t0 t : ℤ) (ht : t0 % 4 = 3) : arrive e4H t0 t = d0 c4H_1 (t0 - t) := by
  unfold arrive arriveC
  rw [ite_eq_right (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_1, decide_eq_decide]
  omega

theorem cost_4H_3 (t0 t : ℤ) (ht : t0 % 4 = 3) : cost e4H t0 t = k0 c4H_1 (t0 - t) := by
  unfold cost costC
  rw [ite_eq_right (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_1, decide_eq_decide]
  omega

theorem dats_4H_3_1 (t0 : ℤ) (ht : t0 % 4 = 3) :
    New e4H t0 (1) = ([t0 + 2, t0 + 1, t0 - 1] : List ℤ).toFinset ∧
    ([t0 + 2, t0 + 1, t0 - 1] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 2) = 1 ∧
    cost e4H t0 (t0 + 1) = 1 ∧
    cost e4H t0 (t0 - 1) = 2 ∧
    (w e4H (t0 + 2) - w e4H t0 = 1 ∨ w e4H (t0 + 2) - w e4H t0 = -1) ∧
    (w e4H (t0 + 1) - w e4H t0 = 1 ∨ w e4H (t0 + 1) - w e4H t0 = -1) ∧
    (w e4H (t0 - 1) - w e4H t0 = 0 ∨ w e4H (t0 - 1) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 2)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 2)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 2)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 2)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 1)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 1)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 1)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 1)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 1)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 1)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 1)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 1)) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_3_1 (t0 : ℤ) (ht : t0 % 4 = 3) :
    Nm e4H t0 (1) = 3 ∧ Km e4H t0 (1) = 4 ∧
    Qm e4H t0 (1) = (-8) := by
  obtain ⟨hN, hnd, c0, c1, c2, w0, w1, w2⟩ := dats_4H_3_1 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, sq_of w0, sq_of w1, sq_of w2] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_3_2 (t0 : ℤ) (ht : t0 % 4 = 3) :
    New e4H t0 (2) = ([t0 + 5, t0 + 3, t0 - 2, t0 - 3] : List ℤ).toFinset ∧
    ([t0 + 5, t0 + 3, t0 - 2, t0 - 3] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 5) = 3 ∧
    cost e4H t0 (t0 + 3) = 2 ∧
    cost e4H t0 (t0 - 2) = 3 ∧
    cost e4H t0 (t0 - 3) = 3 ∧
    (w e4H (t0 + 5) - w e4H t0 = 1 ∨ w e4H (t0 + 5) - w e4H t0 = -1) ∧
    (w e4H (t0 + 3) - w e4H t0 = 2 ∨ w e4H (t0 + 3) - w e4H t0 = -2) ∧
    (w e4H (t0 - 2) - w e4H t0 = 1 ∨ w e4H (t0 - 2) - w e4H t0 = -1) ∧
    (w e4H (t0 - 3) - w e4H t0 = 1 ∨ w e4H (t0 - 3) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 5)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 5)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 5)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 5)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 3)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 3)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 3)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 3)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 2)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 2)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 2)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 2)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 3)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 3)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 3)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 3)) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_3_2 (t0 : ℤ) (ht : t0 % 4 = 3) :
    Nm e4H t0 (2) = 4 ∧ Km e4H t0 (2) = 11 ∧
    Qm e4H t0 (2) = 20 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dats_4H_3_2 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_3_3 (t0 : ℤ) (ht : t0 % 4 = 3) :
    New e4H t0 (3) = ([t0 + 7, t0 + 6, t0 + 4, t0 - 4, t0 - 6] : List ℤ).toFinset ∧
    ([t0 + 7, t0 + 6, t0 + 4, t0 - 4, t0 - 6] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 7) = 4 ∧
    cost e4H t0 (t0 + 6) = 5 ∧
    cost e4H t0 (t0 + 4) = 4 ∧
    cost e4H t0 (t0 - 4) = 4 ∧
    cost e4H t0 (t0 - 6) = 5 ∧
    (w e4H (t0 + 7) - w e4H t0 = 0 ∨ w e4H (t0 + 7) - w e4H t0 = -0) ∧
    (w e4H (t0 + 6) - w e4H t0 = 1 ∨ w e4H (t0 + 6) - w e4H t0 = -1) ∧
    (w e4H (t0 + 4) - w e4H t0 = 2 ∨ w e4H (t0 + 4) - w e4H t0 = -2) ∧
    (w e4H (t0 - 4) - w e4H t0 = 2 ∨ w e4H (t0 - 4) - w e4H t0 = -2) ∧
    (w e4H (t0 - 6) - w e4H t0 = 1 ∨ w e4H (t0 - 6) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 7)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 7)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 7)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 7)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 6)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 6)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 6)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 6)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 4)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 4)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 4)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 4)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 4)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 4)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 4)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 4)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 6)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 6)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 6)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 6)) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_3_3 (t0 : ℤ) (ht : t0 % 4 = 3) :
    Nm e4H t0 (3) = 5 ∧ Km e4H t0 (3) = 22 ∧
    Qm e4H t0 (3) = 152 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_4H_3_3 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_3_4 (t0 : ℤ) (ht : t0 % 4 = 3) :
    New e4H t0 (4) = ([t0 + 9, t0 + 8, t0 - 5, t0 - 7, t0 - 8] : List ℤ).toFinset ∧
    ([t0 + 9, t0 + 8, t0 - 5, t0 - 7, t0 - 8] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 9) = 7 ∧
    cost e4H t0 (t0 + 8) = 6 ∧
    cost e4H t0 (t0 - 5) = 6 ∧
    cost e4H t0 (t0 - 7) = 7 ∧
    cost e4H t0 (t0 - 8) = 6 ∧
    (w e4H (t0 + 9) - w e4H t0 = 1 ∨ w e4H (t0 + 9) - w e4H t0 = -1) ∧
    (w e4H (t0 + 8) - w e4H t0 = 0 ∨ w e4H (t0 + 8) - w e4H t0 = -0) ∧
    (w e4H (t0 - 5) - w e4H t0 = 2 ∨ w e4H (t0 - 5) - w e4H t0 = -2) ∧
    (w e4H (t0 - 7) - w e4H t0 = 1 ∨ w e4H (t0 - 7) - w e4H t0 = -1) ∧
    (w e4H (t0 - 8) - w e4H t0 = 0 ∨ w e4H (t0 - 8) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 9)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 9)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 9)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 9)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 8)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 8)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 8)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 8)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 5)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 5)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 5)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 5)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 7)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 7)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 7)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 7)) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 8)) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 8)) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 8)) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 8)) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_3_4 (t0 : ℤ) (ht : t0 % 4 = 3) :
    Nm e4H t0 (4) = 5 ∧ Km e4H t0 (4) = 32 ∧
    Qm e4H t0 (4) = 420 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_4H_3_4 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_3_0 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1) = ([t0 + 11 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ), t0 - 9 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 11 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ), t0 - 9 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 11 + 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 + 10 + 8 * (j : ℤ)) = 7 + 6 * j ∧
    cost e4H t0 (t0 - 9 - 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 - 10 - 8 * (j : ℤ)) = 9 + 6 * j ∧
    (w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = -2) ∧
    (w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 9 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 9 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_3_0 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1) = 4 ∧ Km e4H t0 (4 + 4 * j + 1) = 32 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1) = 576 + 1008 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_3_0 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_3_1 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1 + 1) = ([t0 + 13 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ), t0 - 11 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 13 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ), t0 - 11 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 13 + 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 + 12 + 8 * (j : ℤ)) = 10 + 6 * j ∧
    cost e4H t0 (t0 - 11 - 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 - 12 - 8 * (j : ℤ)) = 10 + 6 * j ∧
    (w e4H (t0 + 13 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 13 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = -2) ∧
    (w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = -2) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_3_1 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1 + 1) = 4 ∧ Km e4H t0 (4 + 4 * j + 1 + 1) = 38 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1 + 1) = 848 + 1224 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_3_1 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_3_2 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1 + 2) = ([t0 + 15 + 8 * (j : ℤ), t0 + 14 + 8 * (j : ℤ), t0 - 13 - 8 * (j : ℤ), t0 - 14 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 15 + 8 * (j : ℤ), t0 + 14 + 8 * (j : ℤ), t0 - 13 - 8 * (j : ℤ), t0 - 14 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 15 + 8 * (j : ℤ)) = 10 + 6 * j ∧
    cost e4H t0 (t0 + 14 + 8 * (j : ℤ)) = 11 + 6 * j ∧
    cost e4H t0 (t0 - 13 - 8 * (j : ℤ)) = 12 + 6 * j ∧
    cost e4H t0 (t0 - 14 - 8 * (j : ℤ)) = 11 + 6 * j ∧
    (w e4H (t0 + 15 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 15 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 14 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 14 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 13 - 8 * (j : ℤ)) - w e4H t0 = 2 ∨ w e4H (t0 - 13 - 8 * (j : ℤ)) - w e4H t0 = -2) ∧
    (w e4H (t0 - 14 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 14 - 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 15 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 15 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 15 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 15 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 14 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 14 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 14 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 14 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 13 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 13 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 13 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 13 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 14 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 14 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 14 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 14 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_3_2 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1 + 2) = 4 ∧ Km e4H t0 (4 + 4 * j + 1 + 2) = 44 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1 + 2) = 1188 + 1440 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_3_2 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_3_3 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    New e4H t0 (4 + 4 * j + 1 + 3) = ([t0 + 17 + 8 * (j : ℤ), t0 + 16 + 8 * (j : ℤ), t0 - 15 - 8 * (j : ℤ), t0 - 16 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 17 + 8 * (j : ℤ), t0 + 16 + 8 * (j : ℤ), t0 - 15 - 8 * (j : ℤ), t0 - 16 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 17 + 8 * (j : ℤ)) = 13 + 6 * j ∧
    cost e4H t0 (t0 + 16 + 8 * (j : ℤ)) = 12 + 6 * j ∧
    cost e4H t0 (t0 - 15 - 8 * (j : ℤ)) = 13 + 6 * j ∧
    cost e4H t0 (t0 - 16 - 8 * (j : ℤ)) = 12 + 6 * j ∧
    (w e4H (t0 + 17 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 17 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 16 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 16 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 15 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 15 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 16 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 16 - 8 * (j : ℤ)) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_3 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_1_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_1_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 17 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 17 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 17 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 17 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 + 16 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 + 16 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 + 16 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 + 16 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 15 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 15 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 15 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 15 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_3 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_1_y2 ((t0 - (t0 - 16 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_z2 (-((t0 - (t0 - 16 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_1_z2 ((t0 - (t0 - 16 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_1_y2 (-((t0 - (t0 - 16 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_3_3 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    Nm e4H t0 (4 + 4 * j + 1 + 3) = 4 ∧ Km e4H t0 (4 + 4 * j + 1 + 3) = 50 + 24 * (j : ℤ) ∧
    Qm e4H t0 (4 + 4 * j + 1 + 3) = 1576 + 1656 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_3_3 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem sumN_4H_3 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    ∑ m ∈ range (4 + 4 * j + 1), Nm e4H t0 m = 18 + 16 * (j : ℤ) + 0 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Nm_zero, (nkqs_4H_3_1 t0 ht).1, (nkqs_4H_3_2 t0 ht).1, (nkqs_4H_3_3 t0 ht).1, (nkqs_4H_3_4 t0 ht).1]
  | succ j ih =>
    rw [show 4 + 4 * (j + 1) + 1 = 4 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_3_0 t0 ht j).1, (nkq_4H_3_1 t0 ht j).1, (nkq_4H_3_2 t0 ht j).1, (nkq_4H_3_3 t0 ht j).1]
    push_cast; ring

theorem sumK_4H_3 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    ∑ m ∈ range (4 + 4 * j + 1), Km e4H t0 m = 69 + 116 * (j : ℤ) + 48 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Km_zero, (nkqs_4H_3_1 t0 ht).2.1, (nkqs_4H_3_2 t0 ht).2.1, (nkqs_4H_3_3 t0 ht).2.1, (nkqs_4H_3_4 t0 ht).2.1]
  | succ j ih =>
    rw [show 4 + 4 * (j + 1) + 1 = 4 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_3_0 t0 ht j).2.1, (nkq_4H_3_1 t0 ht j).2.1, (nkq_4H_3_2 t0 ht j).2.1, (nkq_4H_3_3 t0 ht j).2.1]
    push_cast; ring

theorem cnts_4H_3_0 (t0 : ℤ) (ht : t0 % 4 = 3) :
    4 * ((Ball e4H t0 (0 + 1) \ Ball e4H t0 0).ncard : ℤ) = 52 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_3_1 t0 ht).1, (nkqs_4H_3_1 t0 ht).2.1, (nkqs_4H_3_1 t0 ht).2.2]

theorem cnts_4H_3_1 (t0 : ℤ) (ht : t0 % 4 = 3) :
    4 * ((Ball e4H t0 (1 + 1) \ Ball e4H t0 1).ncard : ℤ) = 204 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_3_1 t0 ht).1, (nkqs_4H_3_1 t0 ht).2.1, (nkqs_4H_3_1 t0 ht).2.2, (nkqs_4H_3_2 t0 ht).1, (nkqs_4H_3_2 t0 ht).2.1, (nkqs_4H_3_2 t0 ht).2.2]

theorem cnts_4H_3_2 (t0 : ℤ) (ht : t0 % 4 = 3) :
    4 * ((Ball e4H t0 (2 + 1) \ Ball e4H t0 2).ncard : ℤ) = 496 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_3_1 t0 ht).1, (nkqs_4H_3_1 t0 ht).2.1, (nkqs_4H_3_1 t0 ht).2.2, (nkqs_4H_3_2 t0 ht).1, (nkqs_4H_3_2 t0 ht).2.1, (nkqs_4H_3_2 t0 ht).2.2, (nkqs_4H_3_3 t0 ht).1, (nkqs_4H_3_3 t0 ht).2.1, (nkqs_4H_3_3 t0 ht).2.2]

theorem cnts_4H_3_3 (t0 : ℤ) (ht : t0 % 4 = 3) :
    4 * ((Ball e4H t0 (3 + 1) \ Ball e4H t0 3).ncard : ℤ) = 908 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_3_1 t0 ht).1, (nkqs_4H_3_1 t0 ht).2.1, (nkqs_4H_3_1 t0 ht).2.2, (nkqs_4H_3_2 t0 ht).1, (nkqs_4H_3_2 t0 ht).2.1, (nkqs_4H_3_2 t0 ht).2.2, (nkqs_4H_3_3 t0 ht).1, (nkqs_4H_3_3 t0 ht).2.1, (nkqs_4H_3_3 t0 ht).2.2, (nkqs_4H_3_4 t0 ht).1, (nkqs_4H_3_4 t0 ht).2.1, (nkqs_4H_3_4 t0 ht).2.2]

theorem cnt_4H_3_0 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 1) \ Ball e4H t0 (4 + 4 * j)).ncard : ℤ) =
      1444 + 2400 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [sumN_4H_3 t0 ht, sumK_4H_3 t0 ht, (nkq_4H_3_0 t0 ht j).1, (nkq_4H_3_0 t0 ht j).2.1, (nkq_4H_3_0 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_3_1 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 1 + 1) \ Ball e4H t0 (4 + 4 * j + 1)).ncard : ℤ) =
      2100 + 2904 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 4 + 4 * j + 1 + 1 = 4 + 4 * j + 1 + 1 from by ring]
  rw [sum_pre1 (Nm e4H t0) (4 + 4 * j + 1), sum_pre1 (Km e4H t0) (4 + 4 * j + 1), sumN_4H_3 t0 ht, sumK_4H_3 t0 ht, (nkq_4H_3_0 t0 ht j).1, (nkq_4H_3_0 t0 ht j).2.1]
  rw [(nkq_4H_3_1 t0 ht j).1, (nkq_4H_3_1 t0 ht j).2.1, (nkq_4H_3_1 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_3_2 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 2 + 1) \ Ball e4H t0 (4 + 4 * j + 2)).ncard : ℤ) =
      2896 + 3408 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 4 + 4 * j + 2 + 1 = 4 + 4 * j + 1 + 2 from by ring]
  rw [sum_pre2 (Nm e4H t0) (4 + 4 * j + 1), sum_pre2 (Km e4H t0) (4 + 4 * j + 1), sumN_4H_3 t0 ht, sumK_4H_3 t0 ht, (nkq_4H_3_0 t0 ht j).1, (nkq_4H_3_0 t0 ht j).2.1, (nkq_4H_3_1 t0 ht j).1, (nkq_4H_3_1 t0 ht j).2.1]
  rw [(nkq_4H_3_2 t0 ht j).1, (nkq_4H_3_2 t0 ht j).2.1, (nkq_4H_3_2 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_3_3 (t0 : ℤ) (ht : t0 % 4 = 3) (j : ℕ) :
    4 * ((Ball e4H t0 (4 + 4 * j + 3 + 1) \ Ball e4H t0 (4 + 4 * j + 3)).ncard : ℤ) =
      3812 + 3912 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 4 + 4 * j + 3 + 1 = 4 + 4 * j + 1 + 3 from by ring]
  rw [sum_pre3 (Nm e4H t0) (4 + 4 * j + 1), sum_pre3 (Km e4H t0) (4 + 4 * j + 1), sumN_4H_3 t0 ht, sumK_4H_3 t0 ht, (nkq_4H_3_0 t0 ht j).1, (nkq_4H_3_0 t0 ht j).2.1, (nkq_4H_3_1 t0 ht j).1, (nkq_4H_3_1 t0 ht j).2.1, (nkq_4H_3_2 t0 ht j).1, (nkq_4H_3_2 t0 ht j).2.1]
  rw [(nkq_4H_3_3 t0 ht j).1, (nkq_4H_3_3 t0 ht j).2.1, (nkq_4H_3_3 t0 ht j).2.2]
  push_cast; ring

/-- The closed form of the cell-contact sequence of the atoms of the h bilayers of 4H, times 4: a quadratic in the distance `n` for each residue of `n` modulo 4. -/
def form_hex4H (n : ℕ) : ℤ :=
    if n % 4 = 0 then 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 20
    else if n % 4 = 1 then 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 19
    else if n % 4 = 2 then 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 12
    else 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 19

theorem count_4H_2 (t0 : ℤ) (ht : t0 % 4 = 2) (n : ℕ) :
    4 * ((Ball e4H t0 (n + 1) \ Ball e4H t0 n).ncard : ℤ) = form_hex4H (n + 1) := by
  rcases (show n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ 4 ≤ n from by omega) with rfl | rfl | rfl | rfl | hB
  · have h := cnts_4H_2_0 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · have h := cnts_4H_2_1 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · have h := cnts_4H_2_2 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · have h := cnts_4H_2_3 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · obtain ⟨j, hj⟩ : ∃ j : ℕ, n = 4 + 4 * j ∨ n = 4 + 4 * j + 1 ∨ n = 4 + 4 * j + 2 ∨ n = 4 + 4 * j + 3 :=
      ⟨(n - 4) / 4, by omega⟩
    rcases hj with rfl | rfl | rfl | rfl
    · have h := cnt_4H_2_0 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_2_1 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_2_2 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_2_3 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)

theorem count_4H_3 (t0 : ℤ) (ht : t0 % 4 = 3) (n : ℕ) :
    4 * ((Ball e4H t0 (n + 1) \ Ball e4H t0 n).ncard : ℤ) = form_hex4H (n + 1) := by
  rcases (show n = 0 ∨ n = 1 ∨ n = 2 ∨ n = 3 ∨ 4 ≤ n from by omega) with rfl | rfl | rfl | rfl | hB
  · have h := cnts_4H_3_0 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · have h := cnts_4H_3_1 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · have h := cnts_4H_3_2 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · have h := cnts_4H_3_3 t0 ht
    norm_num [form_hex4H] at h ⊢
    linarith
  · obtain ⟨j, hj⟩ : ∃ j : ℕ, n = 4 + 4 * j ∨ n = 4 + 4 * j + 1 ∨ n = 4 + 4 * j + 2 ∨ n = 4 + 4 * j + 3 :=
      ⟨(n - 4) / 4, by omega⟩
    rcases hj with rfl | rfl | rfl | rfl
    · have h := cnt_4H_3_0 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_3_1 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_3_2 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_3_3 t0 ht j
      unfold form_hex4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)

/-- A word of 4H as it is read from a start: letter `i` is c when `i` is in the residues [0] modulo 2. -/
def c4H_0 : ℤ → Bool := fun i => decide (i % 2 = 0)

/-! The table of `c4H_0` going up: its first 8 rows (each from the one before by `next`), and the period. -/

theorem tblA_c4H_0_0 : runA c4H_0 0 = ⟨1, 1, 0, 0, 1, 2⟩ := rfl

theorem tblA_c4H_0_1 : runA c4H_0 1 = ⟨1, 2, 1, 1, 2, 3⟩ := by
  have h := tblA_c4H_0_0
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblA_c4H_0_2 : runA c4H_0 2 = ⟨2, 3, 2, 4, 3, 4⟩ := by
  have h := tblA_c4H_0_1
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblA_c4H_0_3 : runA c4H_0 3 = ⟨3, 4, 3, 5, 4, 7⟩ := by
  have h := tblA_c4H_0_2
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblA_c4H_0_4 : runA c4H_0 4 = ⟨4, 7, 4, 6, 5, 8⟩ := by
  have h := tblA_c4H_0_3
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblA_c4H_0_5 : runA c4H_0 5 = ⟨5, 8, 5, 7, 6, 9⟩ := by
  have h := tblA_c4H_0_4
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblA_c4H_0_6 : runA c4H_0 6 = ⟨6, 9, 6, 10, 7, 10⟩ := by
  have h := tblA_c4H_0_5
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblA_c4H_0_7 : runA c4H_0 7 = ⟨7, 10, 7, 11, 8, 13⟩ := by
  have h := tblA_c4H_0_6
  unfold runA at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem perA_c4H_0 (n : ℕ) (hn : 3 ≤ n) :
    runA c4H_0 n = shift (4 * ((n - 3) / 4)) (6 * ((n - 3) / 4)) (runA c4H_0 (3 + (n - 3) % 4)) := by
  have h1 := tblA_c4H_0_7
  have h0 := tblA_c4H_0_3
  unfold runA at h1 h0 ⊢
  refine run_periodic _ _ 3 4 4 6 (fun n _ => ?_) ?_ n hn
  · simp only [c4H_0, decide_eq_decide]
    omega
  · rw [show (3 : ℕ) + 4 = 7 from rfl, h1, h0]
    rfl

theorem fA_c4H_0_y1 (n : ℕ) :
    (n = 0 ∧ (runA c4H_0 n).y1 = 0) ∨
    (n = 1 ∧ (runA c4H_0 n).y1 = 1) ∨
    (n = 2 ∧ (runA c4H_0 n).y1 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runA c4H_0 n).y1 = 3 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runA c4H_0 n).y1 = 4 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runA c4H_0 n).y1 = 5 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runA c4H_0 n).y1 = 6 + 4 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_0_0]; decide
    · rw [tblA_c4H_0_1]; decide
    · rw [tblA_c4H_0_2]; decide
  · have hp := perA_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_0 (3 + 0) = ⟨3, 4, 3, 5, 4, 7⟩ from tblA_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 1) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 2) = ⟨5, 8, 5, 7, 6, 9⟩ from tblA_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 3) = ⟨6, 9, 6, 10, 7, 10⟩ from tblA_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c4H_0_y2 (n : ℕ) :
    (n = 0 ∧ (runA c4H_0 n).y2 = 0) ∨
    (n = 1 ∧ (runA c4H_0 n).y2 = 1) ∨
    (n = 2 ∧ (runA c4H_0 n).y2 = 4) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runA c4H_0 n).y2 = 5 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runA c4H_0 n).y2 = 6 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runA c4H_0 n).y2 = 7 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runA c4H_0 n).y2 = 10 + 6 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_0_0]; decide
    · rw [tblA_c4H_0_1]; decide
    · rw [tblA_c4H_0_2]; decide
  · have hp := perA_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_0 (3 + 0) = ⟨3, 4, 3, 5, 4, 7⟩ from tblA_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 1) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 2) = ⟨5, 8, 5, 7, 6, 9⟩ from tblA_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 3) = ⟨6, 9, 6, 10, 7, 10⟩ from tblA_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c4H_0_z1 (n : ℕ) :
    (n = 0 ∧ (runA c4H_0 n).z1 = 1) ∨
    (n = 1 ∧ (runA c4H_0 n).z1 = 2) ∨
    (n = 2 ∧ (runA c4H_0 n).z1 = 3) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runA c4H_0 n).z1 = 4 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runA c4H_0 n).z1 = 5 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runA c4H_0 n).z1 = 6 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runA c4H_0 n).z1 = 7 + 4 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_0_0]; decide
    · rw [tblA_c4H_0_1]; decide
    · rw [tblA_c4H_0_2]; decide
  · have hp := perA_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_0 (3 + 0) = ⟨3, 4, 3, 5, 4, 7⟩ from tblA_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 1) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 2) = ⟨5, 8, 5, 7, 6, 9⟩ from tblA_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 3) = ⟨6, 9, 6, 10, 7, 10⟩ from tblA_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fA_c4H_0_z2 (n : ℕ) :
    (n = 0 ∧ (runA c4H_0 n).z2 = 2) ∨
    (n = 1 ∧ (runA c4H_0 n).z2 = 3) ∨
    (n = 2 ∧ (runA c4H_0 n).z2 = 4) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runA c4H_0 n).z2 = 7 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runA c4H_0 n).z2 = 8 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runA c4H_0 n).z2 = 9 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runA c4H_0 n).z2 = 10 + 6 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblA_c4H_0_0]; decide
    · rw [tblA_c4H_0_1]; decide
    · rw [tblA_c4H_0_2]; decide
  · have hp := perA_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runA c4H_0 (3 + 0) = ⟨3, 4, 3, 5, 4, 7⟩ from tblA_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 1) = ⟨4, 7, 4, 6, 5, 8⟩ from tblA_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 2) = ⟨5, 8, 5, 7, 6, 9⟩ from tblA_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runA c4H_0 (3 + 3) = ⟨6, 9, 6, 10, 7, 10⟩ from tblA_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

/-! The table of `c4H_0` going down: its first 8 rows (each from the one before by `next`), and the period. -/

theorem tblB_c4H_0_0 : runB c4H_0 0 = ⟨1, 1, 1, 2, 0, 0⟩ := rfl

theorem tblB_c4H_0_1 : runB c4H_0 1 = ⟨0, 0, 1, 1, 2, 3⟩ := by
  have h := tblB_c4H_0_0
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblB_c4H_0_2 : runB c4H_0 2 = ⟨2, 3, 1, 2, 2, 4⟩ := by
  have h := tblB_c4H_0_1
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblB_c4H_0_3 : runB c4H_0 3 = ⟨2, 4, 2, 3, 3, 5⟩ := by
  have h := tblB_c4H_0_2
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblB_c4H_0_4 : runB c4H_0 4 = ⟨3, 5, 3, 6, 4, 6⟩ := by
  have h := tblB_c4H_0_3
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblB_c4H_0_5 : runB c4H_0 5 = ⟨4, 6, 4, 7, 5, 9⟩ := by
  have h := tblB_c4H_0_4
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblB_c4H_0_6 : runB c4H_0 6 = ⟨5, 9, 5, 8, 6, 10⟩ := by
  have h := tblB_c4H_0_5
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem tblB_c4H_0_7 : runB c4H_0 7 = ⟨6, 10, 6, 9, 7, 11⟩ := by
  have h := tblB_c4H_0_6
  unfold runB at h ⊢
  rw [run_succ, h]
  first | rfl | simp [next, nL1, nL2, nU1, nU2, c4H_0]

theorem perB_c4H_0 (n : ℕ) (hn : 3 ≤ n) :
    runB c4H_0 n = shift (4 * ((n - 3) / 4)) (6 * ((n - 3) / 4)) (runB c4H_0 (3 + (n - 3) % 4)) := by
  have h1 := tblB_c4H_0_7
  have h0 := tblB_c4H_0_3
  unfold runB at h1 h0 ⊢
  refine run_periodic _ _ 3 4 4 6 (fun n _ => ?_) ?_ n hn
  · simp only [c4H_0, decide_eq_decide]
    omega
  · rw [show (3 : ℕ) + 4 = 7 from rfl, h1, h0]
    rfl

theorem fB_c4H_0_y1 (n : ℕ) :
    (n = 0 ∧ (runB c4H_0 n).y1 = 1) ∨
    (n = 1 ∧ (runB c4H_0 n).y1 = 1) ∨
    (n = 2 ∧ (runB c4H_0 n).y1 = 1) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runB c4H_0 n).y1 = 2 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runB c4H_0 n).y1 = 3 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runB c4H_0 n).y1 = 4 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runB c4H_0 n).y1 = 5 + 4 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_0_0]; decide
    · rw [tblB_c4H_0_1]; decide
    · rw [tblB_c4H_0_2]; decide
  · have hp := perB_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_0 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 1) = ⟨3, 5, 3, 6, 4, 6⟩ from tblB_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 2) = ⟨4, 6, 4, 7, 5, 9⟩ from tblB_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 3) = ⟨5, 9, 5, 8, 6, 10⟩ from tblB_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c4H_0_y2 (n : ℕ) :
    (n = 0 ∧ (runB c4H_0 n).y2 = 2) ∨
    (n = 1 ∧ (runB c4H_0 n).y2 = 1) ∨
    (n = 2 ∧ (runB c4H_0 n).y2 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runB c4H_0 n).y2 = 3 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runB c4H_0 n).y2 = 6 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runB c4H_0 n).y2 = 7 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runB c4H_0 n).y2 = 8 + 6 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_0_0]; decide
    · rw [tblB_c4H_0_1]; decide
    · rw [tblB_c4H_0_2]; decide
  · have hp := perB_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_0 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 1) = ⟨3, 5, 3, 6, 4, 6⟩ from tblB_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 2) = ⟨4, 6, 4, 7, 5, 9⟩ from tblB_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 3) = ⟨5, 9, 5, 8, 6, 10⟩ from tblB_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c4H_0_z1 (n : ℕ) :
    (n = 0 ∧ (runB c4H_0 n).z1 = 0) ∨
    (n = 1 ∧ (runB c4H_0 n).z1 = 2) ∨
    (n = 2 ∧ (runB c4H_0 n).z1 = 2) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runB c4H_0 n).z1 = 3 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runB c4H_0 n).z1 = 4 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runB c4H_0 n).z1 = 5 + 4 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runB c4H_0 n).z1 = 6 + 4 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_0_0]; decide
    · rw [tblB_c4H_0_1]; decide
    · rw [tblB_c4H_0_2]; decide
  · have hp := perB_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_0 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 1) = ⟨3, 5, 3, 6, 4, 6⟩ from tblB_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 2) = ⟨4, 6, 4, 7, 5, 9⟩ from tblB_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 3) = ⟨5, 9, 5, 8, 6, 10⟩ from tblB_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

theorem fB_c4H_0_z2 (n : ℕ) :
    (n = 0 ∧ (runB c4H_0 n).z2 = 0) ∨
    (n = 1 ∧ (runB c4H_0 n).z2 = 3) ∨
    (n = 2 ∧ (runB c4H_0 n).z2 = 4) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 0 ∧ (runB c4H_0 n).z2 = 5 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 1 ∧ (runB c4H_0 n).z2 = 6 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 2 ∧ (runB c4H_0 n).z2 = 9 + 6 * ((n - 3) / 4)) ∨
    (3 ≤ n ∧ (n - 3) % 4 = 3 ∧ (runB c4H_0 n).z2 = 10 + 6 * ((n - 3) / 4)) := by
  rcases Nat.lt_or_ge n 3 with hn | hn
  · interval_cases n
    · rw [tblB_c4H_0_0]; decide
    · rw [tblB_c4H_0_1]; decide
    · rw [tblB_c4H_0_2]; decide
  · have hp := perB_c4H_0 n hn
    have hr := Nat.mod_lt (n - 3) (show 0 < 4 by norm_num)
    rcases (show (n - 3) % 4 = 0 ∨ (n - 3) % 4 = 1 ∨ (n - 3) % 4 = 2 ∨ (n - 3) % 4 = 3 from by omega) with hr | hr | hr | hr
    · rw [hr, show runB c4H_0 (3 + 0) = ⟨2, 4, 2, 3, 3, 5⟩ from tblB_c4H_0_3] at hp
      iterate 3 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 1) = ⟨3, 5, 3, 6, 4, 6⟩ from tblB_c4H_0_4] at hp
      iterate 4 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 2) = ⟨4, 6, 4, 7, 5, 9⟩ from tblB_c4H_0_5] at hp
      iterate 5 right
      left
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩
    · rw [hr, show runB c4H_0 (3 + 3) = ⟨5, 9, 5, 8, 6, 10⟩ from tblB_c4H_0_6] at hp
      iterate 6 right
      exact ⟨hn, hr, by rw [hp]; first | rfl | done⟩

/-! ### 4H, atoms of the layers `t0 ≡ 0 (mod 4)` -/

theorem arrive_4H_0 (t0 t : ℤ) (ht : t0 % 4 = 0) : arrive e4H t0 t = d0 c4H_0 (t - t0) := by
  unfold arrive arriveC
  rw [ite_eq_left (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_0, decide_eq_decide]
  omega

theorem cost_4H_0 (t0 t : ℤ) (ht : t0 % 4 = 0) : cost e4H t0 t = k0 c4H_0 (t - t0) := by
  unfold cost costC
  rw [ite_eq_left (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_0, decide_eq_decide]
  omega

theorem dats_4H_0_1 (t0 : ℤ) (ht : t0 % 4 = 0) :
    New e4H t0 (1) = ([t0 - 3, t0 - 1, t0 + 1, t0 + 2] : List ℤ).toFinset ∧
    ([t0 - 3, t0 - 1, t0 + 1, t0 + 2] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 3) = 2 ∧
    cost e4H t0 (t0 - 1) = 1 ∧
    cost e4H t0 (t0 + 1) = 2 ∧
    cost e4H t0 (t0 + 2) = 1 ∧
    (w e4H (t0 - 3) - w e4H t0 = 0 ∨ w e4H (t0 - 3) - w e4H t0 = -0) ∧
    (w e4H (t0 - 1) - w e4H t0 = 1 ∨ w e4H (t0 - 1) - w e4H t0 = -1) ∧
    (w e4H (t0 + 1) - w e4H t0 = 0 ∨ w e4H (t0 + 1) - w e4H t0 = -0) ∧
    (w e4H (t0 + 2) - w e4H t0 = 1 ∨ w e4H (t0 + 2) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 3 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 3 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 1 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 1 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 1 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 1 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 1 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 2 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 2 - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_0_1 (t0 : ℤ) (ht : t0 % 4 = 0) :
    Nm e4H t0 (1) = 4 ∧ Km e4H t0 (1) = 6 ∧
    Qm e4H t0 (1) = (-8) := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dats_4H_0_1 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_0_2 (t0 : ℤ) (ht : t0 % 4 = 0) :
    New e4H t0 (2) = ([t0 - 5, t0 - 4, t0 - 2, t0 + 3, t0 + 4] : List ℤ).toFinset ∧
    ([t0 - 5, t0 - 4, t0 - 2, t0 + 3, t0 + 4] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 5) = 3 ∧
    cost e4H t0 (t0 - 4) = 4 ∧
    cost e4H t0 (t0 - 2) = 3 ∧
    cost e4H t0 (t0 + 3) = 3 ∧
    cost e4H t0 (t0 + 4) = 4 ∧
    (w e4H (t0 - 5) - w e4H t0 = 1 ∨ w e4H (t0 - 5) - w e4H t0 = -1) ∧
    (w e4H (t0 - 4) - w e4H t0 = 0 ∨ w e4H (t0 - 4) - w e4H t0 = -0) ∧
    (w e4H (t0 - 2) - w e4H t0 = 1 ∨ w e4H (t0 - 2) - w e4H t0 = -1) ∧
    (w e4H (t0 + 3) - w e4H t0 = 1 ∨ w e4H (t0 + 3) - w e4H t0 = -1) ∧
    (w e4H (t0 + 4) - w e4H t0 = 0 ∨ w e4H (t0 + 4) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 5 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 5 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 5 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 5 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 4 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 4 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 2 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 2 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 2 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 3 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 3 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 3 - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 4 - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 4 - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 4 - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_0_2 (t0 : ℤ) (ht : t0 % 4 = 0) :
    Nm e4H t0 (2) = 5 ∧ Km e4H t0 (2) = 17 ∧
    Qm e4H t0 (2) = 72 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_4H_0_2 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_0_0 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1) = ([t0 - 7 - 8 * (j : ℤ), t0 - 6 - 8 * (j : ℤ), t0 + 5 + 8 * (j : ℤ), t0 + 6 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 7 - 8 * (j : ℤ), t0 - 6 - 8 * (j : ℤ), t0 + 5 + 8 * (j : ℤ), t0 + 6 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 7 - 8 * (j : ℤ)) = 6 + 6 * j ∧
    cost e4H t0 (t0 - 6 - 8 * (j : ℤ)) = 5 + 6 * j ∧
    cost e4H t0 (t0 + 5 + 8 * (j : ℤ)) = 4 + 6 * j ∧
    cost e4H t0 (t0 + 6 + 8 * (j : ℤ)) = 5 + 6 * j ∧
    (w e4H (t0 - 7 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 7 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 6 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 6 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 5 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 5 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 6 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 6 + 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 7 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 7 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 7 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 7 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 6 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 6 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 6 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 6 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 5 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 5 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 5 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 5 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 6 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 6 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 6 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 6 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_0_0 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1) = 4 ∧ Km e4H t0 (2 + 4 * j + 1) = 20 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1) = 184 + 576 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_0_0 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_0_1 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1 + 1) = ([t0 - 9 - 8 * (j : ℤ), t0 - 8 - 8 * (j : ℤ), t0 + 7 + 8 * (j : ℤ), t0 + 8 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 9 - 8 * (j : ℤ), t0 - 8 - 8 * (j : ℤ), t0 + 7 + 8 * (j : ℤ), t0 + 8 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 9 - 8 * (j : ℤ)) = 7 + 6 * j ∧
    cost e4H t0 (t0 - 8 - 8 * (j : ℤ)) = 6 + 6 * j ∧
    cost e4H t0 (t0 + 7 + 8 * (j : ℤ)) = 7 + 6 * j ∧
    cost e4H t0 (t0 + 8 + 8 * (j : ℤ)) = 6 + 6 * j ∧
    (w e4H (t0 - 9 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 9 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 8 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 8 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 7 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 7 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 8 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 8 + 8 * (j : ℤ)) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 9 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 9 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 9 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 9 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 8 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 8 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 8 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 8 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 7 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 7 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 7 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 7 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 8 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 8 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 8 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 8 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_0_1 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1 + 1) = 4 ∧ Km e4H t0 (2 + 4 * j + 1 + 1) = 26 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1 + 1) = 352 + 792 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_0_1 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_0_2 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1 + 2) = ([t0 - 11 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ), t0 + 9 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 11 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ), t0 + 9 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 11 - 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 - 10 - 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 + 9 + 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 + 10 + 8 * (j : ℤ)) = 7 + 6 * j ∧
    (w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 9 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 9 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 11 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 11 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 11 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 11 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 10 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 10 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 10 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 10 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 9 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 9 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 9 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 9 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 10 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 10 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 10 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 10 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_0_2 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1 + 2) = 4 ∧ Km e4H t0 (2 + 4 * j + 1 + 2) = 32 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1 + 2) = 580 + 1008 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_0_2 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_0_3 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1 + 3) = ([t0 - 13 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ), t0 + 11 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 - 13 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ), t0 + 11 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 - 13 - 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 - 12 - 8 * (j : ℤ)) = 10 + 6 * j ∧
    cost e4H t0 (t0 + 11 + 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 + 12 + 8 * (j : ℤ)) = 10 + 6 * j ∧
    (w e4H (t0 - 13 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 13 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_0 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t - t0) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 13 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 13 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 13 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 13 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - 12 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - 12 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - 12 - 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - 12 - 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 11 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 11 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 11 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 11 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · rw [cost_4H_0 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 + 12 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 + 12 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 + 12 + 8 * (j : ℤ) - t0) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 + 12 + 8 * (j : ℤ) - t0) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_0_3 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1 + 3) = 4 ∧ Km e4H t0 (2 + 4 * j + 1 + 3) = 38 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1 + 3) = 856 + 1224 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_0_3 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem sumN_4H_0 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    ∑ m ∈ range (2 + 4 * j + 1), Nm e4H t0 m = 10 + 16 * (j : ℤ) + 0 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Nm_zero, (nkqs_4H_0_1 t0 ht).1, (nkqs_4H_0_2 t0 ht).1]
  | succ j ih =>
    rw [show 2 + 4 * (j + 1) + 1 = 2 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_0_0 t0 ht j).1, (nkq_4H_0_1 t0 ht j).1, (nkq_4H_0_2 t0 ht j).1, (nkq_4H_0_3 t0 ht j).1]
    push_cast; ring

theorem sumK_4H_0 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    ∑ m ∈ range (2 + 4 * j + 1), Km e4H t0 m = 23 + 68 * (j : ℤ) + 48 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Km_zero, (nkqs_4H_0_1 t0 ht).2.1, (nkqs_4H_0_2 t0 ht).2.1]
  | succ j ih =>
    rw [show 2 + 4 * (j + 1) + 1 = 2 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_0_0 t0 ht j).2.1, (nkq_4H_0_1 t0 ht j).2.1, (nkq_4H_0_2 t0 ht j).2.1, (nkq_4H_0_3 t0 ht j).2.1]
    push_cast; ring

theorem cnts_4H_0_0 (t0 : ℤ) (ht : t0 % 4 = 0) :
    4 * ((Ball e4H t0 (0 + 1) \ Ball e4H t0 0).ncard : ℤ) = 56 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_0_1 t0 ht).1, (nkqs_4H_0_1 t0 ht).2.1, (nkqs_4H_0_1 t0 ht).2.2]

theorem cnts_4H_0_1 (t0 : ℤ) (ht : t0 % 4 = 0) :
    4 * ((Ball e4H t0 (1 + 1) \ Ball e4H t0 1).ncard : ℤ) = 212 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_0_1 t0 ht).1, (nkqs_4H_0_1 t0 ht).2.1, (nkqs_4H_0_1 t0 ht).2.2, (nkqs_4H_0_2 t0 ht).1, (nkqs_4H_0_2 t0 ht).2.1, (nkqs_4H_0_2 t0 ht).2.2]

theorem cnt_4H_0_0 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 1) \ Ball e4H t0 (2 + 4 * j)).ncard : ℤ) =
      500 + 1392 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [sumN_4H_0 t0 ht, sumK_4H_0 t0 ht, (nkq_4H_0_0 t0 ht j).1, (nkq_4H_0_0 t0 ht j).2.1, (nkq_4H_0_0 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_0_1 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 1 + 1) \ Ball e4H t0 (2 + 4 * j + 1)).ncard : ℤ) =
      908 + 1896 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 4 * j + 1 + 1 = 2 + 4 * j + 1 + 1 from by ring]
  rw [sum_pre1 (Nm e4H t0) (2 + 4 * j + 1), sum_pre1 (Km e4H t0) (2 + 4 * j + 1), sumN_4H_0 t0 ht, sumK_4H_0 t0 ht, (nkq_4H_0_0 t0 ht j).1, (nkq_4H_0_0 t0 ht j).2.1]
  rw [(nkq_4H_0_1 t0 ht j).1, (nkq_4H_0_1 t0 ht j).2.1, (nkq_4H_0_1 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_0_2 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 2 + 1) \ Ball e4H t0 (2 + 4 * j + 2)).ncard : ℤ) =
      1448 + 2400 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 4 * j + 2 + 1 = 2 + 4 * j + 1 + 2 from by ring]
  rw [sum_pre2 (Nm e4H t0) (2 + 4 * j + 1), sum_pre2 (Km e4H t0) (2 + 4 * j + 1), sumN_4H_0 t0 ht, sumK_4H_0 t0 ht, (nkq_4H_0_0 t0 ht j).1, (nkq_4H_0_0 t0 ht j).2.1, (nkq_4H_0_1 t0 ht j).1, (nkq_4H_0_1 t0 ht j).2.1]
  rw [(nkq_4H_0_2 t0 ht j).1, (nkq_4H_0_2 t0 ht j).2.1, (nkq_4H_0_2 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_0_3 (t0 : ℤ) (ht : t0 % 4 = 0) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 3 + 1) \ Ball e4H t0 (2 + 4 * j + 3)).ncard : ℤ) =
      2108 + 2904 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 4 * j + 3 + 1 = 2 + 4 * j + 1 + 3 from by ring]
  rw [sum_pre3 (Nm e4H t0) (2 + 4 * j + 1), sum_pre3 (Km e4H t0) (2 + 4 * j + 1), sumN_4H_0 t0 ht, sumK_4H_0 t0 ht, (nkq_4H_0_0 t0 ht j).1, (nkq_4H_0_0 t0 ht j).2.1, (nkq_4H_0_1 t0 ht j).1, (nkq_4H_0_1 t0 ht j).2.1, (nkq_4H_0_2 t0 ht j).1, (nkq_4H_0_2 t0 ht j).2.1]
  rw [(nkq_4H_0_3 t0 ht j).1, (nkq_4H_0_3 t0 ht j).2.1, (nkq_4H_0_3 t0 ht j).2.2]
  push_cast; ring

/-! ### 4H, atoms of the layers `t0 ≡ 1 (mod 4)` -/

theorem arrive_4H_1 (t0 t : ℤ) (ht : t0 % 4 = 1) : arrive e4H t0 t = d0 c4H_0 (t0 - t) := by
  unfold arrive arriveC
  rw [ite_eq_right (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_0, decide_eq_decide]
  omega

theorem cost_4H_1 (t0 t : ℤ) (ht : t0 % 4 = 1) : cost e4H t0 t = k0 c4H_0 (t0 - t) := by
  unfold cost costC
  rw [ite_eq_right (by omega)]
  congr 1
  funext i
  simp only [isC, e4H, c4H_0, decide_eq_decide]
  omega

theorem dats_4H_1_1 (t0 : ℤ) (ht : t0 % 4 = 1) :
    New e4H t0 (1) = ([t0 + 3, t0 + 1, t0 - 1, t0 - 2] : List ℤ).toFinset ∧
    ([t0 + 3, t0 + 1, t0 - 1, t0 - 2] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 3) = 2 ∧
    cost e4H t0 (t0 + 1) = 1 ∧
    cost e4H t0 (t0 - 1) = 2 ∧
    cost e4H t0 (t0 - 2) = 1 ∧
    (w e4H (t0 + 3) - w e4H t0 = 0 ∨ w e4H (t0 + 3) - w e4H t0 = -0) ∧
    (w e4H (t0 + 1) - w e4H t0 = 1 ∨ w e4H (t0 + 1) - w e4H t0 = -1) ∧
    (w e4H (t0 - 1) - w e4H t0 = 0 ∨ w e4H (t0 - 1) - w e4H t0 = -0) ∧
    (w e4H (t0 - 2) - w e4H t0 = 1 ∨ w e4H (t0 - 2) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_1 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 3)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 3)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 3)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 3)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 1)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 1)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 1)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 1)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 1)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 1)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 1)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 1)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 2)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 2)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 2)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 2)) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_1_1 (t0 : ℤ) (ht : t0 % 4 = 1) :
    Nm e4H t0 (1) = 4 ∧ Km e4H t0 (1) = 6 ∧
    Qm e4H t0 (1) = (-8) := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dats_4H_1_1 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dats_4H_1_2 (t0 : ℤ) (ht : t0 % 4 = 1) :
    New e4H t0 (2) = ([t0 + 5, t0 + 4, t0 + 2, t0 - 3, t0 - 4] : List ℤ).toFinset ∧
    ([t0 + 5, t0 + 4, t0 + 2, t0 - 3, t0 - 4] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 5) = 3 ∧
    cost e4H t0 (t0 + 4) = 4 ∧
    cost e4H t0 (t0 + 2) = 3 ∧
    cost e4H t0 (t0 - 3) = 3 ∧
    cost e4H t0 (t0 - 4) = 4 ∧
    (w e4H (t0 + 5) - w e4H t0 = 1 ∨ w e4H (t0 + 5) - w e4H t0 = -1) ∧
    (w e4H (t0 + 4) - w e4H t0 = 0 ∨ w e4H (t0 + 4) - w e4H t0 = -0) ∧
    (w e4H (t0 + 2) - w e4H t0 = 1 ∨ w e4H (t0 + 2) - w e4H t0 = -1) ∧
    (w e4H (t0 - 3) - w e4H t0 = 1 ∨ w e4H (t0 - 3) - w e4H t0 = -1) ∧
    (w e4H (t0 - 4) - w e4H t0 = 0 ∨ w e4H (t0 - 4) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_1 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 5)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 5)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 5)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 5)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 4)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 4)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 4)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 4)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 2)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 2)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 2)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 2)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 3)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 3)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 3)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 3)) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 4)) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 4)) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 4)) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 4)) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkqs_4H_1_2 (t0 : ℤ) (ht : t0 % 4 = 1) :
    Nm e4H t0 (2) = 5 ∧ Km e4H t0 (2) = 17 ∧
    Qm e4H t0 (2) = 72 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, c4, w0, w1, w2, w3, w4⟩ := dats_4H_1_2 t0 ht
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, c4, sq_of w0, sq_of w1, sq_of w2, sq_of w3, sq_of w4] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_1_0 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1) = ([t0 + 7 + 8 * (j : ℤ), t0 + 6 + 8 * (j : ℤ), t0 - 5 - 8 * (j : ℤ), t0 - 6 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 7 + 8 * (j : ℤ), t0 + 6 + 8 * (j : ℤ), t0 - 5 - 8 * (j : ℤ), t0 - 6 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 7 + 8 * (j : ℤ)) = 6 + 6 * j ∧
    cost e4H t0 (t0 + 6 + 8 * (j : ℤ)) = 5 + 6 * j ∧
    cost e4H t0 (t0 - 5 - 8 * (j : ℤ)) = 4 + 6 * j ∧
    cost e4H t0 (t0 - 6 - 8 * (j : ℤ)) = 5 + 6 * j ∧
    (w e4H (t0 + 7 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 7 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 6 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 6 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 5 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 5 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 6 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 6 - 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_1 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 7 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 7 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 7 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 7 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 6 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 6 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 6 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 6 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 5 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 5 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 5 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 5 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 6 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 6 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 6 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 6 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_1_0 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1) = 4 ∧ Km e4H t0 (2 + 4 * j + 1) = 20 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1) = 184 + 576 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_1_0 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_1_1 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1 + 1) = ([t0 + 9 + 8 * (j : ℤ), t0 + 8 + 8 * (j : ℤ), t0 - 7 - 8 * (j : ℤ), t0 - 8 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 9 + 8 * (j : ℤ), t0 + 8 + 8 * (j : ℤ), t0 - 7 - 8 * (j : ℤ), t0 - 8 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 9 + 8 * (j : ℤ)) = 7 + 6 * j ∧
    cost e4H t0 (t0 + 8 + 8 * (j : ℤ)) = 6 + 6 * j ∧
    cost e4H t0 (t0 - 7 - 8 * (j : ℤ)) = 7 + 6 * j ∧
    cost e4H t0 (t0 - 8 - 8 * (j : ℤ)) = 6 + 6 * j ∧
    (w e4H (t0 + 9 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 9 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 8 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 8 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 7 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 7 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 8 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 8 - 8 * (j : ℤ)) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_1 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 9 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 9 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 9 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 9 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 8 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 8 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 8 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 8 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 7 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 7 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 7 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 7 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 8 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 8 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 8 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 8 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_1_1 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1 + 1) = 4 ∧ Km e4H t0 (2 + 4 * j + 1 + 1) = 26 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1 + 1) = 352 + 792 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_1_1 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_1_2 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1 + 2) = ([t0 + 11 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ), t0 - 9 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 11 + 8 * (j : ℤ), t0 + 10 + 8 * (j : ℤ), t0 - 9 - 8 * (j : ℤ), t0 - 10 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 11 + 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 + 10 + 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 - 9 - 8 * (j : ℤ)) = 8 + 6 * j ∧
    cost e4H t0 (t0 - 10 - 8 * (j : ℤ)) = 7 + 6 * j ∧
    (w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 11 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 10 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 9 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 9 - 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 10 - 8 * (j : ℤ)) - w e4H t0 = -1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_1 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 11 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 10 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 9 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 10 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_1_2 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1 + 2) = 4 ∧ Km e4H t0 (2 + 4 * j + 1 + 2) = 32 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1 + 2) = 580 + 1008 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_1_2 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem dat_4H_1_3 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    New e4H t0 (2 + 4 * j + 1 + 3) = ([t0 + 13 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ), t0 - 11 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ)] : List ℤ).toFinset ∧
    ([t0 + 13 + 8 * (j : ℤ), t0 + 12 + 8 * (j : ℤ), t0 - 11 - 8 * (j : ℤ), t0 - 12 - 8 * (j : ℤ)] : List ℤ).Nodup ∧
    cost e4H t0 (t0 + 13 + 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 + 12 + 8 * (j : ℤ)) = 10 + 6 * j ∧
    cost e4H t0 (t0 - 11 - 8 * (j : ℤ)) = 9 + 6 * j ∧
    cost e4H t0 (t0 - 12 - 8 * (j : ℤ)) = 10 + 6 * j ∧
    (w e4H (t0 + 13 + 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 + 13 + 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 + 12 + 8 * (j : ℤ)) - w e4H t0 = -0) ∧
    (w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = 1 ∨ w e4H (t0 - 11 - 8 * (j : ℤ)) - w e4H t0 = -1) ∧
    (w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = 0 ∨ w e4H (t0 - 12 - 8 * (j : ℤ)) - w e4H t0 = -0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · ext t
    rw [mem_New, arrive_4H_1 t0 t ht]
    simp only [d0, dL, dU, List.mem_toFinset, List.mem_cons, List.mem_nil_iff, or_false]
    split_ifs
    · have hs := fA_c4H_0_y1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_z1 (-((t0 - t) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z1 ((t0 - t) / 2).toNat
      omega
    · have hs := fB_c4H_0_y1 (-((t0 - t) / 2)).toNat
      omega
  · simp <;> omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 13 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 + 12 + 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 11 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · rw [cost_4H_1 t0 _ ht]
    simp only [k0, kL, kU]
    split_ifs
    · have hs := fA_c4H_0_y2 ((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_z2 (-((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2)).toNat
      omega
    · have hs := fA_c4H_0_z2 ((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2).toNat
      omega
    · have hs := fB_c4H_0_y2 (-((t0 - (t0 - 12 - 8 * (j : ℤ))) / 2)).toNat
      omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega
  · simp only [w_4H]
    split_ifs <;> omega

theorem nkq_4H_1_3 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    Nm e4H t0 (2 + 4 * j + 1 + 3) = 4 ∧ Km e4H t0 (2 + 4 * j + 1 + 3) = 38 + 24 * (j : ℤ) ∧
    Qm e4H t0 (2 + 4 * j + 1 + 3) = 856 + 1224 * (j : ℤ) + 432 * (j : ℤ) ^ 2 := by
  obtain ⟨hN, hnd, c0, c1, c2, c3, w0, w1, w2, w3⟩ := dat_4H_1_3 t0 ht j
  obtain ⟨h1, h2, h3⟩ := sums_of_list e4H t0 _ _ hnd hN
  simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, List.length_cons, List.length_nil,
    c0, c1, c2, c3, sq_of w0, sq_of w1, sq_of w2, sq_of w3] at h1 h2 h3
  refine ⟨?_, ?_, ?_⟩
  · rw [h1]; all_goals norm_num
  · rw [h2]; all_goals (first | (push_cast; ring) | norm_num)
  · rw [h3]; all_goals (first | (push_cast; ring) | norm_num)

theorem sumN_4H_1 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    ∑ m ∈ range (2 + 4 * j + 1), Nm e4H t0 m = 10 + 16 * (j : ℤ) + 0 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Nm_zero, (nkqs_4H_1_1 t0 ht).1, (nkqs_4H_1_2 t0 ht).1]
  | succ j ih =>
    rw [show 2 + 4 * (j + 1) + 1 = 2 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_1_0 t0 ht j).1, (nkq_4H_1_1 t0 ht j).1, (nkq_4H_1_2 t0 ht j).1, (nkq_4H_1_3 t0 ht j).1]
    push_cast; ring

theorem sumK_4H_1 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    ∑ m ∈ range (2 + 4 * j + 1), Km e4H t0 m = 23 + 68 * (j : ℤ) + 48 * (j : ℤ) ^ 2 := by
  induction j with
  | zero => norm_num [Finset.sum_range_succ, Km_zero, (nkqs_4H_1_1 t0 ht).2.1, (nkqs_4H_1_2 t0 ht).2.1]
  | succ j ih =>
    rw [show 2 + 4 * (j + 1) + 1 = 2 + 4 * j + 1 + 4 from by ring, sum_block4, ih, (nkq_4H_1_0 t0 ht j).2.1, (nkq_4H_1_1 t0 ht j).2.1, (nkq_4H_1_2 t0 ht j).2.1, (nkq_4H_1_3 t0 ht j).2.1]
    push_cast; ring

theorem cnts_4H_1_0 (t0 : ℤ) (ht : t0 % 4 = 1) :
    4 * ((Ball e4H t0 (0 + 1) \ Ball e4H t0 0).ncard : ℤ) = 56 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_1_1 t0 ht).1, (nkqs_4H_1_1 t0 ht).2.1, (nkqs_4H_1_1 t0 ht).2.2]

theorem cnts_4H_1_1 (t0 : ℤ) (ht : t0 % 4 = 1) :
    4 * ((Ball e4H t0 (1 + 1) \ Ball e4H t0 1).ncard : ℤ) = 212 := by
  rw [four_count_succ]
  unfold arrivalForm
  norm_num [Finset.sum_range_succ, Nm_zero, Km_zero, (nkqs_4H_1_1 t0 ht).1, (nkqs_4H_1_1 t0 ht).2.1, (nkqs_4H_1_1 t0 ht).2.2, (nkqs_4H_1_2 t0 ht).1, (nkqs_4H_1_2 t0 ht).2.1, (nkqs_4H_1_2 t0 ht).2.2]

theorem cnt_4H_1_0 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 1) \ Ball e4H t0 (2 + 4 * j)).ncard : ℤ) =
      500 + 1392 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [sumN_4H_1 t0 ht, sumK_4H_1 t0 ht, (nkq_4H_1_0 t0 ht j).1, (nkq_4H_1_0 t0 ht j).2.1, (nkq_4H_1_0 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_1_1 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 1 + 1) \ Ball e4H t0 (2 + 4 * j + 1)).ncard : ℤ) =
      908 + 1896 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 4 * j + 1 + 1 = 2 + 4 * j + 1 + 1 from by ring]
  rw [sum_pre1 (Nm e4H t0) (2 + 4 * j + 1), sum_pre1 (Km e4H t0) (2 + 4 * j + 1), sumN_4H_1 t0 ht, sumK_4H_1 t0 ht, (nkq_4H_1_0 t0 ht j).1, (nkq_4H_1_0 t0 ht j).2.1]
  rw [(nkq_4H_1_1 t0 ht j).1, (nkq_4H_1_1 t0 ht j).2.1, (nkq_4H_1_1 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_1_2 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 2 + 1) \ Ball e4H t0 (2 + 4 * j + 2)).ncard : ℤ) =
      1448 + 2400 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 4 * j + 2 + 1 = 2 + 4 * j + 1 + 2 from by ring]
  rw [sum_pre2 (Nm e4H t0) (2 + 4 * j + 1), sum_pre2 (Km e4H t0) (2 + 4 * j + 1), sumN_4H_1 t0 ht, sumK_4H_1 t0 ht, (nkq_4H_1_0 t0 ht j).1, (nkq_4H_1_0 t0 ht j).2.1, (nkq_4H_1_1 t0 ht j).1, (nkq_4H_1_1 t0 ht j).2.1]
  rw [(nkq_4H_1_2 t0 ht j).1, (nkq_4H_1_2 t0 ht j).2.1, (nkq_4H_1_2 t0 ht j).2.2]
  push_cast; ring

theorem cnt_4H_1_3 (t0 : ℤ) (ht : t0 % 4 = 1) (j : ℕ) :
    4 * ((Ball e4H t0 (2 + 4 * j + 3 + 1) \ Ball e4H t0 (2 + 4 * j + 3)).ncard : ℤ) =
      2108 + 2904 * (j : ℤ) + 1008 * (j : ℤ) ^ 2 := by
  rw [four_count_succ]
  unfold arrivalForm
  rw [show 2 + 4 * j + 3 + 1 = 2 + 4 * j + 1 + 3 from by ring]
  rw [sum_pre3 (Nm e4H t0) (2 + 4 * j + 1), sum_pre3 (Km e4H t0) (2 + 4 * j + 1), sumN_4H_1 t0 ht, sumK_4H_1 t0 ht, (nkq_4H_1_0 t0 ht j).1, (nkq_4H_1_0 t0 ht j).2.1, (nkq_4H_1_1 t0 ht j).1, (nkq_4H_1_1 t0 ht j).2.1, (nkq_4H_1_2 t0 ht j).1, (nkq_4H_1_2 t0 ht j).2.1]
  rw [(nkq_4H_1_3 t0 ht j).1, (nkq_4H_1_3 t0 ht j).2.1, (nkq_4H_1_3 t0 ht j).2.2]
  push_cast; ring

/-- The closed form of the cell-contact sequence of the atoms of the c bilayers of 4H, times 4: a quadratic in the distance `n` for each residue of `n` modulo 4. -/
def form_cub4H (n : ℕ) : ℤ :=
    if n % 4 = 0 then 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 20
    else if n % 4 = 1 then 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 23
    else if n % 4 = 2 then 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 20
    else 63 * (n : ℤ) ^ 2 + (-30) * (n : ℤ) + 23

theorem count_4H_0 (t0 : ℤ) (ht : t0 % 4 = 0) (n : ℕ) :
    4 * ((Ball e4H t0 (n + 1) \ Ball e4H t0 n).ncard : ℤ) = form_cub4H (n + 1) := by
  rcases (show n = 0 ∨ n = 1 ∨ 2 ≤ n from by omega) with rfl | rfl | hB
  · have h := cnts_4H_0_0 t0 ht
    norm_num [form_cub4H] at h ⊢
    linarith
  · have h := cnts_4H_0_1 t0 ht
    norm_num [form_cub4H] at h ⊢
    linarith
  · obtain ⟨j, hj⟩ : ∃ j : ℕ, n = 2 + 4 * j ∨ n = 2 + 4 * j + 1 ∨ n = 2 + 4 * j + 2 ∨ n = 2 + 4 * j + 3 :=
      ⟨(n - 2) / 4, by omega⟩
    rcases hj with rfl | rfl | rfl | rfl
    · have h := cnt_4H_0_0 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_0_1 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_0_2 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_0_3 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)

theorem count_4H_1 (t0 : ℤ) (ht : t0 % 4 = 1) (n : ℕ) :
    4 * ((Ball e4H t0 (n + 1) \ Ball e4H t0 n).ncard : ℤ) = form_cub4H (n + 1) := by
  rcases (show n = 0 ∨ n = 1 ∨ 2 ≤ n from by omega) with rfl | rfl | hB
  · have h := cnts_4H_1_0 t0 ht
    norm_num [form_cub4H] at h ⊢
    linarith
  · have h := cnts_4H_1_1 t0 ht
    norm_num [form_cub4H] at h ⊢
    linarith
  · obtain ⟨j, hj⟩ : ∃ j : ℕ, n = 2 + 4 * j ∨ n = 2 + 4 * j + 1 ∨ n = 2 + 4 * j + 2 ∨ n = 2 + 4 * j + 3 :=
      ⟨(n - 2) / 4, by omega⟩
    rcases hj with rfl | rfl | rfl | rfl
    · have h := cnt_4H_1_0 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_1_1 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_1_2 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)
    · have h := cnt_4H_1_3 t0 ht j
      unfold form_cub4H
      split_ifs <;> first | omega | (push_cast at h ⊢; linarith)

end CellContact
