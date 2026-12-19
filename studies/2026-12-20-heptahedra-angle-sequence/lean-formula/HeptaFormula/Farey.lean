import Mathlib

/-!
# Heptahedra angle formula: the counting step

In a cone of the body that holds the axis corner, a node is `al • A + be • u + ga • v` (`A` on the axis), so its angle round
the axis is the direction of `be • u + ga • v` in the plane across the axis. Three general facts carry the formula:

* `axis_cone_same_angle`: for independent `u`, `v`, two such nodes have the same angle exactly when `be * ga' = be' * ga`;
* `red_eq_iff`: that holds exactly when the two pairs have the same reduced pair (`be : ga` in lowest terms);
* `card_coprime_pairs`: the reduced pairs `(p, q)`, `p, q ≥ 1`, with `p + q = m` number `φ(m)` (`m ≥ 2`),

so the distinct angles of a sector are counted by sums of Euler's totient over the range of `p + q`.

With Claude (Anthropic).
-/

namespace HeptaFormula

/-- The pair in lowest terms. -/
def red (p : ℕ × ℕ) : ℕ × ℕ := (p.1 / Nat.gcd p.1 p.2, p.2 / Nat.gcd p.1 p.2)

/-- Two nonzero pairs are proportional exactly when their reduced pairs are equal. -/
theorem red_eq_iff (b g b' g' : ℕ) (h : ¬ (b = 0 ∧ g = 0)) (h' : ¬ (b' = 0 ∧ g' = 0)) :
    red (b, g) = red (b', g') ↔ b * g' = b' * g := by
  have hd : 0 < Nat.gcd b g := Nat.pos_of_ne_zero (fun e => h (Nat.gcd_eq_zero_iff.mp e))
  have hd' : 0 < Nat.gcd b' g' := Nat.pos_of_ne_zero (fun e => h' (Nat.gcd_eq_zero_iff.mp e))
  obtain ⟨x, y, hc, hb, hg⟩ := Nat.exists_coprime b g
  obtain ⟨x', y', hc', hb', hg'⟩ := Nat.exists_coprime b' g'
  have r1 : red (b, g) = (x, y) := by
    show (b / Nat.gcd b g, g / Nat.gcd b g) = (x, y)
    rw [Nat.div_eq_of_eq_mul_left hd hb, Nat.div_eq_of_eq_mul_left hd hg]
  have r2 : red (b', g') = (x', y') := by
    show (b' / Nat.gcd b' g', g' / Nat.gcd b' g') = (x', y')
    rw [Nat.div_eq_of_eq_mul_left hd' hb', Nat.div_eq_of_eq_mul_left hd' hg']
  rw [r1, r2, Prod.mk.injEq]
  generalize Nat.gcd b g = d at hd hb hg
  generalize Nat.gcd b' g' = d' at hd' hb' hg'
  subst hb hg hb' hg'
  constructor
  · rintro ⟨rfl, rfl⟩
    ring
  · intro e
    have e2 : x * y' = x' * y := by
      apply Nat.eq_of_mul_eq_mul_right (Nat.mul_pos hd hd')
      calc x * y' * (d * d') = x * d * (y' * d') := by ring
        _ = x' * d' * (y * d) := e
        _ = x' * y * (d * d') := by ring
    have d1 : x ∣ x' := hc.dvd_of_dvd_mul_right (Dvd.intro y' e2)
    have d2 : x' ∣ x := hc'.dvd_of_dvd_mul_right (Dvd.intro y e2.symm)
    have ex : x = x' := Nat.dvd_antisymm d1 d2
    subst ex
    refine ⟨rfl, ?_⟩
    rcases Nat.eq_zero_or_pos x with rfl | hx
    · rw [Nat.coprime_zero_left] at hc hc'
      rw [hc, hc']
    · exact (Nat.eq_of_mul_eq_mul_left hx e2).symm

/-- In a cone holding the axis corner the angle of a node is fixed by `be : ga`: for independent `u`, `v` the vector
`be' • u + ga' • v` is a positive multiple of `be • u + ga • v` exactly when `be * ga' = be' * ga`. -/
theorem axis_cone_same_angle {V : Type*} [AddCommGroup V] [Module ℝ V] (u v : V)
    (hind : ∀ s t : ℝ, s • u + t • v = 0 → s = 0 ∧ t = 0)
    (b g b' g' : ℕ) (h : ¬ (b = 0 ∧ g = 0)) (h' : ¬ (b' = 0 ∧ g' = 0)) :
    (∃ t : ℝ, 0 < t ∧ (b' : ℝ) • u + (g' : ℝ) • v = t • ((b : ℝ) • u + (g : ℝ) • v)) ↔ b * g' = b' * g := by
  constructor
  · rintro ⟨t, -, e⟩
    have e0 : ((b' : ℝ) - t * b) • u + ((g' : ℝ) - t * g) • v = 0 := by
      have : ((b' : ℝ) - t * b) • u + ((g' : ℝ) - t * g) • v
          = ((b' : ℝ) • u + (g' : ℝ) • v) - t • ((b : ℝ) • u + (g : ℝ) • v) := by
        simp only [sub_smul, mul_smul, smul_add]
        abel
      rw [this, e, sub_self]
    obtain ⟨h1, h2⟩ := hind _ _ e0
    have h1' : (b' : ℝ) = t * b := by linarith
    have h2' : (g' : ℝ) = t * g := by linarith
    have : (b : ℝ) * g' = b' * g := by rw [h1', h2']; ring
    exact_mod_cast this
  · intro e
    have hs : (0 : ℝ) < (b : ℝ) + g := by
      have : 0 < b + g := by omega
      exact_mod_cast this
    have hs' : (0 : ℝ) < (b' : ℝ) + g' := by
      have : 0 < b' + g' := by omega
      exact_mod_cast this
    have eR : (b : ℝ) * g' = b' * g := by exact_mod_cast e
    refine ⟨((b' : ℝ) + g') / (b + g), div_pos hs' hs, ?_⟩
    have k1 : (b' : ℝ) = ((b' : ℝ) + g') / (b + g) * b := by
      field_simp
      linarith
    have k2 : (g' : ℝ) = ((b' : ℝ) + g') / (b + g) * g := by
      field_simp
      linarith
    rw [smul_add, smul_smul, smul_smul, ← k1, ← k2]

/-- The two together: same angle in an axis cone exactly when the reduced pairs agree. -/
theorem axis_cone_same_angle_iff_red {V : Type*} [AddCommGroup V] [Module ℝ V] (u v : V)
    (hind : ∀ s t : ℝ, s • u + t • v = 0 → s = 0 ∧ t = 0)
    (b g b' g' : ℕ) (h : ¬ (b = 0 ∧ g = 0)) (h' : ¬ (b' = 0 ∧ g' = 0)) :
    (∃ t : ℝ, 0 < t ∧ (b' : ℝ) • u + (g' : ℝ) • v = t • ((b : ℝ) • u + (g : ℝ) • v)) ↔ red (b, g) = red (b', g') := by
  rw [axis_cone_same_angle u v hind b g b' g' h h', red_eq_iff b g b' g' h h']

/-- The reduced pairs `(p, m - p)` with both entries at least 1 number `φ(m)`, for `m ≥ 2`. -/
theorem card_coprime_pairs (m : ℕ) (hm : 2 ≤ m) :
    ((Finset.range m).filter (fun p => 1 ≤ p ∧ Nat.Coprime p (m - p))).card = Nat.totient m := by
  rw [Nat.totient_eq_card_coprime]
  congr 1
  apply Finset.filter_congr
  intro p hp
  have hp' : p < m := Finset.mem_range.mp hp
  have key : Nat.Coprime p (m - p) ↔ Nat.Coprime p m := by
    have h0 := @Nat.coprime_add_self_right p (m - p)
    rw [Nat.sub_add_cancel hp'.le] at h0
    exact h0.symm
  constructor
  · rintro ⟨-, hc⟩
    exact (key.mp hc).symm
  · intro hc
    refine ⟨?_, key.mpr hc.symm⟩
    rcases Nat.eq_zero_or_pos p with rfl | hpos
    · rw [Nat.coprime_zero_right] at hc
      omega
    · exact hpos

end HeptaFormula
