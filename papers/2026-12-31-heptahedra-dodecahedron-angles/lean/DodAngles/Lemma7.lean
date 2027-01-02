import Mathlib

/-!
# Lemma 7(i): the golden maps `A`, `B` as lattice points

For the linear pairs with the maps `A` and `B` of Table 1, `N(S, S′)` counts the primitive triples `t = (a, b, c)`
with `a, c ≥ 1`, `b > c`, `a + b + c = S` whose partner `Mt / cont(Mt)` has level `S′` (any further condition on
residues only lowers the count). The content of `Mt` divides `det M` (`9` for `A`, `18` for `B`), by the adjugate
identities `9·t = adj(A)·At`, `18·t = adj(B)·Bt` and primitivity (`contA_dvd`, `contB_dvd`). Hence:
`N(S, S′) = 0` unless `S < 3S′` and `S′ < 6S` (for `A`), `5S < 18S′` and `S′ < 6S` (for `B`); and
`N(S, S′) ≤ 10 S`, `≤ 30 min(S, S′)` (for `A`), `N(S, S′) ≤ 19 S`, `≤ 70 min(S, S′)` (for `B`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma7

/-- The window of a golden pair at level `S`: primitive `(a, b, c)`, `a, c ≥ 1`, `b > c`, sum `S`. -/
def win (S : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (range (S + 1) ×ˢ range (S + 1) ×ˢ range (S + 1)).filter (fun t =>
    t.1 + t.2.1 + t.2.2 = S ∧ 1 ≤ t.1 ∧ 1 ≤ t.2.2 ∧ t.2.2 < t.2.1 ∧ Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1)

/-- The content of an integer vector. -/
def cont (e : ℤ × ℤ × ℤ) : ℕ := Int.gcd e.1 (Int.gcd e.2.1 e.2.2)

/-- `A t = (3a + 10c, 3b − 3c, 3b − 2c)`. -/
def entA (t : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ :=
  (3 * t.1 + 10 * t.2.2, 3 * t.2.1 - 3 * t.2.2, 3 * t.2.1 - 2 * t.2.2)
/-- `B t = (4a + 10c, a + 3b − 2c, 3b − 3c)`. -/
def entB (t : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ :=
  (4 * t.1 + 10 * t.2.2, t.1 + 3 * t.2.1 - 2 * t.2.2, 3 * t.2.1 - 3 * t.2.2)

/-- The sums of the entries of `At`, `Bt`. -/
def levA (t : ℕ × ℕ × ℕ) : ℕ := 3 * t.1 + 6 * t.2.1 + 5 * t.2.2
def levB (t : ℕ × ℕ × ℕ) : ℕ := 5 * t.1 + 6 * t.2.1 + 5 * t.2.2

/-- `N(S, S′)` for `A`. -/
def NA (S S' : ℕ) : ℕ := ((win S).filter (fun t => levA t = cont (entA t) * S')).card
/-- `N(S, S′)` for `B`. -/
def NB (S S' : ℕ) : ℕ := ((win S).filter (fun t => levB t = cont (entB t) * S')).card

lemma mem_win {S : ℕ} {t : ℕ × ℕ × ℕ} : t ∈ win S ↔
    t.1 + t.2.1 + t.2.2 = S ∧ 1 ≤ t.1 ∧ 1 ≤ t.2.2 ∧ t.2.2 < t.2.1 ∧ Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1 := by
  unfold win
  simp only [mem_filter, mem_product, mem_range]
  constructor
  · exact fun h => h.2
  · intro h; exact ⟨⟨by omega, by omega, by omega⟩, h⟩

lemma cont_dvd (e : ℤ × ℤ × ℤ) : ((cont e : ℕ) : ℤ) ∣ e.1 ∧ ((cont e : ℕ) : ℤ) ∣ e.2.1 ∧ ((cont e : ℕ) : ℤ) ∣ e.2.2 := by
  unfold cont
  refine ⟨Int.gcd_dvd_left .., ?_, ?_⟩
  · exact dvd_trans (Int.gcd_dvd_right ..) (Int.gcd_dvd_left ..)
  · exact dvd_trans (Int.gcd_dvd_right ..) (Int.gcd_dvd_right ..)

/-- A common divisor of `k a`, `k b`, `k c` with `gcd(a, b, c) = 1` divides `k`. -/
lemma dvd_of_prim (g k a b c : ℕ) (hp : Nat.gcd a (Nat.gcd b c) = 1) (ha : (g : ℤ) ∣ (k * a : ℕ))
    (hb : (g : ℤ) ∣ (k * b : ℕ)) (hc : (g : ℤ) ∣ (k * c : ℕ)) : g ∣ k := by
  rw [Int.natCast_dvd_natCast] at ha hb hc
  have := Nat.dvd_gcd ha (Nat.dvd_gcd hb hc)
  rwa [Nat.gcd_mul_left, Nat.gcd_mul_left, hp, mul_one] at this

lemma contA_dvd {S : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ win S) : cont (entA t) ∣ 9 := by
  obtain ⟨-, -, -, hcb, hp⟩ := mem_win.1 ht
  obtain ⟨h1, h2, h3⟩ := cont_dvd (entA t)
  simp only [entA] at h1 h2 h3
  refine dvd_of_prim _ 9 t.1 t.2.1 t.2.2 hp ?_ ?_ ?_
  · have : ((9 * t.1 : ℕ) : ℤ) = 3 * (3 * t.1 + 10 * t.2.2) + 30 * (3 * t.2.1 - 3 * t.2.2) -
        30 * (3 * t.2.1 - 2 * t.2.2) := by push_cast; ring
    rw [this]; exact dvd_sub (dvd_add (dvd_mul_of_dvd_right h1 _) (dvd_mul_of_dvd_right h2 _)) (dvd_mul_of_dvd_right h3 _)
  · have : ((9 * t.2.1 : ℕ) : ℤ) = -6 * (3 * t.2.1 - 3 * t.2.2) + 9 * (3 * t.2.1 - 2 * t.2.2) := by push_cast; ring
    rw [this]; exact dvd_add (dvd_mul_of_dvd_right h2 _) (dvd_mul_of_dvd_right h3 _)
  · have : ((9 * t.2.2 : ℕ) : ℤ) = -9 * (3 * t.2.1 - 3 * t.2.2) + 9 * (3 * t.2.1 - 2 * t.2.2) := by push_cast; ring
    rw [this]; exact dvd_add (dvd_mul_of_dvd_right h2 _) (dvd_mul_of_dvd_right h3 _)

lemma contB_dvd {S : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ win S) : cont (entB t) ∣ 18 := by
  obtain ⟨-, -, -, hcb, hp⟩ := mem_win.1 ht
  obtain ⟨h1, h2, h3⟩ := cont_dvd (entB t)
  simp only [entB] at h1 h2 h3
  refine dvd_of_prim _ 18 t.1 t.2.1 t.2.2 hp ?_ ?_ ?_
  · have : ((18 * t.1 : ℕ) : ℤ) = -3 * (4 * t.1 + 10 * t.2.2) + 30 * (t.1 + 3 * t.2.1 - 2 * t.2.2) -
        30 * (3 * t.2.1 - 3 * t.2.2) := by push_cast; ring
    rw [this]; exact dvd_sub (dvd_add (dvd_mul_of_dvd_right h1 _) (dvd_mul_of_dvd_right h2 _)) (dvd_mul_of_dvd_right h3 _)
  · have : ((18 * t.2.1 : ℕ) : ℤ) = 3 * (4 * t.1 + 10 * t.2.2) - 12 * (t.1 + 3 * t.2.1 - 2 * t.2.2) +
        18 * (3 * t.2.1 - 3 * t.2.2) := by push_cast; ring
    rw [this]; exact dvd_add (dvd_sub (dvd_mul_of_dvd_right h1 _) (dvd_mul_of_dvd_right h2 _)) (dvd_mul_of_dvd_right h3 _)
  · have : ((18 * t.2.2 : ℕ) : ℤ) = 3 * (4 * t.1 + 10 * t.2.2) - 12 * (t.1 + 3 * t.2.1 - 2 * t.2.2) +
        12 * (3 * t.2.1 - 3 * t.2.2) := by push_cast; ring
    rw [this]; exact dvd_add (dvd_sub (dvd_mul_of_dvd_right h1 _) (dvd_mul_of_dvd_right h2 _)) (dvd_mul_of_dvd_right h3 _)

lemma cont_pos (e : ℤ × ℤ × ℤ) (h : e.1 ≠ 0) : 0 < cont e := Int.gcd_pos_of_ne_zero_left _ h

lemma contA_pos {S : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ win S) : 0 < cont (entA t) := by
  obtain ⟨-, h1, -⟩ := mem_win.1 ht
  exact cont_pos _ (by simp only [entA]; omega)

lemma contB_pos {S : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ win S) : 0 < cont (entB t) := by
  obtain ⟨-, h1, -⟩ := mem_win.1 ht
  exact cont_pos _ (by simp only [entB]; omega)

/-- **Lemma 7(i), ratio, map `A`.** -/
theorem NA_ratio (S S' : ℕ) (h : NA S S' ≠ 0) : S < 3 * S' ∧ S' < 6 * S := by
  obtain ⟨t, ht⟩ := card_ne_zero.1 h
  rw [mem_filter] at ht
  obtain ⟨hw, hl⟩ := ht
  obtain ⟨hs, h1, h3, hcb, -⟩ := mem_win.1 hw
  have hg := Nat.le_of_dvd (by norm_num) (contA_dvd hw)
  have hg0 := contA_pos hw
  unfold levA at hl
  generalize cont (entA t) = g at hl hg hg0
  interval_cases g <;> omega

/-- **Lemma 7(i), ratio, map `B`.** -/
theorem NB_ratio (S S' : ℕ) (h : NB S S' ≠ 0) : 5 * S < 18 * S' ∧ S' < 6 * S := by
  obtain ⟨t, ht⟩ := card_ne_zero.1 h
  rw [mem_filter] at ht
  obtain ⟨hw, hl⟩ := ht
  obtain ⟨hs, h1, h3, hcb, -⟩ := mem_win.1 hw
  have hg := Nat.le_of_dvd (by norm_num) (contB_dvd hw)
  have hg0 := contB_pos hw
  unfold levB at hl
  generalize cont (entB t) = g at hl hg hg0
  interval_cases g <;> omega

/-- **Lemma 7(i), count, map `A`.** -/
theorem NA_le (S S' : ℕ) : NA S S' ≤ 10 * S := by
  unfold NA
  have := card_le_card_of_injOn (fun t => (cont (entA t), t.2.2))
    (s := (win S).filter (fun t => levA t = cont (entA t) * S')) (t := range 10 ×ˢ range S) ?_ ?_
  · simpa [card_product, card_range] using this
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hs, h1, h3, hcb, -⟩ := mem_win.1 ht.1
    have hg := Nat.le_of_dvd (by norm_num) (contA_dvd ht.1)
    simp only [coe_product, coe_range, Set.mem_prod, Set.mem_Iio]
    omega
  · intro t ht u hu he
    simp only [coe_filter, Set.mem_setOf_eq] at ht hu
    simp only [Prod.mk.injEq] at he
    obtain ⟨hs, -⟩ := mem_win.1 ht.1
    obtain ⟨hs', -⟩ := mem_win.1 hu.1
    have hl := ht.2; have hl' := hu.2
    rw [he.1] at hl
    unfold levA at hl hl'
    have he2 := he.2
    obtain ⟨a, b, c⟩ := t; obtain ⟨a', b', c'⟩ := u
    simp only at hs hs' hl hl' he2 ⊢
    have : 3 * a + 6 * b + 5 * c = 3 * a' + 6 * b' + 5 * c' := by rw [hl, hl']
    simp only [Prod.mk.injEq]
    omega

/-- **Lemma 7(i), count, map `B`.** -/
theorem NB_le (S S' : ℕ) : NB S S' ≤ 19 * S := by
  unfold NB
  have := card_le_card_of_injOn (fun t => (cont (entB t), t.2.2))
    (s := (win S).filter (fun t => levB t = cont (entB t) * S')) (t := range 19 ×ˢ range S) ?_ ?_
  · simpa [card_product, card_range] using this
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hs, h1, h3, hcb, -⟩ := mem_win.1 ht.1
    have hg := Nat.le_of_dvd (by norm_num) (contB_dvd ht.1)
    simp only [coe_product, coe_range, Set.mem_prod, Set.mem_Iio]
    omega
  · intro t ht u hu he
    simp only [coe_filter, Set.mem_setOf_eq] at ht hu
    simp only [Prod.mk.injEq] at he
    obtain ⟨hs, -⟩ := mem_win.1 ht.1
    obtain ⟨hs', -⟩ := mem_win.1 hu.1
    have hl := ht.2; have hl' := hu.2
    rw [he.1] at hl
    unfold levB at hl hl'
    have he2 := he.2
    obtain ⟨a, b, c⟩ := t; obtain ⟨a', b', c'⟩ := u
    simp only at hs hs' hl hl' he2 ⊢
    have : 5 * a + 6 * b + 5 * c = 5 * a' + 6 * b' + 5 * c' := by rw [hl, hl']
    simp only [Prod.mk.injEq]
    omega

/-- **Lemma 7(i) for `A`**: `N(S, S′) ≤ 30 min(S, S′)`. -/
theorem NA_le_min (S S' : ℕ) : NA S S' ≤ 30 * min S S' := by
  by_cases h : NA S S' = 0
  · rw [h]; exact Nat.zero_le _
  · have hr := NA_ratio S S' h
    have := NA_le S S'
    rcases le_total S S' with hss | hss
    · rw [min_eq_left hss]; omega
    · rw [min_eq_right hss]; omega

/-- **Lemma 7(i) for `B`**: `N(S, S′) ≤ 70 min(S, S′)`. -/
theorem NB_le_min (S S' : ℕ) : NB S S' ≤ 70 * min S S' := by
  by_cases h : NB S S' = 0
  · rw [h]; exact Nat.zero_le _
  · have hr := NB_ratio S S' h
    have := NB_le S S'
    rcases le_total S S' with hss | hss
    · rw [min_eq_left hss]; omega
    · rw [min_eq_right hss]; omega

end DodAngles.Lemma7
