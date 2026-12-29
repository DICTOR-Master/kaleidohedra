module

public import GoldbergRevisited.ChiralPentaMulti
public import GoldbergRevisited.ChiralMultiCerts2

@[expose] public section

/-!
# Chirality at the ends of the ranges of 5-XIII-1 and 5-XIV-1 (paper #129)

The paper's ranges are open (`0 < k < h` for 5-XIII-1, `f > 0` for 5-XIV-1); the end points are other pieces:

* `g5XIII1_k0`: at `k = 0` the piece 5-XIII-1 is 5-XIII-0;
* at `k = h` it is a pyramid with five corners, `goldberg5XIII1_kh_chiral`: chiral for every `a ≥ 0`, `h > 0`
  (it is not congruent to the end `k = 0`, which has one achiral member);
* `g5XIV1_f0`: at `f = 0` the piece 5-XIV-1 is 5-XIV-0.

`goldberg5XIII1_chiral_closed`, `goldberg5XIV1_chiral_closed`: chirality on the closed ranges, with the exceptions
named.
-/

namespace GoldbergRevisited

open Set

namespace Multi

/-- at `k = 0` the piece 5-XIII-1 is the piece 5-XIII-0 -/
theorem g5XIII1_k0 (a h : ℝ) : goldberg5XIII1 a h 0 = goldberg5XIII0 a h := by
  rw [goldberg5XIII1, goldberg5XIII0]
  simp only [sub_zero, add_zero]
  congr 1
  ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto

/-- at `f = 0` the piece 5-XIV-1 is the piece 5-XIV-0 -/
theorem g5XIV1_f0 (p q : ℝ) : goldberg5XIV1 p q 0 = goldberg5XIV0 p q := by
  rw [goldberg5XIV1, goldberg5XIV0]
  simp only [add_zero]
  congr 1
  ext w; simp only [mem_insert_iff, mem_singleton_iff]; tauto

/-- the corners of 5-XIII-1 at `k = h` -/
noncomputable def c5XIII1kh (a h : ℝ) : Fin 5 → Space :=
  ![!₂[0, 0, 0], !₂[1, 0, a], !₂[1 / 2, √3 / 2, 2 * a], !₂[0, 0, (3 * a + h) / 2], !₂[1 / 2, √3 / 2, 2 * a + h]]

theorem g5XIII1kh_hull (a h : ℝ) : goldberg5XIII1 a h h = convexHull ℝ (range (c5XIII1kh a h)) := by
  rw [range_five, goldberg5XIII1]
  simp only [add_sub_cancel_right]
  congr 1
  ext w; simp only [c5XIII1kh, mem_insert_iff, mem_singleton_iff]; simp; tauto

/-- **the end `k = h` of 5-XIII-1 is chiral**, for every `a ≥ 0`, `h > 0` (no exception) -/
theorem goldberg5XIII1_kh_chiral (a h : ℝ) (ha : 0 ≤ a) (hh : 0 < h) :
    ¬ Achiral (goldberg5XIII1 a h h) := by
  have h2 : (√2 : ℝ) * √2 = 2 := Real.mul_self_sqrt (by norm_num)
  have s2 : (0 : ℝ) < √2 := by positivity
  rcases ha.eq_or_lt with ha0 | ha0
  · replace ha0 : a = 0 := ha0.symm
    have hu : 0 < h - 3 * a := by rw [ha0]; linarith
    exact chiral5M bxM5XIII1khpa0 trM5XIII1khpa0 (t := ![a, h - 3 * a, 0]) (by boxM bxM5XIII1khpa0)
      hexL det_hexL_pos gH one_pos gH_form cpM5XIII1khp wM5XIII1khp trM5XIII1khpa0_check (c5XIII1kh a h)
      (by hexM_corners c5XIII1kh cpM5XIII1khp) (g5XIII1kh_hull _ _)
  rcases lt_trichotomy h (3 * a) with hlt | heq | hgt
  · have hu : 0 < a - h / 3 := by linarith
    exact chiral5M bxM5XIII1khm trM5XIII1khm (t := ![h, a - h / 3, 0]) (by boxM bxM5XIII1khm)
      hexL det_hexL_pos gH one_pos gH_form cpM5XIII1khm wM5XIII1khm trM5XIII1khm_check (c5XIII1kh a h)
      (by hexM_corners c5XIII1kh cpM5XIII1khm) (g5XIII1kh_hull _ _)
  · subst heq
    have hc : ∀ i, c5XIII1kh a (3 * a) i = hexZ (pv3 (cpM5XIII1khL i) ![2 * √2 * a, 0, 0]) := by
      intro i; fin_cases i <;> ext k <;> fin_cases k <;>
        simp [c5XIII1kh, cpM5XIII1khL, hexZ_apply, hexZLin, colMap_apply, ev3_eq, e3, e2] <;> nlinarith [h2]
    have hpos : 0 < 2 * √2 * a := by positivity
    exact chiral5M bxM5XIII1khL trM5XIII1khL (t := ![2 * √2 * a, 0, 0]) (by boxM bxM5XIII1khL)
      hexZ det_hexZ_pos gL one_pos gL_form cpM5XIII1khL wM5XIII1khL trM5XIII1khL_check (c5XIII1kh a (3 * a)) hc
      (g5XIII1kh_hull _ _)
  · have hu : 0 < h - 3 * a := by linarith
    exact chiral5M bxM5XIII1khp trM5XIII1khp (t := ![a, h - 3 * a, 0]) (by boxM bxM5XIII1khp)
      hexL det_hexL_pos gH one_pos gH_form cpM5XIII1khp wM5XIII1khp trM5XIII1khp_check (c5XIII1kh a h)
      (by hexM_corners c5XIII1kh cpM5XIII1khp) (g5XIII1kh_hull _ _)

/-- **5-XIII-1 on the closed range** `0 ≤ a`, `0 ≤ k ≤ h`, `0 < h`: chiral except the right prism `a = 0`, `h = 2 k`
and the end piece `k = 0` at `a, h = √2/4, 3√2/4` -/
theorem goldberg5XIII1_chiral_closed (a h k : ℝ) (ha : 0 ≤ a) (hh : 0 < h) (hk0 : 0 ≤ k) (hkh : k ≤ h)
    (hne1 : ¬ (a = 0 ∧ h = 2 * k)) (hne2 : ¬ (a = √2 / 4 ∧ h = 3 * √2 / 4 ∧ k = 0)) :
    ¬ Achiral (goldberg5XIII1 a h k) := by
  rcases hk0.eq_or_lt with e | hk
  · subst e
    rw [g5XIII1_k0]
    exact goldberg5XIII0_chiral a h ha hh fun e => hne2 ⟨e.1, e.2, rfl⟩
  rcases hkh.eq_or_lt with e | hk'
  · subst e
    exact goldberg5XIII1_kh_chiral a k ha hh
  · exact goldberg5XIII1_chiral a h k ha hk hk' hne1

/-- **5-XIV-1 on the closed range** `0 ≤ p, q, f`, `0 < p + q`: chiral except `p = q = √2/4`, `f = 0` -/
theorem goldberg5XIV1_chiral_closed (p q f : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hpq : 0 < p + q) (hf : 0 ≤ f)
    (hne : ¬ (p = √2 / 4 ∧ q = √2 / 4 ∧ f = 0)) : ¬ Achiral (goldberg5XIV1 p q f) := by
  rcases hf.eq_or_lt with e | hf'
  · subst e
    rw [g5XIV1_f0]
    exact goldberg5XIV0_chiral p q hp hq hpq fun e => hne ⟨e.1, e.2, rfl⟩
  · exact goldberg5XIV1_chiral p q f hp hq hpq hf'

end Multi

end GoldbergRevisited
