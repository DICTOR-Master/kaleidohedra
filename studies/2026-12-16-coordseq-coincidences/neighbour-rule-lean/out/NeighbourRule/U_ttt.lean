module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Basic
public import NeighbourRule.Window

@[expose] public section

/-!
# The neighbour rule, local case U_ttt

An upper atom (layer `2k + 1`), Hägg signs `e (k - 1)` +, `e k` +, `e (k + 1)` +. The 29 places of the atoms at squared distance at most `41` (`near_U_ttt`); for each of the 16 places of the
network a point of the plane between the atom and the place, strictly nearer to the atom than to every other place
(`wit_U_ttt_*`); for each of the other 12 places, at most three places whose inequalities, with the equation of the plane,
have no solution (`not_U_ttt_*`). `local_U_ttt`: the cells touch exactly at the places of the network.

This file is written by the script `nr_cert.py` of the study, which finds the points and the places in exact rational
arithmetic; every statement here is checked by Lean. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

/-- The places of the atoms at squared distance at most `41`. -/
theorem near_U_ttt (r : ℤ × ℤ × ℤ) (hP : PU 1 1 1 r) (hQ : Qf r ≤ 41) :
    r = (0, 0, 0) ∨
    r = (0, 0, -3) ∨
    r = (-1, -1, 1) ∨
    r = (0, 1, 1) ∨
    r = (1, 0, 1) ∨
    r = (-1, 0, -4) ∨
    r = (0, -1, -4) ∨
    r = (1, 1, -4) ∨
    r = (-2, -1, 0) ∨
    r = (-1, -2, 0) ∨
    r = (-1, 1, 0) ∨
    r = (1, -1, 0) ∨
    r = (1, 2, 0) ∨
    r = (2, 1, 0) ∨
    r = (-1, -1, 4) ∨
    r = (0, 1, 4) ∨
    r = (1, 0, 4) ∨
    r = (-2, -1, -3) ∨
    r = (-1, -2, -3) ∨
    r = (-1, 1, -3) ∨
    r = (1, -1, -3) ∨
    r = (1, 2, -3) ∨
    r = (2, 1, -3) ∨
    r = (-2, 0, 1) ∨
    r = (0, -2, 1) ∨
    r = (2, 2, 1) ∨
    r = (-1, 0, 5) ∨
    r = (0, -1, 5) ∨
    r = (1, 1, 5) := by
  obtain ⟨x, y, C⟩ := r
  rw [PU_mk] at hP
  rw [Qf_mk] at hQ
  rcases small_pairs hQ with ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ <;>
    rcases hP with ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ <;>
    first | (exfalso; omega) | simp

theorem wit_U_ttt_1 : TouchN (PU 1 1 1) (0, 0, -3) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, 0, 0, (-3 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_2 : TouchN (PU 1 1 1) (-1, -1, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 2), (-1 / 2), (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_3 : TouchN (PU 1 1 1) (0, 1, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 2), (1 / 2), (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_4 : TouchN (PU 1 1 1) (1, 0, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, 1, 0, (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_5 : TouchN (PU 1 1 1) (-1, 0, -4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 3), (-1 / 4), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_6 : TouchN (PU 1 1 1) (0, -1, -4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (11 / 24), (-23 / 24), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_7 : TouchN (PU 1 1 1) (1, 1, -4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (11 / 24), (23 / 24), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_8 : TouchN (PU 1 1 1) (-2, -1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-41 / 24), (-7 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_9 : TouchN (PU 1 1 1) (-1, -2, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (5 / 12), (-1), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_10 : TouchN (PU 1 1 1) (-1, 1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-41 / 24), (7 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_11 : TouchN (PU 1 1 1) (1, -1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (31 / 24), (-17 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_12 : TouchN (PU 1 1 1) (1, 2, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (5 / 12), 1, (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_13 : TouchN (PU 1 1 1) (2, 1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (31 / 24), (17 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_14 : TouchN (PU 1 1 1) (-1, -1, 4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-13 / 24), (-1 / 24), (8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_15 : TouchN (PU 1 1 1) (0, 1, 4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-13 / 24), (1 / 24), (8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ttt_16 : TouchN (PU 1 1 1) (1, 0, 4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 3), (-1 / 4), (8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ttt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem not_U_ttt_17 : ¬ TouchN (PU 1 1 1) (-2, -1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-2, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_18 : ¬ TouchN (PU 1 1 1) (-1, -2, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_19 : ¬ TouchN (PU 1 1 1) (-1, 1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_20 : ¬ TouchN (PU 1 1 1) (1, -1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_21 : ¬ TouchN (PU 1 1 1) (1, 2, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_22 : ¬ TouchN (PU 1 1 1) (2, 1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_23 : ¬ TouchN (PU 1 1 1) (-2, 0, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_24 : ¬ TouchN (PU 1 1 1) (0, -2, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_25 : ¬ TouchN (PU 1 1 1) (2, 2, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_26 : ¬ TouchN (PU 1 1 1) (-1, 0, 5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 1, 4) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_27 : ¬ TouchN (PU 1 1 1) (0, -1, 5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 0, 4) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ttt_28 : ¬ TouchN (PU 1 1 1) (1, 1, 5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 0, 4) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem nbr_U_ttt_eq : nbrU true true true =
    [(1, -1, 0), (2, 1, 0), (-1, 1, 0), (1, 2, 0), (-2, -1, 0), (-1, -2, 0), (0, 0, -3), (1, 0, 1), (0, 1, 1), (-1, -1, 1), (1, 0, 4), (0, 1, 4), (-1, -1, 4), (-1, 0, -4), (0, -1, -4), (1, 1, -4)] := rfl

/-- **The local case U_ttt**: the cells touch exactly at the places of the network. -/
theorem local_U_ttt (r : ℤ × ℤ × ℤ) : TouchN (PU 1 1 1) r ↔ r ∈ nbrU true true true := by
  rw [nbr_U_ttt_eq]
  constructor
  · intro h
    rcases near_U_ttt r h.2.1 h.2.2.1 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact absurd rfl h.1
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · exact absurd h not_U_ttt_17
    · exact absurd h not_U_ttt_18
    · exact absurd h not_U_ttt_19
    · exact absurd h not_U_ttt_20
    · exact absurd h not_U_ttt_21
    · exact absurd h not_U_ttt_22
    · exact absurd h not_U_ttt_23
    · exact absurd h not_U_ttt_24
    · exact absurd h not_U_ttt_25
    · exact absurd h not_U_ttt_26
    · exact absurd h not_U_ttt_27
    · exact absurd h not_U_ttt_28
  · intro h
    simp only [List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact wit_U_ttt_11
    · exact wit_U_ttt_13
    · exact wit_U_ttt_10
    · exact wit_U_ttt_12
    · exact wit_U_ttt_8
    · exact wit_U_ttt_9
    · exact wit_U_ttt_1
    · exact wit_U_ttt_4
    · exact wit_U_ttt_3
    · exact wit_U_ttt_2
    · exact wit_U_ttt_16
    · exact wit_U_ttt_15
    · exact wit_U_ttt_14
    · exact wit_U_ttt_5
    · exact wit_U_ttt_6
    · exact wit_U_ttt_7

end StackingGeometry
