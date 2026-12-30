module

public import DodAngles.OneCone

@[expose] public section

/-!
# Lemma 3 of the paper: the axis cones

The 12 cones of the dodecahedron body with a corner on the axis (`axBody`: `A` or `-A`; their projected corner is 0,
`axBody_eq_filter`) hold, at whole shell `n ≥ 1`, nodes off the axis in exactly `12 Ψ(n) + 6` classes (`axis_count`):
`Ψ(n)` reduced pairs in the open sector of each cone, no class shared between two cones, and the six mirror classes.

Finite facts, checked by the kernel: in each axis cone the two projected corners are independent (`same`); for two
different axis cones either a line through the axis separates their open sectors (`sepP`), or the cones have the same
sector and the ratio of their corner multipliers is irrational (`irr`: a 2 × 2 integer determinant is not 0); each
mirror direction is separated from, or independent of, the open sector of each cone (`bdC`); the six mirror directions
are pairwise different classes.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

/-! ## Finite facts -/

def zNN (x : ZP) : Bool := zpPos x || decide (x = (0, 0))
def zNP (x : ZP) : Bool := zpPos (zpNeg x) || decide (x = (0, 0))
def cands (L : List ZV) : List ZV := L.flatMap (fun U => [zvCross dA U, zvCross U dA])

/-- A vector `w` with `w · X > 0` on the open sector of `g` and `w · Y ≤ 0` on the closed sector of `g2`. -/
def sepP (g g2 : ZV × ZV) : Bool := (cands [g.1, g.2, g2.1, g2.2]).any (fun w =>
  zNN (zvDot g.1 w) && zNN (zvDot g.2 w) && (zpPos (zvDot g.1 w) || zpPos (zvDot g.2 w)) &&
    zNP (zvDot g2.1 w) && zNP (zvDot g2.2 w))

def det2 (x y : ZP) : ℤ := x.1 * y.2 - x.2 * y.1

/-- Same sector, irrational ratio of the corner multipliers. -/
def irr (g g2 : ZV × ZV) : Bool :=
  (decide (sA g.1 g2.1 = (0, 0)) && decide (sA g.2 g2.2 = (0, 0)) && decide (det2 (sA g.1 g2.2) (sA g.2 g2.1) ≠ 0)) ||
  (decide (sA g.1 g2.2 = (0, 0)) && decide (sA g.2 g2.1 = (0, 0)) && decide (det2 (sA g.1 g2.1) (sA g.2 g2.2) ≠ 0))

/-- The two corners are independent. -/
def same (g : ZV × ZV) : Bool :=
  decide (sA g.1 g.1 = (0, 0)) && decide (sA g.2 g.2 = (0, 0)) && decide (sA g.1 g.2 ≠ (0, 0))

/-- A mirror direction and the open sector of a cone share no class. -/
def bdC (b : ZV) (g : ZV × ZV) : Bool :=
  decide (det2 (sA b g.1) (sA b g.2) ≠ 0) || (decide (sA b g.1 = (0, 0)) && decide (sA b g.2 ≠ (0, 0))) ||
  (decide (sA b g.2 = (0, 0)) && decide (sA b g.1 ≠ (0, 0))) ||
  (cands [b, g.1, g.2]).any (fun w => (zpPos (zvDot b w) && zNP (zvDot g.1 w) && zNP (zvDot g.2 w)) ||
     (zNP (zvDot b w) && zNN (zvDot g.1 w) && zNN (zvDot g.2 w) && (zpPos (zvDot g.1 w) || zpPos (zvDot g.2 w))))

lemma cert_same : axisG.all same = true := by decide +kernel
lemma cert_pairs : axisG.all (fun g => axisG.all (fun g2 =>
    decide (g2 = g) || sepP g g2 || sepP g2 g || irr g g2)) = true := by decide +kernel
lemma cert_bd : bdG.all (fun b => axisG.all (bdC b)) = true := by decide +kernel
lemma cert_bdbd : bdG.all (fun b => bdG.all (fun b2 => decide (b = b2) || !decide (sameDir b b2))) = true := by
  decide +kernel
lemma cert_ax_corners : axisG.all (fun g => bdG.any (sdB g.1) && bdG.any (sdB g.2)) = true := by decide +kernel
lemma card_axisG : axisG.toFinset.card = 12 := by decide
lemma card_bdG : bdG.toFinset.card = 6 := by decide

/-- The 12 axis cones of the body and their projections. -/
def axBody : List Tet := axisIdx.map (fun x => dodBody.getD x.1 zT)
def axT : List Tet := axisIdx.map (fun x => PB.getD x.1 zT)

lemma axT_eq : axBody.map (projTet dA) = axT := by decide +kernel

/-- The axis cones are exactly the body tetrahedra with a corner on the axis. -/
lemma axBody_eq_filter : axBody = dodBody.filter (fun T =>
    decide (proj dA T.1 = zvZero) || decide (proj dA T.2.1 = zvZero) || decide (proj dA T.2.2 = zvZero)) := by
  decide +kernel

lemma cert_axT_shape : axT.all (fun T => axisG.any (fun g =>
    (decide (g = (T.1, T.2.1)) && decide (T.2.2 = zvZero)) || (decide (g = (T.1, T.2.2)) && decide (T.2.1 = zvZero))))
    = true := by decide +kernel
lemma cert_ax_shapeT : axisG.all (fun g => axT.any (fun T =>
    (decide (g = (T.1, T.2.1)) && decide (T.2.2 = zvZero)) || (decide (g = (T.1, T.2.2)) && decide (T.2.1 = zvZero))))
    = true := by decide +kernel
lemma cert_bd_cornerT : bdG.all (fun U => axT.any (fun T =>
    decide (U = T.1) || decide (U = T.2.1) || decide (U = T.2.2))) = true := by decide +kernel

/-! ## Algebra -/

lemma ev_dot (X w : ZV) : ev (zvDot X w) = ev X.1 * ev w.1 + ev X.2.1 * ev w.2.1 + ev X.2.2 * ev w.2.2 := by
  simp [zvDot]

lemma sd_dot {X Y : ZV} (h : sameDir X Y) : ∃ t : ℝ, 0 < t ∧ ∀ w, ev (zvDot Y w) = t * ev (zvDot X w) := by
  obtain ⟨t, ht, e1, e2, e3⟩ := par_of_sd h
  exact ⟨t, ht, fun w => by rw [ev_dot, ev_dot, e1, e2, e3]; ring⟩

lemma nn_ev {x : ZP} (h : zNN x = true) : 0 ≤ ev x := by
  simp only [zNN, Bool.or_eq_true, decide_eq_true_eq, zpPos_iff] at h
  rcases h with h | rfl
  · exact h.le
  · simp [ev]

lemma np_ev {x : ZP} (h : zNP x = true) : ev x ≤ 0 := by
  simp only [zNP, Bool.or_eq_true, decide_eq_true_eq, zpPos_iff, ev_neg] at h
  rcases h with h | rfl
  · linarith
  · simp [ev]

lemma pos_ev {x : ZP} (h : zpPos x = true) : 0 < ev x := (zpPos_iff x).mp h

/-- On the open sector, positive; on the closed sector, at most 0. -/
lemma sec_dot_pos {g : ZV × ZV} {w : ZV} (h1 : zNN (zvDot g.1 w) = true) (h2 : zNN (zvDot g.2 w) = true)
    (h3 : (zpPos (zvDot g.1 w) || zpPos (zvDot g.2 w)) = true) {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) :
    0 < ev (zvDot (Dod.comb g (p, q)) w) := by
  rw [ev_dot_comb]
  have a1 := nn_ev h1
  have a2 := nn_ev h2
  have hp' : (1 : ℝ) ≤ p := by exact_mod_cast hp
  have hq' : (1 : ℝ) ≤ q := by exact_mod_cast hq
  simp only [Bool.or_eq_true] at h3
  rcases h3 with h | h
  · have := pos_ev h; nlinarith
  · have := pos_ev h; nlinarith

lemma sec_dot_np {g : ZV × ZV} {w : ZV} (h1 : zNP (zvDot g.1 w) = true) (h2 : zNP (zvDot g.2 w) = true) (p q : ℕ) :
    ev (zvDot (Dod.comb g (p, q)) w) ≤ 0 := by
  rw [ev_dot_comb]
  have a1 := np_ev h1
  have a2 := np_ev h2
  have hp' : (0 : ℝ) ≤ p := by positivity
  have hq' : (0 : ℝ) ≤ q := by positivity
  nlinarith

lemma not_sd_of_sep {g g2 : ZV × ZV} (hs : sepP g g2 = true) {p q p' q' : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) :
    ¬ sameDir (Dod.comb g (p, q)) (Dod.comb g2 (p', q')) := by
  intro h
  obtain ⟨w, -, hw⟩ := List.any_eq_true.mp hs
  simp only [Bool.and_eq_true] at hw
  obtain ⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩ := hw
  obtain ⟨t, ht, e⟩ := sd_dot h
  have a := sec_dot_pos h1 h2 h3 hp hq
  have b := sec_dot_np h4 h5 p' q'
  rw [e w] at b
  nlinarith

set_option maxRecDepth 20000 in
lemma dot_cross_comb (g g2 : ZV × ZV) (p q p' q' : ℕ) :
    zvDot (zvCross (Dod.comb g (p, q)) (Dod.comb g2 (p', q'))) dA =
      ((p : ℤ) * p' * (sA g.1 g2.1).1 + (p : ℤ) * q' * (sA g.1 g2.2).1 + (q : ℤ) * p' * (sA g.2 g2.1).1 +
          (q : ℤ) * q' * (sA g.2 g2.2).1,
        (p : ℤ) * p' * (sA g.1 g2.1).2 + (p : ℤ) * q' * (sA g.1 g2.2).2 + (q : ℤ) * p' * (sA g.2 g2.1).2 +
          (q : ℤ) * q' * (sA g.2 g2.2).2) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩⟩ := g
  obtain ⟨⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩, ⟨⟨f1, f2⟩, ⟨f3, f4⟩, ⟨f5, f6⟩⟩⟩ := g2
  unfold sA
  generalize dA = A
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
  simp only [Dod.comb, zvDot, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  constructor <;> ring

set_option maxRecDepth 20000 in
lemma dot_cross_bd (b : ZV) (g : ZV × ZV) (p q : ℕ) :
    zvDot (zvCross b (Dod.comb g (p, q))) dA =
      ((p : ℤ) * (sA b g.1).1 + (q : ℤ) * (sA b g.2).1, (p : ℤ) * (sA b g.1).2 + (q : ℤ) * (sA b g.2).2) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩⟩ := g
  obtain ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩ := b
  unfold sA
  generalize dA = A
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
  simp only [Dod.comb, zvDot, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  constructor <;> ring

lemma sA_anti (U V : ZV) : sA V U = zpNeg (sA U V) := by
  obtain ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩ := U
  obtain ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩ := V
  unfold sA
  generalize dA = A
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
  simp only [zvDot, zvCross, zpAdd, zpSub, zpMul, zpNeg, Prod.mk.injEq]
  constructor <;> ring

lemma cross_eqs {X Y : ZV} (h : sameDir X Y) : zvDot (zvCross X Y) dA = (0, 0) := by
  rw [h.1]; simp [zvDot, zvZero, zpAdd, zpMul]

/-- Two different axis cones (or one cone and two different reduced pairs) never share a class. -/
lemma axis_key {g g2 : ZV × ZV} (hg : g ∈ axisG) (hg2 : g2 ∈ axisG) {p q p' q' : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q)
    (hp' : 1 ≤ p') (hq' : 1 ≤ q') (hc : Nat.Coprime p q) (hc' : Nat.Coprime p' q')
    (h : sameDir (Dod.comb g (p, q)) (Dod.comb g2 (p', q'))) : g = g2 ∧ p = p' ∧ q = q' := by
  have hk := List.all_eq_true.mp (List.all_eq_true.mp cert_pairs g hg) g2 hg2
  have he := cross_eqs h
  rw [dot_cross_comb] at he
  simp only [Prod.mk.injEq] at he
  obtain ⟨e1, e2⟩ := he
  simp only [Bool.or_eq_true, decide_eq_true_eq] at hk
  rcases hk with ((rfl | hs) | hs) | hi
  · refine ⟨rfl, ?_⟩
    have hs := List.all_eq_true.mp cert_same g2 hg
    simp only [same, Bool.and_eq_true, decide_eq_true_eq] at hs
    obtain ⟨⟨h11, h22⟩, h12⟩ := hs
    rw [h11, h22, sA_anti g2.1 g2.2] at e1 e2
    simp only [zpNeg] at e1 e2
    have f1 : ((p : ℤ) * q' - q * p') * (sA g2.1 g2.2).1 = 0 := by linear_combination e1
    have f2 : ((p : ℤ) * q' - q * p') * (sA g2.1 g2.2).2 = 0 := by linear_combination e2
    have hpq : (p : ℤ) * q' = q * p' := by
      by_contra hne
      have hne' : (p : ℤ) * q' - q * p' ≠ 0 := sub_ne_zero.mpr hne
      apply h12
      exact Prod.ext ((mul_eq_zero.mp f1).resolve_left hne') ((mul_eq_zero.mp f2).resolve_left hne')
    have hpq' : p * q' = q * p' := by exact_mod_cast hpq
    have d1 : p ∣ p' := hc.dvd_of_dvd_mul_left ⟨q', by linarith [hpq']⟩
    have d2 : p' ∣ p := hc'.dvd_of_dvd_mul_left ⟨q, by linarith [hpq']⟩
    have epp : p = p' := Nat.dvd_antisymm d1 d2
    subst epp
    refine ⟨rfl, ?_⟩
    have : p * q' = p * q := by rw [hpq', mul_comm]
    exact (Nat.eq_of_mul_eq_mul_left (by omega) this).symm
  · exact absurd h (not_sd_of_sep hs hp hq)
  · exact absurd (sd_symm h) (not_sd_of_sep hs hp' hq')
  · exfalso
    simp only [irr, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hi
    have pq1 : (0 : ℤ) < p * q' := by positivity
    have pq2 : (0 : ℤ) < p * p' := by positivity
    rcases hi with ⟨⟨h11, h22⟩, hd⟩ | ⟨⟨h12, h21⟩, hd⟩
    · rw [h11, h22] at e1 e2
      simp only [mul_zero, add_zero] at e1 e2
      unfold det2 at hd
      apply hd
      have : ((p : ℤ) * q') * ((sA g.1 g2.2).1 * (sA g.2 g2.1).2 - (sA g.1 g2.2).2 * (sA g.2 g2.1).1) = 0 := by
        linear_combination (sA g.2 g2.1).2 * e1 - (sA g.2 g2.1).1 * e2
      exact (mul_eq_zero.mp this).resolve_left pq1.ne'
    · rw [h12, h21] at e1 e2
      simp only [mul_zero, add_zero] at e1 e2
      unfold det2 at hd
      apply hd
      have : ((p : ℤ) * p') * ((sA g.1 g2.1).1 * (sA g.2 g2.2).2 - (sA g.1 g2.1).2 * (sA g.2 g2.2).1) = 0 := by
        linear_combination (sA g.2 g2.2).2 * e1 - (sA g.2 g2.2).1 * e2
      exact (mul_eq_zero.mp this).resolve_left pq2.ne'

/-- A mirror direction and an open sector of an axis cone share no class. -/
lemma bd_key {b : ZV} (hb : b ∈ bdG) {g : ZV × ZV} (hg : g ∈ axisG) {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) :
    ¬ sameDir b (Dod.comb g (p, q)) := by
  intro h
  have hk := List.all_eq_true.mp (List.all_eq_true.mp cert_bd b hb) g hg
  have he := cross_eqs h
  rw [dot_cross_bd] at he
  simp only [Prod.mk.injEq] at he
  obtain ⟨e1, e2⟩ := he
  have hp0 : (0 : ℤ) < p := by exact_mod_cast hp
  have hq0 : (0 : ℤ) < q := by exact_mod_cast hq
  simp only [bdC, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hk
  rcases hk with ((hd | ⟨h1, h2⟩) | ⟨h1, h2⟩) | hw
  · unfold det2 at hd
    apply hd
    have : (p : ℤ) * ((sA b g.1).1 * (sA b g.2).2 - (sA b g.1).2 * (sA b g.2).1) = 0 := by
      linear_combination (sA b g.2).2 * e1 - (sA b g.2).1 * e2
    exact (mul_eq_zero.mp this).resolve_left hp0.ne'
  · rw [h1] at e1 e2
    simp only [mul_zero, zero_add] at e1 e2
    apply h2
    exact Prod.ext ((mul_eq_zero.mp e1).resolve_left hq0.ne') ((mul_eq_zero.mp e2).resolve_left hq0.ne')
  · rw [h1] at e1 e2
    simp only [mul_zero, add_zero] at e1 e2
    apply h2
    exact Prod.ext ((mul_eq_zero.mp e1).resolve_left hp0.ne') ((mul_eq_zero.mp e2).resolve_left hp0.ne')
  · obtain ⟨w, -, hw⟩ := List.any_eq_true.mp hw
    simp only [Bool.or_eq_true, Bool.and_eq_true] at hw
    obtain ⟨t, ht, e⟩ := sd_dot h
    rcases hw with ⟨⟨h1, h2⟩, h3⟩ | ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩
    · have a := pos_ev h1
      have c := sec_dot_np h2 h3 p q
      rw [e w] at c
      nlinarith
    · have a := np_ev h1
      have c := sec_dot_pos h2 h3 (by simp only [Bool.or_eq_true]; exact h4) hp hq
      rw [e w] at c
      nlinarith

/-! ## The classes of the axis cones -/

/-- The keys of the open sectors and of the mirror directions. -/
def axKeys (n : ℕ) : Finset (List ℕ) :=
  (axisG.toFinset ×ˢ sector (2 * n + 3) (presO n)).image (fun z => dirKey (Dod.comb z.1 z.2))
def bdKeys : Finset (List ℕ) := bdG.toFinset.image dirKey

lemma card_axKeys (n : ℕ) : (axKeys n).card = 12 * psi n := by
  unfold axKeys
  rw [Finset.card_image_of_injOn, Finset.card_product, card_axisG, card_sector_psi]
  rintro ⟨g, p, q⟩ hz ⟨g2, p', q'⟩ hz2 he
  simp only [Finset.coe_product, Set.mem_prod, List.coe_toFinset, Set.mem_ofPred_eq, Finset.mem_coe] at hz hz2
  obtain ⟨hg, hs⟩ := hz
  obtain ⟨hg2, hs2⟩ := hz2
  obtain ⟨hp, hq, hc, -⟩ := (mem_sector _ _ (presO_le n) p q).mp hs
  obtain ⟨hp', hq', hc', -⟩ := (mem_sector _ _ (presO_le n) p' q').mp hs2
  have n1 := comb_ne (List.all_eq_true.mp cert_nz_ax g hg) hp hq
  have n2 := comb_ne (List.all_eq_true.mp cert_nz_ax g2 hg2) hp' hq'
  have hsd := (dirKey_eq_iff n1 n2).mp he
  obtain ⟨rfl, rfl, rfl⟩ := axis_key hg hg2 hp hq hp' hq' hc hc' hsd
  rfl

lemma bd_ne {b : ZV} (hb : b ∈ bdG) : b ≠ zvZero := corner_ne (List.all_eq_true.mp cert_nz_bd b hb)

lemma card_bdKeys : bdKeys.card = 6 := by
  unfold bdKeys
  rw [Finset.card_image_of_injOn, card_bdG]
  intro b hb b2 hb2 he
  simp only [List.coe_toFinset, Set.mem_ofPred_eq] at hb hb2
  have hsd := (dirKey_eq_iff (bd_ne hb) (bd_ne hb2)).mp he
  have hk := List.all_eq_true.mp (List.all_eq_true.mp cert_bdbd b hb) b2 hb2
  simp only [Bool.or_eq_true, decide_eq_true_eq, Bool.not_eq_true', decide_eq_false_iff_not] at hk
  exact hk.resolve_right (not_not.mpr hsd)

lemma disj_keys (n : ℕ) : Disjoint (axKeys n) bdKeys := by
  rw [Finset.disjoint_left]
  intro k hk hk2
  simp only [axKeys, bdKeys, Finset.mem_image, Finset.mem_product, List.mem_toFinset] at hk hk2
  obtain ⟨⟨g, p, q⟩, ⟨hg, hs⟩, rfl⟩ := hk
  obtain ⟨b, hb, he⟩ := hk2
  obtain ⟨hp, hq, -, -⟩ := (mem_sector _ _ (presO_le n) p q).mp hs
  have n1 := comb_ne (List.all_eq_true.mp cert_nz_ax g hg) hp hq
  exact bd_key hb hg hp hq ((dirKey_eq_iff (bd_ne hb) n1).mp he)

/-! ## Cover and presence for the axis cones -/

lemma axT_mem {T0 : Tet} (h : T0 ∈ axBody) : projTet dA T0 ∈ axT := axT_eq ▸ List.mem_map_of_mem h

/-- A node of an axis cone `(U, V, 0)` with `(U, V)` an axis pair has the key of an open-sector pair or of a mirror
direction. -/
lemma key_of_node {n : ℕ} {U V : ZV} (hg : (U, V) ∈ axisG) {m : ℕ × ℕ × ℕ} (hm : m ∈ wcoef n)
    (h0 : lin3n (U, V, zvZero) m ≠ zvZero) : dirKey (lin3n (U, V, zvZero) m) ∈ axKeys n ∪ bdKeys := by
  obtain ⟨m1, m2, m3⟩ := m
  have hcor := List.all_eq_true.mp cert_ax_corners _ hg
  simp only [Bool.and_eq_true] at hcor
  obtain ⟨⟨bU, hbU, eU⟩, ⟨bV, hbV, eV⟩⟩ := And.intro (List.any_eq_true.mp hcor.1) (List.any_eq_true.mp hcor.2)
  simp only [sdB, decide_eq_true_eq] at eU eV
  rcases Nat.eq_zero_or_pos m1 with rfl | h1 <;> rcases Nat.eq_zero_or_pos m2 with rfl | h2
  · exact absurd (by zvring') h0
  · have e : lin3n (U, V, zvZero) (0, m2, m3) = zvZsmul m2 V := by zvring'
    rw [e] at h0 ⊢
    have hs := sd_smul_left h2 eV
    refine Finset.mem_union_right _ (Finset.mem_image.mpr ⟨bV, List.mem_toFinset.mpr hbV, ?_⟩)
    exact ((dirKey_eq_iff h0 (sd_ne hs).2).mpr hs).symm
  · have e : lin3n (U, V, zvZero) (m1, 0, m3) = zvZsmul m1 U := by zvring'
    rw [e] at h0 ⊢
    have hs := sd_smul_left h1 eU
    refine Finset.mem_union_right _ (Finset.mem_image.mpr ⟨bU, List.mem_toFinset.mpr hbU, ?_⟩)
    exact ((dirKey_eq_iff h0 (sd_ne hs).2).mpr hs).symm
  · obtain ⟨k, p, q, hk, hcop, hp, hq, rfl, rfl⟩ := HeptaFormula.Ico.red_pos h1 h2
    have hNC : NC n m3 (k * p) (k * q) :=
      (wcoef_iff n _ _ _).mp (wcoef_perm hm _ (by simp [perms3]))
    have hpr := HeptaFormula.Ico.presO_of_NC hcop hk hNC
    have hS : (p, q) ∈ sector (2 * n + 3) (presO n) := (mem_sector _ _ (presO_le n) p q).mpr ⟨hp, hq, hcop, hpr⟩
    have e : lin3n (U, V, zvZero) (k * p, k * q, m3) = zvZsmul k (Dod.comb (U, V) (p, q)) := by zvring'
    rw [e] at h0 ⊢
    have hy := comb_ne (List.all_eq_true.mp cert_nz_ax _ hg) hp hq
    have hs : sameDir (zvZsmul k (Dod.comb (U, V) (p, q))) (Dod.comb (U, V) (p, q)) := sd_smul_left hk (sd_refl hy)
    refine Finset.mem_union_left _ (Finset.mem_image.mpr ⟨((U, V), (p, q)), ?_, ?_⟩)
    · exact Finset.mem_product.mpr ⟨List.mem_toFinset.mpr hg, hS⟩
    · exact ((dirKey_eq_iff h0 hy).mpr hs).symm

lemma node_key {n : ℕ} {X : ZV} (hX : X ∈ wnodes axBody n) (h0 : proj dA X ≠ zvZero) :
    dirKey (proj dA X) ∈ axKeys n ∪ bdKeys := by
  obtain ⟨T0, hT0, m, hm, rfl⟩ := (mem_wnodes _ _ _).mp hX
  have e : proj dA (lin3n T0 m) = lin3n (projTet dA T0) m := proj_lin dA T0 m.1 m.2.1 m.2.2
  rw [e] at h0 ⊢
  obtain ⟨g, hg, hsh⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_axT_shape _ (axT_mem hT0))
  generalize projTet dA T0 = T at h0 hsh ⊢
  obtain ⟨T1, T2, T3⟩ := T
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hsh
  rcases hsh with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact key_of_node hg hm h0
  · obtain ⟨m1, m2, m3⟩ := m
    have e : lin3n (T1, zvZero, T3) (m1, m2, m3) = lin3n (T1, T3, zvZero) (m1, m3, m2) := by zvring'
    rw [e] at h0 ⊢
    exact key_of_node hg (wcoef_perm hm _ (by simp [perms3])) h0

lemma node_ofA {n : ℕ} {T : Tet} (hT : T ∈ axT) {m : ℕ × ℕ × ℕ} (hm : m ∈ wcoef n) {y : ZV} (hy : y ≠ zvZero)
    {k : ℕ} (hk : 0 < k) (e : lin3n T m = zvZsmul k y) :
    ∃ X ∈ wnodes axBody n, proj dA X ≠ zvZero ∧ dirKey (proj dA X) = dirKey y := by
  rw [← axT_eq] at hT
  obtain ⟨T0, hT0, rfl⟩ := List.mem_map.mp hT
  refine ⟨lin3n T0 m, (mem_wnodes _ _ _).mpr ⟨T0, hT0, m, hm, rfl⟩, ?_⟩
  have ep : proj dA (lin3n T0 m) = zvZsmul k y := by
    rw [← e]; exact proj_lin dA T0 m.1 m.2.1 m.2.2
  rw [ep]
  have hs : sameDir (zvZsmul k y) y := sd_smul_left hk (sd_refl hy)
  exact ⟨(sd_ne hs).1, (dirKey_eq_iff (sd_ne hs).1 hy).mpr hs⟩

lemma key_present {n : ℕ} (hn : 1 ≤ n) {k : List ℕ} (hk : k ∈ axKeys n ∪ bdKeys) :
    ∃ X ∈ wnodes axBody n, proj dA X ≠ zvZero ∧ dirKey (proj dA X) = k := by
  rcases Finset.mem_union.mp hk with hk | hk
  · obtain ⟨⟨g, p, q⟩, hz, rfl⟩ := Finset.mem_image.mp hk
    obtain ⟨hg, hs⟩ := Finset.mem_product.mp hz
    have hg' := List.mem_toFinset.mp hg
    obtain ⟨hp, hq, -, hpr⟩ := (mem_sector _ _ (presO_le n) p q).mp hs
    have hy := comb_ne (List.all_eq_true.mp cert_nz_ax g hg') hp hq
    obtain ⟨k, r, hk0, hNC⟩ := presO_node hp hq hpr
    obtain ⟨T, hT, hsh⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_ax_shapeT g hg')
    obtain ⟨T1, T2, T3⟩ := T
    simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at hsh
    rcases hsh with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact node_ofA hT (ncw hNC) hy hk0 (by zvring')
    · have hm : (k * p, r, k * q) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
      exact node_ofA hT hm hy hk0 (by zvring')
  · obtain ⟨U, hU, rfl⟩ := Finset.mem_image.mp hk
    have hU' := List.mem_toFinset.mp hU
    have hy := bd_ne hU'
    have hNC : NC n (2 * n) 0 0 := by unfold NC; omega
    obtain ⟨T, hT, hsh⟩ := List.any_eq_true.mp (List.all_eq_true.mp cert_bd_cornerT U hU')
    obtain ⟨T1, T2, T3⟩ := T
    simp only [Bool.or_eq_true, decide_eq_true_eq] at hsh
    have hk : 0 < 2 * n := by omega
    rcases hsh with (rfl | rfl) | rfl
    · exact node_ofA hT (ncw hNC) hy hk (by zvring')
    · have hm : (0, 2 * n, 0) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
      exact node_ofA hT hm hy hk (by zvring')
    · have hm : (0, 0, 2 * n) ∈ wcoef n := wcoef_perm (ncw hNC) _ (by simp [perms3])
      exact node_ofA hT hm hy hk (by zvring')

/-- **Lemma 3.** For `n ≥ 1` the nodes of whole shell `n` in the 12 axis cones, off the axis, lie in exactly
`12 Ψ(n) + 6` classes. -/
theorem axis_count {n : ℕ} (hn : 1 ≤ n) : angleCount dA (wnodes axBody n).toFinset = 12 * psi n + 6 := by
  unfold angleCount
  refine (classCount_eq_card_image _ _ (fun X => dirKey (proj dA X)) ?_).trans ?_
  · intro x hx y hy
    exact dirKey_eq_iff (Finset.mem_filter.mp hx).2 (Finset.mem_filter.mp hy).2
  · have e : ((wnodes axBody n).toFinset.filter (fun X => proj dA X ≠ zvZero)).image (fun X => dirKey (proj dA X)) =
        axKeys n ∪ bdKeys := by
      ext k
      simp only [Finset.mem_image, Finset.mem_filter, List.mem_toFinset]
      constructor
      · rintro ⟨X, ⟨hX, hX0⟩, rfl⟩
        exact node_key hX hX0
      · intro hk
        obtain ⟨X, hX, hX0, he⟩ := key_present hn hk
        exact ⟨X, ⟨hX, hX0⟩, he⟩
    rw [e, Finset.card_union_of_disjoint (disj_keys n), card_axKeys, card_bdKeys]

/-- The keys of the open-sector pairs of the 12 axis cones and of the six mirror directions (the vectors of the first
two segments of the list `covL n` of Theorem 2) are `12 Ψ(n) + 6` different keys: pairwise different classes. -/
theorem axis_classes_distinct {n : ℕ} :
    (axKeys n ∪ bdKeys).card = 12 * psi n + 6 := by
  rw [Finset.card_union_of_disjoint (disj_keys n), card_axKeys, card_bdKeys]

end DodAngles
