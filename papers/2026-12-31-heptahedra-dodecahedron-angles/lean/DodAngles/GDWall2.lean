import DodAngles.GDWall1

/-! # GoldenDecomp, upper bound, G3 (part 3b): the certificate of one wall or axis position

A certificate `PC` of the position (wall `g`, cone `T`) is of one of five kinds: 4, the wall sector and the cone are
separated by a line (`not_sd_sepWT`); 2, an axis ray of a plane position (`goodPl`); 0, `u × v = h · R'` and the
signs of `R'` forbid a positive solution; 1 (walls) and 3 (axis rays), a Bezout identity for `R'` and a level form
`L'` that is not constant along `p + q = m` (walls) or dominates `p²` (axis rays). `pos_main`: a listed triple in the
class of a wall or axis ray gives `L' ≠ 0` and `L' ∣ lev · Δ`.

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

structure PC where
  ty : ℕ
  dg : ℕ
  h : ℤ × ℤ
  R : List Z3
  bz : List ℤ
  De : ℤ

def PC.r0 (c : PC) : Z3 := c.R.getD 0 (0, 0, 0)
def PC.r1 (c : PC) : Z3 := c.R.getD 1 (0, 0, 0)
def PC.r2 (c : PC) : Z3 := c.R.getD 2 (0, 0, 0)
def PC.b (c : PC) (k : ℕ) : ℤ := c.bz.getD k 0
def PC.Lv (c : PC) : Z3 := ad3 (ad3 c.r0 c.r1) c.r2

def hOKB (g : ZV × ZV) (c : PC) : Bool :=
  if c.dg = 1 then
    decide ((0 ≤ c.h.1 ∧ 0 ≤ c.h.2 ∧ 0 < c.h.1 + c.h.2) ∨ (c.h.1 ≤ 0 ∧ c.h.2 ≤ 0 ∧ c.h.1 + c.h.2 < 0)) ||
      (decide (c.h.1 = -c.h.2 ∧ c.h.1 ≠ 0) && midG.contains g)
  else decide (c.h.1 ≠ 0)

def coefOK (g : ZV × ZV) (T : Tet) (c : PC) : Bool :=
  decide (((cfA g T).1, (cfB g T).1, (cfC g T).1) = hmul c.dg c.h c.r0 ∧
    ((cfA g T).2.1, (cfB g T).2.1, (cfC g T).2.1) = hmul c.dg c.h c.r1 ∧
    ((cfA g T).2.2, (cfB g T).2.2, (cfC g T).2.2) = hmul c.dg c.h c.r2)

def emptyC (c : PC) : Bool :=
  pairBad c.dg c.r0 c.r1 || pairBad c.dg c.r0 c.r2 || pairBad c.dg c.r1 c.r0 || pairBad c.dg c.r1 c.r2 ||
    pairBad c.dg c.r2 c.r0 || pairBad c.dg c.r2 c.r1

def bzOK (c : PC) : Bool :=
  decide (c.De ≠ 0) && (if c.dg = 1 then
    decide (c.b 0 * c.r0.1 + c.b 1 * c.r1.1 + c.b 2 * c.r2.1 = c.De ∧
      c.b 0 * c.r0.2.1 + c.b 1 * c.r1.2.1 + c.b 2 * c.r2.2.1 = 0 ∧
      c.b 3 * c.r0.1 + c.b 4 * c.r1.1 + c.b 5 * c.r2.1 = 0 ∧
      c.b 3 * c.r0.2.1 + c.b 4 * c.r1.2.1 + c.b 5 * c.r2.2.1 = c.De)
  else
    decide (c.b 0 * c.r0.1 + c.b 2 * c.r1.1 + c.b 4 * c.r2.1 = c.De ∧
      (c.b 0 * c.r0.2.1 + c.b 1 * c.r0.1) + (c.b 2 * c.r1.2.1 + c.b 3 * c.r1.1) + (c.b 4 * c.r2.2.1 + c.b 5 * c.r2.1) = 0 ∧
      (c.b 0 * c.r0.2.2 + c.b 1 * c.r0.2.1) + (c.b 2 * c.r1.2.2 + c.b 3 * c.r1.2.1) +
        (c.b 4 * c.r2.2.2 + c.b 5 * c.r2.2.1) = 0 ∧
      c.b 1 * c.r0.2.2 + c.b 3 * c.r1.2.2 + c.b 5 * c.r2.2.2 = 0 ∧
      c.b 6 * c.r0.1 + c.b 8 * c.r1.1 + c.b 10 * c.r2.1 = 0 ∧
      (c.b 6 * c.r0.2.1 + c.b 7 * c.r0.1) + (c.b 8 * c.r1.2.1 + c.b 9 * c.r1.1) + (c.b 10 * c.r2.2.1 + c.b 11 * c.r2.1) = 0 ∧
      (c.b 6 * c.r0.2.2 + c.b 7 * c.r0.2.1) + (c.b 8 * c.r1.2.2 + c.b 9 * c.r1.2.1) +
        (c.b 10 * c.r2.2.2 + c.b 11 * c.r2.2.1) = 0 ∧
      c.b 7 * c.r0.2.2 + c.b 9 * c.r1.2.2 + c.b 11 * c.r2.2.2 = c.De))

def nonconstOK (c : PC) : Bool :=
  if c.dg = 1 then decide (c.Lv.1 ≠ c.Lv.2.1) else decide (c.Lv.1 - c.Lv.2.1 + c.Lv.2.2 ≠ 0 ∨ c.Lv.2.1 ≠ 2 * c.Lv.2.2)

def conicOK (c : PC) : Bool :=
  decide (c.dg ≠ 1 ∧ ((1 ≤ c.Lv.1 ∧ 1 ≤ c.Lv.2.2 ∧ 0 ≤ c.Lv.2.1) ∨ (c.Lv.1 ≤ -1 ∧ c.Lv.2.2 ≤ -1 ∧ c.Lv.2.1 ≤ 0)))

def sepWT (g : ZV × ZV) (T : Tet) : Bool := (cands [g.1, g.2, T.1, T.2.1, T.2.2]).any (fun w =>
  zNN (zvDot g.1 w) && zNN (zvDot g.2 w) && (zpPos (zvDot g.1 w) || zpPos (zvDot g.2 w)) &&
    zNP (zvDot T.1 w) && zNP (zvDot T.2.1 w) && zNP (zvDot T.2.2 w))

def goodPlB (T : Tet) (g : ZV × ZV) : Bool := planePs.any (fun Q => decide (Q.D = T) && decide (Q.g = g))

def checkPC (g : ZV × ZV) (T : Tet) (c : PC) : Bool :=
  (decide (c.ty = 4) && sepWT g T) ||
  (decide (c.ty = 2) && axisG.contains g && goodPlB T g) ||
  (decide (c.ty = 0) && hOKB g c && coefOK g T c && emptyC c) ||
  (decide (c.ty = 1) && !axisG.contains g && hOKB g c && coefOK g T c && bzOK c && nonconstOK c) ||
  (decide (c.ty = 3) && axisG.contains g && hOKB g c && coefOK g T c && bzOK c && conicOK c)

/-! ## The pieces -/

lemma ev_dot_lin (T : Tet) (a b c : ℕ) (w : ZV) :
    ev (zvDot (lin3n T (a, b, c)) w) = a * ev (zvDot T.1 w) + b * ev (zvDot T.2.1 w) + c * ev (zvDot T.2.2 w) := by
  simp only [lin3n, lin, zvDot, zvAdd, zvZsmul, ev_add, ev_mul, ev_zsmul]
  push_cast; ring

lemma not_sd_sepWT {g : ZV × ZV} {T : Tet} (hs : sepWT g T = true) (a b c : ℕ) {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) :
    ¬ sameDir (lin3n T (a, b, c)) (Dod.comb g (p, q)) := by
  intro h
  obtain ⟨w, -, hw⟩ := List.any_eq_true.mp hs
  simp only [Bool.and_eq_true] at hw
  obtain ⟨⟨⟨⟨⟨h1, h2⟩, h3⟩, h4⟩, h5⟩, h6⟩ := hw
  obtain ⟨s, hs0, e⟩ := sd_dot h
  have A := sec_dot_pos h1 h2 h3 hp hq
  have B : ev (zvDot (lin3n T (a, b, c)) w) ≤ 0 := by
    rw [ev_dot_lin]
    have x1 := np_ev h4
    have x2 := np_ev h5
    have x3 := np_ev h6
    have y1 : (0 : ℝ) ≤ a := by positivity
    have y2 : (0 : ℝ) ≤ b := by positivity
    have y3 : (0 : ℝ) ≤ c := by positivity
    nlinarith [mul_nonpos_of_nonneg_of_nonpos y1 x1, mul_nonpos_of_nonneg_of_nonpos y2 x2,
      mul_nonpos_of_nonneg_of_nonpos y3 x3]
  rw [e w] at A
  nlinarith

lemma goodPl_of {T : Tet} {g : ZV × ZV} (h : goodPlB T g = true) : goodPl T g := by
  obtain ⟨Q, hQ, hh⟩ := List.any_eq_true.mp h
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hh
  exact ⟨Q, hQ, hh.1, hh.2⟩

lemma evh_ne {g : ZV × ZV} {c : PC} (hb : hOKB g c = true) {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q)
    (hcop : Nat.Coprime p q) (h11 : g ∈ midG → (p, q) ≠ (1, 1)) : evh c.dg c.h p q ≠ 0 := by
  have hp' : (1 : ℤ) ≤ p := by exact_mod_cast hp
  have hq' : (1 : ℤ) ≤ q := by exact_mod_cast hq
  unfold hOKB at hb
  unfold evh
  split_ifs at hb ⊢ with hd
  · simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, List.contains_iff_mem] at hb
    rcases hb with (⟨a1, a2, a3⟩ | ⟨a1, a2, a3⟩) | ⟨⟨a1, a2⟩, a3⟩
    · nlinarith
    · nlinarith
    · have hne := h11 (by simpa using a3)
      have hpq : p ≠ q := by
        intro e; subst e
        have := (Nat.coprime_self p).mp hcop
        exact hne (by rw [this])
      rw [a1]
      intro h0
      have : (c.h.2) * ((q : ℤ) - p) = 0 := by linear_combination h0
      rcases mul_eq_zero.mp this with h | h
      · exact a2 (by rw [a1, h]; ring)
      · exact hpq (by exact_mod_cast (sub_eq_zero.mp h).symm)
  · simpa using hb

lemma bz_sum {c : PC} (hb : bzOK c = true) (p q : ℤ) : c.De ≠ 0 ∧ ∃ e : ℕ, 1 ≤ e ∧ ∃ A0 A1 A2 B0 B1 B2 : ℤ,
    A0 * evR c.dg c.r0 p q + A1 * evR c.dg c.r1 p q + A2 * evR c.dg c.r2 p q = c.De * p ^ e ∧
    B0 * evR c.dg c.r0 p q + B1 * evR c.dg c.r1 p q + B2 * evR c.dg c.r2 p q = c.De * q ^ e := by
  unfold bzOK at hb
  simp only [Bool.and_eq_true, decide_eq_true_eq] at hb
  obtain ⟨hD, hb⟩ := hb
  refine ⟨hD, ?_⟩
  unfold evR
  split_ifs at hb ⊢ with hd
  · simp only [decide_eq_true_eq] at hb
    obtain ⟨h1, h2, h3, h4⟩ := hb
    exact ⟨1, le_refl _, c.b 0, c.b 1, c.b 2, c.b 3, c.b 4, c.b 5,
      by linear_combination p * h1 + q * h2, by linear_combination p * h3 + q * h4⟩
  · simp only [decide_eq_true_eq] at hb
    obtain ⟨h1, h2, h3, h4, h5, h6, h7, h8⟩ := hb
    exact ⟨3, by norm_num, c.b 0 * p + c.b 1 * q, c.b 2 * p + c.b 3 * q, c.b 4 * p + c.b 5 * q,
      c.b 6 * p + c.b 7 * q, c.b 8 * p + c.b 9 * q, c.b 10 * p + c.b 11 * q,
      by linear_combination p ^ 3 * h1 + p ^ 2 * q * h2 + p * q ^ 2 * h3 + q ^ 3 * h4,
      by linear_combination p ^ 3 * h5 + p ^ 2 * q * h6 + p * q ^ 2 * h7 + q ^ 3 * h8⟩

/-- The proportionality identities of a position with `u × v = h · R'`. -/
lemma common {g : ZV × ZV} {T : Tet} {c : PC} (hh : hOKB g c = true) (hco : coefOK g T c = true)
    {p q : ℕ} (hp : 1 ≤ p) (hq : 1 ≤ q) (hcop : Nat.Coprime p q) (h11 : g ∈ midG → (p, q) ≠ (1, 1))
    {a b d : ℤ} (hu : dot3 (Ug g T p q) (a, b, d) = 0) (hv : dot3 (Vg g T p q) (a, b, d) = 0) :
    a * evR c.dg c.Lv p q = (a + b + d) * evR c.dg c.r0 p q ∧
    b * evR c.dg c.Lv p q = (a + b + d) * evR c.dg c.r1 p q ∧
    d * evR c.dg c.Lv p q = (a + b + d) * evR c.dg c.r2 p q := by
  unfold coefOK at hco
  simp only [decide_eq_true_eq] at hco
  obtain ⟨hA, hB, hC⟩ := hco
  have H := evh_ne hh hp hq hcop h11
  obtain ⟨e1, e2, e3⟩ := cr_ev g T p q
  have c1 := e1.trans (hmul_ev hA p q)
  have c2 := e2.trans (hmul_ev hB p q)
  have c3 := e3.trans (hmul_ev hC p q)
  have hL : evR c.dg c.Lv p q = evR c.dg c.r0 p q + evR c.dg c.r1 p q + evR c.dg c.r2 p q := by
    unfold PC.Lv; rw [evR_add, evR_add]
  rw [hL]
  exact core hu hv c1 c2 c3 H

/-! ## One position -/

/-- **A listed triple in the class of a wall or axis ray.** -/
theorem pos_main {g : ZV × ZV} {T : Tet} {c : PC} (hc : checkPC g T c = true) {a b d k a0 b0 d0 p q : ℕ}
    (hk : 1 ≤ k) (ha : a = k * a0) (hb : b = k * b0) (hd : d = k * d0) (ha0 : 1 ≤ a0) (hb0 : 1 ≤ b0) (hd0 : 1 ≤ d0)
    (hp : 1 ≤ p) (hq : 1 ≤ q) (hcop : Nat.Coprime p q) (h11 : g ∈ midG → (p, q) ≠ (1, 1))
    (hsd : sameDir (lin3n T (a, b, d)) (Dod.comb g (p, q))) :
    (c.ty = 2 ∧ g ∈ axisG ∧ goodPl T g) ∨
    (c.ty = 1 ∧ g ∉ axisG ∧ nonconstOK c = true ∧ c.De ≠ 0 ∧ evR c.dg c.Lv p q ≠ 0 ∧
      evR c.dg c.Lv p q ∣ ((a0 + b0 + d0 : ℕ) : ℤ) * c.De) ∨
    (c.ty = 3 ∧ g ∈ axisG ∧ conicOK c = true ∧ c.De ≠ 0 ∧ evR c.dg c.Lv p q ≠ 0 ∧
      evR c.dg c.Lv p q ∣ ((a0 + b0 + d0 : ℕ) : ℤ) * c.De) := by
  obtain ⟨hu, hv⟩ := eqs_of_sd hsd
  have hk' : (k : ℤ) ≠ 0 := by exact_mod_cast (show k ≠ 0 by omega)
  have hu0 : dot3 (Ug g T p q) ((a0 : ℤ), (b0 : ℤ), (d0 : ℤ)) = 0 := by
    have : (k : ℤ) * dot3 (Ug g T p q) ((a0 : ℤ), (b0 : ℤ), (d0 : ℤ)) = 0 := by
      rw [← hu, ha, hb, hd]; simp only [dot3]; push_cast; ring
    exact (mul_eq_zero.mp this).resolve_left hk'
  have hv0 : dot3 (Vg g T p q) ((a0 : ℤ), (b0 : ℤ), (d0 : ℤ)) = 0 := by
    have : (k : ℤ) * dot3 (Vg g T p q) ((a0 : ℤ), (b0 : ℤ), (d0 : ℤ)) = 0 := by
      rw [← hv, ha, hb, hd]; simp only [dot3]; push_cast; ring
    exact (mul_eq_zero.mp this).resolve_left hk'
  have pa : (0 : ℤ) < a0 := by exact_mod_cast ha0
  have pb : (0 : ℤ) < b0 := by exact_mod_cast hb0
  have pd : (0 : ℤ) < d0 := by exact_mod_cast hd0
  have pl : (0 : ℤ) < a0 + b0 + d0 := by linarith
  have hp' : (1 : ℤ) ≤ p := by exact_mod_cast hp
  have hq' : (1 : ℤ) ≤ q := by exact_mod_cast hq
  -- the count branch, shared
  have cnt : ∀ (hh : hOKB g c = true) (hco : coefOK g T c = true) (hbz : bzOK c = true),
      c.De ≠ 0 ∧ evR c.dg c.Lv p q ≠ 0 ∧ evR c.dg c.Lv p q ∣ ((a0 + b0 + d0 : ℕ) : ℤ) * c.De := by
    intro hh hco hbz
    obtain ⟨i1, i2, i3⟩ := common hh hco hp hq hcop h11 hu0 hv0
    obtain ⟨hD, e, he, A0, A1, A2, B0, B1, B2, s1, s2⟩ := bz_sum hbz p q
    set L := evR c.dg c.Lv p q
    set l : ℤ := (a0 : ℤ) + b0 + d0
    have d1 : L ∣ l * evR c.dg c.r0 p q := ⟨a0, by rw [← i1]; ring⟩
    have d2 : L ∣ l * evR c.dg c.r1 p q := ⟨b0, by rw [← i2]; ring⟩
    have d3 : L ∣ l * evR c.dg c.r2 p q := ⟨d0, by rw [← i3]; ring⟩
    have hl : ((a0 + b0 + d0 : ℕ) : ℤ) = l := by push_cast; ring
    refine ⟨hD, fun h0 => ?_, ?_⟩
    · have z1 := (rel_of pa pl i1).2.2.mpr h0
      have z2 := (rel_of pb pl i2).2.2.mpr h0
      have z3 := (rel_of pd pl i3).2.2.mpr h0
      rw [z1, z2, z3] at s1
      have : c.De * (p : ℤ) ^ e = 0 := by linarith
      rcases mul_eq_zero.mp this with h | h
      · exact hD h
      · have := pow_eq_zero_iff (n := e) (by omega) |>.mp h; linarith
    · rw [hl]
      refine dvd_of_bz hcop (e := e) ?_ ?_
      · rw [← s1]
        have := dvd_add (dvd_add (dvd_mul_of_dvd_right d1 A0) (dvd_mul_of_dvd_right d2 A1)) (dvd_mul_of_dvd_right d3 A2)
        convert this using 1; ring
      · rw [← s2]
        have := dvd_add (dvd_add (dvd_mul_of_dvd_right d1 B0) (dvd_mul_of_dvd_right d2 B1)) (dvd_mul_of_dvd_right d3 B2)
        convert this using 1; ring
  unfold checkPC at hc
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, Bool.not_eq_true', List.contains_iff_mem] at hc
  rcases hc with (((⟨-, hs⟩ | ⟨⟨h2, hg⟩, hG⟩) | ⟨⟨⟨h0, hh⟩, hco⟩, hE⟩) | ⟨⟨⟨⟨⟨h1, hg⟩, hh⟩, hco⟩, hbz⟩, hN⟩) |
      ⟨⟨⟨⟨⟨h3, hg⟩, hh⟩, hco⟩, hbz⟩, hK⟩
  · exact absurd hsd (not_sd_sepWT hs a b d hp hq)
  · exact Or.inl ⟨h2, by simpa using hg, goodPl_of hG⟩
  · exfalso
    obtain ⟨i1, i2, i3⟩ := common hh hco hp hq hcop h11 hu0 hv0
    have r0 := rel_of pa pl i1
    have r1 := rel_of pb pl i2
    have r2 := rel_of pd pl i3
    unfold emptyC at hE
    simp only [Bool.or_eq_true] at hE
    rcases hE with ((((h | h) | h) | h) | h) | h
    · exact pair_bad_false h hp' hq' r0 r1
    · exact pair_bad_false h hp' hq' r0 r2
    · exact pair_bad_false h hp' hq' r1 r0
    · exact pair_bad_false h hp' hq' r1 r2
    · exact pair_bad_false h hp' hq' r2 r0
    · exact pair_bad_false h hp' hq' r2 r1
  · obtain ⟨z, x, y⟩ := cnt hh hco hbz
    exact Or.inr (Or.inl ⟨h1, by simpa using hg, hN, z, x, y⟩)
  · obtain ⟨z, x, y⟩ := cnt hh hco hbz
    exact Or.inr (Or.inr ⟨h3, by simpa using hg, hK, z, x, y⟩)

end DodAngles.GDec
