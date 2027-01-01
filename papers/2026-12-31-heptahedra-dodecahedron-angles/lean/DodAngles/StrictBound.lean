module

public import DodAngles.Real
public import DodAngles.Symmetry

@[expose] public section

/-!
# The bound is never reached: `a(n) + 12 ≤ F(n)` for every whole shell `n ≥ 1`

One coincidence is present at every whole shell `n ≥ 1`: the middle `(1, 1)` of one wall of a middle cone (level 2, and 2
divides `n` or `n + 1`) points the same way round the axis as a corner ray of another middle cone (`fixed_pair`; corner
rays are present at every shell). In coordinates (`fixed_pair_real`): the edge from
`P = (1, 1, 1)` to `Q = (0, 1/φ, φ)`, its middle, and the corner `E = (-1, 1, 1)`, with `P + Q = φ E + φ A`.
So `X(n) ≥ 1`, that is `a(n) < F(n)`; with `12 ∣ a(n)` and `12 ∣ F(n)`, `X(n) ≥ 12`.

With Claude (Anthropic).
-/

open HeptaAngles HeptaFormula HeptaFormula.Dod

namespace DodAngles

/-- A wall middle and a corner ray of the list, different vectors with the same direction. -/
lemma fixed_pair : ∃ g ∈ regG, ∃ U ∈ edgeG, Dod.comb g (1, 1) ≠ U ∧ sameDir (Dod.comb g (1, 1)) U := by
  have h : regG.any (fun g => edgeG.any (fun U =>
      decide (Dod.comb g (1, 1) ≠ U) && decide (sameDir (Dod.comb g (1, 1)) U))) = true := by decide +kernel
  obtain ⟨g, hg, h⟩ := List.any_eq_true.mp h
  obtain ⟨U, hU, h⟩ := List.any_eq_true.mp h
  rw [Bool.and_eq_true, decide_eq_true_eq, decide_eq_true_eq] at h
  exact ⟨g, hg, U, hU, h⟩

/-- One such pair in real 3-space: twice the edge middle `P + Q` is a positive multiple of the corner `E = (-1, 1, 1)` plus
a multiple of `A`, so both have the same direction round the axis. -/
lemma fixed_pair_real : (![1, 1, 1] + ![0, 1 / Real.goldenRatio, Real.goldenRatio] : HeptaShells.P3) =
    Real.goldenRatio • ![-1, 1, 1] + Real.goldenRatio • HeptaShells.dodecahedron.axis := by
  have q := gsq
  rw [axis_eq, ginv]
  apply vec_ext
  · simp; linear_combination -q
  · simp
  · simp; linear_combination -q

/-- **`X(n) ≥ 1` for every whole shell `n ≥ 1`.** -/
theorem X_pos {n : ℕ} (hn : 1 ≤ n) : 1 ≤ X n := by
  obtain ⟨g, hg, U, hU, hne, hsd⟩ := fixed_pair
  have h11 : (1, 1) ∈ wallSec n :=
    (HeptaFormula.Ico.mem_wallSec hn).mpr ⟨le_refl _, le_refl _, by norm_num, by unfold wallPres; omega⟩
  have m1 : Dod.comb g (1, 1) ∈ covL n := by
    simp only [covL, List.mem_append, List.mem_flatMap, List.mem_map, Finset.mem_toList]
    exact Or.inl (Or.inl (Or.inl (Or.inr ⟨g, hg, (1, 1), h11, rfl⟩)))
  have m2 : U ∈ covL n := by
    simp only [covL, List.mem_append]
    exact Or.inl (Or.inl (Or.inl (Or.inl (Or.inr hU))))
  have hk : dirKey (Dod.comb g (1, 1)) = dirKey U := (dirKey_eq_iff (covL_ne m1) (covL_ne m2)).mpr hsd
  have hlt : classes n < (covL n).length := by
    refine lt_of_le_of_ne (classes_le n) fun e => hne ?_
    have hnd : ((covL n).map dirKey).Nodup := by
      rw [← Multiset.coe_nodup, ← Multiset.toFinset_card_eq_card_iff_nodup]
      unfold classes at e
      simpa using e
    exact List.inj_on_of_nodup_map hnd m1 m2 hk
  unfold X
  omega

open HeptaShells

/-- **The bound is strict for every whole shell `n ≥ 1`.** -/
theorem dodecahedron_lt_bound (n : ℕ) (hn : 1 ≤ n) :
    (angleCount HeptaShells.dodecahedron n : ℤ) < dodecahedronBound n := by
  have h := dodecahedron_identity hn
  have hX := X_pos hn
  omega

/-- `F(n)` is divisible by 12 for `n ≥ 1`. -/
theorem twelve_dvd_bound (n : ℕ) (hn : 1 ≤ n) : (12 : ℤ) ∣ dodecahedronBound n := by
  unfold dodecahedronBound
  rw [ite_eq_right (show n ≠ 0 by omega)]
  generalize (((∑ m ∈ Finset.Icc 2 (n + 1), m.totient) +
    ∑ m ∈ (Finset.Icc (n + 2) (2 * n + 3)).filter Odd, m.totient : ℕ) : ℤ) = S
  generalize ((n : ℤ)) ^ 2 = N
  rcases Nat.even_or_odd n with he | ho
  · rw [he.neg_one_pow]
    obtain ⟨k, hk⟩ := he
    split_ifs <;> omega
  · rw [ho.neg_one_pow]
    obtain ⟨k, hk⟩ := ho
    split_ifs <;> omega

/-- **`X(n)` is divisible by 12 for every whole shell `n ≥ 1`.** -/
theorem twelve_dvd_X (n : ℕ) (hn : 1 ≤ n) : 12 ∣ X n := by
  have h := dodecahedron_identity hn
  have h1 := twelve_dvd_angleCount n hn
  have h2 := twelve_dvd_bound n hn
  omega

/-- **`a(n) + 12 ≤ F(n)` for every whole shell `n ≥ 1`.** -/
theorem dodecahedron_add_twelve_le_bound (n : ℕ) (hn : 1 ≤ n) :
    (angleCount HeptaShells.dodecahedron n : ℤ) + 12 ≤ dodecahedronBound n := by
  have h := dodecahedron_identity hn
  have h1 := twelve_dvd_X n hn
  have h2 := X_pos hn
  omega

end DodAngles
