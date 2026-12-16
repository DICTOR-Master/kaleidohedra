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
# The neighbour rule, local case L_ttf

A lower atom (layer `2k`), Hägg signs `e (k - 2)` +, `e (k - 1)` +, `e k` −. The 29 places of the atoms at squared distance at most `41` (`near_L_ttf`); for each of the 13 places of the
network a point of the plane between the atom and the place, strictly nearer to the atom than to every other place
(`wit_L_ttf_*`); for each of the other 15 places, at most three places whose inequalities, with the equation of the plane,
have no solution (`not_L_ttf_*`). `local_L_ttf`: the cells touch exactly at the places of the network.

This file is written by the script `nr_cert.py` of the study, which finds the points and the places in exact rational
arithmetic; every statement here is checked by Lean. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

/-- The places of the atoms at squared distance at most `41`. -/
theorem near_L_ttf (r : ℤ × ℤ × ℤ) (hP : PL 1 1 (-1) r) (hQ : Qf r ≤ 41) :
    r = (0, 0, 0) ∨
    r = (-1, 0, -1) ∨
    r = (0, -1, -1) ∨
    r = (1, 1, -1) ∨
    r = (0, 0, 3) ∨
    r = (-1, 0, -4) ∨
    r = (0, -1, -4) ∨
    r = (1, 1, -4) ∨
    r = (-2, -1, 0) ∨
    r = (-1, -2, 0) ∨
    r = (-1, 1, 0) ∨
    r = (1, -1, 0) ∨
    r = (1, 2, 0) ∨
    r = (2, 1, 0) ∨
    r = (-1, 0, 4) ∨
    r = (0, -1, 4) ∨
    r = (1, 1, 4) ∨
    r = (-1, -1, -5) ∨
    r = (0, 1, -5) ∨
    r = (1, 0, -5) ∨
    r = (-2, -2, -1) ∨
    r = (0, 2, -1) ∨
    r = (2, 0, -1) ∨
    r = (-2, -1, 3) ∨
    r = (-1, -2, 3) ∨
    r = (-1, 1, 3) ∨
    r = (1, -1, 3) ∨
    r = (1, 2, 3) ∨
    r = (2, 1, 3) := by
  obtain ⟨x, y, C⟩ := r
  rw [PL_mk] at hP
  rw [Qf_mk] at hQ
  rcases small_pairs hQ with ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ <;>
    rcases hP with ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ <;>
    first | (exfalso; omega) | simp

theorem wit_L_ttf_1 : TouchN (PL 1 1 (-1)) (-1, 0, -1) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1), 0, (-1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_2 : TouchN (PL 1 1 (-1)) (0, -1, -1) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 2), (-1 / 2), (-1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_3 : TouchN (PL 1 1 (-1)) (1, 1, -1) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 2), (1 / 2), (-1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_4 : TouchN (PL 1 1 (-1)) (0, 0, 3) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, 0, 0, (3 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_5 : TouchN (PL 1 1 (-1)) (-1, 0, -4) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 3), (-1 / 4), (-8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_6 : TouchN (PL 1 1 (-1)) (0, -1, -4) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 24), (-7 / 24), (-8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_7 : TouchN (PL 1 1 (-1)) (1, 1, -4) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 24), (7 / 24), (-8 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_8 : TouchN (PL 1 1 (-1)) (-2, -1, 0) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-4 / 3), (-2 / 3), (4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_9 : TouchN (PL 1 1 (-1)) (-1, -2, 0) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 3), (-1), (4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_10 : TouchN (PL 1 1 (-1)) (-1, 1, 0) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-4 / 3), (2 / 3), (4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_11 : TouchN (PL 1 1 (-1)) (1, -1, 0) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (5 / 3), (-1 / 3), (4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_12 : TouchN (PL 1 1 (-1)) (1, 2, 0) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1 / 3), 1, (4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_L_ttf_13 : TouchN (PL 1 1 (-1)) (2, 1, 0) := by
  refine ⟨by simp, by rw [PL_mk]; norm_num, by rw [Qf_mk]; norm_num, (5 / 3), (1 / 3), (4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_L_ttf r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem not_L_ttf_14 : ¬ TouchN (PL 1 1 (-1)) (-1, 0, 4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_15 : ¬ TouchN (PL 1 1 (-1)) (0, -1, 4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, -1, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_16 : ¬ TouchN (PL 1 1 (-1)) (1, 1, 4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (1, 1, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_17 : ¬ TouchN (PL 1 1 (-1)) (-1, -1, -5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, -1, -4) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_18 : ¬ TouchN (PL 1 1 (-1)) (0, 1, -5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 1, -4) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_19 : ¬ TouchN (PL 1 1 (-1)) (1, 0, -5) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, -1, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 1, -4) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_20 : ¬ TouchN (PL 1 1 (-1)) (-2, -2, -1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -2, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_21 : ¬ TouchN (PL 1 1 (-1)) (0, 2, -1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 2, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_22 : ¬ TouchN (PL 1 1 (-1)) (2, 0, -1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, -1, -1) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_23 : ¬ TouchN (PL 1 1 (-1)) (-2, -1, 3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-2, -1, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_24 : ¬ TouchN (PL 1 1 (-1)) (-1, -2, 3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -2, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_25 : ¬ TouchN (PL 1 1 (-1)) (-1, 1, 3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, 1, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_26 : ¬ TouchN (PL 1 1 (-1)) (1, -1, 3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, -1, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_27 : ¬ TouchN (PL 1 1 (-1)) (1, 2, 3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 2, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_L_ttf_28 : ¬ TouchN (PL 1 1 (-1)) (2, 1, 3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, 3) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PL_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem nbr_L_ttf_eq : nbrL true true false =
    [(1, -1, 0), (2, 1, 0), (-1, 1, 0), (1, 2, 0), (-2, -1, 0), (-1, -2, 0), (0, 0, 3), (-1, 0, -1), (0, -1, -1), (1, 1, -1), (-1, 0, -4), (0, -1, -4), (1, 1, -4)] := rfl

/-- **The local case L_ttf**: the cells touch exactly at the places of the network. -/
theorem local_L_ttf (r : ℤ × ℤ × ℤ) : TouchN (PL 1 1 (-1)) r ↔ r ∈ nbrL true true false := by
  rw [nbr_L_ttf_eq]
  constructor
  · intro h
    rcases near_L_ttf r h.2.1 h.2.2.1 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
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
    · exact absurd h not_L_ttf_14
    · exact absurd h not_L_ttf_15
    · exact absurd h not_L_ttf_16
    · exact absurd h not_L_ttf_17
    · exact absurd h not_L_ttf_18
    · exact absurd h not_L_ttf_19
    · exact absurd h not_L_ttf_20
    · exact absurd h not_L_ttf_21
    · exact absurd h not_L_ttf_22
    · exact absurd h not_L_ttf_23
    · exact absurd h not_L_ttf_24
    · exact absurd h not_L_ttf_25
    · exact absurd h not_L_ttf_26
    · exact absurd h not_L_ttf_27
    · exact absurd h not_L_ttf_28
  · intro h
    simp only [List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact wit_L_ttf_11
    · exact wit_L_ttf_13
    · exact wit_L_ttf_10
    · exact wit_L_ttf_12
    · exact wit_L_ttf_8
    · exact wit_L_ttf_9
    · exact wit_L_ttf_4
    · exact wit_L_ttf_1
    · exact wit_L_ttf_2
    · exact wit_L_ttf_3
    · exact wit_L_ttf_5
    · exact wit_L_ttf_6
    · exact wit_L_ttf_7

end StackingGeometry
