import DodAngles.LemmaB1
import DodAngles.Count141

/-! **Lemma B, part 2** (`LEMMAB-SPEC.md`): Region II, by the values of `U`, `W`.
`U = W = 0` is excluded (zero lines); `W = 0 ≠ U`: `c′ | D`, `M` fixes `p₂`, `p₁` is a root of a quadratic:
at most `2τ(D)|H(X)|`; `U = 0 ≠ W`: the same for the swapped data; `U, W ≠ 0`: `(c, Q, M)` fixes the tuple, at most
`X(2ρP₀ + 1)²·2τ` when `|p₁|, |p₂| ≤ P₀`. -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

namespace LBData

variable (L : LBData)

def U (a1 a2 : ℤ) (t : Tup) : ℤ := a1 * L.p1 t.2.2.2.2 - a2 * L.E2 * t.2.2.2.1
def W (a1 a2 : ℤ) (t : Tup) : ℤ := a2 * L.p2 t.2.2.2.2 - a1 * L.E1 * t.2.2.1

lemma rel_UW {a1 a2 D : ℤ} {t : Tup} (h : L.Rel a1 a2 D t) : t.2.1 * L.U a1 a2 t - t.1 * L.W a1 a2 t = D := h

lemma swap_U (a1 a2 : ℤ) (t : Tup) : L.swap.U a2 a1 (tswap t) = L.W a1 a2 t := by
  simp only [U, W, tswap, swap_p1]; (try simp only [swap])

lemma swap_W (a1 a2 : ℤ) (t : Tup) : L.swap.W a2 a1 (tswap t) = L.U a1 a2 t := by
  simp only [U, W, tswap, swap_p2]; (try simp only [swap])

/-- `U = W = 0` is impossible for a good tuple. -/
lemma not_UW {a1 a2 D : ℤ} (ha1 : a1 ≠ 0) (ha2 : a2 ≠ 0) {X : ℕ} {t : Tup} (h : L.Good a1 a2 D X t)
    (hU : L.U a1 a2 t = 0) (hW : L.W a1 a2 t = 0) : False := by
  obtain ⟨-, -, -, -, -, hN, -, -, -, -, -, -, hG, -⟩ := h
  simp only [U, W] at hU hW
  apply hG
  have : a1 * a2 * (L.p1 t.2.2.2.2 * L.p2 t.2.2.2.2) = a1 * a2 * (L.E1 * L.E2 * QuadraticAlgebra.norm t.2.2.2.2) := by
    rw [hN]; linear_combination (L.p2 t.2.2.2.2 * a2) * hU + (a2 * L.E2 * t.2.2.2.1) * hW
  exact mul_left_cancel₀ (mul_ne_zero ha1 ha2) this

open Classical in
/-- **Region II, `W = 0`**: at most `2 τ(D) |H(X)|` tuples. -/
theorem regionII_W (h : L.Ok) {a1 a2 D : ℤ} (ha1 : a1 ≠ 0) (ha2 : a2 ≠ 0) {X : ℕ}
    (T : Finset Tup) (hT : ∀ t ∈ T, L.Good a1 a2 D X t) :
    (T.filter (fun t => L.W a1 a2 t = 0)).card ≤ 2 * (D.natAbs.divisors.card * (Count141.H X).card) := by
  set s := T.filter (fun t => L.W a1 a2 t = 0)
  rcases s.eq_empty_or_nonempty with hs | ⟨t0, ht0⟩
  · rw [hs]; simp
  have hD : D ≠ 0 := by
    intro hD0
    obtain ⟨ht0T, hW0⟩ := Finset.mem_filter.mp ht0
    have hg := hT t0 ht0T
    have hrel := L.rel_UW hg.2.2.2.2.2.2.2.2.2.2.2.2.2
    rw [hW0, hD0, mul_zero, sub_zero] at hrel
    have hU : L.U a1 a2 t0 = 0 := (mul_eq_zero.mp hrel).resolve_left (by have := hg.2.1; omega)
    exact L.not_UW ha1 ha2 hg hU hW0
  set f : Tup → ℤ × ℤ × ℤ := fun t => (t.2.1, t.1, t.2.2.1)
  have himg : s.image f ⊆ (D.natAbs.divisors.image (fun n : ℕ => (n : ℤ))) ×ˢ Count141.H X := by
    intro a ha
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨htT, hW⟩ := Finset.mem_filter.mp ht
    obtain ⟨h1, h2, -, h4, -, -, h7, -, -, -, -, -, -, hr⟩ := hT t htT
    have hrel := L.rel_UW hr
    rw [hW, mul_zero, sub_zero] at hrel
    have hM1 : 1 ≤ |t.2.2.1| := Int.one_le_abs h4
    have hcX : t.1 ≤ X := le_trans (le_mul_of_one_le_right (by omega) hM1) h7
    have hMX : |t.2.2.1| ≤ X := le_trans (le_mul_of_one_le_left (abs_nonneg _) h1) h7
    refine Finset.mem_product.mpr ⟨Finset.mem_image.mpr ⟨t.2.1.toNat, ?_, by show ((t.2.1.toNat : ℕ) : ℤ) = t.2.1; omega⟩,
      Count141.mem_H h1 hcX (abs_le.mp hMX).1 (abs_le.mp hMX).2 h4 h7⟩
    rw [Nat.mem_divisors]
    refine ⟨?_, Int.natAbs_ne_zero.mpr hD⟩
    have : (t.2.1.toNat : ℤ) ∣ D := by rw [Int.toNat_of_nonneg (by omega)]; exact ⟨_, hrel.symm⟩
    exact Int.natCast_dvd.mp this
  have hcard : (s.image f).card ≤ D.natAbs.divisors.card * (Count141.H X).card := by
    refine (Finset.card_le_card himg).trans ?_
    rw [Finset.card_product]; exact Nat.mul_le_mul_right _ Finset.card_image_le
  refine (Finset.card_le_mul_card_image s 2 (fun a ha => ?_)).trans (Nat.mul_le_mul_left _ hcard)
  obtain ⟨ta, hta, hfta⟩ := Finset.mem_image.mp ha
  have hga := hT ta (Finset.mem_filter.mp hta).1
  have hc'0 : a.1 ≠ 0 := by rw [← hfta]; have := hga.2.1; simp only [f]; omega
  have hM00 : a.2.2 ≠ 0 := by rw [← hfta]; exact hga.2.2.2.1
  -- one fibre: `p₁` is a root of a quadratic, and `p₁` fixes the tuple
  set F := s.filter (fun t => f t = a)
  have hF : ∀ t ∈ F, t ∈ T ∧ L.W a1 a2 t = 0 ∧ f t = a := fun t ht => by
    obtain ⟨h1, h2⟩ := Finset.mem_filter.mp ht; obtain ⟨h3, h4⟩ := Finset.mem_filter.mp h1; exact ⟨h3, h4, h2⟩
  -- p₂ from M
  have hp2 : ∀ t ∈ F, a2 * L.p2 t.2.2.2.2 = a1 * L.E1 * a.2.2 := by
    intro t ht; obtain ⟨-, hW, hfa⟩ := hF t ht
    rw [← hfa]; simp only [W, f] at hW ⊢; linarith
  have hinj : Set.InjOn (fun t : Tup => L.p1 t.2.2.2.2) F := by
    intro t ht u hu he
    obtain ⟨htT, -, hft⟩ := hF t ht; obtain ⟨huT, -, hfu⟩ := hF u hu
    have hfe : f t = f u := hft.trans hfu.symm
    simp only [f, Prod.mk.injEq] at hfe
    obtain ⟨e1, e2, e3⟩ := hfe
    have hp2e : L.p2 t.2.2.2.2 = L.p2 u.2.2.2.2 := mul_left_cancel₀ ha2 ((hp2 t ht).trans (hp2 u hu).symm)
    simp only at he
    have hQ : t.2.2.2.2 = u.2.2.2.2 := by
      obtain ⟨r1, r2⟩ := h.hrec t.2.2.2.2; obtain ⟨s1, s2⟩ := h.hrec u.2.2.2.2
      rw [he, hp2e] at r1 r2
      ext
      · exact mul_left_cancel₀ h.hδ (r1.trans s1.symm)
      · exact mul_left_cancel₀ h.hδ (r2.trans s2.symm)
    have hNt := (hT t htT).2.2.2.2.2.1; have hNu := (hT u huT).2.2.2.2.2.1
    rw [hQ, e3, hNu] at hNt
    have hM' := mul_left_cancel₀ (hT u huT).2.2.2.1 hNt.symm
    obtain ⟨t1, t2, t3, t4, t5⟩ := t; obtain ⟨u1, u2, u3, u4, u5⟩ := u
    simp only at e1 e2 e3 hQ hM' ⊢
    rw [e1, e2, e3, hQ, hM']
  rw [← Finset.card_image_of_injOn hinj]
  -- the quadratic
  have hroot : F.image (fun t : Tup => L.p1 t.2.2.2.2) ⊆
      (F.image (fun t : Tup => L.p1 t.2.2.2.2)).filter (fun x =>
        a2 * (-(a.1 * a2 * L.E2 * L.q11)) * x ^ 2 + (a.1 * (a1 * a2 * L.δ ^ 2 * a.2.2 - a2 * L.E2 * L.q12 * (a1 * L.E1 * a.2.2))) * x +
          (-(a.1 * L.E2 * L.q22 * (a1 * L.E1 * a.2.2) ^ 2) - a2 * D * L.δ ^ 2 * a.2.2) = 0) := by
    intro x hx
    refine Finset.mem_filter.mpr ⟨hx, ?_⟩
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hx
    obtain ⟨htT, hW, hfa⟩ := hF t ht
    obtain ⟨-, -, -, -, -, hN, -, -, -, -, -, -, -, hr⟩ := hT t htT
    have hrel := L.rel_UW hr
    rw [hW, mul_zero, sub_zero] at hrel
    have hq := h.qf t.2.2.2.2
    have hp := hp2 t ht
    have hc1 : t.2.1 = a.1 := by rw [← hfa]
    have hM : t.2.2.1 = a.2.2 := by rw [← hfa]
    simp only [U] at hrel
    rw [hc1] at hrel; rw [hM] at hN
    -- a2 δ² M · (c′U) = a2 δ² M D, with N Q = M M′ and δ²NQ = q(p)
    linear_combination (a2 * L.δ ^ 2 * a.2.2) * hrel + (a.1 * a2 * L.E2 * a2) * hq -
      (a.1 * a2 * L.E2 * a2 * L.δ ^ 2) * hN +
      (a.1 * a2 * L.E2 * L.q12 * L.p1 t.2.2.2.2 + a.1 * L.E2 * L.q22 * (a2 * L.p2 t.2.2.2.2 + (a1 * L.E1 * a.2.2))) * hp
  refine (Finset.card_le_card hroot).trans (Count141.card_roots_le_two _ _ _ ?_ _)
  by_cases hE2 : L.E2 = 0
  · right; rw [hE2]; simp only [mul_zero, zero_mul, sub_zero]
    exact mul_ne_zero hc'0 (mul_ne_zero (mul_ne_zero (mul_ne_zero ha1 ha2) (pow_ne_zero 2 h.hδ)) hM00)
  · left; exact mul_ne_zero ha2 (neg_ne_zero.mpr (mul_ne_zero (mul_ne_zero (mul_ne_zero hc'0 ha2) hE2) h.h11))

open Classical in
/-- **Region II, `U = 0`**: the swapped data. -/
theorem regionII_U (h : L.Ok) {a1 a2 D : ℤ} (ha1 : a1 ≠ 0) (ha2 : a2 ≠ 0) {X : ℕ}
    (T : Finset Tup) (hT : ∀ t ∈ T, L.Good a1 a2 D X t) :
    (T.filter (fun t => L.U a1 a2 t = 0)).card ≤ 2 * (D.natAbs.divisors.card * (Count141.H X).card) := by
  have hT' : ∀ t ∈ T.image tswap, L.swap.Good a2 a1 (-D) X t := by
    intro t ht; obtain ⟨u, hu, rfl⟩ := Finset.mem_image.mp ht; exact L.good_swap (hT u hu)
  have hb := L.swap.regionII_W (L.swap_ok h) ha2 ha1 (T.image tswap) hT'
  rw [Int.natAbs_neg] at hb
  refine le_trans ?_ hb
  rw [← Finset.card_image_of_injective _ (Function.LeftInverse.injective tswap_tswap)]
  apply Finset.card_le_card
  intro t ht
  obtain ⟨u, hu, rfl⟩ := Finset.mem_image.mp ht
  obtain ⟨huT, hU⟩ := Finset.mem_filter.mp hu
  exact Finset.mem_filter.mpr ⟨Finset.mem_image_of_mem _ huT, by rw [swap_W]; exact hU⟩

/-- Signed divisors. -/
def sdiv (n : ℤ) : Finset ℤ :=
  n.natAbs.divisors.image (fun k : ℕ => (k : ℤ)) ∪ n.natAbs.divisors.image (fun k : ℕ => -(k : ℤ))

lemma card_sdiv (n : ℤ) : (sdiv n).card ≤ 2 * n.natAbs.divisors.card := by
  refine (Finset.card_union_le _ _).trans ?_
  have := Finset.card_image_le (s := n.natAbs.divisors) (f := fun k : ℕ => (k : ℤ))
  have := Finset.card_image_le (s := n.natAbs.divisors) (f := fun k : ℕ => -(k : ℤ))
  omega

lemma mem_sdiv {m n : ℤ} (hn : n ≠ 0) (h : m ∣ n) : m ∈ sdiv n := by
  have hm : m.natAbs ∈ n.natAbs.divisors := Nat.mem_divisors.mpr ⟨Int.natAbs_dvd_natAbs.mpr h, by omega⟩
  rcases Int.natAbs_eq m with e | e
  · exact Finset.mem_union_left _ (Finset.mem_image.mpr ⟨_, hm, e.symm⟩)
  · exact Finset.mem_union_right _ (Finset.mem_image.mpr ⟨_, hm, e.symm⟩)

lemma card_box (B : ℕ) : (box B).card ≤ (2 * B + 1) ^ 2 := by
  refine Finset.card_image_le.trans ?_
  rw [Finset.card_product, Int.card_Icc]
  have : ((B : ℤ) + 1 - -(B : ℤ)).toNat = 2 * B + 1 := by omega
  rw [this, sq]

open Classical in
/-- **Region II, `U, W ≠ 0`**: with `|p₁|, |p₂| ≤ P₀`, the triple `(c, Q, M)` fixes the tuple. -/
theorem regionII_UW (h : L.Ok) {a1 a2 D : ℤ} {X P0 τQ : ℕ}
    (hτ : ∀ Q ∈ box (L.ρ * P0), Q ≠ 0 → (QuadraticAlgebra.norm Q).natAbs.divisors.card ≤ τQ)
    (T : Finset Tup) (hT : ∀ t ∈ T, L.Good a1 a2 D X t)
    (hP : ∀ t ∈ T, |L.p1 t.2.2.2.2| ≤ P0 ∧ |L.p2 t.2.2.2.2| ≤ P0) :
    (T.filter (fun t => L.U a1 a2 t ≠ 0 ∧ L.W a1 a2 t ≠ 0)).card ≤ X * ((2 * (L.ρ * P0) + 1) ^ 2 * (2 * τQ)) := by
  set s := T.filter (fun t => L.U a1 a2 t ≠ 0 ∧ L.W a1 a2 t ≠ 0)
  set g : Tup → ℤ × ZPhi × ℤ := fun t => (t.1, t.2.2.2.2, t.2.2.1)
  have hinj : Set.InjOn g s := by
    intro t ht u hu he
    obtain ⟨htT, hUt, -⟩ := Finset.mem_filter.mp ht; obtain ⟨huT, hUu, -⟩ := Finset.mem_filter.mp hu
    simp only [g, Prod.mk.injEq] at he
    obtain ⟨e1, e2, e3⟩ := he
    have hNt := (hT t htT).2.2.2.2.2.1; have hNu := (hT u huT).2.2.2.2.2.1
    rw [e2, e3, hNu] at hNt
    have hM' := mul_left_cancel₀ (hT u huT).2.2.2.1 hNt.symm
    have hUe : L.U a1 a2 t = L.U a1 a2 u := by simp only [U]; rw [e2, hM']
    have hWe : L.W a1 a2 t = L.W a1 a2 u := by simp only [W]; rw [e2, e3]
    have rt := L.rel_UW (hT t htT).2.2.2.2.2.2.2.2.2.2.2.2.2
    have ru := L.rel_UW (hT u huT).2.2.2.2.2.2.2.2.2.2.2.2.2
    rw [hUe, hWe, e1] at rt
    have hc' : t.2.1 = u.2.1 := mul_right_cancel₀ hUu (by linarith)
    obtain ⟨t1, t2, t3, t4, t5⟩ := t; obtain ⟨u1, u2, u3, u4, u5⟩ := u
    simp only at e1 e2 e3 hM' hc' ⊢
    rw [e1, e2, e3, hM', hc']
  set Sset := (box (L.ρ * P0)).biUnion (fun Q => ({Q} : Finset ZPhi) ×ˢ sdiv (QuadraticAlgebra.norm Q))
  have himg : s.image g ⊆ Finset.Icc (1 : ℤ) X ×ˢ Sset := by
    intro a ha
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp ha
    obtain ⟨htT, -⟩ := Finset.mem_filter.mp ht
    obtain ⟨h1, -, -, h4, h5, hN, h7, -⟩ := hT t htT
    obtain ⟨hp1, hp2⟩ := hP t htT
    have hcX : t.1 ≤ X := le_trans (le_mul_of_one_le_right (by omega) (Int.one_le_abs h4)) h7
    obtain ⟨q1, q2⟩ := L.Q_bound h (le_refl 1) (by rw [one_mul]; exact hp1) (by rw [one_mul]; exact hp2)
    have hQbox : t.2.2.2.2 ∈ box (L.ρ * P0) := by
      simp only [box, Finset.mem_image, Finset.mem_product, Finset.mem_Icc]
      push_cast
      exact ⟨(t.2.2.2.2.re, t.2.2.2.2.im), ⟨abs_le.mp q1, abs_le.mp q2⟩, rfl⟩
    have hN0 : QuadraticAlgebra.norm t.2.2.2.2 ≠ 0 := by rw [hN]; exact mul_ne_zero h4 h5
    refine Finset.mem_product.mpr ⟨Finset.mem_Icc.mpr ⟨h1, hcX⟩, Finset.mem_biUnion.mpr ⟨_, hQbox, ?_⟩⟩
    exact Finset.mem_product.mpr ⟨Finset.mem_singleton_self _, mem_sdiv hN0 ⟨_, hN⟩⟩
  rw [← Finset.card_image_of_injOn hinj]
  refine (Finset.card_le_card himg).trans ?_
  rw [Finset.card_product, Int.card_Icc]
  have hX1 : ((X : ℤ) + 1 - 1).toNat = X := by omega
  rw [hX1]
  apply Nat.mul_le_mul_left
  refine (Finset.card_biUnion_le_card_mul _ _ (2 * τQ) (fun Q hQ => ?_)).trans
    (Nat.mul_le_mul_right _ (card_box _))
  rw [Finset.card_product, Finset.card_singleton, one_mul]
  refine (card_sdiv _).trans ?_
  by_cases hQ0 : Q = 0
  · rw [hQ0]; simp
  · exact Nat.mul_le_mul_left _ (hτ Q hQ hQ0)

end LBData

end DodAngles.Cusp
