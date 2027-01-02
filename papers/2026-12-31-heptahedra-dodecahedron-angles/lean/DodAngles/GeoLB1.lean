import DodAngles.GeoCount

/-! Towards `h2` (Lemma B for the links): the size bounds and relation of one side of a link, in terms of the rational
contents `c, c′` and the reduced pair `A = cB`, `A′ = c′B′` (from the proof of `link_mem`). -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

namespace PairData

/-- One side: relation (1) and the sizes `c|M|`, `c′|p₁|`, `c′|p₂| ≤ Cst·s`. -/
theorem side_sizes (d : PairData) (hd : d.Cert) (A A' : ZPhi) (hcop : IsCoprime A A') (hA : A ≠ 0) (hA' : A' ≠ 0)
    (hX : Open3 (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2)) (s : ℕ)
    (hs : (s : ℤ) * ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) =
      |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2|)
    (B B' : ZPhi) (hB : A = ((rcont A : ℤ) : ZPhi) * B) (hB' : A' = ((rcont A' : ℤ) : ZPhi) * B') :
    ∃ σ k : ℤ, (σ = 1 ∨ σ = -1) ∧ 1 ≤ k ∧ k ∣ 5 * d.X.K0 ∧
      d.X.esum * (rcont A : ℤ) * QuadraticAlgebra.norm B + (rcont A' : ℤ) * d.p1 (star B * B') = σ * k * s ∧
      (rcont A : ℤ) * |QuadraticAlgebra.norm B| ≤ d.Cst * s ∧
      (rcont A' : ℤ) * |d.p1 (star B * B')| ≤ d.Cst * s ∧
      (rcont A' : ℤ) * |d.p2 (star B * B')| ≤ d.Cst * s := by
  obtain ⟨hXinv, hYinv, hδ, hq22, hr, hqf, hC1, hC2, hC3⟩ := hd
  set c : ℤ := (rcont A : ℤ) with hcdef
  set c' : ℤ := (rcont A' : ℤ) with hc'def
  have hc := rcont_pos hA
  have hc' := rcont_pos hA'
  set M := QuadraticAlgebra.norm B with hMdef
  set Q := star B * B' with hQdef
  have hstarc : ∀ z : ℤ, star ((z : ℤ) : ZPhi) = ((z : ℤ) : ZPhi) := fun z => by ext <;> simp
  have hNA : QuadraticAlgebra.norm A = c * c * M := by
    rw [hB, map_mul, QuadraticAlgebra.norm_intCast]; push_cast; ring
  have hP : star A * A' = ((c * c' : ℤ) : ZPhi) * Q := by
    rw [hB, hB', star_mul', hstarc, hQdef, hcdef, hc'def]; push_cast; ring
  set p1 := d.p1 Q with hp1def
  set p2 := d.p2 Q with hp2def
  have hsumX : d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2 = c * (d.X.esum * c * M + c' * p1) := by
    simp only [xs]; rw [Side.x_sum, hNA, hP, show d.X.μsum * (((c * c' : ℤ) : ZPhi) * Q) =
      ((c * c' : ℤ) : ZPhi) * (d.X.μsum * Q) by ring, trace_intCast_mul]; simp only [hp1def, PairData.p1]; ring
  have hx0 : d.xs A A' 0 ≠ 0 := by unfold Open3 at hX; omega
  obtain ⟨k, hk1, hk5, hgk⟩ := side_content d.X hXinv A A' hcop hA hx0
  have hgX : ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) = c * k := hgk
  rw [hgX] at hs
  obtain ⟨σ, hσ, hσeq⟩ : ∃ σ : ℤ, (σ = 1 ∨ σ = -1) ∧ d.X.esum * c * M + c' * p1 = σ * k * s := by
    rcases abs_cases (d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2) with ⟨h, _⟩ | ⟨h, _⟩
    · refine ⟨1, Or.inl rfl, ?_⟩
      have : c * (d.X.esum * c * M + c' * p1) = c * (1 * k * s) := by rw [← hsumX, ← h, ← hs]; ring
      exact mul_left_cancel₀ hc.ne' this
    · refine ⟨-1, Or.inr rfl, ?_⟩
      have : c * (d.X.esum * c * M + c' * p1) = c * (-1 * k * s) := by
        rw [← hsumX]; linear_combination h + hs
      exact mul_left_cancel₀ hc.ne' this
  set sX : ℤ := (s : ℤ) * (c * k)
  obtain ⟨b0, b1, b2⟩ := open3_abs_le hX
  have hsX : |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2| = sX := by rw [← hs]
  rw [hsX] at b0 b1 b2
  obtain ⟨hK, hinv⟩ := hXinv
  obtain ⟨i1, i2, i3⟩ := hinv (QuadraticAlgebra.norm A) (star A * A')
  have hkle : k ≤ 5 * |d.X.K0| := by
    have := Int.le_of_dvd (abs_pos.mpr (mul_ne_zero (by norm_num) hK)) ((dvd_abs _ _).mpr hk5)
    rw [abs_mul] at this; norm_num at this; exact this
  have hs0 : (0 : ℤ) ≤ s := Nat.cast_nonneg _
  have sizeM : c * |M| ≤ 5 * (|d.X.a 0| + |d.X.a 1| + |d.X.a 2|) * s := by
    have h := lin_bound (d.X.a 0) (d.X.a 1) (d.X.a 2) _ _ _ sX b0 b1 b2
    simp only [xs] at h; rw [← i1, abs_mul, hNA] at h
    refine cancel_bound hK hc hkle (by positivity) hs0 ?_
    rw [abs_mul, abs_mul, abs_of_pos hc] at h
    calc |d.X.K0| * c * (c * |M|) = |d.X.K0| * (c * c * |M|) := by ring
      _ ≤ _ := h
      _ = _ := by ring
  have sizeT : c' * |trace Q| ≤ 5 * (|d.X.b 0| + |d.X.b 1| + |d.X.b 2|) * s := by
    have h := lin_bound (d.X.b 0) (d.X.b 1) (d.X.b 2) _ _ _ sX b0 b1 b2
    simp only [xs] at h; rw [← i2, abs_mul, hP, trace_intCast_mul, abs_mul, abs_mul, abs_of_pos hc,
      abs_of_pos hc'] at h
    refine cancel_bound hK hc hkle (by positivity) hs0 ?_
    calc |d.X.K0| * c * (c' * |trace Q|) = |d.X.K0| * (c * c' * |trace Q|) := by ring
      _ ≤ _ := h
      _ = _ := by ring
  have sizeW : c' * |trace ((ω : ZPhi) * Q)| ≤ 5 * (|d.X.c 0| + |d.X.c 1| + |d.X.c 2|) * s := by
    have h := lin_bound (d.X.c 0) (d.X.c 1) (d.X.c 2) _ _ _ sX b0 b1 b2
    simp only [xs] at h
    rw [← i3, abs_mul, hP, show (ω : ZPhi) * (((c * c' : ℤ) : ZPhi) * Q) = ((c * c' : ℤ) : ZPhi) * ((ω : ZPhi) * Q)
      by ring, trace_intCast_mul, abs_mul, abs_mul, abs_of_pos hc, abs_of_pos hc'] at h
    refine cancel_bound hK hc hkle (by positivity) hs0 ?_
    calc |d.X.K0| * c * (c' * |trace ((ω : ZPhi) * Q)|) = |d.X.K0| * (c * c' * |trace ((ω : ZPhi) * Q)|) := by ring
      _ ≤ _ := h
      _ = _ := by ring
  set Sbc : ℤ := |d.X.b 0| + |d.X.b 1| + |d.X.b 2| + |d.X.c 0| + |d.X.c 1| + |d.X.c 2|
  have hSbc : Sbc = (|d.X.b 0| + |d.X.b 1| + |d.X.b 2|) + (|d.X.c 0| + |d.X.c 1| + |d.X.c 2|) := by
    simp only [Sbc]; ring
  have hSb : 5 * (|d.X.b 0| + |d.X.b 1| + |d.X.b 2|) * (s : ℤ) ≤ 5 * Sbc * s := by
    apply mul_le_mul_of_nonneg_right _ hs0
    have : 0 ≤ |d.X.c 0| + |d.X.c 1| + |d.X.c 2| := by positivity
    rw [hSbc]; linarith
  have hSc : 5 * (|d.X.c 0| + |d.X.c 1| + |d.X.c 2|) * (s : ℤ) ≤ 5 * Sbc * s := by
    apply mul_le_mul_of_nonneg_right _ hs0
    have : 0 ≤ |d.X.b 0| + |d.X.b 1| + |d.X.b 2| := by positivity
    rw [hSbc]; linarith
  have sizep : ∀ μ : ZPhi, 5 * ((|μ.re| + |μ.im|) * Sbc) ≤ d.Cst → c' * |trace (μ * Q)| ≤ d.Cst * s := by
    intro μ hμ
    have := abs_trace_le μ Q c' _ _ hc'.le (sizeT.trans hSb) (sizeW.trans hSc)
    calc c' * |trace (μ * Q)| ≤ |μ.re| * (5 * Sbc * s) + |μ.im| * (5 * Sbc * s) := this
      _ = (5 * ((|μ.re| + |μ.im|) * Sbc)) * s := by ring
      _ ≤ d.Cst * s := by gcongr
  have sp1 : c' * |p1| ≤ d.Cst * s := sizep _ hC2
  have sp2 : c' * |p2| ≤ d.Cst * s := by
    have := sizep _ hC3; simpa [hp2def, PairData.p2] using this
  have sM : c * |M| ≤ d.Cst * s := sizeM.trans (by gcongr)
  exact ⟨σ, k, hσ, hk1, hk5, hσeq, sM, sp1, sp2⟩

end PairData

end DodAngles.Cusp
