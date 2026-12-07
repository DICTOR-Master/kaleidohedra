import Mathlib

/-!
# The count of Theorem 2 (central paper "DICTO Heptahedra in Every Lattice Cell")

Combinatorial core of the bound "at most half the cell's edges". For one pair of opposite faces F_v, F_{-v} of a lattice's Voronoi cell,
the group {1, R_v, -1, -R_v} (R_v the half-turn about the line through the centre and v/2) consists of isometries fixing the cell centre,
the kept corner; it permutes the pair's 2k heptahedra (k = edges of F_v), freely, and pieces in one orbit are congruent (mirror images
counted together). Geometric facts enter as hypotheses: `hfree` (free action) and `hinv` (the kind is constant on orbits).
`kinds_mul_card_le`: kinds × |G| ≤ pieces; so with |G| = 4 and 2k pieces, kinds ≤ k/2 (`pair_bound`); summed over the pairs,
whose k add up to the number of edges E, the kinds number at most E/2 (`total_bound`). With Claude (Anthropic).
-/

namespace DictoLattice

open Finset

/-- An invariant of a free action takes at most |X| / |G| values. -/
theorem kinds_mul_card_le {G X Y : Type*} [Group G] [Fintype G] [MulAction G X] [Fintype X] [DecidableEq Y]
    (hfree : ∀ (g : G) (x : X), g • x = x → g = 1)
    (f : X → Y) (hinv : ∀ (g : G) (x : X), f (g • x) = f x) :
    (univ.image f).card * Fintype.card G ≤ Fintype.card X := by
  classical
  have hpick : ∀ y : (univ.image f), ∃ x, f x = y.1 := fun y => by
    obtain ⟨x, -, hx⟩ := mem_image.mp y.2; exact ⟨x, hx⟩
  choose s hs using hpick
  have hinj : Function.Injective (fun p : (univ.image f) × G => p.2 • s p.1) := by
    rintro ⟨y, g⟩ ⟨y', g'⟩ h
    simp only at h
    have hy : y = y' := by
      apply Subtype.ext
      rw [← hs y, ← hs y', ← hinv g (s y), ← hinv g' (s y'), h]
    subst hy
    have h1 : (g'⁻¹ * g) • s y = s y := by rw [mul_smul, h, inv_smul_smul]
    have h2 : g' = g := inv_mul_eq_one.mp (hfree _ _ h1)
    rw [h2]
  have := Fintype.card_le_of_injective _ hinj
  simpa [Fintype.card_prod, Fintype.card_coe] using this

/-- One face pair: a free action of a group of order four on the pair's 2k pieces leaves at most k/2 kinds. -/
theorem pair_bound {G X Y : Type*} [Group G] [Fintype G] [MulAction G X] [Fintype X] [DecidableEq Y] (k : ℕ)
    (hG : Fintype.card G = 4) (hX : Fintype.card X = 2 * k)
    (hfree : ∀ (g : G) (x : X), g • x = x → g = 1)
    (f : X → Y) (hinv : ∀ (g : G) (x : X), f (g • x) = f x) :
    2 * (univ.image f).card ≤ k := by
  have := kinds_mul_card_le hfree f hinv
  rw [hG, hX] at this; omega

/-- All face pairs: if each pair i has at most k_i / 2 kinds and the k_i add up to E, there are at most E / 2 kinds in all. -/
theorem total_bound {ι : Type*} (P : Finset ι) (kinds k : ι → ℕ) (E : ℕ) (hE : ∑ i ∈ P, k i = E)
    (h : ∀ i ∈ P, 2 * kinds i ≤ k i) : 2 * ∑ i ∈ P, kinds i ≤ E := by
  rw [mul_sum, ← hE]; exact sum_le_sum h

end DictoLattice
