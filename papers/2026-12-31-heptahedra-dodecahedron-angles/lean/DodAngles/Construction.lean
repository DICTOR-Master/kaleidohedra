import Mathlib

/-!
# The construction in the proof of Theorem 1 (paper, Section 7, `𝒬₀`)

For levels `S` and `S′ = 3S + R` with `gcd(S, S′) = 1`, `3 ∤ R` and `2S ≤ 5R ≤ 13S` (that is `0.4 S ≤ R ≤ 2.6 S`),
the triples `t = (a, b, c)` with `a + b + c = S`, `3b + 2c = R`, `c < R/5`, `c ≤ 3S − 3 − R` and `c ≥ 1` are
primitive, lie in the window `b > c > 0`, `a > 0` of the map `A` of Table 1, and their partners
`A t = (3a + 10c, 3b − 3c, 3b − 2c)` have content 1 and level `3a + 6b + 5c = S′`. There are at least `S/40 − 2`
of them (`S ≤ 40 (#T + 2)`, `card_cset`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Construction

/-- The admissible values of `c`. -/
def cset (S R : ℕ) : Finset ℕ :=
  (range S).filter (fun c => 1 ≤ c ∧ c % 3 = 2 * R % 3 ∧ 5 * c < R ∧ c + R + 3 ≤ 3 * S)

/-- The triple `(a, b, c)` for a value of `c`. -/
def tri (S R c : ℕ) : ℕ × ℕ × ℕ := (S - (R - 2 * c) / 3 - c, (R - 2 * c) / 3, c)

/-- The partner `A t` (Table 1). -/
def mapA (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (3 * t.1 + 10 * t.2.2, 3 * t.2.1 - 3 * t.2.2, 3 * t.2.1 - 2 * t.2.2)

/-- **The count.** -/
theorem card_cset (S R : ℕ) (hR3 : ¬ 3 ∣ R) (hlo : 2 * S ≤ 5 * R) (hhi : 5 * R ≤ 13 * S) :
    S ≤ 40 * ((cset S R).card + 2) := by
  by_cases hS : S < 81
  · omega
  set k := S / 40 - 1 with hk
  set c0 := 2 * R % 3 with hc0
  have hc01 : 1 ≤ c0 := by omega
  have hsub : (range k).image (fun j => c0 + 3 * j) ⊆ cset S R := by
    intro c hc
    obtain ⟨j, hj, rfl⟩ := mem_image.1 hc
    rw [mem_range] at hj
    simp only [cset, mem_filter, mem_range]
    omega
  have hinj : ((range k).image (fun j => c0 + 3 * j)).card = k :=
    (card_image_of_injective _ (fun x y (h : c0 + 3 * x = c0 + 3 * y) => by omega)).trans (card_range k)
  have := card_le_card hsub
  omega

/-- **The properties of each triple.** -/
theorem tri_props (S R c : ℕ) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) (hc : c ∈ cset S R) :
    let t := tri S R c
    t.1 + t.2.1 + t.2.2 = S ∧ 0 < t.1 ∧ t.2.2 < t.2.1 ∧ 0 < t.2.2 ∧ ¬ 3 ∣ t.2.2 ∧
      3 * t.1 + 6 * t.2.1 + 5 * t.2.2 = 3 * S + R ∧
      Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1 ∧
      Nat.gcd (mapA t).1 (Nat.gcd (mapA t).2.1 (mapA t).2.2) = 1 := by
  simp only [cset, mem_filter, mem_range] at hc
  obtain ⟨-, hc1, hcm, hc5, hcS⟩ := hc
  simp only [tri, mapA]
  set b := (R - 2 * c) / 3 with hb
  have hb3 : 3 * b = R - 2 * c := by omega
  set a := S - b - c with ha
  have hsum : a + b + c = S := by omega
  have hlev : 3 * a + 6 * b + 5 * c = 3 * S + R := by omega
  have hc3 : ¬ 3 ∣ c := by omega
  have hprim : Nat.gcd a (Nat.gcd b c) = 1 := by
    have h1 : Nat.gcd a (Nat.gcd b c) ∣ S := by
      rw [← hsum]
      exact dvd_add (dvd_add (Nat.gcd_dvd_left _ _) ((Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_left _ _)))
        ((Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_right _ _))
    have h2 : Nat.gcd a (Nat.gcd b c) ∣ 3 * S + R := by
      rw [← hlev]
      exact dvd_add (dvd_add (dvd_mul_of_dvd_right (Nat.gcd_dvd_left _ _) _)
        (dvd_mul_of_dvd_right ((Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_left _ _)) _))
        (dvd_mul_of_dvd_right ((Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_right _ _)) _)
    have := Nat.dvd_gcd h1 h2
    rw [hcop.gcd_eq_one] at this
    exact Nat.eq_one_of_dvd_one this
  refine ⟨hsum, by omega, by omega, by omega, hc3, hlev, hprim, ?_⟩
  set d := Nat.gcd (3 * a + 10 * c) (Nat.gcd (3 * b - 3 * c) (3 * b - 2 * c)) with hd
  have d1 : d ∣ 3 * a + 10 * c := Nat.gcd_dvd_left _ _
  have d2 : d ∣ 3 * b - 3 * c := (Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_left _ _)
  have d3 : d ∣ 3 * b - 2 * c := (Nat.gcd_dvd_right _ _).trans (Nat.gcd_dvd_right _ _)
  have dc : d ∣ c := by
    have := Nat.dvd_sub d3 d2
    rwa [show 3 * b - 2 * c - (3 * b - 3 * c) = c by omega] at this
  have d3b : d ∣ 3 * b := by
    have := dvd_add d2 (dvd_mul_of_dvd_right dc 3)
    rwa [show 3 * b - 3 * c + 3 * c = 3 * b by omega] at this
  have d3a : d ∣ 3 * a := by
    have := Nat.dvd_sub d1 (dvd_mul_of_dvd_right dc 10)
    rwa [show 3 * a + 10 * c - 10 * c = 3 * a by omega] at this
  have hd3 : Nat.Coprime d 3 := by
    rcases (Nat.coprime_or_dvd_of_prime Nat.prime_three d) with h | h
    · exact h.symm
    · exact absurd (h.trans dc) hc3
  have da : d ∣ a := hd3.dvd_of_dvd_mul_left d3a
  have db : d ∣ b := hd3.dvd_of_dvd_mul_left d3b
  exact Nat.eq_one_of_dvd_one (hprim ▸ Nat.dvd_gcd da (Nat.dvd_gcd db dc))

end DodAngles.Construction
