import DodAngles.GDChild
import DodAngles.GDLin
import DodAngles.GoldenCov
import DodAngles.AnDef

/-! # Children of the designated positions, generic part

`rep n t`: a listed multiple `k t ∈ posNC n` of a present primitive triple `t` with positive entries (Proposition 2,
`presence`); distinct primitive triples have distinct representatives. Keys are kept by positive multiples and by the
factor `dφ` of the golden identities. -/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles.GDec

/-- `k t`. -/
def kmul (k : ℕ) (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (k * t.1, k * t.2.1, k * t.2.2)

open Classical in
/-- The listed representative of a ray at whole shell `n`. -/
noncomputable def rep (n : ℕ) (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ :=
  if h : ∃ k, 0 < k ∧ kmul k t ∈ posNC n then kmul (Nat.find h) t else (0, 0, 0)

/-- Presence of a primitive triple with positive entries gives a listed multiple. -/
lemma exists_mul {n : ℕ} (hn : 1 ≤ n) {t : ℕ × ℕ × ℕ} (h1 : 1 ≤ t.1) (h2 : 1 ≤ t.2.1) (h3 : 1 ≤ t.2.2)
    (hp : Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1) (hpr : AnDef.pres n t) : ∃ k, 0 < k ∧ kmul k t ∈ posNC n := by
  obtain ⟨a, b, c⟩ := t
  obtain ⟨k, hk, hm⟩ := (presence hn hp).mpr ((AnDef.pres_iff n a b c).mp hpr)
  refine ⟨k, hk, ?_⟩
  rw [kmul, mem_posNC_mk]
  exact ⟨Nat.mul_pos hk h1, Nat.mul_pos hk h2, Nat.mul_pos hk h3, (wcoef_iff n _ _ _).mp hm⟩

lemma rep_spec {n : ℕ} {t : ℕ × ℕ × ℕ} (h : ∃ k, 0 < k ∧ kmul k t ∈ posNC n) :
    ∃ k, 0 < k ∧ rep n t = kmul k t ∧ rep n t ∈ posNC n := by
  classical
  have hs := Nat.find_spec h
  refine ⟨Nat.find h, hs.1, ?_, ?_⟩ <;> simp only [rep, dif_pos h]
  exact hs.2

lemma gcd_kmul (k : ℕ) (t : ℕ × ℕ × ℕ) :
    Nat.gcd (kmul k t).1 (Nat.gcd (kmul k t).2.1 (kmul k t).2.2) = k * Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) := by
  show Nat.gcd (k * t.1) (Nat.gcd (k * t.2.1) (k * t.2.2)) = _
  rw [Nat.gcd_mul_left, Nat.gcd_mul_left]

/-- Distinct primitive triples have distinct multiples. -/
lemma kmul_inj {k k' : ℕ} {t t' : ℕ × ℕ × ℕ} (hk : 0 < k) (ht : Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1)
    (ht' : Nat.gcd t'.1 (Nat.gcd t'.2.1 t'.2.2) = 1) (h : kmul k t = kmul k' t') : t = t' := by
  have e : Nat.gcd (kmul k t).1 (Nat.gcd (kmul k t).2.1 (kmul k t).2.2) =
      Nat.gcd (kmul k' t').1 (Nat.gcd (kmul k' t').2.1 (kmul k' t').2.2) := by rw [h]
  rw [gcd_kmul, gcd_kmul, ht, ht', mul_one, mul_one] at e
  subst e
  obtain ⟨a, b, c⟩ := t
  obtain ⟨a', b', c'⟩ := t'
  simp only [kmul, Prod.mk.injEq] at h
  obtain ⟨h1, h2, h3⟩ := h
  rw [Nat.mul_left_cancel hk h1, Nat.mul_left_cancel hk h2, Nat.mul_left_cancel hk h3]

lemma lin_kmul (T : Tet) (k : ℕ) (t : ℕ × ℕ × ℕ) : lin3n T (kmul k t) = zvZsmul k (lin3n T t) := by
  obtain ⟨a, b, c⟩ := t
  exact GoldenCov.lin_smul T k a b c

/-- A positive multiple keeps the key. -/
lemma key_kmul (T : Tet) {k : ℕ} (hk : 0 < k) (t : ℕ × ℕ × ℕ) (hne : lin3n T (kmul k t) ≠ zvZero) :
    dirKey (lin3n T (kmul k t)) = dirKey (lin3n T t) := by
  have hv : lin3n T t ≠ zvZero := by
    intro h0; apply hne; rw [lin_kmul, h0]; simp [zvZsmul, zpZsmul, zvZero]
  rw [lin_kmul, GoldenCov.dirKey_smul _ hv _ hk]

/-- The factor `dφ` keeps the key. -/
lemma key_golden {v w : ZV} {d : ℕ} (hd : 0 < d) (h : w = GoldenA.zvMulZP (0, d) v) (hv : v ≠ zvZero) :
    dirKey w = dirKey v := by
  have hpar : Par v w := by
    refine ⟨d * Real.goldenRatio, by positivity, ?_, ?_, ?_⟩ <;>
      rw [h] <;> simp only [GoldenA.zvMulZP, ev_mul] <;> simp [ev]
  have hw : w ≠ zvZero := by
    intro hw0
    obtain ⟨t, ht, h1, h2, h3⟩ := hpar
    rw [hw0] at h1 h2 h3
    simp only [zvZero, ev_zero] at h1 h2 h3
    exact hv ((zv_eq_zero_iff _).2 ⟨by nlinarith [mul_eq_zero.1 h1.symm], by nlinarith [mul_eq_zero.1 h2.symm],
      by nlinarith [mul_eq_zero.1 h3.symm]⟩)
  exact ((dirKey_eq_iff hv hw).2 ((sameDir_iff_par hv).2 hpar)).symm

end DodAngles.GDec
