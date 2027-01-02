import DodAngles.GeoLB2

/-! `h2` for a carrying pair: the links on one relation `u s − v s′ = d`, `|d| ≤ 6`, with levels at most `X` number
`O(X^{5/3+ε})` (Lemma B, `lemmaB_eps`, through `link_good`). -/

namespace DodAngles.Cusp

open HeptaAngles HeptaFormula HeptaFormula.Dod ZPhi QuadraticAlgebra DodAngles Finset

/-- The Lemma B data of a pair. -/
def lbOf (d : PairData) : LBData := ⟨d.X.esum, d.Y.esum, d.X.μsum, d.Y.μsum, d.δ, d.r, d.q11, d.q12, d.q22⟩

lemma lbOf_ok {d : PairData} (hd : d.Cert) (hq11 : d.q11 ≠ 0) : (lbOf d).Ok := by
  obtain ⟨-, -, hδ, hq22, hr, hqf, -, -, -⟩ := hd
  exact ⟨hδ, hq11, hq22, hr, hqf⟩

/-- The parameters `(σ, k, σ′, k′)`. -/
def parOf (d d' : PairData) : Finset (ℤ × ℤ × ℤ × ℤ) :=
  ({1, -1} : Finset ℤ) ×ˢ Icc 1 (5 * |d.X.K0|) ×ˢ ({1, -1} : Finset ℤ) ×ˢ Icc 1 (5 * |d'.X.K0|)

lemma k_le {k K : ℤ} (hK : K ≠ 0) (hk : k ∣ 5 * K) : k ≤ 5 * |K| := by
  have := Int.le_of_dvd (abs_pos.mpr (mul_ne_zero (by norm_num) hK)) ((dvd_abs _ _).mpr hk)
  rw [abs_mul] at this; norm_num at this; exact this

lemma size_le {a b : ℤ} {C s X Kx : ℕ} (hC : C ≤ Kx) (hs : s ≤ X) (h : a * b ≤ (C : ℤ) * s) :
    a * b ≤ ((Kx * X : ℕ) : ℤ) := by
  have : (C : ℤ) * s ≤ (Kx : ℤ) * X := mul_le_mul (by exact_mod_cast hC) (by exact_mod_cast hs) (by positivity)
    (by positivity)
  push_cast; linarith

/-- **`h2` for a carrying pair.** -/
theorem lk_relation {d d' : PairData} (hd : d.Cert) (hd' : d'.Cert) (hsw : d'.X = d.Y ∧ d'.Y = d.X)
    (hq11 : d.q11 ≠ 0) (hE : d.X.esum ≠ 0 ∨ d.Y.esum ≠ 0)
    {Wj Wi : C3} {Dj Di : ℤ} (G : PairGeo d Wj Wi Dj Di)
    (hzl : ∀ x y : ZPhi, Gz d.X.esum d.Y.esum d.X.μsum d.Y.μsum (star (thC Wj (planeV x y)) * thC Wi (planeV x y)) = 0 →
      ¬ (Open3 (TC Wj (planeV x y)).1 (TC Wj (planeV x y)).2.1 (TC Wj (planeV x y)).2.2 ∧
         Open3 (TC Wi (planeV x y)).1 (TC Wi (planeV x y)).2.1 (TC Wi (planeV x y)).2.2))
    {Tj Ti : Tet} (hj : corners Tj = Wj) (hi : corners Ti = Wi) {ε : ℝ} (hε : 0 < ε) :
    ∃ C : ℝ, ∀ X : ℕ, 1 ≤ X → ∀ u v : ℕ, 1 ≤ u → u ≤ X → 1 ≤ v → v ≤ X → ∀ dr : ℤ, |dr| ≤ 6 →
      (∑ q ∈ (Icc 1 X ×ˢ Icc 1 X).filter (fun q : ℕ × ℕ => (u : ℤ) * q.1 - v * q.2 = dr),
        (lk Tj Ti q.1 q.2 : ℝ)) ≤ C * (X : ℝ) ^ ((5 : ℝ) / 3 + ε) := by
  classical
  obtain ⟨C0, hC0⟩ := (lbOf d).lemmaB_eps (lbOf_ok hd hq11) hE hε
  have hK : d.X.K0 ≠ 0 := hd.1.1
  have hK' : d'.X.K0 ≠ 0 := hd'.1.1
  obtain ⟨Kx, hKx⟩ : ∃ Kx : ℕ, Kx = d.Cst + d'.Cst + 5 * d.X.K0.natAbs + 5 * d'.X.K0.natAbs + 1 := ⟨_, rfl⟩
  obtain ⟨e, he⟩ : ∃ e : ℝ, e = (5 : ℝ) / 3 + ε := ⟨_, rfl⟩
  have he0 : 0 ≤ e := by rw [he]; positivity
  obtain ⟨Dm, hDm⟩ : ∃ Dm : ℝ, Dm = 6 * (5 * |(d.X.K0 : ℝ)|) * (5 * |(d'.X.K0 : ℝ)|) := ⟨_, rfl⟩
  refine ⟨(parOf d d').card * (max C0 0 * (Dm + 1) * (Kx : ℝ) ^ e), fun X hX u v hu1 hu2 hv1 hv2 dr hdr => ?_⟩
  rw [← he]
  set F := (Icc 1 X ×ˢ Icc 1 X).filter (fun q : ℕ × ℕ => (u : ℤ) * q.1 - v * q.2 = dr) with hF
  set U := F.sigma (fun q => links Tj Ti q.1 q.2) with hU
  have hsum : (∑ q ∈ F, (lk Tj Ti q.1 q.2 : ℝ)) = (U.card : ℝ) := by
    rw [hU, card_sigma]; push_cast; rfl
  rw [hsum]
  have hex : ∀ x ∈ U, ∃ w : ℤ × ℤ × ℤ × ℤ × (ℤ × ℤ × ℤ × ℤ × ZPhi),
      LinkTup d d' x.1.1 x.1.2 x.2.1 w.1 w.2.1 w.2.2.1 w.2.2.2.1 w.2.2.2.2 := by
    intro x hx
    rw [hU, mem_sigma] at hx
    obtain ⟨σ, k, σ', k', τ, h⟩ := link_good hd hd' hsw G hzl hj hi (mem_links.mp hx.2)
    exact ⟨(σ, k, σ', k', τ), h⟩
  choose! φ hφ using hex
  have hinj : Set.InjOn φ (U : Set _) := by
    intro x hx y hy hxy
    have hx' := hx; have hy' := hy
    rw [mem_coe, hU, mem_sigma] at hx' hy'
    have lx := mem_links.mp hx'.2
    have ly := mem_links.mp hy'.2
    have r1 : x.2.1 = y.2.1 := by
      have a := (hφ x hx).2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2
      have b := (hφ y hy).2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2.2
      rw [← a, ← b, hxy]
    have hq7 : sameDir (lin3n Tj x.2.1) (lin3n Ti y.2.2) := by rw [r1]; exact ly.2.2.2.2.2.2
    have r2 : x.2.2 = y.2.2 := partner_unique G.hmi hi lx.2.1 ly.2.1 lx.2.2.2.1 ly.2.2.2.1
      (sd_trans (sd_symm lx.2.2.2.2.2.2) hq7)
    have hp : x.2 = y.2 := Prod.ext r1 r2
    have q1 : x.1.1 = y.1.1 := by rw [← lx.2.2.2.2.1, ← ly.2.2.2.2.1, r1]
    have q2 : x.1.2 = y.1.2 := by rw [← lx.2.2.2.2.2.1, ← ly.2.2.2.2.2.1, r2]
    exact Sigma.ext (Prod.ext q1 q2) (heq_of_eq hp)
  rw [← card_image_of_injOn hinj]
  set V := U.image φ with hV
  have hpar : ∀ w ∈ V, (w.1, w.2.1, w.2.2.1, w.2.2.2.1) ∈ parOf d d' := by
    intro w hw
    obtain ⟨x, hx, rfl⟩ := mem_image.mp hw
    obtain ⟨hσ, hk1, hk5, hσ', hk1', hk5', -⟩ := hφ x hx
    simp only [parOf, mem_product, mem_insert, mem_singleton, mem_Icc]
    exact ⟨hσ, ⟨hk1, k_le hK hk5⟩, hσ', ⟨hk1', k_le hK' hk5'⟩⟩
  rw [card_eq_sum_card_fiberwise hpar]
  push_cast
  have hXK : 1 ≤ Kx * X := Nat.one_le_iff_ne_zero.mpr (by rw [hKx]; positivity)
  have hKC : d.Cst ≤ Kx := by omega
  have hKC' : d'.Cst ≤ Kx := by omega
  have hfib : ∀ π ∈ parOf d d', (((V.filter (fun w => (w.1, w.2.1, w.2.2.1, w.2.2.2.1) = π)).card : ℕ) : ℝ) ≤
      max C0 0 * (Dm + 1) * (Kx : ℝ) ^ e * (X : ℝ) ^ e := by
    rintro ⟨σ, k, σ', k'⟩ hπ
    simp only [parOf, mem_product, mem_insert, mem_singleton, mem_Icc] at hπ
    obtain ⟨hσ, ⟨hk1, hk2⟩, hσ', ⟨hk1', hk2'⟩⟩ := hπ
    set Fi := V.filter (fun w => (w.1, w.2.1, w.2.2.1, w.2.2.2.1) = (σ, k, σ', k')) with hFi
    have hinj2 : Set.InjOn (fun w : ℤ × ℤ × ℤ × ℤ × (ℤ × ℤ × ℤ × ℤ × ZPhi) => w.2.2.2.2) (Fi : Set _) := by
      intro w hw w' hw' h
      rw [mem_coe, hFi, mem_filter] at hw hw'
      simp only [Prod.mk.injEq] at hw hw' h
      obtain ⟨-, a1, a2, a3, a4⟩ := hw
      obtain ⟨-, b1, b2, b3, b4⟩ := hw'
      exact Prod.ext (a1.trans b1.symm) (Prod.ext (a2.trans b2.symm) (Prod.ext (a3.trans b3.symm)
        (Prod.ext (a4.trans b4.symm) h)))
    rw [← card_image_of_injOn hinj2]
    set T := Fi.image (fun w => w.2.2.2.2) with hT
    have hgood : ∀ τ ∈ T, (lbOf d).Good ((u : ℤ) * σ' * k') ((v : ℤ) * σ * k) (dr * σ * σ' * k * k') (Kx * X) τ := by
      intro τ hτ
      obtain ⟨w, hw, rfl⟩ := mem_image.mp hτ
      rw [hFi, mem_filter] at hw
      obtain ⟨hwV, hwπ⟩ := hw
      simp only [Prod.mk.injEq] at hwπ
      obtain ⟨e1, e2, e3, e4⟩ := hwπ
      obtain ⟨x, hx, rfl⟩ := mem_image.mp hwV
      have hxF := (mem_sigma.mp (hU ▸ hx)).1
      rw [hF, mem_filter, mem_product, mem_Icc, mem_Icc] at hxF
      obtain ⟨⟨⟨hs1, hs2⟩, ⟨hs1', hs2'⟩⟩, hrq⟩ := hxF
      obtain ⟨-, -, -, -, -, -, c1, c2, cop, M0, M0', NQ, sM, sM', sp1', sp2', sp1, sp2, zl, r1, r2, -⟩ := hφ x hx
      rw [e1, e2] at r1
      rw [e3, e4] at r2
      refine ⟨c1, c2, cop, M0, M0', NQ, size_le hKC hs2 sM, size_le hKC' hs2' sM', size_le hKC' hs2' sp1',
        size_le hKC' hs2' sp2', size_le hKC hs2 sp1, size_le hKC hs2 sp2, zl, ?_⟩
      simp only [LBData.Rel]
      change (φ x).2.2.2.2.2.1 * ((u : ℤ) * σ' * k' * d.p1 (φ x).2.2.2.2.2.2.2.2 - (v : ℤ) * σ * k * d.Y.esum * (φ x).2.2.2.2.2.2.2.1) -
        (φ x).2.2.2.2.1 * ((v : ℤ) * σ * k * d.p2 (φ x).2.2.2.2.2.2.2.2 - (u : ℤ) * σ' * k' * d.X.esum * (φ x).2.2.2.2.2.2.1) =
          dr * σ * σ' * k * k'
      linear_combination ((u : ℤ) * σ' * k') * r1 - ((v : ℤ) * σ * k) * r2 + (σ * σ' * k * k') * hrq
    have hσ1 : |σ| = 1 := by rcases hσ with rfl | rfl <;> norm_num
    have hσ1' : |σ'| = 1 := by rcases hσ' with rfl | rfl <;> norm_num
    have hKn : (5 * |d.X.K0| : ℤ) ≤ Kx := by rw [hKx]; push_cast; rw [Int.abs_eq_natAbs]; omega
    have hKn' : (5 * |d'.X.K0| : ℤ) ≤ Kx := by rw [hKx]; push_cast; rw [Int.abs_eq_natAbs]; omega
    have ha1 : |(u : ℤ) * σ' * k'| ≤ ((Kx * X : ℕ) : ℤ) := by
      rw [abs_mul, abs_mul, hσ1', abs_of_pos (by omega : (0 : ℤ) < k'), mul_one, Nat.abs_cast]
      push_cast
      have : (u : ℤ) ≤ X := by exact_mod_cast hu2
      have h := mul_le_mul this (hk2'.trans hKn') (by omega) (by positivity)
      linarith [h]
    have ha2 : |(v : ℤ) * σ * k| ≤ ((Kx * X : ℕ) : ℤ) := by
      rw [abs_mul, abs_mul, hσ1, abs_of_pos (by omega : (0 : ℤ) < k), mul_one, Nat.abs_cast]
      push_cast
      have : (v : ℤ) ≤ X := by exact_mod_cast hv2
      have h := mul_le_mul this (hk2.trans hKn) (by omega) (by positivity)
      linarith [h]
    have hσ0 : σ ≠ 0 := by rcases hσ with rfl | rfl <;> norm_num
    have hσ0' : σ' ≠ 0 := by rcases hσ' with rfl | rfl <;> norm_num
    have hB := hC0 (Kx * X) hXK _ _ (dr * σ * σ' * k * k')
      (mul_ne_zero (mul_ne_zero (by exact_mod_cast (by omega : u ≠ 0)) hσ0') (by omega))
      (mul_ne_zero (mul_ne_zero (by exact_mod_cast (by omega : v ≠ 0)) hσ0) (by omega)) ha1 ha2 T hgood
    have hD : |((dr * σ * σ' * k * k' : ℤ) : ℝ)| ≤ Dm := by
      rw [hDm]
      have h1 : |dr * σ * σ' * k * k'| ≤ 6 * (5 * |d.X.K0|) * (5 * |d'.X.K0|) := by
        rw [abs_mul, abs_mul, abs_mul, abs_mul, hσ1, hσ1', abs_of_pos (by omega : (0 : ℤ) < k),
          abs_of_pos (by omega : (0 : ℤ) < k')]
        have := mul_le_mul (mul_le_mul hdr hk2 (by omega) (by norm_num)) hk2' (by omega) (by positivity)
        linarith
      have h2 : (|dr * σ * σ' * k * k'| : ℝ) ≤ ((6 * (5 * |d.X.K0|) * (5 * |d'.X.K0|) : ℤ) : ℝ) := by
        exact_mod_cast h1
      push_cast at h2 ⊢; exact h2
    have hpow : (((Kx * X : ℕ) : ℝ)) ^ e = (Kx : ℝ) ^ e * (X : ℝ) ^ e := by
      push_cast; exact Real.mul_rpow (by positivity) (by positivity)
    rw [← he, hpow] at hB
    have hP0 : 0 ≤ (Kx : ℝ) ^ e * (X : ℝ) ^ e := by positivity
    calc (T.card : ℝ) ≤ C0 * (|((dr * σ * σ' * k * k' : ℤ) : ℝ)| + 1) * ((Kx : ℝ) ^ e * (X : ℝ) ^ e) := hB
      _ ≤ max C0 0 * (Dm + 1) * ((Kx : ℝ) ^ e * (X : ℝ) ^ e) := by
          apply mul_le_mul_of_nonneg_right _ hP0
          exact mul_le_mul (le_max_left _ _) (by linarith) (by positivity) (le_max_right _ _)
      _ = _ := by ring
  calc (∑ π ∈ parOf d d', (((V.filter (fun w => (w.1, w.2.1, w.2.2.1, w.2.2.2.1) = π)).card : ℕ) : ℝ))
      ≤ ∑ π ∈ parOf d d', max C0 0 * (Dm + 1) * (Kx : ℝ) ^ e * (X : ℝ) ^ e := sum_le_sum hfib
    _ = _ := by rw [sum_const, nsmul_eq_mul]; ring

end DodAngles.Cusp
