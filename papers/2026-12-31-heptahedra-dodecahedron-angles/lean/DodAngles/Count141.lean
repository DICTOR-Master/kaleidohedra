import Mathlib

/-! The counting core of Theorem 14.1 (step 5 of `THM141-SPEC.md`). Tuples `(c, c′, M, p₁, p₂)` of integers in a box
of size `X` with `σks = ecM + c′p₁` (here `n = σks`, fixed, `n ≠ 0`) and the combination of (2) and (3),
`n′M = fc′q(p₁, p₂) + δcMp₂` (`q(0, 1) = q₂₂ ≠ 0`, `δ ≠ 0`), number at most `3 τ |H(X)|`, where `τ` bounds the
number of divisors of the integers of size `≤ |n| + X` and `H(X)` is the set of `(a, b)`, `1 ≤ a`, `b ≠ 0`,
`a|b| ≤ X`. -/

namespace DodAngles.Count141

/-- The hyperbola set. -/
def H (X : ℕ) : Finset (ℤ × ℤ) :=
  ((Finset.Icc (1 : ℤ) X) ×ˢ (Finset.Icc (-(X : ℤ)) X)).filter (fun ab => ab.2 ≠ 0 ∧ ab.1 * |ab.2| ≤ X)

/-- Roots of a non-zero polynomial of degree at most two. -/
lemma card_roots_le_two (a2 a1 a0 : ℤ) (h : a2 ≠ 0 ∨ a1 ≠ 0) (T : Finset ℤ) :
    (T.filter (fun x => a2 * x ^ 2 + a1 * x + a0 = 0)).card ≤ 2 := by
  open Polynomial in
  set p : ℤ[X] := C a2 * X ^ 2 + C a1 * X + C a0 with hp
  have hp0 : p ≠ 0 := by
    intro h0
    have h2 : p.coeff 2 = a2 := by
      simp only [hp, coeff_add, coeff_C_mul, coeff_X_pow, coeff_X, coeff_C]; norm_num
    have h1 : p.coeff 1 = a1 := by
      simp only [hp, coeff_add, coeff_C_mul, coeff_X_pow, coeff_X, coeff_C]; norm_num
    rw [h0, coeff_zero] at h2 h1
    rcases h with h | h
    · exact h h2.symm
    · exact h h1.symm
  have hsub : T.filter (fun x => a2 * x ^ 2 + a1 * x + a0 = 0) ⊆ p.roots.toFinset := by
    intro x hx
    rw [Finset.mem_filter] at hx
    rw [Multiset.mem_toFinset, mem_roots hp0, IsRoot.def]
    simp [hp, hx.2]
  calc _ ≤ p.roots.toFinset.card := Finset.card_le_card hsub
    _ ≤ p.roots.card := Multiset.toFinset_card_le _
    _ ≤ p.natDegree := card_roots' p
    _ ≤ 2 := by
      rw [hp]
      exact natDegree_quadratic_le

/-- Factorisations `v = c M` with `c ≥ 1`. -/
lemma card_fac (v : ℤ) (hv : v ≠ 0) (T : Finset (ℤ × ℤ)) :
    (T.filter (fun cm => 1 ≤ cm.1 ∧ cm.1 * cm.2 = v)).card ≤ v.natAbs.divisors.card := by
  apply Finset.card_le_card_of_injOn (fun cm => cm.1.toNat)
  · intro cm hcm
    simp only [Finset.coe_filter, Set.mem_setOf_eq] at hcm
    simp only [Finset.mem_coe, Nat.mem_divisors]
    refine ⟨?_, Int.natAbs_ne_zero.mpr hv⟩
    have : (cm.1.toNat : ℤ) ∣ v := by rw [Int.toNat_of_nonneg (by omega)]; exact ⟨cm.2, hcm.2.2.symm⟩
    exact Int.natCast_dvd.mp this
  · intro a ha b hb hab
    simp only [Finset.coe_filter, Set.mem_setOf_eq] at ha hb
    have h1 : a.1 = b.1 := by have := congrArg (fun n : ℕ => (n : ℤ)) hab; simpa [Int.toNat_of_nonneg (by omega : (0:ℤ) ≤ a.1), Int.toNat_of_nonneg (by omega : (0:ℤ) ≤ b.1)] using this
    have h2 : a.2 = b.2 := by
      have : a.1 * a.2 = a.1 * b.2 := by rw [ha.2.2, h1, hb.2.2]
      exact mul_left_cancel₀ (by omega) this
    exact Prod.ext h1 h2

lemma card_H (X : ℕ) : (H X).card ≤ ∑ a ∈ Finset.Icc 1 X, 2 * (X / a) := by
  have hsub : H X ⊆ (Finset.Icc 1 X).biUnion (fun a : ℕ => ({(a : ℤ)} : Finset ℤ) ×ˢ
      (Finset.Icc (-((X / a : ℕ) : ℤ)) (-1) ∪ Finset.Icc 1 ((X / a : ℕ) : ℤ))) := by
    rintro ⟨a, b⟩ hab
    simp only [H, Finset.mem_filter, Finset.mem_product, Finset.mem_Icc] at hab
    obtain ⟨⟨⟨ha1, haX⟩, -⟩, hb0, hab⟩ := hab
    simp only [Finset.mem_biUnion, Finset.mem_Icc, Finset.mem_product, Finset.mem_singleton, Finset.mem_union]
    have ha : (0 : ℤ) < a := by omega
    have key : |b| ≤ ((X / a.toNat : ℕ) : ℤ) := by
      have hdiv : ((X / a.toNat : ℕ) : ℤ) = (X : ℤ) / a := by
        rw [Int.natCast_div, Int.toNat_of_nonneg ha.le]
      rw [hdiv, Int.le_ediv_iff_mul_le ha]
      linarith [mul_comm a |b|]
    refine ⟨a.toNat, ⟨by omega, by omega⟩, by omega, ?_⟩
    rcases abs_cases b with ⟨h1, _⟩ | ⟨h1, _⟩ <;> [right; left] <;> constructor <;> omega
  refine (Finset.card_le_card hsub).trans (Finset.card_biUnion_le.trans (Finset.sum_le_sum fun a _ => ?_))
  rw [Finset.card_product, Finset.card_singleton, one_mul]
  refine (Finset.card_union_le _ _).trans ?_
  simp only [Int.card_Icc]
  omega

/-- The tuples `(c, c′, M, p₁, p₂)` of step 5. -/
def S0 (e f δ q11 q12 q22 n n' : ℤ) (X : ℕ) : Finset (ℤ × ℤ × ℤ × ℤ × ℤ) :=
  ((Finset.Icc (1 : ℤ) X) ×ˢ (Finset.Icc (1 : ℤ) X) ×ˢ (Finset.Icc (-(X : ℤ)) X) ×ˢ (Finset.Icc (-(X : ℤ)) X) ×ˢ
    (Finset.Icc (-(X : ℤ)) X)).filter (fun t => t.2.2.1 ≠ 0 ∧ t.1 * |t.2.2.1| ≤ X ∧ t.2.1 * |t.2.2.2.1| ≤ X ∧
      t.2.1 * |t.2.2.2.2| ≤ X ∧ (t.2.2.2.1 ≠ 0 ∨ t.2.2.2.2 ≠ 0) ∧ n = e * t.1 * t.2.2.1 + t.2.1 * t.2.2.2.1 ∧
      n' * t.2.2.1 = f * t.2.1 * (q11 * t.2.2.2.1 ^ 2 + q12 * t.2.2.2.1 * t.2.2.2.2 + q22 * t.2.2.2.2 ^ 2) +
        δ * t.1 * t.2.2.1 * t.2.2.2.2)

/-- A fibre with `c, c′, M, p₁` fixed and `p₂` a root of a non-zero quadratic has at most two elements. -/
lemma fiber_p2 (s : Finset (ℤ × ℤ × ℤ × ℤ × ℤ)) (c c' M p1 a2 a1 a0 : ℤ) (h : a2 ≠ 0 ∨ a1 ≠ 0)
    (hs : ∀ t ∈ s, t.1 = c ∧ t.2.1 = c' ∧ t.2.2.1 = M ∧ t.2.2.2.1 = p1 ∧
      a2 * t.2.2.2.2 ^ 2 + a1 * t.2.2.2.2 + a0 = 0) : s.card ≤ 2 := by
  have hinj : Set.InjOn (fun t : ℤ × ℤ × ℤ × ℤ × ℤ => t.2.2.2.2) s := by
    intro a ha b hb hab
    obtain ⟨a1', a2', a3', a4', -⟩ := hs a ha; obtain ⟨b1', b2', b3', b4', -⟩ := hs b hb
    obtain ⟨x1, x2, x3, x4, x5⟩ := a; obtain ⟨y1, y2, y3, y4, y5⟩ := b
    simp_all
  rw [← Finset.card_image_of_injOn hinj]
  have : s.image (fun t => t.2.2.2.2) = (s.image (fun t => t.2.2.2.2)).filter
      (fun x => a2 * x ^ 2 + a1 * x + a0 = 0) := by
    refine (Finset.filter_true_of_mem ?_).symm
    intro x hx
    obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hx
    exact (hs t ht).2.2.2.2
  rw [this]
  exact card_roots_le_two a2 a1 a0 h _

/-- Factorisations `w = e·(c M)` with `c ≥ 1`, `M ≠ 0`. -/
lemma card_fac' (e w : ℤ) (he : e ≠ 0) (τm : ℕ) (hτ : ∀ v : ℤ, v ≠ 0 → |v| ≤ |w| → v.natAbs.divisors.card ≤ τm)
    (T : Finset (ℤ × ℤ)) (hT : ∀ cm ∈ T, 1 ≤ cm.1 ∧ cm.2 ≠ 0 ∧ e * (cm.1 * cm.2) = w) : T.card ≤ τm := by
  rcases T.eq_empty_or_nonempty with h | ⟨cm0, hcm0⟩
  · simp [h]
  obtain ⟨h1, h2, h3⟩ := hT cm0 hcm0
  have hw : w ≠ 0 := by rw [← h3]; exact mul_ne_zero he (mul_ne_zero (by omega) h2)
  set v := w / e
  have hv : ∀ cm ∈ T, cm.1 * cm.2 = v := fun cm hcm => by
    obtain ⟨-, -, h⟩ := hT cm hcm; rw [show v = w / e from rfl, ← h, Int.mul_ediv_cancel_left _ he]
  have hv0 : v ≠ 0 := by rw [← hv cm0 hcm0]; exact mul_ne_zero (by omega) h2
  have hvw : |v| ≤ |w| := by
    rw [← h3, ← hv cm0 hcm0, abs_mul e]
    exact le_mul_of_one_le_left (abs_nonneg _) (Int.one_le_abs he)
  calc T.card = (T.filter (fun cm => 1 ≤ cm.1 ∧ cm.1 * cm.2 = v)).card := by
        rw [Finset.filter_true_of_mem]; intro cm hcm; exact ⟨(hT cm hcm).1, hv cm hcm⟩
    _ ≤ v.natAbs.divisors.card := card_fac v hv0 T
    _ ≤ τm := hτ v hv0 hvw

lemma mem_H {a b : ℤ} {X : ℕ} (h1 : 1 ≤ a) (h2 : a ≤ X) (h3 : -(X : ℤ) ≤ b) (h4 : b ≤ X) (h5 : b ≠ 0)
    (h6 : a * |b| ≤ X) : (a, b) ∈ H X := by
  simp only [H, Finset.mem_filter, Finset.mem_product, Finset.mem_Icc]; exact ⟨⟨⟨h1, h2⟩, h3, h4⟩, h5, h6⟩

set_option maxHeartbeats 1000000 in
/-- **The count of step 5**: at most `3 τ |H(X)|` tuples. -/
theorem card_S0 (e f δ q11 q12 q22 n n' : ℤ) (X : ℕ) (hδ : δ ≠ 0) (hq : q22 ≠ 0) (hn : n ≠ 0) (τm : ℕ)
    (hτ : ∀ v : ℤ, v ≠ 0 → |v| ≤ |n| + X → v.natAbs.divisors.card ≤ τm) :
    (S0 e f δ q11 q12 q22 n n' X).card ≤ 3 * τm * (H X).card := by
  set S := S0 e f δ q11 q12 q22 n n' X
  have mem : ∀ t ∈ S, (1 ≤ t.1 ∧ t.1 ≤ X) ∧ (1 ≤ t.2.1 ∧ t.2.1 ≤ X) ∧ (-(X : ℤ) ≤ t.2.2.1 ∧ t.2.2.1 ≤ X) ∧
      (-(X : ℤ) ≤ t.2.2.2.1 ∧ t.2.2.2.1 ≤ X) ∧ (-(X : ℤ) ≤ t.2.2.2.2 ∧ t.2.2.2.2 ≤ X) ∧ t.2.2.1 ≠ 0 ∧
      t.1 * |t.2.2.1| ≤ X ∧ t.2.1 * |t.2.2.2.1| ≤ X ∧ t.2.1 * |t.2.2.2.2| ≤ X ∧ (t.2.2.2.1 ≠ 0 ∨ t.2.2.2.2 ≠ 0) ∧
      n = e * t.1 * t.2.2.1 + t.2.1 * t.2.2.2.1 ∧
      n' * t.2.2.1 = f * t.2.1 * (q11 * t.2.2.2.1 ^ 2 + q12 * t.2.2.2.1 * t.2.2.2.2 + q22 * t.2.2.2.2 ^ 2) +
        δ * t.1 * t.2.2.1 * t.2.2.2.2 := by
    intro t ht
    simp only [S, S0, Finset.mem_filter, Finset.mem_product, Finset.mem_Icc] at ht
    tauto
  have quad : ∀ t ∈ S, (f * t.2.1 * q22) * t.2.2.2.2 ^ 2 + (f * t.2.1 * q12 * t.2.2.2.1 + δ * t.1 * t.2.2.1) *
      t.2.2.2.2 + (f * t.2.1 * q11 * t.2.2.2.1 ^ 2 - n' * t.2.2.1) = 0 := by
    intro t ht; obtain ⟨-, -, -, -, -, -, -, -, -, -, -, h⟩ := mem t ht; linear_combination (-1 : ℤ) * h
  have nz : ∀ t ∈ S, f * t.2.1 * q22 ≠ 0 ∨ f * t.2.1 * q12 * t.2.2.2.1 + δ * t.1 * t.2.2.1 ≠ 0 := by
    intro t ht; obtain ⟨⟨h1, -⟩, ⟨h2, -⟩, -, -, -, hM, -⟩ := mem t ht
    by_cases hf : f = 0
    · right; simp only [hf, zero_mul, zero_add]; exact mul_ne_zero (mul_ne_zero hδ (by omega)) hM
    · left; exact mul_ne_zero (mul_ne_zero hf (by omega)) hq
  have hτn : ∀ v : ℤ, v ≠ 0 → |v| ≤ |n| → v.natAbs.divisors.card ≤ τm :=
    fun v hv h => hτ v hv (by omega)
  -- the fibre over fixed `c, c′, M, p₁`
  have fib2 : ∀ s ⊆ S, ∀ c c' M p1 : ℤ, (∀ t ∈ s, t.1 = c ∧ t.2.1 = c' ∧ t.2.2.1 = M ∧ t.2.2.2.1 = p1) →
      s.card ≤ 2 := by
    intro s hs c c' M p1 hfix
    rcases s.eq_empty_or_nonempty with h | ⟨t0, ht0⟩
    · simp [h]
    obtain ⟨e1, e2, e3, e4⟩ := hfix t0 ht0
    refine fiber_p2 s c c' M p1 (f * c' * q22) (f * c' * q12 * p1 + δ * c * M) (f * c' * q11 * p1 ^ 2 - n' * M)
      ?_ ?_
    · have := nz t0 (hs ht0); rwa [e1, e2, e3, e4] at this
    · intro t ht; obtain ⟨h1, h2, h3, h4⟩ := hfix t ht
      refine ⟨h1, h2, h3, h4, ?_⟩; have := quad t (hs ht); rwa [h1, h2, h3, h4] at this
  rw [← Finset.card_filter_add_card_filter_not (p := fun t => t.2.2.2.1 ≠ 0)]
  have P1 : (S.filter (fun t => t.2.2.2.1 ≠ 0)).card ≤ 2 * τm * (H X).card := by
    set s1 := S.filter (fun t => t.2.2.2.1 ≠ 0)
    have hs1 : ∀ t ∈ s1, t ∈ S ∧ t.2.2.2.1 ≠ 0 := fun t ht => Finset.mem_filter.mp ht
    by_cases he : e = 0
    · have himg : s1.image (fun t => (t.1, t.2.2.1)) ⊆ H X := by
        intro b hb; obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hb
        obtain ⟨⟨a1, a2⟩, -, ⟨a3, a4⟩, -, -, hM, hcM, -⟩ := mem t (hs1 t ht).1
        exact mem_H a1 (by omega) a3 a4 hM hcM
      refine (Finset.card_le_mul_card_image (f := fun t => (t.1, t.2.2.1)) s1 (2 * τm) ?_).trans
        (Nat.mul_le_mul_left _ (Finset.card_le_card himg))
      intro b _
      set F := s1.filter (fun t => (t.1, t.2.2.1) = b)
      have hF : ∀ t ∈ F, t ∈ s1 ∧ (t.1, t.2.2.1) = b := fun t ht => Finset.mem_filter.mp ht
      refine (Finset.card_le_mul_card_image (f := fun t => (t.2.1, t.2.2.2.1)) F 2 ?_).trans ?_
      · intro b' _
        refine fib2 _ (fun t ht => (hs1 t (hF t (Finset.mem_filter.mp ht).1).1).1) b.1 b'.1 b.2 b'.2 ?_
        intro t ht; obtain ⟨htF, hb'⟩ := Finset.mem_filter.mp ht; obtain ⟨-, hb⟩ := hF t htF
        rw [← hb, ← hb']; exact ⟨rfl, rfl, rfl, rfl⟩
      · refine Nat.mul_le_mul_left _ (card_fac' 1 n one_ne_zero τm hτn _ ?_)
        intro cm hcm; obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hcm
        obtain ⟨htS, hp1⟩ := hs1 t (hF t ht).1
        obtain ⟨-, ⟨a1, -⟩, -, -, -, -, -, -, -, -, hn1, -⟩ := mem t htS
        exact ⟨a1, hp1, by rw [hn1, he]; ring⟩
    · have himg : s1.image (fun t => (t.2.1, t.2.2.2.1)) ⊆ H X := by
        intro b hb; obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hb
        obtain ⟨htS, hp1⟩ := hs1 t ht
        obtain ⟨-, ⟨a1, a2⟩, -, ⟨a3, a4⟩, -, -, -, hc', -⟩ := mem t htS
        exact mem_H a1 a2 a3 a4 hp1 hc'
      refine (Finset.card_le_mul_card_image (f := fun t => (t.2.1, t.2.2.2.1)) s1 (2 * τm) ?_).trans
        (Nat.mul_le_mul_left _ (Finset.card_le_card himg))
      intro b _
      set F := s1.filter (fun t => (t.2.1, t.2.2.2.1) = b)
      have hF : ∀ t ∈ F, t ∈ s1 ∧ (t.2.1, t.2.2.2.1) = b := fun t ht => Finset.mem_filter.mp ht
      refine (Finset.card_le_mul_card_image (f := fun t => (t.1, t.2.2.1)) F 2 ?_).trans ?_
      · intro b' _
        refine fib2 _ (fun t ht => (hs1 t (hF t (Finset.mem_filter.mp ht).1).1).1) b'.1 b.1 b'.2 b.2 ?_
        intro t ht; obtain ⟨htF, hb'⟩ := Finset.mem_filter.mp ht; obtain ⟨-, hb⟩ := hF t htF
        rw [← hb, ← hb']; exact ⟨rfl, rfl, rfl, rfl⟩
      · rcases F.eq_empty_or_nonempty with h | ⟨t0, ht0⟩
        · simp [h]
        obtain ⟨htS1, hb⟩ := hF t0 ht0
        obtain ⟨-, ⟨a1, -⟩, -, -, -, -, -, hc', -⟩ := mem t0 (hs1 t0 htS1).1
        have hbX : |b.1 * b.2| ≤ X := by
          rw [← hb, abs_mul, abs_of_pos (by omega : (0:ℤ) < t0.2.1)]; exact hc'
        refine Nat.mul_le_mul_left _ (card_fac' e (n - b.1 * b.2) he τm ?_ _ ?_)
        · intro v hv hvw
          refine hτ v hv ?_
          calc |v| ≤ |n - b.1 * b.2| := hvw
            _ ≤ |n| + |b.1 * b.2| := abs_sub _ _
            _ ≤ |n| + X := by linarith
        · intro cm hcm; obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hcm
          obtain ⟨htS1', hb'⟩ := hF t ht
          obtain ⟨⟨a1', -⟩, -, -, -, -, hM, -, -, -, -, hn1, -⟩ := mem t (hs1 t htS1').1
          exact ⟨a1', hM, by rw [← hb', hn1]; ring⟩
  have P2 : (S.filter (fun t => ¬ t.2.2.2.1 ≠ 0)).card ≤ τm * (H X).card := by
    set s2 := S.filter (fun t => ¬ t.2.2.2.1 ≠ 0)
    have hs2 : ∀ t ∈ s2, t ∈ S ∧ t.2.2.2.1 = 0 := fun t ht => by
      have := Finset.mem_filter.mp ht; exact ⟨this.1, not_not.mp this.2⟩
    by_cases he : e = 0
    · have : s2 = ∅ := by
        refine Finset.eq_empty_of_forall_notMem fun t ht => ?_
        obtain ⟨htS, hp1⟩ := hs2 t ht
        obtain ⟨-, -, -, -, -, -, -, -, -, -, hn1, -⟩ := mem t htS
        exact hn (by rw [hn1, he, hp1]; ring)
      simp [this]
    have himg : s2.image (fun t => (t.2.1, t.2.2.2.2)) ⊆ H X := by
      intro b hb; obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hb
      obtain ⟨htS, hp1⟩ := hs2 t ht
      obtain ⟨-, ⟨a1, a2⟩, -, -, ⟨a3, a4⟩, -, -, -, hc', hor, -⟩ := mem t htS
      exact mem_H a1 a2 a3 a4 (hor.resolve_left (by simp [hp1])) hc'
    refine (Finset.card_le_mul_card_image (f := fun t => (t.2.1, t.2.2.2.2)) s2 τm ?_).trans (Nat.mul_le_mul_left _ (Finset.card_le_card himg))
    intro b _
    set F := s2.filter (fun t => (t.2.1, t.2.2.2.2) = b)
    have hF : ∀ t ∈ F, t ∈ s2 ∧ (t.2.1, t.2.2.2.2) = b := fun t ht => Finset.mem_filter.mp ht
    refine (Finset.card_le_mul_card_image (f := fun t => (t.1, t.2.2.1)) F 1 ?_).trans ?_
    · intro b' _
      refine Finset.card_le_one.mpr fun x hx y hy => ?_
      obtain ⟨hxF, hx'⟩ := Finset.mem_filter.mp hx; obtain ⟨hyF, hy'⟩ := Finset.mem_filter.mp hy
      obtain ⟨hx2, hxb⟩ := hF x hxF; obtain ⟨hy2, hyb⟩ := hF y hyF
      have px := (hs2 x hx2).2; have py := (hs2 y hy2).2
      obtain ⟨x1, x2, x3, x4, x5⟩ := x; obtain ⟨y1, y2, y3, y4, y5⟩ := y
      have e1 := hx'.trans hy'.symm; have e2 := hxb.trans hyb.symm
      simp only [Prod.mk.injEq] at e1 e2 px py ⊢
      exact ⟨e1.1, e2.1, e1.2, px.trans py.symm, e2.2⟩
    · rw [one_mul]
      refine card_fac' e n he τm hτn _ ?_
      intro cm hcm; obtain ⟨t, ht, rfl⟩ := Finset.mem_image.mp hcm
      obtain ⟨htS2, -⟩ := hF t ht; obtain ⟨htS, hp1⟩ := hs2 t htS2
      obtain ⟨⟨a1, -⟩, -, -, -, -, hM, -, -, -, -, hn1, -⟩ := mem t htS
      exact ⟨a1, hM, by rw [hn1, hp1]; ring⟩
  nlinarith [P1, P2]

end DodAngles.Count141
