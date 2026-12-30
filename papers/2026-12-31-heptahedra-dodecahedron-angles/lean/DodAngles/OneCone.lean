module

public import DodAngles.Identity

@[expose] public section

/-!
# Lemma 4 of the paper: two different rays of one closed middle cone share a class only in a mirror plane

For a middle cone with projected corners `U1, U2, U3` (exact, in `ℤ[φ]³`) and triples `t, t'` with entries `≥ 0`, if
`t1 U1 + t2 U2 + t3 U3` and `t'1 U1 + t'2 U2 + t'3 U3` point the same way round the axis and `t, t'` are not proportional
(`t × t' ≠ 0`), then both lie in a mirror plane through the axis (`inMirror`: parallel to one of the six mirror
directions `bdG`).

Proof. The cross product of the two vectors is 0. Its product with the axis vector `A` is
`Σ_k w_k s_k` with `w = t × t'` and `s_k = (U_i × U_j) · A ∈ ℤ[φ]`; writing `s_k = a_k + b_k φ` gives `a · w = b · w = 0`,
so `w × e = 0` for the integer vector `e = a × b` (`e ≠ 0` for each cone, kernel check). As `t · w = t' · w = 0` and
`w ≠ 0`, `e · t = e · t' = 0`: both triples lie on the cone's special plane. The kernel checks, cone by cone, that `e`
has all entries of one sign (no triple `≥ 0` other than 0: 24 cones), or is `(0, 0, c)` or `(0, c, 0)` with the two
remaining corners in one mirror plane (a wall: 12 cones), or `(0, c, -c)` with `U1` and `U2 + U3` in one mirror plane
(the segment `β = γ`: 12 cones).

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

/-- The indices of the 12 axis cones and of the 48 middle cones. -/
def axI : List ℕ := axisIdx.map (·.1)
def midI : List ℕ := (List.range 60).filter (fun i => !(axI.contains i))
/-- The 48 projected middle cones. -/
def midT : List Tet := midI.map (fun i => PB.getD i zT)

lemma midT_length : midT.length = 48 := by decide

/-- `X` lies in a mirror plane through the axis: parallel to one of the six mirror directions. -/
def inMirror (X : ZV) : Prop := ∃ b ∈ bdG, zvCross X b = zvZero

/-- `(U × V) · A`. -/
def sA (U V : ZV) : ZP := zvDot (zvCross U V) dA

/-- The integer vector `e = a × b` of a cone, `s_k = a_k + b_k φ`. -/
def eVec (T : Tet) : ℤ × ℤ × ℤ :=
  let d1 := sA T.2.1 T.2.2
  let d2 := sA T.2.2 T.1
  let d3 := sA T.1 T.2.1
  (d2.1 * d3.2 - d3.1 * d2.2, d3.1 * d1.2 - d1.1 * d3.2, d1.1 * d2.2 - d2.1 * d1.2)

def mir2 (U V : ZV) : Bool := bdG.any (fun b => decide (zvCross U b = zvZero) && decide (zvCross V b = zvZero))

/-- The finite fact of Lemma 4 for one cone. -/
def cert4 (T : Tet) : Bool :=
  let e := eVec T
  !(decide (e = (0, 0, 0))) &&
  ((decide (0 < e.1) && decide (0 < e.2.1) && decide (0 < e.2.2)) ||
   (decide (e.1 < 0) && decide (e.2.1 < 0) && decide (e.2.2 < 0)) ||
   (decide (e.1 = 0) && decide (e.2.1 = 0) && mir2 T.1 T.2.1) ||
   (decide (e.1 = 0) && decide (e.2.2 = 0) && mir2 T.1 T.2.2) ||
   (decide (e.1 = 0) && decide (e.2.1 + e.2.2 = 0) && mir2 T.1 (zvAdd T.2.1 T.2.2)))

lemma cert4_all : midT.all cert4 = true := by decide +kernel

/-! ## Algebra -/

/-- `t × t'` over the integers. -/
def crossN (t t' : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ :=
  ((t.2.1 : ℤ) * t'.2.2 - (t.2.2 : ℤ) * t'.2.1, (t.2.2 : ℤ) * t'.1 - (t.1 : ℤ) * t'.2.2,
    (t.1 : ℤ) * t'.2.1 - (t.2.1 : ℤ) * t'.1)

set_option maxRecDepth 20000 in
lemma dot_cross_lin (T : Tet) (t t' : ℕ × ℕ × ℕ) :
    zvDot (zvCross (lin3n T t) (lin3n T t')) dA =
      (((crossN t t').1 * (sA T.2.1 T.2.2).1 + (crossN t t').2.1 * (sA T.2.2 T.1).1 +
          (crossN t t').2.2 * (sA T.1 T.2.1).1),
        ((crossN t t').1 * (sA T.2.1 T.2.2).2 + (crossN t t').2.1 * (sA T.2.2 T.1).2 +
          (crossN t t').2.2 * (sA T.1 T.2.1).2)) := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨x, y, z⟩ := t
  obtain ⟨x', y', z'⟩ := t'
  unfold sA
  generalize hA : dA = A
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := A
  simp only [sA, crossN, lin3n, lin, zvDot, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  constructor <;> ring

lemma cross_lin (T : Tet) (t : ℕ × ℕ × ℕ) (b : ZV) :
    zvCross (lin3n T t) b = lin3n (zvCross T.1 b, zvCross T.2.1 b, zvCross T.2.2 b) t := by
  obtain ⟨⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩, ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩, ⟨⟨c1, c2⟩, ⟨c3, c4⟩, ⟨c5, c6⟩⟩⟩ := T
  obtain ⟨x, y, z⟩ := t
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := b
  simp only [lin3n, lin, zvCross, zvAdd, zvZsmul, zpAdd, zpSub, zpMul, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma cross_add (U V b : ZV) : zvCross (zvAdd U V) b = zvAdd (zvCross U b) (zvCross V b) := by
  obtain ⟨⟨a1, a2⟩, ⟨a3, a4⟩, ⟨a5, a6⟩⟩ := U
  obtain ⟨⟨b1, b2⟩, ⟨b3, b4⟩, ⟨b5, b6⟩⟩ := V
  obtain ⟨⟨d1, d2⟩, ⟨d3, d4⟩, ⟨d5, d6⟩⟩ := b
  simp only [zvCross, zvAdd, zpAdd, zpSub, zpMul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma lin_zero (T : Tet) : lin3n T (0, 0, 0) = zvZero := by zvring'

/-- From `a · w = b · w = 0` and `w ≠ 0`, `(a × b) · t = 0` for any `t` with `t · w = 0`
(`w_k ((a × b) · t) = e_k (t · w) + (w · b)(t × a)_k - (w · a)(t × b)_k`). -/
lemma dot_e_zero (a1 a2 a3 b1 b2 b3 w1 w2 w3 t1 t2 t3 : ℤ)
    (ha : w1 * a1 + w2 * a2 + w3 * a3 = 0) (hb : w1 * b1 + w2 * b2 + w3 * b3 = 0)
    (htw : t1 * w1 + t2 * w2 + t3 * w3 = 0) (hw : (w1, w2, w3) ≠ (0, 0, 0)) :
    t1 * (a2 * b3 - a3 * b2) + t2 * (a3 * b1 - a1 * b3) + t3 * (a1 * b2 - a2 * b1) = 0 := by
  set E := t1 * (a2 * b3 - a3 * b2) + t2 * (a3 * b1 - a1 * b3) + t3 * (a1 * b2 - a2 * b1) with hE
  have h1 : w1 * E = 0 := by
    rw [hE]
    linear_combination (a2 * b3 - a3 * b2) * htw + (t2 * a3 - t3 * a2) * hb - (t2 * b3 - t3 * b2) * ha
  have h2 : w2 * E = 0 := by
    rw [hE]
    linear_combination (a3 * b1 - a1 * b3) * htw + (t3 * a1 - t1 * a3) * hb - (t3 * b1 - t1 * b3) * ha
  have h3 : w3 * E = 0 := by
    rw [hE]
    linear_combination (a1 * b2 - a2 * b1) * htw + (t1 * a2 - t2 * a1) * hb - (t1 * b2 - t2 * b1) * ha
  by_contra hE0
  apply hw
  simp only [Prod.mk.injEq]
  exact ⟨(mul_eq_zero.mp h1).resolve_right hE0, (mul_eq_zero.mp h2).resolve_right hE0,
    (mul_eq_zero.mp h3).resolve_right hE0⟩

lemma lin_qq (C1 C2 C3 : ZV) (p q : ℕ) :
    lin3n (C1, C2, C3) (p, q, q) = zvAdd (zvZsmul p C1) (zvZsmul q (zvAdd C2 C3)) := by zvring'

lemma zero_comb (p q : ℕ) : zvAdd (zvZsmul p zvZero) (zvZsmul q zvZero) = zvZero := by zvring'

lemma nonneg_zero {p q r : ℕ} {e1 e2 e3 : ℤ} (h1 : 0 < e1) (h2 : 0 < e2) (h3 : 0 < e3)
    (hs : (p : ℤ) * e1 + q * e2 + r * e3 = 0) : p = 0 ∧ q = 0 ∧ r = 0 := by
  have i1 : 0 ≤ (p : ℤ) * e1 := mul_nonneg (by positivity) h1.le
  have i2 : 0 ≤ (q : ℤ) * e2 := mul_nonneg (by positivity) h2.le
  have i3 : 0 ≤ (r : ℤ) * e3 := mul_nonneg (by positivity) h3.le
  have j1 : (p : ℤ) * e1 = 0 := by linarith
  have j2 : (q : ℤ) * e2 = 0 := by linarith
  have j3 : (r : ℤ) * e3 = 0 := by linarith
  refine ⟨?_, ?_, ?_⟩
  · exact_mod_cast (mul_eq_zero.mp j1).resolve_right h1.ne'
  · exact_mod_cast (mul_eq_zero.mp j2).resolve_right h2.ne'
  · exact_mod_cast (mul_eq_zero.mp j3).resolve_right h3.ne'

/-- A triple `≥ 0` on the special plane of a cone that passes `cert4` gives a point in a mirror plane (or the point 0). -/
lemma key4 {T : Tet} {e : ℤ × ℤ × ℤ} (hnz : ¬ e = (0, 0, 0))
    (hc : (0 < e.1 ∧ 0 < e.2.1) ∧ 0 < e.2.2 ∨ (e.1 < 0 ∧ e.2.1 < 0) ∧ e.2.2 < 0 ∨
      (e.1 = 0 ∧ e.2.1 = 0) ∧ mir2 T.1 T.2.1 = true ∨ (e.1 = 0 ∧ e.2.2 = 0) ∧ mir2 T.1 T.2.2 = true ∨
      (e.1 = 0 ∧ e.2.1 + e.2.2 = 0) ∧ mir2 T.1 (zvAdd T.2.1 T.2.2) = true)
    (p q r : ℕ) (hs : (p : ℤ) * e.1 + q * e.2.1 + r * e.2.2 = 0) (h0 : lin3n T (p, q, r) ≠ zvZero) :
    inMirror (lin3n T (p, q, r)) := by
  obtain ⟨e1, e2, e3⟩ := e
  simp only [Prod.mk.injEq, not_and] at hnz
  simp only at hc hs
  rcases hc with ⟨⟨h1, h2⟩, h3⟩ | ⟨⟨h1, h2⟩, h3⟩ | ⟨⟨h1, h2⟩, hm⟩ | ⟨⟨h1, h2⟩, hm⟩ | ⟨⟨h1, h2⟩, hm⟩
  · obtain ⟨rfl, rfl, rfl⟩ := nonneg_zero h1 h2 h3 hs
    exact absurd (lin_zero T) h0
  · have hs' : (p : ℤ) * (-e1) + q * (-e2) + r * (-e3) = 0 := by linarith
    obtain ⟨rfl, rfl, rfl⟩ := nonneg_zero (by linarith) (by linarith) (by linarith) hs'
    exact absurd (lin_zero T) h0
  all_goals obtain ⟨b, hb, hb2⟩ := List.any_eq_true.mp hm
  all_goals simp only [Bool.and_eq_true, decide_eq_true_eq] at hb2
  all_goals refine ⟨b, hb, ?_⟩
  all_goals obtain ⟨T1, T2, T3⟩ := T
  all_goals simp only at hb2
  · subst h1 h2
    have he3 : e3 ≠ 0 := hnz rfl rfl
    have hr : r = 0 := by
      have : (r : ℤ) * e3 = 0 := by linarith
      exact_mod_cast (mul_eq_zero.mp this).resolve_right he3
    subst hr
    rw [cross_lin]
    simp only [hb2.1, hb2.2]
    zvring'
  · subst h1 h2
    have he2 : e2 ≠ 0 := fun h => hnz rfl h rfl
    have hq : q = 0 := by
      have : (q : ℤ) * e2 = 0 := by linarith
      exact_mod_cast (mul_eq_zero.mp this).resolve_right he2
    subst hq
    rw [cross_lin]
    simp only [hb2.1, hb2.2]
    zvring'
  · subst h1
    have he2 : e2 ≠ 0 := by intro h; exact hnz rfl h (by linarith)
    have hqr : q = r := by
      have h3 : e3 = -e2 := by linarith
      rw [h3] at hs
      have : ((q : ℤ) - r) * e2 = 0 := by linear_combination hs
      have := (mul_eq_zero.mp this).resolve_right he2
      omega
    subst hqr
    rw [cross_lin, lin_qq, ← cross_add, hb2.1, hb2.2, zero_comb]

/-- **Lemma 4.** Two non-proportional triples `t, t'` (entries `≥ 0`) of one middle cone whose points point the same way
round the axis both lie in a mirror plane. -/
theorem one_cone {T : Tet} (hT : T ∈ midT) {t t' : ℕ × ℕ × ℕ} (h : sameDir (lin3n T t) (lin3n T t'))
    (hd : crossN t t' ≠ (0, 0, 0)) : inMirror (lin3n T t) ∧ inMirror (lin3n T t') := by
  have hc := List.all_eq_true.mp cert4_all T hT
  have hdot := dot_cross_lin T t t'
  rw [h.1] at hdot
  simp only [zvDot, zvZero, zpAdd, zpMul, Prod.mk.injEq] at hdot
  obtain ⟨ha, hb⟩ := hdot
  have ha' := ha.symm
  have hb' := hb.symm
  have hne := sd_ne h
  obtain ⟨x, y, z⟩ := t
  obtain ⟨x', y', z'⟩ := t'
  have et := dot_e_zero _ _ _ _ _ _ _ _ _ (x : ℤ) y z ha' hb' (by simp only [crossN]; ring) hd
  have et' := dot_e_zero _ _ _ _ _ _ _ _ _ (x' : ℤ) y' z' ha' hb' (by simp only [crossN]; ring) hd
  have e1 : (x : ℤ) * (eVec T).1 + y * (eVec T).2.1 + z * (eVec T).2.2 = 0 := by
    simp only [eVec]; linarith
  have e1' : (x' : ℤ) * (eVec T).1 + y' * (eVec T).2.1 + z' * (eVec T).2.2 = 0 := by
    simp only [eVec]; linarith
  simp only [cert4, Bool.and_eq_true, Bool.or_eq_true, Bool.not_eq_true', decide_eq_true_eq,
    decide_eq_false_iff_not] at hc
  obtain ⟨hnz, hc⟩ := hc
  simp only [or_assoc] at hc
  exact ⟨key4 hnz hc x y z e1 hne.1, key4 hnz hc x' y' z' e1' hne.2⟩

end DodAngles
