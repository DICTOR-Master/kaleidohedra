import DodAngles.GDLcount

/-! # GoldenDecomp, upper bound, G1: the size of a class

* `IT_edot`: a listed triple is off the special plane of its cone (`e · t ≠ 0`);
* `fiber`: then a ray of the same cone (any integer triple) in its class is proportional (the argument of `one_cone`);
* `wall_inj`: two rays of one wall (or axis cone) in one class are equal;
* **`count_le`**: every class of `covL n` has at most 330 members.

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

/-- The special-plane shapes of the 36 full cones and of the 12 half cones. -/
def eFull (e : ℤ × ℤ × ℤ) : Bool :=
  (decide (0 < e.1) && decide (0 < e.2.1) && decide (0 < e.2.2)) ||
  (decide (e.1 < 0) && decide (e.2.1 < 0) && decide (e.2.2 < 0)) ||
  (decide (e.1 = 0) && decide (e.2.1 = 0) && decide (e.2.2 ≠ 0)) ||
  (decide (e.1 = 0) && decide (e.2.2 = 0) && decide (e.2.1 ≠ 0))

def eHalf (e : ℤ × ℤ × ℤ) : Bool := decide (e.2.1 = 0) && decide (e.1 + e.2.2 = 0) && decide (e.1 ≠ 0)

lemma cert_eFull : fullG.all (fun T => eFull (eVec T)) = true := by decide +kernel
lemma cert_eHalf : halfG.all (fun T => eHalf (eVec T)) = true := by decide +kernel

def edot (e : ℤ × ℤ × ℤ) (t : ℕ × ℕ × ℕ) : ℤ := t.1 * e.1 + t.2.1 * e.2.1 + t.2.2 * e.2.2

lemma edot_full {T : Tet} (hT : T ∈ fullG) {t : ℕ × ℕ × ℕ} (h1 : 1 ≤ t.1) (h2 : 1 ≤ t.2.1) (h3 : 1 ≤ t.2.2) :
    edot (eVec T) t ≠ 0 := by
  have hc := List.all_eq_true.mp cert_eFull T hT
  generalize eVec T = e at hc ⊢
  obtain ⟨e1, e2, e3⟩ := e
  obtain ⟨a, b, c⟩ := t
  simp only [eFull, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hc
  simp only at h1 h2 h3
  unfold edot
  simp only
  have ha : (1 : ℤ) ≤ a := by exact_mod_cast h1
  have hb : (1 : ℤ) ≤ b := by exact_mod_cast h2
  have hc' : (1 : ℤ) ≤ c := by exact_mod_cast h3
  rcases hc with ((⟨⟨x, y⟩, z⟩ | ⟨⟨x, y⟩, z⟩) | ⟨⟨x, y⟩, z⟩) | ⟨⟨x, y⟩, z⟩
  · nlinarith
  · nlinarith
  · subst x y; intro h; apply z; nlinarith
  · subst x y; intro h; apply z; nlinarith

lemma edot_half {T : Tet} (hT : T ∈ halfG) {t : ℕ × ℕ × ℕ} (hm : t.1 ≠ t.2.2) : edot (eVec T) t ≠ 0 := by
  have hc := List.all_eq_true.mp cert_eHalf T hT
  generalize eVec T = e at hc ⊢
  obtain ⟨e1, e2, e3⟩ := e
  obtain ⟨a, b, c⟩ := t
  simp only [eHalf, Bool.and_eq_true, decide_eq_true_eq] at hc
  simp only at hm
  obtain ⟨⟨h2, h13⟩, h1⟩ := hc
  unfold edot
  simp only
  subst h2
  have e3 : e3 = -e1 := by linarith
  subst e3
  intro h
  have : ((a : ℤ) - c) * e1 = 0 := by linarith
  rcases mul_eq_zero.mp this with h' | h'
  · exact hm (by omega)
  · exact h1 h'

lemma IT_edot {n : ℕ} {x : Tet × ℕ × ℕ × ℕ} (hx : x ∈ IT n) : edot (eVec x.1) x.2 ≠ 0 := by
  unfold IT at hx
  rcases mem_union.mp hx with h | h
  · obtain ⟨hT, ht⟩ := mem_product.mp h
    obtain ⟨h1, h2, h3, -⟩ := mem_posNC_mk.mp (by simpa using ht)
    exact edot_full (List.mem_toFinset.mp hT) h1 h2 h3
  · obtain ⟨hT, ht⟩ := mem_product.mp h
    obtain ⟨ht1, ht2⟩ := mem_sdiff.mp ht
    refine edot_half (List.mem_toFinset.mp hT) (fun he => ht2 ?_)
    exact mem_filter.mpr ⟨ht1, he⟩

/-- `t × x` for a natural and an integer triple. -/
def crossZ (t : ℕ × ℕ × ℕ) (x : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ :=
  ((t.2.1 : ℤ) * x.2.2 - t.2.2 * x.2.1, (t.2.2 : ℤ) * x.1 - t.1 * x.2.2, (t.1 : ℤ) * x.2.1 - t.2.1 * x.1)

set_option maxRecDepth 20000 in
lemma dot_cross_linz (T : Tet) (t : ℕ × ℕ × ℕ) (x : ℤ × ℤ × ℤ) :
    zvDot (zvCross (lin3n T t) (linz T x.1 x.2.1 x.2.2)) dA =
      (((crossZ t x).1 * (sA T.2.1 T.2.2).1 + (crossZ t x).2.1 * (sA T.2.2 T.1).1 +
          (crossZ t x).2.2 * (sA T.1 T.2.1).1),
        ((crossZ t x).1 * (sA T.2.1 T.2.2).2 + (crossZ t x).2.1 * (sA T.2.2 T.1).2 +
          (crossZ t x).2.2 * (sA T.1 T.2.1).2)) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨x1, y1, z1⟩ := t
  obtain ⟨x2, y2, z2⟩ := x
  unfold sA
  generalize hA : dA = A
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
  simp only [sA, crossZ, lin3n, lin, linz, zvDot, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  constructor <;> ring

/-- **The fibre of a listed ray.** A ray of the same cone (any integer triple) whose point is parallel to it is
proportional to it. -/
theorem fiber {T : Tet} {t : ℕ × ℕ × ℕ} (ht : edot (eVec T) t ≠ 0) (x : ℤ × ℤ × ℤ)
    (h : zvCross (lin3n T t) (linz T x.1 x.2.1 x.2.2) = zvZero) : crossZ t x = (0, 0, 0) := by
  have hd := dot_cross_linz T t x
  rw [h] at hd
  have h0 : zvDot zvZero dA = ((0 : ℤ), (0 : ℤ)) := by
    generalize dA = A
    obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
    simp [zvDot, zvZero, zpAdd, zpMul]
  rw [h0, Prod.mk.injEq] at hd
  obtain ⟨ha, hb⟩ := hd
  by_contra hw
  apply ht
  rcases hE : crossZ t x with ⟨w1, w2, w3⟩
  rw [hE] at hw ha hb
  simp only at ha hb
  have htw : (t.1 : ℤ) * w1 + t.2.1 * w2 + t.2.2 * w3 = 0 := by
    simp only [crossZ, Prod.mk.injEq] at hE
    rw [← hE.1, ← hE.2.1, ← hE.2.2]; ring
  have := dot_e_zero (sA T.2.1 T.2.2).1 (sA T.2.2 T.1).1 (sA T.1 T.2.1).1 (sA T.2.1 T.2.2).2 (sA T.2.2 T.1).2
    (sA T.1 T.2.1).2 w1 w2 w3 (t.1 : ℤ) t.2.1 t.2.2 ha.symm hb.symm htw hw
  simp only [edot, eVec]
  linarith

/-- Two proportional triples of one level are equal. -/
lemma prop_eq {t t' : ℕ × ℕ × ℕ} (hc : crossN t t' = (0, 0, 0)) (hl : lev t = lev t') (hp : 0 < lev t) : t = t' := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨a', b', c'⟩ := t'
  simp only [crossN, Prod.mk.injEq] at hc
  obtain ⟨h1, h2, h3⟩ := hc
  simp only [lev] at hl hp
  have hl' : (a : ℤ) + b + c = a' + b' + c' := by exact_mod_cast hl
  have hp' : (0 : ℤ) < a + b + c := by exact_mod_cast hp
  have ea : (a : ℤ) = a' := by
    have : ((a : ℤ) - a') * (a + b + c) = 0 := by linear_combination a * hl' + h3 - h2
    exact sub_eq_zero.mp ((mul_eq_zero.mp this).resolve_right hp'.ne')
  have eb : (b : ℤ) = b' := by
    have : ((b : ℤ) - b') * (a + b + c) = 0 := by linear_combination b * hl' - h3 + h1
    exact sub_eq_zero.mp ((mul_eq_zero.mp this).resolve_right hp'.ne')
  have ec : (c : ℤ) = c' := by
    have : ((c : ℤ) - c') * (a + b + c) = 0 := by linear_combination c * hl' + h2 - h1
    exact sub_eq_zero.mp ((mul_eq_zero.mp this).resolve_right hp'.ne')
  simp only [Prod.mk.injEq]
  exact ⟨by exact_mod_cast ea, by exact_mod_cast eb, by exact_mod_cast ec⟩

lemma crossN_of_Z {t t' : ℕ × ℕ × ℕ} (h : crossZ t ((t'.1 : ℤ), (t'.2.1 : ℤ), (t'.2.2 : ℤ)) = (0, 0, 0)) :
    crossN t t' = (0, 0, 0) := by
  simpa [crossZ, crossN] using h

lemma lin_ne {T : Tet} {t : ℕ × ℕ × ℕ} (ht : edot (eVec T) t ≠ 0) : lin3n T t ≠ zvZero := by
  intro h0
  have z : ∀ x : ℤ × ℤ × ℤ, crossZ t x = (0, 0, 0) := fun x => fiber ht x (by
    rw [h0]; generalize linz T x.1 x.2.1 x.2.2 = V
    obtain ⟨⟨a, b⟩, ⟨c, d⟩, ⟨e, f⟩⟩ := V
    simp [zvCross, zvZero, zpSub, zpMul])
  have z1 := z (1, 0, 0)
  have z2 := z (0, 1, 0)
  simp only [crossZ, Prod.mk.injEq] at z1 z2
  apply ht
  simp only [edot]
  have : (t.1 : ℤ) = 0 := by linarith [z2.2.2]
  have : (t.2.1 : ℤ) = 0 := by linarith [z1.2.2]
  have : (t.2.2 : ℤ) = 0 := by linarith [z1.2.1]
  simp_all

/-- Two listed triples of one cone in one class are proportional. -/
theorem same_tet {T : Tet} {t t' : ℕ × ℕ × ℕ} (ht : edot (eVec T) t ≠ 0) (ht' : edot (eVec T) t' ≠ 0)
    (hk : dirKey (lin3n T t) = dirKey (lin3n T t')) : crossN t t' = (0, 0, 0) := by
  have hs := (dirKey_eq_iff (lin_ne ht) (lin_ne ht')).mp hk
  exact crossN_of_Z (fiber ht _ hs.1)

/-- **One class, one cone: at most five listed triples.** -/
lemma card_tet_le (n : ℕ) (T : Tet) (S : Finset (ℕ × ℕ × ℕ)) (hS : ∀ t ∈ S, edot (eVec T) t ≠ 0 ∧ t ∈ posNC n)
    (k : List ℕ) : (S.filter (fun t => dirKey (lin3n T t) = k)).card ≤ 5 := by
  have hmap : ∀ t ∈ S.filter (fun t => dirKey (lin3n T t) = k), lev t ∈ Icc (2 * n) (2 * n + 4) :=
    fun t ht => pos_lev (hS t (mem_filter.mp ht).1).2
  have hinj : Set.InjOn lev (S.filter (fun t => dirKey (lin3n T t) = k) : Set (ℕ × ℕ × ℕ)) := by
    intro t ht t' ht' hl
    obtain ⟨h1, hk⟩ := mem_filter.mp (mem_coe.mp ht)
    obtain ⟨h1', hk'⟩ := mem_filter.mp (mem_coe.mp ht')
    have hc := same_tet (hS t h1).1 (hS t' h1').1 (hk.trans hk'.symm)
    obtain ⟨p1, p2, p3, -⟩ := mem_posNC_mk.mp (by simpa using (hS t h1).2)
    exact prop_eq hc hl (by unfold lev; omega)
  have := card_le_card_of_injOn lev hmap hinj
  simp only [Nat.card_Icc] at this
  omega

/-! ## Walls -/

lemma comb_cross (g : ZV × ZV) (p q p' q' : ℕ) :
    zvCross (Dod.comb g (p, q)) (Dod.comb g (p', q')) = zvZsmul ((p : ℤ) * q' - q * p') (zvCross g.1 g.2) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩⟩ := g
  simp only [Dod.comb, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma zsmul_zero {k : ℤ} {V : ZV} (hV : V ≠ zvZero) (h : zvZsmul k V = zvZero) : k = 0 := by
  obtain ⟨⟨a, b⟩, ⟨c, d⟩, ⟨e, f⟩⟩ := V
  simp only [zvZsmul, zpZsmul, zvZero, Prod.mk.injEq, mul_eq_zero] at h hV
  by_contra hk
  apply hV
  simp only [hk, false_or] at h
  obtain ⟨⟨rfl, rfl⟩, ⟨rfl, rfl⟩, rfl, rfl⟩ := h
  rfl

lemma cross_zero_left (V : ZV) : zvCross zvZero V = zvZero := by
  obtain ⟨⟨a, b⟩, ⟨c, d⟩, ⟨e, f⟩⟩ := V
  simp [zvCross, zvZero, zpSub, zpMul]

lemma comb_ne {g : ZV × ZV} (hg : zvCross g.1 g.2 ≠ zvZero) {p q : ℕ} (hq : 1 ≤ q) : Dod.comb g (p, q) ≠ zvZero := by
  intro h
  have := comb_cross g p q 1 0
  rw [h, cross_zero_left] at this
  have := zsmul_zero hg this.symm
  push_cast at this
  omega

/-- **Two rays of one wall in one class are equal.** -/
theorem wall_inj {g : ZV × ZV} (hg : zvCross g.1 g.2 ≠ zvZero) {p q p' q' : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q)
    (hc : Nat.Coprime p q) (hp' : 1 ≤ p') (hq' : 1 ≤ q') (hc' : Nat.Coprime p' q')
    (hk : dirKey (Dod.comb g (p, q)) = dirKey (Dod.comb g (p', q'))) : (p, q) = (p', q') := by
  have hs := (dirKey_eq_iff (comb_ne hg hq) (comb_ne hg hq')).mp hk
  have hs1 := hs.1
  rw [comb_cross] at hs1
  have h0 := zsmul_zero hg hs1
  have e : p * q' = q * p' := by
    have : (p : ℤ) * q' = q * p' := by linarith
    exact_mod_cast this
  have d1 : p ∣ p' := (Nat.Coprime.dvd_of_dvd_mul_left hc ⟨q', by rw [← e]⟩)
  have d2 : p' ∣ p := (Nat.Coprime.dvd_of_dvd_mul_left hc' ⟨q, by rw [mul_comm p' q, ← e]; ring⟩)
  have hpp := Nat.dvd_antisymm d1 d2
  subst hpp
  have : q = q' := by
    have := Nat.eq_of_mul_eq_mul_left (by omega : 0 < p) (show p * q = p * q' by linarith)
    exact this
  rw [this]

def wallsAll : List (ZV × ZV) := axisG ++ regG ++ midG

lemma cert_walls : wallsAll.all (fun g => !decide (zvCross g.1 g.2 = zvZero)) = true := by decide +kernel

lemma wall_cross_ne {g : ZV × ZV} (hg : g ∈ wallsAll) : zvCross g.1 g.2 ≠ zvZero := by
  have := List.all_eq_true.mp cert_walls g hg
  simpa using this

/-! ## The count of a class -/

lemma count_fm_le {α : Type} (L : List α) (f : α → List ZV) (k : List ℕ) (c : ℕ)
    (h : ∀ g ∈ L, ((((f g).map dirKey : List (List ℕ))) : Multiset (List ℕ)).count k ≤ c) :
    ((((L.flatMap f).map dirKey : List (List ℕ))) : Multiset (List ℕ)).count k ≤ L.length * c := by
  induction L with
  | nil => simp
  | cons a l ih =>
    rw [List.flatMap_cons, List.map_append, ← Multiset.coe_add, Multiset.count_add, List.length_cons]
    have h1 := h a List.mem_cons_self
    have h2 := ih (fun g hg => h g (List.mem_cons_of_mem _ hg))
    nlinarith

lemma count_fin {β : Type} (S : Finset β) (F : β → ZV) (k : List ℕ) :
    ((((S.toList.map F).map dirKey : List (List ℕ))) : Multiset (List ℕ)).count k =
      (S.filter (fun x => dirKey (F x) = k)).card := by
  rw [List.map_map, ← Multiset.map_coe, Finset.coe_toList, Multiset.count_map, Finset.card_def, Finset.filter_val]
  congr 1
  exact Multiset.filter_congr (fun x _ => eq_comm)

lemma count_wall_le {g : ZV × ZV} (hg : g ∈ wallsAll) (S : Finset (ℕ × ℕ))
    (hS : ∀ x ∈ S, 1 ≤ x.1 ∧ 1 ≤ x.2 ∧ Nat.Coprime x.1 x.2) (k : List ℕ) :
    ((((S.toList.map (Dod.comb g)).map dirKey : List (List ℕ))) : Multiset (List ℕ)).count k ≤ 1 := by
  rw [count_fin]
  refine card_le_one.mpr (fun x hx y hy => ?_)
  obtain ⟨hx1, hxk⟩ := mem_filter.mp hx
  obtain ⟨hy1, hyk⟩ := mem_filter.mp hy
  obtain ⟨a1, a2, a3⟩ := hS x hx1
  obtain ⟨b1, b2, b3⟩ := hS y hy1
  have := wall_inj (wall_cross_ne hg) a1 a2 a3 b1 b2 b3 (by rw [hxk, hyk])
  exact this

lemma sector_facts {B : ℕ} {P : ℕ → Prop} [DecidablePred P] {x : ℕ × ℕ} (h : x ∈ HeptaFormula.sector B P) :
    1 ≤ x.1 ∧ 1 ≤ x.2 ∧ Nat.Coprime x.1 x.2 := by
  obtain ⟨p, q⟩ := x
  obtain ⟨-, -, h1, h2, h3, -⟩ := (mem_sector_iff B P p q).mp h
  exact ⟨h1, h2, h3⟩

lemma len_axisG : axisG.length = 12 := by decide
lemma len_regG : regG.length = 54 := by decide
lemma len_midG : midG.length = 6 := by decide
lemma len_fullG : fullG.length = 36 := by decide
lemma len_halfG : halfG.length = 12 := by decide
lemma len_bdG : bdG.length = 6 := by decide
lemma len_edgeG : edgeG.length = 12 := by decide

lemma count_le_length (L : List ZV) (k : List ℕ) :
    (((L.map dirKey : List (List ℕ))) : Multiset (List ℕ)).count k ≤ L.length := by
  exact (Multiset.count_le_card _ _).trans (by simp)

/-- **Every class has at most 330 listed members.** -/
theorem count_le (n : ℕ) (k : List ℕ) : (keysM n).count k ≤ 330 := by
  unfold keysM covL
  simp only [List.map_append, ← Multiset.coe_add, Multiset.count_add]
  have h1 := count_fm_le axisG (fun g => (sector (2 * n + 3) (presO n)).toList.map (Dod.comb g)) k 1
    (fun g hg => count_wall_le (List.mem_append_left _ (List.mem_append_left _ hg)) _ (fun x hx => sector_facts hx) k)
  have h2 := count_le_length bdG k
  have h3 := count_le_length edgeG k
  have h4 := count_fm_le regG (fun g => (wallSec n).toList.map (Dod.comb g)) k 1
    (fun g hg => count_wall_le (List.mem_append_left _ (List.mem_append_right _ hg)) _
      (fun x hx => sector_facts (show x ∈ sector (2 * n + 3) (wallPres n) from hx)) k)
  have h5 := count_fm_le midG (fun g => ((wallSec n).erase (1, 1)).toList.map (Dod.comb g)) k 1
    (fun g hg => count_wall_le (List.mem_append_right _ hg) _
      (fun x hx => sector_facts (show x ∈ sector (2 * n + 3) (wallPres n) from mem_of_mem_erase hx)) k)
  have h6 := count_fm_le fullG (fun T => (posNC n).toList.map (lin3n T)) k 5 (fun T hT => by
    rw [count_fin]
    exact card_tet_le n T _ (fun t ht => by
      obtain ⟨a1, a2, a3, -⟩ := mem_posNC_mk.mp (by simpa using ht)
      exact ⟨edot_full hT a1 a2 a3, ht⟩) k)
  have h7 := count_fm_le halfG (fun T => (posNC n \ mirNC n).toList.map (lin3n T)) k 5 (fun T hT => by
    rw [count_fin]
    exact card_tet_le n T _ (fun t ht => by
      obtain ⟨ht1, ht2⟩ := mem_sdiff.mp ht
      exact ⟨edot_half hT (fun he => ht2 (mem_filter.mpr ⟨ht1, he⟩)), ht1⟩) k)
  rw [len_axisG] at h1
  rw [len_bdG] at h2
  rw [len_edgeG] at h3
  rw [len_regG] at h4
  rw [len_midG] at h5
  rw [len_fullG] at h6
  rw [len_halfG] at h7
  omega

end DodAngles.GDec
