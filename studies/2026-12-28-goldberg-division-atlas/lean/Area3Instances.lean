import Area3Lemmas
/-!
# Area 3 (29 Dec 2026): the connections of the concordance as instances

Parents: the truncated octahedron `truncOct` (14-I; `truncOct_fillsSpace`) and Goldberg's 16-I `cell16` (`cell16_fillsSpace`).
Each piece is the parent cut by planes through its centre; that the piece has Goldberg's row (faces, edges, formula) and
`1/k` of the volume is the exact check `scripts/area3_rows.py` of the atlas study (not Lean).

* central-half lemma: `area3_truncOct_centralHalf` (every central half of the truncated octahedron), with 12-VIII
  (`area3_12VIII`, normal `(0, 1, 3)`), 10-XXII (`area3_10XXII`, normal `(1, 2, 2)`), 10-XXVI (`area3_10XXVI`, normal `(0, 0, 1)`).
* `fillsSpace_half` with the half-turn about the `x`-axis: `area3_cell16_axisHalf` (every half of 16-I by a plane through a
  2-fold axis), with 13-V (`area3_13V`, normal `(0, 1, -2)`).
* thirds about the 3-fold axis `(1, 1, 1)`, any turn: `area3_truncOct_third` with 10-XIX (`area3_10XIX`); `area3_cell16_third`
  with 12-IX (`area3_12IX`, the cone of `goldberg12IX_eq`).
* orbit-cone lemma: 10-XVIII (`area3_10XVIII`, the quarter of the truncated octahedron over a face of the tetrahedron of four
  3-fold axes, group the three half-turns about the coordinate axes); 10-VI (`area3_10VI`, the sixth of 16-I over a cube face,
  six rotations of the tetrahedral group).
* the sixths 8-XVIII, 8-XIX, 8-XXVII, 8-XXXI restated from Part IV (`area3_8XVIII`, …); the 24th 6-XII is `Area3XII.lean`.

With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-! ## Halves of the truncated octahedron: 12-VIII, 10-XXII, 10-XXVI -/

theorem truncOct_neg : ∀ z ∈ truncOct, -z ∈ truncOct := fun z hz => by
  have h := p4XVIIIm5_sub ⟨z, hz, rfl⟩
  rwa [p7Neg_apply] at h

/-- **every half of the truncated octahedron by a plane through its centre fills space** (central-half lemma) -/
theorem area3_truncOct_centralHalf {n : Space} (hn : n ≠ 0) : FillsSpace (truncOct ∩ {z | inner ℝ n z ≤ 0}) :=
  fillsSpace_centralHalf0 truncOct_fillsSpace isCompact_truncOct7 (convex_convexHull ℝ _) truncOct_neg hn

/-- **12-VIII** (row 104151-(20), 30 edges): the half of the truncated octahedron by the central plane with normal `(0, 1, 3)` -/
theorem area3_12VIII : FillsSpace (truncOct ∩ {z | inner ℝ (!₂[0, 1, 3] : Space) z ≤ 0}) :=
  area3_truncOct_centralHalf (ne_zero_of_coord 1 (by simp))

/-- **10-XXII** (row 3250-(16), 24 edges): the half by the central plane with normal `(1, 2, 2)` -/
theorem area3_10XXII : FillsSpace (truncOct ∩ {z | inner ℝ (!₂[1, 2, 2] : Space) z ≤ 0}) :=
  area3_truncOct_centralHalf (ne_zero_of_coord 0 (by simp))

/-- **10-XXVI** (row 104014-(16), 24 edges): the half by the central plane with normal `(0, 0, 1)` -/
theorem area3_10XXVI : FillsSpace (truncOct ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0}) :=
  area3_truncOct_centralHalf (ne_zero_of_coord 2 (by simp))

/-! ## Halves of 16-I through a 2-fold axis: 13-V -/

/-- **every half of 16-I by a plane through its 2-fold axis `x` fills space** -/
theorem area3_cell16_axisHalf {n : Space} (hn : n ≠ 0) (h0 : n 0 = 0) : FillsSpace (cell16 ∩ {z | inner ℝ n z ≤ 0}) := by
  refine fillsSpace_half cell16_fillsSpace isCompact_cell16 convex_cell16 c16HX
    (image_eq_of_invol c16HX_c16HX c16HX_cell16) c16HX_c16HX hn 0 ?_
  intro z; rw [c16HX_apply, inner3, inner3, h0]; simp; ring

/-- **13-V** (Goldberg 1979; row 110227-6(10), 27 edges): the half of 16-I by the plane through the `x`-axis with normal
`(0, 1, -2)` -/
theorem area3_13V : FillsSpace (cell16 ∩ {z | inner ℝ (!₂[0, 1, -2] : Space) z ≤ 0}) :=
  area3_cell16_axisHalf (ne_zero_of_coord 1 (by simp)) (by simp)

/-! ## Thirds about the 3-fold axis: 10-XIX, 12-IX -/

theorem p7R_truncOct (j : Fin 3) : p7R j '' truncOct ⊆ truncOct := by
  fin_cases j
  exacts [w22m0_sub, p4XXXIm2_sub, p4XXXIm4_sub]

/-- **every third of the truncated octahedron between two half-planes at 120 degrees from the axis `(1, 1, 1)` fills space** -/
theorem area3_truncOct_third {a b c : ℝ} (hs : a + b + c = 0) (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (truncOct ∩ p7cone a b c) :=
  p7_third truncOct_fillsSpace isCompact_truncOct7 (convex_convexHull ℝ _) p7R_truncOct hs hn

/-- **10-XIX** (row 1630-(16), 24 edges): the third `y ≥ z`, `y ≥ x` of the truncated octahedron -/
theorem area3_10XIX : FillsSpace (truncOct ∩ p7cone 0 1 (-1)) :=
  area3_truncOct_third (by ring) (fun h => one_ne_zero h.2)

/-- **every third of 16-I between two half-planes at 120 degrees from the axis `(1, 1, 1)` fills space** -/
theorem area3_cell16_third {a b c : ℝ} (hs : a + b + c = 0) (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (cell16 ∩ p7cone a b c) :=
  p7_third cell16_fillsSpace isCompact_cell16 convex_cell16 p7R_cell16 hs hn

/-- **12-IX** (row 3135-5(10), 25 edges, at `t = 1/6`): the third of 16-I of Part VII, every `t` -/
theorem area3_12IX (t : ℝ) : FillsSpace (cell16 ∩ p7cone (3 * t - 1) (-(3 * t) - 1) 2) :=
  area3_cell16_third (by ring) (fun h => by have := h.1; have := h.2; linarith)

theorem area3_12IX_eq (t : ℝ) : Dodecahedra.goldberg12IX t = cell16 ∩ p7cone (3 * t - 1) (-(3 * t) - 1) 2 :=
  goldberg12IX_eq t

/-! ## Composition of isometries fixing the origin -/

theorem inner_trans {σ ρ : Space ≃ᵃⁱ[ℝ] Space} (hσ : ∀ x y, inner ℝ (σ x) (σ y) = inner ℝ x y)
    (hρ : ∀ x y, inner ℝ (ρ x) (ρ y) = inner ℝ x y) (x y : Space) :
    inner ℝ ((σ.trans ρ) x) ((σ.trans ρ) y) = inner ℝ x y := by
  rw [AffineIsometryEquiv.coe_trans]; simp only [Function.comp_apply]; rw [hρ, hσ]

theorem image_trans_eq {σ ρ : Space ≃ᵃⁱ[ℝ] Space} {Q : Set Space} (hσ : σ '' Q = Q) (hρ : ρ '' Q = Q) :
    (σ.trans ρ) '' Q = Q := by
  rw [AffineIsometryEquiv.coe_trans, image_comp, hσ, hρ]

/-! ## 10-XVIII: the quarter of the truncated octahedron over a face of the tetrahedron of 3-fold axes -/

/-- the identity and the half-turns about the `x`-, `y`- and `z`-axis -/
noncomputable def a3tau4 : Fin 4 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR w22m0 w22m0_ortho 0, isoR w22m7 w22m7_ortho 0, isoR w22m5 w22m5_ortho 0, isoR w22m2 w22m2_ortho 0]

/-- four alternate 3-fold axes (the corners of a tetrahedron) -/
noncomputable def a3u4 : Fin 4 → Space := ![!₂[-1, -1, 1], !₂[-1, 1, -1], !₂[1, -1, -1], !₂[1, 1, 1]]

def a3pi4 : Fin 4 → Fin 4 → Fin 4 := ![![0, 1, 2, 3], ![1, 0, 3, 2], ![2, 3, 0, 1], ![3, 2, 1, 0]]

theorem a3u4_inj : Function.Injective a3u4 := by
  intro j k h
  have h0 := congrArg (fun z : Space => z 0) h
  have h1 := congrArg (fun z : Space => z 1) h
  fin_cases j <;> fin_cases k <;> first | rfl | (exfalso; first | (norm_num [a3u4] at h0; done) | (norm_num [a3u4] at h1; done))

theorem w22m0_invol (z : Space) : isoR w22m0 w22m0_ortho 0 (isoR w22m0 w22m0_ortho 0 z) = z := by
  rw [w22m0_apply, w22m0_apply]; ext i; fin_cases i <;> simp
theorem w22m7_invol (z : Space) : isoR w22m7 w22m7_ortho 0 (isoR w22m7 w22m7_ortho 0 z) = z := by
  rw [w22m7_apply, w22m7_apply]; ext i; fin_cases i <;> simp
theorem w22m5_invol (z : Space) : isoR w22m5 w22m5_ortho 0 (isoR w22m5 w22m5_ortho 0 z) = z := by
  rw [w22m5_apply, w22m5_apply]; ext i; fin_cases i <;> simp
theorem w22m2_invol (z : Space) : isoR w22m2 w22m2_ortho 0 (isoR w22m2 w22m2_ortho 0 z) = z := by
  rw [w22m2_apply, w22m2_apply]; ext i; fin_cases i <;> simp

theorem a3tau4_truncOct (j : Fin 4) : a3tau4 j '' truncOct = truncOct := by
  fin_cases j
  exacts [image_eq_of_invol w22m0_invol w22m0_sub, image_eq_of_invol w22m7_invol w22m7_sub,
    image_eq_of_invol w22m5_invol w22m5_sub, image_eq_of_invol w22m2_invol w22m2_sub]

theorem a3tau4_inner (j : Fin 4) (x y : Space) : inner ℝ (a3tau4 j x) (a3tau4 j y) = inner ℝ x y := by
  fin_cases j
  exacts [inner_isoR0 w22m0 w22m0_ortho x y, inner_isoR0 w22m7 w22m7_ortho x y, inner_isoR0 w22m5 w22m5_ortho x y,
    inner_isoR0 w22m2 w22m2_ortho x y]

theorem a3tau4_perm (j k : Fin 4) : a3tau4 j (a3u4 k) = a3u4 (a3pi4 j k) := by
  fin_cases j <;> fin_cases k <;> simp [a3tau4, a3u4, a3pi4, w22m0_pt, w22m7_pt, w22m5_pt, w22m2_pt]

/-- **10-XVIII** (row 1630-(16), 24 edges): the quarter of the truncated octahedron nearest to the 3-fold axis `(-1, -1, 1)`
among four alternate 3-fold axes, that is the cone on the rays `(-1, -1, -1)`, `(-1, 1, 1)`, `(1, -1, 1)` -/
theorem area3_10XVIII : FillsSpace (truncOct ∩ orbitCone a3u4) :=
  fillsSpace_orbitCone truncOct_fillsSpace isCompact_truncOct7 (convex_convexHull ℝ _) a3u4 a3u4_inj a3tau4
    a3tau4_inner a3tau4_truncOct (fun j => by rw [a3tau4_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, a3tau4_perm j k⟩)

/-- the cone of 10-XVIII in coordinates -/
theorem orbitCone_a3u4 : orbitCone a3u4 = {z | z 0 + z 1 ≤ 0 ∧ z 0 ≤ z 2 ∧ z 1 ≤ z 2} := by
  ext z
  change (∀ k, inner ℝ (a3u4 k) z ≤ inner ℝ (a3u4 0) z) ↔ z 0 + z 1 ≤ 0 ∧ z 0 ≤ z 2 ∧ z 1 ≤ z 2
  simp only [Fin.forall_fin_succ, inner3]
  simp [a3u4]
  constructor
  · rintro ⟨h1, h2, h3⟩; exact ⟨by linarith, by linarith, by linarith⟩
  · rintro ⟨h1, h2, h3⟩; exact ⟨by linarith, by linarith, by linarith⟩

/-! ## 10-VI: the sixth of 16-I over a cube face -/

/-- six rotations of 16-I: the turns about `(1, 1, 1)`, and the same after the half-turn about the `z`-axis -/
noncomputable def a3tau6 : Fin 6 → Space ≃ᵃⁱ[ℝ] Space :=
  ![p7R 0, p7R 1, p7R 2, c16HZ, c16HZ.trans (p7R 1), c16HZ.trans (p7R 2)]

/-- the six 2-fold axes of 16-I (the face centres of the cube) -/
noncomputable def a3u6 : Fin 6 → Space := ![!₂[-1, 0, 0], !₂[0, -1, 0], !₂[0, 0, -1], !₂[1, 0, 0], !₂[0, 1, 0], !₂[0, 0, 1]]

def a3pi6 : Fin 6 → Fin 6 → Fin 6 :=
  ![![0, 1, 2, 3, 4, 5], ![1, 2, 0, 4, 5, 3], ![2, 0, 1, 5, 3, 4], ![3, 4, 2, 0, 1, 5], ![4, 5, 0, 1, 2, 3], ![5, 3, 1, 2, 0, 4]]

theorem a3u6_inj : Function.Injective a3u6 := by
  intro j k h
  have h0 := congrArg (fun z : Space => z 0) h
  have h1 := congrArg (fun z : Space => z 1) h
  have h2 := congrArg (fun z : Space => z 2) h
  fin_cases j <;> fin_cases k <;> first | rfl | (exfalso; first | (norm_num [a3u6] at h0; done) | (norm_num [a3u6] at h1; done) | (norm_num [a3u6] at h2; done))

theorem p7R_00 (z : Space) : p7R 0 (p7R 0 z) = z := by rw [p7R0, p7R0]; ext i; fin_cases i <;> simp
theorem p7R_12 (z : Space) : p7R 1 (p7R 2 z) = z := by rw [p7R2, p7R1]; ext i; fin_cases i <;> simp
theorem p7R_21 (z : Space) : p7R 2 (p7R 1 z) = z := by rw [p7R1, p7R2]; ext i; fin_cases i <;> simp

theorem p7R_cell16_eq (j : Fin 3) : p7R j '' cell16 = cell16 := by
  fin_cases j
  exacts [image_eq_of_invol p7R_00 (p7R_cell16 0), image_eq_of_inv (p7R_cell16 1) (p7R_cell16 2) p7R_12,
    image_eq_of_inv (p7R_cell16 2) (p7R_cell16 1) p7R_21]

theorem c16HZ_cell16_eq : c16HZ '' cell16 = cell16 := image_eq_of_invol c16HZ_c16HZ c16HZ_cell16

theorem a3tau6_cell16 (j : Fin 6) : a3tau6 j '' cell16 = cell16 := by
  fin_cases j
  exacts [p7R_cell16_eq 0, p7R_cell16_eq 1, p7R_cell16_eq 2, c16HZ_cell16_eq,
    image_trans_eq c16HZ_cell16_eq (p7R_cell16_eq 1), image_trans_eq c16HZ_cell16_eq (p7R_cell16_eq 2)]

theorem p7R_inner (j : Fin 3) (x y : Space) : inner ℝ (p7R j x) (p7R j y) = inner ℝ x y := inner_isoR0 _ _ x y
theorem c16HZ_inner (x y : Space) : inner ℝ (c16HZ x) (c16HZ y) = inner ℝ x y := inner_isoR0 _ _ x y

theorem a3tau6_inner (j : Fin 6) (x y : Space) : inner ℝ (a3tau6 j x) (a3tau6 j y) = inner ℝ x y := by
  fin_cases j
  exacts [p7R_inner 0 x y, p7R_inner 1 x y, p7R_inner 2 x y, c16HZ_inner x y,
    inner_trans c16HZ_inner (p7R_inner 1) x y, inner_trans c16HZ_inner (p7R_inner 2) x y]

theorem a3tau6_perm (j k : Fin 6) : a3tau6 j (a3u6 k) = a3u6 (a3pi6 j k) := by
  fin_cases j <;> fin_cases k <;>
    simp [a3tau6, a3u6, a3pi6, p7R0, p7R1, p7R2, c16HZ_apply, AffineIsometryEquiv.coe_trans]

/-- **10-VI** (row 244-56, 19 edges): the sixth of 16-I nearest to the 2-fold axis `(-1, 0, 0)` among the six half-axes, that
is the cone over the cube face `x = -1` -/
theorem area3_10VI : FillsSpace (cell16 ∩ orbitCone a3u6) :=
  fillsSpace_orbitCone cell16_fillsSpace isCompact_cell16 convex_cell16 a3u6 a3u6_inj a3tau6
    a3tau6_inner a3tau6_cell16 (fun j => by rw [a3tau6_perm]; fin_cases j <;> rfl) (fun j k => ⟨_, a3tau6_perm j k⟩)

/-- the cone of 10-VI in coordinates: `|y| ≤ -x`, `|z| ≤ -x` -/
theorem orbitCone_a3u6 : orbitCone a3u6 = {z | z 0 ≤ z 1 ∧ z 0 ≤ z 2 ∧ z 0 ≤ -z 1 ∧ z 0 ≤ -z 2} := by
  ext z
  change (∀ k, inner ℝ (a3u6 k) z ≤ inner ℝ (a3u6 0) z) ↔ z 0 ≤ z 1 ∧ z 0 ≤ z 2 ∧ z 0 ≤ -z 1 ∧ z 0 ≤ -z 2
  constructor
  · intro h
    have h1 := h 1; have h2 := h 2; have h4 := h 4; have h5 := h 5
    simp [inner3, a3u6] at h1 h2 h4 h5
    exact ⟨by linarith, by linarith, by linarith, by linarith⟩
  · rintro ⟨h1, h2, h3, h4⟩ k
    fin_cases k <;> simp [inner3, a3u6] <;> linarith

/-! ## The sixths of the truncated octahedron, from Part IV -/

/-- **8-XVIII** (row 1214-28, 16 edges), Part IV -/
theorem area3_8XVIII : FillsSpace (truncOct ∩ p4XVIIIcone) := goldberg8XVIII_fillsSpace
/-- **8-XIX** (row 440-(12), 18 edges), Part IV -/
theorem area3_8XIX : FillsSpace (truncOct ∩ p4XIXcone) := goldberg8XIX_fillsSpace
/-- **8-XXVII** (row 341-1(10), 17 edges), Part IV -/
theorem area3_8XXVII : FillsSpace (truncOct ∩ p4XXVIIcone) := goldberg8XXVII_fillsSpace
/-- **8-XXXI** (row 161-28, 16 edges), Part IV -/
theorem area3_8XXXI : FillsSpace (truncOct ∩ p4XXXIcone) := goldberg8XXXI_fillsSpace

#print axioms area3_truncOct_centralHalf
#print axioms area3_12VIII
#print axioms area3_10XXII
#print axioms area3_10XXVI
#print axioms area3_cell16_axisHalf
#print axioms area3_13V
#print axioms area3_truncOct_third
#print axioms area3_10XIX
#print axioms area3_cell16_third
#print axioms area3_12IX
#print axioms area3_10XVIII
#print axioms orbitCone_a3u4
#print axioms area3_10VI
#print axioms orbitCone_a3u6
#print axioms area3_8XVIII
#print axioms area3_8XIX
#print axioms area3_8XXVII
#print axioms area3_8XXXI
end GoldbergRevisited
