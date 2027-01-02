import Mathlib
import DodAngles.Lemma7
import DodAngles.PerCount

/-!
# Lemma 7(ii) for the map `A`

Fix a level `S`, a partner sum `T = 3a + 6b + 5c` and a content `g`. The triples of the window with `a + b + c = S`
and `3a + 6b + 5c = T` lie on the line `3b + 2c = R`, `R = T − 3S`, one for each `c` with `1 ≤ c ≤ mA(S, R)`
(`mA = min((R − 1)/5, 3S − 3 − R)`) and `3 ∣ R − 2c`. When every prime dividing both `S` and `T` is 2 or 3, the
conditions "primitive" and "content of `At` is `g`" depend only on `t` modulo 18 along the line, so the condition
`Q S R g c` on `c` has period 54 (`Q_per`) and depends on `S`, `R` only modulo 54 (`Q_mod`).
`NAg_eq`: the count is `#{1 ≤ c ≤ mA : Q c}`. `NAg_approx`: it is `mA · δ ± 108`, with `δ = #{c < 54 : Q (c+1)}/54`
a function of `(S mod 54, R mod 54, g)`: the paper's `N(S, S′) = Σ_g S·Λ(gS′/S) + O(1)` for `A`, with the
piecewise linear `mA` in place of `S·Λ`.

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma7ii

open DodAngles.Lemma7 DodAngles.PerCount

/-- The triple of the line `a + b + c = S`, `3b + 2c = R` at `c`, over the integers. -/
def tZ (S R c : ℕ) : ℤ × ℤ × ℤ := ((S : ℤ) - ((R : ℤ) - 2 * c) / 3 - c, ((R : ℤ) - 2 * c) / 3, c)

/-- `A` over the integers. -/
def eAZ (t : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ := (3 * t.1 + 10 * t.2.2, 3 * t.2.1 - 3 * t.2.2, 3 * t.2.1 - 2 * t.2.2)

/-- `d` divides every entry. -/
def all3 (d : ℤ) (e : ℤ × ℤ × ℤ) : Prop := d ∣ e.1 ∧ d ∣ e.2.1 ∧ d ∣ e.2.2

instance (d : ℤ) (e : ℤ × ℤ × ℤ) : Decidable (all3 d e) := by unfold all3; infer_instance

/-- The content, when it divides 9. -/
def g9 (e : ℤ × ℤ × ℤ) : ℕ := if all3 9 e then 9 else if all3 3 e then 3 else 1

/-- The condition on `c`. -/
def Q (S R g c : ℕ) : Prop :=
  (3 : ℤ) ∣ (R : ℤ) - 2 * c ∧ g9 (eAZ (tZ S R c)) = g ∧ ¬ all3 2 (tZ S R c) ∧ ¬ all3 3 (tZ S R c)

instance (S R g c : ℕ) : Decidable (Q S R g c) := by unfold Q; infer_instance

lemma g9_eq (x y : ℤ × ℤ × ℤ) (d1 : 18 ∣ y.1 - x.1) (d2 : 18 ∣ y.2.1 - x.2.1) (d3 : 18 ∣ y.2.2 - x.2.2) :
    g9 (eAZ y) = g9 (eAZ x) := by
  obtain ⟨x1, x2, x3⟩ := x; obtain ⟨y1, y2, y3⟩ := y
  simp only [g9, all3, eAZ] at *
  have e1 : (9 : ℤ) ∣ 3 * y1 + 10 * y3 ↔ (9 : ℤ) ∣ 3 * x1 + 10 * x3 := by omega
  have e2 : (9 : ℤ) ∣ 3 * y2 - 3 * y3 ↔ (9 : ℤ) ∣ 3 * x2 - 3 * x3 := by omega
  have e3 : (9 : ℤ) ∣ 3 * y2 - 2 * y3 ↔ (9 : ℤ) ∣ 3 * x2 - 2 * x3 := by omega
  have f1 : (3 : ℤ) ∣ 3 * y1 + 10 * y3 ↔ (3 : ℤ) ∣ 3 * x1 + 10 * x3 := by omega
  have f2 : (3 : ℤ) ∣ 3 * y2 - 3 * y3 ↔ (3 : ℤ) ∣ 3 * x2 - 3 * x3 := by omega
  have f3 : (3 : ℤ) ∣ 3 * y2 - 2 * y3 ↔ (3 : ℤ) ∣ 3 * x2 - 2 * x3 := by omega
  exact if_congr (and_congr e1 (and_congr e2 e3)) rfl (if_congr (and_congr f1 (and_congr f2 f3)) rfl rfl)

lemma all3_eq (d : ℤ) (hd : d ∣ 18) (x y : ℤ × ℤ × ℤ) (d1 : 18 ∣ y.1 - x.1) (d2 : 18 ∣ y.2.1 - x.2.1)
    (d3 : 18 ∣ y.2.2 - x.2.2) : all3 d y ↔ all3 d x := by
  have k1 := dvd_trans hd d1; have k2 := dvd_trans hd d2; have k3 := dvd_trans hd d3
  unfold all3
  constructor
  · rintro ⟨h1, h2, h3⟩
    refine ⟨?_, ?_, ?_⟩
    · have := dvd_sub h1 k1; simpa using this
    · have := dvd_sub h2 k2; simpa using this
    · have := dvd_sub h3 k3; simpa using this
  · rintro ⟨h1, h2, h3⟩
    refine ⟨?_, ?_, ?_⟩
    · have := dvd_add h1 k1; simpa using this
    · have := dvd_add h2 k2; simpa using this
    · have := dvd_add h3 k3; simpa using this

lemma Q_congr (g S R c S' R' c' : ℕ) (h3 : (3 : ℤ) ∣ (R : ℤ) - 2 * c ↔ (3 : ℤ) ∣ (R' : ℤ) - 2 * c')
    (hsh : (3 : ℤ) ∣ (R : ℤ) - 2 * c → 18 ∣ (tZ S' R' c').1 - (tZ S R c).1 ∧
      18 ∣ (tZ S' R' c').2.1 - (tZ S R c).2.1 ∧ 18 ∣ (tZ S' R' c').2.2 - (tZ S R c).2.2) :
    Q S R g c ↔ Q S' R' g c' := by
  unfold Q
  by_cases h : (3 : ℤ) ∣ (R : ℤ) - 2 * c
  · obtain ⟨d1, d2, d3⟩ := hsh h
    rw [g9_eq _ _ d1 d2 d3, all3_eq 2 (by norm_num) _ _ d1 d2 d3, all3_eq 3 (by norm_num) _ _ d1 d2 d3]
    simp only [h, h3.1 h, true_and]
  · simp only [h, h3, false_and] at *
    exact ⟨False.elim, fun h' => h (h3.2 h'.1)⟩

lemma Q_per (S R g c : ℕ) : Q S R g (c + 54) ↔ Q S R g c := by
  refine (Q_congr g S R c S R (c + 54) (by push_cast; omega) ?_).symm
  intro h
  simp only [tZ]; push_cast
  refine ⟨?_, ?_, ?_⟩ <;> omega

lemma Q_addS (S R g c k : ℕ) : Q (S + 54 * k) R g c ↔ Q S R g c := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [← ih]
    refine (Q_congr g (S + 54 * k) R c (S + 54 * (k + 1)) R c Iff.rfl ?_).symm
    intro h
    simp only [tZ]; push_cast
    refine ⟨?_, ?_, ?_⟩ <;> omega

lemma Q_addR (S R g c k : ℕ) : Q S (R + 54 * k) g c ↔ Q S R g c := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [← ih]
    refine (Q_congr g S (R + 54 * k) c S (R + 54 * (k + 1)) c (by push_cast; omega) ?_).symm
    intro h
    simp only [tZ]; push_cast
    refine ⟨?_, ?_, ?_⟩ <;> omega

/-- **`Q` depends on `S`, `R` only modulo 54.** -/
theorem Q_mod (S R g c : ℕ) : Q S R g c ↔ Q (S % 54) (R % 54) g c := by
  conv_lhs => rw [← Nat.mod_add_div S 54, ← Nat.mod_add_div R 54]
  rw [Q_addS, Q_addR]

/-! ### The count on the line -/

/-- The count of the window triples with level `S`, partner sum `T` and content `g`. -/
def NAg (S T g : ℕ) : ℕ := ((win S).filter (fun t => levA t = T ∧ cont (entA t) = g)).card

/-- The length of the window on the line. -/
def mA (S R : ℕ) : ℕ := min ((R - 1) / 5) (3 * S - 3 - R)

lemma cont_eq_g9 (e : ℤ × ℤ × ℤ) (h : cont e ∣ 9) : cont e = g9 e := by
  have hd : ∀ d : ℤ, all3 d e ↔ d ∣ (cont e : ℤ) := by
    intro d
    obtain ⟨c1, c2, c3⟩ := cont_dvd e
    constructor
    · rintro ⟨h1, h2, h3⟩
      exact Int.dvd_coe_gcd h1 (Int.dvd_coe_gcd h2 h3)
    · intro hd
      exact ⟨dvd_trans hd c1, dvd_trans hd c2, dvd_trans hd c3⟩
  have hle := Nat.le_of_dvd (by norm_num) h
  unfold g9
  simp only [hd 9, hd 3]
  generalize cont e = k at h hle ⊢
  interval_cases k <;> simp_all <;> omega

lemma prim_iff (S T : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) (a b c : ℕ)
    (hS : a + b + c = S) (hT : 3 * a + 6 * b + 5 * c = T) :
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
    have pT : p ∣ T := hT ▸ dvd_add (dvd_add (dvd_mul_of_dvd_right pa 3) (dvd_mul_of_dvd_right pb 6))
      (dvd_mul_of_dvd_right pc 5)
    rcases hST p hp pS pT with rfl | rfl
    · exact n2 ⟨by exact_mod_cast pa, by exact_mod_cast pb, by exact_mod_cast pc⟩
    · exact n3 ⟨by exact_mod_cast pa, by exact_mod_cast pb, by exact_mod_cast pc⟩

lemma tZ_eq (S R a b c : ℕ) (hS : a + b + c = S) (hR : 3 * b + 2 * c = R) :
    tZ S R c = ((a : ℤ), (b : ℤ), (c : ℤ)) := by
  simp only [tZ, Prod.mk.injEq]
  refine ⟨?_, ?_, trivial⟩ <;> omega

/-- **The count is a count of `c` on an interval.** -/
theorem NAg_eq (S T g : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) :
    NAg S T g = ((Icc 1 (mA S (T - 3 * S))).filter (Q S (T - 3 * S) g)).card := by
  unfold NAg
  set R := T - 3 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - (R - 2 * c) / 3 - c, (R - 2 * c) / 3, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg⟩ := ht
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs h1 h3 hcb hp hl hg ⊢
    unfold levA at hl; simp only at hl
    have hR' : 3 * b + 2 * c = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mA]; omega
    · refine ⟨by push_cast; omega, ?_, ?_⟩
      · rw [tZ_eq S R a b c hs hR', ← hg]
        exact (cont_eq_g9 _ (contA_dvd hw)).symm
      · rw [tZ_eq S R a b c hs hR']
        exact (prim_iff S T hST a b c hs hl).1 hp
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mA] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, hq3, hqg, hq2, hq3'⟩ := hc
    have h3 : 3 ∣ R - 2 * c := by omega
    set b := (R - 2 * c) / 3 with hb
    set a := S - b - c with ha
    have hs : a + b + c = S := by omega
    have hR' : 3 * b + 2 * c = R := by omega
    have hT : 3 * a + 6 * b + 5 * c = T := by omega
    rw [tZ_eq S R a b c hs hR'] at hqg hq2 hq3'
    have hp := (prim_iff S T hST a b c hs hT).2 ⟨hq2, hq3'⟩
    have hw : (a, b, c) ∈ win S := mem_win.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega, hp⟩
    refine ⟨hw, hT, ?_⟩
    rw [cont_eq_g9 _ (contA_dvd hw)]
    exact hqg
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, -, -, -, -⟩ := mem_win.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs hl ⊢
    unfold levA at hl; simp only at hl
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, trivial⟩ <;> omega
  · intro c _
    rfl

lemma card_Icc_filter (P : ℕ → Prop) [DecidablePred P] (m : ℕ) :
    ((Icc 1 m).filter P).card = cnt (fun c => P (c + 1)) m := by
  rw [card_filter]
  unfold cnt
  induction m with
  | zero => simp
  | succ m ih => rw [sum_Icc_succ_top (by omega), ih, sum_range_succ]

/-- **Lemma 7(ii) for `A`**: the count is `mA · δ ± 108`, `δ` a function of `(S mod 54, R mod 54, g)`. -/
theorem NAg_approx (S T g : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) :
    |(NAg S T g : ℝ) - (mA S (T - 3 * S) : ℝ) *
      (cnt (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54 : ℝ) / 54| ≤ 108 := by
  rw [NAg_eq S T g hST, card_Icc_filter]
  have hfun : (fun c => Q S (T - 3 * S) g (c + 1)) = (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) :=
    funext fun c => propext (Q_mod _ _ _ _)
  simp only [hfun]
  have := cnt_approx (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54 (by norm_num)
    (fun i => by simp only [show i + 54 + 1 = (i + 1) + 54 by ring]; exact Q_per _ _ _ _) (mA S (T - 3 * S))
  push_cast at this ⊢
  linarith

end DodAngles.Lemma7ii
