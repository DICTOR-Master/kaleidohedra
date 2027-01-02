import DodAngles.GDLinP

/-! # Children of the plane positions (Theorem 5(b) rays)

In a cone `D` of type 3 or 8 the rays `t = (a, b, a + 3b)` (type 3: `(a, a + 3b, b)`), `a, b ≥ 1` coprime, point along the
axis cone vector `(3a + 5b) g₁ + b g₂` (`GDLin.gp_f`). `Lfin n`: those with `t` present and the primitive axis pair
`((3a + 5b)/h, b/h)`, `h = gcd(3a + 5b, b)`, in the listed sector of whole shell `n`. Each gives a child in `D` whose
key is that of a listed axis vector. -/

open HeptaAngles HeptaFormula HeptaFormula.Dod Finset

namespace DodAngles.GDec

/-- A plane position. -/
structure PlaneP where
  D : Tet
  g : ZV × ZV
  sw : Bool
  hD : D ∈ fullG
  hg : g ∈ axisG
  hid : ∀ x y : ℕ, lin3n D (pm sw (x, y, x + 3 * y)) = comb g (3 * x + 5 * y, y)

/-- The plane triple. -/
def ptri (ab : ℕ × ℕ) : ℕ × ℕ × ℕ := (ab.1, ab.2, ab.1 + 3 * ab.2)

/-- The primitive axis pair. -/
def apair (ab : ℕ × ℕ) : ℕ × ℕ :=
  ((3 * ab.1 + 5 * ab.2) / Nat.gcd (3 * ab.1 + 5 * ab.2) ab.2, ab.2 / Nat.gcd (3 * ab.1 + 5 * ab.2) ab.2)

open Classical in
/-- The plane rays counted at whole shell `n`. -/
noncomputable def Lfin (n : ℕ) : Finset (ℕ × ℕ) :=
  (range (2 * n + 5) ×ˢ range (2 * n + 5)).filter (fun ab => 1 ≤ ab.1 ∧ 1 ≤ ab.2 ∧ Nat.Coprime ab.1 ab.2 ∧
    AnDef.pres n (ptri ab) ∧ apair ab ∈ sector (2 * n + 3) (presO n))

noncomputable def PlaneP.child (Q : PlaneP) (n : ℕ) (ab : ℕ × ℕ) : Tet × ℕ × ℕ × ℕ := (Q.D, rep n (pm Q.sw (ptri ab)))

lemma ptri_gcd {a b : ℕ} (h : Nat.Coprime a b) :
    Nat.gcd (ptri (a, b)).1 (Nat.gcd (ptri (a, b)).2.1 (ptri (a, b)).2.2) = 1 :=
  Nat.Coprime.coprime_dvd_right (Nat.gcd_dvd_left _ _) h

lemma comb_smul (g : ZV × ZV) (h p q : ℕ) : comb g (h * p, h * q) = zvZsmul h (comb g (p, q)) := by
  simp only [Dod.comb, zvAdd, zvZsmul, zpAdd, zpZsmul]
  push_cast
  refine Prod.ext (Prod.ext ?_ ?_) (Prod.ext (Prod.ext ?_ ?_) (Prod.ext ?_ ?_)) <;> simp only <;> ring

lemma axL_covL {n : ℕ} {y : ZV} (h : y ∈ axL n) : y ∈ covL n := by
  unfold covL; unfold axL at h
  simp only [List.mem_append]
  exact Or.inl (Or.inl (Or.inl (Or.inl (Or.inl (Or.inl h)))))

theorem PlaneP.facts (Q : PlaneP) {n : ℕ} (hn : 1 ≤ n) {ab : ℕ × ℕ} (hab : ab ∈ Lfin n) :
    Q.child n ab ∈ fullG.toFinset ×ˢ posNC n ∧ keyI (Q.child n ab) ∈ (axL n).map dirKey := by
  obtain ⟨a, b⟩ := ab
  obtain ⟨-, h1, h2, hc, hp, hs⟩ := mem_filter.mp hab
  simp only at h1 h2 hc
  obtain ⟨s1, s2, s3⟩ := pos_pm Q.sw (t := ptri (a, b)) h1 h2 (by simp only [ptri]; omega)
  have sg : Nat.gcd (pm Q.sw (ptri (a, b))).1 (Nat.gcd (pm Q.sw (ptri (a, b))).2.1 (pm Q.sw (ptri (a, b))).2.2) = 1 := by
    rw [gcd3_pm]; exact ptri_gcd hc
  obtain ⟨k, hk, hr, hmem⟩ := rep_spec (exists_mul hn s1 s2 s3 sg ((pres_pm _ _ _).mpr hp))
  have hc' : Q.child n (a, b) ∈ fullG.toFinset ×ˢ posNC n := by
    rw [PlaneP.child, mem_product]
    exact ⟨List.mem_toFinset.mpr Q.hD, hmem⟩
  refine ⟨hc', ?_⟩
  have hcI : Q.child n (a, b) ∈ IT n := by unfold IT; exact mem_union_left _ hc'
  have nc := IT_ne hcI
  simp only [PlaneP.child] at nc
  rw [hr] at nc
  -- the axis vector
  have hax : comb Q.g (apair (a, b)) ∈ axL n := by
    unfold axL
    exact List.mem_flatMap.mpr ⟨Q.g, Q.hg, List.mem_map.mpr ⟨_, Finset.mem_toList.mpr hs, rfl⟩⟩
  have nax := covL_ne (axL_covL hax)
  set h := Nat.gcd (3 * a + 5 * b) b with hh
  have hpos : 0 < h := Nat.gcd_pos_of_pos_right _ (by omega)
  have e1 : 3 * a + 5 * b = h * (apair (a, b)).1 := (Nat.mul_div_cancel' (Nat.gcd_dvd_left _ _)).symm
  have e2 : b = h * (apair (a, b)).2 := (Nat.mul_div_cancel' (Nat.gcd_dvd_right _ _)).symm
  have hk1 : keyI (Q.child n (a, b)) = dirKey (comb Q.g (apair (a, b))) := by
    simp only [keyI, PlaneP.child]
    rw [hr, key_kmul _ hk _ nc]
    simp only [ptri]
    rw [Q.hid a b]
    conv_lhs => rw [show (3 * a + 5 * b, b) = (h * (apair (a, b)).1, h * (apair (a, b)).2) from Prod.ext e1 e2]
    rw [comb_smul, GoldenCov.dirKey_smul _ nax _ hpos]
  rw [hk1]
  exact List.mem_map_of_mem hax

theorem PlaneP.inj (Q : PlaneP) {n : ℕ} (hn : 1 ≤ n) : Set.InjOn (Q.child n) (Lfin n) := by
  intro ab hab ab' hab' he
  obtain ⟨a, b⟩ := ab
  obtain ⟨a', b'⟩ := ab'
  obtain ⟨-, h1, h2, hc, hp, -⟩ := mem_filter.mp hab
  obtain ⟨-, h1', h2', hc', hp', -⟩ := mem_filter.mp hab'
  simp only at h1 h2 hc h1' h2' hc'
  simp only [PlaneP.child, Prod.mk.injEq] at he
  obtain ⟨s1, s2, s3⟩ := pos_pm Q.sw (t := ptri (a, b)) h1 h2 (by simp only [ptri]; omega)
  obtain ⟨s1', s2', s3'⟩ := pos_pm Q.sw (t := ptri (a', b')) h1' h2' (by simp only [ptri]; omega)
  have sg := (gcd3_pm Q.sw (ptri (a, b))).trans (ptri_gcd hc)
  have sg' := (gcd3_pm Q.sw (ptri (a', b'))).trans (ptri_gcd hc')
  obtain ⟨k, hk, hr, -⟩ := rep_spec (exists_mul hn s1 s2 s3 sg ((pres_pm _ _ _).mpr hp))
  obtain ⟨k', hk', hr', -⟩ := rep_spec (exists_mul hn s1' s2' s3' sg' ((pres_pm _ _ _).mpr hp'))
  have h2 := he.2
  rw [hr, hr'] at h2
  have := pm_inj _ (kmul_inj hk sg sg' h2)
  simp only [ptri, Prod.mk.injEq] at this
  rw [this.1, this.2.1]

end DodAngles.GDec
