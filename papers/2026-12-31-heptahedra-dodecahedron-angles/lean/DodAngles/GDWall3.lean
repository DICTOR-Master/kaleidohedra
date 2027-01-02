import DodAngles.GDWallData

/-! # GoldenDecomp, upper bound, G3 (part 3d): wall rays and axis rays meeting listed triples are few

A wall ray `(g, (p, q))` of shell `n` in the class of a listed triple: `m = p + q` divides one of `n, n+1, 2n+1,
2n+3`, the level `l` of the primitive triple divides one of the five level forms, and `d = |L'(p, q)|` divides
`l · Δ`; for given `(g, T, m, d)` at most four `p` remain (`card_fibW`). So `#WIK n` is at most a sum of divisor
counts (`card_WIK`). An axis ray off the plane positions: the level form dominates `p²`, so `p ≤ √d`, and for given
`p` at most four `q` remain (`card_AIK`).

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

lemma cert_reg_ax : regG.all (fun g => !axisG.contains g && !midG.contains g) = true := by decide +kernel
lemma cert_mid_ax : midG.all (fun g => !axisG.contains g) = true := by decide +kernel
lemma cert_ax_mid : axisG.all (fun g => !midG.contains g) = true := by decide +kernel

open Classical in
/-- The present sums `m = p + q` of the wall sectors. -/
noncomputable def wallM (n : ℕ) : Finset ℕ := (range (2 * n + 4)).filter (fun m => wallPres n m)

open Classical in
/-- The wall rays of one position with sum `m` and `|L'| = d`. -/
noncomputable def fibW (g : ZV × ZV) (c : PC) (m d : ℕ) : Finset ((ZV × ZV) × ℕ × ℕ) :=
  if nonconstOK c = true then
    ((range m).filter (fun p : ℕ => evR c.dg c.Lv (p : ℤ) ((m : ℤ) - (p : ℤ)) = d ∨
      evR c.dg c.Lv (p : ℤ) ((m : ℤ) - (p : ℤ)) = -d)).image (fun p : ℕ => (g, (p, m - p)))
  else ∅

lemma card_fibW (g : ZV × ZV) (c : PC) (m d : ℕ) : (fibW g c m d).card ≤ 4 := by
  unfold fibW
  split_ifs with h
  · refine card_image_le.trans ?_
    rcases Nat.eq_zero_or_pos m with hm | hm
    · subst hm; simp
    · unfold nonconstOK at h
      split_ifs at h with hd
      · simp only [decide_eq_true_eq] at h
        refine card_roots_pm _ (fun x : ℕ => evR c.dg c.Lv (x : ℤ) ((m : ℤ) - (x : ℤ))) 0 (c.Lv.1 - c.Lv.2.1)
          (c.Lv.2.1 * m) d (fun x _ => ?_) (Or.inr (sub_ne_zero.mpr h))
        simp only [evR, if_pos hd]; ring
      · simp only [decide_eq_true_eq] at h
        refine card_roots_pm _ (fun x : ℕ => evR c.dg c.Lv (x : ℤ) ((m : ℤ) - (x : ℤ)))
          (c.Lv.1 - c.Lv.2.1 + c.Lv.2.2) ((c.Lv.2.1 - 2 * c.Lv.2.2) * m) (c.Lv.2.2 * m ^ 2) d (fun x _ => ?_) ?_
        · simp only [evR, if_neg hd]; ring
        · rcases h with h | h
          · exact Or.inl h
          · exact Or.inr (mul_ne_zero (sub_ne_zero.mpr h) (by exact_mod_cast hm.ne'))
  · simp

/-- The union of the wall fibres of shell `n`. -/
noncomputable def WU (n : ℕ) : Finset ((ZV × ZV) × ℕ × ℕ) :=
  wallsAll.toFinset.biUnion (fun g => CT.toFinset.biUnion (fun T => (wallM n).biUnion (fun m =>
    Thm142.forms.biUnion (fun f => (Thm142.lf f n).divisors.biUnion (fun l =>
      (l * (lookup g T).De.natAbs).divisors.biUnion (fun d => fibW g (lookup g T) m d))))))

/-- The witness data of a listed triple meeting a ray. -/
lemma witness {n : ℕ} (hn : 1 ≤ n) {x : Tet × ℕ × ℕ × ℕ} (hx : x ∈ IT n) :
    x.1 ∈ CT ∧ ∃ a b d k a0 b0 d0 : ℕ, x.2 = (a, b, d) ∧ 1 ≤ k ∧ a = k * a0 ∧ b = k * b0 ∧ d = k * d0 ∧
      1 ≤ a0 ∧ 1 ≤ b0 ∧ 1 ≤ d0 ∧ ∃ f ∈ Thm142.forms, (a0 + b0 + d0) ∣ Thm142.lf f n := by
  obtain ⟨hT, ht⟩ := IT_mem hx
  refine ⟨hT, ?_⟩
  obtain ⟨T, a, b, d⟩ := x
  simp only at ht ⊢
  obtain ⟨h1, h2, h3, -⟩ := mem_posNC_mk.mp ht
  obtain ⟨e, k0, p1, p2, p3, -⟩ := prim_facts (a, b, d) h1 h2 h3
  obtain ⟨f, hf, hd⟩ := pres_forms (pres_prim hn ht)
  refine ⟨a, b, d, cont (a, b, d), (prim (a, b, d)).1, (prim (a, b, d)).2.1, (prim (a, b, d)).2.2, rfl, k0,
    ?_, ?_, ?_, p1, p2, p3, f, hf, ?_⟩
  · have := congrArg (·.1) e; simpa [kmul] using this
  · have := congrArg (·.2.1) e; simpa [kmul] using this
  · have := congrArg (·.2.2) e; simpa [kmul] using this
  · simpa [lev] using hd

lemma sd_of_key {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (hx : x ∈ IT n) {g : ZV × ZV} (hg : g ∈ wallsAll) {p q : ℕ}
    (hq : 1 ≤ q) (hk : keyI x = dirKey (Dod.comb g (p, q))) : sameDir (lin3n x.1 x.2) (Dod.comb g (p, q)) :=
  (dirKey_eq_iff (IT_ne hx) (comb_ne (wall_cross_ne hg) hq)).mp hk

set_option maxRecDepth 100000 in
open Classical in
theorem WIK_sub {n : ℕ} (hn : 1 ≤ n) :
    (WP n).filter (fun e => ∃ x ∈ IT n, keyI x = dirKey (Dod.comb e.1 e.2)) ⊆ WU n := by
  intro e he
  obtain ⟨heW, x, hx, hk⟩ := mem_filter.mp he
  obtain ⟨g, p, q⟩ := e
  simp only at hk
  -- the wall and its sector
  have hW : g ∈ wallsAll ∧ g ∉ axisG ∧ (g ∈ midG → (p, q) ≠ (1, 1)) ∧ (p, q) ∈ wallSec n := by
    rcases mem_union.mp heW with h | h
    · obtain ⟨hg, hs⟩ := mem_product.mp h
      have hg' := List.mem_toFinset.mp hg
      have c : g ∉ axisG ∧ g ∉ midG := by simpa using List.all_eq_true.mp cert_reg_ax g hg'
      exact ⟨by unfold wallsAll; simp [hg'], c.1, fun hm => absurd hm c.2, hs⟩
    · obtain ⟨hg, hs⟩ := mem_product.mp h
      have hg' := List.mem_toFinset.mp hg
      have c : g ∉ axisG := by simpa using List.all_eq_true.mp cert_mid_ax g hg'
      exact ⟨by unfold wallsAll; simp [hg'], c, fun _ => (mem_erase.mp hs).1, (mem_erase.mp hs).2⟩
  obtain ⟨hgW, hgA, h11, hs⟩ := hW
  unfold wallSec at hs
  obtain ⟨-, -, hp, hq, hcop, hpres⟩ := (mem_sector_iff _ _ p q).mp hs
  obtain ⟨hT, a, b, d, k, a0, b0, d0, ht, hk1, ha, hb, hd, ha0, hb0, hd0, f, hf, hl⟩ := witness hn hx
  have hsd := sd_of_key hx hgW hq hk
  rw [ht] at hsd
  have hc := check_of hgW hT
  rcases pos_main hc hk1 ha hb hd ha0 hb0 hd0 hp hq hcop h11 hsd with ⟨-, h, -⟩ | ⟨-, -, hN, hD, hL0, hdv⟩ |
      ⟨-, h, -⟩
  · exact absurd h hgA
  · have hm : p + q ∈ wallM n := by
      unfold wallM
      simp only [mem_filter, mem_range]
      exact ⟨by have := wallPres_le hn _ hpres; omega, hpres⟩
    have hlf := lf_pos hf hn
    unfold WU
    refine mem_biUnion.mpr ⟨g, List.mem_toFinset.mpr hgW, mem_biUnion.mpr ⟨x.1, List.mem_toFinset.mpr hT,
      mem_biUnion.mpr ⟨p + q, hm, mem_biUnion.mpr ⟨f, hf, mem_biUnion.mpr ⟨a0 + b0 + d0,
        Nat.mem_divisors.mpr ⟨hl, hlf.ne'⟩, mem_biUnion.mpr ⟨(evR (lookup g x.1).dg (lookup g x.1).Lv p q).natAbs,
          ?_, ?_⟩⟩⟩⟩⟩⟩
    · refine Nat.mem_divisors.mpr ⟨?_, mul_ne_zero (by omega) (Int.natAbs_ne_zero.mpr hD)⟩
      have := Int.natAbs_dvd_natAbs.mpr hdv
      rwa [Int.natAbs_mul, Int.natAbs_natCast] at this
    · unfold fibW
      rw [if_pos hN]
      refine mem_image.mpr ⟨p, mem_filter.mpr ⟨mem_range.mpr (by omega), ?_⟩, by simp⟩
      have e1 : ((p + q : ℕ) : ℤ) - p = q := by push_cast; ring
      rw [e1]
      exact Int.natAbs_eq _
  · exact absurd h hgA

open Classical in
theorem card_WIK {n : ℕ} (hn : 1 ≤ n) : (WIK n).card ≤ ∑ g ∈ wallsAll.toFinset, ∑ T ∈ CT.toFinset,
    ∑ m ∈ wallM n, ∑ f ∈ Thm142.forms, ∑ l ∈ (Thm142.lf f n).divisors, 4 * (l * (lookup g T).De.natAbs).divisors.card := by
  unfold WIK
  refine card_image_le.trans ((card_le_card (WIK_sub hn)).trans ?_)
  unfold WU
  refine card_biUnion_le.trans (sum_le_sum fun g _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun T _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun m _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun f _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun l _ => ?_)
  refine card_biUnion_le.trans ?_
  calc _ ≤ ∑ d ∈ (l * (lookup g T).De.natAbs).divisors, 4 := sum_le_sum fun d _ => card_fibW _ _ _ _
    _ = _ := by rw [sum_const, smul_eq_mul, mul_comm]

/-! ## Axis rays -/

open Classical in
/-- The axis rays of one position with first coordinate `p` and `|L'| = d`. -/
noncomputable def fibA (n : ℕ) (g : ZV × ZV) (c : PC) (p d : ℕ) : Finset ((ZV × ZV) × ℕ × ℕ) :=
  if conicOK c = true then
    ((range (2 * n + 3)).filter (fun q : ℕ => evR c.dg c.Lv (p : ℤ) (q : ℤ) = d ∨
      evR c.dg c.Lv (p : ℤ) (q : ℤ) = -d)).image (fun q : ℕ => (g, (p, q)))
  else ∅

lemma card_fibA (n : ℕ) (g : ZV × ZV) (c : PC) (p d : ℕ) : (fibA n g c p d).card ≤ 4 := by
  unfold fibA
  split_ifs with h
  · refine card_image_le.trans ?_
    unfold conicOK at h
    simp only [decide_eq_true_eq] at h
    obtain ⟨hd, h⟩ := h
    refine card_roots_pm _ (fun x : ℕ => evR c.dg c.Lv (p : ℤ) (x : ℤ)) c.Lv.2.2 (c.Lv.2.1 * p) (c.Lv.1 * p ^ 2) d
      (fun x _ => ?_) (Or.inl ?_)
    · simp only [evR, if_neg hd]; ring
    · rcases h with ⟨-, h, -⟩ | ⟨-, h, -⟩ <;> omega
  · simp

lemma conic_dom {c : PC} (hK : conicOK c = true) {p q : ℤ} (hp : 1 ≤ p) (hq : 1 ≤ q) :
    p ^ 2 ≤ |evR c.dg c.Lv p q| := by
  unfold conicOK at hK
  simp only [decide_eq_true_eq] at hK
  obtain ⟨hd, h⟩ := hK
  simp only [evR, if_neg hd]
  have a2 : 0 ≤ p * q := by nlinarith
  have a3 : 0 ≤ q ^ 2 := by positivity
  rcases h with ⟨h1, h3, h2⟩ | ⟨h1, h3, h2⟩
  · have : p ^ 2 ≤ c.Lv.1 * p ^ 2 + c.Lv.2.1 * p * q + c.Lv.2.2 * q ^ 2 := by nlinarith
    exact this.trans (le_abs_self _)
  · have : c.Lv.1 * p ^ 2 + c.Lv.2.1 * p * q + c.Lv.2.2 * q ^ 2 ≤ - p ^ 2 := by nlinarith
    exact (by linarith : p ^ 2 ≤ -(c.Lv.1 * p ^ 2 + c.Lv.2.1 * p * q + c.Lv.2.2 * q ^ 2)).trans (neg_le_abs _)

/-- The union of the axis fibres of shell `n`. -/
noncomputable def AU (n : ℕ) : Finset ((ZV × ZV) × ℕ × ℕ) :=
  axisG.toFinset.biUnion (fun g => CT.toFinset.biUnion (fun T => Thm142.forms.biUnion (fun f =>
    (Thm142.lf f n).divisors.biUnion (fun l => (l * (lookup g T).De.natAbs).divisors.biUnion (fun d =>
      (range (Nat.sqrt d + 1)).biUnion (fun p => fibA n g (lookup g T) p d))))))

set_option maxRecDepth 100000 in
open Classical in
theorem AIK_sub {n : ℕ} (hn : 1 ≤ n) :
    (axisG.toFinset ×ˢ sector (2 * n + 3) (presO n)).filter (fun e => ∃ x ∈ IT n,
      keyI x = dirKey (Dod.comb e.1 e.2) ∧ ¬ goodPl x.1 e.1) ⊆ AU n := by
  intro e he
  obtain ⟨heA, x, hx, hk, hng⟩ := mem_filter.mp he
  obtain ⟨g, p, q⟩ := e
  simp only at hk hng
  obtain ⟨hg, hs⟩ := mem_product.mp heA
  have hgA := List.mem_toFinset.mp hg
  have hgW : g ∈ wallsAll := by unfold wallsAll; simp [hgA]
  have hgM : g ∉ midG := by simpa using List.all_eq_true.mp cert_ax_mid g hgA
  obtain ⟨-, hq2, hp, hq, hcop, -⟩ := (mem_sector_iff _ _ p q).mp hs
  obtain ⟨hT, a, b, d, k, a0, b0, d0, ht, hk1, ha, hb, hd, ha0, hb0, hd0, f, hf, hl⟩ := witness hn hx
  have hsd := sd_of_key hx hgW hq hk
  rw [ht] at hsd
  have hc := check_of hgW hT
  rcases pos_main hc hk1 ha hb hd ha0 hb0 hd0 hp hq hcop (fun h => absurd h hgM) hsd with ⟨-, -, h⟩ |
      ⟨-, h, -⟩ | ⟨-, -, hK, hD, hL0, hdv⟩
  · exact absurd h hng
  · exact absurd hgA h
  · have hlf := lf_pos hf hn
    set L := evR (lookup g x.1).dg (lookup g x.1).Lv p q with hLdef
    have hdom : p * p ≤ L.natAbs := by
      have h1 := conic_dom hK (p := p) (q := q) (by exact_mod_cast hp) (by exact_mod_cast hq)
      rw [Int.abs_eq_natAbs] at h1
      have : ((p * p : ℕ) : ℤ) ≤ (L.natAbs : ℤ) := by
        calc ((p * p : ℕ) : ℤ) = (p : ℤ) ^ 2 := by push_cast; ring
          _ ≤ _ := h1
      exact_mod_cast this
    unfold AU
    refine mem_biUnion.mpr ⟨g, hg, mem_biUnion.mpr ⟨x.1, List.mem_toFinset.mpr hT,
      mem_biUnion.mpr ⟨f, hf, mem_biUnion.mpr ⟨a0 + b0 + d0, Nat.mem_divisors.mpr ⟨hl, hlf.ne'⟩,
        mem_biUnion.mpr ⟨L.natAbs, ?_, mem_biUnion.mpr ⟨p, mem_range.mpr (Nat.lt_succ_of_le (Nat.le_sqrt.mpr hdom)),
          ?_⟩⟩⟩⟩⟩⟩
    · refine Nat.mem_divisors.mpr ⟨?_, mul_ne_zero (by omega) (Int.natAbs_ne_zero.mpr hD)⟩
      have := Int.natAbs_dvd_natAbs.mpr hdv
      rwa [Int.natAbs_mul, Int.natAbs_natCast] at this
    · unfold fibA
      rw [if_pos hK]
      exact mem_image.mpr ⟨q, mem_filter.mpr ⟨mem_range.mpr hq2, Int.natAbs_eq _⟩, rfl⟩

open Classical in
theorem card_AIK {n : ℕ} (hn : 1 ≤ n) : (AIK n).card ≤ ∑ g ∈ axisG.toFinset, ∑ T ∈ CT.toFinset,
    ∑ f ∈ Thm142.forms, ∑ l ∈ (Thm142.lf f n).divisors,
      ∑ d ∈ (l * (lookup g T).De.natAbs).divisors, 4 * (Nat.sqrt d + 1) := by
  unfold AIK
  refine card_image_le.trans ((card_le_card (AIK_sub hn)).trans ?_)
  unfold AU
  refine card_biUnion_le.trans (sum_le_sum fun g _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun T _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun f _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun l _ => ?_)
  refine card_biUnion_le.trans (sum_le_sum fun d _ => ?_)
  refine card_biUnion_le.trans ?_
  calc _ ≤ ∑ p ∈ range (Nat.sqrt d + 1), 4 := sum_le_sum fun p _ => card_fibA _ _ _ _ _
    _ = _ := by rw [sum_const, card_range, smul_eq_mul, mul_comm]

end DodAngles.GDec
