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
# The neighbour rule, local case U_fft

An upper atom (layer `2k + 1`), Hägg signs `e (k - 1)` −, `e k` −, `e (k + 1)` +. The 27 places of the atoms at squared distance at most `41` (`near_U_fft`); for each of the 14 places of the
network a point of the plane between the atom and the place, strictly nearer to the atom than to every other place
(`wit_U_fft_*`); for each of the other 12 places, at most three places whose inequalities, with the equation of the plane,
have no solution (`not_U_fft_*`). `local_U_fft`: the cells touch exactly at the places of the network.

This file is written by the script `nr_cert.py` of the study, which finds the points and the places in exact rational
arithmetic; every statement here is checked by Lean. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

/-- The places of the atoms at squared distance at most `41`. -/
theorem near_U_fft (r : ℤ × ℤ × ℤ) (hP : PU (-1) (-1) 1 r) (hQ : Qf r ≤ 41) :
    r = (0, 0, 0) ∨
    r = (0, 0, -3) ∨
    r = (-1, 0, 1) ∨
    r = (0, -1, 1) ∨
    r = (1, 1, 1) ∨
    r = (-1, -1, -4) ∨
    r = (0, 1, -4) ∨
    r = (1, 0, -4) ∨
    r = (-2, -1, 0) ∨
    r = (-1, -2, 0) ∨
    r = (-1, 1, 0) ∨
    r = (1, -1, 0) ∨
    r = (1, 2, 0) ∨
    r = (2, 1, 0) ∨
    r = (-1, 0, 4) ∨
    r = (0, -1, 4) ∨
    r = (1, 1, 4) ∨
    r = (0, 0, 5) ∨
    r = (-2, -1, -3) ∨
    r = (-1, -2, -3) ∨
    r = (-1, 1, -3) ∨
    r = (1, -1, -3) ∨
    r = (1, 2, -3) ∨
    r = (2, 1, -3) ∨
    r = (-2, -2, 1) ∨
    r = (0, 2, 1) ∨
    r = (2, 0, 1) := by
  obtain ⟨x, y, C⟩ := r
  rw [PU_mk] at hP
  rw [Qf_mk] at hQ
  rcases small_pairs hQ with ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ | ⟨rfl, rfl, h1, h2⟩ <;>
    rcases hP with ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ | ⟨rfl, hd⟩ <;>
    first | (exfalso; omega) | simp

theorem wit_U_fft_1 : TouchN (PU (-1) (-1) 1) (0, 0, -3) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, 0, 0, (-3 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_2 : TouchN (PU (-1) (-1) 1) (-1, 0, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-1), 0, (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_3 : TouchN (PU (-1) (-1) 1) (0, -1, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 2), (-1 / 2), (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_4 : TouchN (PU (-1) (-1) 1) (1, 1, 1) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (1 / 2), (1 / 2), (1 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_5 : TouchN (PU (-1) (-1) 1) (-1, -1, -4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-29 / 24), (-17 / 24), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_6 : TouchN (PU (-1) (-1) 1) (0, 1, -4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-29 / 24), (17 / 24), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_7 : TouchN (PU (-1) (-1) 1) (1, 0, -4) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (5 / 3), (-1 / 4), (-4 / 3),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_8 : TouchN (PU (-1) (-1) 1) (-2, -1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-31 / 24), (-17 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_9 : TouchN (PU (-1) (-1) 1) (-1, -2, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 12), (-1), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_10 : TouchN (PU (-1) (-1) 1) (-1, 1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-31 / 24), (17 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_11 : TouchN (PU (-1) (-1) 1) (1, -1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (41 / 24), (-7 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_12 : TouchN (PU (-1) (-1) 1) (1, 2, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (-5 / 12), 1, (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem wit_U_fft_13 : TouchN (PU (-1) (-1) 1) (2, 1, 0) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, (41 / 24), (7 / 24), (-7 / 6),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem not_U_fft_14 : ¬ TouchN (PU (-1) (-1) 1) (-1, 0, 4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 0, 5) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_15 : ¬ TouchN (PU (-1) (-1) 1) (0, -1, 4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 0, 5) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_16 : ¬ TouchN (PU (-1) (-1) 1) (1, 1, 4) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (1, 1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (0, 0, 5) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem wit_U_fft_17 : TouchN (PU (-1) (-1) 1) (0, 0, 5) := by
  refine ⟨by simp, by rw [PU_mk]; norm_num, by rw [Qf_mk]; norm_num, 0, 0, (5 / 2),
    by rw [Lf_mk]; norm_num, by norm_num, ?_⟩
  intro r hP hQ h0 hne
  rcases near_U_fft r hP hQ with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  all_goals first | exact absurd rfl h0 | exact absurd rfl hne | (rw [Lf_mk]; norm_num)

theorem not_U_fft_18 : ¬ TouchN (PU (-1) (-1) 1) (-2, -1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-2, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_19 : ¬ TouchN (PU (-1) (-1) 1) (-1, -2, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_20 : ¬ TouchN (PU (-1) (-1) 1) (-1, 1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_21 : ¬ TouchN (PU (-1) (-1) 1) (1, -1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, -1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_22 : ¬ TouchN (PU (-1) (-1) 1) (1, 2, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_23 : ¬ TouchN (PU (-1) (-1) 1) (2, 1, -3) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, 0, -3) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_24 : ¬ TouchN (PU (-1) (-1) 1) (-2, -2, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (-1, -2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_25 : ¬ TouchN (PU (-1) (-1) 1) (0, 2, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (-1, 0, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (1, 2, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem not_U_fft_26 : ¬ TouchN (PU (-1) (-1) 1) (2, 0, 1) := by
  rintro ⟨-, -, -, X, Y, Z, h0, -, hall⟩
  have h1 := hall (0, -1, 1) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  have h2 := hall (2, 1, 0) (by rw [PU_mk]; norm_num) (by rw [Qf_mk]; norm_num) (by simp) (by simp)
  rw [Lf_mk] at h0 h1 h2
  push_cast at h0 h1 h2
  linarith

theorem nbr_U_fft_eq : nbrU false false true =
    [(1, -1, 0), (2, 1, 0), (-1, 1, 0), (1, 2, 0), (-2, -1, 0), (-1, -2, 0), (0, 0, -3), (-1, 0, 1), (0, -1, 1), (1, 1, 1), (0, 0, 5), (1, 0, -4), (0, 1, -4), (-1, -1, -4)] := rfl

/-- **The local case U_fft**: the cells touch exactly at the places of the network. -/
theorem local_U_fft (r : ℤ × ℤ × ℤ) : TouchN (PU (-1) (-1) 1) r ↔ r ∈ nbrU false false true := by
  rw [nbr_U_fft_eq]
  constructor
  · intro h
    rcases near_U_fft r h.2.1 h.2.2.1 with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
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
    · exact absurd h not_U_fft_14
    · exact absurd h not_U_fft_15
    · exact absurd h not_U_fft_16
    · simp
    · exact absurd h not_U_fft_18
    · exact absurd h not_U_fft_19
    · exact absurd h not_U_fft_20
    · exact absurd h not_U_fft_21
    · exact absurd h not_U_fft_22
    · exact absurd h not_U_fft_23
    · exact absurd h not_U_fft_24
    · exact absurd h not_U_fft_25
    · exact absurd h not_U_fft_26
  · intro h
    simp only [List.mem_cons, List.mem_nil_iff, or_false] at h
    rcases h with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
    · exact wit_U_fft_11
    · exact wit_U_fft_13
    · exact wit_U_fft_10
    · exact wit_U_fft_12
    · exact wit_U_fft_8
    · exact wit_U_fft_9
    · exact wit_U_fft_1
    · exact wit_U_fft_2
    · exact wit_U_fft_3
    · exact wit_U_fft_4
    · exact wit_U_fft_17
    · exact wit_U_fft_7
    · exact wit_U_fft_6
    · exact wit_U_fft_5

end StackingGeometry
