import HeptaFormula.Tetra

/-!
# Cube: the angle count of every shell is the formula

`cube_formula_all : ∀ n, a1 cube n = fC n` (and the same for reading R2), with
`fC n = 6 (1 + Σ φ(m) [2 ≤ m ≤ 2n + 3] + 2 Σ quarter(m) [m odd, 2n + 5 ≤ m ≤ 4n + 5])`, `quarter m` the number of
`1 ≤ r ≤ m / 4` prime to `m`.

Proof. Axis `(1, 1, 1)`; six sectors of 60° (`Ms6`), mapped onto each other by the symmetry of the cube round the axis
(`cube_mapsTo`, `cube_mapsOnto`: checked on the 24 body pieces). In the coordinates `(p, q)` of the sector from `u1` to
`u1 + u2` four pieces lie in the sector (`cubeTypes`), with nodes `4 (m1, 2 m3)`, `4 (m1 + 2 m3, 2 m2)`,
`4 (2 m3, m1 + 2 m2)`, `4 (2 m2, m1)`; the 20 other pieces meet it at most in the ray `u1` (`cubeE_class`). `fill_t1` … `fill_t4`:
these pairs have both entries even and sum at most `4n + 6`, or one entry odd, the other divisible by 4 and sum at most
`4n + 5`. `presC_only_if`, `presC_if` (the presence rule): a reduced pair `(p, q)`, `p, q ≥ 1`, has a multiple among them
exactly when `p + q ≤ 2n + 3`, or `p + q` is odd, at most `4n + 5`, and the even entry is divisible by 4. `card_S2a`: for odd
`m` the reduced pairs with `p + q = m` and `4 ∣ q` number `quarter m`.

With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula

/-! ## The body -/

def cubeI : List IT :=
  [((4, 0, 0), (4, 4, 4), 4, 4, -4), ((4, 0, 0), (4, 4, 4), 4, -4, 4), ((4, 0, 0), (4, 4, -4), 4, -4, -4),
    ((4, 0, 0), (4, -4, 4), 4, -4, -4), ((-4, 0, 0), (-4, 4, 4), -4, 4, -4), ((-4, 0, 0), (-4, 4, 4), -4, -4, 4),
    ((-4, 0, 0), (-4, 4, -4), -4, -4, -4), ((-4, 0, 0), (-4, -4, 4), -4, -4, -4), ((0, 4, 0), (4, 4, 4), 4, 4, -4),
    ((0, 4, 0), (4, 4, 4), -4, 4, 4), ((0, 4, 0), (4, 4, -4), -4, 4, -4), ((0, 4, 0), (-4, 4, 4), -4, 4, -4),
    ((0, -4, 0), (4, -4, 4), 4, -4, -4), ((0, -4, 0), (4, -4, 4), -4, -4, 4), ((0, -4, 0), (4, -4, -4), -4, -4, -4),
    ((0, -4, 0), (-4, -4, 4), -4, -4, -4), ((0, 0, 4), (4, 4, 4), 4, -4, 4), ((0, 0, 4), (4, 4, 4), -4, 4, 4),
    ((0, 0, 4), (4, -4, 4), -4, -4, 4), ((0, 0, 4), (-4, 4, 4), -4, -4, 4), ((0, 0, -4), (4, 4, -4), 4, -4, -4),
    ((0, 0, -4), (4, 4, -4), -4, 4, -4), ((0, 0, -4), (4, -4, -4), -4, -4, -4), ((0, 0, -4), (-4, 4, -4), -4, -4, -4)]

theorem cubeBody_eq : cubeBody = cubeI.map embT := by rfl

theorem cube_axis : cube.axis = ax111 := by rfl

/-- The projected pieces in the coordinates `(p, q)` of the sector from `u1` to `u1 + u2`. -/
def cubeE : List Cone2 :=
  [((4, 0), (0, 0), 0, 8), ((4, 0), (0, 0), 8, -8), ((4, 0), (0, 8), 8, 0), ((4, 0), (8, -8), 8, 0),
    ((-4, 0), (-8, 0), -8, 8), ((-4, 0), (-8, 0), 0, -8), ((-4, 0), (-8, 8), 0, 0), ((-4, 0), (0, -8), 0, 0),
    ((-4, 4), (0, 0), 0, 8), ((-4, 4), (0, 0), -8, 0), ((-4, 4), (0, 8), -8, 8), ((-4, 4), (-8, 0), -8, 8),
    ((4, -4), (8, -8), 8, 0), ((4, -4), (8, -8), 0, -8), ((4, -4), (8, 0), 0, 0), ((4, -4), (0, -8), 0, 0),
    ((0, -4), (0, 0), 8, -8), ((0, -4), (0, 0), -8, 0), ((0, -4), (8, -8), 0, -8), ((0, -4), (-8, 0), 0, -8),
    ((0, 4), (0, 8), 8, 0), ((0, 4), (0, 8), -8, 8), ((0, 4), (8, 0), 0, 0), ((0, 4), (-8, 8), 0, 0)]

/-- The six sectors of 60°, each in its own coordinates. -/
def Ms6 : List Mat := [(1, -1, 0, 1), (1, 0, -1, 1), (0, 1, -1, 0), (-1, 1, 0, -1), (-1, 0, 1, -1), (0, -1, 1, 0)]

lemma Ms6_nodup : Ms6.Nodup := by decide

lemma Ms6_det : ∀ M ∈ Ms6, det M ≠ 0 := by decide

lemma Ms6_disj : ∀ v, ∀ M ∈ Ms6, ∀ M' ∈ Ms6, inSec M v → inSec M' v → M = M' := by
  intro v M hM M' hM'
  simp only [Ms6, List.mem_cons, List.not_mem_nil, or_false] at hM hM'
  rcases hM with rfl | rfl | rfl | rfl | rfl | rfl <;> rcases hM' with rfl | rfl | rfl | rfl | rfl | rfl <;>
    intro a b <;> simp only [inSec, app] at a b <;> first | rfl | (exfalso; omega)

lemma Ms6_cover : ∀ v : ℤ × ℤ, v ≠ (0, 0) → ∃ M ∈ Ms6, inSec M v := by
  rintro ⟨x, y⟩ h
  have h' : ¬ (x = 0 ∧ y = 0) := by rintro ⟨rfl, rfl⟩; exact h rfl
  simp only [Ms6, List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, exists_eq_left, inSec, app]
  omega

theorem cube_mapsTo : ∀ M ∈ Ms6, mapsTo M (cubeI.map cone2) cubeE = true := by decide +kernel

theorem cube_mapsOnto : ∀ M ∈ Ms6, mapsOnto M (cubeI.map cone2) cubeE = true := by decide +kernel

/-- The four pieces in the sector. -/
def cubeTypes : List Cone2 :=
  [((4, 0), (0, 0), 0, 8), ((4, 0), (0, 8), 8, 0), ((0, 4), (0, 8), 8, 0), ((0, 4), (8, 0), 0, 0)]

/-- Every other piece lies in `p ≤ 0` or in `q ≤ 0`. -/
theorem cubeE_class : ∀ c ∈ cubeE, c ∈ cubeTypes ∨ (c.1.1 ≤ 0 ∧ c.2.1.1 ≤ 0 ∧ c.2.2.1 ≤ 0) ∨
    (c.1.2 ≤ 0 ∧ c.2.1.2 ≤ 0 ∧ c.2.2.2 ≤ 0) := by decide +kernel

theorem cubeTypes_sub : ∀ c ∈ cubeTypes, c ∈ cubeE := by decide +kernel

lemma comb_fst_nonpos (m : ℕ × ℕ × ℕ) (c : Cone2) (h : c.1.1 ≤ 0 ∧ c.2.1.1 ≤ 0 ∧ c.2.2.1 ≤ 0) : (comb m c).1 ≤ 0 := by
  simp only [comb]
  have a1 := mul_nonneg (Int.natCast_nonneg m.1) (neg_nonneg.mpr h.1)
  have a2 := mul_nonneg (Int.natCast_nonneg m.2.1) (neg_nonneg.mpr h.2.1)
  have a3 := mul_nonneg (Int.natCast_nonneg m.2.2) (neg_nonneg.mpr h.2.2)
  linarith

lemma comb_snd_nonpos (m : ℕ × ℕ × ℕ) (c : Cone2) (h : c.1.2 ≤ 0 ∧ c.2.1.2 ≤ 0 ∧ c.2.2.2 ≤ 0) : (comb m c).2 ≤ 0 := by
  simp only [comb]
  have a1 := mul_nonneg (Int.natCast_nonneg m.1) (neg_nonneg.mpr h.1)
  have a2 := mul_nonneg (Int.natCast_nonneg m.2.1) (neg_nonneg.mpr h.2.1)
  have a3 := mul_nonneg (Int.natCast_nonneg m.2.2) (neg_nonneg.mpr h.2.2)
  linarith

/-! ## The pairs of the sector -/

/-- Both entries even and sum at most `4n + 6`, or one odd, the other divisible by 4, and sum at most `4n + 5`. -/
def fillC (n a b : ℕ) : Prop :=
  (a % 2 = 0 ∧ b % 2 = 0 ∧ a + b ≤ 4 * n + 6) ∨ (a % 2 = 1 ∧ b % 4 = 0 ∧ a + b ≤ 4 * n + 5) ∨
    (a % 4 = 0 ∧ b % 2 = 1 ∧ a + b ≤ 4 * n + 5)

lemma fill_t1 {n m1 m2 m3 : ℕ} (h : Mn n (m1, m2, m3)) : fillC n m1 (2 * m3) := by
  have := Mn_par h; unfold fillC; omega

lemma fill_t2 {n m1 m2 m3 : ℕ} (h : Mn n (m1, m2, m3)) : fillC n (m1 + 2 * m3) (2 * m2) := by
  have := Mn_par h; unfold fillC; omega

lemma fill_t3 {n m1 m2 m3 : ℕ} (h : Mn n (m1, m2, m3)) : fillC n (2 * m3) (m1 + 2 * m2) := by
  have := Mn_par h; unfold fillC; omega

lemma fill_t4 {n m1 m2 m3 : ℕ} (h : Mn n (m1, m2, m3)) : fillC n (2 * m2) m1 := by
  have := Mn_par h; unfold fillC; omega

/-- The converse of `Mn_par` for the outer corners. -/
lemma MnO_of_par {n a b c : ℕ}
    (h : (a % 2 = 0 ∧ b % 2 = 0 ∧ c % 2 = 0 ∧ a + b + c = 2 * n + 2) ∨
      (a + b + c = 2 * n + 3 ∧ ((a % 2 = 1 ∧ b % 2 = 0 ∧ c % 2 = 0 ∧ 2 ≤ b + c) ∨
        (a % 2 = 0 ∧ b % 2 = 1 ∧ c % 2 = 0 ∧ 2 ≤ a + c) ∨ (a % 2 = 0 ∧ b % 2 = 0 ∧ c % 2 = 1 ∧ 2 ≤ a + b)))) :
    MnO n (a, b, c) := by
  have mk : ∀ o ∈ offsOut, o.1 ≤ a → o.2.1 ≤ b → o.2.2 ≤ c → (a - o.1) % 2 = 0 → (b - o.2.1) % 2 = 0 →
      (c - o.2.2) % 2 = 0 → (a - o.1) / 2 + (b - o.2.1) / 2 + (c - o.2.2) / 2 = n → MnO n (a, b, c) := by
    intro o ho h1 h2 h3 h4 h5 h6 h7
    refine ⟨((a - o.1) / 2, (b - o.2.1) / 2, (c - o.2.2) / 2), by rw [mem_comps]; exact h7, o, ho, ?_⟩
    simp only [Prod.mk.injEq]; omega
  rcases h with ⟨h1, h2, h3, h4⟩ | ⟨h0, ⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩⟩
  · by_cases ha : 2 ≤ a
    · exact mk (2, 0, 0) (by simp [offsOut]) (by simp only; omega) (by simp) (by simp) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega)
    by_cases hb : 2 ≤ b
    · exact mk (0, 2, 0) (by simp [offsOut]) (by simp) (by simp only; omega) (by simp) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega)
    · exact mk (0, 0, 2) (by simp [offsOut]) (by simp) (by simp) (by simp only; omega) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega)
  · by_cases hb : 2 ≤ b
    · exact mk (1, 2, 0) (by simp [offsOut]) (by simp only; omega) (by simp only; omega) (by simp)
        (by simp only; omega) (by simp only; omega) (by simp only; omega) (by simp only; omega)
    · exact mk (1, 0, 2) (by simp [offsOut]) (by simp only; omega) (by simp) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega) (by simp only; omega)
  · by_cases ha : 2 ≤ a
    · exact mk (2, 1, 0) (by simp [offsOut]) (by simp only; omega) (by simp only; omega) (by simp)
        (by simp only; omega) (by simp only; omega) (by simp only; omega) (by simp only; omega)
    · exact mk (0, 1, 2) (by simp [offsOut]) (by simp) (by simp only; omega) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega) (by simp only; omega)
  · by_cases ha : 2 ≤ a
    · exact mk (2, 0, 1) (by simp [offsOut]) (by simp only; omega) (by simp) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega) (by simp only; omega)
    · exact mk (0, 2, 1) (by simp [offsOut]) (by simp) (by simp only; omega) (by simp only; omega)
        (by simp only; omega) (by simp only; omega) (by simp only; omega) (by simp only; omega)

/-! ## The presence rule -/

/-- The reduced pairs `(p, q)` present in a sector of shell `n`. -/
def presC (n p q : ℕ) : Prop :=
  p + q ≤ 2 * n + 3 ∨ ((p + q) % 2 = 1 ∧ p + q ≤ 4 * n + 5 ∧ (p % 4 = 0 ∨ q % 4 = 0))

instance (n p q : ℕ) : Decidable (presC n p q) := inferInstanceAs (Decidable (_ ∨ _))

lemma four_dvd_of_odd_mul {g q : ℕ} (hg : g % 2 = 1) (h : (g * q) % 4 = 0) : q % 4 = 0 := by
  have hc : Nat.Coprime 4 g := by
    have := (Nat.coprime_two_left.mpr (Nat.odd_iff.mpr hg)).pow_left 2
    simpa using this
  have := hc.dvd_of_dvd_mul_left (Nat.dvd_of_mod_eq_zero h)
  omega

/-- Presence, only if. -/
theorem presC_only_if (n g p q : ℕ) (hc : Nat.Coprime p q) (hg : 0 < g) (h : fillC n (g * p) (g * q)) :
    presC n p q := by
  have hadd : g * (p + q) = g * p + g * q := Nat.mul_add g p q
  have hle : p + q ≤ g * (p + q) := Nat.le_mul_of_pos_left _ hg
  unfold presC
  rcases h with ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩
  · left
    have hg2 : 2 ≤ g := by
      by_contra hlt
      have g1 : g = 1 := by omega
      subst g1
      rw [one_mul] at h1 h2
      have d : 2 ∣ Nat.gcd p q := Nat.dvd_gcd (Nat.dvd_of_mod_eq_zero h1) (Nat.dvd_of_mod_eq_zero h2)
      rw [hc.gcd_eq_one] at d
      omega
    have : 2 * (p + q) ≤ g * (p + q) := Nat.mul_le_mul_right _ hg2
    omega
  · right
    have o1 := Nat.odd_mul.mp (Nat.odd_iff.mpr h1)
    have hg1 := Nat.odd_iff.mp o1.1
    have hp1 := Nat.odd_iff.mp o1.2
    have hq4 := four_dvd_of_odd_mul hg1 h2
    omega
  · right
    have o1 := Nat.odd_mul.mp (Nat.odd_iff.mpr h2)
    have hg1 := Nat.odd_iff.mp o1.1
    have hq1 := Nat.odd_iff.mp o1.2
    have hp4 := four_dvd_of_odd_mul hg1 h1
    omega

/-- Presence, if: a multiple `g (p, q)` is the pair of an outer node of one of the four pieces of the sector. -/
theorem presC_if (n p q : ℕ) (hp : 1 ≤ p) (hq : 1 ≤ q) (h : presC n p q) :
    ∃ g m1 m2 m3, 0 < g ∧ MnO n (m1, m2, m3) ∧ ((g * p = m1 ∧ g * q = 2 * m3) ∨ (g * p = m1 + 2 * m3 ∧ g * q = 2 * m2) ∨
      (g * p = 2 * m3 ∧ g * q = m1 + 2 * m2) ∨ (g * p = 2 * m2 ∧ g * q = m1)) := by
  by_cases h1 : p + q ≤ 2 * n + 3
  · by_cases h2 : 2 * p + q ≤ 2 * n + 3
    · exact ⟨2, 2 * p, (2 * n + 3 - 2 * p - q) / 2 * 2, q, by norm_num, MnO_of_par (by omega), Or.inl (by omega)⟩
    · exact ⟨2, 2 * (2 * n + 3 - p - q), q, 2 * p + q - 2 * n - 3, by norm_num, MnO_of_par (by omega),
        Or.inr (Or.inl (by omega))⟩
  · have h' : (p + q) % 2 = 1 ∧ p + q ≤ 4 * n + 5 ∧ (p % 4 = 0 ∨ q % 4 = 0) := by
      unfold presC at h; omega
    obtain ⟨ho, hle, h4 | h4⟩ := h'
    · by_cases h2 : q + p / 2 ≤ 2 * n + 3
      · exact ⟨1, q, p / 2, 2 * n + 3 - q - p / 2, by norm_num, MnO_of_par (by omega),
          Or.inr (Or.inr (Or.inr (by omega)))⟩
      · exact ⟨1, 4 * n + 6 - p - q, q + p / 2 - 2 * n - 3, p / 2, by norm_num, MnO_of_par (by omega),
          Or.inr (Or.inr (Or.inl (by omega)))⟩
    · by_cases h2 : p + q / 2 ≤ 2 * n + 3
      · exact ⟨1, p, 2 * n + 3 - p - q / 2, q / 2, by norm_num, MnO_of_par (by omega), Or.inl (by omega)⟩
      · exact ⟨1, 4 * n + 6 - p - q, q / 2, p + q / 2 - 2 * n - 3, by norm_num, MnO_of_par (by omega),
          Or.inr (Or.inl (by omega))⟩

/-! ## The reduced pairs of a sector -/

/-- The reduced pairs `(p, q)`, `p, q ≥ 1`, with `P p q`. -/
def sector2 (B : ℕ) (P : ℕ → ℕ → Prop) [∀ p q, Decidable (P p q)] : Finset (ℕ × ℕ) :=
  ((Finset.range B) ×ˢ (Finset.range B)).filter
    (fun pq => 1 ≤ pq.1 ∧ 1 ≤ pq.2 ∧ Nat.Coprime pq.1 pq.2 ∧ P pq.1 pq.2)

lemma mem_sector2 (B : ℕ) (P : ℕ → ℕ → Prop) [∀ p q, Decidable (P p q)] (hP : ∀ p q, P p q → p + q ≤ B) (p q : ℕ) :
    (p, q) ∈ sector2 B P ↔ 1 ≤ p ∧ 1 ≤ q ∧ Nat.Coprime p q ∧ P p q := by
  simp only [sector2, Finset.mem_filter, Finset.mem_product, Finset.mem_range]
  constructor
  · rintro ⟨-, h⟩; exact h
  · rintro ⟨h1, h2, h3, h4⟩
    have := hP _ _ h4
    exact ⟨⟨by omega, by omega⟩, h1, h2, h3, h4⟩

lemma presC_le (n : ℕ) : ∀ p q, presC n p q → p + q ≤ 4 * n + 5 := by
  intro p q h; unfold presC at h; omega

/-- The reduced pairs of the sector: the ray `u1`, and the pairs given by the presence rule. -/
def pairsC (n : ℕ) : Finset (ℕ × ℕ) := insert (1, 0) (sector2 (4 * n + 5) (presC n))

lemma mem_pairsC_of (n a b : ℕ) (ha : 0 < a)
    (h : ∀ g p q, 0 < g → Nat.Coprime p q → a = g * p → b = g * q → presC n p q) : red (a, b) ∈ pairsC n := by
  unfold pairsC
  rcases Nat.eq_zero_or_pos b with rfl | hb
  · rw [red_zero_right a ha]; exact Finset.mem_insert_self _ _
  · obtain ⟨g, hg, hc, e1, e2⟩ := red_spec a b (by omega)
    apply Finset.mem_insert_of_mem
    rw [show red (a, b) = ((red (a, b)).1, (red (a, b)).2) from rfl, mem_sector2 _ _ (presC_le n)]
    refine ⟨?_, ?_, hc, h g _ _ hg hc e1 e2⟩
    · rcases Nat.eq_zero_or_pos (red (a, b)).1 with h0 | h0
      · rw [h0] at e1; omega
      · exact h0
    · rcases Nat.eq_zero_or_pos (red (a, b)).2 with h0 | h0
      · rw [h0] at e2; omega
      · exact h0

lemma redZ_four (a b : ℕ) : redZ (4 * (a : ℤ), 4 * (b : ℤ)) = red (a, b) := by
  unfold redZ
  have e1 : (4 * (a : ℤ)).toNat = 4 * a := by omega
  have e2 : (4 * (b : ℤ)).toNat = 4 * b := by omega
  simp only [e1, e2]
  exact red_mul_left 4 a b (by norm_num)

lemma redZ_ray (w : ℤ × ℤ) (h1 : 0 < w.1) (h2 : w.2 = 0) : redZ w = (1, 0) := by
  unfold redZ
  rw [h2]
  exact red_zero_right _ (by omega)

theorem cube_R1 (n : ℕ) : ∀ w, Dp offs n cubeE w → 0 < w.1 → 0 ≤ w.2 → redZ w ∈ pairsC n := by
  rintro w ⟨c, hc, ⟨m1, m2, m3⟩, hm, rfl⟩ h1 h2
  rcases cubeE_class c hc with ht | hneg | hneg
  · simp only [cubeTypes, List.mem_cons, List.not_mem_nil, or_false] at ht
    rcases ht with rfl | rfl | rfl | rfl
    · have e : comb (m1, m2, m3) ((4, 0), (0, 0), 0, 8) = (4 * ((m1 : ℕ) : ℤ), 4 * ((2 * m3 : ℕ) : ℤ)) := by
        simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
      rw [e] at h1 ⊢
      rw [redZ_four]
      apply mem_pairsC_of n _ _ (by simp only at h1; omega)
      rintro g p q hg hcp e1 e2
      have := fill_t1 hm
      rw [e1, e2] at this
      exact presC_only_if n g p q hcp hg this
    · have e : comb (m1, m2, m3) ((4, 0), (0, 8), 8, 0) = (4 * ((m1 + 2 * m3 : ℕ) : ℤ), 4 * ((2 * m2 : ℕ) : ℤ)) := by
        simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
      rw [e] at h1 ⊢
      rw [redZ_four]
      apply mem_pairsC_of n _ _ (by simp only at h1; omega)
      rintro g p q hg hcp e1 e2
      have := fill_t2 hm
      rw [e1, e2] at this
      exact presC_only_if n g p q hcp hg this
    · have e : comb (m1, m2, m3) ((0, 4), (0, 8), 8, 0) = (4 * ((2 * m3 : ℕ) : ℤ), 4 * ((m1 + 2 * m2 : ℕ) : ℤ)) := by
        simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
      rw [e] at h1 ⊢
      rw [redZ_four]
      apply mem_pairsC_of n _ _ (by simp only at h1; omega)
      rintro g p q hg hcp e1 e2
      have := fill_t3 hm
      rw [e1, e2] at this
      exact presC_only_if n g p q hcp hg this
    · have e : comb (m1, m2, m3) ((0, 4), (8, 0), 0, 0) = (4 * ((2 * m2 : ℕ) : ℤ), 4 * ((m1 : ℕ) : ℤ)) := by
        simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
      rw [e] at h1 ⊢
      rw [redZ_four]
      apply mem_pairsC_of n _ _ (by simp only at h1; omega)
      rintro g p q hg hcp e1 e2
      have := fill_t4 hm
      rw [e1, e2] at this
      exact presC_only_if n g p q hcp hg this
  · exfalso
    have := comb_fst_nonpos (m1, m2, m3) c hneg
    omega
  · have := comb_snd_nonpos (m1, m2, m3) c hneg
    rw [redZ_ray _ h1 (by omega)]
    exact Finset.mem_insert_self _ _

theorem cube_R2 (n : ℕ) : ∀ r ∈ pairsC n, ∃ w, Dp offsOut n cubeE w ∧ 0 < w.1 ∧ 0 ≤ w.2 ∧ redZ w = r := by
  rintro ⟨p, q⟩ hr
  unfold pairsC at hr
  rw [Finset.mem_insert, mem_sector2 _ _ (presC_le n)] at hr
  rcases hr with hr | ⟨hp, hq, hc, hpr⟩
  · rw [Prod.mk.injEq] at hr
    obtain ⟨rfl, rfl⟩ := hr
    refine ⟨comb (2, 2 * n, 0) ((4, 0), (0, 0), 0, 8), ⟨_, by simp [cubeE], _,
      ⟨(0, n, 0), by rw [mem_comps]; simp, (2, 0, 0), by simp [offsOut], by simp⟩, rfl⟩, by simp [comb],
      by simp [comb], ?_⟩
    exact redZ_ray _ (by simp [comb]) (by simp [comb])
  · obtain ⟨g, m1, m2, m3, hg, hM, hcase⟩ := presC_if n p q hp hq hpr
    have hgp : 0 < g * p := Nat.mul_pos hg hp
    have key : ∀ c ∈ cubeTypes, comb (m1, m2, m3) c = (4 * ((g * p : ℕ) : ℤ), 4 * ((g * q : ℕ) : ℤ)) →
        ∃ w, Dp offsOut n cubeE w ∧ 0 < w.1 ∧ 0 ≤ w.2 ∧ redZ w = (p, q) := by
      intro c hct e
      refine ⟨comb (m1, m2, m3) c, ⟨c, cubeTypes_sub c hct, _, hM, rfl⟩, ?_, ?_, ?_⟩
      · rw [e]; simp only; omega
      · rw [e]; simp only; omega
      · rw [e, redZ_four, red_mul g p q hg hc]
    rcases hcase with ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩
    · apply key ((4, 0), (0, 0), 0, 8) (by simp [cubeTypes])
      rw [e1, e2]
      simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
    · apply key ((4, 0), (0, 8), 8, 0) (by simp [cubeTypes])
      rw [e1, e2]
      simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
    · apply key ((0, 4), (0, 8), 8, 0) (by simp [cubeTypes])
      rw [e1, e2]
      simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
    · apply key ((0, 4), (8, 0), 0, 0) (by simp [cubeTypes])
      rw [e1, e2]
      simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring

/-! ## The count -/

/-- The pairs beyond `2n + 3` whose second entry is divisible by 4. -/
def S2a (n : ℕ) : Finset (ℕ × ℕ) :=
  sector2 (4 * n + 5) (fun p q => (p + q) % 2 = 1 ∧ 2 * n + 3 < p + q ∧ p + q ≤ 4 * n + 5 ∧ q % 4 = 0)

/-- The pairs beyond `2n + 3` whose first entry is divisible by 4. -/
def S2b (n : ℕ) : Finset (ℕ × ℕ) :=
  sector2 (4 * n + 5) (fun p q => (p + q) % 2 = 1 ∧ 2 * n + 3 < p + q ∧ p + q ≤ 4 * n + 5 ∧ p % 4 = 0)

lemma mem_S2a (n p q : ℕ) : (p, q) ∈ S2a n ↔ 1 ≤ p ∧ 1 ≤ q ∧ Nat.Coprime p q ∧
    ((p + q) % 2 = 1 ∧ 2 * n + 3 < p + q ∧ p + q ≤ 4 * n + 5 ∧ q % 4 = 0) :=
  mem_sector2 _ _ (fun _ _ h => h.2.2.1) p q

lemma mem_S2b (n p q : ℕ) : (p, q) ∈ S2b n ↔ 1 ≤ p ∧ 1 ≤ q ∧ Nat.Coprime p q ∧
    ((p + q) % 2 = 1 ∧ 2 * n + 3 < p + q ∧ p + q ≤ 4 * n + 5 ∧ p % 4 = 0) :=
  mem_sector2 _ _ (fun _ _ h => h.2.2.1) p q

lemma mem_S1 (n p q : ℕ) : (p, q) ∈ sector (2 * n + 3) (fun m => m ≤ 2 * n + 3) ↔
    1 ≤ p ∧ 1 ≤ q ∧ Nat.Coprime p q ∧ p + q ≤ 2 * n + 3 :=
  mem_sector _ _ (fun _ h => h) p q

theorem pairsC_split (n : ℕ) :
    sector2 (4 * n + 5) (presC n) = sector (2 * n + 3) (fun m => m ≤ 2 * n + 3) ∪ S2a n ∪ S2b n := by
  ext ⟨p, q⟩
  rw [Finset.mem_union, Finset.mem_union, mem_S1, mem_S2a, mem_S2b, mem_sector2 _ _ (presC_le n)]
  constructor
  · rintro ⟨h1, h2, h3, h4⟩
    by_cases h5 : p + q ≤ 2 * n + 3
    · exact Or.inl (Or.inl ⟨h1, h2, h3, h5⟩)
    · have h6 : (p + q) % 2 = 1 ∧ p + q ≤ 4 * n + 5 ∧ (p % 4 = 0 ∨ q % 4 = 0) := by
        unfold presC at h4; omega
      obtain ⟨h7, h8, h9 | h9⟩ := h6
      · exact Or.inr ⟨h1, h2, h3, h7, by omega, h8, h9⟩
      · exact Or.inl (Or.inr ⟨h1, h2, h3, h7, by omega, h8, h9⟩)
  · rintro ((⟨h1, h2, h3, h4⟩ | ⟨h1, h2, h3, h4⟩) | ⟨h1, h2, h3, h4⟩)
    · exact ⟨h1, h2, h3, Or.inl h4⟩
    · exact ⟨h1, h2, h3, Or.inr ⟨h4.1, h4.2.2.1, Or.inr h4.2.2.2⟩⟩
    · exact ⟨h1, h2, h3, Or.inr ⟨h4.1, h4.2.2.1, Or.inl h4.2.2.2⟩⟩

theorem card_S1 (n : ℕ) : (sector (2 * n + 3) (fun m => m ≤ 2 * n + 3)).card = phiSum 2 (2 * n + 3) anyM := by
  rw [card_sector _ _ (fun _ h => h), phiSum_eq]
  apply Finset.sum_congr _ (fun _ _ => rfl)
  ext m
  simp only [Finset.mem_filter, Finset.mem_range, anyM, and_true]
  omega

theorem card_S2b (n : ℕ) : (S2b n).card = (S2a n).card := by
  apply Finset.card_bij (fun x _ => (x.2, x.1))
  · rintro ⟨p, q⟩ h
    rw [mem_S2b] at h
    rw [mem_S2a]
    exact ⟨h.2.1, h.1, h.2.2.1.symm, by omega⟩
  · rintro ⟨p, q⟩ _ ⟨p', q'⟩ _ e
    simp only [Prod.mk.injEq] at e ⊢
    exact ⟨e.2, e.1⟩
  · rintro ⟨p, q⟩ h
    rw [mem_S2a] at h
    exact ⟨(q, p), by rw [mem_S2b]; exact ⟨h.2.1, h.1, h.2.2.1.symm, by omega⟩, rfl⟩

lemma quarter_eq (m : ℕ) :
    quarter m = ((Finset.range (m / 4 + 1)).filter (fun r => 1 ≤ r ∧ Nat.gcd r m = 1)).card := by
  unfold quarter
  rw [← List.toFinset_card_of_nodup ((List.nodup_range).filter _)]
  congr 1
  ext r
  simp

lemma coprime_four_of_odd {m : ℕ} (h : m % 2 = 1) : Nat.Coprime 4 m := by
  have := (Nat.coprime_two_left.mpr (Nat.odd_iff.mpr h)).pow_left 2
  simpa using this

/-- For odd `m` the reduced pairs `(m - 4r, 4r)` number `quarter m`. -/
theorem card_S2a_fiber (n m : ℕ) (hm : 2 * n + 5 ≤ m ∧ m % 2 = 1) (hm2 : m ≤ 4 * n + 5) :
    ((S2a n).filter (fun x => x.1 + x.2 = m)).card = quarter m := by
  rw [quarter_eq]
  symm
  apply Finset.card_bij (fun r _ => (m - 4 * r, 4 * r))
  · intro r hr
    simp only [Finset.mem_filter, Finset.mem_range] at hr
    obtain ⟨h1, h2, h3⟩ := hr
    have h4 : 4 * r < m := by omega
    rw [Finset.mem_filter, mem_S2a]
    refine ⟨⟨by omega, by omega, ?_, by omega⟩, by omega⟩
    have c1 : Nat.Coprime m (4 * r) := Nat.Coprime.mul_right (coprime_four_of_odd hm.2).symm (Nat.Coprime.symm h3)
    have e : m = (m - 4 * r) + 4 * r := by omega
    rw [e] at c1
    exact Nat.coprime_add_self_left.mp c1
  · intro r _ r' _ e
    simp only [Prod.mk.injEq] at e
    omega
  · rintro ⟨p, q⟩ hx
    rw [Finset.mem_filter, mem_S2a] at hx
    obtain ⟨⟨h1, h2, h3, h4⟩, h5⟩ := hx
    simp only at h5
    refine ⟨q / 4, ?_, ?_⟩
    · simp only [Finset.mem_filter, Finset.mem_range]
      refine ⟨by omega, by omega, ?_⟩
      have c1 : Nat.Coprime (p + q) q := Nat.coprime_add_self_left.mpr h3
      rw [h5] at c1
      have e : q = 4 * (q / 4) := by omega
      rw [e] at c1
      exact Nat.Coprime.coprime_mul_left c1.symm
    · simp only [Prod.mk.injEq]; omega

lemma listSum_eq (N : ℕ) (c : ℕ → Bool) (f : ℕ → ℕ) :
    (((List.range N).filter c).map f).sum = ∑ m ∈ (Finset.range N).filter (fun m => c m = true), f m := by
  rw [← List.sum_toFinset _ ((List.nodup_range).filter _)]
  apply Finset.sum_congr _ (fun _ _ => rfl)
  ext m
  simp

theorem card_S2a (n : ℕ) : (S2a n).card
    = (((List.range (4 * n + 6)).filter (fun m => decide (2 * n + 5 ≤ m) && isOdd m)).map quarter).sum := by
  have hmaps : ∀ x ∈ S2a n, x.1 + x.2 ∈ Finset.range (4 * n + 6) := by
    rintro ⟨p, q⟩ hx
    rw [mem_S2a] at hx
    exact Finset.mem_range.mpr (by omega)
  rw [listSum_eq, Finset.card_eq_sum_card_fiberwise hmaps, Finset.sum_filter]
  apply Finset.sum_congr rfl
  intro m hm
  rw [Finset.mem_range] at hm
  simp only [isOdd, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq]
  split_ifs with h
  · exact card_S2a_fiber n m h (by omega)
  · rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    rintro ⟨p, q⟩ hx e
    rw [mem_S2a] at hx
    simp only at e
    omega

theorem card_pairsC (n : ℕ) : (pairsC n).card = 1 + phiSum 2 (2 * n + 3) anyM
    + 2 * (((List.range (4 * n + 6)).filter (fun m => decide (2 * n + 5 ≤ m) && isOdd m)).map quarter).sum := by
  have d1 : Disjoint (sector (2 * n + 3) (fun m => m ≤ 2 * n + 3)) (S2a n) := by
    rw [Finset.disjoint_left]
    rintro ⟨p, q⟩ h1 h2
    rw [mem_S1] at h1
    rw [mem_S2a] at h2
    omega
  have d2 : Disjoint (sector (2 * n + 3) (fun m => m ≤ 2 * n + 3) ∪ S2a n) (S2b n) := by
    rw [Finset.disjoint_left]
    rintro ⟨p, q⟩ h1 h2
    rw [Finset.mem_union, mem_S1, mem_S2a] at h1
    rw [mem_S2b] at h2
    omega
  unfold pairsC
  rw [Finset.card_insert_of_notMem, pairsC_split, Finset.card_union_of_disjoint d2, Finset.card_union_of_disjoint d1,
    card_S1, card_S2b, card_S2a]
  · ring
  · rw [mem_sector2 _ _ (presC_le n)]
    omega

/-- The count for any set of nodes between the outer corners and all corners of shell `n`. -/
theorem angleCount_cube (n : ℕ) (S : Finset ZV) (hsub : ∀ X ∈ S, X ∈ nodes cubeBody n)
    (hsup : ∀ X, X ∈ outerNodes cubeBody n → X ∈ S) : angleCount cube.axis S = fC n := by
  rw [cube_axis]
  rw [cubeBody_eq] at hsub hsup
  rw [angleCount_111 cubeI n S hsub hsup Ms6 Ms6_nodup Ms6_det Ms6_disj Ms6_cover cubeE cube_mapsTo cube_mapsOnto
    (pairsC n) (cube_R1 n) (cube_R2 n), card_pairsC]
  rfl

/-- Cube, reading R1: the number of distinct angles of shell `n` is the formula, for every `n`. -/
theorem cube_formula_all (n : ℕ) : a1 cube n = fC n :=
  angleCount_cube n _ (fun _ hX => List.mem_toFinset.mp hX)
    (fun _ hX => List.mem_toFinset.mpr (outer_sub_nodes _ _ hX))

/-- Cube, reading R2 (only the nodes that are no node of an earlier shell): the same formula, for every `n`. -/
theorem cube_formula_all_R2 (n : ℕ) : a2 cube n = fC n := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · rw [a2_zero]; exact cube_formula_all 0
  · rw [R2_rule_cube hn]
    exact angleCount_cube n _ (fun _ hX => outer_sub_nodes _ _ (List.mem_toFinset.mp hX))
      (fun _ hX => List.mem_toFinset.mpr hX)

end HeptaFormula
