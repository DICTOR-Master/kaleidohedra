import DodAngles.GDConv

/-! # GoldenDecomp, upper bound, G2: the remainder is at most `330` times the number of bad keys

A key (class of directions) is *bad* if
1. it has at least two listed vectors, one of them a fixed vector or a wall vector (not an axis vector);
2. it holds two listed triples whose cones are not the half cone and full cone of one linear position; or
3. it holds a listed triple and an axis vector whose cone and axis cone are not those of one plane position.

A key that is not bad holds the designated link it needs (`lin_conv`, `plane_conv`), so its remainder is zero;
hence `Rc n ≤ 330 · #bad` (`Rc_le`), since no class has more than `330` listed vectors (`count_le`).

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

noncomputable def wallL (n : ℕ) : List ZV :=
  bdG ++ edgeG ++ regG.flatMap (fun g => (wallSec n).toList.map (Dod.comb g)) ++
    midG.flatMap (fun g => ((wallSec n).erase (1, 1)).toList.map (Dod.comb g))

noncomputable def axC (n : ℕ) (k : List ℕ) : ℕ := (((axL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)).count k
noncomputable def wC (n : ℕ) (k : List ℕ) : ℕ := (((wallL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)).count k
noncomputable def itC (n : ℕ) (k : List ℕ) : ℕ := ((IT n).filter (fun x => keyI x = k)).card

lemma count_eq (n : ℕ) (k : List ℕ) : (keysM n).count k = axC n k + wC n k + itC n k := by
  have hIT : ((IT n).filter (fun x => keyI x = k)).card =
      ((fullG.toFinset ×ˢ posNC n).filter (fun x => keyI x = k)).card +
      ((halfG.toFinset ×ˢ (posNC n \ mirNC n)).filter (fun x => keyI x = k)).card := by
    unfold IT
    rw [filter_union, card_union_of_disjoint (disjoint_filter_filter (IT_disj n))]
  have hk : keysM n = (((axL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)) +
      (((wallL n).map dirKey : List (List ℕ)) : Multiset (List ℕ)) +
      (((fullG.flatMap (fun T => (posNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
        Multiset (List ℕ)) +
      (((halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
        Multiset (List ℕ)) := by
    unfold keysM covL axL wallL
    simp only [List.map_append, Multiset.coe_add, List.append_assoc]
  unfold axC wC itC
  rw [hk, Multiset.count_add, Multiset.count_add, Multiset.count_add, block_full, block_half, count_block,
    count_block, hIT]
  omega

/-! ## Axis vectors have distinct keys -/

lemma axisG_nodup : axisG.Nodup := by decide +kernel

lemma comb_mem_axL {n : ℕ} {g : ZV × ZV} (hg : g ∈ axisG) {pq : ℕ × ℕ} (h : pq ∈ sector (2 * n + 3) (presO n)) :
    Dod.comb g pq ∈ axL n :=
  List.mem_flatMap.mpr ⟨g, hg, List.mem_map.mpr ⟨_, Finset.mem_toList.mpr h, rfl⟩⟩

lemma axis_same {n : ℕ} {g g2 : ZV × ZV} (hg : g ∈ axisG) (hg2 : g2 ∈ axisG) {pq pq' : ℕ × ℕ}
    (h : pq ∈ sector (2 * n + 3) (presO n)) (h' : pq' ∈ sector (2 * n + 3) (presO n))
    (he : dirKey (Dod.comb g pq) = dirKey (Dod.comb g2 pq')) : g = g2 ∧ pq = pq' := by
  obtain ⟨p, q⟩ := pq
  obtain ⟨p', q'⟩ := pq'
  obtain ⟨-, -, p1, q1, c1, -⟩ := (mem_sector_iff _ _ p q).mp h
  obtain ⟨-, -, p1', q1', c1', -⟩ := (mem_sector_iff _ _ p' q').mp h'
  have hs := (dirKey_eq_iff (covL_ne (axL_covL (comb_mem_axL hg h))) (covL_ne (axL_covL (comb_mem_axL hg2 h')))).mp he
  obtain ⟨e0, e1, e2⟩ := axis_key hg hg2 p1 q1 p1' q1' c1 c1' hs
  exact ⟨e0, by rw [e1, e2]⟩

lemma axL_key_nodup (n : ℕ) : ((axL n).map dirKey).Nodup := by
  unfold axL
  rw [List.map_flatMap]
  refine List.nodup_flatMap.mpr ⟨fun g hg => ?_, ?_⟩
  · rw [List.map_map]
    refine List.Nodup.map_on ?_ (Finset.nodup_toList _)
    intro pq hpq pq' hpq' he
    exact (axis_same hg hg (Finset.mem_toList.mp hpq) (Finset.mem_toList.mp hpq') he).2
  · refine List.Pairwise.imp_of_mem ?_ axisG_nodup
    intro g g2 hg hg2 hne k hk1 hk2
    obtain ⟨v, hv, rfl⟩ := List.mem_map.mp hk1
    obtain ⟨v', hv', he⟩ := List.mem_map.mp hk2
    obtain ⟨pq, hpq, rfl⟩ := List.mem_map.mp hv
    obtain ⟨pq', hpq', rfl⟩ := List.mem_map.mp hv'
    exact hne (axis_same hg hg2 (Finset.mem_toList.mp hpq) (Finset.mem_toList.mp hpq') he.symm).1

lemma axC_le_one (n : ℕ) (k : List ℕ) : axC n k ≤ 1 := by
  unfold axC
  exact Multiset.nodup_iff_count_le_one.mp (Multiset.coe_nodup.mpr (axL_key_nodup n)) k

/-! ## Bad keys -/

def goodLin (T T' : Tet) : Prop := ∃ P ∈ linPs, P.H = T ∧ P.D = T'
def goodPl (T : Tet) (g : ZV × ZV) : Prop := ∃ Q ∈ planePs, Q.D = T ∧ Q.g = g

open Classical in
/-- The bad keys. -/
noncomputable def badK (n : ℕ) : Finset (List ℕ) := (keysM n).toFinset.filter (fun k =>
  (2 ≤ (keysM n).count k ∧ 0 < wC n k) ∨
  (∃ x ∈ IT n, ∃ y ∈ IT n, x ≠ y ∧ keyI x = k ∧ keyI y = k ∧ ¬ goodLin x.1 y.1 ∧ ¬ goodLin y.1 x.1) ∨
  (∃ x ∈ IT n, ∃ g ∈ axisG, ∃ pq ∈ sector (2 * n + 3) (presO n), keyI x = k ∧ dirKey (Dod.comb g pq) = k ∧
    ¬ goodPl x.1 g))

lemma full_not_half {T : Tet} (h1 : T ∈ fullG) (h2 : T ∈ halfG) : False :=
  (List.nodup_append.mp CT_nodup).2.2 _ h1 _ h2 rfl

lemma goodLin_types {T T' : Tet} (h : goodLin T T') : T ∈ halfG ∧ T' ∉ halfG := by
  obtain ⟨P, -, rfl, rfl⟩ := h
  exact ⟨P.hH, fun h2 => full_not_half P.hD h2⟩

lemma goodPl_full {T : Tet} {g : ZV × ZV} (h : goodPl T g) : T ∉ halfG := by
  obtain ⟨Q, -, rfl, -⟩ := h
  exact fun h2 => full_not_half Q.hD h2

lemma lin_child_mem {P : LinP} (hP : P ∈ linPs) {n : ℕ} {t : ℕ × ℕ × ℕ} (ht : t ∈ Afin P.isB n) :
    P.child n t ∈ Cset n :=
  (mem_foldr _ _).mpr ⟨_, List.mem_append_left _ (List.mem_map.mpr ⟨P, hP, rfl⟩), mem_image_of_mem _ ht⟩

lemma plane_child_mem {Q : PlaneP} (hQ : Q ∈ planePs) {n : ℕ} {ab : ℕ × ℕ} (hab : ab ∈ Lfin n) :
    Q.child n ab ∈ Cset n :=
  (mem_foldr _ _).mpr ⟨_, List.mem_append_right _ (List.mem_map.mpr ⟨Q, hQ, rfl⟩), mem_image_of_mem _ hab⟩

lemma pair_types {a b : Tet × ℕ × ℕ × ℕ} (h : goodLin a.1 b.1 ∨ goodLin b.1 a.1) :
    (a.1 ∈ halfG ∧ b.1 ∉ halfG) ∨ (b.1 ∈ halfG ∧ a.1 ∉ halfG) :=
  h.imp goodLin_types goodLin_types

lemma three_false {A B C : Prop} (t1 : (A ∧ ¬B) ∨ (B ∧ ¬A)) (t2 : (A ∧ ¬C) ∨ (C ∧ ¬A))
    (t3 : (B ∧ ¬C) ∨ (C ∧ ¬B)) : False := by tauto

/-- **A key that is not bad has remainder zero.** -/
theorem good_zero {n : ℕ} (hn : 1 ≤ n) {k : List ℕ} (hk : k ∉ badK n) :
    (keysM n).count k - 1 - ((Cset n).filter (fun x => keyI x = k)).card = 0 := by
  classical
  by_cases h1 : (keysM n).count k ≤ 1
  · omega
  push Not at h1
  have hmem : k ∈ (keysM n).toFinset := Multiset.mem_toFinset.mpr (Multiset.count_pos.mp (by omega))
  simp only [badK, mem_filter, hmem, true_and, not_or, not_and, not_exists, not_not] at hk
  obtain ⟨nb1, nb2, nb3⟩ := hk
  have hw0 : wC n k = 0 := by have := nb1 (by omega); omega
  have ceq := count_eq n k
  have ha1 := axC_le_one n k
  set S := (IT n).filter (fun x => keyI x = k) with hS
  have hSc : itC n k = S.card := rfl
  have pairs : ∀ x ∈ S, ∀ y ∈ S, x ≠ y → goodLin x.1 y.1 ∨ goodLin y.1 x.1 := by
    intro x hx y hy hxy
    obtain ⟨hxI, hxk⟩ := mem_filter.mp hx
    obtain ⟨hyI, hyk⟩ := mem_filter.mp hy
    by_contra hc
    push Not at hc
    exact hc.2 (nb2 x hxI y hyI hxy hxk hyk hc.1)
  have hS2 : S.card ≤ 2 := by
    by_contra hc
    push Not at hc
    obtain ⟨a, b, c, ha, hb, hc', hab, hac, hbc⟩ := Finset.two_lt_card_iff.mp hc
    have t1 := pair_types (pairs a ha b hb hab)
    have t2 := pair_types (pairs a ha c hc' hac)
    have t3 := pair_types (pairs b hb c hc' hbc)
    exact three_false t1 t2 t3
  rcases Nat.lt_or_ge (axC n k) 1 with h0 | h0
  · -- no axis vector: a half-cone triple and a full-cone triple of one linear position
    have hSge : 2 ≤ S.card := by omega
    obtain ⟨x, hx, y, hy, hxy⟩ := Finset.one_lt_card.mp hSge
    have key : ∀ a ∈ S, ∀ b ∈ S, goodLin a.1 b.1 → 1 ≤ ((Cset n).filter (fun x => keyI x = k)).card := by
      intro a ha b hb hab
      obtain ⟨P, hP, hH, hD⟩ := hab
      obtain ⟨T, t⟩ := a
      obtain ⟨T', u⟩ := b
      simp only at hH hD
      subst hH hD
      obtain ⟨haI, hak⟩ := mem_filter.mp ha
      obtain ⟨hbI, hbk⟩ := mem_filter.mp hb
      obtain ⟨t0, ht0, hkey⟩ := lin_conv P hn haI hbI (hak.trans hbk.symm)
      exact card_pos.mpr ⟨_, mem_filter.mpr ⟨lin_child_mem hP ht0, hkey.trans hak⟩⟩
    rcases pairs x hx y hy hxy with h | h
    · have := key x hx y hy h; omega
    · have := key y hy x hx h; omega
  · -- one axis vector and one listed triple of the cone of one plane position
    have hax : k ∈ (axL n).map dirKey := by
      have : 0 < axC n k := by omega
      unfold axC at this
      exact Multiset.mem_coe.mp (Multiset.count_pos.mp this)
    obtain ⟨v, hv, hvk⟩ := List.mem_map.mp hax
    obtain ⟨g, hg, hv'⟩ := List.mem_flatMap.mp hv
    obtain ⟨pq, hpq, rfl⟩ := List.mem_map.mp hv'
    have hpq' := Finset.mem_toList.mp hpq
    have plx : ∀ x ∈ S, goodPl x.1 g := fun x hx =>
      nb3 x (mem_filter.mp hx).1 g hg pq hpq' (mem_filter.mp hx).2 hvk
    have hS1 : S.card ≤ 1 := by
      by_contra hc
      push Not at hc
      obtain ⟨x, hx, y, hy, hxy⟩ := Finset.one_lt_card.mp hc
      rcases pair_types (pairs x hx y hy hxy) with t | t
      · exact goodPl_full (plx x hx) t.1
      · exact goodPl_full (plx y hy) t.1
    have hSpos : 1 ≤ S.card := by omega
    obtain ⟨x, hx⟩ := card_pos.mp hSpos
    obtain ⟨Q, hQ, hD, hg'⟩ := plx x hx
    obtain ⟨T, u⟩ := x
    simp only at hD
    subst hD hg'
    obtain ⟨hxI, hxk⟩ := mem_filter.mp hx
    obtain ⟨ab, hab, hkey⟩ := plane_conv Q hn hxI hpq' (hxk.trans hvk.symm)
    have : 1 ≤ ((Cset n).filter (fun x => keyI x = k)).card :=
      card_pos.mpr ⟨_, mem_filter.mpr ⟨plane_child_mem hQ hab, hkey.trans hxk⟩⟩
    omega

/-- **`Rc n ≤ 330 · #bad`.** -/
theorem Rc_le {n : ℕ} (hn : 1 ≤ n) : Rc n ≤ 330 * (badK n).card := by
  classical
  unfold Rc
  rw [← sum_filter_add_sum_filter_not _ (fun k => k ∈ badK n)]
  have h0 : ∑ k ∈ (keysM n).toFinset.filter (fun k => k ∉ badK n),
      ((keysM n).count k - 1 - ((Cset n).filter (fun x => keyI x = k)).card) = 0 :=
    sum_eq_zero (fun k hk => good_zero hn (mem_filter.mp hk).2)
  rw [h0, add_zero]
  calc _ ≤ ((keysM n).toFinset.filter (fun k => k ∈ badK n)).card • 330 :=
        sum_le_card_nsmul _ _ _ (fun k _ => (Nat.sub_le _ _).trans ((Nat.sub_le _ _).trans (count_le n k)))
    _ ≤ (badK n).card • 330 := by
        apply Nat.mul_le_mul_right
        exact card_le_card (fun k hk => (mem_filter.mp hk).2)
    _ = 330 * (badK n).card := by rw [smul_eq_mul, mul_comm]

end DodAngles.GDec
