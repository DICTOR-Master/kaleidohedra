/-
Proved formulas of the distance-count study for the Johnson deltahedra builds (README Sections 3.1-3.4).
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).

* 3.1: A(n) = (9n² + 26n + 12 + [n odd])/4 mirror orbits (u2 ↔ u3) of the corners with u1 ≥ 1 (`four_orbitsA`), and
  A(n) = number of triples (Q, s, u1) over these corners, as 3.2 uses it (`card_keyA`).
* 3.2: J17 = N + A on the integer vectors (`distJ17_eq`, `four_distJ17`).
* 3.3: J51 cross-level lemma for n ≢ 2 mod 3 (`J51_cross`), R = N there (`J51_R_eq_N`), the witness for n = 3k + 2
  (`J51_witness`).
* 3.4: J84: the vector determines (Q, s, t) (`j84_eq_iff`); dist = |K ∪ K'| and dist + |K ∩ K'| = 2|K| with
  K = {(Q, s, u3)}, K' = {(Q, s, s − u3)} (`distJ84_eq`, `distJ84_add_inter`).
-/
import DeltahedraHeptahedra.Distances.Terms
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

theorem mem_C_swap {n x y z : ℕ} : (x, y, z) ∈ shellCorners n ↔ (x, z, y) ∈ shellCorners n := by
  rw [mem_shellCorners, mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3, mem_evenS, mem_hexS1, mem_hexS2,
    mem_hexS3]
  omega

/-! ### 3.1 A(n) -/

/-- corners with u1 ≥ 1 -/
def C1 (n : ℕ) : Finset P3 := (shellCorners n).filter (fun u => 1 ≤ u.1)
/-- the representative of the mirror orbit {u, (u1, u3, u2)} -/
def rep (u : P3) : P3 := (u.1, min u.2.1 u.2.2, max u.2.1 u.2.2)
/-- A(n): the number of mirror orbits (u2 ↔ u3) of the corners with u1 ≥ 1 -/
def orbitsA (n : ℕ) : ℕ := ((C1 n).image rep).card

def R (n : ℕ) : Finset P3 := (C1 n).filter (fun u => u.2.1 ≤ u.2.2)
def ltA (n : ℕ) : Finset P3 := (C1 n).filter (fun u => u.2.1 < u.2.2)
def gtA (n : ℕ) : Finset P3 := (C1 n).filter (fun u => u.2.2 < u.2.1)
def fixA (n : ℕ) : Finset P3 := (C1 n).filter (fun u => u.2.1 = u.2.2)

def swap23 (u : P3) : P3 := (u.1, u.2.2, u.2.1)

theorem swap23_inj : Function.Injective swap23 := by
  rintro ⟨a, b, c⟩ ⟨d, e, f⟩ h; simp only [swap23, Prod.mk.injEq] at h ⊢; omega

theorem mem_C1 {n x y z : ℕ} : (x, y, z) ∈ C1 n ↔ (x, y, z) ∈ shellCorners n ∧ 1 ≤ x := by
  simp only [C1, mem_filter]

theorem image_rep (n : ℕ) : (C1 n).image rep = R n := by
  ext ⟨x, y, z⟩
  simp only [R, mem_image, mem_filter, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, he⟩
    simp only [rep, Prod.mk.injEq] at he
    obtain ⟨rfl, rfl, rfl⟩ := he
    rw [mem_C1] at h ⊢
    rcases le_total b c with hbc | hbc
    · rw [min_eq_left hbc, max_eq_right hbc]; exact ⟨h, hbc⟩
    · rw [min_eq_right hbc, max_eq_left hbc]; exact ⟨⟨mem_C_swap.1 h.1, h.2⟩, hbc⟩
  · rintro ⟨h, hyz⟩
    exact ⟨x, y, z, h, by simp only [rep, min_eq_left hyz, max_eq_right hyz]⟩

theorem gtA_eq (n : ℕ) : gtA n = (ltA n).image swap23 := by
  ext ⟨x, y, z⟩
  simp only [gtA, ltA, mem_image, mem_filter, Prod.exists]
  constructor
  · rintro ⟨h, h2⟩
    rw [mem_C1] at h
    exact ⟨x, z, y, ⟨mem_C1.2 ⟨mem_C_swap.1 h.1, h.2⟩, h2⟩, rfl⟩
  · rintro ⟨a, b, c, ⟨h, h2⟩, he⟩
    simp only [swap23, Prod.mk.injEq] at he
    obtain ⟨rfl, rfl, rfl⟩ := he
    rw [mem_C1] at h ⊢
    exact ⟨⟨mem_C_swap.1 h.1, h.2⟩, h2⟩

theorem card_C1 (n : ℕ) : 2 * (C1 n).card = 9 * n ^ 2 + 21 * n + 10 := by
  have h : shellCorners n = C1 n ∪ wallS1 n := by
    ext ⟨x, y, z⟩
    by_cases hm : (x, y, z) ∈ shellCorners n <;> simp [C1, wallS1, hm]; omega
  have hc := congrArg Finset.card h
  rw [card_union_disj, card_wallS1] at hc
  · have := card_shellCorners n; omega
  · rintro ⟨x, y, z⟩ h1 h2; simp only [C1, wallS1, mem_filter] at h1 h2; omega

theorem card_C1_split (n : ℕ) : (C1 n).card = 2 * (ltA n).card + (fixA n).card := by
  have h : C1 n = ltA n ∪ fixA n ∪ gtA n := by
    ext ⟨x, y, z⟩
    by_cases hm : (x, y, z) ∈ C1 n <;> simp [ltA, fixA, gtA, hm]; omega
  have hg : (gtA n).card = (ltA n).card := by rw [gtA_eq, card_image_of_injective _ swap23_inj]
  rw [h, card_union_disj, card_union_disj, hg]
  · omega
  · rintro ⟨x, y, z⟩ h1 h2; simp only [ltA, fixA, mem_filter] at h1 h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; simp only [ltA, fixA, gtA, mem_union, mem_filter] at h1 h2; omega

theorem card_R_split (n : ℕ) : (R n).card = (ltA n).card + (fixA n).card := by
  have h : R n = ltA n ∪ fixA n := by
    ext ⟨x, y, z⟩
    by_cases hm : (x, y, z) ∈ C1 n <;> simp [R, ltA, fixA, hm]; omega
  rw [h, card_union_disj]
  rintro ⟨x, y, z⟩ h1 h2; simp only [ltA, fixA, mem_filter] at h1 h2; omega

/-- the corners with u1 ≥ 1 and u2 = u3, by level: 2n, 2n + 2, 2n + 4 (even), 2n + 1, 2n + 3 (u1 odd) -/
def F0 (n : ℕ) : Finset P3 := (range ((n + 1) / 2)).image (fun b => (2 * n - 4 * b, 2 * b, 2 * b))
def F1 (n : ℕ) : Finset P3 := (range ((n + 2) / 2)).image (fun b => (2 * n + 2 - 4 * b, 2 * b, 2 * b))
def F2 (n : ℕ) : Finset P3 := (range ((n + 1) / 2)).image (fun j => (2 * n - 4 * j, 2 * j + 2, 2 * j + 2))
def F3 (n : ℕ) : Finset P3 := (range (n / 2)).image (fun j => (2 * n - 4 * j - 3, 2 * j + 2, 2 * j + 2))
def F4 (n : ℕ) : Finset P3 := (range ((n + 1) / 2)).image (fun j => (2 * n - 4 * j - 1, 2 * j + 2, 2 * j + 2))

theorem mem_F0 {n x y z : ℕ} : (x, y, z) ∈ F0 n ↔ 2 ≤ x ∧ x % 2 = 0 ∧ y % 2 = 0 ∧ z = y ∧ x + 2 * y = 2 * n := by
  simp only [F0, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨b, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨y / 2, by omega, by omega, by omega, by omega⟩
theorem mem_F1 {n x y z : ℕ} : (x, y, z) ∈ F1 n ↔ 2 ≤ x ∧ x % 2 = 0 ∧ y % 2 = 0 ∧ z = y ∧ x + 2 * y = 2 * n + 2 := by
  simp only [F1, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨b, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨y / 2, by omega, by omega, by omega, by omega⟩
theorem mem_F2 {n x y z : ℕ} : (x, y, z) ∈ F2 n ↔
    2 ≤ x ∧ x % 2 = 0 ∧ 2 ≤ y ∧ y % 2 = 0 ∧ z = y ∧ x + 2 * y = 2 * n + 4 := by
  simp only [F2, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨b, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨y / 2 - 1, by omega, by omega, by omega, by omega⟩
theorem mem_F3 {n x y z : ℕ} : (x, y, z) ∈ F3 n ↔ x % 2 = 1 ∧ 2 ≤ y ∧ y % 2 = 0 ∧ z = y ∧ x + 2 * y = 2 * n + 1 := by
  simp only [F3, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨b, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨y / 2 - 1, by omega, by omega, by omega, by omega⟩
theorem mem_F4 {n x y z : ℕ} : (x, y, z) ∈ F4 n ↔ x % 2 = 1 ∧ 2 ≤ y ∧ y % 2 = 0 ∧ z = y ∧ x + 2 * y = 2 * n + 3 := by
  simp only [F4, mem_image, mem_range, Prod.mk.injEq]
  constructor
  · rintro ⟨b, h, rfl, rfl, rfl⟩; omega
  · intro h; exact ⟨y / 2 - 1, by omega, by omega, by omega, by omega⟩

theorem mem_fixA {n x y z : ℕ} : (x, y, z) ∈ fixA n ↔ (x, y, z) ∈ shellCorners n ∧ 1 ≤ x ∧ y = z := by
  simp only [fixA, C1, mem_filter, and_assoc]

theorem fixA_eq (n : ℕ) : fixA n = F0 n ∪ F1 n ∪ F2 n ∪ F3 n ∪ F4 n := by
  ext ⟨x, y, z⟩
  rw [mem_fixA, mem_union, mem_union, mem_union, mem_union, mem_F0, mem_F1, mem_F2, mem_F3, mem_F4, mem_shellCorners,
    mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3]
  constructor
  · rintro ⟨h, hx, hyz⟩
    rcases h with ⟨h1, h2, -, (⟨h4, h5⟩ | h4)⟩ | h | h | h
    · by_cases he : x / 2 + y / 2 + z / 2 = n
      · exact Or.inl (Or.inl (Or.inl (Or.inl (by omega))))
      · exact Or.inl (Or.inl (Or.inl (Or.inr (by omega))))
    · exact Or.inl (Or.inl (Or.inr (by omega)))
    · by_cases he : x / 2 + y / 2 + z / 2 = n
      · exact Or.inl (Or.inr (by omega))
      · exact Or.inr (by omega)
    · exfalso; omega
    · exfalso; omega
  · rintro ((((h | h) | h) | h) | h)
    · exact ⟨Or.inl (by omega), by omega, by omega⟩
    · exact ⟨Or.inl (by omega), by omega, by omega⟩
    · exact ⟨Or.inl (by omega), by omega, by omega⟩
    · exact ⟨Or.inr (Or.inl (by omega)), by omega, by omega⟩
    · exact ⟨Or.inr (Or.inl (by omega)), by omega, by omega⟩

theorem card_fixA (n : ℕ) : 2 * (fixA n).card = 5 * n + 2 + n % 2 := by
  have c0 : (F0 n).card = (n + 1) / 2 := by
    rw [F0, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c1 : (F1 n).card = (n + 2) / 2 := by
    rw [F1, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c2 : (F2 n).card = (n + 1) / 2 := by
    rw [F2, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c3 : (F3 n).card = n / 2 := by
    rw [F3, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have c4 : (F4 n).card = (n + 1) / 2 := by
    rw [F4, card_image_of_injective, card_range]; intro a b h; simp only [Prod.mk.injEq] at h; omega
  have d1 : ∀ p, p ∈ F0 n → p ∉ F1 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_F0] at h1; rw [mem_F1] at h2; omega
  have d2 : ∀ p, p ∈ F0 n ∪ F1 n → p ∉ F2 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_F0, mem_F1] at h1; rw [mem_F2] at h2; omega
  have d3 : ∀ p, p ∈ F0 n ∪ F1 n ∪ F2 n → p ∉ F3 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_F0, mem_F1, mem_F2] at h1; rw [mem_F3] at h2; omega
  have d4 : ∀ p, p ∈ F0 n ∪ F1 n ∪ F2 n ∪ F3 n → p ∉ F4 n := by
    rintro ⟨x, y, z⟩ h1 h2; rw [mem_union, mem_union, mem_union, mem_F0, mem_F1, mem_F2, mem_F3] at h1
    rw [mem_F4] at h2; omega
  rw [fixA_eq, card_union_disj d4, card_union_disj d3, card_union_disj d2, card_union_disj d1, c0, c1, c2, c3, c4]
  omega

/-- **README 3.1: A(n) = (9n² + 26n + 12 + [n odd])/4.** -/
theorem four_orbitsA (n : ℕ) : 4 * orbitsA n = 9 * n ^ 2 + 26 * n + 12 + n % 2 := by
  rw [orbitsA, image_rep]
  have h1 := card_C1 n; have h2 := card_C1_split n; have h3 := card_R_split n; have h4 := card_fixA n
  omega

/-- the triple (Q, s, u1) -/
def keyA (u : P3) : ℕ × ℕ × ℕ := (qf u, lev u, u.1)

theorem keyA_injOn (n : ℕ) : Set.InjOn keyA (R n) := by
  rintro ⟨x, y, z⟩ h1 ⟨x', y', z'⟩ h2 he
  rw [mem_coe, R, mem_filter] at h1 h2
  simp only [keyA, qf, lev, Prod.mk.injEq] at he
  obtain ⟨hq, hs, hx⟩ := he
  have hyz : y ≤ z := h1.2
  have hyz' : y' ≤ z' := h2.2
  have hsum : y + z = y' + z' := by omega
  have hsq : y ^ 2 + z ^ 2 = y' ^ 2 + z' ^ 2 := by rw [hx] at hq; omega
  have E : (y : ℤ) ^ 2 + (z : ℤ) ^ 2 - (y' : ℤ) ^ 2 - (z' : ℤ) ^ 2 = 0 := by
    have : ((y ^ 2 + z ^ 2 : ℕ) : ℤ) = ((y' ^ 2 + z' ^ 2 : ℕ) : ℤ) := by rw [hsq]
    push_cast at this; linarith
  have hz : (z : ℤ) = y' + z' - y := by omega
  rw [hz] at E
  have hm : ((y : ℤ) - y') * (y - z') * 2 = 0 := by linear_combination E
  have hy : y = y' := by
    rcases mul_eq_zero.1 hm with hm | hm
    · rcases mul_eq_zero.1 hm with hm | hm
      · omega
      · omega
    · omega
  have hz' : z = z' := by omega
  rw [hx, hy, hz']

/-- **A(n) as README 3.2 uses it: the number of triples (Q, s, u1) over the corners with u1 ≥ 1.** -/
theorem card_keyA (n : ℕ) : ((C1 n).image keyA).card = orbitsA n := by
  have h : (C1 n).image keyA = (R n).image keyA := by
    apply Subset.antisymm
    · intro k hk
      rw [mem_image] at hk ⊢
      obtain ⟨⟨x, y, z⟩, hu, rfl⟩ := hk
      rcases le_total y z with hyz | hyz
      · exact ⟨(x, y, z), mem_filter.2 ⟨hu, hyz⟩, rfl⟩
      · rw [mem_C1] at hu
        refine ⟨(x, z, y), mem_filter.2 ⟨mem_C1.2 ⟨mem_C_swap.1 hu.1, hu.2⟩, hyz⟩, ?_⟩
        exact Prod.ext (by simp only [keyA, qf]; ring) (Prod.ext (by simp only [keyA, lev]; ring) rfl)
    · exact image_subset_image (filter_subset _ _)
  rw [h, card_image_of_injOn (keyA_injOn n), orbitsA, image_rep]

/-! ### 3.2 J17 = N + A -/

/-- N(n): the number of pairs (Q, s) over C_n -/
def Npairs (n : ℕ) : ℕ := ((shellCorners n).image (fun u => (qf u, lev u))).card

theorem distJ17_eq (n : ℕ) : distJ17 n = Npairs n + ((C1 n).image keyA).card := by
  have hU : (shellCorners n).image vJ17a ∪ (shellCorners n).image vJ17b =
      (shellCorners n).image vJ17a ∪ (C1 n).image vJ17b := by
    ext k
    simp only [mem_union, mem_image]
    constructor
    · rintro (h | ⟨u, hu, rfl⟩)
      · exact Or.inl h
      · by_cases h1 : 1 ≤ u.1
        · exact Or.inr ⟨u, mem_filter.2 ⟨hu, h1⟩, rfl⟩
        · refine Or.inl ⟨u, hu, ?_⟩
          have : u.1 = 0 := by omega
          simp only [vJ17a, vJ17b, this]; simp
    · rintro (h | ⟨u, hu, rfl⟩)
      · exact Or.inl h
      · exact Or.inr ⟨u, (mem_filter.1 hu).1, rfl⟩
  have ha : (shellCorners n).image vJ17a =
      ((shellCorners n).image (fun u => (qf u, lev u))).image (fun p => ((4 * (p.1 : ℤ)), (0 : ℤ), (p.2 : ℤ) ^ 2)) := by
    rw [image_image]; rfl
  have hb : (C1 n).image vJ17b =
      ((C1 n).image keyA).image (fun p => (4 * (p.1 : ℤ), 4 * (p.2.2 : ℤ) * p.2.1, (p.2.1 : ℤ) ^ 2)) := by
    rw [image_image]; rfl
  have hF1 : Function.Injective (fun p : ℕ × ℕ => ((4 * (p.1 : ℤ)), (0 : ℤ), (p.2 : ℤ) ^ 2)) := by
    rintro ⟨q, s⟩ ⟨q', s'⟩ he
    simp only [Prod.mk.injEq] at he
    obtain ⟨e1, -, e3⟩ := he
    have hs2 : s ^ 2 = s' ^ 2 := by exact_mod_cast e3
    have hq : q = q' := by omega
    rw [hq, Nat.pow_left_injective (by norm_num) hs2]
  have hF2 : Set.InjOn (fun p : ℕ × ℕ × ℕ => (4 * (p.1 : ℤ), 4 * (p.2.2 : ℤ) * p.2.1, (p.2.1 : ℤ) ^ 2))
      ↑((C1 n).image keyA) := by
    rintro ⟨q, s, a⟩ h1 ⟨q', s', a'⟩ h2 he
    rw [mem_coe, mem_image] at h1 h2
    obtain ⟨⟨x, y, z⟩, hu, hk⟩ := h1
    simp only [keyA, qf, lev, Prod.mk.injEq] at hk
    rw [mem_C1] at hu
    simp only [Prod.mk.injEq] at he
    obtain ⟨e1, e2, e3⟩ := he
    have hq : q = q' := by omega
    have hs2 : s ^ 2 = s' ^ 2 := by exact_mod_cast e3
    have hs : s = s' := Nat.pow_left_injective (by norm_num) hs2
    subst hs
    have hsp : 0 < s := by omega
    have e2' : a * s = a' * s := by
      have : ((a * s : ℕ) : ℤ) = ((a' * s : ℕ) : ℤ) := by push_cast; linarith
      exact_mod_cast this
    rw [hq, Nat.eq_of_mul_eq_mul_right hsp e2']
  have hdisj : ∀ k, k ∈ (shellCorners n).image vJ17a → k ∉ (C1 n).image vJ17b := by
    intro k h1 h2
    rw [mem_image] at h1 h2
    obtain ⟨u, -, hu⟩ := h1
    obtain ⟨v, hv, he⟩ := h2
    rw [← hu] at he
    simp only [vJ17a, vJ17b, Prod.mk.injEq] at he
    obtain ⟨-, he, -⟩ := he
    have h1 : 1 ≤ v.1 := (mem_filter.1 hv).2
    have : (0 : ℤ) < 4 * (v.1 : ℤ) * (lev v : ℤ) := by
      have : 1 ≤ lev v := by simp only [lev]; omega
      positivity
    linarith
  rw [distJ17, hU, card_union_disj hdisj, ha, hb, card_image_of_injective _ hF1, card_image_of_injOn hF2, Npairs]

/-- **README 3.2: dist_J17(n) = N(n) + A(n), A(n) = (9n² + 26n + 12 + [n odd])/4.** -/
theorem four_distJ17 (n : ℕ) : 4 * distJ17 n = 4 * Npairs n + (9 * n ^ 2 + 26 * n + 12 + n % 2) := by
  rw [distJ17_eq, card_keyA, ← four_orbitsA]; ring

/-! ### 3.3 J51: the cross-level lemma -/

/-- 6Q + s² -/
def w51 (u : P3) : ℕ := 6 * qf u + lev u ^ 2

theorem w51_form {n : ℕ} {u : P3} (hu : u ∈ shellCorners n) : ∃ T d : ℕ,
    (d ≤ 2 ∧ lev u = 2 * (n + d) ∧ w51 u = 24 * T + 4 * (n + d) ^ 2) ∨
    (d ≤ 1 ∧ lev u = 2 * (n + d) + 1 ∧ w51 u = 24 * T + 6 + (2 * (n + d) + 1) ^ 2) := by
  obtain ⟨x, y, z⟩ := u
  rw [mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3] at hu
  simp only [w51, qf, lev]
  rcases hu with h | h | h | h
  · obtain ⟨a, rfl⟩ : ∃ a, x = 2 * a := ⟨x / 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, y = 2 * b := ⟨y / 2, by omega⟩
    obtain ⟨c, rfl⟩ : ∃ c, z = 2 * c := ⟨z / 2, by omega⟩
    obtain ⟨d, hd⟩ : ∃ d, a + b + c = n + d := ⟨a + b + c - n, by omega⟩
    refine ⟨a ^ 2 + b ^ 2 + c ^ 2, d, Or.inl ⟨by omega, by omega, ?_⟩⟩
    rw [← hd]; ring
  · obtain ⟨a, rfl⟩ : ∃ a, x = 2 * a + 1 := ⟨x / 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, y = 2 * b := ⟨y / 2, by omega⟩
    obtain ⟨c, rfl⟩ : ∃ c, z = 2 * c := ⟨z / 2, by omega⟩
    obtain ⟨d, hd⟩ : ∃ d, a + b + c = n + d := ⟨a + b + c - n, by omega⟩
    refine ⟨a ^ 2 + a + b ^ 2 + c ^ 2, d, Or.inr ⟨by omega, by omega, ?_⟩⟩
    rw [← hd]; ring
  · obtain ⟨a, rfl⟩ : ∃ a, x = 2 * a := ⟨x / 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, y = 2 * b + 1 := ⟨y / 2, by omega⟩
    obtain ⟨c, rfl⟩ : ∃ c, z = 2 * c := ⟨z / 2, by omega⟩
    obtain ⟨d, hd⟩ : ∃ d, a + b + c = n + d := ⟨a + b + c - n, by omega⟩
    refine ⟨a ^ 2 + b ^ 2 + b + c ^ 2, d, Or.inr ⟨by omega, by omega, ?_⟩⟩
    rw [← hd]; ring
  · obtain ⟨a, rfl⟩ : ∃ a, x = 2 * a := ⟨x / 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, y = 2 * b := ⟨y / 2, by omega⟩
    obtain ⟨c, rfl⟩ : ∃ c, z = 2 * c + 1 := ⟨z / 2, by omega⟩
    obtain ⟨d, hd⟩ : ∃ d, a + b + c = n + d := ⟨a + b + c - n, by omega⟩
    refine ⟨a ^ 2 + b ^ 2 + c ^ 2 + c, d, Or.inr ⟨by omega, by omega, ?_⟩⟩
    rw [← hd]; ring

/-- **README 3.3: for n ≢ 2 (mod 3), two corners of C_n on different levels have different 6Q + s².** -/
theorem J51_cross {n : ℕ} (hn : n % 3 ≠ 2) {u v : P3} (hu : u ∈ shellCorners n) (hv : v ∈ shellCorners n)
    (hs : lev u ≠ lev v) : w51 u ≠ w51 v := by
  obtain ⟨T, d, ⟨hd, hl, hw⟩ | ⟨hd, hl, hw⟩⟩ := w51_form hu <;>
  obtain ⟨T', d', ⟨hd', hl', hw'⟩ | ⟨hd', hl', hw'⟩⟩ := w51_form hv <;>
  · rw [hw, hw']; rw [hl, hl'] at hs
    interval_cases d <;> interval_cases d' <;> ring_nf <;> omega

/-- **README 3.3: the witness for n = 3k + 2, k ≥ 1: u = 2(0, k − 1, 2k + 3) on level 2n, v = 2(2, k, 2k + 2) on level
2n + 4, equal 6Q + s².** -/
theorem J51_witness (k : ℕ) (hk : 1 ≤ k) :
    (0, 2 * (k - 1), 2 * (2 * k + 3)) ∈ shellCorners (3 * k + 2) ∧ (4, 2 * k, 2 * (2 * k + 2)) ∈ shellCorners (3 * k + 2) ∧
    lev (0, 2 * (k - 1), 2 * (2 * k + 3)) = 2 * (3 * k + 2) ∧ lev (4, 2 * k, 2 * (2 * k + 2)) = 2 * (3 * k + 2) + 4 ∧
    w51 (0, 2 * (k - 1), 2 * (2 * k + 3)) = w51 (4, 2 * k, 2 * (2 * k + 2)) := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  simp only [Nat.add_sub_cancel]
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [mem_shellCorners, mem_evenS]; omega
  · rw [mem_shellCorners, mem_evenS]; omega
  · simp only [lev]; ring
  · simp only [lev]; ring
  · simp only [w51, qf, lev]; ring

/-- **README 3.3: for n ≢ 2 (mod 3), R(n) = N(n): the values 6Q + s² over C_n are as many as the pairs (Q, s).** -/
theorem J51_R_eq_N {n : ℕ} (hn : n % 3 ≠ 2) : ((shellCorners n).image w51).card = Npairs n := by
  have h : (shellCorners n).image w51 =
      ((shellCorners n).image (fun u => (qf u, lev u))).image (fun p => 6 * p.1 + p.2 ^ 2) := by
    rw [image_image]; rfl
  rw [h, card_image_of_injOn, Npairs]
  rintro ⟨q, s⟩ h1 ⟨q', s'⟩ h2 he
  rw [mem_coe, mem_image] at h1 h2
  obtain ⟨u, hu, hk⟩ := h1
  obtain ⟨v, hv, hk'⟩ := h2
  simp only [Prod.mk.injEq] at hk hk'
  simp only at he
  have hs : s = s' := by
    by_contra hne
    apply J51_cross hn hu hv (by omega)
    simp only [w51]; rw [hk.1, hk.2, hk'.1, hk'.2]; exact he
  have hq : q = q' := by subst hs; omega
  rw [hq, hs]

/-! ### 3.4 J84 -/

/-- **README 3.4: the J84 vector determines (Q, s, t) (for t ≤ s), and conversely.** -/
theorem j84_eq_iff {Q s t Q' s' t' : ℕ} (ht : t ≤ s) (ht' : t' ≤ s') :
    j84 Q s t = j84 Q' s' t' ↔ (Q, s, t) = (Q', s', t') := by
  constructor
  · intro he
    simp only [j84, Prod.mk.injEq] at he ⊢
    obtain ⟨e1, e2, e3⟩ := he
    have hts : t * s = t' * s' := by
      have : ((t * s : ℕ) : ℤ) = ((t' * s' : ℕ) : ℤ) := by push_cast; linarith
      exact_mod_cast this
    have hs2 : s ^ 2 = s' ^ 2 := by
      have : ((s ^ 2 : ℕ) : ℤ) = ((s' ^ 2 : ℕ) : ℤ) := by push_cast; linarith
      exact_mod_cast this
    have hs : s = s' := Nat.pow_left_injective (by norm_num) hs2
    subst hs
    have hQ : Q = Q' := by
      have : ((Q : ℕ) : ℤ) = ((Q' : ℕ) : ℤ) := by linarith
      exact_mod_cast this
    refine ⟨hQ, rfl, ?_⟩
    rcases Nat.eq_zero_or_pos s with h0 | h0
    · omega
    · exact Nat.eq_of_mul_eq_mul_right h0 hts
  · intro h; simp only [Prod.mk.injEq] at h; obtain ⟨rfl, rfl, rfl⟩ := h; rfl

/-- K = {(Q, s, u3)} over C_n -/
def K84 (n : ℕ) : Finset (ℕ × ℕ × ℕ) := (shellCorners n).image (fun u => (qf u, lev u, u.2.2))
/-- K' = {(Q, s, s − u3)} over C_n -/
def K84' (n : ℕ) : Finset (ℕ × ℕ × ℕ) := (shellCorners n).image (fun u => (qf u, lev u, lev u - u.2.2))

theorem mem_C_rot {n x y z : ℕ} : (x, y, z) ∈ shellCorners n ↔ (y, z, x) ∈ shellCorners n := rot_shellCorners

/-- the class-2 triples (Q, s, s − u1) are the triples (Q, s, s − u3), by the symmetry of C_n -/
theorem image_t2 (n : ℕ) : (shellCorners n).image (fun u => (qf u, lev u, lev u - u.1)) = K84' n := by
  ext k
  simp only [K84', mem_image]
  constructor
  · rintro ⟨⟨x, y, z⟩, hu, rfl⟩
    refine ⟨(y, z, x), mem_C_rot.1 hu, ?_⟩
    simp only [qf, lev, Prod.mk.injEq]; omega
  · rintro ⟨⟨x, y, z⟩, hu, rfl⟩
    refine ⟨(z, x, y), mem_C_rot.1 (mem_C_rot.1 hu), ?_⟩
    simp only [qf, lev, Prod.mk.injEq]; omega

/-- **README 3.4: dist_J84(n) = |K ∪ K'|.** -/
theorem distJ84_eq (n : ℕ) : distJ84 n = (K84 n ∪ K84' n).card := by
  have h : (shellCorners n).image vJ84a ∪ (shellCorners n).image vJ84b =
      (K84 n ∪ K84' n).image (fun k => j84 k.1 k.2.1 k.2.2) := by
    rw [image_union, K84, ← image_t2, image_image, image_image]; rfl
  rw [distJ84, h, card_image_of_injOn]
  have hle : ∀ k ∈ K84 n ∪ K84' n, k.2.2 ≤ k.2.1 := by
    intro k hk
    simp only [K84, K84', mem_union, mem_image] at hk
    rcases hk with ⟨u, -, rfl⟩ | ⟨u, -, rfl⟩ <;> simp only [lev] <;> omega
  intro k hk k' hk' he
  exact (j84_eq_iff (hle k hk) (hle k' hk')).1 he

/-- **README 3.4: dist_J84(n) + I(n) = 2|K|, I(n) = |K ∩ K'|.** -/
theorem distJ84_add_inter (n : ℕ) : distJ84 n + (K84 n ∩ K84' n).card = 2 * (K84 n).card := by
  have hK : (K84' n).card = (K84 n).card := by
    have h : K84' n = (K84 n).image (fun k => (k.1, k.2.1, k.2.1 - k.2.2)) := by
      rw [K84, K84', image_image]; rfl
    rw [h, card_image_of_injOn]
    rintro ⟨q, s, t⟩ h1 ⟨q', s', t'⟩ h2 he
    simp only [K84, coe_image, Set.mem_image] at h1 h2
    obtain ⟨u, -, hk⟩ := h1
    obtain ⟨v, -, hk'⟩ := h2
    simp only [qf, lev, Prod.mk.injEq] at hk hk' he ⊢
    omega
  rw [distJ84_eq, card_union_add_card_inter, hK]; ring

end DeltaDist
