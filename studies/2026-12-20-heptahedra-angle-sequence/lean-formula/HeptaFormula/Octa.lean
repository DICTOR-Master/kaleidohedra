import HeptaFormula.Sector
import HeptaAngles.Checks

/-!
# Octahedron: the angle count of every shell is the formula

`octahedron_formula_all : ∀ n, a1 octahedron n = fO n`, with `a1` the count of distinct angles defined from the 3D model in
`HeptaAngles.Shells`, and `fO n = 4 (1 + Σ φ(m) [m even, 2 ≤ m ≤ n + 1] + Σ φ(m) [m odd, 3 ≤ m ≤ 2n + 3])`.

Proof. The eight body pieces are `(±e1, ±e2, ±e3)`, the axis is `e1`; a node of shell `n` is `(±m1, ±m2, ±m3)` with
`(m1, m2, m3) = 2k + o` (`k` a composition of `n`, `o` a corner offset), and its projection across the axis is `(±m2, ±m3)`.
`Mn_proj`, `Mn_even`, `Mn_odd1`, `Mn_odd2`: the pairs `(m2, m3)` are exactly those with both entries even and sum at most
`2n + 2`, or with odd sum at most `2n + 3` (the even entry at least 2 when the sum is `2n + 3`). `pres_only_if`, `pres_if`
(the presence rule): a reduced pair `(p, q)`, `p, q ≥ 1`, has a multiple among them exactly when `p + q` is even and at most
`n + 1`, or odd and at most `2n + 3`. So the set of angles (`key2`) is the four axis directions together with four copies
(the signs) of the set of these reduced pairs, whose number is the totient sum (`card_sector`).

With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula

/-! ## The body and the nodes -/

/-- The piece on the face `(s1 e1, s2 e2, s3 e3)`. -/
def oT (s1 s2 s3 : ℤ) : Tet := ((zI s1, (0, 0), (0, 0)), ((0, 0), zI s2, (0, 0)), ((0, 0), (0, 0), zI s3))

theorem octBody_eq : octBody = [oT 1 1 1, oT 1 1 (-1), oT 1 (-1) 1, oT 1 (-1) (-1), oT (-1) 1 1, oT (-1) 1 (-1),
    oT (-1) (-1) 1, oT (-1) (-1) (-1)] := by rfl

lemma mem_octBody (T : Tet) : T ∈ octBody ↔
    ∃ s1 s2 s3 : ℤ, (s1 = 1 ∨ s1 = -1) ∧ (s2 = 1 ∨ s2 = -1) ∧ (s3 = 1 ∨ s3 = -1) ∧ T = oT s1 s2 s3 := by
  rw [octBody_eq]
  simp only [List.mem_cons, List.not_mem_nil, or_false]
  constructor
  · rintro (rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl) <;> exact ⟨_, _, _, by simp, by simp, by simp, rfl⟩
  · rintro ⟨s1, s2, s3, rfl | rfl, rfl | rfl, rfl | rfl, rfl⟩ <;> simp

lemma lin_oct (s1 s2 s3 : ℤ) (m1 m2 m3 : ℕ) :
    lin (oT s1 s2 s3) m1 m2 m3 = (((m1 : ℤ) * s1, 0), ((m2 : ℤ) * s2, 0), ((m3 : ℤ) * s3, 0)) := by
  simp [lin, oT, zvAdd, zvZsmul, zpAdd, zpZsmul, zI]

/-- The coefficient triples of the nodes of shell `n`: `2k + o`. -/
def Mn (n : ℕ) (m : ℕ × ℕ × ℕ) : Prop :=
  ∃ k ∈ comps n, ∃ o ∈ offs, m = (2 * k.1 + o.1, 2 * k.2.1 + o.2.1, 2 * k.2.2 + o.2.2)

/-- The same for the corners other than the centre corner (the nodes of reading R2). -/
def MnO (n : ℕ) (m : ℕ × ℕ × ℕ) : Prop :=
  ∃ k ∈ comps n, ∃ o ∈ offsOut, m = (2 * k.1 + o.1, 2 * k.2.1 + o.2.1, 2 * k.2.2 + o.2.2)

/-- Every node of shell `n` is `(± m1, ± m2, ± m3)`. -/
lemma nodes_oct {n : ℕ} {X : ZV} (hX : X ∈ nodes octBody n) :
    ∃ s1 s2 s3 : ℤ, (s1 = 1 ∨ s1 = -1) ∧ (s2 = 1 ∨ s2 = -1) ∧ (s3 = 1 ∨ s3 = -1) ∧ ∃ m1 m2 m3 : ℕ,
      Mn n (m1, m2, m3) ∧ X = (((m1 : ℤ) * s1, 0), ((m2 : ℤ) * s2, 0), ((m3 : ℤ) * s3, 0)) := by
  obtain ⟨T, hT, k, hk, o, ho, rfl⟩ := (mem_nodes _ _ _).mp hX
  obtain ⟨s1, s2, s3, h1, h2, h3, rfl⟩ := (mem_octBody T).mp hT
  exact ⟨s1, s2, s3, h1, h2, h3, _, _, _, ⟨k, hk, o, ho, rfl⟩, lin_oct _ _ _ _ _ _⟩

/-- Every `(± m1, ± m2, ± m3)` with an outer coefficient triple is an outer node of shell `n`. -/
lemma outer_oct {n : ℕ} {s1 s2 s3 : ℤ} (h1 : s1 = 1 ∨ s1 = -1) (h2 : s2 = 1 ∨ s2 = -1) (h3 : s3 = 1 ∨ s3 = -1)
    {m1 m2 m3 : ℕ} (hM : MnO n (m1, m2, m3)) :
    (((m1 : ℤ) * s1, 0), ((m2 : ℤ) * s2, 0), ((m3 : ℤ) * s3, 0)) ∈ outerNodes octBody n := by
  obtain ⟨k, hk, o, ho, hm⟩ := hM
  rw [mem_outerNodes]
  refine ⟨oT s1 s2 s3, (mem_octBody _).mpr ⟨s1, s2, s3, h1, h2, h3, rfl⟩, k, hk, o, ho, ?_⟩
  simp only [Prod.mk.injEq] at hm
  obtain ⟨rfl, rfl, rfl⟩ := hm
  exact lin_oct _ _ _ _ _ _

lemma outer_sub_nodes (body : List Tet) (n : ℕ) {X : ZV} (hX : X ∈ outerNodes body n) : X ∈ nodes body n := by
  obtain ⟨T, hT, k, hk, o, ho, rfl⟩ := (mem_outerNodes _ _ _).mp hX
  exact (mem_nodes _ _ _).mpr ⟨T, hT, k, hk, o, List.mem_cons_of_mem _ ho, rfl⟩

/-! ## The pairs `(m2, m3)` of shell `n` -/

lemma Mn_proj {n m1 m2 m3 : ℕ} (h : Mn n (m1, m2, m3)) :
    (m2 % 2 = 0 ∧ m3 % 2 = 0 ∧ m2 + m3 ≤ 2 * n + 2) ∨ ((m2 + m3) % 2 = 1 ∧ m2 + m3 ≤ 2 * n + 3) := by
  obtain ⟨⟨a, b, c⟩, hk, o, ho, hm⟩ := h
  rw [mem_comps] at hk
  simp only [Prod.mk.injEq] at hm hk
  obtain ⟨-, rfl, rfl⟩ := hm
  simp only [offs, offsOut, List.mem_cons, List.not_mem_nil, or_false] at ho
  rcases ho with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only <;> omega

/-- `(2p, 2q)` with `p ≥ 1`, `p + q ≤ n + 1`. -/
lemma Mn_even (n p q : ℕ) (hp : 1 ≤ p) (h : p + q ≤ n + 1) : MnO n (2 * (n + 1 - p - q), 2 * p, 2 * q) := by
  refine ⟨(n + 1 - p - q, p - 1, q), by rw [mem_comps]; simp only; omega, (0, 2, 0), by simp [offsOut], ?_⟩
  simp only [Prod.mk.injEq]; omega

/-- `(p, q)`, `p` odd, `q ≥ 2` even, `p + q ≤ 2n + 3`. -/
lemma Mn_odd1 (n p q : ℕ) (hp : p % 2 = 1) (hq : q % 2 = 0) (hq2 : 2 ≤ q) (h : p + q ≤ 2 * n + 3) :
    MnO n (2 * n + 3 - p - q, p, q) := by
  refine ⟨((2 * n + 3 - p - q) / 2, (p - 1) / 2, (q - 2) / 2), by rw [mem_comps]; simp only; omega, (0, 1, 2),
    by simp [offsOut], ?_⟩
  simp only [Prod.mk.injEq]; omega

/-- `(p, q)`, `p ≥ 2` even, `q` odd, `p + q ≤ 2n + 3`. -/
lemma Mn_odd2 (n p q : ℕ) (hp : p % 2 = 0) (hq : q % 2 = 1) (hp2 : 2 ≤ p) (h : p + q ≤ 2 * n + 3) :
    MnO n (2 * n + 3 - p - q, p, q) := by
  refine ⟨((2 * n + 3 - p - q) / 2, (p - 2) / 2, (q - 1) / 2), by rw [mem_comps]; simp only; omega, (0, 2, 1),
    by simp [offsOut], ?_⟩
  simp only [Prod.mk.injEq]; omega

/-! ## The presence rule -/

/-- The sums `m = p + q` of the reduced pairs present in shell `n`. -/
def presO (n m : ℕ) : Prop := (m % 2 = 0 ∧ m ≤ n + 1) ∨ (m % 2 = 1 ∧ m ≤ 2 * n + 3)

instance (n : ℕ) : DecidablePred (presO n) := fun _ => inferInstanceAs (Decidable (_ ∨ _))

lemma presO_le (n : ℕ) : ∀ m, presO n m → m ≤ 2 * n + 3 := by
  intro m h
  unfold presO at h; omega

/-- Presence, only if: a multiple `g (p, q)` of a reduced pair among the pairs of shell `n` forces the bound on `p + q`. -/
theorem pres_only_if (n g p q : ℕ) (hc : Nat.Coprime p q) (hg : 0 < g)
    (h : ((g * p) % 2 = 0 ∧ (g * q) % 2 = 0 ∧ g * p + g * q ≤ 2 * n + 2) ∨
      ((g * p + g * q) % 2 = 1 ∧ g * p + g * q ≤ 2 * n + 3)) : presO n (p + q) := by
  have hle : p + q ≤ g * (p + q) := Nat.le_mul_of_pos_left _ hg
  have hadd : g * (p + q) = g * p + g * q := Nat.mul_add g p q
  unfold presO
  rcases Nat.mod_two_eq_zero_or_one (p + q) with he | ho
  · left
    refine ⟨he, ?_⟩
    rcases h with ⟨h1, h2, h3⟩ | ⟨h1, -⟩
    · have hg2 : 2 ≤ g := by
        by_contra hlt
        have g1 : g = 1 := by omega
        subst g1
        rw [one_mul] at h1 h2
        have d : 2 ∣ Nat.gcd p q := Nat.dvd_gcd (Nat.dvd_of_mod_eq_zero h1) (Nat.dvd_of_mod_eq_zero h2)
        rw [hc.gcd_eq_one] at d
        omega
      have : 2 * (p + q) ≤ g * (p + q) := Nat.mul_le_mul_right _ hg2
      omega
    · exfalso
      rw [← hadd, Nat.mul_mod, he] at h1
      simp at h1
  · right
    refine ⟨ho, ?_⟩
    rcases h with ⟨-, -, h3⟩ | ⟨-, h3⟩ <;> omega

/-- Presence, if: the multiple of the reduced pair that is a pair of shell `n`. -/
theorem pres_if (n p q : ℕ) (hp : 1 ≤ p) (hq : 1 ≤ q) (h : presO n (p + q)) :
    ∃ g m1, 0 < g ∧ MnO n (m1, g * p, g * q) := by
  rcases h with ⟨-, h2⟩ | ⟨h1, h2⟩
  · exact ⟨2, 2 * (n + 1 - p - q), by norm_num, Mn_even n p q hp h2⟩
  · rcases Nat.mod_two_eq_zero_or_one p with he | ho
    · refine ⟨1, 2 * n + 3 - p - q, by norm_num, ?_⟩
      rw [one_mul, one_mul]
      exact Mn_odd2 n p q he (by omega) (by omega) h2
    · refine ⟨1, 2 * n + 3 - p - q, by norm_num, ?_⟩
      rw [one_mul, one_mul]
      exact Mn_odd1 n p q ho (by omega) (by omega) h2

/-! ## Angles -/

lemma proj_oct (X : ZV) : proj octahedron.axis X = ((0, 0), X.2.1, X.2.2) := by
  obtain ⟨⟨a, b⟩, ⟨c, d⟩, ⟨e, f⟩⟩ := X
  simp [proj, octahedron, zI, zvSub, zvSmul, zvDot, zpSub, zpMul, zpAdd]

lemma zpPos_int (d : ℤ) : zpPos (d, 0) = true ↔ 0 < d := by
  rw [zpPos_iff]; simp [ev]

lemma sameDir_int (y z y' z' : ℤ) :
    sameDir ((0, 0), (y, 0), (z, 0)) ((0, 0), (y', 0), (z', 0)) ↔ (y * z' = z * y' ∧ 0 < y * y' + z * z') := by
  simp [sameDir, zvCross, zvDot, zpSub, zpMul, zpAdd, zvZero, zpPos_int, sub_eq_zero]

/-- The angle key of a node: the direction of `(y, z)`. -/
def kO (X : ZV) : ℤ × ℤ × ℕ × ℕ := key2 X.2.1.1 X.2.2.1

/-- The four axis directions of the plane across the axis. -/
def axis4 : Finset (ℤ × ℤ × ℕ × ℕ) := {(1, 0, 1, 0), (-1, 0, 1, 0), (0, 1, 0, 1), (0, -1, 0, 1)}

def pm : Finset ℤ := {1, -1}

/-- The set of angles of shell `n`: the axis directions, and the reduced pairs in each quadrant. -/
def anglesO (n : ℕ) : Finset (ℤ × ℤ × ℕ × ℕ) := axis4 ∪ pm ×ˢ (pm ×ˢ sector (2 * n + 3) (presO n))

lemma sign_pm_mul (s : ℤ) (hs : s = 1 ∨ s = -1) (m : ℕ) (hm : 0 < m) : Int.sign ((m : ℤ) * s) = s := by
  have : (0 : ℤ) < m := by exact_mod_cast hm
  rcases hs with rfl | rfl
  · rw [mul_one]; exact Int.sign_eq_one_of_pos this
  · rw [mul_neg_one]; exact Int.sign_eq_neg_one_of_neg (by omega)

lemma natAbs_pm_mul (s : ℤ) (hs : s = 1 ∨ s = -1) (m : ℕ) : ((m : ℤ) * s).natAbs = m := by
  rcases hs with rfl | rfl <;> simp

lemma mem_pm (s : ℤ) : s ∈ pm ↔ (s = 1 ∨ s = -1) := by simp [pm]

theorem image_kO (n : ℕ) (S : Finset ZV) (hsub : ∀ X ∈ S, X ∈ nodes octBody n)
    (hsup : ∀ X, X ∈ outerNodes octBody n → X ∈ S) :
    (S.filter (fun X => proj octahedron.axis X ≠ zvZero)).image kO = anglesO n := by
  ext ⟨s, t, p, q⟩
  simp only [Finset.mem_image, Finset.mem_filter, anglesO, Finset.mem_union, Finset.mem_product,
    mem_pm, mem_sector _ _ (presO_le n)]
  constructor
  · rintro ⟨X, ⟨hX, h0⟩, hk⟩
    obtain ⟨s1, s2, s3, h1, h2, h3, m1, m2, m3, hM, rfl⟩ := nodes_oct (hsub X hX)
    simp only [kO, key2, natAbs_pm_mul _ h2, natAbs_pm_mul _ h3, Prod.mk.injEq] at hk
    obtain ⟨hs, ht, hr⟩ := hk
    have hne : ¬ (m2 = 0 ∧ m3 = 0) := by
      rintro ⟨rfl, rfl⟩
      apply h0
      rw [proj_oct]
      simp [zvZero]
    obtain ⟨g, hg, hc, e2, e3⟩ := red_spec m2 m3 hne
    rw [hr] at hc e2 e3
    simp only at hc e2 e3
    rcases Nat.eq_zero_or_pos p with hp | hp
    · left
      subst hp
      have hq1 : q = 1 := by simpa using hc
      subst hq1
      have hm2 : m2 = 0 := by rw [e2]; simp
      have hm3 : 0 < m3 := by omega
      subst hm2
      rw [sign_pm_mul _ h3 _ hm3] at ht
      simp only [Nat.cast_zero, zero_mul, Int.sign_zero] at hs
      subst hs ht
      rcases h3 with rfl | rfl <;> simp [axis4]
    rcases Nat.eq_zero_or_pos q with hq | hq
    · left
      subst hq
      have hp1 : p = 1 := by simpa using hc
      subst hp1
      have hm3 : m3 = 0 := by rw [e3]; simp
      have hm2 : 0 < m2 := by omega
      subst hm3
      rw [sign_pm_mul _ h2 _ hm2] at hs
      simp only [Nat.cast_zero, zero_mul, Int.sign_zero] at ht
      subst hs ht
      rcases h2 with rfl | rfl <;> simp [axis4]
    · right
      have hm2 : 0 < m2 := by rw [e2]; exact Nat.mul_pos hg hp
      have hm3 : 0 < m3 := by rw [e3]; exact Nat.mul_pos hg hq
      rw [sign_pm_mul _ h2 _ hm2] at hs
      rw [sign_pm_mul _ h3 _ hm3] at ht
      subst hs ht
      refine ⟨h2, h3, hp, hq, hc, ?_⟩
      have := Mn_proj hM
      rw [e2, e3] at this
      exact pres_only_if n g p q hc hg this
  · rintro (hax | ⟨hs, ht, hp, hq, hc, hpr⟩)
    · simp only [axis4, Finset.mem_insert, Finset.mem_singleton, Prod.mk.injEq] at hax
      have hM2 : MnO n (2 * n, 2, 0) := ⟨(n, 0, 0), by rw [mem_comps]; simp, (0, 2, 0), by simp [offsOut], by simp⟩
      have hM3 : MnO n (2 * n, 0, 2) := ⟨(n, 0, 0), by rw [mem_comps]; simp, (0, 0, 2), by simp [offsOut], by simp⟩
      have r20 : red (2, 0) = (1, 0) := by decide
      have r02 : red (0, 2) = (0, 1) := by decide
      rcases hax with ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩ | ⟨rfl, rfl, rfl, rfl⟩
      · refine ⟨_, ⟨hsup _ (outer_oct (s1 := 1) (s2 := 1) (s3 := 1) (by simp) (by simp) (by simp) hM2), ?_⟩, ?_⟩
        · rw [proj_oct]; simp [zvZero]
        · simp [kO, key2, r20]
      · refine ⟨_, ⟨hsup _ (outer_oct (s1 := 1) (s2 := -1) (s3 := 1) (by simp) (by simp) (by simp) hM2), ?_⟩, ?_⟩
        · rw [proj_oct]; simp [zvZero]
        · simp [kO, key2, r20]
      · refine ⟨_, ⟨hsup _ (outer_oct (s1 := 1) (s2 := 1) (s3 := 1) (by simp) (by simp) (by simp) hM3), ?_⟩, ?_⟩
        · rw [proj_oct]; simp [zvZero]
        · simp [kO, key2, r02]
      · refine ⟨_, ⟨hsup _ (outer_oct (s1 := 1) (s2 := 1) (s3 := -1) (by simp) (by simp) (by simp) hM3), ?_⟩, ?_⟩
        · rw [proj_oct]; simp [zvZero]
        · simp [kO, key2, r02]
    · obtain ⟨g, m1, hg, hM⟩ := pres_if n p q hp hq hpr
      have hgp : 0 < g * p := Nat.mul_pos hg hp
      have hgq : 0 < g * q := Nat.mul_pos hg hq
      refine ⟨_, ⟨hsup _ (outer_oct (s1 := 1) (by simp) hs ht hM), ?_⟩, ?_⟩
      · rw [proj_oct]
        intro e
        simp only [zvZero, Prod.mk.injEq] at e
        have := e.2.1.1
        rcases hs with rfl | rfl <;> simp at this <;> omega
      · simp only [kO, key2, natAbs_pm_mul _ hs, natAbs_pm_mul _ ht, sign_pm_mul _ hs _ hgp, sign_pm_mul _ ht _ hgq,
          red_mul g p q hg hc]

lemma disjoint_anglesO (n : ℕ) : Disjoint axis4 (pm ×ˢ (pm ×ˢ sector (2 * n + 3) (presO n))) := by
  rw [Finset.disjoint_left]
  rintro ⟨s, t, p, q⟩ hax hpr
  simp only [Finset.mem_product, mem_sector _ _ (presO_le n)] at hpr
  simp only [axis4, Finset.mem_insert, Finset.mem_singleton, Prod.mk.injEq] at hax
  omega

theorem card_anglesO (n : ℕ) : (anglesO n).card = 4 + 4 * (sector (2 * n + 3) (presO n)).card := by
  unfold anglesO
  rw [Finset.card_union_of_disjoint (disjoint_anglesO n), Finset.card_product, Finset.card_product]
  have h1 : axis4.card = 4 := by decide
  have h2 : pm.card = 2 := by decide
  rw [h1, h2]; ring

theorem sum_presO (n : ℕ) :
    ∑ m ∈ (Finset.range (2 * n + 3 + 1)).filter (fun m => 2 ≤ m ∧ presO n m), Nat.totient m
      = phiSum 2 (n + 1) isEven + phiSum 3 (2 * n + 3) isOdd := by
  rw [phiSum_eq, phiSum_eq, ← Finset.sum_union]
  · apply Finset.sum_congr _ (fun _ _ => rfl)
    ext m
    simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_union, isEven, isOdd, beq_iff_eq]
    unfold presO
    omega
  · rw [Finset.disjoint_left]
    intro m h1 h2
    simp only [Finset.mem_filter, Finset.mem_range, isEven, isOdd, beq_iff_eq] at h1 h2
    omega

/-- The count for any set of nodes between the outer corners and all corners of shell `n`. -/
theorem angleCount_oct (n : ℕ) (S : Finset ZV) (hsub : ∀ X ∈ S, X ∈ nodes octBody n)
    (hsup : ∀ X, X ∈ outerNodes octBody n → X ∈ S) : angleCount octahedron.axis S = fO n := by
  have hk : ∀ X ∈ S.filter (fun X => proj octahedron.axis X ≠ zvZero),
      ∀ Y ∈ S.filter (fun X => proj octahedron.axis X ≠ zvZero),
      kO X = kO Y ↔ sameDir (proj octahedron.axis X) (proj octahedron.axis Y) := by
    intro X hX Y hY
    rw [Finset.mem_filter] at hX hY
    obtain ⟨hX, hX0⟩ := hX
    obtain ⟨hY, hY0⟩ := hY
    obtain ⟨s1, s2, s3, -, -, -, m1, m2, m3, -, rfl⟩ := nodes_oct (hsub X hX)
    obtain ⟨t1, t2, t3, -, -, -, l1, l2, l3, -, rfl⟩ := nodes_oct (hsub Y hY)
    rw [proj_oct] at hX0 hY0 ⊢
    rw [proj_oct]
    simp only [kO]
    rw [sameDir_int]
    apply key2_eq_iff
    · rintro ⟨e1, e2⟩; apply hX0; simp [zvZero, e1, e2]
    · rintro ⟨e1, e2⟩; apply hY0; simp [zvZero, e1, e2]
  unfold angleCount
  rw [classCount_eq_card_image _ _ kO hk, image_kO n S hsub hsup, card_anglesO, card_sector _ _ (presO_le n), sum_presO]
  unfold fO
  ring

/-- Octahedron, reading R1: the number of distinct angles of shell `n` is the formula, for every `n`. -/
theorem octahedron_formula_all (n : ℕ) : a1 octahedron n = fO n :=
  angleCount_oct n _ (fun _ hX => List.mem_toFinset.mp hX)
    (fun _ hX => List.mem_toFinset.mpr (outer_sub_nodes _ _ hX))

/-- Octahedron, reading R2 (only the nodes that are no node of an earlier shell): the same formula, for every `n`. -/
theorem octahedron_formula_all_R2 (n : ℕ) : a2 octahedron n = fO n := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · rw [a2_zero]; exact octahedron_formula_all 0
  · rw [R2_rule_oct hn]
    exact angleCount_oct n _ (fun _ hX => outer_sub_nodes _ _ (List.mem_toFinset.mp hX))
      (fun _ hX => List.mem_toFinset.mpr hX)

end HeptaFormula
