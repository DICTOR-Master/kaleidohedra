import DodAngles.GDCls2

/-! # GoldenDecomp, upper bound, G3 (part 1): the bad keys reduced to three kinds of hits

* `par_key`: parallel nonzero vectors have the key of `m` or of `-m`;
* walls: two rays of two different walls in one class have reduced pairs in a fixed box (`wall_pair`, kernel certificate);
* the finite set `K0` of exceptional keys (fixed vectors, mirror lines, wall rays in the box), independent of `n`;
* **`badK_sub`**: every bad key lies in `K0`, or is the key of two listed triples of different cones that are not
  linked (`QK`), or of a wall ray and a listed triple (`WIK`), or of an axis ray and a listed triple not linked to it
  (`AIK`).

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

/-! ## Parallel vectors -/

lemma ev3_pos {V : ZV} (h : V ≠ zvZero) : 0 < ev V.1 ^ 2 + ev V.2.1 ^ 2 + ev V.2.2 ^ 2 := by
  have h' : ¬ (ev V.1 = 0 ∧ ev V.2.1 = 0 ∧ ev V.2.2 = 0) := fun h0 => h ((zv_eq_zero_iff V).mpr h0)
  by_contra hc
  push Not at hc
  apply h'
  refine ⟨?_, ?_, ?_⟩ <;> nlinarith [sq_nonneg (ev V.1), sq_nonneg (ev V.2.1), sq_nonneg (ev V.2.2)]

lemma neg_cross (V m : ZV) : zvCross V (zvZsmul (-1) m) = zvZsmul (-1) (zvCross V m) := by
  obtain ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩ := V
  obtain ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩ := m
  simp only [zvCross, zvZsmul, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma neg_dot (V m : ZV) : zvDot V (zvZsmul (-1) m) = zpNeg (zvDot V m) := by
  obtain ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩ := V
  obtain ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩ := m
  simp only [zvDot, zvZsmul, zpAdd, zpMul, zpZsmul, zpNeg, Prod.mk.injEq]
  constructor <;> ring

lemma neg_ne {m : ZV} (hm : m ≠ zvZero) : zvZsmul (-1) m ≠ zvZero := by
  intro h
  apply hm
  obtain ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩ := m
  simp only [zvZsmul, zpZsmul, zvZero, Prod.mk.injEq] at h ⊢
  omega

/-- **Parallel vectors.** -/
theorem par_key {V m : ZV} (hV : V ≠ zvZero) (hm : m ≠ zvZero) (hc : zvCross V m = zvZero) :
    dirKey V = dirKey m ∨ dirKey V = dirKey (zvZsmul (-1) m) := by
  have hd : zvDot V m ≠ (0, 0) := by
    intro h0
    have e := congrArg ev h0
    have c := congrArg (fun W : ZV => (ev W.1, ev W.2.1, ev W.2.2)) hc
    simp only [zvDot, zvCross, zvZero, ev_add, ev_sub, ev_mul, ev_zero, Prod.mk.injEq] at e c
    obtain ⟨c1, c2, c3⟩ := c
    have hV' := ev3_pos hV
    have hm' := ev3_pos hm
    have key : (ev V.1 ^ 2 + ev V.2.1 ^ 2 + ev V.2.2 ^ 2) * (ev m.1 ^ 2 + ev m.2.1 ^ 2 + ev m.2.2 ^ 2) = 0 := by
      linear_combination (ev V.2.1 * ev m.2.2 - ev V.2.2 * ev m.2.1) * c1 +
        (ev V.2.2 * ev m.1 - ev V.1 * ev m.2.2) * c2 + (ev V.1 * ev m.2.1 - ev V.2.1 * ev m.1) * c3 +
        (ev V.1 * ev m.1 + ev V.2.1 * ev m.2.1 + ev V.2.2 * ev m.2.2) * e
    have : 0 < (ev V.1 ^ 2 + ev V.2.1 ^ 2 + ev V.2.2 ^ 2) * (ev m.1 ^ 2 + ev m.2.1 ^ 2 + ev m.2.2 ^ 2) :=
      mul_pos hV' hm'
    linarith
  rcases zpPos_trichotomy (zvDot V m) with hp | h0 | hn
  · exact Or.inl ((dirKey_eq_iff hV hm).mpr ⟨hc, hp⟩)
  · exact absurd h0 hd
  · refine Or.inr ((dirKey_eq_iff hV (neg_ne hm)).mpr ⟨?_, ?_⟩)
    · rw [neg_cross, hc]; rfl
    · rw [neg_dot]; exact hn

/-! ## Walls

All listed vectors lie in one plane (the plane of the view). Two rays of two different walls in one class: either the
two sectors are separated by a line (`sepP`), or the quadratic form `dq` of the two walls vanishes at the pair of the
first ray; `dq` is not zero, so the pair lies in a box of side `M0` (`root_le`), independent of the shell. -/

def dq (g g2 : ZV × ZV) : ℤ × ℤ × ℤ :=
  ((sA g.1 g2.1).1 * (sA g.1 g2.2).2 - (sA g.1 g2.2).1 * (sA g.1 g2.1).2,
   (sA g.1 g2.1).1 * (sA g.2 g2.2).2 + (sA g.2 g2.1).1 * (sA g.1 g2.2).2 - (sA g.1 g2.2).1 * (sA g.2 g2.1).2 -
     (sA g.2 g2.2).1 * (sA g.1 g2.1).2,
   (sA g.2 g2.1).1 * (sA g.2 g2.2).2 - (sA g.2 g2.2).1 * (sA g.2 g2.1).2)

def M0 : ℕ := 405000

def okWW (g g2 : ZV × ZV) : Bool :=
  decide (g = g2) || sepP g g2 || sepP g2 g ||
    (!decide (dq g g2 = (0, 0, 0)) && decide ((dq g g2).1.natAbs ≤ M0) && decide ((dq g g2).2.1.natAbs ≤ M0) &&
      decide ((dq g g2).2.2.natAbs ≤ M0))

lemma cert_ww : wallsAll.all (fun g => wallsAll.all (fun g2 => okWW g g2)) = true := by decide +kernel

attribute [irreducible] M0

lemma wallsAll_nodup : wallsAll.Nodup := by decide +kernel

lemma root_left {a b c : ℤ} {p q : ℕ} (hp : 1 ≤ p) (hc : Nat.Coprime p q) (hne : (a, b, c) ≠ (0, 0, 0))
    (h : a * p ^ 2 + b * p * q + c * q ^ 2 = 0) : p ≤ max b.natAbs c.natAbs := by
  by_cases hc0 : c = 0
  · subst hc0
    have h1 : (p : ℤ) * (a * p + b * q) = 0 := by linear_combination h
    have h2 : a * p + b * q = 0 := (mul_eq_zero.mp h1).resolve_left (by positivity)
    by_cases hb : b = 0
    · subst hb
      have : a = 0 := by
        have := (mul_eq_zero.mp (show a * (p : ℤ) = 0 by linear_combination h2)).resolve_right (by positivity)
        exact this
      exact absurd (by rw [this]) hne
    · have hd : (p : ℤ) ∣ b * q := ⟨-a, by linear_combination h2⟩
      have hd' : p ∣ b.natAbs * q := by
        have := Int.natCast_dvd.mp hd
        simpa [Int.natAbs_mul] using this
      have := Nat.le_of_dvd (Int.natAbs_pos.mpr hb) (hc.dvd_of_dvd_mul_right hd')
      exact le_max_of_le_left this
  · have hd : (p : ℤ) ∣ c * q ^ 2 := ⟨-(a * p + b * q), by linear_combination h⟩
    have hd' : p ∣ c.natAbs * q ^ 2 := by
      have := Int.natCast_dvd.mp hd
      simpa [Int.natAbs_mul, Int.natAbs_pow] using this
    have := Nat.le_of_dvd (Int.natAbs_pos.mpr hc0) ((Nat.Coprime.pow_right 2 hc).dvd_of_dvd_mul_right hd')
    exact le_max_of_le_right this

lemma root_le {a b c : ℤ} {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) (hc : Nat.Coprime p q) (hne : (a, b, c) ≠ (0, 0, 0))
    (h : a * p ^ 2 + b * p * q + c * q ^ 2 = 0) {M : ℕ} (ha : a.natAbs ≤ M) (hb : b.natAbs ≤ M) (hcM : c.natAbs ≤ M) :
    p ≤ M ∧ q ≤ M := by
  have h1 := root_left hp hc hne h
  have hne' : (c, b, a) ≠ (0, 0, 0) := by
    intro e; simp only [Prod.mk.injEq] at e; exact hne (by rw [e.1, e.2.1, e.2.2])
  have h2 := root_left hq hc.symm hne' (by linear_combination h)
  constructor
  · exact h1.trans (max_le hb hcM)
  · exact h2.trans (max_le hb ha)

/-- The keys of wall rays in the box of side `M0`. -/
noncomputable def wwKeys : Finset (List ℕ) :=
  wallsAll.toFinset.biUnion (fun g => (Icc 1 M0 ×ˢ Icc 1 M0).image (fun pq => dirKey (Dod.comb g pq)))

set_option maxRecDepth 20000 in
/-- **Two rays of two different walls in one class.** -/
theorem wall_pair {g g2 : ZV × ZV} (hg : g ∈ wallsAll) (hg2 : g2 ∈ wallsAll) (hne : g ≠ g2) {p q p' q' : ℕ}
    (hp : 1 ≤ p) (hq : 1 ≤ q) (hcop : Nat.Coprime p q) (hp' : 1 ≤ p') (hq' : 1 ≤ q')
    (hk : dirKey (Dod.comb g (p, q)) = dirKey (Dod.comb g2 (p', q'))) : dirKey (Dod.comb g (p, q)) ∈ wwKeys := by
  have n1 := comb_ne (p := p) (wall_cross_ne hg) hq
  have n2 := comb_ne (p := p') (wall_cross_ne hg2) hq'
  have hs := (dirKey_eq_iff n1 n2).mp hk
  have c := List.all_eq_true.mp (List.all_eq_true.mp cert_ww g hg) g2 hg2
  unfold okWW at c
  rw [Bool.or_eq_true, Bool.or_eq_true, Bool.or_eq_true] at c
  cases c with
  | inl c =>
    exfalso
    cases c with
    | inr h => exact not_sd_of_sep h hp' hq' (sd_symm hs)
    | inl c =>
      cases c with
      | inl h => exact hne (of_decide_eq_true h)
      | inr h => exact not_sd_of_sep h hp hq hs
  | inr h =>
    rw [Bool.and_eq_true, Bool.and_eq_true, Bool.and_eq_true, Bool.not_eq_true', decide_eq_false_iff_not] at h
    have h0 := h.1.1.1
    have ha := of_decide_eq_true h.1.1.2
    have hb := of_decide_eq_true h.1.2
    have hc := of_decide_eq_true h.2
    have he := cross_eqs hs
    rw [dot_cross_comb] at he
    simp only [Prod.mk.injEq] at he
    have e1 := he.1
    have e2 := he.2
    have hD : (q' : ℤ) * ((dq g g2).1 * p ^ 2 + (dq g g2).2.1 * p * q + (dq g g2).2.2 * q ^ 2) = 0 := by
      simp only [dq]
      linear_combination ((p : ℤ) * (sA g.1 g2.1).1 + q * (sA g.2 g2.1).1) * e2 -
        ((p : ℤ) * (sA g.1 g2.1).2 + q * (sA g.2 g2.1).2) * e1
    have hD' := (mul_eq_zero.mp hD).resolve_left (by positivity)
    have hb12 := root_le hp hq hcop h0 hD' ha hb hc
    have b1 := hb12.1
    have b2 := hb12.2
    unfold wwKeys
    exact mem_biUnion.mpr ⟨g, List.mem_toFinset.mpr hg, mem_image.mpr ⟨(p, q),
      mem_product.mpr ⟨mem_Icc.mpr ⟨hp, b1⟩, mem_Icc.mpr ⟨hq, b2⟩⟩, rfl⟩⟩

attribute [irreducible] wwKeys

/-! ## The exceptional keys -/

def lineKeys (m : ZV) : List (List ℕ) := [dirKey m, dirKey (zvZsmul (-1) m)]

noncomputable def fixedKeys : Finset (List ℕ) := ((bdG ++ edgeG).map dirKey).toFinset
noncomputable def mirKeys : Finset (List ℕ) := (bdG.flatMap lineKeys).toFinset

/-- The exceptional keys: independent of the shell. -/
noncomputable def K0 : Finset (List ℕ) := fixedKeys ∪ mirKeys ∪ wwKeys

attribute [irreducible] K0

lemma mem_K0_of_fixed {k : List ℕ} (h : k ∈ fixedKeys) : k ∈ K0 := by
  unfold K0; exact mem_union_left _ (mem_union_left _ h)
lemma mem_K0_of_mir {k : List ℕ} (h : k ∈ mirKeys) : k ∈ K0 := by
  unfold K0; exact mem_union_left _ (mem_union_right _ h)
lemma mem_K0_of_ww {k : List ℕ} (h : k ∈ wwKeys) : k ∈ K0 := by
  unfold K0; exact mem_union_right _ h

/-! ## Counting the wall rays of one class -/

/-- The wall positions of the covering list (regular and middle walls). -/
noncomputable def WL (n : ℕ) : List ((ZV × ZV) × Finset (ℕ × ℕ)) :=
  regG.map (fun g => (g, wallSec n)) ++ midG.map (fun g => (g, (wallSec n).erase (1, 1)))

lemma WL_facts {n : ℕ} {e : (ZV × ZV) × Finset (ℕ × ℕ)} (he : e ∈ WL n) :
    e.1 ∈ wallsAll ∧ e.1 ∉ axisG ∧ ∀ x ∈ e.2, 1 ≤ x.1 ∧ 1 ≤ x.2 ∧ Nat.Coprime x.1 x.2 := by
  have hnd := wallsAll_nodup
  unfold wallsAll at hnd
  rcases List.mem_append.mp he with h | h
  · obtain ⟨g, hg, rfl⟩ := List.mem_map.mp h
    refine ⟨List.mem_append_left _ (List.mem_append_right _ hg), fun ha => ?_, fun x hx => sector_facts hx⟩
    exact (List.nodup_append.mp (List.nodup_append.mp hnd).1).2.2 _ ha _ hg rfl
  · obtain ⟨g, hg, rfl⟩ := List.mem_map.mp h
    refine ⟨List.mem_append_right _ hg, fun ha => ?_, fun x hx => sector_facts (mem_of_mem_erase hx)⟩
    exact (List.nodup_append.mp hnd).2.2 _ (List.mem_append_left _ ha) _ hg rfl

lemma WL_nodup (n : ℕ) : ((WL n).map Prod.fst).Nodup := by
  have hnd := wallsAll_nodup
  unfold wallsAll at hnd
  have h2 := (List.nodup_append.mp hnd)
  have h1 := List.nodup_append.mp h2.1
  unfold WL
  simp only [List.map_append, List.map_map, Function.comp_def, List.map_id']
  exact List.nodup_append.mpr ⟨h1.2.1, h2.2.1, fun a ha b hb => h2.2.2 a (List.mem_append_right _ ha) b hb⟩

lemma count_WL_le (L : List ((ZV × ZV) × Finset (ℕ × ℕ))) (hnd : (L.map Prod.fst).Nodup)
    (hf : ∀ e ∈ L, e.1 ∈ wallsAll ∧ ∀ x ∈ e.2, 1 ≤ x.1 ∧ 1 ≤ x.2 ∧ Nat.Coprime x.1 x.2) {k : List ℕ}
    (hk : k ∉ wwKeys) :
    (((L.flatMap (fun e => e.2.toList.map (Dod.comb e.1))).map dirKey : List (List ℕ)) : Multiset (List ℕ)).count k
      ≤ 1 := by
  induction L with
  | nil => simp
  | cons a l ih =>
    rw [List.flatMap_cons, List.map_append, ← Multiset.coe_add, Multiset.count_add]
    rw [List.map_cons, List.nodup_cons] at hnd
    have ha := hf a List.mem_cons_self
    have h1 := count_wall_le ha.1 a.2 ha.2 k
    have h2 := ih hnd.2 (fun e he => hf e (List.mem_cons_of_mem _ he))
    by_contra hc
    push Not at hc
    have p1 : 0 < ((((a.2.toList.map (Dod.comb a.1)).map dirKey : List (List ℕ))) : Multiset (List ℕ)).count k := by
      omega
    have p2 : 0 < ((((l.flatMap (fun e => e.2.toList.map (Dod.comb e.1))).map dirKey : List (List ℕ))) :
        Multiset (List ℕ)).count k := by omega
    obtain ⟨v, hv, hvk⟩ := List.mem_map.mp (Multiset.mem_coe.mp (Multiset.count_pos.mp p1))
    obtain ⟨pq, hpq, rfl⟩ := List.mem_map.mp hv
    obtain ⟨w, hw, hwk⟩ := List.mem_map.mp (Multiset.mem_coe.mp (Multiset.count_pos.mp p2))
    obtain ⟨e, he, hw'⟩ := List.mem_flatMap.mp hw
    obtain ⟨pq', hpq', rfl⟩ := List.mem_map.mp hw'
    have hfe := hf e (List.mem_cons_of_mem _ he)
    obtain ⟨a1, a2, a3⟩ := ha.2 pq (Finset.mem_toList.mp hpq)
    obtain ⟨b1, b2, -⟩ := hfe.2 pq' (Finset.mem_toList.mp hpq')
    have hne : a.1 ≠ e.1 := fun h => hnd.1 (h ▸ List.mem_map_of_mem he)
    apply hk
    rw [← hvk]
    exact wall_pair (p := pq.1) (q := pq.2) (p' := pq'.1) (q' := pq'.2) ha.1 hfe.1 hne a1 a2 a3 b1 b2 (hvk.trans hwk.symm)

lemma wallL_eq (n : ℕ) : wallL n = bdG ++ edgeG ++ (WL n).flatMap (fun e => e.2.toList.map (Dod.comb e.1)) := by
  unfold wallL WL
  rw [List.flatMap_append, List.flatMap_map, List.flatMap_map, List.append_assoc]

lemma wC_le_one {n : ℕ} {k : List ℕ} (hk : k ∉ K0) : wC n k ≤ 1 := by
  have hf : k ∉ fixedKeys := fun h => hk (mem_K0_of_fixed h)
  have hw : k ∉ wwKeys := fun h => hk (mem_K0_of_ww h)
  unfold wC
  rw [wallL_eq, List.map_append, ← Multiset.coe_add, Multiset.count_add]
  have h0 : (((bdG ++ edgeG).map dirKey : List (List ℕ)) : Multiset (List ℕ)).count k = 0 := by
    rw [Multiset.count_eq_zero]
    intro hm
    exact hf (List.mem_toFinset.mpr (Multiset.mem_coe.mp hm))
  have := count_WL_le (WL n) (WL_nodup n) (fun e he => ⟨(WL_facts he).1, (WL_facts he).2.2⟩) hw
  omega

/-- A wall ray of a key outside `K0`. -/
lemma wall_entry {n : ℕ} {k : List ℕ} (hk : k ∉ K0) (h : 0 < wC n k) :
    ∃ e ∈ WL n, ∃ pq ∈ e.2, dirKey (Dod.comb e.1 pq) = k := by
  have hf : k ∉ fixedKeys := fun h => hk (mem_K0_of_fixed h)
  unfold wC at h
  rw [wallL_eq] at h
  obtain ⟨v, hv, hvk⟩ := List.mem_map.mp (Multiset.mem_coe.mp (Multiset.count_pos.mp h))
  rcases List.mem_append.mp hv with hv | hv
  · exact absurd (List.mem_toFinset.mpr (List.mem_map.mpr ⟨v, hv, hvk⟩)) hf
  · obtain ⟨e, he, hv'⟩ := List.mem_flatMap.mp hv
    obtain ⟨pq, hpq, rfl⟩ := List.mem_map.mp hv'
    exact ⟨e, he, pq, Finset.mem_toList.mp hpq, hvk⟩

/-! ## The three kinds of hits -/

open Classical in
/-- Keys of two listed triples of different cones that are not linked. -/
noncomputable def QK (n : ℕ) : Finset (List ℕ) :=
  ((IT n ×ˢ IT n).filter (fun xy => xy.1.1 ≠ xy.2.1 ∧ keyI xy.1 = keyI xy.2 ∧ ¬ goodLin xy.1.1 xy.2.1 ∧
    ¬ goodLin xy.2.1 xy.1.1)).image (fun xy => keyI xy.1)

instance decWP : DecidableEq ((ZV × ZV) × ℕ × ℕ) := fun a b => instDecidableEqProd a b

/-- The wall rays of shell `n`, with their walls. -/
noncomputable def WP (n : ℕ) : Finset ((ZV × ZV) × ℕ × ℕ) :=
  (regG.toFinset ×ˢ wallSec n) ∪ (midG.toFinset ×ˢ (wallSec n).erase (1, 1))

open Classical in
/-- Keys of a wall ray and a listed triple. -/
noncomputable def WIK (n : ℕ) : Finset (List ℕ) :=
  ((WP n).filter (fun e => ∃ x ∈ IT n, keyI x = dirKey (Dod.comb e.1 e.2))).image (fun e => dirKey (Dod.comb e.1 e.2))

open Classical in
/-- Keys of an axis ray and a listed triple not linked to it. -/
noncomputable def AIK (n : ℕ) : Finset (List ℕ) :=
  ((axisG.toFinset ×ˢ sector (2 * n + 3) (presO n)).filter (fun e => ∃ x ∈ IT n,
    keyI x = dirKey (Dod.comb e.1 e.2) ∧ ¬ goodPl x.1 e.1)).image (fun e => dirKey (Dod.comb e.1 e.2))

set_option maxRecDepth 20000 in
lemma WP_of_WL {n : ℕ} {e : (ZV × ZV) × Finset (ℕ × ℕ)} (he : e ∈ WL n) {pq : ℕ × ℕ} (hpq : pq ∈ e.2) :
    (e.1, pq) ∈ WP n := by
  unfold WL at he
  rcases List.mem_append.mp he with h | h
  · obtain ⟨g, hg, rfl⟩ := List.mem_map.mp h
    exact mem_union_left _ (mem_product.mpr ⟨List.mem_toFinset.mpr hg, hpq⟩)
  · obtain ⟨g, hg, rfl⟩ := List.mem_map.mp h
    exact mem_union_right _ (mem_product.mpr ⟨List.mem_toFinset.mpr hg, hpq⟩)

set_option maxRecDepth 20000 in
/-- **Every bad key is exceptional or comes from one of three kinds of hits.** -/
theorem badK_sub {n : ℕ} : badK n ⊆ K0 ∪ QK n ∪ WIK n ∪ AIK n := by
  classical
  intro k hk
  by_cases h0 : k ∈ K0
  · exact mem_union_left _ (mem_union_left _ (mem_union_left _ h0))
  simp only [badK, mem_filter] at hk
  obtain ⟨-, hk⟩ := hk
  rcases hk with ⟨h2, hw⟩ | ⟨x, hx, y, hy, hxy, hxk, hyk, n1, n2⟩ | ⟨x, hx, g, hg, pq, hpq, hxk, hgk, hng⟩
  · -- a wall ray in a class of two or more
    have hw1 := wC_le_one (n := n) h0
    have ceq := count_eq n k
    obtain ⟨e, he, pq, hpq, hek⟩ := wall_entry h0 hw
    obtain ⟨we, wna, wf⟩ := WL_facts he
    obtain ⟨c1, c2, c3⟩ := wf pq hpq
    rcases Nat.lt_or_ge 0 (axC n k) with ha | ha
    · exfalso
      unfold axC at ha
      obtain ⟨v, hv, hvk⟩ := List.mem_map.mp (Multiset.mem_coe.mp (Multiset.count_pos.mp ha))
      obtain ⟨g, hg, hv'⟩ := List.mem_flatMap.mp hv
      obtain ⟨pq', hpq', rfl⟩ := List.mem_map.mp hv'
      obtain ⟨d1, d2, -⟩ := sector_facts (Finset.mem_toList.mp hpq')
      have hne : e.1 ≠ g := fun h => wna (h ▸ hg)
      apply h0
      rw [← hek]
      exact mem_K0_of_ww (wall_pair (p := pq.1) (q := pq.2) (p' := pq'.1) (q' := pq'.2) we
        (List.mem_append_left _ (List.mem_append_left _ hg)) hne c1 c2 c3 d1 d2 (hek.trans hvk.symm))
    · have hit : 0 < itC n k := by omega
      obtain ⟨x, hx⟩ := card_pos.mp hit
      obtain ⟨hxI, hxk⟩ := mem_filter.mp hx
      refine mem_union_left _ (mem_union_right _ (mem_image.mpr ⟨(e.1, pq), mem_filter.mpr
        ⟨WP_of_WL he hpq, x, hxI, hxk.trans hek.symm⟩, hek⟩))
  · -- two listed triples
    by_cases hT : x.1 = y.1
    · exfalso
      obtain ⟨T, t⟩ := x
      obtain ⟨T', u⟩ := y
      simp only at hT
      subst hT
      have et0 := IT_edot hx
      have et : edot (eVec T) t ≠ 0 := et0
      have eu0 := IT_edot hy
      have eu : edot (eVec T) u ≠ 0 := eu0
      have hc := same_tet et eu (hxk.trans hyk.symm)
      have := crossN_zero (IT_mem hx).2 (IT_mem hy).2 hc
      simp only at this
      exact hxy (by rw [this])
    · exact mem_union_left _ (mem_union_left _ (mem_union_right _ (mem_image.mpr ⟨(x, y), mem_filter.mpr
        ⟨mem_product.mpr ⟨hx, hy⟩, hT, hxk.trans hyk.symm, n1, n2⟩, hxk⟩)))
  · -- a listed triple and an axis ray
    exact mem_union_right _ (mem_image.mpr ⟨(g, pq), mem_filter.mpr
      ⟨mem_product.mpr ⟨List.mem_toFinset.mpr hg, hpq⟩, x, hx, hxk.trans hgk.symm, hng⟩, hgk⟩)

end DodAngles.GDec
