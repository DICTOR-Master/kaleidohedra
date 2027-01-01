import DodAngles.XForms

/-!
# Theorem 3, Half 2, the count: `X(n)` against the largest number of divisors

`X_le` : for `n ≥ 1`, with `L = 2n + 4` and `τ` the largest number of divisors of a number `≤ L`,
`X(n) ≤ 18 + 60 (6n + 1) + 48 (130 (L + 1) + 96 · 125 τ² · (L + 1) τ (3 AQ ⌊√L⌋ + 1))`.

A triple of a middle cone `T` at shell `n` is *bad* if it is a zero of one of the 12 axis forms of `T`, a zero of the
special form of `T`, or has a partner in another cone. Outside the bad triples the class keys are pairwise different and
differ from the keys of the axis cones. The triples with a partner of level at least their own (levels of primitive
triples) are counted by Lemma B and the divisibility `level_dvd`; a triple with a partner of lower level is, off the
special form, determined by that partner.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles

/-- The largest number of divisors of a number `≤ L`. -/
def tauMax (L : ℕ) : ℕ := (range (L + 1)).sup (fun m => m.divisors.card)

lemma tau_le {m L : ℕ} (h : m ≤ L) : m.divisors.card ≤ tauMax L :=
  Finset.le_sup (f := fun m : ℕ => m.divisors.card) (mem_range.mpr (by omega))

/-- The bound for one pair of levels. -/
def NB (L : ℕ) : ℕ := (L + 1) * (tauMax L * (3 * AQ * Nat.sqrt L + 1))

lemma arith_NB {s s' L : ℕ} (h : s ≤ s') (h0 : 0 < s') (hL : s' ≤ L) :
    (s + 1) * (s'.divisors.card * (AQ * s / Nat.sqrt s' + 1)) ≤ NB L := by
  have hr : 0 < Nat.sqrt s' := Nat.sqrt_pos.mpr h0
  have h1 : s' ≤ 3 * (Nat.sqrt s' * Nat.sqrt s') := by
    have := Nat.sqrt_le_add s'
    have : Nat.sqrt s' ≤ Nat.sqrt s' * Nat.sqrt s' := Nat.le_mul_self _
    omega
  have h2 : AQ * s / Nat.sqrt s' ≤ 3 * AQ * Nat.sqrt s' := by
    apply Nat.div_le_of_le_mul
    calc AQ * s ≤ AQ * (3 * (Nat.sqrt s' * Nat.sqrt s')) := Nat.mul_le_mul_left _ (h.trans h1)
      _ = Nat.sqrt s' * (3 * AQ * Nat.sqrt s') := by ring
  have h3 : Nat.sqrt s' ≤ Nat.sqrt L := Nat.sqrt_le_sqrt hL
  unfold NB
  refine Nat.mul_le_mul (by omega) (Nat.mul_le_mul (tau_le hL) ?_)
  exact Nat.add_le_add_right (h2.trans (Nat.mul_le_mul_left _ h3)) 1

/-! ## Facts on the triples of shell `n` -/

lemma pos_lev {n : ℕ} {t : ℕ × ℕ × ℕ} (h : t ∈ posNC n) : lev t ∈ Icc (2 * n) (2 * n + 4) := by
  obtain ⟨a, b, c⟩ := t
  have h2 := (mem_posNC_mk.mp h).2.2.2
  rw [mem_Icc]
  unfold lev NC at *
  dsimp only
  omega

lemma cont_pos {t : ℕ × ℕ × ℕ} (h : 1 ≤ t.1) : 0 < cont t := Nat.gcd_pos_of_pos_left _ h

lemma lev_prim_pos {t : ℕ × ℕ × ℕ} (h : 1 ≤ t.1) : 0 < lev (prim t) := by
  have h1 := (cont_mul_prim t).1
  have : 0 < (prim t).1 := Nat.pos_of_ne_zero (by intro h0; rw [h0] at h1; omega)
  unfold lev; omega

lemma crossN_zero {t u : ℕ × ℕ × ℕ} {n : ℕ} (ht : t ∈ posNC n) (hu : u ∈ posNC n) (h : crossN t u = (0, 0, 0)) :
    t = u := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨a', b', c'⟩ := u
  have p1 := pos_pos ht
  have p2 := pos_pos hu
  simp only [crossN, Prod.mk.injEq] at h
  obtain ⟨-, h2, h3⟩ := h
  refine HeptaFormula.Ico.prop_eq ht hu (u := a') (v := a) p2.1 p1.1 ?_ ?_ ?_
  · exact Nat.mul_comm _ _
  · simp only; zify; linarith
  · simp only; zify; linarith

/-- The zeros of a quadratic form among the triples of shell `n`. -/
lemma card_zeros (n : ℕ) {q : ℤ × ℤ × ℤ → ℤ} (hq : Cnt.Quad q) (h : ∃ e ∈ Cnt.edges, q e ≠ 0) :
    ((posNC n).filter (fun t => q (Cnt.toZ t) = 0)).card ≤ 5 * ((2 * n + 4 + 1) * 2) := by
  obtain ⟨e, he, h0⟩ := h
  have hsub : (posNC n).filter (fun t => q (Cnt.toZ t) = 0) ⊆ (Icc (2 * n) (2 * n + 4)).biUnion
      (fun M => (posNC n).filter (fun t => q (Cnt.toZ t) = 0 ∧ lev t = M)) := by
    intro t ht
    obtain ⟨h1, h2⟩ := mem_filter.mp ht
    exact mem_biUnion.mpr ⟨lev t, pos_lev h1, mem_filter.mpr ⟨h1, h2, rfl⟩⟩
  refine (card_le_card hsub).trans ((card_biUnion_le_card_mul _ _ ((2 * n + 4 + 1) * 2) ?_).trans ?_)
  · intro M hM
    have hM' := (mem_Icc.mp hM).2
    refine (Cnt.card_level_zero (s := M) _ ?_ hq he h0 ?_).trans (Nat.mul_le_mul_right _ (by omega))
    · intro t ht; exact (mem_filter.mp ht).2.2
    · intro t ht; exact (mem_filter.mp ht).2.1
  · rw [Nat.card_Icc]; exact Nat.mul_le_mul_right _ (by omega)

/-! ## Triples with a partner -/

open Classical in
/-- The triples of `T` with a partner in `W` of level at least their own. -/
noncomputable def RU (n : ℕ) (T W : Tet) : Finset (ℕ × ℕ × ℕ) := (posNC n).filter (fun t =>
  ∃ u ∈ posNC n, sameDir (lin3n T t) (lin3n W u) ∧ lev (prim t) ≤ lev (prim u))

open Classical in
/-- The triples of `T`, not on the special form, with a partner in `W` of level at most their own. -/
noncomputable def RD (n : ℕ) (T W : Tet) : Finset (ℕ × ℕ × ℕ) := (posNC n).filter (fun t =>
  specQ (eVec T) (Cnt.toZ t) ≠ 0 ∧ ∃ u ∈ posNC n, sameDir (lin3n T t) (lin3n W u) ∧ lev (prim u) ≤ lev (prim t))

/-- The divisors of the five levels. -/
def DV (n : ℕ) : Finset ℕ := (Icc (2 * n) (2 * n + 4)).biUnion Nat.divisors

lemma card_DV (n : ℕ) : (DV n).card ≤ 5 * tauMax (2 * n + 4) := by
  refine (card_biUnion_le_card_mul _ _ (tauMax (2 * n + 4)) ?_).trans ?_
  · intro M hM; exact tau_le (mem_Icc.mp hM).2
  · rw [Nat.card_Icc]; exact Nat.mul_le_mul_right _ (by omega)

lemma prim_mem_DV {n : ℕ} (hn : 1 ≤ n) {t : ℕ × ℕ × ℕ} (h : t ∈ posNC n) : lev (prim t) ∈ DV n := by
  have h1 := pos_lev h
  refine mem_biUnion.mpr ⟨lev t, h1, Nat.mem_divisors.mpr ⟨⟨cont t, ?_⟩, ?_⟩⟩
  · rw [← lev_prim t, mul_comm]
  · have := (mem_Icc.mp h1).1; omega

lemma DV_le {n s : ℕ} (h : s ∈ DV n) : s ≤ 2 * n + 4 := by
  obtain ⟨M, hM, hs⟩ := mem_biUnion.mp h
  have h1 := mem_Icc.mp hM
  exact (Nat.divisor_le hs).trans h1.2

/-- The bound for one ordered pair of cones. -/
def RB (n : ℕ) : ℕ := 5 * (5 * tauMax (2 * n + 4) * (5 * tauMax (2 * n + 4))) * NB (2 * n + 4)

/-- **The count of a pair.** -/
theorem card_RU {n : ℕ} (hn : 1 ≤ n) {T W : Tet} (hQ : okQ T W = true) : (RU n T W).card ≤ RB n := by
  classical
  obtain ⟨e, he, hq⟩ := List.any_eq_true.mp hQ
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hq
  obtain ⟨h0, hA⟩ := hq
  let G : ℕ × ℕ × ℕ → Finset (ℕ × ℕ × ℕ) := fun j => (posNC n).filter (fun t =>
    lev t = j.1 ∧ lev (prim t) = j.2.1 ∧ ((j.2.2 : ℕ) : ℤ) ∣ qF T W (Cnt.toZ (prim t)) ∧ j.2.1 ≤ j.2.2 ∧ 0 < j.2.2)
  have hsub : RU n T W ⊆ (Icc (2 * n) (2 * n + 4) ×ˢ (DV n ×ˢ DV n)).biUnion G := by
    intro t ht
    obtain ⟨h1, u, hu, hsd, hle⟩ := mem_filter.mp ht
    have pt := (pos_pos h1).1
    have pu := (pos_pos hu).1
    refine mem_biUnion.mpr ⟨(lev t, lev (prim t), lev (prim u)), ?_, ?_⟩
    · exact mem_product.mpr ⟨pos_lev h1, mem_product.mpr ⟨prim_mem_DV hn h1, prim_mem_DV hn hu⟩⟩
    · exact mem_filter.mpr ⟨h1, rfl, rfl, level_dvd pt pu hsd, hle, lev_prim_pos pu⟩
  refine (card_le_card hsub).trans ((card_biUnion_le_card_mul _ _ (NB (2 * n + 4)) ?_).trans ?_)
  · rintro ⟨M, s, s'⟩ hj
    have hs' : s' ≤ 2 * n + 4 := DV_le (mem_product.mp (mem_product.mp hj).2).2
    rcases (G (M, s, s')).eq_empty_or_nonempty with hE | ⟨t0, ht0⟩
    · rw [hE]; simp
    obtain ⟨-, -, -, -, hss, hs0⟩ := mem_filter.mp ht0
    simp only at hss hs0
    have hinj : (G (M, s, s')).card = ((G (M, s, s')).image prim).card := by
      refine (card_image_of_injOn ?_).symm
      intro t ht u hu htu
      obtain ⟨h1, h2, h3, -⟩ := mem_filter.mp ht
      obtain ⟨k1, k2, k3, -⟩ := mem_filter.mp hu
      simp only at h2 h3 k2 k3 htu
      have c1 := lev_prim t
      have c2 := lev_prim u
      have hpos := lev_prim_pos (pos_pos h1).1
      rw [h2, h3] at c1
      rw [k2, k3] at c2
      rw [h3] at hpos
      have hc : cont t = cont u := Nat.eq_of_mul_eq_mul_right hpos (c1.trans c2.symm)
      obtain ⟨a1, a2, a3⟩ := cont_mul_prim t
      obtain ⟨b1, b2, b3⟩ := cont_mul_prim u
      rw [hc, htu] at a1 a2 a3
      exact Prod.ext (a1.symm.trans b1) (Prod.ext (a2.symm.trans b2) (a3.symm.trans b3))
    rw [hinj]
    refine (Cnt.card_level_dvd (s := s) (m := s') (A := AQ) hs0 _ ?_ (quad_qF T W) he h0 hA ?_).trans
      (arith_NB hss hs0 hs')
    · intro t ht
      obtain ⟨t', ht', rfl⟩ := mem_image.mp ht
      exact (mem_filter.mp ht').2.2.1
    · intro t ht
      obtain ⟨t', ht', rfl⟩ := mem_image.mp ht
      exact (mem_filter.mp ht').2.2.2.1
  · refine Nat.mul_le_mul_right _ ?_
    rw [card_product, card_product, Nat.card_Icc]
    exact Nat.mul_le_mul (by omega) (Nat.mul_le_mul (card_DV n) (card_DV n))

/-- A triple with a partner of lower level is determined by the partner. -/
lemma card_RD (n : ℕ) (T W : Tet) : (RD n T W).card ≤ (RU n W T).card := by
  classical
  have hex : ∀ t ∈ RD n T W, ∃ u ∈ RU n W T, sameDir (lin3n T t) (lin3n W u) := by
    intro t ht
    obtain ⟨h1, -, u, hu, hsd, hle⟩ := mem_filter.mp ht
    exact ⟨u, mem_filter.mpr ⟨hu, t, h1, sd_symm hsd, hle⟩, hsd⟩
  choose! f hf1 hf2 using hex
  refine card_le_card_of_injOn f hf1 ?_
  intro t ht t' ht' hff
  by_contra hne
  obtain ⟨h1, hs, -⟩ := mem_filter.mp ht
  obtain ⟨h1', -, -⟩ := mem_filter.mp ht'
  have a := hf2 t ht
  have b := hf2 t' ht'
  rw [← hff] at b
  exact hs (spec_zero (sd_trans a (sd_symm b)) (fun h => hne (crossN_zero h1 h1' h)))

/-! ## The bad triples of a cone -/

open Classical in
/-- The bad triples of a cone. -/
noncomputable def Bad (n : ℕ) (T : Tet) : Finset (ℕ × ℕ × ℕ) :=
  axisG.toFinset.biUnion (fun g => (posNC n).filter (fun t => qF T (g.1, g.2, zvZero) (Cnt.toZ t) = 0)) ∪
  (posNC n).filter (fun t => specQ (eVec T) (Cnt.toZ t) = 0) ∪
  (CT.toFinset.filter (fun W => okQ T W = true)).biUnion (fun W => RU n T W) ∪
  (CT.toFinset.filter (fun W => okQ W T = true)).biUnion (fun W => RD n T W)

lemma card_CT : CT.toFinset.card = 48 := by rw [List.toFinset_card_of_nodup CT_nodup, CT_length]

lemma card_Bad {n : ℕ} (hn : 1 ≤ n) {T : Tet} (hT : T ∈ CT) :
    (Bad n T).card ≤ 13 * (5 * ((2 * n + 4 + 1) * 2)) + 96 * RB n := by
  classical
  have c1 : (axisG.toFinset.biUnion (fun g => (posNC n).filter
      (fun t => qF T (g.1, g.2, zvZero) (Cnt.toZ t) = 0))).card ≤ 12 * (5 * ((2 * n + 4 + 1) * 2)) := by
    rw [← card_axisG]
    refine card_biUnion_le_card_mul _ _ _ (fun g hg => card_zeros n (quad_qF _ _) ?_)
    have h := List.all_eq_true.mp (List.all_eq_true.mp cert_axis T hT) g (List.mem_toFinset.mp hg)
    obtain ⟨e, he, hq⟩ := List.any_eq_true.mp h
    simp only [Bool.and_eq_true, decide_eq_true_eq] at hq
    exact ⟨e, he, hq.1⟩
  have c2 : ((posNC n).filter (fun t => specQ (eVec T) (Cnt.toZ t) = 0)).card ≤ 5 * ((2 * n + 4 + 1) * 2) := by
    refine card_zeros n (quad_specQ _) ?_
    obtain ⟨e, he, hq⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_spec T hT)
    exact ⟨e, he, of_decide_eq_true hq⟩
  have hle : ∀ p : Tet → Prop, ∀ [DecidablePred p], (CT.toFinset.filter p).card ≤ 48 := fun p _ =>
    (card_le_card (filter_subset _ _)).trans card_CT.le
  have c3 : ((CT.toFinset.filter (fun W => okQ T W = true)).biUnion (fun W => RU n T W)).card ≤ 48 * RB n :=
    (card_biUnion_le_card_mul _ _ (RB n) (fun W hW => card_RU hn (mem_filter.mp hW).2)).trans
      (Nat.mul_le_mul_right _ (hle _))
  have c4 : ((CT.toFinset.filter (fun W => okQ W T = true)).biUnion (fun W => RD n T W)).card ≤ 48 * RB n :=
    (card_biUnion_le_card_mul _ _ (RB n) (fun W hW => (card_RD n T W).trans (card_RU hn (mem_filter.mp hW).2))).trans
      (Nat.mul_le_mul_right _ (hle _))
  unfold Bad
  have u1 := card_union_le (axisG.toFinset.biUnion (fun g => (posNC n).filter
      (fun t => qF T (g.1, g.2, zvZero) (Cnt.toZ t) = 0))) ((posNC n).filter (fun t => specQ (eVec T) (Cnt.toZ t) = 0))
  refine (card_union_le _ _).trans ?_
  refine (Nat.add_le_add (card_union_le _ _) c4).trans ?_
  omega

/-- Two different triples of middle cones in one class: the first is bad. -/
lemma bad_of_pair {n : ℕ} {T W : Tet} (hT : T ∈ CT) (hW : W ∈ CT) {t u : ℕ × ℕ × ℕ} (ht : t ∈ posNC n)
    (hu : u ∈ posNC n) (hne : (T, t) ≠ (W, u)) (h : sameDir (lin3n T t) (lin3n W u)) : t ∈ Bad n T := by
  classical
  unfold Bad
  by_cases hs : specQ (eVec T) (Cnt.toZ t) = 0
  · exact mem_union_left _ (mem_union_left _ (mem_union_right _ (mem_filter.mpr ⟨ht, hs⟩)))
  by_cases hTW : T = W
  · subst hTW
    exact absurd (spec_zero h (fun h0 => hne (by rw [crossN_zero ht hu h0]))) hs
  have k1 := List.all_eq_true.mp (List.all_eq_true.mp cert_pair T hT) W hW
  have k2 := List.all_eq_true.mp (List.all_eq_true.mp cert_pair W hW) T hT
  simp only [Bool.or_eq_true, decide_eq_true_eq] at k1 k2
  have k1' : okQ T W = true := (k1.resolve_right (fun ho => opp_no ho t u h)).resolve_left hTW
  have k2' : okQ W T = true :=
    (k2.resolve_right (fun ho => opp_no ho u t (sd_symm h))).resolve_left (fun h => hTW h.symm)
  rcases le_total (lev (prim t)) (lev (prim u)) with hl | hl
  · exact mem_union_left _ (mem_union_right _ (mem_biUnion.mpr
      ⟨W, mem_filter.mpr ⟨List.mem_toFinset.mpr hW, k1'⟩, mem_filter.mpr ⟨ht, u, hu, h, hl⟩⟩))
  · exact mem_union_right _ (mem_biUnion.mpr
      ⟨W, mem_filter.mpr ⟨List.mem_toFinset.mpr hW, k2'⟩, mem_filter.mpr ⟨ht, hs, u, hu, h, hl⟩⟩)

/-- A triple in the class of a point of an axis cone is bad. -/
lemma bad_of_axis {n : ℕ} {T : Tet} {g : ZV × ZV} (hg : g ∈ axisG) {t : ℕ × ℕ × ℕ} (ht : t ∈ posNC n) {p q : ℕ}
    (hp : 1 ≤ p) (h : sameDir (lin3n T t) (Dod.comb g (p, q))) : t ∈ Bad n T := by
  classical
  unfold Bad
  exact mem_union_left _ (mem_union_left _ (mem_union_left _ (mem_biUnion.mpr
    ⟨g, List.mem_toFinset.mpr hg, mem_filter.mpr ⟨ht, axis_zero hp h⟩⟩)))

/-! ## The bound of `X(n)` -/

/-- The listed triples of the 48 middle cones. -/
def IT (n : ℕ) : Finset (Tet × ℕ × ℕ × ℕ) :=
  fullG.toFinset ×ˢ posNC n ∪ halfG.toFinset ×ˢ (posNC n \ mirNC n)

lemma IT_mem {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (h : x ∈ IT n) : x.1 ∈ CT ∧ x.2 ∈ posNC n := by
  rcases mem_union.mp h with h | h
  · exact ⟨List.mem_append_left _ (List.mem_toFinset.mp (mem_product.mp h).1), (mem_product.mp h).2⟩
  · exact ⟨List.mem_append_right _ (List.mem_toFinset.mp (mem_product.mp h).1),
      (mem_sdiff.mp (mem_product.mp h).2).1⟩

lemma IT_covL {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (h : x ∈ IT n) : lin3n x.1 x.2 ∈ covL n := by
  simp only [covL, List.mem_append, List.mem_flatMap, List.mem_map, Finset.mem_toList]
  rcases mem_union.mp h with h | h
  · exact Or.inl (Or.inr ⟨x.1, List.mem_toFinset.mp (mem_product.mp h).1, x.2, (mem_product.mp h).2, rfl⟩)
  · exact Or.inr ⟨x.1, List.mem_toFinset.mp (mem_product.mp h).1, x.2, (mem_product.mp h).2, rfl⟩

lemma card_IT (n : ℕ) : (IT n).card = fullG.length * (posNC n).card + halfG.length * (posNC n \ mirNC n).card := by
  have hnd := List.nodup_append.mp CT_nodup
  unfold IT
  rw [card_union_of_disjoint, card_product, card_product, List.toFinset_card_of_nodup hnd.1,
    List.toFinset_card_of_nodup hnd.2.1]
  rw [Finset.disjoint_left]
  intro x h1 h2
  exact hnd.2.2 _ (List.mem_toFinset.mp (mem_product.mp h1).1) _ (List.mem_toFinset.mp (mem_product.mp h2).1) rfl

/-- The list less the axis pairs and the triples is short. -/
lemma covL_length_le (n : ℕ) : (covL n).length ≤ 12 * psi n + 18 + 60 * (wallSec n).card + (IT n).card := by
  obtain ⟨l1, l2, l3, l4, l5, -, -⟩ := lens
  rw [card_IT]
  unfold covL
  simp only [List.length_append]
  rw [len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]),
    len_fm _ _ _ (fun g => by rw [List.length_map, Finset.length_toList]), l1, l2, l3, l4, l5, card_sector_psi]
  have : ((wallSec n).erase (1, 1)).card ≤ (wallSec n).card := Finset.card_erase_le
  omega

/-- The keys of the good triples and of the axis cones are different. -/
lemma classes_ge {n : ℕ} (hn : 1 ≤ n) :
    12 * psi n + (IT n).card ≤ classes n + 48 * (13 * (5 * ((2 * n + 4 + 1) * 2)) + 96 * RB n) := by
  classical
  set Gd := (IT n).filter (fun x => x.2 ∉ Bad n x.1) with hGd
  set Bd := (IT n).filter (fun x => ¬ x.2 ∉ Bad n x.1) with hBd
  have hsplit : Gd.card + Bd.card = (IT n).card := card_filter_add_card_filter_not _
  have hBdc : Bd.card ≤ 48 * (13 * (5 * ((2 * n + 4 + 1) * 2)) + 96 * RB n) := by
    have hsub : Bd ⊆ CT.toFinset.biUnion (fun T => (Bad n T).image (fun t => (T, t))) := by
      rintro ⟨T, t⟩ hx
      have h1 := (mem_filter.mp hx).1
      have h2 : t ∈ Bad n T := not_not.mp (mem_filter.mp hx).2
      have h3 : T ∈ CT.toFinset := List.mem_toFinset.mpr (IT_mem h1).1
      have h4 : (T, t) ∈ (Bad n T).image (fun t => (T, t)) := mem_image_of_mem _ h2
      generalize CT.toFinset = S at h3 ⊢
      exact mem_biUnion.mpr ⟨T, h3, h4⟩
    exact ((card_le_card hsub).trans (card_biUnion_le_card_mul _ _ _ (fun T hT =>
      card_image_le.trans (card_Bad hn (List.mem_toFinset.mp hT))))).trans (Nat.mul_le_mul_right _ card_CT.le)
  have hne : ∀ x ∈ IT n, lin3n x.1 x.2 ≠ zvZero := fun x hx => covL_ne (IT_covL hx)
  have hinj : Set.InjOn (fun x : Tet × ℕ × ℕ × ℕ => dirKey (lin3n x.1 x.2)) Gd := by
    intro x hx y hy hxy
    obtain ⟨h1, h2⟩ := mem_filter.mp (mem_coe.mp hx)
    obtain ⟨k1, -⟩ := mem_filter.mp (mem_coe.mp hy)
    by_contra hcon
    exact h2 (bad_of_pair (IT_mem h1).1 (IT_mem k1).1 (IT_mem h1).2 (IT_mem k1).2 hcon
      ((dirKey_eq_iff (hne x h1) (hne y k1)).mp hxy))
  have hdis : Disjoint (axKeys n) (Gd.image (fun x => dirKey (lin3n x.1 x.2))) := by
    rw [Finset.disjoint_left]
    intro k hk hk2
    obtain ⟨⟨g, p, q⟩, hz, rfl⟩ := mem_image.mp hk
    obtain ⟨hg, hs⟩ := mem_product.mp hz
    have hg' := List.mem_toFinset.mp hg
    obtain ⟨hp, hq, -, -⟩ := (mem_sector _ _ (presO_le n) p q).mp hs
    obtain ⟨x, hx, he⟩ := mem_image.mp hk2
    obtain ⟨h1, h2⟩ := mem_filter.mp hx
    have hy := comb_ne (List.all_eq_true.mp cert_nz_ax g hg') hp hq
    exact h2 (bad_of_axis hg' (IT_mem h1).2 hp ((dirKey_eq_iff (hne x h1) hy).mp he))
  have hsub : axKeys n ∪ Gd.image (fun x => dirKey (lin3n x.1 x.2)) ⊆ ((covL n).map dirKey).toFinset := by
    intro k hk
    rw [List.mem_toFinset, List.mem_map]
    rcases mem_union.mp hk with hk | hk
    · obtain ⟨⟨g, pq⟩, hz, rfl⟩ := mem_image.mp hk
      obtain ⟨hg, hs⟩ := mem_product.mp hz
      refine ⟨Dod.comb g pq, ?_, rfl⟩
      simp only [covL, List.mem_append, List.mem_flatMap, List.mem_map, Finset.mem_toList]
      exact Or.inl (Or.inl (Or.inl (Or.inl (Or.inl (Or.inl ⟨g, List.mem_toFinset.mp hg, pq, hs, rfl⟩)))))
    · obtain ⟨x, hx, rfl⟩ := mem_image.mp hk
      exact ⟨_, IT_covL (mem_filter.mp hx).1, rfl⟩
  have hc := card_le_card hsub
  rw [card_union_of_disjoint hdis, card_axKeys, card_image_of_injOn hinj] at hc
  change _ ≤ classes n at hc
  omega

/-- **The bound of `X(n)`**, from the largest number of divisors. -/
theorem X_le {n : ℕ} (hn : 1 ≤ n) :
    X n ≤ 18 + 60 * (6 * n + 1) + 48 * (13 * (5 * ((2 * n + 4 + 1) * 2)) + 96 * RB n) := by
  have h1 := covL_length_le n
  have h2 := classes_ge hn
  have h3 := card_wallSec hn
  unfold X
  omega

end DodAngles

#print axioms DodAngles.card_RU
#print axioms DodAngles.X_le
