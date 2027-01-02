import DodAngles.GDBad2

/-! # GoldenDecomp, upper bound, G3 (part 3a): the algebra of one wall or axis position

A wall ray `comb g (p, q)` and a listed triple `t` of the cone `T` in one class satisfy two integer equations
`u · t = v · t = 0` (the plane condition, `expand`, `eqs_of_sd`), with `u, v` linear in `(p, q)`. If
`u × v = h · R'` with `h ≠ 0`, then `t_k · L' = lev t · R'_k` (`core`), so either the signs of `R'` forbid the
position (`pair_bad_false`) or a Bezout identity gives `L' ≠ 0` and `L' ∣ lev t · Δ` (`dvd_main`). A nonconstant
polynomial takes one value at most twice (`card_roots_le_two`).

With Claude (Anthropic). -/

namespace DodAngles.GDec

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

abbrev Z3 := ℤ × ℤ × ℤ

def dot3 (a b : Z3) : ℤ := a.1 * b.1 + a.2.1 * b.2.1 + a.2.2 * b.2.2
def cr3 (a b : Z3) : Z3 := (a.2.1 * b.2.2 - a.2.2 * b.2.1, a.2.2 * b.1 - a.1 * b.2.2, a.1 * b.2.1 - a.2.1 * b.1)
def ad3 (a b : Z3) : Z3 := (a.1 + b.1, a.2.1 + b.2.1, a.2.2 + b.2.2)
def ng3 (a : Z3) : Z3 := (-a.1, -a.2.1, -a.2.2)

/-- The two integer rows of the plane condition. -/
def Ug (g : ZV × ZV) (T : Tet) (p q : ℤ) : Z3 :=
  (p * (sA T.1 g.1).1 + q * (sA T.1 g.2).1, p * (sA T.2.1 g.1).1 + q * (sA T.2.1 g.2).1,
    p * (sA T.2.2 g.1).1 + q * (sA T.2.2 g.2).1)
def Vg (g : ZV × ZV) (T : Tet) (p q : ℤ) : Z3 :=
  (p * (sA T.1 g.1).2 + q * (sA T.1 g.2).2, p * (sA T.2.1 g.1).2 + q * (sA T.2.1 g.2).2,
    p * (sA T.2.2 g.1).2 + q * (sA T.2.2 g.2).2)

set_option maxHeartbeats 2000000 in
lemma expand (T : Tet) (g : ZV × ZV) (a b c p q : ℕ) :
    zvDot (zvCross (lin3n T (a, b, c)) (Dod.comb g (p, q))) dA =
      (dot3 (Ug g T p q) ((a : ℤ), (b : ℤ), (c : ℤ)), dot3 (Vg g T p q) ((a : ℤ), (b : ℤ), (c : ℤ))) := by
  simp only [Ug, Vg, sA]
  generalize dA = D
  obtain ⟨⟨x1, x2⟩, ⟨x3, x4⟩, ⟨x5, x6⟩⟩ := D
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩, ⟨⟨e1, e2⟩, ⟨e3, e4⟩, ⟨e5, e6⟩⟩⟩ := g
  simp only [lin3n, lin, Dod.comb, zvDot, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, dot3, Ug, Vg,
    Prod.mk.injEq]
  constructor <;> ring

lemma eqs_of_sd {T : Tet} {g : ZV × ZV} {a b c p q : ℕ} (h : sameDir (lin3n T (a, b, c)) (Dod.comb g (p, q))) :
    dot3 (Ug g T p q) ((a : ℤ), (b : ℤ), (c : ℤ)) = 0 ∧ dot3 (Vg g T p q) ((a : ℤ), (b : ℤ), (c : ℤ)) = 0 := by
  have := cross_eqs h
  rw [expand] at this
  simpa only [Prod.mk.injEq] using this

/-- **The proportionality of a solution.** -/
lemma core {t1 t2 t3 u1 u2 u3 v1 v2 v3 H r1 r2 r3 : ℤ}
    (hu : u1 * t1 + u2 * t2 + u3 * t3 = 0) (hv : v1 * t1 + v2 * t2 + v3 * t3 = 0)
    (c1 : u2 * v3 - u3 * v2 = H * r1) (c2 : u3 * v1 - u1 * v3 = H * r2) (c3 : u1 * v2 - u2 * v1 = H * r3)
    (hH : H ≠ 0) :
    t1 * (r1 + r2 + r3) = (t1 + t2 + t3) * r1 ∧ t2 * (r1 + r2 + r3) = (t1 + t2 + t3) * r2 ∧
      t3 * (r1 + r2 + r3) = (t1 + t2 + t3) * r3 := by
  have f1 : H * (t2 * r3 - t3 * r2) = 0 := by linear_combination (-t2) * c3 + t3 * c2 - v1 * hu + u1 * hv
  have f2 : H * (t3 * r1 - t1 * r3) = 0 := by linear_combination (-t3) * c1 + t1 * c3 - v2 * hu + u2 * hv
  have f3 : H * (t1 * r2 - t2 * r1) = 0 := by linear_combination (-t1) * c2 + t2 * c1 - v3 * hu + u3 * hv
  have e1 := sub_eq_zero.mp ((mul_eq_zero.mp f1).resolve_left hH)
  have e2 := sub_eq_zero.mp ((mul_eq_zero.mp f2).resolve_left hH)
  have e3 := sub_eq_zero.mp ((mul_eq_zero.mp f3).resolve_left hH)
  refine ⟨by linear_combination e3 - e2, by linear_combination e1 - e3, by linear_combination e2 - e1⟩

/-- The sign relation of one entry. -/
def Rel (e L : ℤ) : Prop := (0 < e → 0 < L) ∧ (e < 0 → L < 0) ∧ (e = 0 ↔ L = 0)

lemma rel_of {t l L e : ℤ} (ht : 0 < t) (hl : 0 < l) (h : t * L = l * e) : Rel e L := by
  refine ⟨fun he => ?_, fun he => ?_, ⟨fun he => ?_, fun hL => ?_⟩⟩
  · by_contra hL; push_neg at hL
    have := mul_nonpos_of_nonneg_of_nonpos ht.le hL
    have := mul_pos hl he
    linarith
  · by_contra hL; push_neg at hL
    have := mul_nonneg ht.le hL
    have := mul_neg_of_pos_of_neg hl he
    linarith
  · rw [he, mul_zero] at h
    exact (mul_eq_zero.mp h).resolve_left ht.ne'
  · rw [hL, mul_zero] at h
    exact ((mul_eq_zero.mp h.symm).resolve_left hl.ne')

/-! ## Forms of degree 1 and 2 -/

def evR (dg : ℕ) (r : Z3) (p q : ℤ) : ℤ :=
  if dg = 1 then r.1 * p + r.2.1 * q else r.1 * p ^ 2 + r.2.1 * p * q + r.2.2 * q ^ 2
def evh (dg : ℕ) (h : ℤ × ℤ) (p q : ℤ) : ℤ := if dg = 1 then h.1 * p + h.2 * q else h.1
def hmul (dg : ℕ) (h : ℤ × ℤ) (r : Z3) : Z3 :=
  if dg = 1 then (h.1 * r.1, h.1 * r.2.1 + h.2 * r.1, h.2 * r.2.1) else (h.1 * r.1, h.1 * r.2.1, h.1 * r.2.2)

lemma hmul_ev {dg : ℕ} {h : ℤ × ℤ} {r x : Z3} (hx : x = hmul dg h r) (p q : ℤ) :
    x.1 * p ^ 2 + x.2.1 * p * q + x.2.2 * q ^ 2 = evh dg h p q * evR dg r p q := by
  subst hx
  unfold hmul evh evR
  split_ifs <;> ring

lemma evR_neg (dg : ℕ) (r : Z3) (p q : ℤ) : evR dg (ng3 r) p q = - evR dg r p q := by
  unfold evR ng3; split_ifs <;> ring

lemma evR_add (dg : ℕ) (r s : Z3) (p q : ℤ) : evR dg (ad3 r s) p q = evR dg r p q + evR dg s p q := by
  unfold evR ad3; split_ifs <;> ring

/-- Coefficients of `u × v`. -/
def cfA (g : ZV × ZV) (T : Tet) : Z3 := cr3 (Ug g T 1 0) (Vg g T 1 0)
def cfB (g : ZV × ZV) (T : Tet) : Z3 := ad3 (cr3 (Ug g T 1 0) (Vg g T 0 1)) (cr3 (Ug g T 0 1) (Vg g T 1 0))
def cfC (g : ZV × ZV) (T : Tet) : Z3 := cr3 (Ug g T 0 1) (Vg g T 0 1)

lemma cr_ev (g : ZV × ZV) (T : Tet) (p q : ℤ) :
    (cr3 (Ug g T p q) (Vg g T p q)).1 = (cfA g T).1 * p ^ 2 + (cfB g T).1 * p * q + (cfC g T).1 * q ^ 2 ∧
    (cr3 (Ug g T p q) (Vg g T p q)).2.1 = (cfA g T).2.1 * p ^ 2 + (cfB g T).2.1 * p * q + (cfC g T).2.1 * q ^ 2 ∧
    (cr3 (Ug g T p q) (Vg g T p q)).2.2 = (cfA g T).2.2 * p ^ 2 + (cfB g T).2.2 * p * q + (cfC g T).2.2 * q ^ 2 := by
  simp only [cr3, Ug, Vg, cfA, cfB, cfC, ad3]
  refine ⟨by ring, by ring, by ring⟩

/-! ## Signs -/

def posC (dg : ℕ) (r : Z3) : Bool :=
  decide (0 ≤ r.1 ∧ 0 ≤ r.2.1 ∧ (dg = 1 ∨ 0 ≤ r.2.2) ∧ 0 < r.1 + r.2.1 + (if dg = 1 then 0 else r.2.2))
def negC (dg : ℕ) (r : Z3) : Bool := posC dg (ng3 r)
def zeroC (dg : ℕ) (r : Z3) : Bool := decide (r.1 = 0 ∧ r.2.1 = 0 ∧ (dg = 1 ∨ r.2.2 = 0))
def pairBad (dg : ℕ) (r r' : Z3) : Bool := (posC dg r && negC dg r') || (zeroC dg r && (posC dg r' || negC dg r'))

lemma posC_ev {dg : ℕ} {r : Z3} (h : posC dg r = true) {p q : ℤ} (hp : 1 ≤ p) (hq : 1 ≤ q) : 0 < evR dg r p q := by
  obtain ⟨r1, r2, r3⟩ := r
  simp only [posC, decide_eq_true_eq] at h
  obtain ⟨h1, h2, h3, h4⟩ := h
  unfold evR
  split_ifs with hd
  · simp only [hd, if_true, add_zero] at h4
    simp only
    nlinarith
  · simp only [hd, if_false] at h4
    have h3' : 0 ≤ r3 := h3.resolve_left hd
    simp only
    have a1 : 1 ≤ p ^ 2 := by nlinarith
    have a2 : 1 ≤ p * q := by nlinarith
    have a3 : 1 ≤ q ^ 2 := by nlinarith
    nlinarith

lemma negC_ev {dg : ℕ} {r : Z3} (h : negC dg r = true) {p q : ℤ} (hp : 1 ≤ p) (hq : 1 ≤ q) : evR dg r p q < 0 := by
  have := posC_ev h hp hq
  rw [evR_neg] at this
  linarith

lemma zeroC_ev {dg : ℕ} {r : Z3} (h : zeroC dg r = true) (p q : ℤ) : evR dg r p q = 0 := by
  obtain ⟨r1, r2, r3⟩ := r
  simp only [zeroC, decide_eq_true_eq] at h
  obtain ⟨h1, h2, h3⟩ := h
  unfold evR
  split_ifs with hd
  · simp [h1, h2]
  · simp [h1, h2, h3.resolve_left hd]

lemma pair_bad_false {dg : ℕ} {r r' : Z3} (hb : pairBad dg r r' = true) {p q L : ℤ} (hp : 1 ≤ p) (hq : 1 ≤ q)
    (h1 : Rel (evR dg r p q) L) (h2 : Rel (evR dg r' p q) L) : False := by
  simp only [pairBad, Bool.or_eq_true, Bool.and_eq_true] at hb
  rcases hb with ⟨a, b⟩ | ⟨a, b | b⟩
  · have := h1.1 (posC_ev a hp hq)
    have := h2.2.1 (negC_ev b hp hq)
    linarith
  · have hL := h1.2.2.mp (zeroC_ev a p q)
    have := h2.1 (posC_ev b hp hq)
    linarith
  · have hL := h1.2.2.mp (zeroC_ev a p q)
    have := h2.2.1 (negC_ev b hp hq)
    linarith

/-! ## Bezout -/

lemma dvd_of_bz {L l D : ℤ} {p q : ℕ} (hcop : Nat.Coprime p q) {e : ℕ}
    (h1 : L ∣ l * (D * (p : ℤ) ^ e)) (h2 : L ∣ l * (D * (q : ℤ) ^ e)) : L ∣ l * D := by
  have hc : IsCoprime ((p : ℤ) ^ e) ((q : ℤ) ^ e) := (Nat.isCoprime_iff_coprime.mpr hcop).pow
  obtain ⟨a, b, hab⟩ := hc
  have : l * D = a * (l * (D * (p : ℤ) ^ e)) + b * (l * (D * (q : ℤ) ^ e)) := by
    linear_combination (-(l * D)) * hab
  rw [this]
  exact dvd_add (dvd_mul_of_dvd_right h1 _) (dvd_mul_of_dvd_right h2 _)

/-! ## Roots -/

lemma card_roots_le_two (S : Finset ℕ) (F : ℕ → ℤ) (α β γ d : ℤ) (hF : ∀ x ∈ S, F x = α * x ^ 2 + β * x + γ)
    (hne : α ≠ 0 ∨ β ≠ 0) : (S.filter (fun x => F x = d)).card ≤ 2 := by
  by_contra hc
  push_neg at hc
  obtain ⟨a, b, c, ha, hb, hc', hab, hac, hbc⟩ := Finset.two_lt_card_iff.mp hc
  simp only [mem_filter] at ha hb hc'
  have ea := ha.2; have eb := hb.2; have ec := hc'.2
  rw [hF a ha.1] at ea; rw [hF b hb.1] at eb; rw [hF c hc'.1] at ec
  have nab : ((a : ℤ) - b) ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hab)
  have nac : ((a : ℤ) - c) ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hac)
  have nbc : ((b : ℤ) - c) ≠ 0 := sub_ne_zero.mpr (by exact_mod_cast hbc)
  have f1 : ((a : ℤ) - b) * (α * (a + b) + β) = 0 := by linear_combination ea - eb
  have f2 : ((a : ℤ) - c) * (α * (a + c) + β) = 0 := by linear_combination ea - ec
  have g1 := (mul_eq_zero.mp f1).resolve_left nab
  have g2 := (mul_eq_zero.mp f2).resolve_left nac
  have f3 : ((b : ℤ) - c) * α = 0 := by linear_combination g1 - g2
  have hα := (mul_eq_zero.mp f3).resolve_left nbc
  rw [hα] at g1
  have hβ : β = 0 := by linarith
  rcases hne with h | h
  · exact h hα
  · exact h hβ

lemma card_roots_pm (S : Finset ℕ) (F : ℕ → ℤ) (α β γ : ℤ) (d : ℕ) (hF : ∀ x ∈ S, F x = α * x ^ 2 + β * x + γ)
    (hne : α ≠ 0 ∨ β ≠ 0) : (S.filter (fun x => F x = d ∨ F x = -d)).card ≤ 4 := by
  rw [filter_or]
  refine (card_union_le _ _).trans ?_
  have := card_roots_le_two S F α β γ d hF hne
  have := card_roots_le_two S F α β γ (-d) hF hne
  omega

end DodAngles.GDec
