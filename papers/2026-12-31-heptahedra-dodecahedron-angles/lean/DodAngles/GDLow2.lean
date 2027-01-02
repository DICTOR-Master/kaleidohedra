import DodAngles.GDLow1
import DodAngles.BnDef

/-! # Children of the linear positions (generic)

A linear position: a half cone listed as `H` (`lin3n H (b, a, c) = lin3n C (a, b, c)`, `C` the cone), a full cone `D`,
the map `A` or `B`, and the exchanges of the last two entries on input and output, with the golden identity
`W_D(σ_out(M t)) = 3φ · W_C(σ_in t)` on the window. Each triple counted by `A(n)` (or `B(n)`) gives a listed triple of
`H` (its child) and a listed triple of `D` with the same key. -/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles.GDec

def sw23 (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (t.1, t.2.2, t.2.1)
def sw01 (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (t.2.1, t.1, t.2.2)
def pm (b : Bool) (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := if b then sw23 t else t

/-- The map `B` on triples. -/
def mapB (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (4 * t.1 + 10 * t.2.2, t.1 + 3 * t.2.1 - 2 * t.2.2, 3 * t.2.1 - 3 * t.2.2)

def mp (isB : Bool) : ℕ × ℕ × ℕ → ℕ × ℕ × ℕ := if isB then mapB else Construction.mapA
def pp (isB : Bool) : ℕ × ℕ × ℕ → ℕ × ℕ × ℕ := if isB then BnDef.pB else AnDef.pA

lemma pm_kmul (b : Bool) (k : ℕ) (t : ℕ × ℕ × ℕ) : pm b (kmul k t) = kmul k (pm b t) := by
  cases b <;> rfl

lemma gcd3_pm (b : Bool) (t : ℕ × ℕ × ℕ) :
    Nat.gcd (pm b t).1 (Nat.gcd (pm b t).2.1 (pm b t).2.2) = Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) := by
  cases b
  · rfl
  · show Nat.gcd t.1 (Nat.gcd t.2.2 t.2.1) = _; rw [Nat.gcd_comm t.2.2]

lemma pres_pm (b : Bool) (n : ℕ) (t : ℕ × ℕ × ℕ) : AnDef.pres n (pm b t) ↔ AnDef.pres n t := by
  cases b
  · rfl
  · obtain ⟨a, x, y⟩ := t
    show AnDef.pres n (a, y, x) ↔ AnDef.pres n (a, x, y)
    rw [AnDef.pres_iff, AnDef.pres_iff]
    have e : a + y + x = a + x + y := by ring
    have o : odd1 a y x ↔ odd1 a x y := by unfold odd1; omega
    rw [e, o]; tauto

lemma posNC_sw01 {n : ℕ} {t : ℕ × ℕ × ℕ} (h : t ∈ posNC n) : sw01 t ∈ posNC n := by
  obtain ⟨a, b, c⟩ := t
  show (b, a, c) ∈ posNC n
  rw [mem_posNC_mk] at h ⊢
  obtain ⟨h1, h2, h3, h⟩ := h
  refine ⟨h2, h1, h3, ?_⟩
  unfold NC odd1 at h ⊢
  have e : b + a + c = a + b + c := by ring
  rw [e]; omega

/-- A triple with positive entries is its content times its primitive triple. -/
lemma prim_facts (e : ℕ × ℕ × ℕ) (h1 : 1 ≤ e.1) (h2 : 1 ≤ e.2.1) (h3 : 1 ≤ e.2.2) :
    e = kmul (cont e) (prim e) ∧ 0 < cont e ∧ 1 ≤ (prim e).1 ∧ 1 ≤ (prim e).2.1 ∧ 1 ≤ (prim e).2.2 ∧
      Nat.gcd (prim e).1 (Nat.gcd (prim e).2.1 (prim e).2.2) = 1 := by
  obtain ⟨d1, d2, d3⟩ := cont_dvd e
  obtain ⟨m1, m2, m3⟩ := cont_mul_prim e
  have hg : 0 < cont e := Nat.gcd_pos_of_pos_left _ h1
  refine ⟨?_, hg, ?_, ?_, ?_, ?_⟩
  · obtain ⟨a, b, c⟩ := e
    simp only [kmul] at m1 m2 m3 ⊢
    rw [m1, m2, m3]
  · exact Nat.div_pos (Nat.le_of_dvd h1 d1) hg
  · exact Nat.div_pos (Nat.le_of_dvd h2 d2) hg
  · exact Nat.div_pos (Nat.le_of_dvd h3 d3) hg
  · have hbc : cont e ∣ Nat.gcd e.2.1 e.2.2 := Nat.gcd_dvd_right _ _
    show Nat.gcd (e.1 / cont e) (Nat.gcd (e.2.1 / cont e) (e.2.2 / cont e)) = 1
    rw [Nat.gcd_div d2 d3, Nat.gcd_div d1 hbc]
    exact Nat.div_self hg

lemma intgcd3 (a b c : ℕ) : Lemma7.cont ((a : ℤ), (b : ℤ), (c : ℤ)) = cont (a, b, c) := by
  simp only [Lemma7.cont, cont, Int.gcd_natCast_natCast]

lemma pA_eq (t : ℕ × ℕ × ℕ) (hw : AnDef.W t) : AnDef.pA t = prim (Construction.mapA t) := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  have he : Lemma7.entA t = (((Construction.mapA t).1 : ℤ), ((Construction.mapA t).2.1 : ℤ),
      ((Construction.mapA t).2.2 : ℤ)) := by
    simp only [Lemma7.entA, Construction.mapA]
    refine Prod.ext (by push_cast; ring) (Prod.ext ?_ ?_) <;> simp only <;> push_cast [Nat.cast_sub (by omega : 3 * t.2.2 ≤ 3 * t.2.1),
      Nat.cast_sub (by omega : 2 * t.2.2 ≤ 3 * t.2.1)] <;> ring
  simp only [AnDef.pA, prim, he, intgcd3]
  rfl

lemma pB_eq (t : ℕ × ℕ × ℕ) (hw : AnDef.W t) : BnDef.pB t = prim (mapB t) := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  have he : Lemma7.entB t = (((mapB t).1 : ℤ), ((mapB t).2.1 : ℤ), ((mapB t).2.2 : ℤ)) := by
    simp only [Lemma7.entB, mapB]
    refine Prod.ext (by push_cast; ring) (Prod.ext ?_ ?_) <;> simp only <;> push_cast [Nat.cast_sub (by omega : 2 * t.2.2 ≤ t.1 + 3 * t.2.1),
      Nat.cast_sub (by omega : 3 * t.2.2 ≤ 3 * t.2.1)] <;> ring
  simp only [BnDef.pB, prim, he, intgcd3]
  rfl

lemma mp_pos (isB : Bool) (t : ℕ × ℕ × ℕ) (hw : AnDef.W t) :
    1 ≤ (mp isB t).1 ∧ 1 ≤ (mp isB t).2.1 ∧ 1 ≤ (mp isB t).2.2 := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  cases isB <;> simp only [mp, mapB, Construction.mapA, Bool.false_eq_true, if_false, if_true] <;> omega

lemma pp_eq (isB : Bool) (t : ℕ × ℕ × ℕ) (hw : AnDef.W t) : pp isB t = prim (mp isB t) := by
  cases isB
  · simpa [pp, mp] using pA_eq t hw
  · simpa [pp, mp] using pB_eq t hw

end DodAngles.GDec
