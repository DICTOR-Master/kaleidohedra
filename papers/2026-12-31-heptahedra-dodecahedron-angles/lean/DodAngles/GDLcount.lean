import DodAngles.GDLowMain
import DodAngles.GoldenL
import DodAngles.PartialTotient

/-! # Theorem 5(b): `#Lfin(n) = L(n)` -/

open Finset

namespace DodAngles.GDec

/-- `#{1 ≤ b < d/2 : gcd(b, d) = 1}`. -/
def phih (d : ℕ) : ℕ := ((Icc 1 d).filter (fun b => 2 * b < d ∧ Nat.Coprime b d)).card

lemma phih_two_mul {d : ℕ} (hd : 3 ≤ d) : 2 * phih d = Nat.totient d := by
  rw [← totient_eq_coprimeUpTo, coprimeUpTo]
  have hsplit : (Icc 1 d).filter (fun r => Nat.Coprime r d) =
      (Icc 1 d).filter (fun b => 2 * b < d ∧ Nat.Coprime b d) ∪
      (Icc 1 d).filter (fun b => d < 2 * b ∧ Nat.Coprime b d) := by
    ext r
    simp only [mem_filter, mem_union, mem_Icc]
    constructor
    · rintro ⟨hr, hc⟩
      rcases lt_trichotomy (2 * r) d with h | h | h
      · exact Or.inl ⟨hr, h, hc⟩
      · exfalso
        have : Nat.gcd r d = r := Nat.gcd_eq_left ⟨2, by omega⟩
        have hc' : Nat.gcd r d = 1 := hc
        omega
      · exact Or.inr ⟨hr, h, hc⟩
    · rintro (⟨hr, -, hc⟩ | ⟨hr, -, hc⟩) <;> exact ⟨hr, hc⟩
  rw [hsplit, card_union_of_disjoint (disjoint_filter.mpr (fun r _ h1 h2 => by omega))]
  have hbij : ((Icc 1 d).filter (fun b => d < 2 * b ∧ Nat.Coprime b d)).card = phih d := by
    unfold phih
    have cop : ∀ b, b ≤ d → (Nat.Coprime (d - b) d ↔ Nat.Coprime b d) := fun b hb => by
      unfold Nat.Coprime; rw [Nat.gcd_self_sub_left hb]
    refine card_nbij' (fun b => d - b) (fun b => d - b) ?_ ?_ ?_ ?_
    · intro b hb
      simp only [coe_filter, Set.mem_setOf_eq, mem_Icc] at hb ⊢
      obtain ⟨⟨h1, h2⟩, h3, h4⟩ := hb
      have hbd : b ≠ d := fun h => by subst h; rw [Nat.coprime_self] at h4; omega
      exact ⟨⟨by omega, by omega⟩, by omega, (cop b h2).mpr h4⟩
    · intro b hb
      simp only [coe_filter, Set.mem_setOf_eq, mem_Icc] at hb ⊢
      obtain ⟨⟨h1, h2⟩, h3, h4⟩ := hb
      exact ⟨⟨by omega, by omega⟩, by omega, (cop b h2).mpr h4⟩
    · intro b hb
      simp only [coe_filter, Set.mem_setOf_eq, mem_Icc] at hb
      obtain ⟨⟨h1, h2⟩, h3, h4⟩ := hb
      show d - (d - b) = b
      omega
    · intro b hb
      simp only [coe_filter, Set.mem_setOf_eq, mem_Icc] at hb
      obtain ⟨⟨h1, h2⟩, h3, h4⟩ := hb
      show d - (d - b) = b
      omega
  rw [hbij]; unfold phih; ring

lemma phih_small {d : ℕ} (hd : d ≤ 2) : phih d = 0 := by
  unfold phih
  rw [card_eq_zero, filter_eq_empty_iff]
  intro b hb
  simp only [mem_Icc] at hb
  omega

/-- `2 Σ_{d ∣ M} phih d + 1 + [2 ∣ M] = M`. -/
lemma sum_phih {M : ℕ} (hM : 1 ≤ M) :
    2 * ∑ d ∈ M.divisors, phih d + 1 + (if 2 ∣ M then 1 else 0) = M := by
  have key : ∀ d ∈ M.divisors, 2 * phih d + (if d = 1 then 1 else 0) + (if d = 2 then 1 else 0) = Nat.totient d := by
    intro d hd
    have hd0 : 0 < d := Nat.pos_of_mem_divisors hd
    rcases (show d = 1 ∨ d = 2 ∨ 3 ≤ d by omega) with rfl | rfl | h
    · simp [phih_small]
    · simp [phih_small]
    · rw [phih_two_mul h, if_neg (by omega), if_neg (by omega)]; rfl
  have hs := Nat.sum_totient M
  rw [← sum_congr rfl key, sum_add_distrib, sum_add_distrib, ← mul_sum] at hs
  rw [sum_ite_eq' M.divisors 1, sum_ite_eq' M.divisors 2] at hs
  have h1 : (1 : ℕ) ∈ M.divisors := Nat.mem_divisors.mpr ⟨one_dvd _, by omega⟩
  rw [if_pos h1] at hs
  by_cases h2 : 2 ∣ M
  · rw [if_pos (Nat.mem_divisors.mpr ⟨h2, by omega⟩)] at hs
    rw [if_pos h2]; omega
  · rw [if_neg (fun h => h2 (Nat.mem_divisors.mp h).1)] at hs
    rw [if_neg h2]; omega

/-- A plane triple with coprime `a, b ≥ 1` has no single odd entry. -/
lemma not_odd1 {a b : ℕ} (hc : Nat.Coprime a b) : ¬ HeptaFormula.odd1 a b (a + 3 * b) := by
  intro h
  have h2 : ¬ (2 ∣ a ∧ 2 ∣ b) := fun ⟨x, y⟩ => by
    have := Nat.dvd_gcd x y; rw [hc] at this; omega
  unfold HeptaFormula.odd1 at h
  omega

/-- **Presence of a plane ray.** -/
lemma pres_ptri (n : ℕ) {a b : ℕ} (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : Nat.Coprime a b) :
    AnDef.pres n (ptri (a, b)) ↔ 2 * (a + 2 * b) ∣ n ∨ 2 * (a + 2 * b) ∣ n + 1 ∨ 2 * (a + 2 * b) ∣ n + 2 := by
  simp only [ptri]
  rw [AnDef.pres_iff]
  have e : a + b + (a + 3 * b) = 2 * (a + 2 * b) := by ring
  rw [e]
  have := not_odd1 hc
  constructor
  · rintro (h | h | ⟨-, -, -, h⟩ | ⟨ho, -⟩)
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr h)
    · exact absurd ho this
  · rintro (h | h | h)
    · exact Or.inl h
    · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (Or.inl ⟨ha, hb, by omega, h⟩))

lemma gcd_axis {a b : ℕ} (hc : Nat.Coprime a b) :
    Nat.gcd (3 * a + 5 * b) b = if 3 ∣ b then 3 else 1 := by
  have e : Nat.gcd (3 * a + 5 * b) b = Nat.gcd (3 * a) b := by
    rw [show 3 * a + 5 * b = 3 * a + b * 5 by ring, Nat.gcd_add_mul_left_left]
  rw [e, Nat.Coprime.gcd_mul_right_cancel 3 hc]
  split_ifs with h3
  · exact Nat.gcd_eq_left h3
  · exact (Nat.Prime.coprime_iff_not_dvd Nat.prime_three).mpr h3

lemma mem_sector_iff (B : ℕ) (P : ℕ → Prop) [DecidablePred P] (p q : ℕ) :
    (p, q) ∈ HeptaFormula.sector B P ↔ p < B ∧ q < B ∧ 1 ≤ p ∧ 1 ≤ q ∧ Nat.Coprime p q ∧ P (p + q) := by
  simp only [HeptaFormula.sector, mem_filter, mem_product, mem_range]
  tauto

/-- **The axis ray of a plane ray is listed**, except when `2(a + 2b) = N`, `4 ∣ N`, `3 ∤ b`. -/
lemma axis_iff {n a b N : ℕ} (hn : 2 ≤ n) (ha : 1 ≤ a) (hb : 1 ≤ b) (hc : Nat.Coprime a b) (hN1 : n ≤ N)
    (hN2 : N ≤ n + 2) (hd : 2 * (a + 2 * b) ∣ N) :
    apair (a, b) ∈ HeptaFormula.sector (2 * n + 3) (HeptaFormula.presO n) ↔ ¬ (2 * (a + 2 * b) = N ∧ 4 ∣ N ∧ ¬ 3 ∣ b) := by
  obtain ⟨j, hj⟩ := hd
  have hN0 : 0 < N := by omega
  have hj1 : 1 ≤ j := by rcases Nat.eq_zero_or_pos j with h | h <;> [simp [h] at hj; exact h]; omega
  have hjc : j = 1 ∨ 2 ≤ j := by omega
  have h2d : 2 * (a + 2 * b) ≤ N := by rw [hj]; exact Nat.le_mul_of_pos_right _ hj1
  have hcop : Nat.Coprime (apair (a, b)).1 (apair (a, b)).2 :=
    Nat.coprime_div_gcd_div_gcd (Nat.gcd_pos_of_pos_right _ hb)
  have hg := gcd_axis hc
  by_cases h3 : 3 ∣ b
  · rw [if_pos h3] at hg
    obtain ⟨c, rfl⟩ := h3
    have e1 : (apair (a, 3 * c)).1 = a + 5 * c := by
      simp only [apair, hg]; rw [show 3 * a + 5 * (3 * c) = 3 * (a + 5 * c) by ring]; exact Nat.mul_div_cancel_left _ (by norm_num)
    have e2 : (apair (a, 3 * c)).2 = c := by
      simp only [apair, hg]; exact Nat.mul_div_cancel_left _ (by norm_num)
    have hcop' := hcop
    rw [e1, e2] at hcop'
    rw [show apair (a, 3 * c) = ((apair (a, 3 * c)).1, (apair (a, 3 * c)).2) from rfl, e1, e2, mem_sector_iff]
    simp only [HeptaFormula.presO]
    constructor
    · rintro - ⟨-, -, h⟩; exact h ⟨c, rfl⟩
    · intro _; refine ⟨by omega, by omega, by omega, by omega, hcop', by omega⟩
  · rw [if_neg h3] at hg
    have e1 : (apair (a, b)).1 = 3 * a + 5 * b := by simp only [apair, hg, Nat.div_one]
    have e2 : (apair (a, b)).2 = b := by simp only [apair, hg, Nat.div_one]
    have hcop' := hcop
    rw [e1, e2] at hcop'
    rw [show apair (a, b) = ((apair (a, b)).1, (apair (a, b)).2) from rfl, e1, e2, mem_sector_iff]
    simp only [HeptaFormula.presO]
    have hsum : 3 * a + 5 * b + b = 3 * (a + 2 * b) := by ring
    rw [hsum]
    rcases hjc with rfl | hj2
    · rw [mul_one] at hj
      constructor
      · rintro ⟨-, -, -, -, -, h⟩ ⟨-, h4, -⟩
        omega
      · intro hno
        have h4 : ¬ 4 ∣ N := fun h4 => hno ⟨hj.symm, h4, h3⟩
        refine ⟨by omega, by omega, by omega, by omega, hcop', Or.inr ⟨by omega, by omega⟩⟩
    · have h4d : 4 * (a + 2 * b) ≤ N := by
        rw [hj]; nlinarith
      constructor
      · rintro - ⟨h, -⟩; omega
      · intro _
        refine ⟨by omega, by omega, by omega, by omega, hcop', ?_⟩
        omega

/-- The coprime plane pairs with `2(a + 2b) ∣ N`. -/
def DN (N : ℕ) : Finset (ℕ × ℕ) :=
  (range (N + 1) ×ˢ range (N + 1)).filter (fun ab => 1 ≤ ab.1 ∧ 1 ≤ ab.2 ∧ Nat.Coprime ab.1 ab.2 ∧ 2 * (ab.1 + 2 * ab.2) ∣ N)

/-- Those whose axis ray is not listed. -/
def EN (N : ℕ) : Finset (ℕ × ℕ) :=
  (DN N).filter (fun ab => 2 * (ab.1 + 2 * ab.2) = N ∧ 4 ∣ N ∧ ¬ 3 ∣ ab.2)

lemma cop_plane (a b : ℕ) : Nat.Coprime a b ↔ Nat.Coprime b (a + 2 * b) := by
  unfold Nat.Coprime; rw [Nat.gcd_add_mul_right_right, Nat.gcd_comm]

lemma card_DN_fiber {M d : ℕ} (hM : 1 ≤ M) (hd : d ∣ M) :
    ((DN (2 * M)).filter (fun ab => ab.1 + 2 * ab.2 = d)).card = phih d := by
  unfold phih DN
  rw [filter_filter]
  refine card_nbij' (fun ab => ab.2) (fun b => (d - 2 * b, b)) ?_ ?_ ?_ ?_
  · rintro ⟨a, b⟩ h
    simp only [coe_filter, mem_product, mem_range, Set.mem_setOf_eq, mem_Icc] at h ⊢
    obtain ⟨-, ⟨h1, h2, hc, -⟩, rfl⟩ := h
    exact ⟨⟨h2, by omega⟩, by omega, (cop_plane a b).mp hc⟩
  · intro b h
    simp only [coe_filter, mem_product, mem_range, Set.mem_setOf_eq, mem_Icc] at h ⊢
    obtain ⟨⟨h1, h2⟩, h3, hc⟩ := h
    have hdM := Nat.le_of_dvd (by omega) hd
    have e : d - 2 * b + 2 * b = d := by omega
    refine ⟨⟨by omega, by omega⟩, ⟨by omega, h1, (cop_plane _ _).mpr (by rw [e]; exact hc), ?_⟩, e⟩
    rw [e]; exact Nat.mul_dvd_mul_left 2 hd
  · rintro ⟨a, b⟩ h
    simp only [coe_filter, mem_product, mem_range, Set.mem_setOf_eq] at h
    obtain ⟨-, -, rfl⟩ := h
    simp only [Prod.mk.injEq, and_true]; omega
  · intro b _; rfl

lemma card_DN {N : ℕ} (hN : 1 ≤ N) :
    (DN N).card = if 2 ∣ N then ∑ d ∈ (N / 2).divisors, phih d else 0 := by
  split_ifs with h2
  · obtain ⟨M, rfl⟩ := h2
    have hM : 1 ≤ M := by omega
    rw [Nat.mul_div_cancel_left _ (by norm_num)]
    rw [card_eq_sum_card_fiberwise (f := fun ab => ab.1 + 2 * ab.2) (t := M.divisors) ?_]
    · exact sum_congr rfl (fun d hd => card_DN_fiber hM (Nat.dvd_of_mem_divisors hd))
    · intro ab hab
      have hab' := (mem_filter.mp (mem_coe.mp hab)).2
      exact Nat.mem_divisors.mpr ⟨Nat.dvd_of_mul_dvd_mul_left (by norm_num) hab'.2.2.2, by omega⟩
  · rw [card_eq_zero, DN, filter_eq_empty_iff]
    rintro ⟨a, b⟩ - ⟨-, -, -, h⟩
    exact h2 (dvd_trans (dvd_mul_right 2 _) h)

lemma card_EN (N : ℕ) : (EN N).card = if 4 ∣ N then GoldenL.cprime (N / 2) else 0 := by
  split_ifs with h4
  · obtain ⟨M, rfl⟩ : 2 ∣ N := dvd_trans (by norm_num) h4
    rw [Nat.mul_div_cancel_left _ (by norm_num)]
    unfold GoldenL.cprime EN DN
    rw [filter_filter]
    refine card_nbij' (fun ab => ab.2) (fun b => (M - 2 * b, b)) ?_ ?_ ?_ ?_
    · rintro ⟨a, b⟩ h
      simp only [coe_filter, mem_product, mem_range, Set.mem_setOf_eq, mem_Icc] at h ⊢
      obtain ⟨-, ⟨h1, h2, hc, -⟩, he, -, h3⟩ := h
      have hM : a + 2 * b = M := by omega
      refine ⟨⟨h2, by omega⟩, by omega, ?_, h3⟩
      rw [← hM]; exact (cop_plane a b).mp hc
    · intro b h
      simp only [coe_filter, mem_product, mem_range, Set.mem_setOf_eq, mem_Icc] at h ⊢
      obtain ⟨⟨h1, h2⟩, h3, hc, h3b⟩ := h
      have e : M - 2 * b + 2 * b = M := by omega
      refine ⟨⟨by omega, by omega⟩, ⟨by omega, h1, (cop_plane _ _).mpr (by rw [e]; exact hc), by rw [e]⟩,
        by rw [e], h4, h3b⟩
    · rintro ⟨a, b⟩ h
      simp only [coe_filter, mem_product, mem_range, Set.mem_setOf_eq] at h
      obtain ⟨-, -, he, -⟩ := h
      simp only [Prod.mk.injEq, and_true]; omega
    · intro b _; rfl
  · rw [card_eq_zero, EN, filter_eq_empty_iff]
    rintro ⟨a, b⟩ - ⟨-, h, -⟩
    exact h4 h

lemma LN_eq {n N : ℕ} (hn : 2 ≤ n) (hN1 : n ≤ N) (hN2 : N ≤ n + 2) :
    (Lfin n).filter (fun ab => 2 * (ab.1 + 2 * ab.2) ∣ N) = DN N \ EN N := by
  ext ⟨a, b⟩
  simp only [mem_filter, mem_sdiff, Lfin, DN, EN, mem_product, mem_range]
  constructor
  · rintro ⟨⟨-, h1, h2, hc, hp, hs⟩, hd⟩
    have hle := Nat.le_of_dvd (by omega) hd
    refine ⟨⟨⟨by omega, by omega⟩, h1, h2, hc, hd⟩, fun ⟨_, hE⟩ => ?_⟩
    exact (axis_iff hn h1 h2 hc hN1 hN2 hd).mp hs hE
  · rintro ⟨⟨-, h1, h2, hc, hd⟩, hE⟩
    have hle := Nat.le_of_dvd (by omega) hd
    refine ⟨⟨⟨by omega, by omega⟩, h1, h2, hc, ?_, ?_⟩, hd⟩
    · rw [pres_ptri n h1 h2 hc]
      rcases (show N = n ∨ N = n + 1 ∨ N = n + 2 by omega) with rfl | rfl | rfl <;> simp [hd]
    · exact (axis_iff hn h1 h2 hc hN1 hN2 hd).mpr (fun hE' => hE ⟨⟨⟨by omega, by omega⟩, h1, h2, hc, hd⟩, hE'⟩)

lemma two_div {d N N' : ℕ} (hd : 3 ≤ d) (h : 2 * d ∣ N) (h' : 2 * d ∣ N') (hlt : N < N') (hle : N' ≤ N + 2) : False := by
  have := Nat.dvd_sub h' h
  have := Nat.le_of_dvd (by omega) this
  omega

theorem Lfin_card {n : ℕ} (hn : 2 ≤ n) :
    (Lfin n).card = ((DN n).card - (EN n).card) + ((DN (n + 1)).card - (EN (n + 1)).card) +
      ((DN (n + 2)).card - (EN (n + 2)).card) := by
  have hsplit : Lfin n = ((Lfin n).filter (fun ab => 2 * (ab.1 + 2 * ab.2) ∣ n) ∪
      (Lfin n).filter (fun ab => 2 * (ab.1 + 2 * ab.2) ∣ n + 1)) ∪
      (Lfin n).filter (fun ab => 2 * (ab.1 + 2 * ab.2) ∣ n + 2) := by
    ext ⟨a, b⟩
    simp only [mem_union, mem_filter]
    constructor
    · intro h
      have h' := h
      simp only [Lfin, mem_filter] at h'
      obtain ⟨-, h1, h2, hc, hp, -⟩ := h'
      rcases (pres_ptri n h1 h2 hc).mp hp with hd | hd | hd
      · exact Or.inl (Or.inl ⟨h, hd⟩)
      · exact Or.inl (Or.inr ⟨h, hd⟩)
      · exact Or.inr ⟨h, hd⟩
    · rintro ((⟨h, -⟩ | ⟨h, -⟩) | ⟨h, -⟩) <;> exact h
  have d3 : ∀ ab ∈ Lfin n, 3 ≤ ab.1 + 2 * ab.2 := by
    intro ab hab
    simp only [Lfin, mem_filter] at hab
    omega
  have disj : ∀ N N', N < N' → N' ≤ N + 2 → Disjoint ((Lfin n).filter (fun ab => 2 * (ab.1 + 2 * ab.2) ∣ N))
      ((Lfin n).filter (fun ab => 2 * (ab.1 + 2 * ab.2) ∣ N')) := by
    intro N N' hlt hle
    rw [disjoint_filter]
    intro ab hab h h'
    exact two_div (d3 ab hab) h h' hlt hle
  conv_lhs => rw [hsplit]
  rw [card_union_of_disjoint, card_union_of_disjoint (disj n (n + 1) (by omega) (by omega)),
    LN_eq hn le_rfl (by omega), LN_eq hn (by omega) (by omega), LN_eq hn (by omega) le_rfl,
    card_sdiff_of_subset (show EN n ⊆ DN n from filter_subset _ _),
    card_sdiff_of_subset (show EN (n + 1) ⊆ DN (n + 1) from filter_subset _ _),
    card_sdiff_of_subset (show EN (n + 2) ⊆ DN (n + 2) from filter_subset _ _)]
  rw [disjoint_union_left]
  exact ⟨disj n (n + 2) (by omega) (by omega), disj (n + 1) (n + 2) (by omega) (by omega)⟩

lemma term_eq {N : ℕ} (hN : 1 ≤ N) : (((DN N).card - (EN N).card : ℕ) : ℝ) = GoldenL.Lterm N := by
  have hsub : (EN N).card ≤ (DN N).card := card_le_card (filter_subset _ _)
  rw [Nat.cast_sub hsub, card_DN hN, card_EN, GoldenL.Lterm]
  by_cases h2 : 2 ∣ N
  · obtain ⟨M, rfl⟩ := h2
    have hM : 1 ≤ M := by omega
    rw [if_pos (show 2 ∣ 2 * M from ⟨M, rfl⟩), Nat.mul_div_cancel_left _ (by norm_num)]
    have hs := sum_phih hM
    by_cases h6 : 6 ≤ 2 * M
    · rw [if_pos (show 2 * M % 2 = 0 ∧ 6 ≤ 2 * M from ⟨by omega, h6⟩)]
      by_cases hM2 : 2 ∣ M
      · rw [if_pos (show 4 ∣ 2 * M from by obtain ⟨k, rfl⟩ := hM2; exact ⟨k, by ring⟩),
          if_pos (show 2 * M % 4 = 0 by omega), if_pos (show 2 * M % 4 = 0 by omega)]
        rw [if_pos hM2] at hs
        have : ((∑ d ∈ M.divisors, phih d : ℕ) : ℝ) = ((M : ℝ) - 1 - 1) / 2 := by
          have h := congrArg (fun x : ℕ => (x : ℝ)) hs; push_cast at h ⊢; linarith
        rw [this]
      · rw [if_neg (show ¬ 4 ∣ 2 * M from fun ⟨k, hk⟩ => hM2 ⟨k, by omega⟩),
          if_neg (show ¬ 2 * M % 4 = 0 by omega), if_neg (show ¬ 2 * M % 4 = 0 by omega)]
        rw [if_neg hM2] at hs
        have : ((∑ d ∈ M.divisors, phih d : ℕ) : ℝ) = ((M : ℝ) - 1 - 0) / 2 := by
          have h := congrArg (fun x : ℕ => (x : ℝ)) hs; push_cast at h ⊢; linarith
        rw [this]; simp
    · rw [if_neg (show ¬ (2 * M % 2 = 0 ∧ 6 ≤ 2 * M) from fun h => h6 h.2)]
      have hsm : ∑ d ∈ M.divisors, phih d = 0 :=
        sum_eq_zero (fun d hd => phih_small (by have := Nat.le_of_dvd (by omega) (Nat.dvd_of_mem_divisors hd); omega))
      have hc : (if 4 ∣ 2 * M then GoldenL.cprime M else 0) = 0 := by
        split_ifs
        · unfold GoldenL.cprime
          rw [card_eq_zero, filter_eq_empty_iff]
          intro b hb; simp only [mem_Icc] at hb; omega
        · rfl
      rw [hsm, hc]; simp
  · rw [if_neg h2, if_neg (show ¬ 4 ∣ N from fun h => h2 (dvd_trans (by norm_num) h)),
      if_neg (show ¬ (N % 2 = 0 ∧ 6 ≤ N) from fun h => h2 (Nat.dvd_of_mod_eq_zero h.1))]
    simp

/-- **Theorem 5(b) in Lean:** `#Lfin(n) = L(n)` for `n ≥ 2`. -/
theorem Lfin_eq_Lf {n : ℕ} (hn : 2 ≤ n) : ((Lfin n).card : ℝ) = GoldenL.Lf n := by
  rw [Lfin_card hn]
  push_cast [Nat.cast_add]
  rw [term_eq (by omega), term_eq (by omega), term_eq (by omega), GoldenL.Lf]

end DodAngles.GDec
