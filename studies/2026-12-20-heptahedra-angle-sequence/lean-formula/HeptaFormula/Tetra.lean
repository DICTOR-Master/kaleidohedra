import HeptaFormula.Plane

/-!
# Tetrahedron: the angle count of every shell is the formula

`tetrahedron_formula_all : ∀ n, a1 tetrahedron n = fT n` (and the same for reading R2), with
`fT n = 3 (1 + Ψ(n) + Σ φ(m) [m even, n + 2 ≤ m ≤ 2n, m ≡ 2n mod 6])`.

Proof. Axis `(1, 1, 1)`; in the plane coordinates of `Plane` the corner `(1, 1, 1)` is `(0, 0)` and the other three corners
are `2 u1`, `2 u2`, `2 u3` (`u3 = -u1 - u2`). Three sectors of 120° (`Ms3`), mapped onto each other by the turn round the
axis (`tet_mapsTo`, `tet_mapsOnto`). In the sector from `u1` to `u2` the nodes are `2 (m2, m3)` (a piece holding the axis
corner) and `2 (m1 - m3, m2 - m3)` (the piece opposite the axis corner). `presT_only_if_A`, `presT_only_if_B`, `presT_if`
(the presence rule): a reduced pair `(p, q)`, `p, q ≥ 1`, has a multiple among them exactly when `p + q ≤ n + 1`, or `p + q`
is odd and at most `2n + 3`, or `p + q` is even, at most `2n` and `≡ 2n (mod 6)`.

With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula

/-! ## The body -/

def tetI : List IT :=
  [((1, 1, 1), (1, -1, -1), (-1, 1, -1)), ((1, 1, 1), (1, -1, -1), (-1, -1, 1)), ((1, 1, 1), (-1, 1, -1), (-1, -1, 1)),
    ((1, -1, -1), (-1, 1, -1), (-1, -1, 1))]

theorem tetBody_eq : tetBody = tetI.map embT := by rfl

theorem tet_axis : tetrahedron.axis = ax111 := by rfl

/-- The projected pieces. -/
def tetB2 : List Cone2 :=
  [((0, 0), (2, 0), (0, 2)), ((0, 0), (2, 0), (-2, -2)), ((0, 0), (0, 2), (-2, -2)), ((2, 0), (0, 2), (-2, -2))]

theorem tetB2_eq : tetI.map cone2 = tetB2 := by decide

/-- The three sectors: from `u1` to `u2`, from `u2` to `u3`, from `u3` to `u1`. -/
def Ms3 : List Mat := [(1, 0, 0, 1), (-1, 1, -1, 0), (0, -1, 1, -1)]

lemma Ms3_nodup : Ms3.Nodup := by decide

lemma Ms3_det : ∀ M ∈ Ms3, det M ≠ 0 := by decide

lemma Ms3_disj : ∀ v, ∀ M ∈ Ms3, ∀ M' ∈ Ms3, inSec M v → inSec M' v → M = M' := by
  intro v M hM M' hM'
  simp only [Ms3, List.mem_cons, List.not_mem_nil, or_false] at hM hM'
  rcases hM with rfl | rfl | rfl <;> rcases hM' with rfl | rfl | rfl <;> intro a b <;>
    simp only [inSec, app] at a b <;> first | rfl | (exfalso; omega)

lemma Ms3_cover : ∀ v : ℤ × ℤ, v ≠ (0, 0) → ∃ M ∈ Ms3, inSec M v := by
  rintro ⟨x, y⟩ h
  have h' : ¬ (x = 0 ∧ y = 0) := by rintro ⟨rfl, rfl⟩; exact h rfl
  simp only [Ms3, List.mem_cons, List.not_mem_nil, or_false, exists_eq_or_imp, exists_eq_left, inSec, app]
  omega

theorem tet_mapsTo : ∀ M ∈ Ms3, mapsTo M tetB2 tetB2 = true := by decide

theorem tet_mapsOnto : ∀ M ∈ Ms3, mapsOnto M tetB2 tetB2 = true := by decide

/-! ## The presence rule -/

/-- The sums `m = p + q` of the reduced pairs present in a sector of shell `n`. -/
def presT (n m : ℕ) : Prop := m ≤ n + 1 ∨ (m % 2 = 1 ∧ m ≤ 2 * n + 3) ∨ (m % 2 = 0 ∧ m ≤ 2 * n ∧ m % 6 = (2 * n) % 6)

instance (n : ℕ) : DecidablePred (presT n) := fun _ => inferInstanceAs (Decidable (_ ∨ _))

lemma presT_le (n : ℕ) : ∀ m, presT n m → m ≤ 2 * n + 3 := by
  intro m h
  unfold presT at h; omega

lemma presT_of_presO {n m : ℕ} (h : presO n m) : presT n m := by
  unfold presO at h; unfold presT; omega

/-- The parities of a coefficient triple. -/
lemma Mn_par {n a b c : ℕ} (h : Mn n (a, b, c)) :
    (a % 2 = 0 ∧ b % 2 = 0 ∧ c % 2 = 0 ∧ a + b + c ≤ 2 * n + 2) ∨
      (a + b + c = 2 * n + 3 ∧ ((a % 2 = 1 ∧ b % 2 = 0 ∧ c % 2 = 0) ∨ (a % 2 = 0 ∧ b % 2 = 1 ∧ c % 2 = 0) ∨
        (a % 2 = 0 ∧ b % 2 = 0 ∧ c % 2 = 1))) := by
  obtain ⟨⟨k1, k2, k3⟩, hk, o, ho, hm⟩ := h
  rw [mem_comps] at hk
  simp only [Prod.mk.injEq] at hm hk
  obtain ⟨rfl, rfl, rfl⟩ := hm
  simp only [offs, offsOut, List.mem_cons, List.not_mem_nil, or_false] at ho
  rcases ho with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only <;> omega

/-- Presence, only if, pieces holding the axis corner: the node `m1 A + g p T2 + g q T3`. -/
theorem presT_only_if_A (n g p q m1 : ℕ) (hc : Nat.Coprime p q) (hg : 0 < g) (h : Mn n (m1, g * p, g * q)) :
    presT n (p + q) :=
  presT_of_presO (pres_only_if n g p q hc hg (Mn_proj h))

/-- Presence, only if, the piece opposite the axis corner: the node `(g p + c) T1 + (g q + c) T2 + c T3`. -/
theorem presT_only_if_B (n g p q c : ℕ) (hc : Nat.Coprime p q) (hg : 0 < g)
    (h : Mn n (g * p + c, g * q + c, c)) : presT n (p + q) := by
  rcases Mn_par h with ⟨h1, h2, h3, h4⟩ | ⟨h0, ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩⟩
  · exact presT_of_presO (pres_only_if n g p q hc hg (Or.inl ⟨by omega, by omega, by omega⟩))
  · exact presT_of_presO (pres_only_if n g p q hc hg (Or.inr ⟨by omega, by omega⟩))
  · exact presT_of_presO (pres_only_if n g p q hc hg (Or.inr ⟨by omega, by omega⟩))
  · have hgp : (g * p) % 2 = 1 := by omega
    have hgq : (g * q) % 2 = 1 := by omega
    have o1 := Nat.odd_mul.mp (Nat.odd_iff.mpr hgp)
    have o2 := Nat.odd_mul.mp (Nat.odd_iff.mpr hgq)
    have hg1 := Nat.odd_iff.mp o1.1
    have hp1 := Nat.odd_iff.mp o1.2
    have hq1 := Nat.odd_iff.mp o2.2
    unfold presT
    rcases Nat.lt_or_ge g 3 with hlt | hge
    · have g1 : g = 1 := by omega
      subst g1
      rw [one_mul] at h0
      rw [one_mul] at h0
      omega
    · have h5 : 3 * (p + q) ≤ g * (p + q) := Nat.mul_le_mul_right _ hge
      have h6 : g * (p + q) = g * p + g * q := Nat.mul_add g p q
      omega

lemma odd_of_coprime_even_sum {p q : ℕ} (hc : Nat.Coprime p q) (h : (p + q) % 2 = 0) : p % 2 = 1 ∧ q % 2 = 1 := by
  by_contra hn
  have h1 : p % 2 = 0 := by omega
  have h2 : q % 2 = 0 := by omega
  have d : 2 ∣ Nat.gcd p q := Nat.dvd_gcd (Nat.dvd_of_mod_eq_zero h1) (Nat.dvd_of_mod_eq_zero h2)
  rw [hc.gcd_eq_one] at d
  omega

/-- Presence, if: a node of a piece holding the axis corner, or of the piece opposite it. -/
theorem presT_if (n p q : ℕ) (hp : 1 ≤ p) (hq : 1 ≤ q) (hc : Nat.Coprime p q) (h : presT n (p + q)) :
    (∃ g m1, 0 < g ∧ MnO n (m1, g * p, g * q)) ∨ (∃ c, MnO n (p + c, q + c, c)) := by
  by_cases hO : presO n (p + q)
  · exact Or.inl (pres_if n p q hp hq hO)
  · right
    have h' : (p + q) % 2 = 0 ∧ p + q ≤ 2 * n ∧ (p + q) % 6 = (2 * n) % 6 := by
      unfold presT at h; unfold presO at hO; omega
    obtain ⟨hp1, hq1⟩ := odd_of_coprime_even_sum hc h'.1
    refine ⟨(2 * n - (p + q)) / 3 + 1, ((p + ((2 * n - (p + q)) / 3 + 1) - 2) / 2, (q + ((2 * n - (p + q)) / 3 + 1)) / 2,
      ((2 * n - (p + q)) / 3) / 2), by rw [mem_comps]; simp only; omega, (2, 0, 1), by simp [offsOut], ?_⟩
    simp only [Prod.mk.injEq]; omega

/-! ## The reduced pairs of a sector -/

/-- The reduced pairs of the sector: the ray `u1`, and the pairs given by the presence rule. -/
def pairsT (n : ℕ) : Finset (ℕ × ℕ) := insert (1, 0) (sector (2 * n + 3) (presT n))

lemma red_zero_right (a : ℕ) (ha : 0 < a) : red (a, 0) = (1, 0) := by
  show (a / Nat.gcd a 0, 0 / Nat.gcd a 0) = (1, 0)
  rw [Nat.gcd_zero_right, Nat.div_self ha, Nat.zero_div]

lemma red_mul_left (c a b : ℕ) (hc : 0 < c) : red (c * a, c * b) = red (a, b) := by
  show ((c * a) / Nat.gcd (c * a) (c * b), (c * b) / Nat.gcd (c * a) (c * b)) = (a / Nat.gcd a b, b / Nat.gcd a b)
  rw [Nat.gcd_mul_left, Nat.mul_div_mul_left _ _ hc, Nat.mul_div_mul_left _ _ hc]

/-- A pair with a coprime description `(g p, g q)`: its reduced pair is in `pairsT` when the rule holds for `p + q`. -/
lemma mem_pairsT_of (n a b : ℕ) (ha : 0 < a)
    (h : ∀ g p q, 0 < g → Nat.Coprime p q → a = g * p → b = g * q → presT n (p + q)) : red (a, b) ∈ pairsT n := by
  unfold pairsT
  rcases Nat.eq_zero_or_pos b with rfl | hb
  · rw [red_zero_right a ha]; exact Finset.mem_insert_self _ _
  · obtain ⟨g, hg, hc, e1, e2⟩ := red_spec a b (by omega)
    apply Finset.mem_insert_of_mem
    rw [show red (a, b) = ((red (a, b)).1, (red (a, b)).2) from rfl, mem_sector _ _ (presT_le n)]
    refine ⟨?_, ?_, hc, h g _ _ hg hc e1 e2⟩
    · rcases Nat.eq_zero_or_pos (red (a, b)).1 with h0 | h0
      · rw [h0] at e1; omega
      · exact h0
    · rcases Nat.eq_zero_or_pos (red (a, b)).2 with h0 | h0
      · rw [h0] at e2; omega
      · exact h0

lemma redZ_two (a b : ℕ) : redZ (2 * (a : ℤ), 2 * (b : ℤ)) = red (a, b) := by
  unfold redZ
  have e1 : (2 * (a : ℤ)).toNat = 2 * a := by omega
  have e2 : (2 * (b : ℤ)).toNat = 2 * b := by omega
  simp only [e1, e2]
  exact red_mul_left 2 a b (by norm_num)

theorem tet_R1 (n : ℕ) : ∀ w, Dp offs n tetB2 w → 0 < w.1 → 0 ≤ w.2 → redZ w ∈ pairsT n := by
  rintro w ⟨c, hc, ⟨m1, m2, m3⟩, hm, rfl⟩ h1 h2
  simp only [tetB2, List.mem_cons, List.not_mem_nil, or_false] at hc
  rcases hc with rfl | rfl | rfl | rfl <;> simp only [comb] at h1 h2 ⊢
  · have e : ((m1 : ℤ) * 0 + m2 * 2 + m3 * 0, (m1 : ℤ) * 0 + m2 * 0 + m3 * 2) = (2 * (m2 : ℤ), 2 * (m3 : ℤ)) := by
      simp only [Prod.mk.injEq]; constructor <;> ring
    rw [e, redZ_two]
    apply mem_pairsT_of n m2 m3 (by omega)
    rintro g p q hg hcp rfl rfl
    exact presT_only_if_A n g p q m1 hcp hg hm
  · have hm3 : m3 = 0 := by omega
    subst hm3
    have e : ((m1 : ℤ) * 0 + m2 * 2 + ((0 : ℕ) : ℤ) * -2, (m1 : ℤ) * 0 + m2 * 0 + ((0 : ℕ) : ℤ) * -2)
        = (2 * (m2 : ℤ), 2 * ((0 : ℕ) : ℤ)) := by
      simp only [Prod.mk.injEq]; constructor <;> push_cast <;> ring
    rw [e, redZ_two]
    apply mem_pairsT_of n m2 0 (by omega)
    rintro g p q hg hcp rfl e0
    rw [e0] at hm
    exact presT_only_if_A n g p q m1 hcp hg hm
  · exfalso; omega
  · obtain ⟨a, rfl⟩ : ∃ a, m1 = a + m3 := ⟨m1 - m3, by omega⟩
    obtain ⟨b, rfl⟩ : ∃ b, m2 = b + m3 := ⟨m2 - m3, by omega⟩
    have e : (((a + m3 : ℕ) : ℤ) * 2 + ((b + m3 : ℕ) : ℤ) * 0 + (m3 : ℤ) * -2,
        ((a + m3 : ℕ) : ℤ) * 0 + ((b + m3 : ℕ) : ℤ) * 2 + (m3 : ℤ) * -2) = (2 * (a : ℤ), 2 * (b : ℤ)) := by
      simp only [Prod.mk.injEq]; constructor <;> push_cast <;> ring
    rw [e, redZ_two]
    apply mem_pairsT_of n a b (by push_cast at h1; omega)
    rintro g p q hg hcp rfl rfl
    exact presT_only_if_B n g p q m3 hcp hg hm

theorem tet_R2 (n : ℕ) : ∀ r ∈ pairsT n, ∃ w, Dp offsOut n tetB2 w ∧ 0 < w.1 ∧ 0 ≤ w.2 ∧ redZ w = r := by
  rintro ⟨p, q⟩ hr
  unfold pairsT at hr
  rw [Finset.mem_insert, mem_sector _ _ (presT_le n)] at hr
  rcases hr with hr | ⟨hp, hq, hc, hpr⟩
  · rw [Prod.mk.injEq] at hr
    obtain ⟨rfl, rfl⟩ := hr
    refine ⟨comb (2 * n, 2, 0) ((0, 0), (2, 0), (0, 2)), ⟨_, by simp [tetB2], _,
      ⟨(n, 0, 0), by rw [mem_comps]; simp, (0, 2, 0), by simp [offsOut], by simp⟩, rfl⟩, by simp [comb], by simp [comb], ?_⟩
    have e : comb (2 * n, 2, 0) ((0, 0), (2, 0), (0, 2)) = (2 * ((2 : ℕ) : ℤ), 2 * ((0 : ℕ) : ℤ)) := by
      simp [comb]
    rw [e, redZ_two]
    decide
  · rcases presT_if n p q hp hq hc hpr with ⟨g, m1, hg, hM⟩ | ⟨c, hM⟩
    · have e : comb (m1, g * p, g * q) ((0, 0), (2, 0), (0, 2)) = (2 * ((g * p : ℕ) : ℤ), 2 * ((g * q : ℕ) : ℤ)) := by
        simp only [comb, Prod.mk.injEq]; constructor <;> ring
      have hgp : 0 < g * p := Nat.mul_pos hg hp
      refine ⟨comb (m1, g * p, g * q) ((0, 0), (2, 0), (0, 2)), ⟨_, by simp [tetB2], _, hM, rfl⟩, ?_, ?_, ?_⟩
      · rw [e]; simp only; omega
      · rw [e]; simp only; omega
      · rw [e, redZ_two, red_mul g p q hg hc]
    · have e : comb (p + c, q + c, c) ((2, 0), (0, 2), (-2, -2)) = (2 * (p : ℤ), 2 * (q : ℤ)) := by
        simp only [comb, Prod.mk.injEq]; constructor <;> push_cast <;> ring
      refine ⟨comb (p + c, q + c, c) ((2, 0), (0, 2), (-2, -2)), ⟨_, by simp [tetB2], _, hM, rfl⟩, ?_, ?_, ?_⟩
      · rw [e]; simp only; omega
      · rw [e]; simp only; omega
      · rw [e, redZ_two]
        have := red_mul 1 p q (by norm_num) hc
        rwa [one_mul, one_mul] at this

/-! ## The count -/

theorem sum_presT (n : ℕ) :
    ∑ m ∈ (Finset.range (2 * n + 3 + 1)).filter (fun m => 2 ≤ m ∧ presT n m), Nat.totient m
      = psi n + phiSum (n + 2) (2 * n) (fun m => isEven m && (m % 6 == (2 * n) % 6)) := by
  have hset : (Finset.range (2 * n + 3 + 1)).filter (fun m => 2 ≤ m ∧ presT n m)
      = (Finset.range (n + 1 + 1)).filter (fun m => 2 ≤ m ∧ anyM m = true) ∪
        (Finset.range (2 * n + 3 + 1)).filter (fun m => n + 2 ≤ m ∧ isOdd m = true) ∪
        (Finset.range (2 * n + 1)).filter
          (fun m => n + 2 ≤ m ∧ (isEven m && (m % 6 == (2 * n) % 6)) = true) := by
    ext m
    simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_union, isEven, isOdd, anyM, beq_iff_eq,
      Bool.and_eq_true, and_true]
    unfold presT
    omega
  have d1 : Disjoint ((Finset.range (n + 1 + 1)).filter (fun m => 2 ≤ m ∧ anyM m = true))
      ((Finset.range (2 * n + 3 + 1)).filter (fun m => n + 2 ≤ m ∧ isOdd m = true)) := by
    rw [Finset.disjoint_left]
    intro m h1 h2
    simp only [Finset.mem_filter, Finset.mem_range, isOdd, anyM, beq_iff_eq] at h1 h2
    omega
  have d2 : Disjoint ((Finset.range (n + 1 + 1)).filter (fun m => 2 ≤ m ∧ anyM m = true) ∪
      (Finset.range (2 * n + 3 + 1)).filter (fun m => n + 2 ≤ m ∧ isOdd m = true))
      ((Finset.range (2 * n + 1)).filter (fun m => n + 2 ≤ m ∧ (isEven m && (m % 6 == (2 * n) % 6)) = true)) := by
    rw [Finset.disjoint_left]
    intro m h1 h2
    simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_union, isEven, isOdd, beq_iff_eq,
      Bool.and_eq_true] at h1 h2
    omega
  unfold psi
  rw [phiSum_eq, phiSum_eq, phiSum_eq, hset, Finset.sum_union d2, Finset.sum_union d1]

theorem card_pairsT (n : ℕ) :
    (pairsT n).card = 1 + psi n + phiSum (n + 2) (2 * n) (fun m => isEven m && (m % 6 == (2 * n) % 6)) := by
  unfold pairsT
  rw [Finset.card_insert_of_notMem, card_sector _ _ (presT_le n), sum_presT]
  · ring
  · rw [mem_sector _ _ (presT_le n)]
    omega

/-- The count for any set of nodes between the outer corners and all corners of shell `n`. -/
theorem angleCount_tet (n : ℕ) (S : Finset ZV) (hsub : ∀ X ∈ S, X ∈ nodes tetBody n)
    (hsup : ∀ X, X ∈ outerNodes tetBody n → X ∈ S) : angleCount tetrahedron.axis S = fT n := by
  rw [tet_axis]
  rw [tetBody_eq] at hsub hsup
  rw [angleCount_111 tetI n S hsub hsup Ms3 Ms3_nodup Ms3_det Ms3_disj Ms3_cover tetB2
    (by rw [tetB2_eq]; exact tet_mapsTo) (by rw [tetB2_eq]; exact tet_mapsOnto) (pairsT n) (tet_R1 n) (tet_R2 n),
    card_pairsT]
  rfl

/-- Tetrahedron, reading R1: the number of distinct angles of shell `n` is the formula, for every `n`. -/
theorem tetrahedron_formula_all (n : ℕ) : a1 tetrahedron n = fT n :=
  angleCount_tet n _ (fun _ hX => List.mem_toFinset.mp hX)
    (fun _ hX => List.mem_toFinset.mpr (outer_sub_nodes _ _ hX))

/-- Tetrahedron, reading R2 (only the nodes that are no node of an earlier shell): the same formula, for every `n`. -/
theorem tetrahedron_formula_all_R2 (n : ℕ) : a2 tetrahedron n = fT n := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · rw [a2_zero]; exact tetrahedron_formula_all 0
  · rw [R2_rule_tet hn]
    exact angleCount_tet n _ (fun _ hX => outer_sub_nodes _ _ (List.mem_toFinset.mp hX))
      (fun _ hX => List.mem_toFinset.mpr hX)

end HeptaFormula
