module

public import Mathlib
public import DictoHeptahedra.Glue

/-!
# The Penta-die is not a Goldberg cage at any skin (arithmetic part)

DICTO's Penta-die (#35): its skin `n` build network has `360 (n + 1) ^ 2` vertices, while a Goldberg cage
`GC(h, k)[C20]` has `20 T` vertices with `T = h ^ 2 + h k + k ^ 2`. Equality would need
`h ^ 2 + h k + k ^ 2 = 18 (n + 1) ^ 2`, which has no solution: `x ^ 2 + x y + y ^ 2 = 2 c ^ 2` forces `c = 0`
(2-adic descent). So no build of 360 cones, whatever its coordinates, has at any skin the bond network of a graph
with `20 T` vertices (`pentaDie_not_cage`).
-/

@[expose] public section

namespace DictoHeptahedraProof

lemma odd_sq_form (x y : ℕ) (h : (x ^ 2 + x * y + y ^ 2) % 2 = 0) : x % 2 = 0 ∧ y % 2 = 0 := by
  have h2 : (x % 2 * (x % 2) + x % 2 * (y % 2) + y % 2 * (y % 2)) % 2 = 0 := by
    rw [← h]; simp only [pow_two, Nat.add_mod, Nat.mul_mod, Nat.mod_mod]
  rcases Nat.mod_two_eq_zero_or_one x with hx | hx <;> rcases Nat.mod_two_eq_zero_or_one y with hy | hy <;>
    simp [hx, hy] at h2 ⊢

/-- `x ^ 2 + x y + y ^ 2 = 2 c ^ 2` has no solution in natural numbers with `c ≠ 0`. -/
theorem eisenstein_two_sq : ∀ c x y : ℕ, x ^ 2 + x * y + y ^ 2 = 2 * c ^ 2 → c = 0 := by
  intro c
  induction c using Nat.strong_induction_on with
  | _ c ih =>
    intro x y h
    obtain ⟨hx, hy⟩ := odd_sq_form x y (by rw [h]; simp)
    obtain ⟨a, rfl⟩ : ∃ a, x = 2 * a := ⟨x / 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, y = 2 * b := ⟨y / 2, by omega⟩
    have hc : c ^ 2 = 2 * (a ^ 2 + a * b + b ^ 2) := by linarith [h]
    have hc2 : c % 2 = 0 := by
      have : (c % 2) * (c % 2) % 2 = 0 := by
        rw [← Nat.mul_mod, ← pow_two, hc]; simp
      rcases Nat.mod_two_eq_zero_or_one c with h' | h' <;> simp [h'] at this ⊢
    obtain ⟨c', rfl⟩ : ∃ c', c = 2 * c' := ⟨c / 2, by omega⟩
    have h' : a ^ 2 + a * b + b ^ 2 = 2 * c' ^ 2 := by linarith [hc]
    rcases Nat.eq_zero_or_pos c' with h0 | h0
    · rw [h0]
    · exact absurd (ih c' (by omega) a b h') (by omega)

/-- **The Penta-die is never a Goldberg cage by vertex count**: `h ^ 2 + h k + k ^ 2 = 18 (n + 1) ^ 2` has no
solution in natural numbers, for any `n`. -/
theorem pentaDie_T_impossible (n h k : ℕ) : h ^ 2 + h * k + k ^ 2 ≠ 18 * (n + 1) ^ 2 := fun H => by
  have := eisenstein_two_sq (3 * (n + 1)) h k (by rw [H]; ring)
  omega

/-- The same in vertex counts: the skin-`n` Penta-die network's `360 (n + 1) ^ 2` vertices are never `20 T`. -/
theorem pentaDie_not_20T (n h k : ℕ) : 360 * (n + 1) ^ 2 ≠ 20 * (h ^ 2 + h * k + k ^ 2) := fun H =>
  pentaDie_T_impossible n h k (by omega)

/-- **No 360-cone build is a Goldberg cage at any skin**: for any steps `s` of `360` cones (the Penta-die build has 360),
any skin `n` and any graph `G` with `20 (h ^ 2 + h k + k ^ 2)` vertices, the bond graph of skin `n` is not isomorphic to
`G`. -/
theorem pentaDie_not_cage {V : Type*} [AddCommGroup V] [Module ℝ V] (s : Fin 360 → Fin 3 → V) (n h k : ℕ)
    {W : Type*} [Fintype W] (G : SimpleGraph W) (hW : Fintype.card W = 20 * (h ^ 2 + h * k + k ^ 2)) :
    IsEmpty (bondGraph s n ≃g G) :=
  ⟨fun e => by
    have hc := Fintype.card_congr e.toEquiv
    rw [Fintype.card_coe, card_skinMembers, hW] at hc
    exact pentaDie_not_20T n h k hc⟩

end DictoHeptahedraProof
