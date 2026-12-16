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
# The neighbour rule, local case U_ftt

An upper atom (layer `2k + 1`), Hägg signs `e (k - 1)` −, `e k` +, `e (k + 1)` +. The 29 places of the atoms at squared distance at most `41` (`near_U_ftt`); for each of the 13 places of the
network a point of the plane between the atom and the place, strictly nearer to the atom than to every other place
(`wit_U_ftt_*`); for each of the other 15 places, at most three places whose inequalities, with the equation of the plane,
have no solution (`not_U_ftt_*`). `local_U_ftt`: the cells touch exactly at the places of the network.

This file is written by the script `nr_cert.py` of the study, which finds the points and the places in exact rational
arithmetic; every statement here is checked by Lean. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

/-- The places of the atoms at squared distance at most `41`. -/
theorem near_U_ftt (r : ℤ × ℤ × ℤ) (hP : PU (-1) 1 1 r) (hQ : Qf r ≤ 41) :
    r = (0, 0, 0) ∨
    r = (0, 0, -3) ∨
    r = (-1, -1, 1) ∨
    r = (0, 1, 1) ∨
    r = (1, 0, 1) ∨
    r = (-1, -1, -4) ∨
    r = (0, 1, -4) ∨
    r = (1, 0, -4) ∨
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

theorem wit_U_ftt_1 : TouchN (PU (-1) 1 1) (0, 0, -3) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, 0, 0, (-3 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_2 : TouchN (PU (-1) 1 1) (-1, -1, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 2), (-1 / 2), (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_3 : TouchN (PU (-1) 1 1) (0, 1, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 2), (1 / 2), (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_4 : TouchN (PU (-1) 1 1) (1, 0, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, 1, 0, (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem not_U_ftt_5 : ¬ TouchN (PU (-1) 1 1) (-1, -1, -4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_6 : ¬ TouchN (PU (-1) 1 1) (0, 1, -4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_7 : ¬ TouchN (PU (-1) 1 1) (1, 0, -4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 0, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem wit_U_ftt_8 : TouchN (PU (-1) 1 1) (-2, -1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 3), (-1 / 3), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_9 : TouchN (PU (-1) 1 1) (-1, -2, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 3), (-1), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_10 : TouchN (PU (-1) 1 1) (-1, 1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 3), (1 / 3), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_11 : TouchN (PU (-1) 1 1) (1, -1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (4 / 3), (-2 / 3), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_12 : TouchN (PU (-1) 1 1) (1, 2, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 3), 1, (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_13 : TouchN (PU (-1) 1 1) (2, 1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (4 / 3), (2 / 3), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_14 : TouchN (PU (-1) 1 1) (-1, -1, 4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-13 / 24), (-1 / 24), (8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_15 : TouchN (PU (-1) 1 1) (0, 1, 4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-13 / 24), (1 / 24), (8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_ftt_16 : TouchN (PU (-1) 1 1) (1, 0, 4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 3), (-1 / 4), (8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_ftt r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem not_U_ftt_17 : ¬ TouchN (PU (-1) 1 1) (-2, -1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-2, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_18 : ¬ TouchN (PU (-1) 1 1) (-1, -2, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_19 : ¬ TouchN (PU (-1) 1 1) (-1, 1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_20 : ¬ TouchN (PU (-1) 1 1) (1, -1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_21 : ¬ TouchN (PU (-1) 1 1) (1, 2, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_22 : ¬ TouchN (PU (-1) 1 1) (2, 1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_23 : ¬ TouchN (PU (-1) 1 1) (-2, 0, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_24 : ¬ TouchN (PU (-1) 1 1) (0, -2, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_25 : ¬ TouchN (PU (-1) 1 1) (2, 2, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_26 : ¬ TouchN (PU (-1) 1 1) (-1, 0, 5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 1, 4) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_27 : ¬ TouchN (PU (-1) 1 1) (0, -1, 5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 0, 4) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_ftt_28 : ¬ TouchN (PU (-1) 1 1) (1, 1, 5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 0, 4) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem nbr_U_ftt_eq : nbrU false true true =
    [(1, -1, 0), (2, 1, 0), (-1, 1, 0), (1, 2, 0), (-2, -1, 0), (-1, -2, 0), (0, 0, -3), (1, 0, 1), (0, 1, 1), (-1, -1, 1), (1, 0, 4), (0, 1, 4), (-1, -1, 4)] := rfl

/-- **The local case U_ftt**: the cells touch exactly at the places of the network. -/
theorem local_U_ftt (r : ℤ × ℤ × ℤ) : TouchN (PU (-1) 1 1) r ↔ r ∈ nbrU false true true := by
  rw [nbr_U_ftt_eq]
  constructor
  · intro h
    rcases near_U_ftt r h.2.1 h.2.2.1 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact absurd rfl h.1
    · simp
    · simp
    · simp
    · simp
    · exact absurd h not_U_ftt_5
    · exact absurd h not_U_ftt_6
    · exact absurd h not_U_ftt_7
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · simp
    · exact absurd h not_U_ftt_17
    · exact absurd h not_U_ftt_18
    · exact absurd h not_U_ftt_19
    · exact absurd h not_U_ftt_20
    · exact absurd h not_U_ftt_21
    · exact absurd h not_U_ftt_22
    · exact absurd h not_U_ftt_23
    · exact absurd h not_U_ftt_24
    · exact absurd h not_U_ftt_25
    · exact absurd h not_U_ftt_26
    · exact absurd h not_U_ftt_27
    · exact absurd h not_U_ftt_28
  · intro h
    simp only [List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact wit_U_ftt_11
    · exact wit_U_ftt_13
    · exact wit_U_ftt_10
    · exact wit_U_ftt_12
    · exact wit_U_ftt_8
    · exact wit_U_ftt_9
    · exact wit_U_ftt_1
    · exact wit_U_ftt_4
    · exact wit_U_ftt_3
    · exact wit_U_ftt_2
    · exact wit_U_ftt_16
    · exact wit_U_ftt_15
    · exact wit_U_ftt_14

end StackingGeometry
