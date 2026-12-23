module

public import GoldbergRevisited.Statement

@[expose] public section

/-!
# 8-VI, the gabled rhombohedron: every member fills space

In coordinates `(u, v, w)` of the lattice of the cell (`x = A (u, v, w)`, `A` any invertible linear map) the piece
`gableFam e1 e2` is `0 ≤ u, v ≤ 1`, `-e2 T(v) ≤ w ≤ 1 + e1 T(u)`, `T` the tent of period 1 and height 1
(`gableFam_eq`). The proof follows the structure of the tiling and lists no neighbours:

* the translates by `A (i, j, 0)` fill the grooved slab `-e2 T(v) ≤ w ≤ 1 + e1 T(u)` (`gf_S_tile`: the floor of `(u, v)`);
* the half-turn `gfH1` about the middle line of a top strip (through `A (1/4, 0, 1 + e1/2)`, along `A (0, 1, 0)`) maps
  `(u, w)` to `(1/2 - u, 2 + e1 - w)`, so it exchanges the two sides of the top surface; the half-turn `gfH2` about the
  middle line of a bottom strip (through `A (0, 1/4, -e2/2)`, along `A (1, 0, 0)`) maps `(v, w)` to `(1/2 - v, -e2 - w)`
  and exchanges the two sides of the bottom surface. Both are isometries for every `A` (reflections in a line);
* `gfRho = gfH1 * gfH2` raises `w` by `2 + e1 + e2`; the slabs are the images of the slab under `gfRho ^ k` and
  `gfRho ^ k * gfH1`. A point is placed by an integer ceiling along `w` and then by the side of the two surfaces it
  lies on (`gf_cover`); two slabs with a common interior point are the same slab (`gf_slab_unique`); a bounded set has
  bounded `w`, so it meets finitely many slabs, and finitely many pieces of each (`gf_locfin`).

The one member `Octahedra.gable` of the face data is the member `e1 = e2 = 1/3` in the 60-degree rhombohedron
(`gfGable_eq_image`, `gfGable_fillsSpace`).
-/

namespace GoldbergRevisited

open Set

/-- the tent of period 1 and height 1: `T(u) = min (2u) (2 - 2u)` on `[0, 1]` -/
noncomputable def gfTent (u : ℝ) : ℝ := min (2 * Int.fract u) (2 - 2 * Int.fract u)

theorem gfTent_nonneg (u : ℝ) : 0 ≤ gfTent u := by
  have h0 := Int.fract_nonneg u
  have h1 := (Int.fract_lt_one u).le
  exact le_min (by linarith) (by linarith)

theorem gfTent_le_one (u : ℝ) : gfTent u ≤ 1 := by
  unfold gfTent
  rcases le_total (Int.fract u) (1 / 2) with h | h
  · exact (min_le_left _ _).trans (by linarith)
  · exact (min_le_right _ _).trans (by linarith)

theorem gfTent_int_add (n : ℤ) (u : ℝ) : gfTent (n + u) = gfTent u := by simp [gfTent]

theorem gfTent_sub_int (u : ℝ) (n : ℤ) : gfTent (u - n) = gfTent u := by simp [gfTent]

theorem gfTent_half_sub (u : ℝ) : gfTent (1 / 2 - u) = 1 - gfTent u := by
  unfold gfTent
  have h0 := Int.fract_nonneg u
  have h1 := Int.fract_lt_one u
  have hf := Int.floor_add_fract u
  rcases le_or_gt (Int.fract u) (1 / 2) with h | h
  · have hf : Int.fract (1 / 2 - u) = 1 / 2 - Int.fract u := by
      rw [Int.fract_eq_iff]
      refine ⟨by linarith, by linarith, -⌊u⌋, ?_⟩
      push_cast; linarith
    rw [hf, min_eq_left (by linarith), min_eq_left (by linarith)]; ring
  · have hf : Int.fract (1 / 2 - u) = 3 / 2 - Int.fract u := by
      rw [Int.fract_eq_iff]
      refine ⟨by linarith, by linarith, -⌊u⌋ - 1, ?_⟩
      push_cast; linarith
    rw [hf, min_eq_right (by linarith), min_eq_right (by linarith)]; ring

theorem gfTent_of_mem {u : ℝ} (h0 : 0 ≤ u) (h1 : u ≤ 1) : gfTent u = min (2 * u) (2 - 2 * u) := by
  rcases h1.lt_or_eq with h | h
  · rw [gfTent, Int.fract_eq_self.2 ⟨h0, h⟩]
  · subst h; norm_num [gfTent]

/-- the grooved slab in lattice coordinates -/
def gfInS (e1 e2 : ℝ) (y : Space) : Prop :=
  -(e2 * gfTent (y 1)) ≤ y 2 ∧ y 2 ≤ 1 + e1 * gfTent (y 0)

/-- the piece in lattice coordinates -/
def gfInQ (e1 e2 : ℝ) (y : Space) : Prop :=
  0 ≤ y 0 ∧ y 0 ≤ 1 ∧ 0 ≤ y 1 ∧ y 1 ≤ 1 ∧ gfInS e1 e2 y

/-- the piece by its eight face planes -/
def gfInK (e1 e2 : ℝ) (y : Space) : Prop :=
  0 ≤ y 0 ∧ y 0 ≤ 1 ∧ 0 ≤ y 1 ∧ y 1 ≤ 1 ∧ y 2 ≤ 1 + 2 * e1 * y 0 ∧ y 2 ≤ 1 + 2 * e1 * (1 - y 0) ∧
    -(2 * e2 * y 1) ≤ y 2 ∧ -(2 * e2 * (1 - y 1)) ≤ y 2

theorem gfInQ_iff_inK {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) (y : Space) : gfInQ e1 e2 y ↔ gfInK e1 e2 y := by
  constructor
  · rintro ⟨a, b, c, d, hB, hT⟩
    rw [gfTent_of_mem a b] at hT
    rw [gfTent_of_mem c d] at hB
    have t1 := mul_le_mul_of_nonneg_left (min_le_left (2 * y 0) (2 - 2 * y 0)) he1
    have t2 := mul_le_mul_of_nonneg_left (min_le_right (2 * y 0) (2 - 2 * y 0)) he1
    have b1 := mul_le_mul_of_nonneg_left (min_le_left (2 * y 1) (2 - 2 * y 1)) he2
    have b2 := mul_le_mul_of_nonneg_left (min_le_right (2 * y 1) (2 - 2 * y 1)) he2
    exact ⟨a, b, c, d, by linarith, by linarith, by linarith, by linarith⟩
  · rintro ⟨a, b, c, d, t1, t2, b1, b2⟩
    refine ⟨a, b, c, d, ?_, ?_⟩
    · rw [gfTent_of_mem c d]
      rcases le_total (2 * y 1) (2 - 2 * y 1) with h | h
      · rw [min_eq_left h]; linarith
      · rw [min_eq_right h]; linarith
    · rw [gfTent_of_mem a b]
      rcases le_total (2 * y 0) (2 - 2 * y 0) with h | h
      · rw [min_eq_left h]; linarith
      · rw [min_eq_right h]; linarith

theorem gfInK_convex (e1 e2 : ℝ) : Convex ℝ {y : Space | gfInK e1 e2 y} := by
  rintro x ⟨x1, x2, x3, x4, x5, x6, x7, x8⟩ y ⟨y1, y2, y3, y4, y5, y6, y7, y8⟩ a b ha hb hab
  simp only [mem_ofPred_eq, gfInK, PiLp.add_apply, PiLp.smul_apply, smul_eq_mul]
  have hb' : b = 1 - a := by linarith
  subst hb'
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · nlinarith [mul_nonneg ha x1, mul_nonneg hb y1]
  · nlinarith [mul_le_mul_of_nonneg_left x2 ha, mul_le_mul_of_nonneg_left y2 hb]
  · nlinarith [mul_nonneg ha x3, mul_nonneg hb y3]
  · nlinarith [mul_le_mul_of_nonneg_left x4 ha, mul_le_mul_of_nonneg_left y4 hb]
  · nlinarith [mul_le_mul_of_nonneg_left x5 ha, mul_le_mul_of_nonneg_left y5 hb]
  · nlinarith [mul_le_mul_of_nonneg_left x6 ha, mul_le_mul_of_nonneg_left y6 hb]
  · nlinarith [mul_le_mul_of_nonneg_left x7 ha, mul_le_mul_of_nonneg_left y7 hb]
  · nlinarith [mul_le_mul_of_nonneg_left x8 ha, mul_le_mul_of_nonneg_left y8 hb]

/-- a point of the segment between two points of a convex set -/
theorem gf_seg {H : Set Space} (hH : Convex ℝ H) {X Y : Space} (hX : X ∈ H) (hY : Y ∈ H) (t : ℝ) (h0 : 0 ≤ t)
    (h1 : t ≤ 1) (Z : Space) (h : ∀ i, Z i = (1 - t) * X i + t * Y i) : Z ∈ H := by
  have hZ : Z = (1 - t) • X + t • Y := by
    ext i; simp [h i]
  rw [hZ]; exact hH hX hY (by linarith) h0 (by ring)

theorem gf_pt (e1 e2 : ℝ) {p : Space}
    (hp : p ∈ ({!₂[0, 0, 0], !₂[1, 0, 0], !₂[0, 1, 0], !₂[1, 1, 0], !₂[0, 0, 1], !₂[1, 0, 1], !₂[0, 1, 1], !₂[1, 1, 1], !₂[1 / 2, 0, 1 + e1], !₂[1 / 2, 1, 1 + e1], !₂[0, 1 / 2, -e2], !₂[1, 1 / 2, -e2]} : Set Space)) :
    p ∈ Octahedra.gableFam e1 e2 :=
  subset_convexHull ℝ _ hp

/-- a point of the roof over `(u, v)` -/
theorem gf_top (e1 e2 : ℝ) (he1 : 0 ≤ e1) (u v : ℝ) (hu0 : 0 ≤ u) (hu1 : u ≤ 1) (hv0 : 0 ≤ v) (hv1 : v ≤ 1) :
    ∃ s, 1 ≤ s ∧ (1 + 2 * e1 * u ≤ s ∨ 1 + 2 * e1 * (1 - u) ≤ s) ∧ !₂[u, v, s] ∈ Octahedra.gableFam e1 e2 := by
  have hH : Convex ℝ (Octahedra.gableFam e1 e2) := convex_convexHull ℝ _
  rcases le_total u (1 / 2) with h | h
  · refine ⟨1 + 2 * e1 * u, by nlinarith, Or.inl le_rfl, ?_⟩
    have A0 : !₂[u, 0, 1 + 2 * e1 * u] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[0, 0, 1]) (by simp)) (gf_pt e1 e2 (p := !₂[1 / 2, 0, 1 + e1]) (by simp)) (2 * u)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    have A1 : !₂[u, 1, 1 + 2 * e1 * u] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[0, 1, 1]) (by simp)) (gf_pt e1 e2 (p := !₂[1 / 2, 1, 1 + e1]) (by simp)) (2 * u)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    exact gf_seg hH A0 A1 v hv0 hv1 _ (by intro i; fin_cases i <;> simp <;> ring)
  · refine ⟨1 + 2 * e1 * (1 - u), by nlinarith, Or.inr le_rfl, ?_⟩
    have A0 : !₂[u, 0, 1 + 2 * e1 * (1 - u)] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[1 / 2, 0, 1 + e1]) (by simp)) (gf_pt e1 e2 (p := !₂[1, 0, 1]) (by simp)) (2 * u - 1)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    have A1 : !₂[u, 1, 1 + 2 * e1 * (1 - u)] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[1 / 2, 1, 1 + e1]) (by simp)) (gf_pt e1 e2 (p := !₂[1, 1, 1]) (by simp)) (2 * u - 1)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    exact gf_seg hH A0 A1 v hv0 hv1 _ (by intro i; fin_cases i <;> simp <;> ring)

/-- a point of the floor under `(u, v)` -/
theorem gf_bot (e1 e2 : ℝ) (he2 : 0 ≤ e2) (u v : ℝ) (hu0 : 0 ≤ u) (hu1 : u ≤ 1) (hv0 : 0 ≤ v) (hv1 : v ≤ 1) :
    ∃ r, r ≤ 0 ∧ (r ≤ -(2 * e2 * v) ∨ r ≤ -(2 * e2 * (1 - v))) ∧ !₂[u, v, r] ∈ Octahedra.gableFam e1 e2 := by
  have hH : Convex ℝ (Octahedra.gableFam e1 e2) := convex_convexHull ℝ _
  rcases le_total v (1 / 2) with h | h
  · refine ⟨-(2 * e2 * v), by nlinarith, Or.inl le_rfl, ?_⟩
    have A0 : !₂[0, v, -(2 * e2 * v)] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[0, 0, 0]) (by simp)) (gf_pt e1 e2 (p := !₂[0, 1 / 2, -e2]) (by simp)) (2 * v)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    have A1 : !₂[1, v, -(2 * e2 * v)] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[1, 0, 0]) (by simp)) (gf_pt e1 e2 (p := !₂[1, 1 / 2, -e2]) (by simp)) (2 * v)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    exact gf_seg hH A0 A1 u hu0 hu1 _ (by intro i; fin_cases i <;> simp <;> ring)
  · refine ⟨-(2 * e2 * (1 - v)), by nlinarith, Or.inr le_rfl, ?_⟩
    have A0 : !₂[0, v, -(2 * e2 * (1 - v))] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[0, 1 / 2, -e2]) (by simp)) (gf_pt e1 e2 (p := !₂[0, 1, 0]) (by simp)) (2 * v - 1)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    have A1 : !₂[1, v, -(2 * e2 * (1 - v))] ∈ Octahedra.gableFam e1 e2 :=
      gf_seg hH (gf_pt e1 e2 (p := !₂[1, 1 / 2, -e2]) (by simp)) (gf_pt e1 e2 (p := !₂[1, 1, 0]) (by simp)) (2 * v - 1)
        (by linarith) (by linarith) _ (by intro i; fin_cases i <;> simp <;> ring)
    exact gf_seg hH A0 A1 u hu0 hu1 _ (by intro i; fin_cases i <;> simp <;> ring)

/-- the hull of the twelve corners is the solid cut out by the eight face planes -/
theorem gableFam_eq {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) :
    Octahedra.gableFam e1 e2 = {y : Space | gfInQ e1 e2 y} := by
  have hK : {y : Space | gfInQ e1 e2 y} = {y : Space | gfInK e1 e2 y} := by
    ext y; exact gfInQ_iff_inK he1 he2 y
  rw [hK]
  apply Subset.antisymm
  · refine convexHull_min ?_ (gfInK_convex e1 e2)
    intro p hp
    simp only [mem_insert_iff, mem_singleton_iff] at hp
    rcases hp with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      (simp only [mem_ofPred_eq, gfInK]; refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩) <;> norm_num <;> linarith
  · rintro y ⟨a, b, c, d, t1, t2, b1, b2⟩
    obtain ⟨s, hs1, hs, hsm⟩ := gf_top e1 e2 he1 (y 0) (y 1) a b c d
    obtain ⟨r, hr0, hr, hrm⟩ := gf_bot e1 e2 he2 (y 0) (y 1) a b c d
    have hys : y 2 ≤ s := by rcases hs with h | h <;> linarith
    have hyr : r ≤ y 2 := by rcases hr with h | h <;> linarith
    have hsr : 0 < s - r := by linarith
    have ht : (y 2 - r) / (s - r) * (s - r) = y 2 - r := div_mul_cancel₀ _ hsr.ne'
    refine gf_seg (convex_convexHull ℝ _) hrm hsm ((y 2 - r) / (s - r)) (div_nonneg (by linarith) hsr.le)
      ((div_le_one hsr).2 (by linarith)) y ?_
    intro i; fin_cases i
    · simp; ring
    · simp; ring
    · simp; linear_combination -ht

section Motions

variable (A : Space ≃L[ℝ] Space) (e1 e2 : ℝ)

theorem gf_memQ {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) (x : Space) :
    x ∈ A '' Octahedra.gableFam e1 e2 ↔ gfInQ e1 e2 (A.symm x) := by
  rw [gableFam_eq he1 he2]
  constructor
  · rintro ⟨y, hy, rfl⟩
    simpa using hy
  · intro h
    exact ⟨A.symm x, h, A.apply_symm_apply x⟩

/-- the translation by `A (i, j, 0)` -/
noncomputable def gfTr (i j : ℤ) : Space ≃ᵃⁱ[ℝ] Space :=
  AffineIsometryEquiv.constVAdd ℝ Space (A !₂[(i : ℝ), (j : ℝ), 0])

theorem gfTr_co (i j : ℤ) (x : Space) : A.symm (gfTr A i j x) = !₂[(i : ℝ), (j : ℝ), 0] + A.symm x := by
  simp [gfTr]

/-- the half-turn about the line through `m` along `d` -/
noncomputable def gfTurn (m d : Space) : Space ≃ᵃⁱ[ℝ] Space :=
  (AffineIsometryEquiv.constVAdd ℝ Space (-m)).trans
    (((Submodule.span ℝ {d}).reflection).toAffineIsometryEquiv.trans (AffineIsometryEquiv.constVAdd ℝ Space m))

theorem gfTurn_apply (m d x : Space) :
    gfTurn m d x = m + (Submodule.span ℝ {d}).reflection (-m + x) := by
  simp [gfTurn]

theorem gfTurn_invol (m d x : Space) : gfTurn m d (gfTurn m d x) = x := by
  simp [gfTurn_apply]

theorem gfTurn_co (m d x : Space) :
    ∃ r : ℝ, A.symm (gfTurn (A m) (A d) x) = (2 : ℝ) • m - A.symm x + r • d := by
  obtain ⟨r, hr⟩ : ∃ r : ℝ, (Submodule.span ℝ {A d}).reflection (-(A m) + x) = r • A d - (-(A m) + x) := by
    rw [Submodule.reflection_apply]
    obtain ⟨c, hc⟩ := Submodule.mem_span_singleton.1
      (Submodule.starProjection_apply_mem (Submodule.span ℝ {A d}) (-(A m) + x))
    exact ⟨2 * c, by rw [← hc]; module⟩
  refine ⟨r, ?_⟩
  rw [gfTurn_apply, hr]
  simp only [map_add, map_sub, map_neg, map_smul, ContinuousLinearEquiv.symm_apply_apply]
  module

/-- the half-turn about the middle line of a top strip -/
noncomputable def gfH1 : Space ≃ᵃⁱ[ℝ] Space := gfTurn (A !₂[1 / 4, 0, 1 + e1 / 2]) (A !₂[0, 1, 0])

/-- the half-turn about the middle line of a bottom strip -/
noncomputable def gfH2 : Space ≃ᵃⁱ[ℝ] Space := gfTurn (A !₂[0, 1 / 4, -(e2 / 2)]) (A !₂[1, 0, 0])

theorem gfH1_co0 (x : Space) : (A.symm (gfH1 A e1 x)) 0 = 1 / 2 - (A.symm x) 0 := by
  obtain ⟨r, hr⟩ := gfTurn_co A !₂[1 / 4, 0, 1 + e1 / 2] !₂[0, 1, 0] x
  rw [gfH1, hr]; simp; ring

theorem gfH1_co2 (x : Space) : (A.symm (gfH1 A e1 x)) 2 = 2 + e1 - (A.symm x) 2 := by
  obtain ⟨r, hr⟩ := gfTurn_co A !₂[1 / 4, 0, 1 + e1 / 2] !₂[0, 1, 0] x
  rw [gfH1, hr]; simp; ring

theorem gfH2_co1 (x : Space) : (A.symm (gfH2 A e2 x)) 1 = 1 / 2 - (A.symm x) 1 := by
  obtain ⟨r, hr⟩ := gfTurn_co A !₂[0, 1 / 4, -(e2 / 2)] !₂[1, 0, 0] x
  rw [gfH2, hr]; simp; ring

theorem gfH2_co2 (x : Space) : (A.symm (gfH2 A e2 x)) 2 = -e2 - (A.symm x) 2 := by
  obtain ⟨r, hr⟩ := gfTurn_co A !₂[0, 1 / 4, -(e2 / 2)] !₂[1, 0, 0] x
  rw [gfH2, hr]; simp; ring

theorem gfH1_invol (x : Space) : gfH1 A e1 (gfH1 A e1 x) = x := gfTurn_invol _ _ x

theorem gfH2_invol (x : Space) : gfH2 A e2 (gfH2 A e2 x) = x := gfTurn_invol _ _ x

/-- the screw that carries each slab onto the next slab but one -/
noncomputable def gfRho : Space ≃ᵃⁱ[ℝ] Space := gfH1 A e1 * gfH2 A e2

theorem gfRho_apply (x : Space) : gfRho A e1 e2 x = gfH1 A e1 (gfH2 A e2 x) := rfl

theorem gfRho_co2 (x : Space) : (A.symm (gfRho A e1 e2 x)) 2 = (A.symm x) 2 + (2 + e1 + e2) := by
  rw [gfRho_apply, gfH1_co2, gfH2_co2]; ring

theorem gfPow_co2 (k : ℤ) :
    ∀ x : Space, (A.symm ((gfRho A e1 e2 ^ k) x)) 2 = (A.symm x) 2 + k * (2 + e1 + e2) := by
  refine Int.induction_on k ?_ ?_ ?_
  · intro x; simp
  · intro n ih x
    rw [zpow_add_one, AffineIsometryEquiv.coe_mul, Function.comp_apply, ih, gfRho_co2]
    push_cast; ring
  · intro n ih x
    rw [zpow_sub_one, AffineIsometryEquiv.coe_mul, Function.comp_apply, ih]
    have h1 := gfRho_co2 A e1 e2 ((gfRho A e1 e2)⁻¹ x)
    have h2 : gfRho A e1 e2 ((gfRho A e1 e2)⁻¹ x) = x := by
      rw [AffineIsometryEquiv.coe_inv]; exact (gfRho A e1 e2).apply_symm_apply x
    rw [h2] at h1
    push_cast; linarith

/-- the motion of the slab `(k, ε)` -/
noncomputable def gfSlab (p : ℤ × Bool) : Space ≃ᵃⁱ[ℝ] Space :=
  gfRho A e1 e2 ^ p.1 * (if p.2 then gfH1 A e1 else 1)

theorem gfSlab_false (k : ℤ) (z : Space) : gfSlab A e1 e2 (k, false) z = (gfRho A e1 e2 ^ k) z := by
  simp [gfSlab]

theorem gfSlab_true (k : ℤ) (z : Space) :
    gfSlab A e1 e2 (k, true) z = (gfRho A e1 e2 ^ k) (gfH1 A e1 z) := by
  simp [gfSlab, AffineIsometryEquiv.coe_mul]

/-- the motions of the tiling: slab `(k, ε)`, translate `(i, j)` -/
noncomputable def gfMove (I : (ℤ × Bool) × (ℤ × ℤ)) : Space ≃ᵃⁱ[ℝ] Space :=
  gfSlab A e1 e2 I.1 * gfTr A I.2.1 I.2.2

theorem gfMove_apply (I : (ℤ × Bool) × (ℤ × ℤ)) (y : Space) :
    gfMove A e1 e2 I y = gfSlab A e1 e2 I.1 (gfTr A I.2.1 I.2.2 y) := rfl

/-- the height `w` over a slab runs from `-e2` to `1 + e1` -/
theorem gfInS_range {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) {y : Space} (h : gfInS e1 e2 y) :
    -e2 ≤ y 2 ∧ y 2 ≤ 1 + e1 := by
  have t1 := mul_le_mul_of_nonneg_left (gfTent_le_one (y 0)) he1
  have t2 := mul_le_mul_of_nonneg_left (gfTent_le_one (y 1)) he2
  exact ⟨by linarith [h.1], by linarith [h.2]⟩

/-- (i) the translates of the piece fill the slab -/
theorem gf_S_tile {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) (z : Space) (hz : gfInS e1 e2 (A.symm z)) :
    ∃ (i j : ℤ) (y : Space), y ∈ A '' Octahedra.gableFam e1 e2 ∧ gfTr A i j y = z := by
  obtain ⟨i, hi⟩ : ∃ i : ℤ, i = ⌊(A.symm z) 0⌋ := ⟨_, rfl⟩
  obtain ⟨j, hj⟩ : ∃ j : ℤ, j = ⌊(A.symm z) 1⌋ := ⟨_, rfl⟩
  have fi1 : (i : ℝ) ≤ (A.symm z) 0 := by rw [hi]; exact Int.floor_le _
  have fi2 : (A.symm z) 0 < i + 1 := by rw [hi]; exact Int.lt_floor_add_one _
  have fj1 : (j : ℝ) ≤ (A.symm z) 1 := by rw [hj]; exact Int.floor_le _
  have fj2 : (A.symm z) 1 < j + 1 := by rw [hj]; exact Int.lt_floor_add_one _
  obtain ⟨y, hy⟩ : ∃ y, gfTr A i j y = z := ⟨(gfTr A i j).symm z, AffineIsometryEquiv.apply_symm_apply _ z⟩
  refine ⟨i, j, y, ?_, hy⟩
  have h := gfTr_co A i j y
  rw [hy] at h
  have h0 : (A.symm z) 0 = i + (A.symm y) 0 := by rw [h]; simp
  have h1 : (A.symm z) 1 = j + (A.symm y) 1 := by rw [h]; simp
  have h2 : (A.symm z) 2 = (A.symm y) 2 := by rw [h]; simp
  obtain ⟨hz1, hz2⟩ := hz
  rw [h1, h2, gfTent_int_add] at hz1
  rw [h0, h2, gfTent_int_add] at hz2
  rw [gf_memQ A he1 he2]
  exact ⟨by linarith, by linarith, by linarith, by linarith, hz1, hz2⟩

/-- (ii) the half-turn about the middle line of a top strip exchanges the two sides of the top surface -/
theorem gfH1_top (x : Space) :
    (A.symm (gfH1 A e1 x)) 2 ≤ 1 + e1 * gfTent ((A.symm (gfH1 A e1 x)) 0) ↔
      1 + e1 * gfTent ((A.symm x) 0) ≤ (A.symm x) 2 := by
  rw [gfH1_co0, gfH1_co2, gfTent_half_sub]
  constructor <;> intro h <;> nlinarith

/-- the half-turn about the middle line of a bottom strip exchanges the two sides of the bottom surface -/
theorem gfH2_bot (x : Space) :
    -(e2 * gfTent ((A.symm (gfH2 A e2 x)) 1)) ≤ (A.symm (gfH2 A e2 x)) 2 ↔
      (A.symm x) 2 ≤ -(e2 * gfTent ((A.symm x) 1)) := by
  rw [gfH2_co1, gfH2_co2, gfTent_half_sub]
  constructor <;> intro h <;> nlinarith

/-- **cover**: every point lies in a copy -/
theorem gf_cover {e1 e2 : ℝ} (he1 : 0 < e1) (he2 : 0 < e2) (x : Space) :
    ∃ I, x ∈ gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2) := by
  have hd : 0 < 2 + e1 + e2 := by linarith
  have fin : ∀ (p : ℤ × Bool) (z : Space), gfInS e1 e2 (A.symm z) → gfSlab A e1 e2 p z = x →
      ∃ I, x ∈ gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2) := by
    intro p z hz hpz
    obtain ⟨i, j, y, hy, hyz⟩ := gf_S_tile A he1.le he2.le z hz
    refine ⟨(p, (i, j)), y, hy, ?_⟩
    rw [gfMove_apply, hyz, hpz]
  obtain ⟨k, hk⟩ : ∃ k : ℤ, k = ⌈((A.symm x) 2 - (1 + e1)) / (2 + e1 + e2)⌉ := ⟨_, rfl⟩
  have hk1 : ((A.symm x) 2 - (1 + e1)) / (2 + e1 + e2) ≤ k := by rw [hk]; exact Int.le_ceil _
  have hk2 : (k : ℝ) < ((A.symm x) 2 - (1 + e1)) / (2 + e1 + e2) + 1 := by rw [hk]; exact Int.ceil_lt_add_one _
  obtain ⟨x', hx'⟩ : ∃ x', (gfRho A e1 e2 ^ k) x' = x := ⟨(gfRho A e1 e2 ^ k).symm x, AffineIsometryEquiv.apply_symm_apply _ x⟩
  have hW := gfPow_co2 A e1 e2 k x'
  rw [hx'] at hW
  have hw1 : (A.symm x') 2 ≤ 1 + e1 := by
    have := (div_le_iff₀ hd).1 hk1
    linarith
  have hw2 : -1 - e2 < (A.symm x') 2 := by
    have h3 : (k : ℝ) - 1 < ((A.symm x) 2 - (1 + e1)) / (2 + e1 + e2) := by linarith
    have := (lt_div_iff₀ hd).1 h3
    nlinarith
  by_cases hT : (A.symm x') 2 ≤ 1 + e1 * gfTent ((A.symm x') 0)
  · by_cases hB : -(e2 * gfTent ((A.symm x') 1)) ≤ (A.symm x') 2
    · exact fin (k, false) x' ⟨hB, hT⟩ (by rw [gfSlab_false, hx'])
    · rw [not_le] at hB
      refine fin (k - 1, true) (gfH2 A e2 x') ⟨(gfH2_bot A e2 x').2 hB.le, ?_⟩ ?_
      · rw [gfH2_co2]
        nlinarith [mul_nonneg he1.le (gfTent_nonneg ((A.symm (gfH2 A e2 x')) 0))]
      · have hpow : gfRho A e1 e2 ^ k = gfRho A e1 e2 ^ (k - 1) * gfRho A e1 e2 := by
          rw [← zpow_add_one, sub_add_cancel]
        rw [gfSlab_true, ← hx', hpow, AffineIsometryEquiv.coe_mul, Function.comp_apply, gfRho_apply]
  · rw [not_le] at hT
    refine fin (k, true) (gfH1 A e1 x') ⟨?_, (gfH1_top A e1 x').2 hT.le⟩ ?_
    · rw [gfH1_co2]
      nlinarith [mul_nonneg he2.le (gfTent_nonneg ((A.symm (gfH1 A e1 x')) 1))]
    · rw [gfSlab_true, gfH1_invol, hx']

/-- a small step from an interior point in any direction stays in the set -/
theorem gf_dir {P : Set Space} {x : Space} (hx : x ∈ interior P) (d : Space) : ∃ t : ℝ, 0 < t ∧ x + t • d ∈ P := by
  have hc : ContinuousAt (fun t : ℝ => x + t • d) 0 :=
    (continuous_const.add (continuous_id.smul continuous_const)).continuousAt
  have h0 : (fun t : ℝ => x + t • d) 0 ∈ interior P := by simpa using hx
  have h1 : ∀ᶠ t in nhds (0 : ℝ), x + t • d ∈ interior P := hc.preimage_mem_nhds (isOpen_interior.mem_nhds h0)
  have h2 : ∀ᶠ t in nhdsWithin (0 : ℝ) (Set.Ioi 0), x + t • d ∈ interior P := h1.filter_mono nhdsWithin_le_nhds
  obtain ⟨t, ht, htp⟩ := (h2.and self_mem_nhdsWithin).exists
  exact ⟨t, htp, interior_subset ht⟩

theorem gf_dir_co {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) {y : Space}
    (hy : y ∈ interior (A '' Octahedra.gableFam e1 e2)) (v : Space) :
    ∃ t : ℝ, 0 < t ∧ gfInQ e1 e2 (A.symm y + t • v) := by
  obtain ⟨t, ht, h⟩ := gf_dir hy (A v)
  rw [gf_memQ A he1 he2] at h
  refine ⟨t, ht, ?_⟩
  simpa using h

/-- the interior of the piece lies strictly inside its eight face planes -/
theorem gf_intQ {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) {y : Space}
    (hy : y ∈ interior (A '' Octahedra.gableFam e1 e2)) :
    0 < (A.symm y) 0 ∧ (A.symm y) 0 < 1 ∧ 0 < (A.symm y) 1 ∧ (A.symm y) 1 < 1 ∧
      -(e2 * gfTent ((A.symm y) 1)) < (A.symm y) 2 ∧ (A.symm y) 2 < 1 + e1 * gfTent ((A.symm y) 0) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · obtain ⟨t, ht, h, -⟩ := gf_dir_co A he1 he2 hy !₂[-1, 0, 0]
    have e : (A.symm y + t • (!₂[-1, 0, 0] : Space)) 0 = (A.symm y) 0 - t := by simp; ring
    rw [e] at h; linarith
  · obtain ⟨t, ht, -, h, -⟩ := gf_dir_co A he1 he2 hy !₂[1, 0, 0]
    have e : (A.symm y + t • (!₂[1, 0, 0] : Space)) 0 = (A.symm y) 0 + t := by simp
    rw [e] at h; linarith
  · obtain ⟨t, ht, -, -, h, -⟩ := gf_dir_co A he1 he2 hy !₂[0, -1, 0]
    have e : (A.symm y + t • (!₂[0, -1, 0] : Space)) 1 = (A.symm y) 1 - t := by simp; ring
    rw [e] at h; linarith
  · obtain ⟨t, ht, -, -, -, h, -⟩ := gf_dir_co A he1 he2 hy !₂[0, 1, 0]
    have e : (A.symm y + t • (!₂[0, 1, 0] : Space)) 1 = (A.symm y) 1 + t := by simp
    rw [e] at h; linarith
  · obtain ⟨t, ht, -, -, -, -, h, -⟩ := gf_dir_co A he1 he2 hy !₂[0, 0, -1]
    have e1' : (A.symm y + t • (!₂[0, 0, -1] : Space)) 1 = (A.symm y) 1 := by simp
    have e2' : (A.symm y + t • (!₂[0, 0, -1] : Space)) 2 = (A.symm y) 2 - t := by simp; ring
    rw [e1', e2'] at h; linarith
  · obtain ⟨t, ht, -, -, -, -, -, h⟩ := gf_dir_co A he1 he2 hy !₂[0, 0, 1]
    have e0' : (A.symm y + t • (!₂[0, 0, 1] : Space)) 0 = (A.symm y) 0 := by simp
    have e2' : (A.symm y + t • (!₂[0, 0, 1] : Space)) 2 = (A.symm y) 2 + t := by simp
    rw [e0', e2'] at h; linarith

/-- the open slab in lattice coordinates -/
def gfInSs (e1 e2 : ℝ) (y : Space) : Prop :=
  -(e2 * gfTent (y 1)) < y 2 ∧ y 2 < 1 + e1 * gfTent (y 0)

theorem gfInSs_range {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) {y : Space} (h : gfInSs e1 e2 y) :
    -e2 < y 2 ∧ y 2 < 1 + e1 := by
  have t1 := mul_le_mul_of_nonneg_left (gfTent_le_one (y 0)) he1
  have t2 := mul_le_mul_of_nonneg_left (gfTent_le_one (y 1)) he2
  exact ⟨by linarith [h.1], by linarith [h.2]⟩

theorem gf_int1 {d : ℝ} (hd : 0 < d) (k k' : ℤ) (a b : ℝ) (h : a + k * d = b + k' * d) (h1 : a - b < d)
    (h2 : b - a < d) : k = k' := by
  have hm : ((k' - k : ℤ) : ℝ) * d = a - b := by push_cast; linarith
  have m1 : ((k' - k : ℤ) : ℝ) < 1 := by
    by_contra hh; rw [not_lt] at hh
    have := mul_le_mul_of_nonneg_right hh hd.le
    linarith
  have m2 : (-1 : ℝ) < ((k' - k : ℤ) : ℝ) := by
    by_contra hh; rw [not_lt] at hh
    have := mul_le_mul_of_nonneg_right hh hd.le
    linarith
  have m1' : k' - k < 1 := by exact_mod_cast m1
  have m2' : -1 < k' - k := by exact_mod_cast m2
  omega

theorem gf_int2 {d : ℝ} (hd : 0 < d) (k k' : ℤ) (a b : ℝ) (h : a + k * d = b + k' * d) (h1 : -d < b - a)
    (h2 : b - a < 2 * d) : k = k' ∨ k = k' + 1 := by
  have hm : ((k - k' : ℤ) : ℝ) * d = b - a := by push_cast; linarith
  have m1 : ((k - k' : ℤ) : ℝ) < 2 := by
    by_contra hh; rw [not_lt] at hh
    have := mul_le_mul_of_nonneg_right hh hd.le
    linarith
  have m2 : (-1 : ℝ) < ((k - k' : ℤ) : ℝ) := by
    by_contra hh; rw [not_lt] at hh
    have := mul_le_mul_of_nonneg_right hh hd.le
    linarith
  have m1' : k - k' < 2 := by exact_mod_cast m1
  have m2' : -1 < k - k' := by exact_mod_cast m2
  omega

/-- a slab and an overturned slab have no common interior point -/
theorem gf_slab_ft {e1 e2 : ℝ} (he1 : 0 < e1) (he2 : 0 < e2) (k k' : ℤ) (z z' : Space)
    (hz : gfInSs e1 e2 (A.symm z)) (hz' : gfInSs e1 e2 (A.symm z'))
    (h : (gfRho A e1 e2 ^ k) z = (gfRho A e1 e2 ^ k') (gfH1 A e1 z')) : False := by
  have hd : 0 < 2 + e1 + e2 := by linarith
  have r := gfInSs_range he1.le he2.le hz
  have r' := gfInSs_range he1.le he2.le hz'
  have hW : (A.symm z) 2 + k * (2 + e1 + e2) = (2 + e1 - (A.symm z') 2) + k' * (2 + e1 + e2) := by
    rw [← gfPow_co2, h, gfPow_co2, gfH1_co2]
  rcases gf_int2 hd k k' _ _ hW (by linarith [r.1, r.2, r'.1, r'.2]) (by linarith [r.1, r.2, r'.1, r'.2]) with hk | hk
  · subst hk
    have hzz : z = gfH1 A e1 z' := (gfRho A e1 e2 ^ k).injective h
    have h2 := hz.2
    rw [hzz, gfH1_co2, gfH1_co0, gfTent_half_sub] at h2
    nlinarith [hz'.2]
  · subst hk
    rw [zpow_add_one, AffineIsometryEquiv.coe_mul, Function.comp_apply] at h
    have h3 : gfRho A e1 e2 z = gfH1 A e1 z' := (gfRho A e1 e2 ^ k').injective h
    rw [gfRho_apply] at h3
    have hzz : gfH2 A e2 z = z' := (gfH1 A e1).injective h3
    have h1 := hz'.1
    rw [← hzz, gfH2_co2, gfH2_co1, gfTent_half_sub] at h1
    nlinarith [hz.1]

/-- two slabs with a common interior point are the same slab -/
theorem gf_slab_unique {e1 e2 : ℝ} (he1 : 0 < e1) (he2 : 0 < e2) (p q : ℤ × Bool) (z z' : Space)
    (hz : gfInSs e1 e2 (A.symm z)) (hz' : gfInSs e1 e2 (A.symm z'))
    (h : gfSlab A e1 e2 p z = gfSlab A e1 e2 q z') : p = q := by
  have hd : 0 < 2 + e1 + e2 := by linarith
  have r := gfInSs_range he1.le he2.le hz
  have r' := gfInSs_range he1.le he2.le hz'
  obtain ⟨k, ε⟩ := p
  obtain ⟨k', ε'⟩ := q
  cases ε <;> cases ε'
  · rw [gfSlab_false, gfSlab_false] at h
    have hW : (A.symm z) 2 + k * (2 + e1 + e2) = (A.symm z') 2 + k' * (2 + e1 + e2) := by
      rw [← gfPow_co2, h, gfPow_co2]
    rw [gf_int1 hd k k' _ _ hW (by linarith [r.1, r.2, r'.1, r'.2]) (by linarith [r.1, r.2, r'.1, r'.2])]
  · rw [gfSlab_false, gfSlab_true] at h
    exact (gf_slab_ft A he1 he2 k k' z z' hz hz' h).elim
  · rw [gfSlab_true, gfSlab_false] at h
    exact (gf_slab_ft A he1 he2 k' k z' z hz' hz h.symm).elim
  · rw [gfSlab_true, gfSlab_true] at h
    have hW : (2 + e1 - (A.symm z) 2) + k * (2 + e1 + e2) = (2 + e1 - (A.symm z') 2) + k' * (2 + e1 + e2) := by
      rw [← gfH1_co2, ← gfH1_co2, ← gfPow_co2, h, gfPow_co2]
    rw [gf_int1 hd k k' _ _ hW (by linarith [r.1, r.2, r'.1, r'.2]) (by linarith [r.1, r.2, r'.1, r'.2])]

/-- an interior point of a copy, seen in its slab -/
theorem gf_int_copy {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) (I : (ℤ × Bool) × (ℤ × ℤ)) (x : Space)
    (hx : x ∈ interior (gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2))) :
    ∃ z : Space, gfInSs e1 e2 (A.symm z) ∧ ⌊(A.symm z) 0⌋ = I.2.1 ∧ ⌊(A.symm z) 1⌋ = I.2.2 ∧
      gfSlab A e1 e2 I.1 z = x := by
  have hI : interior (gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2)) =
      gfMove A e1 e2 I '' interior (A '' Octahedra.gableFam e1 e2) :=
    ((gfMove A e1 e2 I).toHomeomorph.image_interior _).symm
  rw [hI] at hx
  obtain ⟨y, hy, hyx⟩ := hx
  obtain ⟨a, b, c, d, hB, hT⟩ := gf_intQ A he1 he2 hy
  have h := gfTr_co A I.2.1 I.2.2 y
  have h0 : (A.symm (gfTr A I.2.1 I.2.2 y)) 0 = I.2.1 + (A.symm y) 0 := by rw [h]; simp
  have h1 : (A.symm (gfTr A I.2.1 I.2.2 y)) 1 = I.2.2 + (A.symm y) 1 := by rw [h]; simp
  have h2 : (A.symm (gfTr A I.2.1 I.2.2 y)) 2 = (A.symm y) 2 := by rw [h]; simp
  refine ⟨gfTr A I.2.1 I.2.2 y, ⟨?_, ?_⟩, ?_, ?_, hyx⟩
  · rw [h1, h2, gfTent_int_add]; exact hB
  · rw [h0, h2, gfTent_int_add]; exact hT
  · rw [h0, Int.floor_eq_iff]; constructor <;> linarith
  · rw [h1, Int.floor_eq_iff]; constructor <;> linarith

/-- **disjoint interiors** -/
theorem gf_disjoint {e1 e2 : ℝ} (he1 : 0 < e1) (he2 : 0 < e2) :
    Pairwise fun I J => Disjoint (interior (gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2)))
      (interior (gfMove A e1 e2 J '' (A '' Octahedra.gableFam e1 e2))) := by
  intro I J hIJ
  rw [Set.disjoint_left]
  intro x hxI hxJ
  apply hIJ
  obtain ⟨z, hz, hi, hj, hzx⟩ := gf_int_copy A he1.le he2.le I x hxI
  obtain ⟨z', hz', hi', hj', hzx'⟩ := gf_int_copy A he1.le he2.le J x hxJ
  have hp : I.1 = J.1 := gf_slab_unique A he1 he2 I.1 J.1 z z' hz hz' (hzx.trans hzx'.symm)
  rw [← hp] at hzx'
  have hzz : z = z' := (gfSlab A e1 e2 I.1).injective (hzx.trans hzx'.symm)
  subst hzz
  exact Prod.ext hp (Prod.ext (hi.symm.trans hi') (hj.symm.trans hj'))

/-- a coordinate of `A.symm z` is bounded by the norm of `z` -/
theorem gf_co_le (z : Space) (i : Fin 3) : |(A.symm z) i| ≤ ‖(A.symm : Space →L[ℝ] Space)‖ * ‖z‖ := by
  have h1 := PiLp.norm_apply_le (A.symm z) i
  have h2 := (A.symm : Space →L[ℝ] Space).le_opNorm z
  rw [Real.norm_eq_abs] at h1
  exact h1.trans h2

/-- **locally finite** -/
theorem gf_locfin {e1 e2 : ℝ} (he1 : 0 < e1) (he2 : 0 < e2) (B : Set Space) (hB : Bornology.IsBounded B) :
    {I | (gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2) ∩ B).Nonempty}.Finite := by
  have hd : 0 < 2 + e1 + e2 := by linarith
  obtain ⟨R, hR⟩ := hB.exists_norm_le
  obtain ⟨C, hC⟩ : ∃ C : ℝ, C = ‖(A.symm : Space →L[ℝ] Space)‖ := ⟨_, rfl⟩
  have hC0 : 0 ≤ C := by rw [hC]; exact norm_nonneg _
  -- the slabs that meet `B`
  have hA : ∀ I, (gfMove A e1 e2 I '' (A '' Octahedra.gableFam e1 e2) ∩ B).Nonempty →
      I.1 ∈ (Set.Icc (-⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉) ⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉ ×ˢ
        (Set.univ : Set Bool)) := by
    rintro ⟨⟨k, ε⟩, i, j⟩ ⟨x, ⟨y, hy, hyx⟩, hxB⟩
    rw [gf_memQ A he1.le he2.le] at hy
    obtain ⟨a, b, c, d, hS⟩ := hy
    have hSz : gfInS e1 e2 (A.symm (gfTr A i j y)) := by
      have h := gfTr_co A i j y
      have h0 : (A.symm (gfTr A i j y)) 0 = i + (A.symm y) 0 := by rw [h]; simp
      have h1 : (A.symm (gfTr A i j y)) 1 = j + (A.symm y) 1 := by rw [h]; simp
      have h2 : (A.symm (gfTr A i j y)) 2 = (A.symm y) 2 := by rw [h]; simp
      refine ⟨?_, ?_⟩
      · rw [h1, h2, gfTent_int_add]; exact hS.1
      · rw [h0, h2, gfTent_int_add]; exact hS.2
    have r := gfInS_range he1.le he2.le hSz
    have hxn := (abs_le.1 ((gf_co_le A x 2).trans (mul_le_mul_of_nonneg_left (hR x hxB) (norm_nonneg _))))
    rw [← hC] at hxn
    rw [gfMove_apply] at hyx
    have hkb : -(C * R + (2 + e1 + e2)) ≤ k * (2 + e1 + e2) ∧ k * (2 + e1 + e2) ≤ C * R + (2 + e1 + e2) := by
      cases ε
      · rw [gfSlab_false] at hyx
        have hW := gfPow_co2 A e1 e2 k (gfTr A i j y)
        rw [hyx] at hW
        constructor <;> linarith [r.1, r.2, hxn.1, hxn.2]
      · rw [gfSlab_true] at hyx
        have hW := gfPow_co2 A e1 e2 k (gfH1 A e1 (gfTr A i j y))
        rw [hyx, gfH1_co2] at hW
        constructor <;> linarith [r.1, r.2, hxn.1, hxn.2]
    have u1 : (k : ℝ) ≤ ⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉ :=
      ((le_div_iff₀ hd).2 hkb.2).trans (Int.le_ceil _)
    have u2 : (-k : ℝ) ≤ ⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉ :=
      ((le_div_iff₀ hd).2 (by linarith [hkb.1])).trans (Int.le_ceil _)
    refine ⟨⟨?_, ?_⟩, Set.mem_univ _⟩
    · have : -(⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉ : ℝ) ≤ k := by linarith
      exact_mod_cast this
    · exact_mod_cast u1
  -- the pieces of one slab that meet `B`
  have hBf : ∀ p : ℤ × Bool, {ij : ℤ × ℤ |
      (gfMove A e1 e2 (p, ij) '' (A '' Octahedra.gableFam e1 e2) ∩ B).Nonempty}.Finite := by
    intro p
    obtain ⟨z0, hz0⟩ : ∃ z0, gfSlab A e1 e2 p z0 = 0 := ⟨(gfSlab A e1 e2 p).symm 0, AffineIsometryEquiv.apply_symm_apply _ 0⟩
    obtain ⟨m, hm⟩ : ∃ m : ℤ, m = ⌈C * (R + ‖z0‖) + 1⌉ := ⟨_, rfl⟩
    refine ((Set.finite_Icc (-m) m).prod (Set.finite_Icc (-m) m)).subset ?_
    rintro ⟨i, j⟩ ⟨x, ⟨y, hy, hyx⟩, hxB⟩
    rw [gf_memQ A he1.le he2.le] at hy
    obtain ⟨a, b, c, d, -⟩ := hy
    rw [gfMove_apply] at hyx
    have hz : ‖gfTr A i j y‖ ≤ R + ‖z0‖ := by
      have h1 : dist (gfTr A i j y) z0 = dist x 0 := by
        rw [← (gfSlab A e1 e2 p).dist_map, hyx, hz0]
      rw [dist_eq_norm, dist_zero_right] at h1
      have h2 := norm_add_le (gfTr A i j y - z0) z0
      rw [sub_add_cancel] at h2
      linarith [hR x hxB]
    have h := gfTr_co A i j y
    have h0 : (A.symm (gfTr A i j y)) 0 = i + (A.symm y) 0 := by rw [h]; simp
    have h1 : (A.symm (gfTr A i j y)) 1 = j + (A.symm y) 1 := by rw [h]; simp
    have b0 := abs_le.1 ((gf_co_le A (gfTr A i j y) 0).trans (mul_le_mul_of_nonneg_left hz (norm_nonneg _)))
    have b1 := abs_le.1 ((gf_co_le A (gfTr A i j y) 1).trans (mul_le_mul_of_nonneg_left hz (norm_nonneg _)))
    rw [← hC, h0] at b0
    rw [← hC, h1] at b1
    have hmc : C * (R + ‖z0‖) + 1 ≤ m := by rw [hm]; exact Int.le_ceil _
    have i1 : -(m : ℝ) ≤ i := by linarith [b0.1]
    have i2 : (i : ℝ) ≤ m := by linarith [b0.2]
    have j1 : -(m : ℝ) ≤ j := by linarith [b1.1]
    have j2 : (j : ℝ) ≤ m := by linarith [b1.2]
    exact ⟨⟨by exact_mod_cast i1, by exact_mod_cast i2⟩, ⟨by exact_mod_cast j1, by exact_mod_cast j2⟩⟩
  have hKS : (Set.Icc (-⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉) ⌈(C * R + (2 + e1 + e2)) / (2 + e1 + e2)⌉ ×ˢ
      (Set.univ : Set Bool)).Finite := (Set.finite_Icc _ _).prod Set.finite_univ
  refine (hKS.biUnion fun p _ => (hBf p).image (fun ij => (p, ij))).subset ?_
  intro I hI
  simp only [Set.mem_iUnion]
  exact ⟨I.1, hA I hI, I.2, hI, rfl⟩

/-- the piece is a convex body -/
theorem gf_body {e1 e2 : ℝ} (he1 : 0 ≤ e1) (he2 : 0 ≤ e2) : IsConvexBody (A '' Octahedra.gableFam e1 e2) := by
  refine ⟨?_, ?_, ?_⟩
  · exact ((Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)).image A.continuous
  · exact (convex_convexHull ℝ _).is_linear_image A.isLinear
  · have hc : ∀ i : Fin 3, Continuous fun x : Space => (A.symm x) i := fun i =>
      (EuclideanSpace.proj i).continuous.comp A.symm.continuous
    have hO : IsOpen {x : Space | (0 < (A.symm x) 0 ∧ (A.symm x) 0 < 1) ∧ (0 < (A.symm x) 1 ∧ (A.symm x) 1 < 1) ∧
        (0 < (A.symm x) 2 ∧ (A.symm x) 2 < 1)} :=
      (((isOpen_lt continuous_const (hc 0)).and (isOpen_lt (hc 0) continuous_const)).and
        (((isOpen_lt continuous_const (hc 1)).and (isOpen_lt (hc 1) continuous_const)).and
          ((isOpen_lt continuous_const (hc 2)).and (isOpen_lt (hc 2) continuous_const))))
    have hsub : {x : Space | (0 < (A.symm x) 0 ∧ (A.symm x) 0 < 1) ∧ (0 < (A.symm x) 1 ∧ (A.symm x) 1 < 1) ∧
        (0 < (A.symm x) 2 ∧ (A.symm x) 2 < 1)} ⊆ A '' Octahedra.gableFam e1 e2 := by
      rintro x ⟨⟨a, b⟩, ⟨c, d⟩, ⟨f, g⟩⟩
      rw [gf_memQ A he1 he2]
      have t1 := mul_nonneg he1 (gfTent_nonneg ((A.symm x) 0))
      have t2 := mul_nonneg he2 (gfTent_nonneg ((A.symm x) 1))
      exact ⟨a.le, b.le, c.le, d.le, by linarith, by linarith⟩
    refine ⟨A !₂[1 / 2, 1 / 2, 1 / 2], interior_maximal hsub hO ?_⟩
    simp only [mem_ofPred_eq, ContinuousLinearEquiv.symm_apply_apply]
    norm_num

end Motions

/-- **8-VI, every member**: every invertible linear image of the gabled cell with ridge heights `e1, e2 > 0` fills
space -/
theorem goldberg8VIfam_image (e1 e2 : ℝ) (he1 : 0 < e1) (he2 : 0 < e2) (A : Space ≃L[ℝ] Space) :
    FillsSpace (A '' Octahedra.gableFam e1 e2) :=
  ⟨(ℤ × Bool) × (ℤ × ℤ), gfMove A e1 e2, gf_body A he1.le he2.le, inferInstance,
    eq_univ_of_forall fun x => by
      obtain ⟨I, hI⟩ := gf_cover A he1 he2 x
      exact mem_iUnion.2 ⟨I, hI⟩,
    gf_disjoint A he1 he2, gf_locfin A he1 he2⟩

/-- the lattice of the 60-degree rhombohedron with edge vectors `(0, 1, 1)`, `(1, 0, 1)`, `(1, 1, 0)` -/
noncomputable def gfRh : Space ≃L[ℝ] Space :=
  LinearEquiv.toContinuousLinearEquiv
    { toFun := fun z => !₂[z 1 + z 2, z 0 + z 2, z 0 + z 1]
      invFun := fun z => !₂[(-z 0 + z 1 + z 2) / 2, (z 0 - z 1 + z 2) / 2, (z 0 + z 1 - z 2) / 2]
      map_add' := by intro x y; ext i; fin_cases i <;> simp <;> ring
      map_smul' := by intro c x; ext i; fin_cases i <;> simp <;> ring
      left_inv := by intro x; ext i; fin_cases i <;> simp <;> ring
      right_inv := by intro x; ext i; fin_cases i <;> simp <;> ring }

theorem gfRh_pt (a b c : ℝ) : gfRh !₂[a, b, c] = !₂[b + c, a + c, a + b] := by
  show (!₂[(!₂[a, b, c] : Space) 1 + (!₂[a, b, c] : Space) 2, (!₂[a, b, c] : Space) 0 + (!₂[a, b, c] : Space) 2,
    (!₂[a, b, c] : Space) 0 + (!₂[a, b, c] : Space) 1] : Space) = _
  simp

/-- the one member `gable` of the face data is the member `e1 = e2 = 1/3` in the 60-degree rhombohedron -/
theorem gfGable_eq_image : Octahedra.gable = gfRh '' Octahedra.gableFam (1 / 3) (1 / 3) := by
  rw [Octahedra.gableFam, Octahedra.gable]
  show _ = (gfRh.toLinearEquiv : Space →ₗ[ℝ] Space) '' convexHull ℝ _
  rw [LinearMap.image_convexHull]
  congr 1
  simp only [Set.image_insert_eq, Set.image_singleton, LinearEquiv.coe_coe, ContinuousLinearEquiv.coe_toLinearEquiv,
    gfRh_pt]
  norm_num
  ext x
  simp only [mem_insert_iff, mem_singleton_iff]
  tauto

/-- the one member of the face data fills space -/
theorem gfGable_fillsSpace : FillsSpace Octahedra.gable := by
  rw [gfGable_eq_image]
  exact goldberg8VIfam_image (1 / 3) (1 / 3) (by norm_num) (by norm_num) gfRh

end GoldbergRevisited
