import Mathlib
import DodAngles.Lemma8Base2
import DodAngles.Construction

/-!
# The construction in the cofactor terms on `𝒬₀`

For `e₀ ∣ n`, `e₀′ ∣ n + 1`, `S = n/e₀`, `S′ = (n+1)/e₀′`, `R = S′ − 3S` with `3 ∤ R`, every `c` of the
construction of Section 7 (`cset S R`) satisfies the cofactor condition `Phi` of the pair of forms `(n, n + 1)`
with content `g = 1` (`good_phi`). When also `p ∣ e₀`, `p′ ∣ e₀′`, both weights of `𝒬₀` are 1 at `n`, so the
cofactor terms at `n` add up to at least `#cset(S, R)` (`good_count`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.BaseCons

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma8b DodAngles.Lemma8Base DodAngles.Construction

lemma tZ_tri (S R c : ℕ) (hc : c ∈ cset S R) :
    tZ S R c = ((((tri S R c).1 : ℕ) : ℤ), (((tri S R c).2.1 : ℕ) : ℤ), (((tri S R c).2.2 : ℕ) : ℤ)) := by
  simp only [cset, mem_filter, mem_range] at hc
  obtain ⟨-, hc1, hcm, hc5, hcS⟩ := hc
  simp only [tZ, tri, Prod.mk.injEq]
  refine ⟨?_, ?_, ?_⟩ <;> first | trivial | omega

lemma no_common (x y z d : ℕ) (h : Nat.gcd x (Nat.gcd y z) = 1) (hd : 1 < d)
    (ha : all3 (d : ℤ) ((x : ℤ), (y : ℤ), (z : ℤ))) : False := by
  obtain ⟨h1, h2, h3⟩ := ha
  have := Nat.dvd_gcd (Int.natCast_dvd_natCast.mp h1)
    (Nat.dvd_gcd (Int.natCast_dvd_natCast.mp h2) (Int.natCast_dvd_natCast.mp h3))
  rw [h] at this
  have := Nat.le_of_dvd one_pos this; omega

/-- **The construction satisfies the condition on `c`.** -/
lemma cset_Q (S R c : ℕ) (hR3 : ¬ 3 ∣ R) (hcop : Nat.Coprime S (3 * S + R)) (hc : c ∈ cset S R) :
    c ≤ mA S R ∧ Q S R 1 c := by
  obtain ⟨hsum, ha, hcb, hc0, -, hlev, hprim, hprimA⟩ := tri_props S R c hR3 hcop hc
  have hc' := hc
  simp only [cset, mem_filter, mem_range] at hc'
  obtain ⟨-, hc1, hcm, hc5, hcS⟩ := hc'
  refine ⟨by unfold mA; omega, ?_, ?_, ?_, ?_⟩
  · omega
  · rw [tZ_tri S R c hc]
    set t := tri S R c
    have e1 : eAZ (((t.1 : ℕ) : ℤ), ((t.2.1 : ℕ) : ℤ), ((t.2.2 : ℕ) : ℤ)) =
        ((((mapA t).1 : ℕ) : ℤ), (((mapA t).2.1 : ℕ) : ℤ), (((mapA t).2.2 : ℕ) : ℤ)) := by
      simp only [eAZ, mapA, Prod.mk.injEq]
      refine ⟨by push_cast; ring, ?_, ?_⟩ <;> omega
    rw [e1]
    have n3 : ¬ all3 3 ((((mapA t).1 : ℕ) : ℤ), (((mapA t).2.1 : ℕ) : ℤ), (((mapA t).2.2 : ℕ) : ℤ)) :=
      fun h => no_common _ _ _ 3 hprimA (by norm_num) (by exact_mod_cast h)
    have n9 : ¬ all3 9 ((((mapA t).1 : ℕ) : ℤ), (((mapA t).2.1 : ℕ) : ℤ), (((mapA t).2.2 : ℕ) : ℤ)) :=
      fun h => n3 ⟨dvd_trans (by norm_num) h.1, dvd_trans (by norm_num) h.2.1, dvd_trans (by norm_num) h.2.2⟩
    unfold g9
    rw [if_neg n9, if_neg n3]
  · rw [tZ_tri S R c hc]
    exact fun h => no_common _ _ _ 2 hprim (by norm_num) (by exact_mod_cast h)
  · rw [tZ_tri S R c hc]
    exact fun h => no_common _ _ _ 3 hprim (by norm_num) (by exact_mod_cast h)

/-- **The construction in `Phi`.** -/
lemma good_phi (K e0 e0' n c : ℕ) (he : e0 ∣ n) (he' : e0' ∣ n + 1) (hK : K < n / e0)
    (h3S : 3 * (n / e0) ≤ (n + 1) / e0') (hR3 : ¬ 3 ∣ (n + 1) / e0' - 3 * (n / e0))
    (hc : c ∈ cset (n / e0) ((n + 1) / e0' - 3 * (n / e0))) : Phi 0 1 K e0 e0' 1 c n := by
  have hnn : Nat.Coprime n (n + 1) := by
    rw [Nat.Coprime, Nat.gcd_self_add_right]; exact Nat.gcd_one_right n
  have hcop : Nat.Coprime (n / e0) (3 * (n / e0) + ((n + 1) / e0' - 3 * (n / e0))) := by
    rw [show 3 * (n / e0) + ((n + 1) / e0' - 3 * (n / e0)) = (n + 1) / e0' by omega]
    exact Nat.Coprime.coprime_dvd_left (Nat.div_dvd_of_dvd he)
      (Nat.Coprime.coprime_dvd_right (Nat.div_dvd_of_dvd he') hnn)
  obtain ⟨hm, hq⟩ := cset_Q _ _ c hR3 hcop hc
  unfold Phi
  simp only [lf, one_mul]
  exact ⟨he, hK, he', hm, hq, fun h => absurd h (by decide), fun h => absurd h (by decide)⟩

/-- **At a good `n` the cofactor terms add up to at least `#cset`.** -/
lemma good_count (p p' u u' : ℕ) (hQ : QSide p p' u u') (K B e0 e0' n : ℕ) (hp : p ∣ e0) (hp' : p' ∣ e0')
    (he : e0 ∣ n) (he' : e0' ∣ n + 1) (hn : 1 ≤ n) (hnB : n ≤ B) (hK : K < n / e0)
    (h3S : 3 * (n / e0) ≤ (n + 1) / e0') (hR3 : ¬ 3 ∣ (n + 1) / e0' - 3 * (n / e0)) :
    ((cset (n / e0) ((n + 1) / e0' - 3 * (n / e0))).card : ℝ) ≤
      ∑ c ∈ Icc 1 (3 * B / e0), G2 p p' 0 u (p' - 1) u' 0 1 K e0 e0' 1 c n := by
  have he0 : 1 ≤ e0 := Nat.pos_of_dvd_of_pos he hn
  have he0' : 1 ≤ e0' := Nat.pos_of_dvd_of_pos he' (by omega)
  -- the weights are 1
  have hw : wt p 0 u n = 1 := by
    have h0 : n % p = 0 := Nat.mod_eq_zero_of_dvd (dvd_trans hp he)
    have hu0 : ¬ n % p = u := by
      rw [h0]; intro h; apply hQ.av 0; simp only [lf]; rw [← h]; exact dvd_zero p
    unfold wt; rw [if_pos h0, if_neg hu0]; ring
  have hw' : wt p' (p' - 1) u' n = 1 := by
    have h1 : n % p' = p' - 1 := by
      have hd : p' ∣ n + 1 := dvd_trans hp' he'
      have hp1 := hQ.big'
      have := Nat.mod_add_div n p'
      have hlt := Nat.mod_lt n (by omega : 0 < p')
      obtain ⟨k, hk⟩ := hd
      have : (n % p' + 1) % p' = 0 := by
        rw [Nat.add_mod, Nat.mod_mod, ← Nat.add_mod, hk, Nat.mul_mod_right]
      by_contra hne
      have : n % p' + 1 < p' := by omega
      rw [Nat.mod_eq_of_lt this] at *; omega
    have hu1 : ¬ n % p' = u' := by
      rw [h1]; intro h; apply hQ.av' 1; simp only [lf]; rw [← h, Nat.sub_add_cancel (by have := hQ.big'; omega)]
    unfold wt; rw [if_pos h1, if_neg hu1]; ring
  have hG : ∀ c, 1 ≤ c → G2 p p' 0 u (p' - 1) u' 0 1 K e0 e0' 1 c n =
      if Phi 0 1 K e0 e0' 1 c n then 1 else 0 := by
    intro c hc
    unfold G2
    have hiff := phi_iff 0 1 K e0 e0' 1 c n he0 he0' hc
    rw [hw, hw']
    by_cases h : Phi 0 1 K e0 e0' 1 c n
    · obtain ⟨h1, h2⟩ := hiff.1 ⟨hn, h⟩
      rw [if_pos h1, if_pos h2, if_pos h]; ring
    · rw [if_neg h]
      by_cases h1 : Pin 0 1 K e0 e0' 1 c n
      · have h2 : ¬ Gam 0 1 e0 e0' 1 c n := fun h2 => h (hiff.2 ⟨h1, h2⟩).2
        rw [if_pos h1, if_neg h2]; ring
      · rw [if_neg h1]
  set S := n / e0
  set R := (n + 1) / e0' - 3 * S
  have hsub : cset S R ⊆ Icc 1 (3 * B / e0) := by
    intro c hc
    have hc' := hc
    simp only [cset, mem_filter, mem_range] at hc'
    rw [mem_Icc]
    refine ⟨hc'.2.1, ?_⟩
    have : S ≤ B / e0 := Nat.div_le_div_right hnB
    have : 3 * (B / e0) ≤ 3 * B / e0 := Nat.mul_div_le_mul_div_assoc 3 B e0
    omega
  have hnonneg : ∀ c ∈ Icc 1 (3 * B / e0), 0 ≤ G2 p p' 0 u (p' - 1) u' 0 1 K e0 e0' 1 c n := by
    intro c hc
    rw [mem_Icc] at hc
    rw [hG c hc.1]; split_ifs <;> norm_num
  calc ((cset S R).card : ℝ) = ∑ c ∈ cset S R, G2 p p' 0 u (p' - 1) u' 0 1 K e0 e0' 1 c n := by
        rw [card_eq_sum_ones, Nat.cast_sum]
        refine sum_congr rfl (fun c hc => ?_)
        have hc1 : 1 ≤ c := by simp only [cset, mem_filter] at hc; exact hc.2.1
        rw [hG c hc1, if_pos (good_phi K e0 e0' n c he he' hK h3S hR3 hc)]; simp
    _ ≤ _ := sum_le_sum_of_subset_of_nonneg hsub (fun c hc _ => hnonneg c hc)

end DodAngles.BaseCons
