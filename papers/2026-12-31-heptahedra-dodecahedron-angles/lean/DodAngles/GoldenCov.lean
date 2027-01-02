import Mathlib
import DodAngles.OneCone
import DodAngles.GoldenA

/-!
# Golden coincidences in the count: `X(n) ≥` the number of triples of the construction

If `S | n` and `S′ = 3S + R | n + 1` (with `gcd(S, S′) = 1`, `3 ∤ R`), then for every triple `t` of the construction
(`Construction.cset`) the listed vectors of whole shell `n` (`covL n`) hold a multiple of the ray of `t` in the half
cone of `PB[4]` (with `b ≠ c`, so off its mirror) and a multiple of the ray of `A t` in the full cone `PB[31]`; the two
have one class key (`GoldenA.golden_key`). Distinct triples give distinct keys: the rays of cone 4 with `b ≠ c` lie in
no mirror plane (`not_inMirror`), so by Lemma 4 (`one_cone`) two of them in one direction are proportional, and two
triples of one level that are proportional are equal. Hence `X(n) ≥ #cset` (`X_ge_cset`), and with
`Construction.card_cset`, `S ≤ 40 (X(n) + 2)` (`X_ge_level`).

With Claude (Anthropic).
-/

open Finset HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles.Construction DodAngles.GoldenA

namespace DodAngles.GoldenCov

/-- The half cone of `PB[4]` as listed (`halfG`: first two corners exchanged). -/
def H4 : Tet := (T4.2.1, T4.1, T4.2.2)

lemma H4_mem : H4 ∈ halfG := by decide +kernel
lemma T31_mem : T31 ∈ fullG := by decide +kernel
lemma T4_mid : T4 ∈ midT := by decide +kernel
lemma bdG_eq : bdG = [((2, -4), (0, 0), (2, 6)), ((5, -5), (15, 0), (0, 5)), ((5, -5), (-15, 0), (0, 5)),
    ((-1, 2), (6, 3), (-1, -3)), ((-10, 10), (0, 0), (0, -10)), ((-1, 2), (-6, -3), (-1, -3))] := by decide +kernel

lemma H4_lin (a b c : ℕ) : lin3n H4 (b, a, c) = lin3n T4 (a, b, c) := by
  simp only [lin3n, lin, H4, T4, zvAdd, zvZsmul, zpAdd, zpZsmul, Prod.mk.injEq]
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma lin_smul (T : Tet) (k a b c : ℕ) : lin3n T (k * a, k * b, k * c) = zvZsmul k (lin3n T (a, b, c)) := by
  simp only [lin3n, lin, zvAdd, zvZsmul, zpAdd, zpZsmul, Prod.mk.injEq]
  push_cast
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> ring

lemma dirKey_smul (v : ZV) (hv : v ≠ zvZero) (k : ℕ) (hk : 0 < k) : dirKey (zvZsmul k v) = dirKey v := by
  have hk' : (0 : ℝ) < ((k : ℤ) : ℝ) := by exact_mod_cast hk
  have hpar : Par v (zvZsmul k v) := ⟨((k : ℤ) : ℝ), hk', by simp [zvZsmul], by simp [zvZsmul], by simp [zvZsmul]⟩
  have hkv : zvZsmul k v ≠ zvZero := by
    intro h0
    apply hv
    rw [zv_eq_zero_iff] at h0 ⊢
    simp only [zvZsmul, ev_zsmul] at h0
    exact ⟨(mul_eq_zero.1 h0.1).resolve_left hk'.ne', (mul_eq_zero.1 h0.2.1).resolve_left hk'.ne',
      (mul_eq_zero.1 h0.2.2).resolve_left hk'.ne'⟩
  exact ((dirKey_eq_iff hv hkv).2 ((sameDir_iff_par hv).2 hpar)).symm

/-- The rays of cone 4 off its mirror `b = c` lie in no mirror plane. -/
lemma not_inMirror (a b c : ℕ) (hbc : b ≠ c) (ht : 0 < a + b + c) : ¬ inMirror (lin3n T4 (a, b, c)) := by
  rintro ⟨U, hU, h⟩
  rw [bdG_eq] at hU
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hU
  rcases hU with rfl | rfl | rfl | rfl | rfl | rfl <;>
  · simp only [zvCross, lin3n, lin, T4, zvAdd, zvZsmul, zpAdd, zpZsmul, zpMul, zpSub, zvZero, Prod.mk.injEq] at h
    obtain ⟨⟨h1, h2⟩, ⟨h3, h4⟩, ⟨h5, h6⟩⟩ := h
    ring_nf at h1 h2 h3 h4 h5 h6
    omega

/-- The key of a triple of the construction. -/
def keyT (S R c : ℕ) : List ℕ := dirKey (lin3n T4 (tri S R c))

lemma keyT_inj (S R : ℕ) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) {c1 c2 : ℕ}
    (h1 : c1 ∈ cset S R) (h2 : c2 ∈ cset S R) (hk : keyT S R c1 = keyT S R c2) : c1 = c2 := by
  obtain ⟨s1, a1, bc1, c1p, -, -, -, -⟩ := tri_props S R c1 hR3 hcop h1
  obtain ⟨s2, a2, bc2, c2p, -, -, -, -⟩ := tri_props S R c2 hR3 hcop h2
  set t1 := tri S R c1 with ht1
  set t2 := tri S R c2 with ht2
  obtain ⟨x1, y1, z1⟩ := t1
  obtain ⟨x2, y2, z2⟩ := t2
  simp only at s1 a1 bc1 c1p s2 a2 bc2 c2p
  have hne1 := lin3n_T4_ne x1 y1 z1 (by omega)
  have hne2 := lin3n_T4_ne x2 y2 z2 (by omega)
  have hsame : sameDir (lin3n T4 (x1, y1, z1)) (lin3n T4 (x2, y2, z2)) := by
    have := hk; simp only [keyT, ← ht1, ← ht2] at this
    exact (dirKey_eq_iff hne1 hne2).1 this
  have hcr : crossN (x1, y1, z1) (x2, y2, z2) = (0, 0, 0) := by
    by_contra hd
    exact not_inMirror x1 y1 z1 (by omega) (by omega) (one_cone T4_mid hsame hd).1
  simp only [crossN, Prod.mk.injEq] at hcr
  obtain ⟨e1, e2, e3⟩ := hcr
  have hS : (0 : ℤ) < S := by exact_mod_cast (show 0 < S by omega)
  have s1' : (x1 : ℤ) + y1 + z1 = S := by exact_mod_cast s1
  have s2' : (x2 : ℤ) + y2 + z2 = S := by exact_mod_cast s2
  have hz : (z1 : ℤ) = z2 := by
    have : (z1 : ℤ) * S = z2 * S := by nlinarith
    exact mul_right_cancel₀ hS.ne' this
  have hc1 : (tri S R c1).2.2 = c1 := rfl
  have hc2 : (tri S R c2).2.2 = c2 := rfl
  rw [← ht1] at hc1; rw [← ht2] at hc2
  simp only at hc1 hc2
  omega

/-! ### Both rays are listed -/

lemma half_mem (n S R c m : ℕ) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) (hc : c ∈ cset S R)
    (hm : n = S * m) (hm1 : 1 ≤ m) :
    lin3n H4 (2 * m * (tri S R c).2.1, 2 * m * (tri S R c).1, 2 * m * (tri S R c).2.2) ∈
      halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T)) := by
  obtain ⟨s, ha, hbc, hc0, -, -, -, -⟩ := tri_props S R c hR3 hcop hc
  set t := tri S R c
  refine List.mem_flatMap.2 ⟨H4, H4_mem, List.mem_map.2 ⟨_, Finset.mem_toList.2 ?_, rfl⟩⟩
  rw [Finset.mem_sdiff, mem_posNC_mk]
  refine ⟨⟨by nlinarith, by nlinarith, by nlinarith, Or.inl ⟨by rw [mul_assoc]; exact Nat.mul_mod_right _ _,
    by rw [mul_assoc]; exact Nat.mul_mod_right _ _, by rw [mul_assoc]; exact Nat.mul_mod_right _ _, Or.inl ?_⟩⟩, ?_⟩
  · rw [hm, ← s]; ring
  · intro hmir
    simp only [mirNC, Finset.mem_filter] at hmir
    have := hmir.2
    have : t.2.1 = t.2.2 := Nat.eq_of_mul_eq_mul_left (by omega : 0 < 2 * m) this
    omega

lemma full_mem (n S R c m : ℕ) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) (hc : c ∈ cset S R)
    (hm : n + 1 = (3 * S + R) * m) (hm1 : 1 ≤ m) :
    lin3n T31 (2 * m * (mapA (tri S R c)).1, 2 * m * (mapA (tri S R c)).2.1, 2 * m * (mapA (tri S R c)).2.2) ∈
      fullG.flatMap (fun T => (posNC n).toList.map (lin3n T)) := by
  obtain ⟨-, ha, hbc, hc0, -, hlev, -, -⟩ := tri_props S R c hR3 hcop hc
  set t := tri S R c
  refine List.mem_flatMap.2 ⟨T31, T31_mem, List.mem_map.2 ⟨_, Finset.mem_toList.2 ?_, rfl⟩⟩
  rw [mem_posNC_mk]
  have hs : (mapA t).1 + (mapA t).2.1 + (mapA t).2.2 = 3 * S + R := by simp only [mapA]; omega
  have p1 : 1 ≤ (mapA t).1 := by simp only [mapA]; omega
  have p2 : 1 ≤ (mapA t).2.1 := by simp only [mapA]; omega
  have p3 : 1 ≤ (mapA t).2.2 := by simp only [mapA]; omega
  refine ⟨by nlinarith, by nlinarith, by nlinarith, Or.inl ⟨by rw [mul_assoc]; exact Nat.mul_mod_right _ _,
    by rw [mul_assoc]; exact Nat.mul_mod_right _ _, by rw [mul_assoc]; exact Nat.mul_mod_right _ _, Or.inr ?_⟩⟩
  have : 2 * m * (mapA t).1 + 2 * m * (mapA t).2.1 + 2 * m * (mapA t).2.2 = 2 * ((3 * S + R) * m) := by
    rw [← hs]; ring
  rw [this, ← hm]; ring

/-! ### The count -/

lemma keysM_count (n : ℕ) (k : List ℕ) :
    (keysM n).count k ≥ ((((fullG.flatMap (fun T => (posNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
      Multiset (List ℕ))).count k +
      ((((halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T))).map dirKey : List (List ℕ)) :
      Multiset (List ℕ))).count k := by
  unfold keysM covL
  simp only [List.map_append, ← Multiset.coe_add, Multiset.count_add]
  omega

/-- **The golden coincidences of the construction are in `X(n)`.** -/
theorem X_ge_cset (n S R : ℕ) (hn : 1 ≤ n) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) (hS : S ∣ n)
    (hS' : 3 * S + R ∣ n + 1) : (cset S R).card ≤ X n := by
  obtain ⟨m, hm⟩ := hS
  obtain ⟨m', hm'⟩ := hS'
  have hm1 : 1 ≤ m := by
    rcases Nat.eq_zero_or_pos m with h | h
    · rw [h, mul_zero] at hm; omega
    · omega
  have hm1' : 1 ≤ m' := by
    rcases Nat.eq_zero_or_pos m' with h | h
    · rw [h, mul_zero] at hm'; omega
    · omega
  have hcount : ∀ c ∈ cset S R, 2 ≤ (keysM n).count (keyT S R c) := by
    intro c hc
    obtain ⟨s, ha, hbc, hc0, -, -, -, -⟩ := tri_props S R c hR3 hcop hc
    set t := tri S R c with ht
    obtain ⟨x, y, z⟩ := t
    simp only at s ha hbc hc0
    have hne := lin3n_T4_ne x y z (by omega)
    have kh : dirKey (lin3n H4 (2 * m * y, 2 * m * x, 2 * m * z)) = keyT S R c := by
      rw [H4_lin, lin_smul, dirKey_smul _ hne _ (by omega), keyT, ← ht]
    have kf : dirKey (lin3n T31 (2 * m' * (mapA (x, y, z)).1, 2 * m' * (mapA (x, y, z)).2.1,
        2 * m' * (mapA (x, y, z)).2.2)) = keyT S R c := by
      have hA0 : lin3n T31 (mapA (x, y, z)) ≠ zvZero := by
        rw [golden_A x y z hbc.le]
        intro h0
        apply hne
        rw [zv_eq_zero_iff] at h0 ⊢
        simp only [zvMulZP, ev_mul] at h0
        have hl : ev ((0, 3) : ZP) ≠ 0 := by simp [ev]; positivity
        exact ⟨(mul_eq_zero.1 h0.1).resolve_left hl, (mul_eq_zero.1 h0.2.1).resolve_left hl,
          (mul_eq_zero.1 h0.2.2).resolve_left hl⟩
      rw [show (2 * m' * (mapA (x, y, z)).1, 2 * m' * (mapA (x, y, z)).2.1, 2 * m' * (mapA (x, y, z)).2.2) =
        (2 * m' * (mapA (x, y, z)).1, 2 * m' * (mapA (x, y, z)).2.1, 2 * m' * (mapA (x, y, z)).2.2) from rfl,
        lin_smul, dirKey_smul _ hA0 _ (by omega), keyT, ← ht, golden_key x y z hbc.le (by omega)]
    have hh := half_mem n S R c m hR3 hcop hc hm hm1
    have hf := full_mem n S R c m' hR3 hcop hc hm' hm1'
    rw [← ht] at hh hf
    have c1 : 1 ≤ ((((halfG.flatMap (fun T => (posNC n \ mirNC n).toList.map (lin3n T))).map dirKey :
        List (List ℕ)) : Multiset (List ℕ))).count (keyT S R c) :=
      Multiset.count_pos.2 (Multiset.mem_coe.2 (kh ▸ List.mem_map_of_mem hh))
    have c2 : 1 ≤ ((((fullG.flatMap (fun T => (posNC n).toList.map (lin3n T))).map dirKey :
        List (List ℕ)) : Multiset (List ℕ))).count (keyT S R c) :=
      Multiset.count_pos.2 (Multiset.mem_coe.2 (kf ▸ List.mem_map_of_mem hf))
    have := keysM_count n (keyT S R c)
    omega
  rw [X_eq_sum]
  have hsub : (cset S R).image (keyT S R) ⊆ (keysM n).toFinset := fun k hk => by
    obtain ⟨c, hc, rfl⟩ := mem_image.1 hk
    exact Multiset.mem_toFinset.2 (Multiset.count_pos.1 (by have := hcount c hc; omega))
  calc (cset S R).card = ((cset S R).image (keyT S R)).card :=
        (card_image_of_injOn (fun c1 h1 c2 h2 h => keyT_inj S R hR3 hcop h1 h2 h)).symm
    _ = ∑ k ∈ (cset S R).image (keyT S R), 1 := by rw [card_eq_sum_ones]
    _ ≤ ∑ k ∈ (cset S R).image (keyT S R), ((keysM n).count k - 1) := sum_le_sum (fun k hk => by
        obtain ⟨c, hc, rfl⟩ := mem_image.1 hk
        have := hcount c hc; omega)
    _ ≤ _ := sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => Nat.zero_le _)

/-- **A lower bound for `X(n)` at special `n`:** if `S | n`, `3S + R | n + 1`, `gcd(S, 3S + R) = 1`, `3 ∤ R` and
`0.4 S ≤ R ≤ 2.6 S`, then `S ≤ 40 (X(n) + 2)`. -/
theorem X_ge_level (n S R : ℕ) (hn : 1 ≤ n) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) (hS : S ∣ n)
    (hS' : 3 * S + R ∣ n + 1) (hlo : 2 * S ≤ 5 * R) (hhi : 5 * R ≤ 13 * S) : S ≤ 40 * (X n + 2) := by
  have h1 := card_cset S R hR3 hlo hhi
  have h2 := X_ge_cset n S R hn hR3 hcop hS hS'
  omega

end DodAngles.GoldenCov
