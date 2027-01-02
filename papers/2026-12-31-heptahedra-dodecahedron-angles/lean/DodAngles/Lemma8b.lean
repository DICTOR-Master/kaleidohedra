import Mathlib
import DodAngles.Lemma8bDecomp

/-!
# Lemma 8(b) for two different forms

Let `p`, `p′` be different primes, `p > 3`, and let the residues `r₁, r₂ < p` make no form vanish modulo `p`. Then for
two different forms `ℓᵢ, ℓⱼ` the mixed difference of `Z_{ij}` is `o(N²)` (`lemma8b`), for every pair `s₁, s₂`.

Proof: write `Δ = Σ_{n<N} α(n) β(n) Z_{ij}(n)` (`mixD_weight`), split `Z_{ij}(n)` by `Z_decomp`, and bound each term by
`key_bound`: on an interval of `n` a periodic condition `γ` of period `M` contributes at most `4p′ Σ_{z<M}|γ(z)|`,
and `support_count` bounds `Σ_{z<M} |γ(z)|` by a constant. If `p` divides a cofactor, `α γ = 0` because the residues
make no form vanish. Small levels: `≤ 96 p′ · 60 K³`; cofactor tuples: `≤ 4p′ · 1296 · 135 · B · E`; both
`O((N+1)²/√N)` (`small_of_sqrt`).

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.Lemma8b

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.FormulaTerm DodAngles.FormulaMixed DodAngles.PerSum

/-- The `p`-weight. -/
def wt (p r1 r2 n : ℕ) : ℝ := (if n % p = r1 then 1 else 0) - (if n % p = r2 then 1 else 0)

lemma ite_and_mul (A B : Prop) [Decidable A] [Decidable B] (x : ℝ) :
    (if A ∧ B then x else 0) = (if A then 1 else 0) * ((if B then 1 else 0) * x) := by
  by_cases hA : A <;> by_cases hB : B <;> simp [hA, hB]

lemma mixD_weight (f : ℕ → ℝ) (p p' r1 r2 s1 s2 N : ℕ) :
    mixD f p p' r1 r2 s1 s2 N = ∑ n ∈ range N, wt p r1 r2 n * (wt p' s1 s2 n * f n) := by
  unfold mixD rowSum wt
  simp only [ite_and_mul, ← sum_sub_distrib]
  refine sum_congr rfl (fun n _ => ?_)
  ring

lemma wt_per (p r1 r2 n : ℕ) : wt p r1 r2 (n + p) = wt p r1 r2 n := by
  unfold wt; rw [Nat.add_mod_right]

lemma sum_ind (p r : ℕ) (hr : r < p) : ∑ x ∈ range p, (if x % p = r then (1 : ℝ) else 0) = 1 := by
  rw [sum_congr rfl (fun x hx => by rw [Nat.mod_eq_of_lt (mem_range.1 hx)])]
  rw [sum_ite_eq' (range p) r (fun _ => (1 : ℝ))]
  simp [hr]

lemma wt_sum (p r1 r2 : ℕ) (h1 : r1 < p) (h2 : r2 < p) : ∑ x ∈ range p, wt p r1 r2 x = 0 := by
  unfold wt; rw [sum_sub_distrib, sum_ind p r1 h1, sum_ind p r2 h2]; ring

lemma wt_abs_sum (p r1 r2 : ℕ) (h1 : r1 < p) (h2 : r2 < p) : ∑ x ∈ range p, |wt p r1 r2 x| ≤ 2 := by
  have : ∀ x, |wt p r1 r2 x| ≤ (if x % p = r1 then 1 else 0) + (if x % p = r2 then 1 else 0) := by
    intro x; unfold wt; split_ifs <;> norm_num
  calc ∑ x ∈ range p, |wt p r1 r2 x| ≤ ∑ x ∈ range p, ((if x % p = r1 then (1 : ℝ) else 0) +
        (if x % p = r2 then 1 else 0)) := sum_le_sum (fun x _ => this x)
    _ = 2 := by rw [sum_add_distrib, sum_ind p r1 h1, sum_ind p r2 h2]; norm_num

lemma wt_abs_le (p s1 s2 n : ℕ) : |wt p s1 s2 n| ≤ 1 := by
  unfold wt; split_ifs <;> norm_num

/-- The hypotheses on the `p`-side. -/
structure PSide (p p' r1 r2 : ℕ) : Prop where
  prime : p.Prime
  prime' : p'.Prime
  ne : p ≠ p'
  big : 3 < p
  lt1 : r1 < p
  lt2 : r2 < p
  avoid : ∀ k n, (n % p = r1 ∨ n % p = r2) → ¬ p ∣ lf k n

lemma wt_zero (p p' r1 r2 : ℕ) (hP : PSide p p' r1 r2) (k : Fin 5) (n d : ℕ) (hd : p ∣ d) (h : d ∣ lf k n) :
    wt p r1 r2 n = 0 := by
  unfold wt
  have h1 : ¬ n % p = r1 := fun e => hP.avoid k n (Or.inl e) (dvd_trans hd h)
  have h2 : ¬ n % p = r2 := fun e => hP.avoid k n (Or.inr e) (dvd_trans hd h)
  simp [h1, h2]

/-- **One term.** -/
theorem term_bound (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (γ : ℕ → ℝ) (M : ℕ) (hM : 0 < M)
    (hγ : ∀ n, γ (n + M) = γ n) (P : ℕ → Prop) [DecidablePred P]
    (hPc : ∀ x y z, x ≤ y → y ≤ z → P x → P z → P y)
    (hcz : Nat.Coprime p M ∨ ∀ n, wt p r1 r2 n * γ n = 0) (N : ℕ) :
    |∑ n ∈ range N, (if P n then wt p r1 r2 n * (wt p' s1 s2 n * γ n) else 0)| ≤
      4 * p' * ∑ z ∈ range M, |γ z| := by
  rw [← sum_filter, range_eq_Ico]
  obtain ⟨a, b, hab, he⟩ := convex_filter_Ico P hPc 0 N
  rw [he]
  rcases hcz with hc | hz
  · have hpp : Nat.Coprime p p' := (Nat.coprime_primes hP.prime hP.prime').2 hP.ne
    exact key_bound (wt p r1 r2) (wt p' s1 s2) γ p p' M hP.prime.pos hP.prime'.pos hM
      (Nat.Coprime.mul_right hpp hc) (wt_per p r1 r2) (wt_per p' s1 s2) hγ (wt_sum p r1 r2 hP.lt1 hP.lt2)
      (wt_abs_sum p r1 r2 hP.lt1 hP.lt2) (wt_abs_le p' s1 s2) a b hab
  · have : ∑ n ∈ Ico a b, wt p r1 r2 n * (wt p' s1 s2 n * γ n) = 0 :=
      sum_eq_zero (fun n _ => by rw [mul_left_comm, hz n, mul_zero])
    rw [this, abs_zero]
    have : 0 ≤ ∑ z ∈ range M, |γ z| := sum_nonneg (fun _ _ => abs_nonneg _)
    positivity

lemma lf_add (k : Fin 5) (n M : ℕ) : ∃ a, a ≤ 2 ∧ lf k (n + M) = lf k n + a * M := by
  fin_cases k
  · exact ⟨1, by norm_num, by simp [lf]⟩
  · exact ⟨1, by norm_num, by simp [lf]; ring⟩
  · exact ⟨1, by norm_num, by simp [lf]; ring⟩
  · exact ⟨2, le_rfl, by simp [lf]; ring⟩
  · exact ⟨2, le_rfl, by simp [lf]; ring⟩

lemma dvd_shift (k : Fin 5) (d n M : ℕ) (hd : d ∣ M) : d ∣ lf k (n + M) ↔ d ∣ lf k n := by
  obtain ⟨a, -, ha⟩ := lf_add k n M
  rw [ha]
  exact Nat.dvd_add_left (dvd_mul_of_dvd_right hd a)

lemma abs_boole_sum (s : Finset ℕ) (Q : ℕ → Prop) [DecidablePred Q] :
    ∑ z ∈ s, |if Q z then (1 : ℝ) else 0| = (s.filter Q).card := by
  rw [sum_congr rfl (fun z _ => show |if Q z then (1 : ℝ) else 0| = if Q z then 1 else 0 by
    split_ifs <;> simp), sum_boole]

lemma coprime_or_zero (p p' r1 r2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (e e' k : ℕ)
    (Γ : ℕ → Prop) [DecidablePred Γ] (hΓ : ∀ n, Γ n → e ∣ lf i n ∧ e' ∣ lf j n) :
    Nat.Coprime p (k * (e * e')) ∨ (¬ Nat.Coprime p k) ∨
      ∀ n, wt p r1 r2 n * (if Γ n then (1 : ℝ) else 0) = 0 := by
  by_cases hk : Nat.Coprime p k
  · by_cases hd : p ∣ e ∨ p ∣ e'
    · right; right
      intro n
      by_cases hg : Γ n
      · rcases hd with hd | hd
        · rw [wt_zero p p' r1 r2 hP i n e hd (hΓ n hg).1, zero_mul]
        · rw [wt_zero p p' r1 r2 hP j n e' hd (hΓ n hg).2, zero_mul]
      · simp [hg]
    · left
      push_neg at hd
      have h1 := (Nat.Prime.coprime_iff_not_dvd hP.prime).2 hd.1
      have h2 := (Nat.Prime.coprime_iff_not_dvd hP.prime).2 hd.2
      exact Nat.Coprime.mul_right hk (Nat.Coprime.mul_right h1 h2)
  · right; left; exact hk

/-- **A small-level term.** -/
theorem part1_term (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (hij : i ≠ j) (S S' : ℕ)
    (hS : 1 ≤ S) (hS' : 1 ≤ S') (N : ℕ) :
    |∑ n ∈ range N, (if 1 ≤ n then wt p r1 r2 n * (wt p' s1 s2 n *
      (if S ∣ lf i n ∧ S' ∣ lf j n then (1 : ℝ) else 0)) else 0)| ≤ 4 * p' * 24 := by
  have hM : 0 < 1 * (S * S') := by positivity
  have hper : ∀ n, (if S ∣ lf i (n + 1 * (S * S')) ∧ S' ∣ lf j (n + 1 * (S * S')) then (1 : ℝ) else 0) =
      (if S ∣ lf i n ∧ S' ∣ lf j n then (1 : ℝ) else 0) := by
    intro n
    exact if_congr (and_congr (dvd_shift i S n _ ⟨S', by ring⟩) (dvd_shift j S' n _ ⟨S, by ring⟩)) rfl rfl
  have hcz : Nat.Coprime p (1 * (S * S')) ∨
      ∀ n, wt p r1 r2 n * (if S ∣ lf i n ∧ S' ∣ lf j n then (1 : ℝ) else 0) = 0 := by
    rcases coprime_or_zero p p' r1 r2 hP i j S S' 1 (fun n => S ∣ lf i n ∧ S' ∣ lf j n) (fun n h => h) with
      h | h | h
    · exact Or.inl h
    · exact absurd (Nat.coprime_one_right p) h
    · exact Or.inr h
  have := term_bound p p' r1 r2 s1 s2 hP _ (1 * (S * S')) hM hper (fun n => 1 ≤ n)
    (fun x y z h1 h2 h3 h4 => by omega) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hc := support_count i j hij S S' 1 hS hS'
  have : (((range (1 * (S * S'))).filter (fun z => S ∣ lf i z ∧ S' ∣ lf j z)).card : ℝ) ≤ 24 := by
    exact_mod_cast (by simpa using hc)
  have hp' : (0 : ℝ) ≤ 4 * p' := by positivity
  nlinarith

/-! ### The cofactor terms -/

lemma lf_real (k : Fin 5) (n : ℕ) : (lf k n : ℝ) = (Aco k : ℝ) * n + Kco k := by
  fin_cases k <;> simp [lf, Aco, Kco]

lemma aff_convex (D : ℕ → ℝ) (t : ℝ) (hD : ∀ m n, D n - D m = t * ((n : ℝ) - m)) :
    ∀ x y z, x ≤ y → y ≤ z → 0 ≤ D x → 0 ≤ D z → 0 ≤ D y := by
  intro x y z hxy hyz hx hz
  have h1 : (x : ℝ) ≤ y := by exact_mod_cast hxy
  have h2 : (y : ℝ) ≤ z := by exact_mod_cast hyz
  rcases le_total 0 t with ht | ht
  · have := hD x y; nlinarith
  · have := hD y z; nlinarith

/-- The periodic part of the condition. -/
def Gam (i j : Fin 5) (e e' g c n : ℕ) : Prop :=
  e ∣ lf i n ∧ e' ∣ lf j n ∧
    QX i j ((lf i n / e) % 54) (((g % 54) * ((lf j n / e') % 54) + 51 * ((lf i n / e) % 54)) % 54) g c

instance (i j : Fin 5) (e e' g c n : ℕ) : Decidable (Gam i j e e' g c n) := by unfold Gam; infer_instance

/-- The interval part of the condition. -/
def Pin (i j : Fin 5) (K e e' g c n : ℕ) : Prop :=
  1 ≤ n ∧ K < lf i n / e ∧ (5 * c + 1 : ℝ) + 3 * ((lf i n : ℝ) / e) ≤ g * ((lf j n : ℝ) / e') ∧
    (c : ℝ) + 3 + g * ((lf j n : ℝ) / e') ≤ 6 * ((lf i n : ℝ) / e)

noncomputable instance (i j : Fin 5) (K e e' g c n : ℕ) : Decidable (Pin i j K e e' g c n) := by
  unfold Pin; exact Classical.dec _

lemma lf_mono (k : Fin 5) {x y : ℕ} (h : x ≤ y) : lf k x ≤ lf k y := by
  fin_cases k <;> simp [lf] <;> omega

lemma Pin_convex (i j : Fin 5) (K e e' g c : ℕ) :
    ∀ x y z, x ≤ y → y ≤ z → Pin i j K e e' g c x → Pin i j K e e' g c z → Pin i j K e e' g c y := by
  intro x y z hxy hyz hx hz
  obtain ⟨hx1, hx2, hx3, hx4⟩ := hx
  obtain ⟨hz1, hz2, hz3, hz4⟩ := hz
  refine ⟨by omega, lt_of_lt_of_le hx2 (Nat.div_le_div_right (lf_mono i hxy)), ?_, ?_⟩
  · have := aff_convex (fun n => g * ((lf j n : ℝ) / e') - ((5 * c + 1 : ℝ) + 3 * ((lf i n : ℝ) / e)))
      (g * Aco j / e' - 3 * Aco i / e) (fun m n => by simp only [lf_real]; ring) x y z hxy hyz
      (by beta_reduce; linarith) (by beta_reduce; linarith)
    beta_reduce at this; linarith
  · have := aff_convex (fun n => 6 * ((lf i n : ℝ) / e) - ((c : ℝ) + 3 + g * ((lf j n : ℝ) / e')))
      (6 * Aco i / e - g * Aco j / e') (fun m n => by simp only [lf_real]; ring) x y z hxy hyz
      (by beta_reduce; linarith) (by beta_reduce; linarith)
    beta_reduce at this; linarith

lemma R_mod (g S S' : ℕ) (h : 3 * S ≤ g * S') :
    (g * S' - 3 * S) % 54 = ((g % 54) * (S' % 54) + 51 * (S % 54)) % 54 := by
  have h1 : (g * S' - 3 * S) % 54 = (g * S' + 51 * S) % 54 := by
    generalize g * S' = T at h ⊢; omega
  rw [h1]
  exact Nat.ModEq.add (Nat.ModEq.mul (Nat.mod_modEq g 54).symm (Nat.mod_modEq S' 54).symm)
    (Nat.ModEq.mul_left 51 (Nat.mod_modEq S 54).symm)

/-- **The condition splits.** -/
lemma phi_iff (i j : Fin 5) (K e e' g c n : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (hc : 1 ≤ c) :
    (1 ≤ n ∧ Phi i j K e e' g c n) ↔ (Pin i j K e e' g c n ∧ Gam i j e e' g c n) := by
  have hre : ((e : ℕ) : ℝ) ≠ 0 := by positivity
  have hre' : ((e' : ℕ) : ℝ) ≠ 0 := by positivity
  unfold Phi Pin Gam
  constructor
  · rintro ⟨hn, hd, hK, hd', hm, hq⟩
    have c1 : (lf i n : ℝ) / e = ((lf i n / e : ℕ) : ℝ) := (Nat.cast_div hd hre).symm
    have c2 : (lf j n : ℝ) / e' = ((lf j n / e' : ℕ) : ℝ) := (Nat.cast_div hd' hre').symm
    rw [c1, c2]
    generalize lf i n / e = S at hK hm hq ⊢
    generalize lf j n / e' = S' at hm hq ⊢
    unfold mA at hm
    have hT : 5 * c + 1 + 3 * S ≤ g * S' ∧ c + 3 + g * S' ≤ 6 * S := by
      generalize g * S' = T at hm ⊢; omega
    refine ⟨⟨hn, hK, ?_, ?_⟩, hd, hd', ?_⟩
    · have : ((5 * c + 1 + 3 * S : ℕ) : ℝ) ≤ ((g * S' : ℕ) : ℝ) := by exact_mod_cast hT.1
      push_cast at this; linarith
    · have : ((c + 3 + g * S' : ℕ) : ℝ) ≤ ((6 * S : ℕ) : ℝ) := by exact_mod_cast hT.2
      push_cast at this; linarith
    · rw [QX_mod] at hq
      rwa [R_mod g S S' (by omega)] at hq
  · rintro ⟨⟨hn, hK, h3, h4⟩, hd, hd', hq⟩
    have c1 : (lf i n : ℝ) / e = ((lf i n / e : ℕ) : ℝ) := (Nat.cast_div hd hre).symm
    have c2 : (lf j n : ℝ) / e' = ((lf j n / e' : ℕ) : ℝ) := (Nat.cast_div hd' hre').symm
    rw [c1, c2] at h3 h4
    generalize lf i n / e = S at hK h3 h4 hq ⊢
    generalize lf j n / e' = S' at h3 h4 hq ⊢
    have hT1 : 5 * c + 1 + 3 * S ≤ g * S' := by
      have : ((5 * c + 1 + 3 * S : ℕ) : ℝ) ≤ ((g * S' : ℕ) : ℝ) := by push_cast; linarith
      exact_mod_cast this
    have hT2 : c + 3 + g * S' ≤ 6 * S := by
      have : ((c + 3 + g * S' : ℕ) : ℝ) ≤ ((6 * S : ℕ) : ℝ) := by push_cast; linarith
      exact_mod_cast this
    refine ⟨hn, hd, hK, hd', ?_, ?_⟩
    · unfold mA; generalize g * S' = T at hT1 hT2 ⊢; omega
    · rw [QX_mod, R_mod g S S' (by omega)]; exact hq

lemma Gam_per (i j : Fin 5) (e e' g c n : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') :
    Gam i j e e' g c (n + 54 * (e * e')) ↔ Gam i j e e' g c n := by
  unfold Gam
  obtain ⟨a, -, ha⟩ := lf_add i n (54 * (e * e'))
  obtain ⟨b, -, hb⟩ := lf_add j n (54 * (e * e'))
  have q1 : lf i (n + 54 * (e * e')) / e = lf i n / e + 54 * (a * e') := by
    rw [ha, show a * (54 * (e * e')) = e * (54 * (a * e')) by ring, Nat.add_mul_div_left _ _ (by omega)]
  have q2 : lf j (n + 54 * (e * e')) / e' = lf j n / e' + 54 * (b * e) := by
    rw [hb, show b * (54 * (e * e')) = e' * (54 * (b * e)) by ring, Nat.add_mul_div_left _ _ (by omega)]
  rw [dvd_shift i e n _ ⟨54 * e', by ring⟩, dvd_shift j e' n _ ⟨54 * e, by ring⟩, q1, q2,
    Nat.add_mul_mod_self_left, Nat.add_mul_mod_self_left]

/-- **A cofactor term.** -/
theorem part2_term (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (hij : i ≠ j)
    (K e e' g c : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (N : ℕ) :
    |∑ n ∈ range N, (if Pin i j K e e' g c n then wt p r1 r2 n * (wt p' s1 s2 n *
      (if Gam i j e e' g c n then (1 : ℝ) else 0)) else 0)| ≤ 4 * p' * 1296 := by
  have hM : 0 < 54 * (e * e') := by positivity
  have hper : ∀ n, (if Gam i j e e' g c (n + 54 * (e * e')) then (1 : ℝ) else 0) =
      (if Gam i j e e' g c n then (1 : ℝ) else 0) := by
    intro n; rw [if_congr (Gam_per i j e e' g c n he he') rfl rfl]
  have hcz : Nat.Coprime p (54 * (e * e')) ∨
      ∀ n, wt p r1 r2 n * (if Gam i j e e' g c n then (1 : ℝ) else 0) = 0 := by
    rcases coprime_or_zero p p' r1 r2 hP i j e e' 54 (fun n => Gam i j e e' g c n)
      (fun n h => ⟨h.1, h.2.1⟩) with h | h | h
    · exact Or.inl h
    · exfalso; apply h
      have h2 : Nat.Coprime p 2 := (Nat.coprime_primes hP.prime Nat.prime_two).2 (by have := hP.big; omega)
      have h3 : Nat.Coprime p 3 := (Nat.coprime_primes hP.prime Nat.prime_three).2 (by have := hP.big; omega)
      have : (54 : ℕ) = 2 * (3 * (3 * 3)) := by norm_num
      rw [this]
      exact Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h3 (Nat.Coprime.mul_right h3 h3))
    · exact Or.inr h
  have := term_bound p p' r1 r2 s1 s2 hP _ (54 * (e * e')) hM hper (Pin i j K e e' g c)
    (Pin_convex i j K e e' g c) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (54 * (e * e'))).filter (fun z => Gam i j e e' g c z)).card ≤
      ((range (54 * (e * e'))).filter (fun z => e ∣ lf i z ∧ e' ∣ lf j z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, hz.2.1, hz.2.2.1⟩)
  have hc := support_count i j hij e e' 54 he he'
  have : (((range (54 * (e * e'))).filter (fun z => Gam i j e e' g c z)).card : ℝ) ≤ 1296 := by
    exact_mod_cast (show _ ≤ 1296 by omega)
  have hp' : (0 : ℝ) ≤ 4 * p' := by positivity
  nlinarith

/-! ### Assembly -/

lemma abs3 (a b c A B C : ℝ) (ha : |a| ≤ A) (hb : |b| ≤ B) (hc : |c| ≤ C) : |a + b + c| ≤ A + B + C := by
  have := abs_add_le (a + b) c; have := abs_add_le a b; linarith

lemma sumNij_le (i j : Fin 5) (S B : ℕ) : ∑ S' ∈ Icc 1 B, (Nij i j S S' : ℝ) ≤ 60 * (S : ℝ) ^ 2 := by
  have h0 : ∀ S' ∈ Icc 1 B, (Nij i j S S' : ℝ) ≠ 0 → S' < 6 * S := by
    intro S' _ h
    have hNA : NA S S' ≠ 0 := fun h0 => h (by
      have := Nij_le_NA i j S S'; rw [h0] at this; simp [Nat.le_zero.1 this])
    exact (NA_ratio S S' hNA).2
  rw [← sum_filter_of_ne (p := fun S' => S' < 6 * S) h0]
  have hb : ∀ S' ∈ (Icc 1 B).filter (fun S' => S' < 6 * S), (Nij i j S S' : ℝ) ≤ 10 * S := by
    intro S' _
    exact_mod_cast le_trans (Nij_le_NA i j S S') (NA_le S S')
  refine le_trans (sum_le_sum hb) ?_
  rw [sum_const, nsmul_eq_mul]
  have hc : ((Icc 1 B).filter (fun S' => S' < 6 * S)).card ≤ 6 * S := by
    calc _ ≤ (range (6 * S)).card := card_le_card (fun S' h => by
            simp only [mem_filter] at h; exact mem_range.2 h.2)
      _ = 6 * S := card_range _
  have : (((Icc 1 B).filter (fun S' => S' < 6 * S)).card : ℝ) ≤ 6 * S := by exact_mod_cast hc
  have hS : (0 : ℝ) ≤ S := by positivity
  nlinarith

/-- The small-level summand. -/
noncomputable def G1 (p p' r1 r2 s1 s2 : ℕ) (i j : Fin 5) (S S' n : ℕ) : ℝ :=
  if 1 ≤ n then wt p r1 r2 n * (wt p' s1 s2 n * (if S ∣ lf i n ∧ S' ∣ lf j n then (1 : ℝ) else 0)) else 0

/-- The cofactor summand. -/
noncomputable def G2 (p p' r1 r2 s1 s2 : ℕ) (i j : Fin 5) (K e e' g c n : ℕ) : ℝ :=
  if Pin i j K e e' g c n then wt p r1 r2 n * (wt p' s1 s2 n * (if Gam i j e e' g c n then (1 : ℝ) else 0)) else 0

lemma G1_bound (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (hij : i ≠ j) (S S' : ℕ)
    (hS : 1 ≤ S) (hS' : 1 ≤ S') (N : ℕ) : |∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤ 4 * p' * 24 := by
  unfold G1; exact part1_term p p' r1 r2 s1 s2 hP i j hij S S' hS hS' N

lemma G2_bound (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i j : Fin 5) (hij : i ≠ j) (K e e' g c : ℕ)
    (he : 1 ≤ e) (he' : 1 ≤ e') (N : ℕ) : |∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j K e e' g c n| ≤ 4 * p' * 1296 := by
  unfold G2; exact part2_term p p' r1 r2 s1 s2 hP i j hij K e e' g c he he' N

set_option maxHeartbeats 1000000 in
/-- **Lemma 8(b)**, two different forms. -/
theorem lemma8b (i j : Fin 5) (hij : i ≠ j) (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) :
    Small (mixD (fun n => (Z i j n : ℝ)) p p' r1 r2 s1 s2) := by
  set C1 : ℝ := 4 * p' * 24 with hC1
  set C2 : ℝ := 4 * p' * 1296 with hC2
  have hC1p : 0 ≤ C1 := by positivity
  have hC2p : 0 ≤ C2 := by positivity
  refine small_of_sqrt _ ((Z i j 0 : ℝ) + 240 * C1 + 1215 * C2) ?_
  filter_upwards [eventually_ge_atTop 1] with N hN
  set F : ℕ → ℝ := fun n => wt p r1 r2 n * (wt p' s1 s2 n * (Z i j n : ℝ)) with hF
  rw [mixD_weight]
  -- the term `n = 0`
  have hsplit : ∑ n ∈ range N, F n = ∑ n ∈ range N, (if 1 ≤ n then F n else 0) + F 0 := by
    rw [← sum_filter_add_sum_filter_not (range N) (fun n => 1 ≤ n), sum_filter]
    congr 1
    have : (range N).filter (fun n => ¬ 1 ≤ n) = {0} := by
      ext n; simp only [mem_filter, mem_range, mem_singleton]; omega
    rw [this, sum_singleton]
  -- pointwise decomposition
  have hpt : ∀ n ∈ range N, (if 1 ≤ n then F n else 0) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * G1 p p' r1 r2 s1 s2 i j S S' n) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n := by
    intro n hnN
    rw [mem_range] at hnN
    by_cases hn : 1 ≤ n
    · rw [if_pos hn, hF]
      simp only
      rw [Z_decomp i j hij N n hn hnN, mul_add, mul_add]
      congr 1
      · simp only [mul_sum]
        refine sum_congr rfl (fun S _ => sum_congr rfl (fun S' _ => ?_))
        unfold G1; simp only [if_pos hn]
        split_ifs <;> ring
      · simp only [mul_sum]
        refine sum_congr rfl (fun e he => sum_congr rfl (fun e' he' => sum_congr rfl (fun g _ =>
          sum_congr rfl (fun c hc => ?_))))
        rw [mem_Icc] at he he' hc
        unfold G2
        have hiff := phi_iff i j (Kd N) e e' g c n he.1 he'.1 hc.1
        by_cases hph : Phi i j (Kd N) e e' g c n
        · obtain ⟨h1, h2⟩ := hiff.1 ⟨hn, hph⟩
          rw [if_pos hph, if_pos h1, if_pos h2]
        · rw [if_neg hph]
          by_cases h1 : Pin i j (Kd N) e e' g c n
          · have h2 : ¬ Gam i j e e' g c n := fun h2 => hph (hiff.2 ⟨h1, h2⟩).2
            simp only [if_pos h1, if_neg h2, mul_zero]
          · rw [if_neg h1]; ring
    · rw [if_neg hn]
      have z1 : ∀ S S', G1 p p' r1 r2 s1 s2 i j S S' n = 0 := fun S S' => by unfold G1; simp only [if_neg hn]
      have z2 : ∀ e e' g c, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n = 0 := fun e e' g c => by
        unfold G2; rw [if_neg (fun h => hn h.1)]
      simp only [z1, z2, mul_zero, sum_const_zero, add_zero]
  rw [hsplit, sum_congr rfl hpt, sum_add_distrib]
  -- swap the sums
  have hs1 : ∑ n ∈ range N, ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * G1 p p' r1 r2 s1 s2 i j S S' n =
      ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n := by
    rw [sum_comm]; refine sum_congr rfl (fun S _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun S' _ => ?_)
    rw [mul_sum]
  have hs2 : ∑ n ∈ range N, ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9,
      ∑ c ∈ Icc 1 (3 * Bd N / e), G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n =
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        ∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n := by
    rw [sum_comm]; refine sum_congr rfl (fun e _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun e' _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun g _ => ?_)
    rw [sum_comm]
  rw [hs1, hs2]
  -- bounds
  have hZ0 : (0 : ℝ) ≤ (Z i j 0 : ℝ) := Nat.cast_nonneg _
  have b0 : |F 0| ≤ (Z i j 0 : ℝ) := by
    show |wt p r1 r2 0 * (wt p' s1 s2 0 * (Z i j 0 : ℝ))| ≤ _
    have h1 := wt_abs_le p r1 r2 0
    have h2 := wt_abs_le p' s1 s2 0
    generalize (Z i j 0 : ℝ) = z at hZ0 ⊢
    rw [abs_mul, abs_mul, abs_of_nonneg hZ0]
    calc |wt p r1 r2 0| * (|wt p' s1 s2 0| * z) ≤ 1 * (1 * z) :=
          mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hZ0) (by positivity) zero_le_one
      _ = z := by ring
  have b1 : |∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤
      60 * C1 * (Kd N : ℝ) ^ 3 := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ S ∈ Icc 1 (Kd N), |∑ S' ∈ Icc 1 (Bd N), (Nij i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤
        C1 * (60 * (Kd N : ℝ) ^ 2) := by
      intro S hS
      rw [mem_Icc] at hS
      refine le_trans (abs_sum_le_sum_abs _ _) ?_
      have h1 : ∀ S' ∈ Icc 1 (Bd N), |(Nij i j S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i j S S' n| ≤
          C1 * (Nij i j S S' : ℝ) := by
        intro S' hS'
        rw [mem_Icc] at hS'
        rw [abs_mul, abs_of_nonneg (Nat.cast_nonneg _ : (0 : ℝ) ≤ Nij i j S S'), mul_comm]
        exact mul_le_mul_of_nonneg_right (G1_bound p p' r1 r2 s1 s2 hP i j hij S S' hS.1 hS'.1 N)
          (Nat.cast_nonneg _)
      refine le_trans (sum_le_sum h1) ?_
      rw [← mul_sum]
      have h2 := sumNij_le i j S (Bd N)
      have h3 : (S : ℝ) ≤ Kd N := by exact_mod_cast hS.2
      have h4 : (0 : ℝ) ≤ S := Nat.cast_nonneg _
      have h5 : 60 * (S : ℝ) ^ 2 ≤ 60 * (Kd N : ℝ) ^ 2 := by nlinarith
      exact mul_le_mul_of_nonneg_left (le_trans h2 h5) hC1p
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  have b2 : |∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
      ∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n| ≤ 135 * C2 * (Bd N : ℝ) * (Ed N : ℝ) := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ e ∈ Icc 1 (Ed N), |∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e),
        ∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n| ≤ 135 * C2 * (Bd N : ℝ) := by
      intro e he
      rw [mem_Icc] at he
      have hterm : ∀ e' ∈ Icc 1 (15 * e), ∀ g ∈ Nat.divisors 9, ∀ c ∈ Icc 1 (3 * Bd N / e),
          |∑ n ∈ range N, G2 p p' r1 r2 s1 s2 i j (Kd N) e e' g c n| ≤ C2 := by
        intro e' he' g _ c _
        rw [mem_Icc] at he'
        exact G2_bound p p' r1 r2 s1 s2 hP i j hij (Kd N) e e' g c he.1 he'.1 N
      calc _ ≤ ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ c ∈ Icc 1 (3 * Bd N / e), C2 := by
            refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun e' he' => ?_))
            refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun g hg => ?_))
            refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun c hc => hterm e' he' g hg c hc))
        _ = (15 * e : ℕ) * (3 * ((3 * Bd N / e : ℕ) * C2)) := by
            simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
              show (Nat.divisors 9).card = 3 by decide]
            push_cast; ring
        _ ≤ 135 * C2 * (Bd N : ℝ) := by
            have h1 : e * (3 * Bd N / e) ≤ 3 * Bd N := Nat.mul_div_le (3 * Bd N) e
            have h2 : ((e * (3 * Bd N / e) : ℕ) : ℝ) ≤ ((3 * Bd N : ℕ) : ℝ) := by exact_mod_cast h1
            push_cast at h2 ⊢
            nlinarith
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  -- the final inequality
  have hK0 : (0 : ℝ) < Kd N := by unfold Kd; positivity
  have hKc : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
  have hs := Nat.sqrt_le N
  have hsR : (Nat.sqrt N : ℝ) * Nat.sqrt N ≤ N := by exact_mod_cast hs
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have hK2 : (Kd N : ℝ) ^ 2 ≤ 2 * ((N : ℝ) + 1) := by
    rw [hKc]; nlinarith [sq_nonneg ((Nat.sqrt N : ℝ) - 1)]
  have hKN : (Kd N : ℝ) ≤ (N : ℝ) + 1 := by nlinarith
  have hB : (Bd N : ℝ) = 2 * N + 3 := by unfold Bd; push_cast; ring
  have hE : (Ed N : ℝ) * Kd N ≤ Bd N := by
    unfold Ed; exact_mod_cast Nat.div_mul_le_self (Bd N) (Kd N)
  rw [← hKc, le_div_iff₀ hK0]
  have hEp : (0 : ℝ) ≤ Ed N := Nat.cast_nonneg _
  have hBp : (0 : ℝ) ≤ Bd N := Nat.cast_nonneg _
  have k4 : (Kd N : ℝ) ^ 4 ≤ 4 * ((N : ℝ) + 1) ^ 2 := by
    have := pow_le_pow_left₀ (sq_nonneg _) hK2 2
    nlinarith
  have bb : (Bd N : ℝ) * ((Ed N : ℝ) * Kd N) ≤ 9 * ((N : ℝ) + 1) ^ 2 := by
    have := mul_le_mul_of_nonneg_left hE hBp
    nlinarith
  have kk : (Kd N : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by nlinarith
  calc _ ≤ (60 * C1 * (Kd N : ℝ) ^ 3 + 135 * C2 * (Bd N : ℝ) * (Ed N : ℝ) + (Z i j 0 : ℝ)) * Kd N :=
        mul_le_mul_of_nonneg_right (abs3 _ _ _ _ _ _ b1 b2 b0) hK0.le
    _ = 60 * C1 * (Kd N : ℝ) ^ 4 + 135 * C2 * ((Bd N : ℝ) * ((Ed N : ℝ) * Kd N)) + (Z i j 0 : ℝ) * Kd N := by
        ring
    _ ≤ 60 * C1 * (4 * ((N : ℝ) + 1) ^ 2) + 135 * C2 * (9 * ((N : ℝ) + 1) ^ 2) +
          (Z i j 0 : ℝ) * ((N : ℝ) + 1) ^ 2 := by
        refine add_le_add (add_le_add ?_ ?_) ?_
        · exact mul_le_mul_of_nonneg_left k4 (mul_nonneg (by norm_num) hC1p)
        · exact mul_le_mul_of_nonneg_left bb (mul_nonneg (by norm_num) hC2p)
        · exact mul_le_mul_of_nonneg_left kk hZ0
    _ = ((Z i j 0 : ℝ) + 240 * C1 + 1215 * C2) * ((N : ℝ) + 1) ^ 2 := by ring

end DodAngles.Lemma8b
