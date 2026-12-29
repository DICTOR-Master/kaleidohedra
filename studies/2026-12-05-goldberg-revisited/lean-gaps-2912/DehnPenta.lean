module

public import GoldbergRevisited.DehnPrism
public import GoldbergRevisited.DirectPenta

@[expose] public section

/-!
# The Dehn invariant of Goldberg's pentahedra is zero, for every member (paper #129, Proposition 4)

The Dehn invariant is `DehnCanon.Library.dehnSet` (the DehnCanon library). The paper states the invariant at the
representative parameters of its Table 4; the theorems here hold for every member, in the ranges of the theorems
that the pieces fill space (module names in brackets).

Each proof follows the proof that the piece fills space, with the Dehn form of each step:

* a prism with parallel ends has Dehn invariant zero (`dehnSet_tp_prism`): 5-I;
* a truncated prism of Dehn invariant zero cut into two or three congruent truncated prisms
  (`dehnSet_tp_split`, `dehnSet_tp_stack3`): 5-II-1, 5-II-0 (the member `h₀ = s p` of 5-II-1), 5-VI-1, 5-VI-0 (the
  member `k = 1` of 5-VI-1), 5-VIII-1, 5-VIII-0, 5-IX, 5-X, 5-XII, 5-XIII-1, 5-XIII-0, 5-XIV-1, 5-XIV-0;
* the piece of a checked tiling certificate, or its image under a linear map commuting with the linear parts of
  the motions (`Cert.dehnSet_piece`, `Cert.dehnSet_conj`): 5-III, 5-IV (circulant maps), 5-V, 5-VII;
* two congruent parts of a polytope of Dehn invariant zero (`dehnSet_split2`): 5-XI, half of the family-1
  tetrahedron.

So no dihedral angle is computed: the statements follow from the tilings and dissections alone.
-/

set_option linter.unnecessarySeqFocus false

namespace GoldbergRevisited

open Set
open scoped RealInnerProductSpace
open DehnCanon.Library (dehnSet IsPoly sol dehnSet_image)

/-! ## Polytopes under linear equivalences and isometries -/

/-- the image of a convex polytope under a linear equivalence is a convex polytope -/
theorem isPoly_linear_image (L : Space ≃L[ℝ] Space) {P : Set Space} (hP : IsPoly P) : IsPoly (L '' P) := by
  obtain ⟨hb, ι, hι, a, b, rfl⟩ := hP
  refine ⟨(L : Space →L[ℝ] Space).lipschitzWith.isBounded_image hb, ι, hι,
    fun i => ContinuousLinearMap.adjoint (L.symm : Space →L[ℝ] Space) (a i), b, ?_⟩
  ext w
  constructor
  · rintro ⟨z, hz, rfl⟩ i
    show ⟪ContinuousLinearMap.adjoint (L.symm : Space →L[ℝ] Space) (a i), L z⟫ ≤ b i
    rw [ContinuousLinearMap.adjoint_inner_left]
    simpa using hz i
  · intro hw
    refine ⟨L.symm w, fun i => ?_, L.apply_symm_apply w⟩
    have h : ⟪ContinuousLinearMap.adjoint (L.symm : Space →L[ℝ] Space) (a i), w⟫ ≤ b i := hw i
    rwa [ContinuousLinearMap.adjoint_inner_left] at h

theorem isPoly_of_linear_image (L : Space ≃L[ℝ] Space) {P : Set Space} (hP : IsPoly (L '' P)) : IsPoly P := by
  have := isPoly_linear_image L.symm hP
  rwa [L.symm_image_image] at this

theorem isPoly_of_image (g : Space ≃ᵃⁱ[ℝ] Space) {P : Set Space} (hP : IsPoly (g '' P)) : IsPoly P := by
  have h := DehnCanon.Library.IsPoly.image hP g.symm
  have e : g.symm '' (g '' P) = P := by
    rw [← image_comp]
    simp
  rwa [e] at h

/-! ## 5-I -/

/-- **5-I: every triangular prism has Dehn invariant zero** -/
theorem goldberg5I_dehnSet (b₁ c₁ c₂ d₁ d₂ d₃ : ℝ) (hb : b₁ ≠ 0) (hc : c₂ ≠ 0) (hd : d₃ ≠ 0) :
    dehnSet (goldberg5I b₁ c₁ c₂ d₁ d₂ d₃) = 0 := by
  rw [g5I_eq]
  refine dehnSet_tp_prism _ _ ?_ u9 one_pos
  have : rdet (o5I b₁ c₁ c₂ 1 - o5I b₁ c₁ c₂ 0) (o5I b₁ c₁ c₂ 2 - o5I b₁ c₁ c₂ 0) !₂[d₁, d₂, d₃] =
      b₁ * (c₂ * d₃) := by
    simp [rdet, o5I]
  rw [this]
  exact mul_ne_zero hb (mul_ne_zero hc hd)

/-! ## 5-II-1 and 5-II-0 -/

theorem o2_det (p q : ℝ) (hp : p ≠ 0) (hq : q ≠ 0) : rdet (o2 p q 1 - o2 p q 0) (o2 p q 2 - o2 p q 0) dz ≠ 0 := by
  have : rdet (o2 p q 1 - o2 p q 0) (o2 p q 2 - o2 p q 0) dz = -2 * (p * q) := by simp [rdet, o2, dz]; ring
  rw [this]; exact mul_ne_zero (by norm_num) (mul_ne_zero hp hq)

/-- **5-II-1: every member has Dehn invariant zero** (`p, q ≠ 0`, `0 ≤ s p ≤ h₀`, `h₀ > 0`) -/
theorem goldberg5II1_dehnSet (p q s h₀ : ℝ) (hp : p ≠ 0) (hq : q ≠ 0) (hsp : 0 ≤ s * p) (hu : s * p ≤ h₀)
    (hh : 0 < h₀) : dehnSet (goldberg5II1 p q s h₀) = 0 := by
  rw [g5II1_eq]
  have hO := o2_det p q hp hq
  refine dehnSet_tp_split (o2 p q) dz hO ?_ ?_ (dehnSet_tp_prism (o2 p q) dz hO (u2 p s)
    (T := 4 * h₀) (by positivity)) _ (image_tp2 p q s h₀)
  · intro i; fin_cases i <;> simp [u2, v2] <;> linarith
  · intro i; fin_cases i <;> simp [u2, v2] <;> linarith

/-- 5-II-0 is the member `h₀ = s p` of 5-II-1 -/
theorem goldberg5II0_eq_II1 (p q s : ℝ) : goldberg5II0 p q s = goldberg5II1 p q s (s * p) := by
  have e1 : 2 * (s * p) + s * p = 3 * (s * p) := by ring
  have e2 : 2 * (s * p) - s * p = s * p := by ring
  rw [goldberg5II0, goldberg5II1, e1, e2]
  congr 1
  ext z
  simp only [mem_insert_iff, mem_singleton_iff]
  tauto

/-- **5-II-0: every member has Dehn invariant zero** (`p, q, s > 0`) -/
theorem goldberg5II0_dehnSet (p q s : ℝ) (hp : 0 < p) (hq : 0 < q) (hs : 0 < s) :
    dehnSet (goldberg5II0 p q s) = 0 := by
  rw [goldberg5II0_eq_II1]
  exact goldberg5II1_dehnSet p q s (s * p) hp.ne' hq.ne' (by positivity) le_rfl (by positivity)

/-! ## 5-III and 5-IV -/

theorem isPoly_g5III_two : IsPoly (goldberg5III 2 0) := by
  have hp : IsPoly (tp o9 d9 u9 w9) := tp_isPoly o9 d9 o9_det (by intro i; fin_cases i <;> simp [u9, w9])
  rw [← pyr9_eq] at hp
  exact isPoly_of_image _ hp

/-- **5-III: every member has Dehn invariant zero** (`r ≠ s`, `r + 2 s ≠ 0`) -/
theorem goldberg5III_dehnSet (r s : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0) : dehnSet (goldberg5III r s) = 0 := by
  have hc : IsPoly iiiCert.piece := by
    have := isPoly_g5III_two
    rw [← iiiMap_piece 2 0 (by norm_num) (by norm_num)] at this
    exact isPoly_of_linear_image _ this
  rw [← iiiMap_piece r s h1 h2]
  exact Cert.dehnSet_conj iiiCert_check _ (iiiMap_comm r s h1 h2) (isPoly_linear_image _ hc)

theorem isPoly_g5IV_neg : IsPoly (goldberg5IV (-1) 1) := by
  rw [pyr10_eq]
  exact tp_isPoly o10 d10 o10_det (by intro i; fin_cases i <;> simp [u9, w10])

/-- **5-IV: every member has Dehn invariant zero** (`r ≠ s`, `r + 2 s ≠ 0`) -/
theorem goldberg5IV_dehnSet (r s : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0) : dehnSet (goldberg5IV r s) = 0 := by
  have hc : IsPoly ivCert.piece := by
    have := isPoly_g5IV_neg
    rw [← ivMap_piece (-1) 1 (by norm_num) (by norm_num)] at this
    exact isPoly_of_linear_image _ this
  rw [← ivMap_piece r s h1 h2]
  exact Cert.dehnSet_conj ivCert_check _ (ivMap_comm r s h1 h2) (isPoly_linear_image _ hc)

/-! ## 5-V, 5-VI-1, 5-VI-0, 5-VII -/

theorem isPoly_g5V : IsPoly goldberg5V := by
  rw [g5V_eq]
  exact tp_isPoly o6 d6 o6_det (by intro i; fin_cases i <;> simp [u9, w6])

/-- **5-V has Dehn invariant zero** -/
theorem goldberg5V_dehnSet : dehnSet goldberg5V = 0 := by
  have hp := isPoly_g5V
  rw [← g5vCert_piece] at hp ⊢
  exact Cert.dehnSet_piece g5vCert_check hp

/-- **5-VI-1: every member has Dehn invariant zero** (`-1 ≤ k ≤ 1`) -/
theorem goldberg5VI1_dehnSet (k : ℝ) (h0 : -1 ≤ k) (h1 : k ≤ 1) : dehnSet (goldberg5VI1 k) = 0 := by
  rw [g5VI1_eq]
  have hQ : dehnSet (tp o6 d6 u9 w6) = 0 := by rw [← g5V_eq]; exact goldberg5V_dehnSet
  refine dehnSet_tp_split o6 d6 o6_det (w := w6) ?_ ?_ hQ _ (image_tp6 k)
  · intro i; fin_cases i <;> simp [u9, v6] <;> linarith
  · intro i; fin_cases i <;> simp [v6, w6] <;> linarith

/-- 5-VI-0 is the member `k = 1` of 5-VI-1 -/
theorem goldberg5VI0_eq_VI1 : goldberg5VI0 = goldberg5VI1 1 := by
  have e : (-(1 / 2) : ℝ) = -1 / 2 := by norm_num
  rw [goldberg5VI0, goldberg5VI1, e]
  congr 1
  ext z
  simp only [mem_insert_iff, mem_singleton_iff]
  tauto

/-- **5-VI-0 has Dehn invariant zero** -/
theorem goldberg5VI0_dehnSet : dehnSet goldberg5VI0 = 0 := by
  rw [goldberg5VI0_eq_VI1]
  exact goldberg5VI1_dehnSet 1 (by norm_num) le_rfl

/-- the triangle of 5-VII -/
noncomputable def o7 : Fin 3 → Space := ![!₂[-1, 0, 0], !₂[-1 / 2, 0, 1 / 2], !₂[-1 / 2, 1 / 2, 1 / 2]]

theorem o7_det : rdet (o7 1 - o7 0) (o7 2 - o7 0) d6 ≠ 0 := by
  simp [rdet, o7, d6]

theorem g5VII_eq : goldberg5VII = tp o7 d6 u9 w6 := by
  symm
  apply tp_eq_hull
  intro z
  have c0 : o7 0 + u9 0 • d6 = !₂[-1, 0, 0] := by ext j; fin_cases j <;> simp [o7, u9, d6]
  have c1 : o7 1 + u9 1 • d6 = !₂[-1 / 2, 0, 1 / 2] := by ext j; fin_cases j <;> simp [o7, u9, d6]
  have c2 : o7 2 + u9 2 • d6 = !₂[-1 / 2, 1 / 2, 1 / 2] := by ext j; fin_cases j <;> simp [o7, u9, d6]
  have c3 : o7 0 + w6 0 • d6 = !₂[1, 0, 0] := by ext j; fin_cases j <;> simp [o7, w6, d6]; norm_num
  have c4 : o7 1 + w6 1 • d6 = !₂[1 / 2, 0, 1 / 2] := by
    ext j; fin_cases j <;> simp [o7, w6, d6]; norm_num
  have c5 : o7 2 + w6 2 • d6 = !₂[1 / 2, 1 / 2, 1 / 2] := by
    ext j; fin_cases j <;> simp [o7, w6, d6]; norm_num
  rw [c0, c1, c2, c3, c4, c5]
  simp only [mem_insert_iff, mem_singleton_iff]

/-- **5-VII has Dehn invariant zero** -/
theorem goldberg5VII_dehnSet : dehnSet goldberg5VII = 0 := by
  have hp : IsPoly goldberg5VII := by
    rw [g5VII_eq]
    exact tp_isPoly o7 d6 o7_det (by intro i; fin_cases i <;> simp [u9, w6])
  rw [← g5viiCert_piece] at hp ⊢
  exact Cert.dehnSet_piece g5viiCert_check hp

/-! ## 5-VIII-1 and 5-VIII-0 -/

theorem tp8_dehnSet (h c W : ℝ) (hh : h ≠ 0) (hc : 0 ≤ h * c) (hW : 3 * (h * c) ≤ W) (hW0 : h * c < W) :
    dehnSet (tp (o8 h) dx (u8 h c) (v8 h c W)) = 0 := by
  refine dehnSet_tp_split (o8 h) dx (o8_det h hh) ?_ ?_ (dehnSet_tp_prism (o8 h) dx (o8_det h hh)
    (u8 h c) (T := 2 * (W / 2 - h * c / 2)) (by linarith)) _ (image_tp8 h c W)
  · intro i; fin_cases i <;> simp [u8, v8] <;> linarith
  · intro i; fin_cases i <;> simp [u8, v8] <;> linarith

/-- **5-VIII-1: every member has Dehn invariant zero** -/
theorem goldberg5VIII1_dehnSet (h c W : ℝ) (hh : 0 < h) (hc : 0 < c) (hW : 3 * (h * c) < W) :
    dehnSet (goldberg5VIII1 h c W) = 0 := by
  rw [g5VIII1_eq]
  have : 0 < h * c := mul_pos hh hc
  exact tp8_dehnSet h c W hh.ne' this.le hW.le (by linarith)

/-- **5-VIII-0: every member has Dehn invariant zero** -/
theorem goldberg5VIII0_dehnSet (h c : ℝ) (hh : 0 < h) (hc : 0 < c) : dehnSet (goldberg5VIII0 h c) = 0 := by
  rw [g5VIII0_eq]
  have : 0 < h * c := mul_pos hh hc
  exact tp8_dehnSet h c _ hh.ne' this.le le_rfl (by linarith)

/-! ## 5-IX and 5-X -/

/-- **5-IX: every member has Dehn invariant zero** (`0 ≤ a ≤ 2`; the ends are tetrahedra) -/
theorem goldberg5IX_dehnSet (a : ℝ) (h0 : 0 ≤ a) (h2 : a ≤ 2) : dehnSet (goldberg5IX a) = 0 := by
  rw [g5IX_eq]
  have hQ : dehnSet (tp o9 d9 u9 w9) = 0 := by
    rw [← pyr9_eq, dehnSet_image]
    exact goldberg5III_dehnSet 2 0 (by norm_num) (by norm_num)
  refine dehnSet_tp_split o9 d9 o9_det (w := w9) ?_ ?_ hQ _ (image_tp9 a)
  · intro i; fin_cases i <;> simp [u9, v9] <;> linarith
  · intro i; fin_cases i <;> simp [v9, w9] <;> linarith

/-- **5-X: every member has Dehn invariant zero** (`0 ≤ t ≤ 1`; the ends are tetrahedra) -/
theorem goldberg5X_dehnSet (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) : dehnSet (goldberg5X t) = 0 := by
  rw [g5X_eq]
  have hQ : dehnSet (tp o10 d10 u9 w10) = 0 := by
    rw [← pyr10_eq]; exact goldberg5IV_dehnSet (-1) 1 (by norm_num) (by norm_num)
  refine dehnSet_tp_split o10 d10 o10_det (w := w10) ?_ ?_ hQ _ (image_tp10 t)
  · intro i; fin_cases i <;> simp [u9, v10] <;> linarith
  · intro i; fin_cases i <;> simp [v10, w10] <;> linarith

/-! ## The equilateral column: 5-XII, 5-XIII, 5-XIV -/

theorem tp12_dehnSet (a h : ℝ) (ha : 0 ≤ a) (hh : 0 ≤ h) (hah : 0 < a + h) :
    dehnSet (tp oc dz (l0 a) (l1 a h)) = 0 := by
  refine dehnSet_tp_stack3 oc dz oc_det (ℓ₂ := l2 a h) (ℓ₃ := fun i => l0 a i + 3 * (a + h)) ?_ ?_ ?_
    (dehnSet_tp_prism oc dz oc_det (l0 a) (T := 3 * (a + h)) (by positivity)) _ (image_tp12a a h)
    (image_tp12b a h)
  · intro i; fin_cases i <;> simp [l0, l1] <;> linarith
  · intro i; fin_cases i <;> simp [l1, l2] <;> linarith
  · intro i; fin_cases i <;> simp [l0, l2] <;> linarith

/-- **5-XII: every member has Dehn invariant zero** -/
theorem goldberg5XII_dehnSet (a h : ℝ) (ha : 0 ≤ a) (hh : 0 ≤ h) (hah : 0 < a + h) :
    dehnSet (goldberg5XII a h) = 0 := by
  rw [g5XII_eq]; exact tp12_dehnSet a h ha hh hah

theorem tp13_dehnSet (a h k : ℝ) (ha : 0 ≤ a) (hh : 0 ≤ h) (hah : 0 < a + h) (hk0 : 0 ≤ k) (hkh : k ≤ h) :
    dehnSet (tp oc dz (l0 a) (m13 a h k)) = 0 := by
  refine dehnSet_tp_split oc dz oc_det (w := l1 a h) ?_ ?_ (tp12_dehnSet a h ha hh hah) _ (image_tp13 a h k)
  · intro i; fin_cases i <;> simp [l0, m13] <;> linarith
  · intro i; fin_cases i <;> simp [l1, m13] <;> linarith

/-- **5-XIII-1: every member has Dehn invariant zero** -/
theorem goldberg5XIII1_dehnSet (a h k : ℝ) (ha : 0 ≤ a) (hh : 0 ≤ h) (hah : 0 < a + h) (hk0 : 0 ≤ k)
    (hkh : k ≤ h) : dehnSet (goldberg5XIII1 a h k) = 0 := by
  rw [g5XIII1_eq]; exact tp13_dehnSet a h k ha hh hah hk0 hkh

/-- **5-XIII-0: every member has Dehn invariant zero** -/
theorem goldberg5XIII0_dehnSet (a h : ℝ) (ha : 0 ≤ a) (hh : 0 ≤ h) (hah : 0 < a + h) :
    dehnSet (goldberg5XIII0 a h) = 0 := by
  rw [g5XIII0_eq]; exact tp13_dehnSet a h 0 ha hh hah le_rfl hh

theorem tp14_dehnSet (p q f : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hf : 0 ≤ f) (hpqf : 0 < p + q + f) :
    dehnSet (tp oc dz (n0 p q) (n1 p q f)) = 0 := by
  refine dehnSet_tp_stack3 oc dz oc_det (ℓ₂ := n2 p q f) (ℓ₃ := fun i => n0 p q i + 3 * (p + q + f)) ?_ ?_ ?_
    (dehnSet_tp_prism oc dz oc_det (n0 p q) (T := 3 * (p + q + f)) (by positivity)) _ (image_tp14a p q f)
    (image_tp14b p q f)
  · intro i; fin_cases i <;> simp [n0, n1] <;> linarith
  · intro i; fin_cases i <;> simp [n1, n2] <;> linarith
  · intro i; fin_cases i <;> simp [n0, n2] <;> linarith

/-- **5-XIV-1: every member has Dehn invariant zero** -/
theorem goldberg5XIV1_dehnSet (p q f : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hf : 0 ≤ f) (hpqf : 0 < p + q + f) :
    dehnSet (goldberg5XIV1 p q f) = 0 := by
  rw [g5XIV1_eq]; exact tp14_dehnSet p q f hp hq hf hpqf

/-- **5-XIV-0: every member has Dehn invariant zero** -/
theorem goldberg5XIV0_dehnSet (p q : ℝ) (hp : 0 ≤ p) (hq : 0 ≤ q) (hpq : 0 < p + q) :
    dehnSet (goldberg5XIV0 p q) = 0 := by
  rw [g5XIV0_eq]; exact tp14_dehnSet p q 0 hp hq le_rfl (by linarith)

/-! ## 5-XI -/

/-- 5-XI is the part of the family-1 tetrahedron on one side of the cutting plane (the three steps of the proof of
`g5XI_split`: the piece lies in the tetrahedron, on the side `f ≤ c`, and the clipping lemma) -/
theorem g5XI_eq_inter (a l : ℝ) (ha : 0 < a) (hl0 : 0 < l) (hl1 : l < 1) :
    goldberg5XI a l = tp oc dz (l0 a) (l1 a 0) ∩ DehnCanon.Library.hsLe (nXI a l) (3 * a * (1 - l) / 4) := by
  have h3 := sqrt3_mul_self
  have h3' : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  set Q := tp oc dz (l0 a) (l1 a 0) with hQdef
  set c := 3 * a * (1 - l) / 4 with hcdef
  have hf := isLinearMap_inner (nXI a l)
  -- the corners
  set A : Space := !₂[0, 0, 0]
  set D : Space := !₂[1, 0, a]
  set C' : Space := !₂[1 / 2, √3 / 2, 2 * a]
  set D' : Space := !₂[0, 0, 3 * a]
  set B : Space := !₂[(1 - l) / 2, (1 - l) * √3 / 2, 2 * a * (1 - l)]
  set C : Space := !₂[0, 0, 3 * a / 2]
  set E : Space := !₂[3 / 4, √3 / 4, 3 * a / 2]
  set F : Space := !₂[1 - l, 0, a + 2 * a * l]
  have hP : goldberg5XI a l = convexHull ℝ {A, B, C, D, E, F} := rfl
  have fA : inner ℝ (nXI a l) A = 0 := by simp [fXI, A]
  have fD : inner ℝ (nXI a l) D = 3 * a / 4 - 3 * a * l / 2 := by simp only [fXI, D]; simp; ring
  have fC' : inner ℝ (nXI a l) C' = 3 * a / 4 := by
    simp only [fXI, C']; simp; linear_combination (-(a * (1 / 4 - l)) / 2) * h3
  have fD' : inner ℝ (nXI a l) D' = 3 * a * (1 - l) / 2 := by simp only [fXI, D']; simp; ring
  have fB : inner ℝ (nXI a l) B = c := by
    simp only [fXI, B, hcdef]; simp; linear_combination (-(a * (1 / 4 - l)) * (1 - l) / 2) * h3
  have fC : inner ℝ (nXI a l) C = c := by simp only [fXI, C, hcdef]; simp; ring
  have fE : inner ℝ (nXI a l) E = c := by
    simp only [fXI, E, hcdef]; simp; linear_combination (-(a * (1 / 4 - l)) / 4) * h3
  have fF : inner ℝ (nXI a l) F = c := by simp only [fXI, F, hcdef]; simp; ring
  have hal : 0 < a * l := mul_pos ha hl0
  have hQhull : Q = convexHull ℝ ({A, D} ∪ {C', D'}) := tetXI_eq a
  have hQv : Convex ℝ Q := convex_convexHull ℝ _
  have mA : A ∈ Q := by rw [hQhull]; exact subset_convexHull ℝ _ (by simp)
  have mD : D ∈ Q := by rw [hQhull]; exact subset_convexHull ℝ _ (by simp)
  have mC' : C' ∈ Q := by rw [hQhull]; exact subset_convexHull ℝ _ (by simp)
  have mD' : D' ∈ Q := by rw [hQhull]; exact subset_convexHull ℝ _ (by simp)
  -- the piece lies in the tetrahedron
  have hPQ : goldberg5XI a l ⊆ Q := by
    rw [hP]
    refine convexHull_min ?_ hQv
    intro z hz
    simp only [mem_insert_iff, mem_singleton_iff] at hz
    rcases hz with rfl | rfl | rfl | rfl | rfl | rfl
    · exact mA
    · have := hQv mA mC' hl0.le (by linarith : (0 : ℝ) ≤ 1 - l) (by ring)
      convert this using 1; ext j; fin_cases j <;> simp [A, B, C'] <;> ring
    · have := hQv mA mD' (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
      convert this using 1; ext j; fin_cases j <;> simp [A, C, D'] <;> ring
    · exact mD
    · have := hQv mD mC' (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num : (0 : ℝ) ≤ 1 / 2) (by norm_num)
      convert this using 1; ext j; fin_cases j <;> simp [D, E, C'] <;> ring
    · have := hQv mD mD' (by linarith : (0 : ℝ) ≤ 1 - l) hl0.le (by ring)
      convert this using 1; ext j; fin_cases j <;> simp [D, F, D'] <;> ring
  -- the piece lies on the side `f ≤ c`
  have hPf : ∀ z ∈ goldberg5XI a l, inner ℝ (nXI a l) z ≤ c := by
    intro z hz
    rw [hP] at hz
    refine (convexHull_min ?_ (convex_halfSpace_le hf c) hz : z ∈ {z | inner ℝ (nXI a l) z ≤ c})
    intro w hw
    simp only [mem_insert_iff, mem_singleton_iff] at hw
    simp only [mem_ofPred_eq]
    rcases hw with rfl | rfl | rfl | rfl | rfl | rfl
    · rw [fA]; positivity
    · rw [fB]
    · rw [fC]
    · rw [fD, hcdef]; nlinarith
    · rw [fE]
    · rw [fF]
  -- the clipping lemma: the part `f ≤ c` of the tetrahedron is the piece
  have hclip : Q ∩ {z | inner ℝ (nXI a l) z ≤ c} ⊆ goldberg5XI a l := by
    rw [hQhull]
    have hPv : Convex ℝ (goldberg5XI a l) := convex_convexHull ℝ _
    have pA : A ∈ goldberg5XI a l := by rw [hP]; exact subset_convexHull ℝ _ (by simp)
    have pB : B ∈ goldberg5XI a l := by rw [hP]; exact subset_convexHull ℝ _ (by simp)
    have pC : C ∈ goldberg5XI a l := by rw [hP]; exact subset_convexHull ℝ _ (by simp)
    have pD : D ∈ goldberg5XI a l := by rw [hP]; exact subset_convexHull ℝ _ (by simp)
    have pE : E ∈ goldberg5XI a l := by rw [hP]; exact subset_convexHull ℝ _ (by simp)
    have pF : F ∈ goldberg5XI a l := by rw [hP]; exact subset_convexHull ℝ _ (by simp)
    refine clip_subset hf hPv ?_ ?_ ?_
    · intro s hs
      simp only [mem_insert_iff, mem_singleton_iff] at hs
      rcases hs with rfl | rfl
      · exact ⟨pA, by rw [fA]; positivity⟩
      · exact ⟨pD, by rw [fD, hcdef]; nlinarith⟩
    · intro t ht
      simp only [mem_insert_iff, mem_singleton_iff] at ht
      rcases ht with rfl | rfl
      · rw [fC', hcdef]; nlinarith
      · rw [fD', hcdef]; nlinarith
    · intro s hs t ht
      simp only [mem_insert_iff, mem_singleton_iff] at hs ht
      rcases hs with rfl | rfl <;> rcases ht with rfl | rfl
      · rw [cross_eq_of hf (by rw [fA, fC']; positivity) (1 - l)
          (by ext j; fin_cases j <;> simp [A, B, C'] <;> ring) fB]; exact pB
      · rw [cross_eq_of hf (by rw [fA, fD']; nlinarith) (1 / 2)
          (by ext j; fin_cases j <;> simp [A, C, D'] <;> ring) fC]; exact pC
      · rw [cross_eq_of hf (by rw [fD, fC']; nlinarith) (1 / 2)
          (by ext j; fin_cases j <;> simp [D, E, C'] <;> ring) fE]; exact pE
      · rw [cross_eq_of hf (by rw [fD, fD']; nlinarith) l
          (by ext j; fin_cases j <;> simp [D, F, D'] <;> ring) fF]; exact pF
  exact Subset.antisymm (fun z hz => ⟨hPQ hz, hPf z hz⟩) hclip

/-- **5-XI: every member has Dehn invariant zero** (`a > 0`, `0 < l < 1`) -/
theorem goldberg5XI_dehnSet (a l : ℝ) (ha : 0 < a) (hl0 : 0 < l) (hl1 : l < 1) :
    dehnSet (goldberg5XI a l) = 0 := by
  obtain ⟨-, -, h3, h4, h5, h6⟩ := g5XI_split a l ha hl0 hl1
  have hQp : IsPoly (tp oc dz (l0 a) (l1 a 0)) :=
    tp_isPoly oc dz oc_det (by intro i; fin_cases i <;> simp [l0, l1] <;> linarith)
  have hPp : IsPoly (goldberg5XI a l) := by
    rw [g5XI_eq_inter a l ha hl0 hl1]
    exact DehnCanon.Library.IsPoly.inter_hsLe hQp _ _
  exact dehnSet_split2 (tp12_dehnSet a 0 ha.le le_rfl (by linarith)) hQp hPp (hXI a) h3 h4 h5 h6

end GoldbergRevisited
