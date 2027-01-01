/-
README 3.6, J13 (pentagonal bipyramid): dist(n) = M(n) − δ(n), the within-level part.
* Within one level s the J13 vector (A, B) determines and is determined by (u3, u1u2), i.e. by the mirror orbit
  (u1 ↔ u2): `card_lvl13`; summed over the five levels this is M(n): `sum_lvl13`.
* δ(n) := Σ_s |values on level s| − dist(n) counts the coincidences between levels; dist(n) + δ(n) = M(n)
  (`distJ13_add_delta`, `four_distJ13_add_delta`), and δ(n) = 0 when no value is shared by two levels (`distJ13_eq_M`).
* Coincidences only between the levels 2n, 2n + 4 or 2n + 1, 2n + 3 (`J13_cross`).
* δ(n) = 0 for n ≤ 4 (`J13_small`).
The conjecture δ(n) = 0 for odd n is not proved (README 3.6).
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).
-/
import DeltahedraHeptahedra.Distances.Orbits
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

theorem lev_range {n : ℕ} {u : P3} (hu : u ∈ shellCorners n) : 2 * n ≤ lev u ∧ lev u ≤ 2 * n + 4 := by
  obtain ⟨x, y, z⟩ := u
  rw [mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3] at hu
  simp only [lev]; omega

/-- (s, u3, u1 u2) -/
def key13 (u : P3) : ℕ × ℕ × ℕ := (lev u, u.2.2, u.1 * u.2.1)

/-- the J13 vector from (s, t, m): A = 4s(s − 2t) − 10(m − t²), B = 2(m − t²) -/
def rho13 (k : ℕ × ℕ × ℕ) : ℤ × ℤ :=
  (4 * (k.1 : ℤ) * ((k.1 : ℤ) - 2 * k.2.1) - 10 * ((k.2.2 : ℤ) - (k.2.1 : ℤ) ^ 2),
   2 * ((k.2.2 : ℤ) - (k.2.1 : ℤ) ^ 2))

theorem vJ13_eq_rho (u : P3) : vJ13 u = rho13 (key13 u) := by
  obtain ⟨x, y, z⟩ := u
  refine Prod.ext ?_ ?_ <;> simp only [vJ13, rho13, key13, lev] <;> push_cast <;> ring

/-- (s, t, m) ↦ (Q, s, t), Q = t² + (s − t)² − 2m -/
def sig13 (k : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (k.2.1 ^ 2 + (k.1 - k.2.1) ^ 2 - 2 * k.2.2, k.1, k.2.1)

theorem K84_eq_sig (n : ℕ) : K84 n = ((shellCorners n).image key13).image sig13 := by
  rw [K84, image_image]
  apply Finset.image_congr
  rintro ⟨x, y, z⟩ -
  show (qf (x, y, z), lev (x, y, z), z) = sig13 (key13 (x, y, z))
  refine Prod.ext ?_ (Prod.ext rfl rfl)
  simp only [sig13, key13, qf, lev]
  have h1 : x + y + z - z = x + y := by omega
  have h2 : (x + y) ^ 2 = x ^ 2 + y ^ 2 + 2 * (x * y) := by ring
  rw [h1, h2]; omega

theorem key13_bound {u : P3} : (key13 u).2.1 ≤ (key13 u).1 ∧ 2 * (key13 u).2.2 ≤ ((key13 u).1 - (key13 u).2.1) ^ 2 := by
  obtain ⟨x, y, z⟩ := u
  simp only [key13, lev]
  have h1 : x + y + z - z = x + y := by omega
  have h2 : (x + y) ^ 2 = x ^ 2 + y ^ 2 + 2 * (x * y) := by ring
  rw [h1, h2]; omega

/-- **the triples (s, u3, u1u2) over C_n are M(n) many** -/
theorem card_key13 (n : ℕ) : ((shellCorners n).image key13).card = orbitsM n := by
  have H : Set.InjOn sig13 ↑((shellCorners n).image key13) := by
    rintro k hk k' hk' he
    rw [mem_coe, mem_image] at hk hk'
    obtain ⟨u, -, rfl⟩ := hk
    obtain ⟨v, -, rfl⟩ := hk'
    obtain ⟨b1, b2⟩ := key13_bound (u := u)
    obtain ⟨b1', b2'⟩ := key13_bound (u := v)
    simp only [sig13, Prod.mk.injEq] at he
    obtain ⟨e1, e2, e3⟩ := he
    rw [e2, e3] at e1 b2
    exact Prod.ext e2 (Prod.ext e3 (by omega))
  rw [← card_K84, K84_eq_sig, card_image_of_injOn H]

/-- the corners of level s -/
def Cs (n s : ℕ) : Finset P3 := (shellCorners n).filter (fun u => lev u = s)
/-- the J13 values on level s -/
def lvl13 (n s : ℕ) : Finset (ℤ × ℤ) := (Cs n s).image vJ13

/-- **within one level the J13 values are the mirror orbits** -/
theorem card_lvl13 (n s : ℕ) : (lvl13 n s).card = ((Cs n s).image key13).card := by
  have h : lvl13 n s = ((Cs n s).image key13).image rho13 := by
    rw [lvl13, image_image]; apply Finset.image_congr; intro u _; exact vJ13_eq_rho u
  suffices H : Set.InjOn rho13 ↑((Cs n s).image key13) by rw [h, card_image_of_injOn H]
  rintro k hk k' hk' he
  rw [mem_coe, mem_image] at hk hk'
  obtain ⟨u, hu, rfl⟩ := hk
  obtain ⟨v, hv, rfl⟩ := hk'
  have hsu : (key13 u).1 = s := (mem_filter.1 hu).2
  have hsv : (key13 v).1 = s := (mem_filter.1 hv).2
  obtain ⟨b1, -⟩ := key13_bound (u := u)
  obtain ⟨b1', -⟩ := key13_bound (u := v)
  generalize key13 u = k at hsu b1 he
  generalize key13 v = k' at hsv b1' he
  obtain ⟨s1, t, m⟩ := k
  obtain ⟨s2, t', m'⟩ := k'
  simp only at hsu hsv b1 b1'
  have hs12 : s2 = s1 := by omega
  rw [hs12] at he b1'
  simp only [rho13, Prod.mk.injEq] at he
  obtain ⟨e1, e2⟩ := he
  have hY : (m : ℤ) - (t : ℤ) ^ 2 = (m' : ℤ) - (t' : ℤ) ^ 2 := by linarith
  have hst8 : (8 : ℤ) * ((s1 : ℤ) * ((t : ℤ) - t')) = 0 := by linear_combination -(e1 + 5 * e2)
  have hst : (s1 : ℤ) * ((t : ℤ) - t') = 0 := by
    rcases mul_eq_zero.1 hst8 with h | h
    · norm_num at h
    · exact h
  have htt : t = t' := by
    rcases mul_eq_zero.1 hst with h0 | h0
    · have : s1 = 0 := by exact_mod_cast h0
      omega
    · omega
  subst htt
  have hmm : m = m' := by omega
  rw [hmm, hs12]

theorem image_key13_eq (n : ℕ) :
    (shellCorners n).image key13 = (Icc (2 * n) (2 * n + 4)).biUnion (fun s => (Cs n s).image key13) := by
  ext k
  simp only [mem_image, mem_biUnion, mem_Icc, Cs, mem_filter]
  constructor
  · rintro ⟨u, hu, rfl⟩
    exact ⟨lev u, lev_range hu, u, ⟨hu, rfl⟩, rfl⟩
  · rintro ⟨s, -, u, ⟨hu, -⟩, rfl⟩
    exact ⟨u, hu, rfl⟩

theorem image_vJ13_eq (n : ℕ) :
    (shellCorners n).image vJ13 = (Icc (2 * n) (2 * n + 4)).biUnion (fun s => lvl13 n s) := by
  ext k
  simp only [lvl13, mem_image, mem_biUnion, mem_Icc, Cs, mem_filter]
  constructor
  · rintro ⟨u, hu, rfl⟩
    exact ⟨lev u, lev_range hu, u, ⟨hu, rfl⟩, rfl⟩
  · rintro ⟨s, -, u, ⟨hu, -⟩, rfl⟩
    exact ⟨u, hu, rfl⟩

/-- **Σ over the five levels of the number of J13 values on the level = M(n)** -/
theorem sum_lvl13 (n : ℕ) : ∑ s ∈ Icc (2 * n) (2 * n + 4), (lvl13 n s).card = orbitsM n := by
  rw [← card_key13, image_key13_eq, card_biUnion]
  · exact Finset.sum_congr rfl (fun s _ => card_lvl13 n s)
  · intro s _ s' _ hne
    simp only [Function.onFun]
    rw [Finset.disjoint_left]
    intro k h1 h2
    rw [mem_image] at h1 h2
    obtain ⟨u, hu, rfl⟩ := h1
    obtain ⟨v, hv, he⟩ := h2
    have : lev v = lev u := congrArg Prod.fst he
    exact hne ((mem_filter.1 hu).2.symm.trans (this.symm.trans (mem_filter.1 hv).2))

/-- δ(n): the coincidences between levels -/
def deltaJ13 (n : ℕ) : ℕ := (∑ s ∈ Icc (2 * n) (2 * n + 4), (lvl13 n s).card) - distJ13 n

/-- **README 3.6: dist_J13(n) = M(n) − δ(n).** -/
theorem distJ13_add_delta (n : ℕ) : distJ13 n + deltaJ13 n = orbitsM n := by
  have hle : distJ13 n ≤ ∑ s ∈ Icc (2 * n) (2 * n + 4), (lvl13 n s).card := by
    rw [distJ13, image_vJ13_eq]; exact card_biUnion_le
  rw [deltaJ13, ← sum_lvl13]; omega

theorem four_distJ13_add_delta (n : ℕ) : 4 * (distJ13 n + deltaJ13 n) = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [distJ13_add_delta, four_orbitsM]

/-- **if no J13 value is shared by two levels, dist_J13(n) = M(n) (δ(n) = 0)** -/
theorem distJ13_eq_M {n : ℕ}
    (h : ∀ u ∈ shellCorners n, ∀ v ∈ shellCorners n, vJ13 u = vJ13 v → lev u = lev v) : distJ13 n = orbitsM n := by
  rw [distJ13, image_vJ13_eq, card_biUnion, sum_lvl13]
  intro s _ s' _ hne
  simp only [Function.onFun]
  rw [Finset.disjoint_left]
  intro k h1 h2
  simp only [lvl13, Cs, mem_image, mem_filter] at h1 h2
  obtain ⟨u, ⟨hu, hsu⟩, rfl⟩ := h1
  obtain ⟨v, ⟨hv, hsv⟩, he⟩ := h2
  exact hne (hsu.symm.trans ((h v hv u hu he).symm.trans hsv))

theorem par_lemma (S T : ℤ) : ∃ k, S * (S - 2 * T) = 2 * k + S := by
  obtain ⟨j, hj | hj⟩ := Int.even_or_odd' S
  · exact ⟨2 * j ^ 2 - 2 * j * T - j, by rw [hj]; ring⟩
  · exact ⟨2 * j ^ 2 + j - T * (2 * j + 1), by rw [hj]; ring⟩

/-- **README 3.6: a J13 value shared by two levels needs the levels 2n, 2n + 4 or 2n + 1, 2n + 3.** -/
theorem J13_cross {n : ℕ} {u v : P3} (hu : u ∈ shellCorners n) (hv : v ∈ shellCorners n) (he : vJ13 u = vJ13 v)
    (hlt : lev u < lev v) : (lev u = 2 * n ∧ lev v = 2 * n + 4) ∨ (lev u = 2 * n + 1 ∧ lev v = 2 * n + 3) := by
  obtain ⟨x, y, z⟩ := u
  obtain ⟨x', y', z'⟩ := v
  rw [vJ13_eq_rho, vJ13_eq_rho] at he
  simp only [rho13, key13, lev, Prod.mk.injEq] at he hlt ⊢
  obtain ⟨e1, e2⟩ := he
  push_cast at e1 e2
  have hX4 : (4 : ℤ) * (((x : ℤ) + y + z) * (((x : ℤ) + y + z) - 2 * z)) =
      4 * (((x' : ℤ) + y' + z') * (((x' : ℤ) + y' + z') - 2 * z')) := by linear_combination e1 + 5 * e2
  have hX := mul_left_cancel₀ (by norm_num : (4 : ℤ) ≠ 0) hX4
  obtain ⟨k, hk⟩ := par_lemma ((x : ℤ) + y + z) z
  obtain ⟨k', hk'⟩ := par_lemma ((x' : ℤ) + y' + z') z'
  have hpar : (x + y + z) % 2 = (x' + y' + z') % 2 := by omega
  rw [mem_shellCorners, mem_evenS, mem_hexS1, mem_hexS2, mem_hexS3] at hu hv
  by_cases hodd : (x + y + z) % 2 = 1
  · right; omega
  · -- both levels even: all coordinates even, and the levels are not adjacent
    have hev : x % 2 = 0 ∧ y % 2 = 0 ∧ z % 2 = 0 ∧ x' % 2 = 0 ∧ y' % 2 = 0 ∧ z' % 2 = 0 := by omega
    obtain ⟨a, rfl⟩ : ∃ a, x = 2 * a := ⟨x / 2, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, y = 2 * b := ⟨y / 2, by omega⟩
    obtain ⟨c, rfl⟩ : ∃ c, z = 2 * c := ⟨z / 2, by omega⟩
    obtain ⟨a', rfl⟩ : ∃ a', x' = 2 * a' := ⟨x' / 2, by omega⟩
    obtain ⟨b', rfl⟩ : ∃ b', y' = 2 * b' := ⟨y' / 2, by omega⟩
    obtain ⟨c', rfl⟩ : ∃ c', z' = 2 * c' := ⟨z' / 2, by omega⟩
    have hY16 : (16 : ℤ) * (((a : ℤ) + b + c) * (((a : ℤ) + b + c) - 2 * c)) =
        16 * (((a' : ℤ) + b' + c') * (((a' : ℤ) + b' + c') - 2 * c')) := by
      push_cast at hX; linear_combination 4 * hX
    have hY := mul_left_cancel₀ (by norm_num : (16 : ℤ) ≠ 0) hY16
    obtain ⟨j, hj⟩ := par_lemma ((a : ℤ) + b + c) c
    obtain ⟨j', hj'⟩ := par_lemma ((a' : ℤ) + b' + c') c'
    have hpar2 : (a + b + c) % 2 = (a' + b' + c') % 2 := by omega
    left; omega

/-- **δ(n) = 0, i.e. dist_J13(n) = M(n), for n ≤ 4** (terms and M(n)) -/
theorem J13_small (n : ℕ) (hn : n ≤ 4) : 4 * distJ13 n = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  have h := terms_J13
  rw [show List.range 5 = [0, 1, 2, 3, 4] from rfl] at h
  simp only [List.map_cons, List.map_nil, List.cons.injEq, and_true] at h
  obtain ⟨h0, h1, h2, h3, h4⟩ := h
  interval_cases n <;> simp_all

end DeltaDist
