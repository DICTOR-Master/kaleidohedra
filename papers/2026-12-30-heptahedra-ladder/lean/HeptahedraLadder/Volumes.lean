module

public import Mathlib
public import HeptahedraLadder.Boxes
public import HeptahedraLadder.TLadder

@[expose] public section

/-!
# The volumes of "From Cube to C60" (Corollary 1, Proposition 3, Theorem 2)

DICTO, *From Cube to C60* (draft of 30 December 2026). Lebesgue measure `volume` on `ℝ³ = Fin 3 → ℝ`.

**Corollary 1** ("Eight half-cubes make the truncated octahedron (volume 4; Proposition 1) or, grouped as in
Proposition 3, four cubes (volume 4); sixteen make the cube of edge 2 (volume 8) … the eight outer halves …, each
one eighth of the neighbouring TOs"):
* `volume_Q`, `volume_halfZ`: every half-cube has volume `1/2`;
* `volume_TO`, `volume_TOat`: every truncated octahedron of the tiling has volume `4`, the sum of its eight halves;
* `volume_box`: every box of Proposition 3 has volume `4`;
* `volume_grandCube`, `volume_grand_sum`: the cube `[−1,1]³` has volume `8`, the sum of its sixteen halves;
* `outer_one_eighth`: each outer half is one eighth of the neighbouring truncated octahedron:
  `8 · vol(s − s·Q) = vol(s + TO)`.

**Theorem 2** ("R4 has its edges a basis of B and volume 4, the covolume of B … their volumes add to
8 × 2 = 16 = vol RD"):
* `volume_R4`: `vol R4 = 4 = [ℤ³ : B]`;
* `volume_tHalf`: every T piece `tHalf i b` has volume `2`;
* `volume_RD`: `vol RD = 16`, the sum of the eight halves.

The tool: two convex sets with disjoint interiors meet in a null set (`inter_null_of_convex`, from Mathlib's
`Convex.addHaar_frontier`), and `x ↦ A x + t` scales volume by `|det A|` (`volume_affine_image`).

With Claude (Anthropic). No `sorry`.
-/

namespace HeptahedraLadder

open Set MeasureTheory Matrix

/-! ### Tools -/

/-- `x ↦ A x + t` multiplies volume by `|det A|`. -/
theorem volume_affine_image (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3) (S : Set R3) :
    volume ((fun x => A *ᵥ x + t) '' S) = ENNReal.ofReal |A.det| * volume S := by
  have e : (fun x => A *ᵥ x + t) '' S = (fun x => -t + x) ⁻¹' (Matrix.toLin' A '' S) := by
    ext y
    simp only [mem_image, mem_preimage, Matrix.toLin'_apply]
    constructor
    · rintro ⟨x, hx, rfl⟩; exact ⟨x, hx, by abel⟩
    · rintro ⟨x, hx, h⟩; exact ⟨x, hx, by rw [h]; abel⟩
  rw [e, measure_preimage_add, Measure.addHaar_image_linearMap, LinearMap.det_toLin']

/-- Two convex sets with disjoint interiors meet in a null set. -/
theorem inter_null_of_convex {A B : Set R3} (hA : Convex ℝ A) (hB : Convex ℝ B)
    (h : Disjoint (interior A) (interior B)) : volume (A ∩ B) = 0 := by
  refine measure_mono_null (t := frontier A ∪ frontier B) ?_
    (measure_union_null (hA.addHaar_frontier volume) (hB.addHaar_frontier volume))
  rintro x ⟨ha, hb⟩
  by_cases hia : x ∈ interior A
  · by_cases hib : x ∈ interior B
    · exact absurd (Set.disjoint_left.mp h hia) (not_not.mpr hib)
    · exact Or.inr ⟨subset_closure hb, hib⟩
  · exact Or.inl ⟨subset_closure ha, hia⟩

/-- The image of a convex set under `x ↦ A x + t` is convex. -/
theorem convex_affine_image (A : Matrix (Fin 3) (Fin 3) ℝ) (t : R3) {S : Set R3} (hS : Convex ℝ S) :
    Convex ℝ ((fun x => A *ᵥ x + t) '' S) := by
  rintro _ ⟨x, hx, rfl⟩ _ ⟨y, hy, rfl⟩ a b ha hb hab
  refine ⟨a • x + b • y, hS hx hy ha hb hab, ?_⟩
  show A *ᵥ (a • x + b • y) + t = a • (A *ᵥ x + t) + b • (A *ᵥ y + t)
  rw [Matrix.mulVec_add, Matrix.mulVec_smul, Matrix.mulVec_smul]
  funext i
  simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
  linear_combination (-(t i)) * hab

lemma sum8 : ∑ _s : Fin 3 → Bool, ENNReal.ofReal (1 / 2) = ENNReal.ofReal 4 := by
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_fun, Fintype.card_bool, Fintype.card_fin, nsmul_eq_mul,
    ← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (by norm_num)]
  norm_num

/-! ### The half-cube -/

/-- The other half of the unit cube, `x + y + z ≥ 3/2`. -/
def Qc : Set R3 := {x | (∀ i, 0 ≤ x i ∧ x i ≤ 1) ∧ 3 / 2 ≤ x 0 + x 1 + x 2}

theorem convex_Q : Convex ℝ Q := by
  rintro x ⟨hx, hxs⟩ y ⟨hy, hys⟩ a b ha hb hab
  refine ⟨fun i => ?_, ?_⟩
  · have := hx i; have := hy i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    constructor <;> nlinarith [mul_nonneg ha (hx i).1, mul_nonneg hb (hy i).1,
      mul_nonneg ha (sub_nonneg.mpr (hx i).2), mul_nonneg hb (sub_nonneg.mpr (hy i).2)]
  · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    nlinarith [mul_nonneg ha (sub_nonneg.mpr hxs), mul_nonneg hb (sub_nonneg.mpr hys)]

theorem convex_Qc : Convex ℝ Qc := by
  rintro x ⟨hx, hxs⟩ y ⟨hy, hys⟩ a b ha hb hab
  refine ⟨fun i => ?_, ?_⟩
  · have := hx i; have := hy i
    simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    constructor <;> nlinarith [mul_nonneg ha (hx i).1, mul_nonneg hb (hy i).1,
      mul_nonneg ha (sub_nonneg.mpr (hx i).2), mul_nonneg hb (sub_nonneg.mpr (hy i).2)]
  · simp only [Pi.add_apply, Pi.smul_apply, smul_eq_mul]
    nlinarith [mul_nonneg ha (sub_nonneg.mpr hxs), mul_nonneg hb (sub_nonneg.mpr hys)]

/-- `Qc` is the point reflection of `Q` through the centre of the cube. -/
theorem Qc_eq_image : Qc = (fun x => (-1 : Matrix (Fin 3) (Fin 3) ℝ) *ᵥ x + (fun _ => 1)) '' Q := by
  ext x
  simp only [Matrix.neg_mulVec, Matrix.one_mulVec]
  constructor
  · rintro ⟨h, hs⟩
    refine ⟨fun i => 1 - x i, ⟨fun i => ⟨by linarith [(h i).2], by linarith [(h i).1]⟩, by linarith⟩, ?_⟩
    funext i; simp
  · rintro ⟨y, ⟨h, hs⟩, rfl⟩
    refine ⟨fun i => ?_, ?_⟩
    · simp only [Pi.add_apply, Pi.neg_apply]; constructor <;> linarith [(h i).1, (h i).2]
    · simp only [Pi.add_apply, Pi.neg_apply]; linarith

lemma unitCube_eq : {x : R3 | ∀ i, 0 ≤ x i ∧ x i ≤ 1} = Icc 0 1 := by
  ext x; simp only [mem_ofPred_eq, mem_Icc, Pi.le_def, Pi.zero_apply, Pi.one_apply]
  exact ⟨fun h => ⟨fun i => (h i).1, fun i => (h i).2⟩, fun h i => ⟨h.1 i, h.2 i⟩⟩

/-- **The half-cube `Q` has volume `1/2`.** -/
theorem volume_Q : volume Q = ENNReal.ofReal (1 / 2) := by
  have hcube : Q ∪ Qc = Icc 0 1 := by
    rw [← unitCube_eq]
    ext x; simp only [Q, Qc, mem_union, mem_ofPred_eq]
    constructor
    · rintro (⟨h, -⟩ | ⟨h, -⟩) <;> exact h
    · intro h; rcases le_total (x 0 + x 1 + x 2) (3 / 2) with hs | hs
      · exact Or.inl ⟨h, hs⟩
      · exact Or.inr ⟨h, hs⟩
  have hdisj : Disjoint (interior Q) (interior Qc) := by
    rw [Set.disjoint_iff_inter_eq_empty, ← interior_inter]
    refine Set.subset_eq_empty (interior_mono ?_) (interior_hyperplane (fun _ => 1) (3 / 2) (i := 0) (by simp))
    rintro x ⟨⟨-, h1⟩, ⟨-, h2⟩⟩
    simp only [mem_ofPred_eq, one_mul]; linarith
  have hnull := inter_null_of_convex convex_Q convex_Qc hdisj
  have hQc : volume Qc = volume Q := by
    rw [Qc_eq_image, volume_affine_image]
    simp [Matrix.det_neg]
  have key := measure_union_add_inter₀ (μ := volume) Q (convex_Qc.nullMeasurableSet (μ := volume))
  rw [hcube, hnull, add_zero, hQc, Real.volume_Icc_pi] at key
  simp only [Pi.one_apply, Pi.zero_apply, sub_zero, ENNReal.ofReal_one, Finset.prod_const_one] at key
  -- `vol Q + vol Q = 1`
  have hfin : volume Q ≠ ⊤ := by
    intro h; rw [h] at key; simp at key
  have : (volume Q).toReal = 1 / 2 := by
    have := congrArg ENNReal.toReal key
    rw [ENNReal.toReal_add hfin hfin] at this
    simp at this; linarith
  rw [← this, ENNReal.ofReal_toReal hfin]

/-- **Every half of every unit cube has volume `1/2`.** -/
theorem volume_halfZ {m p : Z3} (hp : IsCorner m p) : volume (halfZ m p) = ENNReal.ofReal (1 / 2) := by
  obtain ⟨A, hA, hd, he⟩ := half_directly_congruent hp
  rw [← he, volume_affine_image, hd, volume_Q]; simp

theorem convex_halfZ {m p : Z3} (hp : IsCorner m p) : Convex ℝ (halfZ m p) := by
  obtain ⟨A, -, -, he⟩ := half_directly_congruent hp
  rw [← he]; exact convex_affine_image A _ convex_Q

theorem convex_sQ (s : Fin 3 → Bool) : Convex ℝ (sQ s) := by
  rw [← inner_eq_sQ]; exact convex_halfZ (zero_corner s)

/-! ### The truncated octahedron, the boxes, the grand cube -/

/-- **The truncated octahedron has volume `4`**, the sum of its eight halves `s · Q`. -/
theorem volume_TO : volume TO = ENNReal.ofReal 4 := by
  rw [TO_eq_iUnion, measure_iUnion₀ (fun s t hst => inter_null_of_convex (convex_sQ s) (convex_sQ t)
    (sQ_interior_disjoint hst)) (fun s => (convex_sQ s).nullMeasurableSet (μ := volume)), tsum_fintype]
  simp only [← inner_eq_sQ, volume_halfZ (zero_corner _)]
  exact sum8

/-- **Every truncated octahedron `p + TO` of the tiling has volume `4`.** -/
theorem volume_TOat (p : Z3) : volume (TOat p) = ENNReal.ofReal 4 := by
  have : TOat p = (fun x => -castZ p + x) ⁻¹' TO := by
    ext x; simp only [TOat, mem_ofPred_eq, mem_preimage]; rw [neg_add_eq_sub]
  rw [this, measure_preimage_add, volume_TO]

/-- **Corollary 1: each outer half `s − s·Q` is one eighth of the neighbouring truncated octahedron `s + TO`.** -/
theorem outer_one_eighth (s : Fin 3 → Bool) :
    8 * volume (halfZ (mS s) (vS s)) = volume (TOat (vS s)) := by
  rw [volume_halfZ (vS_corner s), volume_TOat, ← ENNReal.ofReal_ofNat, ← ENNReal.ofReal_mul (by norm_num)]
  norm_num

/-- **Every box of Proposition 3 (four cubes) has volume `4`.** -/
theorem volume_box (i j k : ℤ) : volume (box i j k) = ENNReal.ofReal 4 := by
  have : box i j k = Icc ![((2 * i + k : ℤ) : ℝ), ((2 * j + k : ℤ) : ℝ), (k : ℝ)]
      ![((2 * i + k + 2 : ℤ) : ℝ), ((2 * j + k + 2 : ℤ) : ℝ), ((k + 1 : ℤ) : ℝ)] := by
    ext x
    simp only [box, mem_ofPred_eq, mem_Icc, Pi.le_def]
    constructor
    · rintro ⟨a, b, c, d, e, f⟩
      exact ⟨fun l => by fin_cases l <;> simp <;> push_cast at a b c d e f ⊢ <;> linarith,
        fun l => by fin_cases l <;> simp <;> push_cast at a b c d e f ⊢ <;> linarith⟩
    · rintro ⟨h1, h2⟩
      have a1 := h1 0; have a2 := h1 1; have a3 := h1 2
      have b1 := h2 0; have b2 := h2 1; have b3 := h2 2
      simp at a1 a2 a3 b1 b2 b3
      refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> push_cast <;> linarith
  rw [this, Real.volume_Icc_pi, Fin.prod_univ_three]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two, Matrix.head_cons,
    Matrix.tail_cons]
  push_cast
  rw [← ENNReal.ofReal_mul (by norm_num), ← ENNReal.ofReal_mul (by norm_num)]
  congr 1; ring

/-- **The cube `[−1,1]³` has volume `8`** … -/
theorem volume_grandCube : volume {x : R3 | ∀ i, |x i| ≤ 1} = ENNReal.ofReal 8 := by
  have : {x : R3 | ∀ i, |x i| ≤ 1} = Icc (fun _ => -1) (fun _ => 1) := by
    ext x; simp only [mem_ofPred_eq, mem_Icc, Pi.le_def, abs_le]
    exact ⟨fun h => ⟨fun i => (h i).1, fun i => (h i).2⟩, fun h i => ⟨h.1 i, h.2 i⟩⟩
  rw [this, Real.volume_Icc_pi, Finset.prod_const, Finset.card_univ, Fintype.card_fin,
    ← ENNReal.ofReal_pow (by norm_num)]
  norm_num

theorem convex_grandHalf (k : Bool × (Fin 3 → Bool)) : Convex ℝ (grandHalf k) := by
  rcases k with ⟨_ | _, s⟩
  · exact convex_halfZ (zero_corner s)
  · exact convex_halfZ (vS_corner s)

/-- … **the sum of the volumes of its sixteen halves** (`16 × 1/2`). -/
theorem volume_grand_sum :
    volume {x : R3 | ∀ i, |x i| ≤ 1} = ∑ k, volume (grandHalf k) ∧
      ∀ k, volume (grandHalf k) = ENNReal.ofReal (1 / 2) := by
  have hk : ∀ k, volume (grandHalf k) = ENNReal.ofReal (1 / 2) := by
    rintro ⟨_ | _, s⟩
    · exact volume_halfZ (zero_corner s)
    · exact volume_halfZ (vS_corner s)
  refine ⟨?_, hk⟩
  rw [grandCube_eq_iUnion, measure_iUnion₀ (fun k l hkl => inter_null_of_convex (convex_grandHalf k)
    (convex_grandHalf l) (grand_interior_disjoint hkl)) (fun k => (convex_grandHalf k).nullMeasurableSet (μ := volume)),
    tsum_fintype]

/-! ### The tetrahedron's pieces -/

/-- The matrix with columns `a, b, c`. -/
def colM (a b c : R3) : Matrix (Fin 3) (Fin 3) ℝ := Matrix.of fun i j => ![a i, b i, c i] j

lemma colM_mulVec (a b c x : R3) : colM a b c *ᵥ x = x 0 • a + x 1 • b + x 2 • c := by
  funext i; simp [colM, Matrix.mulVec, dotProduct, Fin.sum_univ_three]; ring

lemma half1_eq_image (a b c : R3) :
    DictoHeptahedra.half1 0 a b c = (fun x => colM a b c *ᵥ x + 0) '' Q := by
  ext y
  simp only [DictoHeptahedra.half1, DictoHeptahedra.pt, add_zero, colM_mulVec, zero_add]
  constructor
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    exact ⟨![s, t, r], ⟨fun i => by fin_cases i <;> simp <;> constructor <;> assumption, by simpa using h4⟩,
      by simp⟩
  · rintro ⟨x, ⟨h, hs⟩, rfl⟩
    exact ⟨x 0, x 1, x 2, (h 0).1, (h 1).1, (h 2).1, hs, (h 0).2, (h 1).2, (h 2).2, rfl⟩

lemma half2_eq_image (a b c : R3) :
    DictoHeptahedra.half2 0 a b c = (fun x => colM a b c *ᵥ x + 0) '' Qc := by
  ext y
  simp only [DictoHeptahedra.half2, DictoHeptahedra.pt, add_zero, colM_mulVec, zero_add]
  constructor
  · rintro ⟨s, t, r, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    exact ⟨![s, t, r], ⟨fun i => by fin_cases i <;> simp <;> constructor <;> assumption, by simpa using h7⟩,
      by simp⟩
  · rintro ⟨x, ⟨h, hs⟩, rfl⟩
    exact ⟨x 0, x 1, x 2, (h 0).1, (h 0).2, (h 1).1, (h 1).2, (h 2).1, (h 2).2, hs, rfl⟩

lemma volume_Qc : volume Qc = ENNReal.ofReal (1 / 2) := by
  rw [Qc_eq_image, volume_affine_image, volume_Q]; simp [Matrix.det_neg]

lemma det_colM (i : Fin 4) :
    |(colM (dR (others i 0)) (dR (others i 1)) (dR (others i 2))).det| = 4 := by
  fin_cases i <;> simp [colM, Matrix.det_fin_three, dR, castZ, d, others] <;> norm_num

/-- **Every T piece has volume `2`.** -/
theorem volume_tHalf (i : Fin 4) (b : Bool) : volume (tHalf i b) = ENNReal.ofReal 2 := by
  cases b
  · simp only [tHalf, Bool.false_eq_true, if_false]
    rw [half1_eq_image, volume_affine_image, det_colM, volume_Q, ← ENNReal.ofReal_mul (by norm_num)]
    norm_num
  · simp only [tHalf, if_true]
    rw [half2_eq_image, volume_affine_image, det_colM, volume_Qc, ← ENNReal.ofReal_mul (by norm_num)]
    norm_num

theorem convex_tHalf (i : Fin 4) (b : Bool) : Convex ℝ (tHalf i b) := by
  cases b
  · simp only [tHalf, Bool.false_eq_true, if_false]; rw [half1_eq_image]; exact convex_affine_image _ _ convex_Q
  · simp only [tHalf, if_true]; rw [half2_eq_image]; exact convex_affine_image _ _ convex_Qc

/-- **`R4` has volume `4`, the covolume `[ℤ³ : B]` of `B`.** -/
theorem volume_R4 : volume R4 = ENNReal.ofReal 4 ∧ (B.index : ℝ) = 4 := by
  refine ⟨?_, by rw [index_B]; norm_num⟩
  have h := measure_union_add_inter₀ (μ := volume) (tHalf 3 false)
    ((convex_tHalf 3 true).nullMeasurableSet (μ := volume))
  rw [← R4_eq_union, inter_null_of_convex (convex_tHalf 3 false) (convex_tHalf 3 true)
    (tHalf_interior_disjoint (by decide)), add_zero, volume_tHalf, volume_tHalf,
    ← ENNReal.ofReal_add (by norm_num) (by norm_num)] at h
  rw [h]; norm_num

/-- **The rhombic dodecahedron has volume `16`, the sum of its eight halves (`8 × 2`).** -/
theorem volume_RD : volume RD = ENNReal.ofReal 16 := by
  have e : RD = ⋃ p : Fin 4 × Bool, tHalf p.1 p.2 := by rw [RD_eq_iUnion, Set.iUnion_prod']
  rw [e, measure_iUnion₀ (fun p q hpq => inter_null_of_convex (convex_tHalf p.1 p.2) (convex_tHalf q.1 q.2)
    (tHalf_interior_disjoint hpq)) (fun p => (convex_tHalf p.1 p.2).nullMeasurableSet (μ := volume)), tsum_fintype]
  simp only [volume_tHalf]
  rw [Finset.sum_const, Finset.card_univ, Fintype.card_prod, Fintype.card_fin, Fintype.card_bool, nsmul_eq_mul,
    ← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul (by norm_num)]
  norm_num

/-! ### Proposition 3 and Corollary 1: the halves of the boxes, and the two boxes of the grand cube -/

/-- **Each of the eight halves of every box is a half of the TO tiling**: a half of the unit cube at
`boxCube n + shift` taken at its corner `boxCorner n + shift`, which lies in `B`. -/
theorem box_halves_TO (i j k : ℤ) (n : Fin 8) :
    IsCorner (boxCube n + boxShift i j k) (boxCorner n + boxShift i j k) ∧
      boxCorner n + boxShift i j k ∈ B := by
  refine ⟨fun l => ?_, add_mem_B (boxCorner_mem_B n) (boxShift_mem_B i j k)⟩
  rcases boxCorner_isCorner n l with h | h
  · left; simp [h]
  · right; simp [h]; ring

/-- **Corollary 1: the lower half `[−1,1]² × [−1,0]` of the grand cube is the box at `(0, 0, −1)`.** -/
theorem box_lower : box 0 0 (-1) = {x : R3 | |x 0| ≤ 1 ∧ |x 1| ≤ 1 ∧ -1 ≤ x 2 ∧ x 2 ≤ 0} := by
  ext x
  simp only [box, mem_ofPred_eq, abs_le]
  push_cast
  constructor
  · rintro ⟨a, b, c, e, f, g⟩; refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_, ?_⟩ <;> linarith
  · rintro ⟨⟨a, b⟩, ⟨c, e⟩, f, g⟩; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> linarith

/-- **The upper half `[−1,1]² × [0,1]` of the grand cube is no box of Proposition 3** (in the layer `k = 0`
the boxes start at even `x₀`). -/
theorem box_ne_upper (i j k : ℤ) :
    box i j k ≠ {x : R3 | |x 0| ≤ 1 ∧ |x 1| ≤ 1 ∧ 0 ≤ x 2 ∧ x 2 ≤ 1} := by
  intro h
  have hp : (![-1, 0, 1 / 2] : R3) ∈ box i j k := by rw [h]; norm_num
  have hq : (![1, 0, 1 / 2] : R3) ∈ box i j k := by rw [h]; norm_num
  obtain ⟨a1, -, -, -, a5, a6⟩ := hp
  obtain ⟨-, b2, -, -, -, -⟩ := hq
  norm_num at a1 a5 a6 b2
  have e1 : ((2 * i + k : ℤ) : ℝ) < 0 := by push_cast; linarith
  have e2 : ((k : ℤ) : ℝ) < 1 := by linarith
  have e3 : ((-1 : ℤ) : ℝ) < k := by push_cast; linarith
  have e4 : ((0 : ℤ) : ℝ) < ((2 * i + k + 2 : ℤ) : ℝ) := by push_cast; linarith
  have f1 : 2 * i + k < 0 := by exact_mod_cast e1
  have f2 : k < 1 := by exact_mod_cast e2
  have f3 : -1 < k := by exact_mod_cast e3
  have f4 : 0 < 2 * i + k + 2 := by exact_mod_cast e4
  omega

end HeptahedraLadder
