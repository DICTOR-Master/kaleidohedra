module

public import Mathlib
public import HaggSum
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Rule
public import CellContactClosed.Base
public import CellContactClosed.H4
public import CellContactClosed.H6a
public import CellContactClosed.H6b
public import CellContactClosed.H6h

@[expose] public section

/-!
# The cell-contact sequences of 3C, 2H, 4H and 6H in closed form

For an atom `a0` of a c/h stacking, `TouchBall e a0 n` is the set of atoms within `n` steps from cell to touching cell
(`CellTouch`); the number of atoms at distance exactly `n + 1` is the size of `TouchBall e a0 (n + 1) \ TouchBall e a0 n`,
and `a0` itself is the one atom at distance `0` (`touch_count_zero`). By the neighbour rule this is the count of the
cell-contact network (`touch_shell_ncard`), which the modules `CellContactClosed.*` give in closed form.

* `touch_count_3C`: cubic diamond, every atom: `20 n² − 10 n + 6` for `n ≥ 1`.
* `touch_count_2H`: lonsdaleite, every atom: `12 n² − 6 n + 5` for `n ≥ 1`.
* `touch_count_hex4H`: 4H, atoms of the h bilayers: `4 a(n) = 63 n² − 30 n + c`, `c = 20, 19, 12, 19` for
  `n ≡ 0, 1, 2, 3 (mod 4)`, `n ≥ 1` (`form_hex4H`).
* `touch_count_cub4H`: 4H, atoms of the c bilayers: `4 a(n) = 63 n² − 30 n + c`, `c = 20, 23` for `n` even, odd, `n ≥ 1`
  (`form_cub4H`).
* `touch_count_a6H`, `touch_count_b6H`: 6H, the two kinds of atoms of the c bilayers: `3 a(n)` is a quadratic in `n` on each
  residue class modulo 6, `n ≥ 1` (`form_a6H`, `form_b6H`).
* `touch_count_h6H`: 6H, atoms of the h bilayers: the same for `n ≥ 6` (`form_h6H`); `touch_start_h6H`: the counts
  `13, 54, 130, 245, 401` at the distances `1` to `5`.
* Controls (a formula that must fail): `control_3C`, `control_2H` (another constant); `control_hex4H`, `control_cub4H`,
  `control_a6H`, `control_b6H`, `control_h6H` (the form of another kind of atom of the same stacking).

The layers: bilayer `k` has its lower atoms in layer `2k` and its upper atoms in layer `2k + 1`; in 4H the bilayers with
`k` odd are the h bilayers; in 6H the bilayers with `k ≡ 2 (mod 3)`.

With Claude (Anthropic).
-/

open Finset

namespace StackingGeometry

open CellContact

/-- The atoms at distance exactly `n + 1` from cell to touching cell number as many as in the network of `CellContact`. -/
theorem touch_shell_ncard (e : ℤ → Bool) {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e a0) (n : ℕ) :
    (TouchBall e a0 (n + 1) \ TouchBall e a0 n).ncard = (Ball e a0.1 (n + 1) \ Ball e a0.1 n).ncard := by
  have hinj : Function.Injective (fun b : ℤ × ℤ × ℤ => (b.1, a0.2 + b.2)) := by
    rintro ⟨t, x⟩ ⟨t', x'⟩ h
    have h1 : t = t' := congrArg Prod.fst h
    have h2 : a0.2 + x = a0.2 + x' := congrArg Prod.snd h
    subst h1
    rw [add_left_cancel h2]
  rw [touch_ball e (neighbour_rule e) ha0, touch_ball e (neighbour_rule e) ha0, ← Set.image_sdiff hinj]
  exact Set.ncard_image_of_injective _ hinj

/-- **Cubic diamond**: from every atom, `20 n² − 10 n + 6` atoms at distance `n ≥ 1` from cell to touching cell. -/
theorem touch_count_3C {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e3C a0) (n : ℕ) :
    ((TouchBall e3C a0 (n + 1) \ TouchBall e3C a0 n).ncard : ℤ) = 20 * ((n : ℤ) + 1) ^ 2 - 10 * ((n : ℤ) + 1) + 6 := by
  rw [touch_shell_ncard e3C ha0]
  exact count_3C a0.1 n

/-- **Lonsdaleite**: from every atom, `12 n² − 6 n + 5` atoms at distance `n ≥ 1` from cell to touching cell. -/
theorem touch_count_2H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e2H a0) (n : ℕ) :
    ((TouchBall e2H a0 (n + 1) \ TouchBall e2H a0 n).ncard : ℤ) = 12 * ((n : ℤ) + 1) ^ 2 - 6 * ((n : ℤ) + 1) + 5 := by
  rw [touch_shell_ncard e2H ha0]
  exact count_2H a0.1 n

/-- Control: with the constant `7` the formula of cubic diamond is false. -/
theorem control_3C {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e3C a0) :
    ¬ ∀ n : ℕ, ((TouchBall e3C a0 (n + 1) \ TouchBall e3C a0 n).ncard : ℤ) =
      20 * ((n : ℤ) + 1) ^ 2 - 10 * ((n : ℤ) + 1) + 7 := by
  intro h
  have h1 := h 0
  have h2 := touch_count_3C ha0 0
  rw [h2] at h1
  norm_num at h1

/-- Control: with the constant `6` the formula of lonsdaleite is false. -/
theorem control_2H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e2H a0) :
    ¬ ∀ n : ℕ, ((TouchBall e2H a0 (n + 1) \ TouchBall e2H a0 n).ncard : ℤ) =
      12 * ((n : ℤ) + 1) ^ 2 - 6 * ((n : ℤ) + 1) + 6 := by
  intro h
  have h1 := h 0
  have h2 := touch_count_2H ha0 0
  rw [h2] at h1
  norm_num at h1

/-- The atom itself is the one atom at distance `0`. -/
theorem touch_count_zero (e : ℤ → Bool) {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e a0) : (TouchBall e a0 0).ncard = 1 := by
  rw [touch_ball_ncard e (neighbour_rule e) ha0, ncard_Ball_zero]

/-- **4H, atoms of the h bilayers** (layers `≡ 2, 3 (mod 4)`): `4 a(n) = 63 n² − 30 n + c`, `c = 20, 19, 12, 19` for
`n ≡ 0, 1, 2, 3 (mod 4)`, at every distance `n ≥ 1` from cell to touching cell. -/
theorem touch_count_hex4H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e4H a0) (h : a0.1 % 4 = 2 ∨ a0.1 % 4 = 3) (n : ℕ) :
    4 * ((TouchBall e4H a0 (n + 1) \ TouchBall e4H a0 n).ncard : ℤ) = form_hex4H (n + 1) := by
  rw [touch_shell_ncard e4H ha0]
  rcases h with h | h
  · exact count_4H_2 a0.1 h n
  · exact count_4H_3 a0.1 h n

/-- **4H, atoms of the c bilayers** (layers `≡ 0, 1 (mod 4)`): `4 a(n) = 63 n² − 30 n + c`, `c = 20` for `n` even and `23`
for `n` odd, at every distance `n ≥ 1`. -/
theorem touch_count_cub4H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e4H a0) (h : a0.1 % 4 = 0 ∨ a0.1 % 4 = 1) (n : ℕ) :
    4 * ((TouchBall e4H a0 (n + 1) \ TouchBall e4H a0 n).ncard : ℤ) = form_cub4H (n + 1) := by
  rw [touch_shell_ncard e4H ha0]
  rcases h with h | h
  · exact count_4H_0 a0.1 h n
  · exact count_4H_1 a0.1 h n

/-- **6H, lower atoms of the first c bilayer and upper atoms of the second** (layers `≡ 0, 3 (mod 6)`): `3 a(n)` is the
quadratic `form_a6H n`, at every distance `n ≥ 1`. -/
theorem touch_count_a6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 0 ∨ a0.1 % 6 = 3) (n : ℕ) :
    3 * ((TouchBall e6H a0 (n + 1) \ TouchBall e6H a0 n).ncard : ℤ) = form_a6H (n + 1) := by
  rw [touch_shell_ncard e6H ha0]
  rcases h with h | h
  · exact count_6H_0 a0.1 h n
  · exact count_6H_3 a0.1 h n

/-- **6H, upper atoms of the first c bilayer and lower atoms of the second** (layers `≡ 1, 2 (mod 6)`): `3 a(n)` is the
quadratic `form_b6H n`, at every distance `n ≥ 1`. -/
theorem touch_count_b6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 1 ∨ a0.1 % 6 = 2) (n : ℕ) :
    3 * ((TouchBall e6H a0 (n + 1) \ TouchBall e6H a0 n).ncard : ℤ) = form_b6H (n + 1) := by
  rw [touch_shell_ncard e6H ha0]
  rcases h with h | h
  · exact count_6H_1 a0.1 h n
  · exact count_6H_2 a0.1 h n

/-- **6H, atoms of the h bilayers** (layers `≡ 4, 5 (mod 6)`): `3 a(n)` is the quadratic `form_h6H n`, at every distance
`n ≥ 6` (stated at `n + 1`, `n ≥ 5`). -/
theorem touch_count_h6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 4 ∨ a0.1 % 6 = 5) (n : ℕ) (hn : 5 ≤ n) :
    3 * ((TouchBall e6H a0 (n + 1) \ TouchBall e6H a0 n).ncard : ℤ) = form_h6H (n + 1) := by
  rw [touch_shell_ncard e6H ha0]
  rcases h with h | h
  · exact count_6H_4 a0.1 h n hn
  · exact count_6H_5 a0.1 h n hn

/-- 6H, atoms of the h bilayers: the counts at the distances `1` to `5`. -/
theorem touch_start_h6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 4 ∨ a0.1 % 6 = 5) :
    (TouchBall e6H a0 1 \ TouchBall e6H a0 0).ncard = 13 ∧ (TouchBall e6H a0 2 \ TouchBall e6H a0 1).ncard = 54 ∧
    (TouchBall e6H a0 3 \ TouchBall e6H a0 2).ncard = 130 ∧ (TouchBall e6H a0 4 \ TouchBall e6H a0 3).ncard = 245 ∧
    (TouchBall e6H a0 5 \ TouchBall e6H a0 4).ncard = 401 := by
  have e0 : (TouchBall e6H a0 1 \ TouchBall e6H a0 0).ncard = (Ball e6H a0.1 1 \ Ball e6H a0.1 0).ncard :=
    touch_shell_ncard e6H ha0 0
  have e1 : (TouchBall e6H a0 2 \ TouchBall e6H a0 1).ncard = (Ball e6H a0.1 2 \ Ball e6H a0.1 1).ncard :=
    touch_shell_ncard e6H ha0 1
  have e2 : (TouchBall e6H a0 3 \ TouchBall e6H a0 2).ncard = (Ball e6H a0.1 3 \ Ball e6H a0.1 2).ncard :=
    touch_shell_ncard e6H ha0 2
  have e3 : (TouchBall e6H a0 4 \ TouchBall e6H a0 3).ncard = (Ball e6H a0.1 4 \ Ball e6H a0.1 3).ncard :=
    touch_shell_ncard e6H ha0 3
  have e4 : (TouchBall e6H a0 5 \ TouchBall e6H a0 4).ncard = (Ball e6H a0.1 5 \ Ball e6H a0.1 4).ncard :=
    touch_shell_ncard e6H ha0 4
  rw [e0, e1, e2, e3, e4]
  rcases h with h | h
  · have h0 : 4 * ((Ball e6H a0.1 1 \ Ball e6H a0.1 0).ncard : ℤ) = 52 := cnts_6H_4_0 a0.1 h
    have h1 : 4 * ((Ball e6H a0.1 2 \ Ball e6H a0.1 1).ncard : ℤ) = 216 := cnts_6H_4_1 a0.1 h
    have h2 : 4 * ((Ball e6H a0.1 3 \ Ball e6H a0.1 2).ncard : ℤ) = 520 := cnts_6H_4_2 a0.1 h
    have h3 : 4 * ((Ball e6H a0.1 4 \ Ball e6H a0.1 3).ncard : ℤ) = 980 := cnts_6H_4_3 a0.1 h
    have h4 : 4 * ((Ball e6H a0.1 5 \ Ball e6H a0.1 4).ncard : ℤ) = 1604 := cnts_6H_4_4 a0.1 h
    omega
  · have h0 : 4 * ((Ball e6H a0.1 1 \ Ball e6H a0.1 0).ncard : ℤ) = 52 := cnts_6H_5_0 a0.1 h
    have h1 : 4 * ((Ball e6H a0.1 2 \ Ball e6H a0.1 1).ncard : ℤ) = 216 := cnts_6H_5_1 a0.1 h
    have h2 : 4 * ((Ball e6H a0.1 3 \ Ball e6H a0.1 2).ncard : ℤ) = 520 := cnts_6H_5_2 a0.1 h
    have h3 : 4 * ((Ball e6H a0.1 4 \ Ball e6H a0.1 3).ncard : ℤ) = 980 := cnts_6H_5_3 a0.1 h
    have h4 : 4 * ((Ball e6H a0.1 5 \ Ball e6H a0.1 4).ncard : ℤ) = 1604 := cnts_6H_5_4 a0.1 h
    omega

/-- Control: the atoms of the h bilayers of 4H do not have the form of the atoms of the c bilayers. -/
theorem control_hex4H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e4H a0) (h : a0.1 % 4 = 2 ∨ a0.1 % 4 = 3) :
    ¬ ∀ n : ℕ, 4 * ((TouchBall e4H a0 (n + 1) \ TouchBall e4H a0 n).ncard : ℤ) = form_cub4H (n + 1) := by
  intro hc
  have h1 := hc 0
  rw [touch_count_hex4H ha0 h 0] at h1
  norm_num [form_hex4H, form_cub4H] at h1

/-- Control: the atoms of the c bilayers of 4H do not have the form of the atoms of the h bilayers. -/
theorem control_cub4H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e4H a0) (h : a0.1 % 4 = 0 ∨ a0.1 % 4 = 1) :
    ¬ ∀ n : ℕ, 4 * ((TouchBall e4H a0 (n + 1) \ TouchBall e4H a0 n).ncard : ℤ) = form_hex4H (n + 1) := by
  intro hc
  have h1 := hc 0
  rw [touch_count_cub4H ha0 h 0] at h1
  norm_num [form_hex4H, form_cub4H] at h1

/-- Control: the first kind of atoms of 6H does not have the form of the second. -/
theorem control_a6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 0 ∨ a0.1 % 6 = 3) :
    ¬ ∀ n : ℕ, 3 * ((TouchBall e6H a0 (n + 1) \ TouchBall e6H a0 n).ncard : ℤ) = form_b6H (n + 1) := by
  intro hc
  have h1 := hc 0
  rw [touch_count_a6H ha0 h 0] at h1
  norm_num [form_a6H, form_b6H] at h1

/-- Control: the second kind of atoms of 6H does not have the form of the first. -/
theorem control_b6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 1 ∨ a0.1 % 6 = 2) :
    ¬ ∀ n : ℕ, 3 * ((TouchBall e6H a0 (n + 1) \ TouchBall e6H a0 n).ncard : ℤ) = form_a6H (n + 1) := by
  intro hc
  have h1 := hc 0
  rw [touch_count_b6H ha0 h 0] at h1
  norm_num [form_a6H, form_b6H] at h1

/-- Control: the atoms of the h bilayers of 6H do not have the form of the first kind, also from distance 6 on. -/
theorem control_h6H {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e6H a0) (h : a0.1 % 6 = 4 ∨ a0.1 % 6 = 5) :
    ¬ ∀ n : ℕ, 5 ≤ n → 3 * ((TouchBall e6H a0 (n + 1) \ TouchBall e6H a0 n).ncard : ℤ) = form_a6H (n + 1) := by
  intro hc
  have h1 := hc 6 (by norm_num)
  rw [touch_count_h6H ha0 h 6 (by norm_num)] at h1
  norm_num [form_a6H, form_h6H] at h1

end StackingGeometry
