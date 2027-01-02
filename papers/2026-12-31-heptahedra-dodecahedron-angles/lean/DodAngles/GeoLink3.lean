import DodAngles.GeoLink2

/-! Geometric link, part 3: a link `(t, u)` of a carrying pair gives a coprime pair `(A, A′)` in `ℤ[φ]` whose triples
`xs`, `ys` are multiples of `t` and `u` (the membership condition of `card_rays_eps`). -/

namespace DodAngles.Cusp

open HeptaAngles ZPhi QuadraticAlgebra DodAngles

lemma TC_zero (W : C3) : TC W (0, 0, 0) = (0, 0, 0) := by
  have h := TC_smul W 0 (0, 0, 0)
  simpa [smul3, norm_def] using h

lemma TC_cone (T : Tet) (t : ℕ × ℕ × ℕ) :
    TC (corners T) (zv3 (lin3n T t)) = smul3 (dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (mP (corners T)))
      ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) := by
  have h := TC_lin (corners T) t.1 t.2.1 t.2.2
  rw [zv3_lin]
  simp only [Int.cast_natCast] at h
  exact h

lemma inPlane_cone {T : Tet} (h : InPlane (corners T).1 ∧ InPlane (corners T).2.1 ∧ InPlane (corners T).2.2)
    (t : ℕ × ℕ × ℕ) : InPlane (zv3 (lin3n T t)) := by
  rw [zv3_lin]; exact inPlane_lin h _ _ _

/-- The per-pair facts: `CuspEnt` identities for both sides, the special forms and the plane. -/
structure PairGeo (d : PairData) (Wj Wi : C3) (Dj Di : ℤ) : Prop where
  hDj : Dj ≠ 0
  hDi : Di ≠ 0
  hx0 : ∀ x y, d.xs (thC Wj (planeV x y)) (thC Wi (planeV x y)) 0 =
    Dj * (TC Wj (planeV x y)).1
  hx1 : ∀ x y, d.xs (thC Wj (planeV x y)) (thC Wi (planeV x y)) 1 =
    Dj * (TC Wj (planeV x y)).2.1
  hx2 : ∀ x y, d.xs (thC Wj (planeV x y)) (thC Wi (planeV x y)) 2 =
    Dj * (TC Wj (planeV x y)).2.2
  hy0 : ∀ x y, d.ys (thC Wj (planeV x y)) (thC Wi (planeV x y)) 0 =
    Di * (TC Wi (planeV x y)).1
  hy1 : ∀ x y, d.ys (thC Wj (planeV x y)) (thC Wi (planeV x y)) 1 =
    Di * (TC Wi (planeV x y)).2.1
  hy2 : ∀ x y, d.ys (thC Wj (planeV x y)) (thC Wi (planeV x y)) 2 =
    Di * (TC Wi (planeV x y)).2.2
  hmj : ∀ t : ℕ × ℕ × ℕ, pos3 t → dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (mP Wj) ≠ 0
  hmi : ∀ t : ℕ × ℕ × ℕ, pos3 t → dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (mP Wi) ≠ 0
  hpj : InPlane Wj.1 ∧ InPlane Wj.2.1 ∧ InPlane Wj.2.2

/-- **The geometric link.** -/
theorem link_ray {d : PairData} {Wj Wi : C3} {Dj Di : ℤ} (G : PairGeo d Wj Wi Dj Di) {Tj Ti : Tet}
    (hj : corners Tj = Wj) (hi : corners Ti = Wi) {t u : ℕ × ℕ × ℕ} (ht : pos3 t) (hu : pos3 u) (htp : Prim t) (hup : Prim u)
    (hsd : sameDir (lin3n Tj t) (lin3n Ti u)) :
    ∃ A A' : ZPhi, IsCoprime A A' ∧ A ≠ 0 ∧ A' ≠ 0 ∧
      Open3 (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) ∧ Open3 (d.ys A A' 0) (d.ys A A' 1) (d.ys A A' 2) ∧
      ((t.1 + t.2.1 + t.2.2 : ℕ) : ℤ) * ((Int.gcd (d.xs A A' 0) (Int.gcd (d.xs A A' 1) (d.xs A A' 2)) : ℕ) : ℤ) =
        |d.xs A A' 0 + d.xs A A' 1 + d.xs A A' 2| ∧
      ((u.1 + u.2.1 + u.2.2 : ℕ) : ℤ) * ((Int.gcd (d.ys A A' 0) (Int.gcd (d.ys A A' 1) (d.ys A A' 2)) : ℕ) : ℤ) =
        |d.ys A A' 0 + d.ys A A' 1 + d.ys A A' 2| ∧
      PairData.ray (d.xs A A' 0) (d.xs A A' 1) (d.xs A A' 2) = t ∧
      ∃ x y : ZPhi, ∃ n : ℤ, n ≠ 0 ∧ star (thC Wj (planeV x y)) * thC Wi (planeV x y) = (n : ZPhi) * (star A * A') ∧
        Open3 (TC Wj (planeV x y)).1 (TC Wj (planeV x y)).2.1 (TC Wj (planeV x y)).2.2 ∧
        Open3 (TC Wi (planeV x y)).1 (TC Wi (planeV x y)).2.1 (TC Wi (planeV x y)).2.2 := by
  subst hj hi
  obtain ⟨P, hP⟩ : ∃ P, P = zv3 (lin3n Tj t) := ⟨_, rfl⟩
  obtain ⟨R, hR⟩ : ∃ R, R = zv3 (lin3n Ti u) := ⟨_, rfl⟩
  obtain ⟨cj, hcj⟩ : ∃ c, c = dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (mP (corners Tj)) := ⟨_, rfl⟩
  obtain ⟨ci, hci⟩ : ∃ c, c = dot ((u.1 : ℤ), (u.2.1 : ℤ), (u.2.2 : ℤ)) (mP (corners Ti)) := ⟨_, rfl⟩
  have hcj0 : cj ≠ 0 := hcj ▸ G.hmj t ht
  have hci0 : ci ≠ 0 := hci ▸ G.hmi u hu
  have hTP : TC (corners Tj) P = smul3 cj ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) := by
    rw [hP, hcj]; exact TC_cone Tj t
  have hTR : TC (corners Ti) R = smul3 ci ((u.1 : ℤ), (u.2.1 : ℤ), (u.2.2 : ℤ)) := by
    rw [hR, hci]; exact TC_cone Ti u
  obtain ⟨t1, t2, t3⟩ := t
  obtain ⟨u1, u2, u3⟩ := u
  obtain ⟨ht1, ht2, ht3⟩ := ht
  obtain ⟨hu1, hu2, hu3⟩ := hu
  simp only at ht1 ht2 ht3 hu1 hu2 hu3 hTP hTR ⊢
  have hcr : cross P R = (0, 0, 0) := by rw [hP, hR]; exact cross_of_sameDir hsd
  have hR0 : R ≠ (0, 0, 0) := by
    intro h
    rw [h, TC_zero] at hTR
    simp only [smul3, Prod.mk.injEq] at hTR
    have : ci * (u1 : ℤ) ≠ 0 := mul_ne_zero hci0 (by exact_mod_cast (by omega : u1 ≠ 0))
    exact this hTR.1.symm
  obtain ⟨μ, ν, hν, hνμ⟩ := prop_of_cross hcr hR0
  -- partner side
  have hTPi : smul3 (QuadraticAlgebra.norm ν) (TC (corners Ti) P) =
      smul3 (QuadraticAlgebra.norm μ) (smul3 ci ((u1 : ℤ), (u2 : ℤ), (u3 : ℤ))) := by
    rw [← TC_smul, hνμ, TC_smul, hTR]
  have hμ : μ ≠ 0 := by
    intro h
    rw [h] at hνμ
    have hP0 : P = (0, 0, 0) := by
      obtain ⟨p1, p2, p3⟩ := P
      simp only [smul3, zero_mul, Prod.mk.injEq] at hνμ
      obtain ⟨e1, e2, e3⟩ := hνμ
      simp only [Prod.mk.injEq]
      exact ⟨(mul_eq_zero.mp e1).resolve_left hν, (mul_eq_zero.mp e2).resolve_left hν,
        (mul_eq_zero.mp e3).resolve_left hν⟩
    rw [hP0, TC_zero] at hTP
    simp only [smul3, Prod.mk.injEq] at hTP
    exact mul_ne_zero hcj0 (by exact_mod_cast (by omega : t1 ≠ 0)) hTP.1.symm
  -- coordinates
  have hpl : P = planeV P.1 P.2.1 := planeV_of (hP ▸ inPlane_cone G.hpj _)
  obtain ⟨A, hA⟩ : ∃ A, A = thC (corners Tj) P := ⟨_, rfl⟩
  obtain ⟨A', hA'⟩ : ∃ A', A' = thC (corners Ti) P := ⟨_, rfl⟩
  have ex0 : d.xs A A' 0 = Dj * cj * t1 := by
    have := G.hx0 P.1 P.2.1; rw [← hpl, ← hA, ← hA', hTP] at this; rw [this]; simp [smul3]; ring
  have ex1 : d.xs A A' 1 = Dj * cj * t2 := by
    have := G.hx1 P.1 P.2.1; rw [← hpl, ← hA, ← hA', hTP] at this; rw [this]; simp [smul3]; ring
  have ex2 : d.xs A A' 2 = Dj * cj * t3 := by
    have := G.hx2 P.1 P.2.1; rw [← hpl, ← hA, ← hA', hTP] at this; rw [this]; simp [smul3]; ring
  simp only [smul3, Prod.mk.injEq] at hTPi
  obtain ⟨ey0', ey1', ey2'⟩ := hTPi
  have ey0 : QuadraticAlgebra.norm ν * d.ys A A' 0 = Di * QuadraticAlgebra.norm μ * ci * u1 := by
    have := G.hy0 P.1 P.2.1; rw [← hpl, ← hA, ← hA'] at this; rw [this]; linear_combination Di * ey0'
  have ey1 : QuadraticAlgebra.norm ν * d.ys A A' 1 = Di * QuadraticAlgebra.norm μ * ci * u2 := by
    have := G.hy1 P.1 P.2.1; rw [← hpl, ← hA, ← hA'] at this; rw [this]; linear_combination Di * ey1'
  have ey2 : QuadraticAlgebra.norm ν * d.ys A A' 2 = Di * QuadraticAlgebra.norm μ * ci * u3 := by
    have := G.hy2 P.1 P.2.1; rw [← hpl, ← hA, ← hA'] at this; rw [this]; linear_combination Di * ey2'
  have hKj : Dj * cj ≠ 0 := mul_ne_zero G.hDj hcj0
  have hA0 : A ≠ 0 := by
    intro h; rw [h, xs_zero_left] at ex0
    exact mul_ne_zero hKj (by exact_mod_cast (by omega : t1 ≠ 0)) ex0.symm
  obtain ⟨g, B, B', hg, hAB, hAB', hcop⟩ := coprime_reduce (A' := A') hA0
  have hNg : QuadraticAlgebra.norm g ≠ 0 := fun h => hg (ZPhi.norm_eq_zero_iff.mp h)
  have hNν : QuadraticAlgebra.norm ν ≠ 0 := fun h => hν (ZPhi.norm_eq_zero_iff.mp h)
  have hNμ : QuadraticAlgebra.norm μ ≠ 0 := fun h => hμ (ZPhi.norm_eq_zero_iff.mp h)
  rw [hAB, hAB'] at ex0 ex1 ex2 ey0 ey1 ey2
  rw [xs_scale] at ex0 ex1 ex2
  rw [ys_scale] at ey0 ey1 ey2
  obtain ⟨l, hl0, hl1, hl2⟩ := prim_mult (u := (t1, t2, t3)) hNg htp (K := Dj * cj) (y0 := d.xs B B' 0) (y1 := d.xs B B' 1) (y2 := d.xs B B' 2) ex0 ex1 ex2
  obtain ⟨l', hl0', hl1', hl2'⟩ := prim_mult (u := (u1, u2, u3)) (mul_ne_zero hNν hNg) hup
    (K := Di * QuadraticAlgebra.norm μ * ci) (y0 := d.ys B B' 0) (y1 := d.ys B B' 1) (y2 := d.ys B B' 2)
    (by rw [← ey0]; ring) (by rw [← ey1]; ring) (by rw [← ey2]; ring)
  simp only at hl0 hl1 hl2 hl0' hl1' hl2'
  have hl : l ≠ 0 := by
    rintro rfl
    rw [hl0, zero_mul, mul_zero] at ex0
    exact mul_ne_zero hKj (by exact_mod_cast (by omega : t1 ≠ 0)) ex0.symm
  have hl' : l' ≠ 0 := by
    rintro rfl
    rw [hl0', zero_mul, mul_zero, mul_zero] at ey0
    exact mul_ne_zero (mul_ne_zero (mul_ne_zero G.hDi hNμ) hci0) (by exact_mod_cast (by omega : u1 ≠ 0)) ey0.symm
  have hB : B ≠ 0 := by rintro rfl; exact hA0 (by rw [hAB, mul_zero])
  have hB' : B' ≠ 0 := by
    rintro rfl; rw [ys_zero_left] at hl0'
    exact mul_ne_zero hl' (by exact_mod_cast (by omega : u1 ≠ 0)) hl0'.symm
  obtain ⟨o1, g1, s1, r1⟩ := ray_facts hl ⟨ht1, ht2, ht3⟩ htp
  obtain ⟨o2, g2, s2, -⟩ := ray_facts hl' ⟨hu1, hu2, hu3⟩ hup
  simp only at o1 g1 s1 r1 o2 g2 s2
  have hstar : star A * A' = ((QuadraticAlgebra.norm g : ℤ) : ZPhi) * (star B * B') := by
    rw [hAB, hAB', star_mul, show star B * star g * (g * B') = (star g * g) * (star B * B') by ring,
      star_mul_self_eq]
  obtain ⟨oj, -, -, -⟩ := ray_facts hcj0 ⟨ht1, ht2, ht3⟩ htp
  obtain ⟨oi, -, -, -⟩ := ray_facts (mul_ne_zero hNg hl') ⟨hu1, hu2, hu3⟩ hup
  simp only at oj oi
  have fy0 := G.hy0 P.1 P.2.1
  have fy1 := G.hy1 P.1 P.2.1
  have fy2 := G.hy2 P.1 P.2.1
  rw [← hpl, ← hA, ← hA', hAB, hAB', ys_scale, hl0'] at fy0
  rw [← hpl, ← hA, ← hA', hAB, hAB', ys_scale, hl1'] at fy1
  rw [← hpl, ← hA, ← hA', hAB, hAB', ys_scale, hl2'] at fy2
  have hOi : Open3 (Di * (TC (corners Ti) P).1) (Di * (TC (corners Ti) P).2.1) (Di * (TC (corners Ti) P).2.2) := by
    rw [← fy0, ← fy1, ← fy2]; simpa only [mul_assoc] using oi
  rw [open3_mul_iff G.hDi] at hOi
  refine ⟨B, B', hcop, hB, hB', ?_, ?_, ?_, ?_, ?_, P.1, P.2.1, QuadraticAlgebra.norm g, hNg, ?_, ?_, ?_⟩
  · rw [hl0, hl1, hl2]; exact o1
  · rw [hl0', hl1', hl2']; exact o2
  · rw [hl0, hl1, hl2, g1, s1]; ring
  · rw [hl0', hl1', hl2', g2, s2]; ring
  · rw [hl0, hl1, hl2]; exact r1
  · rw [← hpl, ← hA, ← hA', hstar]
  · rw [← hpl, hTP]; simpa only [smul3] using oj
  · rw [← hpl]; exact hOi

lemma dot_ne_pos {a b c : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (h : 0 < a + b + c)
    (t : ℕ × ℕ × ℕ) (ht : pos3 t) : dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (a, b, c) ≠ 0 := by
  obtain ⟨h1, h2, h3⟩ := ht
  simp only [dot]
  have e1 : (1 : ℤ) ≤ t.1 := by exact_mod_cast h1
  have e2 : (1 : ℤ) ≤ t.2.1 := by exact_mod_cast h2
  have e3 : (1 : ℤ) ≤ t.2.2 := by exact_mod_cast h3
  nlinarith

lemma dot_ne_neg {a b c : ℤ} (ha : a ≤ 0) (hb : b ≤ 0) (hc : c ≤ 0) (h : a + b + c < 0)
    (t : ℕ × ℕ × ℕ) (ht : pos3 t) : dot ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ)) (a, b, c) ≠ 0 := by
  obtain ⟨h1, h2, h3⟩ := ht
  simp only [dot]
  have e1 : (1 : ℤ) ≤ t.1 := by exact_mod_cast h1
  have e2 : (1 : ℤ) ≤ t.2.1 := by exact_mod_cast h2
  have e3 : (1 : ℤ) ≤ t.2.2 := by exact_mod_cast h3
  nlinarith

end DodAngles.Cusp
