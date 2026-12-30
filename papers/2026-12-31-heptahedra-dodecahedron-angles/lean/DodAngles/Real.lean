module

public import Solution
public import DodAngles.Identity

@[expose] public section

/-!
# Theorem 2 for the real definitions of the entry: `a(n) = F(n) - X(n)`, `X(n) ≥ 0`

`angleCount dodecahedron n` and `dodecahedronBound n` are the definitions of `Challenge.lean` (real 3-space) of the
entry "Angles Round the Axis, Shell by Shell" (branch v2-with-dodecahedron, commit effb858). `DodAngles.X n` is the
number of coincidences among the `F(n)` listed covering rays of the exact model (`DodAngles.Identity`). The bridge
`Bridge.real_dod` of the entry carries the exact identity to the real count.

With Claude (Anthropic).
-/

namespace DodAngles

open HeptaShells

/-- **Theorem 2: for every whole shell `n ≥ 1`, `a(n) = F(n) − X(n)` with `X(n) ≥ 0` a natural number.** -/
theorem dodecahedron_identity {n : ℕ} (hn : 1 ≤ n) :
    (angleCount dodecahedron n : ℤ) = dodecahedronBound n - (X n : ℤ) := by
  rw [Bridge.real_dod]
  have h := aw_add_X hn
  have hpsi : HeptaFormula.psi n = (∑ m ∈ Finset.Icc 2 (n + 1), m.totient) +
      ∑ m ∈ (Finset.Icc (n + 2) (2 * n + 3)).filter Odd, m.totient := by
    unfold HeptaFormula.psi
    rw [Bridge.phiSum_any]
    unfold HeptaFormula.phiSum
    rw [Bridge.listSum_eq Nat.totient (n + 2) (2 * n + 3) _ Odd Bridge.odd_iff]
  unfold HeptaFormula.Dod.fDb at h
  rw [hpsi] at h
  have hsq : 216 * n * n = 216 * (n * n) := by ring
  rw [hsq] at h
  unfold dodecahedronBound
  rw [if_neg (show n ≠ 0 by omega)]
  generalize HeptaAngles.aw HeptaAngles.dodecahedron n = A at h ⊢
  generalize X n = Y at h ⊢
  generalize (∑ m ∈ Finset.Icc 2 (n + 1), m.totient) + ∑ m ∈ (Finset.Icc (n + 2) (2 * n + 3)).filter Odd, m.totient
    = S at h ⊢
  have hN : ((n : ℤ)) ^ 2 = ((n * n : ℕ) : ℤ) := by push_cast; ring
  rw [hN]
  generalize n * n = N at h ⊢
  rcases Nat.even_or_odd n with he | ho
  · rw [he.neg_one_pow]
    have h2 : n % 2 = 0 := Nat.even_iff.mp he
    by_cases h3 : 3 ∣ n
    · have h3' : n % 3 = 0 := Nat.dvd_iff_mod_eq_zero.mp h3
      simp only [h2, h3', h3, if_true] at h ⊢; omega
    · have h3' : ¬ n % 3 = 0 := fun e => h3 (Nat.dvd_iff_mod_eq_zero.mpr e)
      simp only [h2, h3', h3, if_true, if_false] at h ⊢; omega
  · rw [ho.neg_one_pow]
    have h2 : ¬ n % 2 = 0 := by have := Nat.odd_iff.mp ho; omega
    by_cases h3 : 3 ∣ n
    · have h3' : n % 3 = 0 := Nat.dvd_iff_mod_eq_zero.mp h3
      simp only [h2, h3', h3, if_true, if_false] at h ⊢; omega
    · have h3' : ¬ n % 3 = 0 := fun e => h3 (Nat.dvd_iff_mod_eq_zero.mpr e)
      simp only [h2, h3', h3, if_false] at h ⊢; omega

/-- `X(n) = Σ over the classes of (listed rays in the class − 1)`, and `a(n) = F(n) − Σ (r(c) − 1)`. -/
theorem dodecahedron_identity_sum {n : ℕ} (hn : 1 ≤ n) :
    (angleCount dodecahedron n : ℤ) =
      dodecahedronBound n - ((∑ k ∈ (keysM n).toFinset, ((keysM n).count k - 1) : ℕ) : ℤ) := by
  rw [← X_eq_sum]; exact dodecahedron_identity hn

/-- The values `X(1), ..., X(13)` = 36, 72, 132, 204, 180, 348, 456, 420, 456, 576, 480, 684, 552, from the identity, the
terms `dodecahedron_terms` and `F(n)` (computed by the kernel). -/
theorem dodecahedron_X_values : (List.range 13).map (fun k => X (k + 1)) =
    [36, 72, 132, 204, 180, 348, 456, 420, 456, 576, 480, 684, 552] := by
  have hF : ∀ k < 13, X (k + 1) = HeptaFormula.Dod.fDb (k + 1) - angleCount dodecahedron (k + 1) := by
    intro k _
    have h := aw_add_X (n := k + 1) (by omega)
    rw [Bridge.real_dod]; omega
  have ht := dodecahedron_terms
  have e : List.range 13 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12] := by decide
  have e14 : List.range 14 = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13] := by decide
  rw [e14] at ht
  simp only [List.map_cons, List.map_nil, List.cons.injEq] at ht
  obtain ⟨-, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, -⟩ := ht
  rw [e]
  simp only [List.map_cons, List.map_nil]
  rw [hF 0 (by norm_num), hF 1 (by norm_num), hF 2 (by norm_num), hF 3 (by norm_num), hF 4 (by norm_num),
    hF 5 (by norm_num), hF 6 (by norm_num), hF 7 (by norm_num), hF 8 (by norm_num), hF 9 (by norm_num),
    hF 10 (by norm_num), hF 11 (by norm_num), hF 12 (by norm_num)]
  simp only [Nat.reduceAdd, t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13]
  decide +kernel

/-- `X(n) > 0` at whole shell 1: the bound is not the count (`a(1) = 648 < F(1) = 684`). -/
theorem dodecahedron_X_one : X 1 = 36 := by
  have h := dodecahedron_X_values
  simp only [List.range_succ, List.range_zero, List.nil_append, List.map_append, List.map_cons, List.map_nil,
    List.cons_append, List.nil_append, List.cons.injEq] at h
  exact h.1

end DodAngles
