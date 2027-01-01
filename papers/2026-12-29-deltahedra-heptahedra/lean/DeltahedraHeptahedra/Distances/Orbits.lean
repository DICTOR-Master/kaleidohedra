/-
README 3.4: |K| = M(n), the number of mirror orbits (u2 ↔ u3) of all corners of C_n, with
M(n) = (9n² + 38n + 24 + [n odd])/4 for every n; hence the exact J84 count 2·dist_J84 + 2·I = 9n² + 38n + 24 + [n odd].
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).
-/
import DeltahedraHeptahedra.Distances.Formulas
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

/-- M(n): the number of mirror orbits (u2 ↔ u3) of all corners of C_n -/
def orbitsM (n : ℕ) : ℕ := ((shellCorners n).image rep).card

def RM (n : ℕ) : Finset P3 := (shellCorners n).filter (fun u => u.2.1 ≤ u.2.2)
def ltM (n : ℕ) : Finset P3 := (shellCorners n).filter (fun u => u.2.1 < u.2.2)
def gtM (n : ℕ) : Finset P3 := (shellCorners n).filter (fun u => u.2.2 < u.2.1)
def fixM (n : ℕ) : Finset P3 := (shellCorners n).filter (fun u => u.2.1 = u.2.2)

theorem image_repM (n : ℕ) : (shellCorners n).image rep = RM n := by
  ext ⟨x, y, z⟩
  simp only [RM, mem_image, mem_filter, Prod.exists]
  constructor
  · rintro ⟨a, b, c, h, he⟩
    simp only [rep, Prod.mk.injEq] at he
    obtain ⟨rfl, rfl, rfl⟩ := he
    rcases le_total b c with hbc | hbc
    · rw [min_eq_left hbc, max_eq_right hbc]; exact ⟨h, hbc⟩
    · rw [min_eq_right hbc, max_eq_left hbc]; exact ⟨mem_C_swap.1 h, hbc⟩
  · rintro ⟨h, hyz⟩
    exact ⟨x, y, z, h, by simp only [rep, min_eq_left hyz, max_eq_right hyz]⟩

theorem gtM_eq (n : ℕ) : gtM n = (ltM n).image swap23 := by
  ext ⟨x, y, z⟩
  simp only [gtM, ltM, mem_image, mem_filter, Prod.exists]
  constructor
  · rintro ⟨h, h2⟩
    exact ⟨x, z, y, ⟨mem_C_swap.1 h, h2⟩, rfl⟩
  · rintro ⟨a, b, c, ⟨h, h2⟩, he⟩
    simp only [swap23, Prod.mk.injEq] at he
    obtain ⟨rfl, rfl, rfl⟩ := he
    exact ⟨mem_C_swap.1 h, h2⟩

theorem card_M_split (n : ℕ) : (shellCorners n).card = 2 * (ltM n).card + (fixM n).card := by
  have h : shellCorners n = ltM n ∪ fixM n ∪ gtM n := by
    ext ⟨x, y, z⟩
    by_cases hm : (x, y, z) ∈ shellCorners n <;> simp [ltM, fixM, gtM, hm]; omega
  have hg : (gtM n).card = (ltM n).card := by rw [gtM_eq, card_image_of_injective _ swap23_inj]
  rw [h, card_union_disj, card_union_disj, hg]
  · omega
  · rintro ⟨x, y, z⟩ h1 h2; simp only [ltM, fixM, mem_filter] at h1 h2; omega
  · rintro ⟨x, y, z⟩ h1 h2; simp only [ltM, fixM, gtM, mem_union, mem_filter] at h1 h2; omega

theorem card_RM_split (n : ℕ) : (RM n).card = (ltM n).card + (fixM n).card := by
  have h : RM n = ltM n ∪ fixM n := by
    ext ⟨x, y, z⟩
    by_cases hm : (x, y, z) ∈ shellCorners n <;> simp [RM, ltM, fixM, hm]; omega
  rw [h, card_union_disj]
  rintro ⟨x, y, z⟩ h1 h2; simp only [ltM, fixM, mem_filter] at h1 h2; omega

/-- the fixed corners are those with u1 ≥ 1 and the single corner (0, m, m), m = 2⌈n/2⌉ -/
theorem fixM_eq (n : ℕ) : fixM n = fixA n ∪ {(0, 2 * ((n + 1) / 2), 2 * ((n + 1) / 2))} := by
  ext ⟨x, y, z⟩
  rw [mem_union, mem_fixA, mem_singleton, fixM, mem_filter]
  simp only [Prod.mk.injEq]
  constructor
  · rintro ⟨h, hyz⟩
    by_cases hx : 1 ≤ x
    · exact Or.inl ⟨h, hx, hyz⟩
    · right
      rw [mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3] at h
      omega
  · rintro (⟨h, -, hyz⟩ | ⟨rfl, rfl, rfl⟩)
    · exact ⟨h, hyz⟩
    · refine ⟨?_, rfl⟩
      rw [mem_shellCorners, mem_evenS]; omega

theorem card_fixM (n : ℕ) : 2 * (fixM n).card = 5 * n + 4 + n % 2 := by
  rw [fixM_eq, card_union_disj, card_singleton]
  · have := card_fixA n; omega
  · rintro ⟨x, y, z⟩ h1 h2
    rw [mem_fixA] at h1; rw [mem_singleton, Prod.mk.injEq] at h2; omega

/-- **M(n) = (9n² + 38n + 24 + [n odd])/4 for every n** (the mirror-orbit count of C_n). -/
theorem four_orbitsM (n : ℕ) : 4 * orbitsM n = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [orbitsM, image_repM]
  have h1 := card_shellCorners n; have h2 := card_M_split n; have h3 := card_RM_split n; have h4 := card_fixM n
  omega

theorem keyA_injOn_RM (n : ℕ) : Set.InjOn keyA (RM n) := by
  rintro ⟨x, y, z⟩ h1 ⟨x', y', z'⟩ h2 he
  rw [mem_coe, RM, mem_filter] at h1 h2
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

/-- K = {(Q, s, u3)} is the set of triples (Q, s, u1), by the symmetry of C_n -/
theorem K84_eq_keyA (n : ℕ) : K84 n = (shellCorners n).image keyA := by
  ext k
  simp only [K84, mem_image]
  constructor
  · rintro ⟨⟨x, y, z⟩, hu, rfl⟩
    refine ⟨(z, x, y), mem_C_rot.2 hu, ?_⟩
    simp only [keyA, qf, lev, Prod.mk.injEq]; exact ⟨by ring, by ring, trivial⟩
  · rintro ⟨⟨x, y, z⟩, hu, rfl⟩
    refine ⟨(y, z, x), mem_C_rot.1 hu, ?_⟩
    simp only [keyA, qf, lev, Prod.mk.injEq]; exact ⟨by ring, by ring, trivial⟩

/-- **README 3.4: |K| = M(n).** -/
theorem card_K84 (n : ℕ) : (K84 n).card = orbitsM n := by
  have h : (shellCorners n).image keyA = (RM n).image keyA := by
    apply Subset.antisymm
    · intro k hk
      rw [mem_image] at hk ⊢
      obtain ⟨⟨x, y, z⟩, hu, rfl⟩ := hk
      rcases le_total y z with hyz | hyz
      · exact ⟨(x, y, z), mem_filter.2 ⟨hu, hyz⟩, rfl⟩
      · refine ⟨(x, z, y), mem_filter.2 ⟨mem_C_swap.1 hu, hyz⟩, ?_⟩
        exact Prod.ext (by simp only [keyA, qf]; ring) (Prod.ext (by simp only [keyA, lev]; ring) rfl)
    · exact image_subset_image (filter_subset _ _)
  rw [K84_eq_keyA, h, card_image_of_injOn (keyA_injOn_RM n), orbitsM, image_repM]

/-- **README 3.4, exact: dist_J84(n) = 2M(n) − I(n), i.e. 2·(dist_J84(n) + I(n)) = 9n² + 38n + 24 + [n odd].** -/
theorem two_distJ84_add_inter (n : ℕ) :
    2 * (distJ84 n + (K84 n ∩ K84' n).card) = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [distJ84_add_inter, card_K84, ← four_orbitsM]; ring

end DeltaDist
