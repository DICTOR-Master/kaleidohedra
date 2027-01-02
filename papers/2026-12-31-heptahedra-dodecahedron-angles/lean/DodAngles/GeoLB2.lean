import DodAngles.GeoLB1
import DodAngles.LemmaBEps

/-! Towards `h2`: a link of a carrying pair gives a good tuple of Lemma B (instance `a` for the first side, instance `b`
for the second), with the zero lines of `CuspZL` and the ray of the link recovered from the tuple. -/

namespace DodAngles.Cusp

open HeptaAngles ZPhi QuadraticAlgebra DodAngles

lemma Gz_scale (e1 e2 : ℤ) (mu mu' P : ZPhi) (n : ℤ) :
    Gz e1 e2 mu mu' ((n : ZPhi) * P) = n ^ 2 * Gz e1 e2 mu mu' P := by
  simp only [Gz]
  rw [map_mul, QuadraticAlgebra.norm_intCast, show mu * ((n : ZPhi) * P) = (n : ZPhi) * (mu * P) by ring,
    show star mu' * ((n : ZPhi) * P) = (n : ZPhi) * (star mu' * P) by ring, trace_intCast_mul, trace_intCast_mul]
  simp only [Int.cast_id]; ring

lemma trace_star' (z : ZPhi) : trace (star z) = trace z := by
  simp [trace_def, re_star, im_star]; ring

lemma rcont_coprime {A A' B B' : ZPhi} (hcop : IsCoprime A A') (hB : A = ((rcont A : ℤ) : ZPhi) * B)
    (hB' : A' = ((rcont A' : ℤ) : ZPhi) * B') : IsCoprime (rcont A : ℤ) (rcont A' : ℤ) := by
  rw [Int.isCoprime_iff_gcd_eq_one]
  obtain ⟨x, y, hxy⟩ := hcop
  obtain ⟨a, ha⟩ := Int.gcd_dvd_left (a := (rcont A : ℤ)) (b := (rcont A' : ℤ))
  obtain ⟨b, hb⟩ := Int.gcd_dvd_right (a := (rcont A : ℤ)) (b := (rcont A' : ℤ))
  set g : ℤ := ((Int.gcd (rcont A : ℤ) (rcont A' : ℤ) : ℕ) : ℤ) with hg
  have hdvd : ((g : ℤ) : ZPhi) ∣ 1 := by
    refine ⟨x * (a : ZPhi) * B + y * (b : ZPhi) * B', ?_⟩
    rw [← hxy, hB, hB', ha, hb]; push_cast; ring
  obtain ⟨w, hw⟩ := hdvd
  have hN := congrArg QuadraticAlgebra.norm hw
  rw [map_mul, QuadraticAlgebra.norm_intCast, map_one] at hN
  have h1 : g ^ 2 ∣ 1 := ⟨_, hN⟩
  have h2 : g ∣ 1 := (dvd_pow_self g (by norm_num)).trans h1
  have h3 : 0 ≤ g := by rw [hg]; positivity
  have := Int.eq_one_of_dvd_one h3 h2
  rw [hg] at this; exact_mod_cast this

/-- The ray of cone `j` as a function of a tuple `(c, c′, M, M′, Q)`. -/
def rayOf (d : PairData) (τ : ℤ × ℤ × ℤ × ℤ × ZPhi) : ℕ × ℕ × ℕ :=
  PairData.ray (τ.1 * (d.X.e 0 * τ.1 * τ.2.2.1 + τ.2.1 * trace (d.X.μ 0 * τ.2.2.2.2)))
    (τ.1 * (d.X.e 1 * τ.1 * τ.2.2.1 + τ.2.1 * trace (d.X.μ 1 * τ.2.2.2.2)))
    (τ.1 * (d.X.e 2 * τ.1 * τ.2.2.1 + τ.2.1 * trace (d.X.μ 2 * τ.2.2.2.2)))

/-- The facts of a link that Lemma B uses. -/
def LinkTup (d d' : PairData) (s s' : ℕ) (t : ℕ × ℕ × ℕ) (σ k σ' k' : ℤ) (τ : ℤ × ℤ × ℤ × ℤ × ZPhi) : Prop :=
  (σ = 1 ∨ σ = -1) ∧ 1 ≤ k ∧ k ∣ 5 * d.X.K0 ∧ (σ' = 1 ∨ σ' = -1) ∧ 1 ≤ k' ∧ k' ∣ 5 * d'.X.K0 ∧
  1 ≤ τ.1 ∧ 1 ≤ τ.2.1 ∧ IsCoprime τ.1 τ.2.1 ∧ τ.2.2.1 ≠ 0 ∧ τ.2.2.2.1 ≠ 0 ∧
  QuadraticAlgebra.norm τ.2.2.2.2 = τ.2.2.1 * τ.2.2.2.1 ∧
  τ.1 * |τ.2.2.1| ≤ d.Cst * s ∧ τ.2.1 * |τ.2.2.2.1| ≤ d'.Cst * s' ∧
  τ.1 * |d.p1 τ.2.2.2.2| ≤ d'.Cst * s' ∧ τ.1 * |d.p2 τ.2.2.2.2| ≤ d'.Cst * s' ∧
  τ.2.1 * |d.p1 τ.2.2.2.2| ≤ d.Cst * s ∧ τ.2.1 * |d.p2 τ.2.2.2.2| ≤ d.Cst * s ∧
  d.p1 τ.2.2.2.2 * d.p2 τ.2.2.2.2 ≠ d.X.esum * d.Y.esum * QuadraticAlgebra.norm τ.2.2.2.2 ∧
  d.X.esum * τ.1 * τ.2.2.1 + τ.2.1 * d.p1 τ.2.2.2.2 = σ * k * s ∧
  d.Y.esum * τ.2.1 * τ.2.2.2.1 + τ.1 * d.p2 τ.2.2.2.2 = σ' * k' * s' ∧
  rayOf d τ = t

/-- **A link gives a good tuple.** -/
theorem link_good {d d' : PairData} (hd : d.Cert) (hd' : d'.Cert) (hsw : d'.X = d.Y ∧ d'.Y = d.X)
    {Wj Wi : C3} {Dj Di : ℤ} (G : PairGeo d Wj Wi Dj Di)
    (hzl : ∀ x y : ZPhi, Gz d.X.esum d.Y.esum d.X.μsum d.Y.μsum (star (thC Wj (planeV x y)) * thC Wi (planeV x y)) = 0 →
      ¬ (Open3 (TC Wj (planeV x y)).1 (TC Wj (planeV x y)).2.1 (TC Wj (planeV x y)).2.2 ∧
         Open3 (TC Wi (planeV x y)).1 (TC Wi (planeV x y)).2.1 (TC Wi (planeV x y)).2.2))
    {Tj Ti : Tet} (hj : corners Tj = Wj) (hi : corners Ti = Wi) {s s' : ℕ} {p : (ℕ × ℕ × ℕ) × (ℕ × ℕ × ℕ)}
    (hp : IsLink Tj Ti s s' p) :
    ∃ σ k σ' k' : ℤ, ∃ τ : ℤ × ℤ × ℤ × ℤ × ZPhi, LinkTup d d' s s' p.1 σ k σ' k' τ := by
  obtain ⟨h1, h2, h3, h4, h5, h6, h7⟩ := hp
  obtain ⟨A, A', hcop, hA, hA', o1, o2, l1, l2, r, x, y, n, hn, hst, oj, oi⟩ := link_ray G hj hi h1 h2 h3 h4 h7
  unfold lev3 at h5 h6
  rw [h5] at l1; rw [h6] at l2
  obtain ⟨B, hB⟩ := rcont_dvd A
  obtain ⟨B', hB'⟩ := rcont_dvd A'
  have hc := rcont_pos hA
  have hc' := rcont_pos hA'
  have hB0 : B ≠ 0 := by rintro rfl; rw [mul_zero] at hB; exact hA hB
  have hB0' : B' ≠ 0 := by rintro rfl; rw [mul_zero] at hB'; exact hA' hB'
  obtain ⟨σ, k, hσ, hk1, hk5, hrel, sM, sp1, sp2⟩ := PairData.side_sizes d hd A A' hcop hA hA' o1 s l1 B B' hB hB'
  have hxs' : ∀ k, d'.xs A' A k = d.ys A A' k := fun k => by simp only [PairData.xs, PairData.ys, hsw.1]
  have o2' : Open3 (d'.xs A' A 0) (d'.xs A' A 1) (d'.xs A' A 2) := by rw [hxs', hxs', hxs']; exact o2
  have l2' : (s' : ℤ) * ((Int.gcd (d'.xs A' A 0) (Int.gcd (d'.xs A' A 1) (d'.xs A' A 2)) : ℕ) : ℤ) =
      |d'.xs A' A 0 + d'.xs A' A 1 + d'.xs A' A 2| := by rw [hxs', hxs', hxs']; exact l2
  obtain ⟨σ', k', hσ', hk1', hk5', hrel', sM', sp1', sp2'⟩ :=
    PairData.side_sizes d' hd' A' A hcop.symm hA' hA o2' s' l2' B' B hB' hB
  set c : ℤ := (rcont A : ℤ) with hcdef
  set c' : ℤ := (rcont A' : ℤ) with hc'def
  set Q := star B * B' with hQdef
  have hQs : star B' * B = star Q := by rw [hQdef, star_mul, star_star]
  have hq1 : d'.p1 (star B' * B) = d.p2 Q := by
    rw [hQs]; simp only [PairData.p1, PairData.p2, hsw.1]; exact trace_star_swap _ _
  have hq2 : d'.p2 (star B' * B) = d.p1 Q := by
    rw [hQs]; simp only [PairData.p1, PairData.p2, hsw.2]
    rw [← star_mul, trace_star', mul_comm]
  rw [hq1] at hrel' sp1'
  rw [hq2] at sp2'
  have hsw1 : d'.X.esum = d.Y.esum := by rw [hsw.1]
  rw [hsw1] at hrel'
  have hstarc : ∀ z : ℤ, star ((z : ℤ) : ZPhi) = ((z : ℤ) : ZPhi) := fun z => by ext <;> simp
  have hP : star A * A' = ((c * c' : ℤ) : ZPhi) * Q := by
    rw [hB, hB', star_mul', hstarc, hQdef]; push_cast; ring
  have hNA : QuadraticAlgebra.norm A = c * c * QuadraticAlgebra.norm B := by
    rw [hB, map_mul, QuadraticAlgebra.norm_intCast]; push_cast; ring
  refine ⟨σ, k, σ', k', (c, c', QuadraticAlgebra.norm B, QuadraticAlgebra.norm B', Q),
    hσ, hk1, hk5, hσ', hk1', ?_, by simp only; omega, by simp only; omega, rcont_coprime hcop hB hB',
    fun h => hB0 (ZPhi.norm_eq_zero_iff.mp h), fun h => hB0' (ZPhi.norm_eq_zero_iff.mp h), ?_, sM, sM',
    sp2', sp1', sp1, sp2, ?_, hrel, by simp only; linarith [hrel'], ?_⟩
  · exact hk5'
  · simp only [hQdef, map_mul, QuadraticAlgebra.norm_star]
  · -- zero lines
    simp only
    intro hz
    have hG0 : Gz d.X.esum d.Y.esum d.X.μsum d.Y.μsum Q = 0 := by
      simp only [Gz]; simp only [PairData.p1, PairData.p2] at hz; linarith
    apply hzl x y _ ⟨oj, oi⟩
    rw [hst, hP, ← mul_assoc, ← Int.cast_mul, Gz_scale, hG0, mul_zero]
  · -- the ray
    simp only [rayOf]
    rw [← r]
    have hxk : ∀ k, d.xs A A' k = c * (d.X.e k * c * QuadraticAlgebra.norm B + c' * trace (d.X.μ k * Q)) := fun k => by
      simp only [PairData.xs]; rw [hNA, hP]; exact Side.x_scale _ _ _ _ _ _
    rw [hxk 0, hxk 1, hxk 2]

end DodAngles.Cusp
