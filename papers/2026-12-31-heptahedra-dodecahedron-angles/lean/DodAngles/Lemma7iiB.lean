import Mathlib
import DodAngles.Lemma7ii

/-!
# Lemma 7(ii) for the map `B`

For `B t = (4a + 10c, a + 3b − 2c, 3b − 3c)`, the partner sum is `5a + 6b + 5c = 5S + b`: on the level `S` with
partner sum `T` the middle entry is fixed, `b = R = T − 5S`, and the window triples are `(S − R − c, R, c)` with
`1 ≤ c ≤ mB = min(R − 1, S − R − 1)`. The content of `Bt` divides 18 (`Lemma7.contB_dvd`) and depends on `t` modulo
18; primitivity, when every common prime of `S` and `T` is 2 or 3, on `t` modulo 6. So the condition on `c` has
period 18 (`QB_per`) and depends on `S`, `R` only modulo 18 (`QB_mod`), and the count is `mB · δ ± 36`
(`NBg_approx`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma7iiB

open DodAngles.Lemma7 DodAngles.PerCount DodAngles.Lemma7ii

/-- The triple `(S − R − c, R, c)` over the integers. -/
def tB (S R c : ℕ) : ℤ × ℤ × ℤ := ((S : ℤ) - R - c, R, c)

/-- `B` over the integers. -/
def eBZ (t : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ := (4 * t.1 + 10 * t.2.2, t.1 + 3 * t.2.1 - 2 * t.2.2, 3 * t.2.1 - 3 * t.2.2)

/-- The content, when it divides 18. -/
def g18 (e : ℤ × ℤ × ℤ) : ℕ :=
  if all3 18 e then 18 else if all3 9 e then 9 else if all3 6 e then 6 else if all3 3 e then 3
  else if all3 2 e then 2 else 1

/-- The condition on `c`. -/
def QB (S R g c : ℕ) : Prop := g18 (eBZ (tB S R c)) = g ∧ ¬ all3 2 (tB S R c) ∧ ¬ all3 3 (tB S R c)

instance (S R g c : ℕ) : Decidable (QB S R g c) := by unfold QB; infer_instance

lemma all3_eBZ (d : ℤ) (hd : d ∣ 18) (x y : ℤ × ℤ × ℤ) (d1 : 18 ∣ y.1 - x.1) (d2 : 18 ∣ y.2.1 - x.2.1)
    (d3 : 18 ∣ y.2.2 - x.2.2) : all3 d (eBZ y) ↔ all3 d (eBZ x) := by
  refine all3_eq d hd _ _ ?_ ?_ ?_ <;> simp only [eBZ]
  · have : 4 * y.1 + 10 * y.2.2 - (4 * x.1 + 10 * x.2.2) = 4 * (y.1 - x.1) + 10 * (y.2.2 - x.2.2) := by ring
    rw [this]; exact dvd_add (dvd_mul_of_dvd_right d1 _) (dvd_mul_of_dvd_right d3 _)
  · have : y.1 + 3 * y.2.1 - 2 * y.2.2 - (x.1 + 3 * x.2.1 - 2 * x.2.2) =
        (y.1 - x.1) + 3 * (y.2.1 - x.2.1) - 2 * (y.2.2 - x.2.2) := by ring
    rw [this]; exact dvd_sub (dvd_add d1 (dvd_mul_of_dvd_right d2 _)) (dvd_mul_of_dvd_right d3 _)
  · have : 3 * y.2.1 - 3 * y.2.2 - (3 * x.2.1 - 3 * x.2.2) = 3 * (y.2.1 - x.2.1) - 3 * (y.2.2 - x.2.2) := by ring
    rw [this]; exact dvd_sub (dvd_mul_of_dvd_right d2 _) (dvd_mul_of_dvd_right d3 _)

lemma g18_eq (x y : ℤ × ℤ × ℤ) (d1 : 18 ∣ y.1 - x.1) (d2 : 18 ∣ y.2.1 - x.2.1) (d3 : 18 ∣ y.2.2 - x.2.2) :
    g18 (eBZ y) = g18 (eBZ x) := by
  unfold g18
  rw [if_congr (all3_eBZ 18 (by norm_num) x y d1 d2 d3) rfl
    (if_congr (all3_eBZ 9 (by norm_num) x y d1 d2 d3) rfl
    (if_congr (all3_eBZ 6 (by norm_num) x y d1 d2 d3) rfl
    (if_congr (all3_eBZ 3 (by norm_num) x y d1 d2 d3) rfl
    (if_congr (all3_eBZ 2 (by norm_num) x y d1 d2 d3) rfl rfl))))]

lemma QB_congr (g S R c S' R' c' : ℕ) (d1 : 18 ∣ (tB S' R' c').1 - (tB S R c).1)
    (d2 : 18 ∣ (tB S' R' c').2.1 - (tB S R c).2.1) (d3 : 18 ∣ (tB S' R' c').2.2 - (tB S R c).2.2) :
    QB S R g c ↔ QB S' R' g c' := by
  unfold QB
  rw [g18_eq _ _ d1 d2 d3, all3_eq 2 (by norm_num) _ _ d1 d2 d3, all3_eq 3 (by norm_num) _ _ d1 d2 d3]

lemma QB_per (S R g c : ℕ) : QB S R g (c + 18) ↔ QB S R g c :=
  (QB_congr g S R c S R (c + 18) (by simp only [tB]; push_cast; omega) (by simp only [tB]; omega)
    (by simp only [tB]; push_cast; omega)).symm

lemma QB_addS (S R g c k : ℕ) : QB (S + 18 * k) R g c ↔ QB S R g c :=
  (QB_congr g S R c (S + 18 * k) R c (by simp only [tB]; push_cast; omega) (by simp only [tB]; omega)
    (by simp only [tB]; omega)).symm

lemma QB_addR (S R g c k : ℕ) : QB S (R + 18 * k) g c ↔ QB S R g c :=
  (QB_congr g S R c S (R + 18 * k) c (by simp only [tB]; push_cast; omega) (by simp only [tB]; push_cast; omega)
    (by simp only [tB]; omega)).symm

/-- **`QB` depends on `S`, `R` only modulo 18.** -/
theorem QB_mod (S R g c : ℕ) : QB S R g c ↔ QB (S % 18) (R % 18) g c := by
  conv_lhs => rw [← Nat.mod_add_div S 18, ← Nat.mod_add_div R 18]
  rw [QB_addS, QB_addR]

/-! ### The count on the line -/

/-- The count of the window triples with level `S`, partner sum `T` and content `g`. -/
def NBg (S T g : ℕ) : ℕ := ((win S).filter (fun t => levB t = T ∧ cont (entB t) = g)).card

/-- The length of the window on the line. -/
def mB (S R : ℕ) : ℕ := min (R - 1) (S - R - 1)

lemma cont_eq_g18 (e : ℤ × ℤ × ℤ) (h : cont e ∣ 18) : cont e = g18 e := by
  have hd : ∀ d : ℤ, all3 d e ↔ d ∣ (cont e : ℤ) := by
    intro d
    obtain ⟨c1, c2, c3⟩ := cont_dvd e
    constructor
    · rintro ⟨h1, h2, h3⟩
      exact Int.dvd_coe_gcd h1 (Int.dvd_coe_gcd h2 h3)
    · intro hd
      exact ⟨dvd_trans hd c1, dvd_trans hd c2, dvd_trans hd c3⟩
  have hle := Nat.le_of_dvd (by norm_num) h
  unfold g18
  simp only [hd 18, hd 9, hd 6, hd 3, hd 2]
  generalize cont e = k at h hle ⊢
  interval_cases k <;> simp_all <;> omega

lemma prim_iffB (S T : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) (a b c : ℕ)
    (hS : a + b + c = S) (hT : 5 * a + 6 * b + 5 * c = T) :
    Nat.gcd a (Nat.gcd b c) = 1 ↔ (¬ all3 2 ((a : ℤ), (b : ℤ), (c : ℤ)) ∧ ¬ all3 3 ((a : ℤ), (b : ℤ), (c : ℤ))) := by
  simp only [all3]
  constructor
  · intro hg
    constructor
    · rintro ⟨h1, h2, h3⟩
      have : 2 ∣ Nat.gcd a (Nat.gcd b c) := Nat.dvd_gcd (by omega) (Nat.dvd_gcd (by omega) (by omega))
      rw [hg] at this; omega
    · rintro ⟨h1, h2, h3⟩
      have : 3 ∣ Nat.gcd a (Nat.gcd b c) := Nat.dvd_gcd (by omega) (Nat.dvd_gcd (by omega) (by omega))
      rw [hg] at this; omega
  · rintro ⟨n2, n3⟩
    by_contra hne
    obtain ⟨p, hp, hpd⟩ := Nat.exists_prime_and_dvd hne
    have pa : p ∣ a := dvd_trans hpd (Nat.gcd_dvd_left _ _)
    have pb : p ∣ b := dvd_trans hpd (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_left _ _))
    have pc : p ∣ c := dvd_trans hpd (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_right _ _))
    have pS : p ∣ S := hS ▸ dvd_add (dvd_add pa pb) pc
    have pT : p ∣ T := hT ▸ dvd_add (dvd_add (dvd_mul_of_dvd_right pa 5) (dvd_mul_of_dvd_right pb 6))
      (dvd_mul_of_dvd_right pc 5)
    rcases hST p hp pS pT with rfl | rfl
    · exact n2 ⟨by exact_mod_cast pa, by exact_mod_cast pb, by exact_mod_cast pc⟩
    · exact n3 ⟨by exact_mod_cast pa, by exact_mod_cast pb, by exact_mod_cast pc⟩

lemma tB_eq (S R a b c : ℕ) (hS : a + b + c = S) (hR : b = R) :
    tB S R c = ((a : ℤ), (b : ℤ), (c : ℤ)) := by
  simp only [tB, Prod.mk.injEq]
  refine ⟨?_, ?_, trivial⟩ <;> omega

/-- **The count is a count of `c` on an interval.** -/
theorem NBg_eq (S T g : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) :
    NBg S T g = ((Icc 1 (mB S (T - 5 * S))).filter (QB S (T - 5 * S) g)).card := by
  unfold NBg
  set R := T - 5 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - R - c, R, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg⟩ := ht
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs h1 h3 hcb hp hl hg ⊢
    unfold levB at hl; simp only at hl
    have hR' : b = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mB]; omega
    · refine ⟨?_, ?_⟩
      · rw [tB_eq S R a b c hs hR', ← hg]
        exact (cont_eq_g18 _ (contB_dvd hw)).symm
      · rw [tB_eq S R a b c hs hR']
        exact (prim_iffB S T hST a b c hs hl).1 hp
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mB] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, hqg, hq2, hq3⟩ := hc
    set a := S - R - c with ha
    have hs : a + R + c = S := by omega
    have hT : 5 * a + 6 * R + 5 * c = T := by omega
    rw [tB_eq S R a R c hs rfl] at hqg hq2 hq3
    have hp := (prim_iffB S T hST a R c hs hT).2 ⟨hq2, hq3⟩
    have hw : (a, R, c) ∈ win S := mem_win.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega, hp⟩
    refine ⟨hw, hT, ?_⟩
    rw [cont_eq_g18 _ (contB_dvd hw)]
    exact hqg
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, -, -, -, -⟩ := mem_win.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs hl ⊢
    unfold levB at hl; simp only at hl
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, trivial⟩ <;> omega
  · intro c _
    rfl

/-- **Lemma 7(ii) for `B`**: the count is `mB · δ ± 36`, `δ` a function of `(S mod 18, R mod 18, g)`. -/
theorem NBg_approx (S T g : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) :
    |(NBg S T g : ℝ) - (mB S (T - 5 * S) : ℝ) *
      (cnt (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18 : ℝ) / 18| ≤ 36 := by
  rw [NBg_eq S T g hST, card_Icc_filter]
  have hfun : (fun c => QB S (T - 5 * S) g (c + 1)) = (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) :=
    funext fun c => propext (QB_mod _ _ _ _)
  simp only [hfun]
  have := cnt_approx (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18 (by norm_num)
    (fun i => by simp only [show i + 18 + 1 = (i + 1) + 18 by ring]; exact QB_per _ _ _ _) (mB S (T - 5 * S))
  push_cast at this ⊢
  linarith

end DodAngles.Lemma7iiB
