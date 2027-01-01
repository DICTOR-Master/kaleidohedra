/-
README 3.3, in full: dist_J51(n) = dist_J17(n) for n ≢ 2 (mod 3), and dist_J51(n) < dist_J17(n) for n ≡ 2 (mod 3),
n ≥ 5 (Observation 7 of the deltahedra paper, for every n). Counts of the integer vectors of Terms.lean; the field step is
in Field.lean.
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).
-/
import DeltahedraHeptahedra.Distances.Formulas
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

/-- the triples (Q, s, 0) and (Q, s, u1 s) over C_n: the J17 values, as 3.2 reads them -/
def T17 (n : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (shellCorners n).image (fun u => (qf u, lev u, 0)) ∪ (shellCorners n).image (fun u => (qf u, lev u, u.1 * lev u))

/-- (Q, s, m) ↦ the J17 vector (4Q, 4m, s²) -/
def psi17 (k : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ := (4 * (k.1 : ℤ), 4 * (k.2.2 : ℤ), (k.2.1 : ℤ) ^ 2)
/-- (Q, s, m) ↦ the J51 vector (6Q + s², 2m) -/
def phi51 (k : ℕ × ℕ × ℕ) : ℤ × ℤ := (6 * (k.1 : ℤ) + (k.2.1 : ℤ) ^ 2, 2 * (k.2.2 : ℤ))

theorem psi17_inj : Function.Injective psi17 := by
  rintro ⟨q, s, m⟩ ⟨q', s', m'⟩ he
  simp only [psi17, Prod.mk.injEq] at he
  obtain ⟨e1, e2, e3⟩ := he
  have hs2 : s ^ 2 = s' ^ 2 := by exact_mod_cast e3
  have hs : s = s' := Nat.pow_left_injective (by norm_num) hs2
  have hq : q = q' := by omega
  have hm : m = m' := by omega
  rw [hq, hs, hm]

theorem distJ17_eq_T17 (n : ℕ) : distJ17 n = (T17 n).card := by
  have h : (shellCorners n).image vJ17a ∪ (shellCorners n).image vJ17b = (T17 n).image psi17 := by
    rw [T17, image_union, image_image, image_image]
    congr 1 <;> (try apply Finset.image_congr) <;> (try intro u _) <;> simp [vJ17a, vJ17b, psi17, mul_assoc]
  rw [distJ17, h, card_image_of_injective _ psi17_inj]

/-- the triples (Q, s, u3 s) are the triples (Q, s, u1 s), by the symmetry of C_n -/
theorem image_u3_eq_u1 (n : ℕ) : (shellCorners n).image (fun u => (qf u, lev u, u.2.2 * lev u)) =
    (shellCorners n).image (fun u => (qf u, lev u, u.1 * lev u)) := by
  ext k
  simp only [mem_image]
  constructor
  · rintro ⟨⟨x, y, z⟩, hu, rfl⟩
    refine ⟨(z, x, y), mem_C_rot.2 hu, ?_⟩
    simp only [qf, lev, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩
  · rintro ⟨⟨x, y, z⟩, hu, rfl⟩
    refine ⟨(y, z, x), mem_C_rot.1 hu, ?_⟩
    simp only [qf, lev, Prod.mk.injEq]; refine ⟨by ring, by ring, by ring⟩

theorem distJ51_eq_image (n : ℕ) : distJ51 n = ((T17 n).image phi51).card := by
  have h : (shellCorners n).image vJ51a ∪ (shellCorners n).image vJ51b = (T17 n).image phi51 := by
    rw [T17, image_union, ← image_u3_eq_u1, image_image, image_image]
    congr 1 <;> (try apply Finset.image_congr) <;> (try intro u _) <;> simp [vJ51a, vJ51b, phi51, mul_assoc]
  rw [distJ51, h]

theorem mem_T17 {n : ℕ} {k : ℕ × ℕ × ℕ} (hk : k ∈ T17 n) : ∃ u ∈ shellCorners n, k.1 = qf u ∧ k.2.1 = lev u := by
  rw [T17, mem_union, mem_image, mem_image] at hk
  rcases hk with ⟨u, hu, rfl⟩ | ⟨u, hu, rfl⟩ <;> exact ⟨u, hu, rfl, rfl⟩

/-- dist_J51 ≤ dist_J17 for every n -/
theorem distJ51_le (n : ℕ) : distJ51 n ≤ distJ17 n := by
  rw [distJ51_eq_image, distJ17_eq_T17]; exact card_image_le

/-- **README 3.3: dist_J51(n) = dist_J17(n) for n ≢ 2 (mod 3).** -/
theorem distJ51_eq_distJ17 {n : ℕ} (hn : n % 3 ≠ 2) : distJ51 n = distJ17 n := by
  rw [distJ51_eq_image, distJ17_eq_T17, card_image_of_injOn]
  rintro ⟨q, s, m⟩ h1 ⟨q', s', m'⟩ h2 he
  obtain ⟨u, hu, hq, hs⟩ := mem_T17 h1
  obtain ⟨v, hv, hq', hs'⟩ := mem_T17 h2
  simp only at hq hs hq' hs'
  simp only [phi51, Prod.mk.injEq] at he
  obtain ⟨e1, e2⟩ := he
  have hw : 6 * q + s ^ 2 = 6 * q' + s' ^ 2 := by exact_mod_cast e1
  have hss : s = s' := by
    by_contra hne
    apply J51_cross hn hu hv (by omega)
    simp only [w51]; rw [← hq, ← hs, ← hq', ← hs']; exact hw
  subst hss
  have hqq : q = q' := by omega
  have hmm : m = m' := by omega
  rw [hqq, hmm]

/-- **README 3.3: dist_J51(n) < dist_J17(n) for n ≡ 2 (mod 3), n ≥ 5.** -/
theorem distJ51_lt_distJ17 {n : ℕ} (hn : n % 3 = 2) (h5 : 5 ≤ n) : distJ51 n < distJ17 n := by
  obtain ⟨k, rfl⟩ : ∃ k, n = 3 * k + 2 := ⟨n / 3, by omega⟩
  have hk : 1 ≤ k := by omega
  obtain ⟨hu, hv, hlu, hlv, hw⟩ := J51_witness k hk
  rw [distJ51_eq_image, distJ17_eq_T17]
  apply lt_of_le_of_ne card_image_le
  intro hc
  have hinj := (Finset.card_image_iff.1 hc)
  set u : P3 := (0, 2 * (k - 1), 2 * (2 * k + 3))
  set v : P3 := (4, 2 * k, 2 * (2 * k + 2))
  have m1 : (qf u, lev u, 0) ∈ T17 (3 * k + 2) := mem_union_left _ (mem_image_of_mem _ hu)
  have m2 : (qf v, lev v, 0) ∈ T17 (3 * k + 2) := mem_union_left _ (mem_image_of_mem _ hv)
  have := hinj m1 m2 (by
    simp only [phi51, Prod.mk.injEq, and_true]
    have : 6 * qf u + lev u ^ 2 = 6 * qf v + lev v ^ 2 := hw
    exact_mod_cast this)
  simp only [Prod.mk.injEq] at this
  omega

end DeltaDist
