import DodAngles.ZPhiDiv
import DodAngles.ZPhiUnits
import Mathlib.NumberTheory.Real.GoldenRatio

/-! **Elements of a given norm in a box.** For `R ≠ 0` the elements `z ∈ ℤ[φ]` with `N z = R` and both coordinates of
size at most `B` number at most `D(R) · 2(⌊log(9B²)/log φ⌋ + 1)`: at most `D(R)` associate classes (`norm_classes_le`),
and in one class `z = ±φ^k z₀` with `k` in an interval of length `log(9B²)/log φ` (the two real embeddings). -/

namespace DodAngles.ZPhi

open QuadraticAlgebra Real

/-- The two real embeddings `x + yφ ↦ x + yφ_ℝ` and `x + yψ_ℝ`. -/
noncomputable def embR (ψ : ℝ) (hψ : ψ ^ 2 = ψ + 1) : ZPhi →+* ℝ where
  toFun z := z.re + z.im * ψ
  map_one' := by simp
  map_mul' a b := by
    simp only [re_mul, im_mul]; push_cast; linear_combination (-(a.im * b.im : ℝ)) * hψ
  map_zero' := by simp
  map_add' a b := by simp only [re_add, im_add]; push_cast; ring

noncomputable abbrev emb : ZPhi →+* ℝ := embR goldenRatio goldenRatio_sq
noncomputable abbrev emb' : ZPhi →+* ℝ := embR goldenConj goldenConj_sq

lemma emb_apply (z : ZPhi) : emb z = z.re + z.im * goldenRatio := rfl
lemma emb'_apply (z : ZPhi) : emb' z = z.re + z.im * goldenConj := rfl

lemma emb_mul_emb' (z : ZPhi) : emb z * emb' z = ((QuadraticAlgebra.norm z : ℤ) : ℝ) := by
  obtain ⟨x, y⟩ := z
  rw [emb_apply, emb'_apply, norm_mk]; push_cast
  have h1 := goldenRatio_add_goldenConj; have h2 := goldenRatio_mul_goldenConj
  linear_combination ((x : ℝ) * y) * h1 + ((y : ℝ) * y) * h2

lemma emb_phiU_zpow (k : ℤ) : emb ((phiU ^ k : ZPhiˣ) : ZPhi) = goldenRatio ^ k := by
  have h := congrArg Units.val (map_zpow (Units.map (emb : ZPhi →* ℝ)) phiU k)
  rw [Units.val_zpow_eq_zpow_val] at h
  simp only [Units.coe_map, MonoidHom.coe_coe] at h
  rw [h, phiU_val, emb_apply]; simp

lemma emb'_phiU_zpow (k : ℤ) : emb' ((phiU ^ k : ZPhiˣ) : ZPhi) = goldenConj ^ k := by
  have h := congrArg Units.val (map_zpow (Units.map (emb' : ZPhi →* ℝ)) phiU k)
  rw [Units.val_zpow_eq_zpow_val] at h
  simp only [Units.coe_map, MonoidHom.coe_coe] at h
  rw [h, phiU_val, emb'_apply]; simp

lemma abs_goldConj : |goldenConj| = goldenRatio⁻¹ := by
  rw [inv_goldenRatio, abs_of_neg goldenConj_neg]

/-- The box of side `B`. -/
def box (B : ℕ) : Finset ZPhi :=
  ((Finset.Icc (-(B : ℤ)) B) ×ˢ (Finset.Icc (-(B : ℤ)) B)).image (fun p => (⟨p.1, p.2⟩ : ZPhi))

lemma mem_box {B : ℕ} {z : ZPhi} (h : z ∈ box B) : |z.re| ≤ B ∧ |z.im| ≤ B := by
  simp only [box, Finset.mem_image, Finset.mem_product, Finset.mem_Icc] at h
  obtain ⟨⟨a, b⟩, ⟨⟨h1, h2⟩, h3, h4⟩, rfl⟩ := h
  exact ⟨abs_le.mpr ⟨h1, h2⟩, abs_le.mpr ⟨h3, h4⟩⟩

lemma box_emb {B : ℕ} {z : ZPhi} (h : z ∈ box B) : |emb z| ≤ 3 * B ∧ |emb' z| ≤ 3 * B := by
  obtain ⟨h1, h2⟩ := mem_box h
  have h1' : |(z.re : ℝ)| ≤ B := by exact_mod_cast h1
  have h2' : |(z.im : ℝ)| ≤ B := by exact_mod_cast h2
  have hg := goldenRatio_lt_two; have hg0 := goldenRatio_pos
  constructor
  · rw [emb_apply]
    calc |(z.re : ℝ) + z.im * goldenRatio| ≤ |(z.re : ℝ)| + |(z.im : ℝ)| * goldenRatio := by
          refine (abs_add_le _ _).trans ?_; rw [abs_mul, abs_of_pos hg0]
      _ ≤ B + B * 2 := by gcongr
      _ = 3 * B := by ring
  · rw [emb'_apply]
    have hc : |goldenConj| ≤ 1 := by rw [abs_le]; constructor <;> linarith [neg_one_lt_goldenConj, goldenConj_neg]
    calc |(z.re : ℝ) + z.im * goldenConj| ≤ |(z.re : ℝ)| + |(z.im : ℝ)| * |goldenConj| := by
          refine (abs_add_le _ _).trans ?_; rw [abs_mul]
      _ ≤ B + B * 1 := by gcongr
      _ ≤ 3 * B := by have : (0 : ℝ) ≤ B := Nat.cast_nonneg _; linarith

/-- The unit range: `⌊log(9B²)/log φ⌋`. -/
noncomputable def L (B : ℕ) : ℕ := ⌊Real.log (9 * (B : ℝ) ^ 2) / Real.log goldenRatio⌋₊

/-- Two elements `±φ^{k₁} z₀`, `±φ^{k₂} z₀` of the box with norm `R ≠ 0` have `k₂ − k₁ ≤ L B`. -/
lemma exp_gap {B : ℕ} (hB : 1 ≤ B) {z0 : ZPhi} (hz0 : QuadraticAlgebra.norm z0 ≠ 0) {k1 k2 : ℤ}
    (h1 : |goldenConj ^ k1 * emb' z0| ≤ 3 * B) (h2 : |goldenRatio ^ k2 * emb z0| ≤ 3 * B) : k2 - k1 ≤ L B := by
  have hg0 := goldenRatio_pos; have hg1 := one_lt_goldenRatio
  have hR : (1 : ℝ) ≤ |emb z0 * emb' z0| := by
    rw [emb_mul_emb']
    have : (1 : ℤ) ≤ |QuadraticAlgebra.norm z0| := Int.one_le_abs hz0
    exact_mod_cast this
  have hB' : (1 : ℝ) ≤ B := by exact_mod_cast hB
  -- φ^{k2 - k1} ≤ 9B²
  have hmul : goldenRatio ^ (k2 - k1) * |emb z0 * emb' z0| ≤ 9 * (B : ℝ) ^ 2 := by
    have e1 : |goldenConj ^ k1 * emb' z0| = goldenRatio ^ (-k1) * |emb' z0| := by
      rw [abs_mul, abs_zpow, abs_goldConj, inv_zpow', ]
    have e2 : |goldenRatio ^ k2 * emb z0| = goldenRatio ^ k2 * |emb z0| := by
      rw [abs_mul, abs_of_pos (zpow_pos hg0 _)]
    rw [e1] at h1; rw [e2] at h2
    have : goldenRatio ^ (k2 - k1) * |emb z0 * emb' z0| =
        (goldenRatio ^ k2 * |emb z0|) * (goldenRatio ^ (-k1) * |emb' z0|) := by
      rw [abs_mul, sub_eq_add_neg, zpow_add₀ hg0.ne']; ring
    rw [this]
    calc _ ≤ (3 * (B : ℝ)) * (3 * B) := mul_le_mul h2 h1 (by positivity) (by positivity)
      _ = _ := by ring
  have hle : goldenRatio ^ (k2 - k1) ≤ 9 * (B : ℝ) ^ 2 := by
    have : goldenRatio ^ (k2 - k1) ≤ goldenRatio ^ (k2 - k1) * |emb z0 * emb' z0| :=
      le_mul_of_one_le_right (zpow_pos hg0 _).le hR
    linarith
  by_contra hlt
  push_neg at hlt
  have hpos : 0 ≤ k2 - k1 := by omega
  obtain ⟨j, hj⟩ := Int.eq_ofNat_of_zero_le hpos
  rw [hj, zpow_natCast] at hle
  rw [hj] at hlt
  have hj' : L B + 1 ≤ j := by exact_mod_cast hlt
  have hlog : (j : ℝ) * Real.log goldenRatio ≤ Real.log (9 * (B : ℝ) ^ 2) := by
    rw [← Real.log_pow]; exact Real.log_le_log (pow_pos hg0 _) hle
  have hlp : 0 < Real.log goldenRatio := Real.log_pos hg1
  have : (j : ℝ) ≤ Real.log (9 * (B : ℝ) ^ 2) / Real.log goldenRatio := by rw [le_div_iff₀ hlp]; exact hlog
  have h3 : j ≤ L B := Nat.le_floor this
  omega

open Classical in
lemma abs_emb_rep (z0 : ZPhi) (k : ℤ) (b : Bool) :
    |emb (z0 * (if b then 1 else -1) * ((phiU ^ k : ZPhiˣ) : ZPhi))| = |goldenRatio ^ k * emb z0| ∧
    |emb' (z0 * (if b then 1 else -1) * ((phiU ^ k : ZPhiˣ) : ZPhi))| = |goldenConj ^ k * emb' z0| := by
  cases b <;> simp only [map_mul, map_neg, map_one, emb_phiU_zpow, emb'_phiU_zpow, Bool.false_eq_true,
    if_false, if_true, abs_mul, abs_neg, abs_one, mul_one, mul_neg] <;> constructor <;> ring

open Classical in
/-- In one associate class the elements of the box with norm `R ≠ 0` number at most `2(L B + 1)`. -/
lemma fibre_le {B : ℕ} (hB : 1 ≤ B) (R : ℤ) (hR : R ≠ 0) (c : Associates ZPhi) :
    ((box B).filter (fun z => QuadraticAlgebra.norm z = R ∧ Associates.mk z = c)).card ≤ 2 * (L B + 1) := by
  set F := (box B).filter (fun z => QuadraticAlgebra.norm z = R ∧ Associates.mk z = c) with hF
  rcases F.eq_empty_or_nonempty with h | hne
  · rw [h]; simp
  obtain ⟨z0, hz0⟩ := hne
  have hz0' := Finset.mem_filter.mp hz0
  have hrep : ∀ z ∈ F, ∃ k : ℤ, ∃ b : Bool, z = z0 * (if b then 1 else -1) * ((phiU ^ k : ZPhiˣ) : ZPhi) := by
    intro z hz
    have hz' := (Finset.mem_filter.mp hz).2.2
    obtain ⟨u, hu⟩ : Associated z0 z := Associates.mk_eq_mk_iff_associated.mp (hz0'.2.2.trans hz'.symm)
    obtain ⟨k, hk | hk⟩ := units_eq u
    · exact ⟨k, true, by rw [← hu, hk]; simp⟩
    · exact ⟨k, false, by rw [← hu, hk]; simp⟩
  choose! kf bf hkb using hrep
  have hinj : Set.InjOn (fun z => (kf z, bf z)) F := by
    intro z hz w hw h
    simp only [Prod.mk.injEq] at h
    rw [hkb z hz, hkb w hw, h.1, h.2]
  have hN0 : QuadraticAlgebra.norm z0 ≠ 0 := by rw [hz0'.2.1]; exact hR
  have hgap : ∀ z ∈ F, ∀ w ∈ F, kf w - kf z ≤ L B := by
    intro z hz w hw
    apply exp_gap hB hN0
    · have h := (box_emb (Finset.mem_filter.mp hz).1).2
      rw [hkb z hz, (abs_emb_rep z0 (kf z) (bf z)).2] at h; exact h
    · have h := (box_emb (Finset.mem_filter.mp hw).1).1
      rw [hkb w hw, (abs_emb_rep z0 (kf w) (bf w)).1] at h; exact h
  set m := F.inf' ⟨z0, hz0⟩ kf
  obtain ⟨z1, hz1, hm⟩ := F.exists_mem_eq_inf' ⟨z0, hz0⟩ kf
  have hsub : F.image (fun z => (kf z, bf z)) ⊆ Finset.Icc m (m + L B) ×ˢ (Finset.univ : Finset Bool) := by
    intro p hp
    obtain ⟨z, hz, rfl⟩ := Finset.mem_image.mp hp
    simp only [Finset.mem_product, Finset.mem_Icc, Finset.mem_univ, and_true]
    refine ⟨Finset.inf'_le _ hz, ?_⟩
    have := hgap z1 hz1 z hz
    rw [← hm] at this; omega
  rw [← Finset.card_image_of_injOn hinj]
  refine (Finset.card_le_card hsub).trans ?_
  rw [Finset.card_product, Int.card_Icc, Finset.card_univ, Fintype.card_bool]
  have : (m + L B + 1 - m).toNat = L B + 1 := by omega
  rw [this, mul_comm]

open Classical in
/-- **Elements of norm `R ≠ 0` in the box of side `B ≥ 1`**: at most `D(R) · 2(L B + 1)`. -/
theorem card_norm_box {B : ℕ} (hB : 1 ≤ B) (R : ℤ) (hR : R ≠ 0) :
    ((box B).filter (fun z => QuadraticAlgebra.norm z = R)).card ≤ D (R : ZPhi) * (2 * (L B + 1)) := by
  set s := (box B).filter (fun z => QuadraticAlgebra.norm z = R)
  have h1 := Finset.card_le_mul_card_image (f := Associates.mk) s (2 * (L B + 1)) (fun a _ => by
    rw [Finset.filter_filter]; exact fibre_le hB R hR a)
  have hcl := norm_classes_le R hR
  have h2 : (s.image Associates.mk).card ≤ D (R : ZPhi) := by
    rw [← Set.ncard_coe_finset]
    refine (Set.ncard_le_ncard ?_ hcl.1).trans hcl.2
    intro a ha
    obtain ⟨z, hz, rfl⟩ := Finset.mem_image.mp (Finset.mem_coe.mp ha)
    exact ⟨z, rfl, by rw [(Finset.mem_filter.mp hz).2]⟩
  calc s.card ≤ 2 * (L B + 1) * (s.image Associates.mk).card := h1
    _ ≤ 2 * (L B + 1) * D (R : ZPhi) := Nat.mul_le_mul_left _ h2
    _ = _ := mul_comm _ _

end DodAngles.ZPhi
