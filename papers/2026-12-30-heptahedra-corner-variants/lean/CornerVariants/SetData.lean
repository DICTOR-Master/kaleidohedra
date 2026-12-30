import CornerVariants.TetraCorner
import CornerVariants.Fan

/-!
# Corollary 2 from exact solid data (the fourteen other sets of Sections 3 and 4)

A Platonic solid is given by tables: outer normals `N f` and heights `H f` of its faces (`P = {x | N f · x ≤ H f}`), a list of
points `Pt` (corners, face centres, an edge midpoint), the incidence table `Z f p` ("point `p` lies on the plane of face `f`"),
for each face its `K` corners in cyclic order `fv f j` and the face `eg f j` across its edge `fv f j, fv f (j + 1)`, and its
centre `cf f`. From

* the geometric facts, each an exact computation in `ℚ(√5)` checked in Lean (`ZOK`: every point on the planes the table says
  and strictly inside the others; `∑ f, N f = 0`; `∑ j, N (eg f j) = β f • N f`; a non-zero determinant at each edge), and
* combinatorial facts about the tables, checked by `decide`,

`fan_set` (faces split at their centres into triangles over their edges, #126's split, for the cube and dodecahedron) and
`tri_set` (triangular faces kept, for the tetrahedron, octahedron and icosahedron) give every conclusion of Corollary 2 for
the apex `Pt a`: the cones from `Pt a` over the triangles of the faces not containing it dissect the solid, have disjoint
interiors, none is flat, and Theorem 1 holds for their pieces (`Cor2`).

The faces are triangulated by `local_fan`: `fan_cover` and `fan_disjoint` (Fan.lean) applied to the face together with the
planes of its neighbours and one plane parallel to it (a bounded frustum), the edges coming from `seg_of_planes`.
`corollary2'` is `corollary2` with its hypotheses `hspan`, `hfacet` replaced by the one they serve, `hnot` of
`coning_disjoint` (no triangle of a face lies on another face not containing the apex), which the tables give directly.

With Claude (Anthropic).
-/

namespace CornerVariants

open Finset DictoHeptahedra

/-! ### Numbers in ℚ(√5) (as in the ladder project's `EdgeTools`) -/

lemma sqrt5_sq : (√5 : ℝ) ^ 2 = 5 := Real.sq_sqrt (by norm_num)

lemma sqrt5_cube : (√5 : ℝ) ^ 3 = 5 * √5 := by rw [pow_succ, sqrt5_sq]

lemma sqrt5_four : (√5 : ℝ) ^ 4 = 25 := by
  have h := sqrt5_sq; calc (√5 : ℝ) ^ 4 = (√5 ^ 2) ^ 2 := by ring
    _ = 25 := by rw [h]; norm_num

lemma sqrt5_gt : (2.236 : ℝ) < √5 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)

lemma sqrt5_lt : (√5 : ℝ) < 2.2361 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)

/-- Equalities and signs of polynomials of degree at most 4 in `√5` with rational coefficients, from `√5² = 5`,
`√5³ = 5√5`, `√5⁴ = 25` and `2.236 < √5 < 2.2361` (linarith expands the products). -/
macro "s5sign" : tactic =>
  `(tactic| (have h1 := sqrt5_gt; have h3 := sqrt5_lt; have h2 := sqrt5_sq; have h4 := sqrt5_cube; have h5 := sqrt5_four; linarith))

/-! ### Linear algebra in coordinates -/

lemma dotL_apply (n x : R3) : dotL n x = n 0 * x 0 + n 1 * x 1 + n 2 * x 2 := rfl

lemma dotL_sum {ι : Type*} (s : Finset ι) (n : ι → R3) (x : R3) :
    ∑ j ∈ s, dotL (n j) x = dotL (∑ j ∈ s, n j) x := by
  simp only [dotL_apply, Finset.sum_apply, Finset.sum_mul, Finset.sum_add_distrib]

lemma dotL_smul (c : ℝ) (n x : R3) : dotL (c • n) x = c * dotL n x := by
  simp only [dotL_apply, Pi.smul_apply, smul_eq_mul]; ring

/-- The determinant of three vectors (rows). -/
def det3 (a b c : R3) : ℝ :=
  a 0 * (b 1 * c 2 - b 2 * c 1) - a 1 * (b 0 * c 2 - b 2 * c 0) + a 2 * (b 0 * c 1 - b 1 * c 0)

/-- Three planes through the origin with independent normals meet only in the origin (Cramer). -/
lemma ind_of_det {a b c : R3} (hd : det3 a b c ≠ 0) (u : R3) (h1 : dotL a u = 0) (h2 : dotL b u = 0)
    (h3 : dotL c u = 0) : u = 0 := by
  rw [dotL_apply] at h1 h2 h3
  have e : ∀ i, det3 a b c * u i = 0 := by
    intro i; unfold det3; fin_cases i
    · show (a 0 * (b 1 * c 2 - b 2 * c 1) - a 1 * (b 0 * c 2 - b 2 * c 0) + a 2 * (b 0 * c 1 - b 1 * c 0)) * u 0 = 0
      linear_combination (b 1 * c 2 - b 2 * c 1) * h1 + (c 1 * a 2 - c 2 * a 1) * h2 + (a 1 * b 2 - a 2 * b 1) * h3
    · show (a 0 * (b 1 * c 2 - b 2 * c 1) - a 1 * (b 0 * c 2 - b 2 * c 0) + a 2 * (b 0 * c 1 - b 1 * c 0)) * u 1 = 0
      linear_combination (b 2 * c 0 - b 0 * c 2) * h1 + (c 2 * a 0 - c 0 * a 2) * h2 + (a 2 * b 0 - a 0 * b 2) * h3
    · show (a 0 * (b 1 * c 2 - b 2 * c 1) - a 1 * (b 0 * c 2 - b 2 * c 0) + a 2 * (b 0 * c 1 - b 1 * c 0)) * u 2 = 0
      linear_combination (b 0 * c 1 - b 1 * c 0) * h1 + (c 0 * a 1 - c 1 * a 0) * h2 + (a 0 * b 1 - a 1 * b 0) * h3
  funext i
  exact (mul_eq_zero.mp (e i)).resolve_left hd

/-! ### An edge of a face is a segment -/

/-- A point of the plane `f` and the plane `g` on the inner side of the planes `a` (through `v`, not `v'`) and `b` (through
`v'`, not `v`) lies on the segment `v v'`, if `f`, `g`, `a` meet in one point. -/
lemma seg_of_planes {V : Type*} [AddCommGroup V] [Module ℝ V] (ℓf ℓg la lb : V →ₗ[ℝ] ℝ) (hf hg ha hb : ℝ)
    (v v' y : V) (hind : ∀ u, ℓf u = 0 → ℓg u = 0 → la u = 0 → u = 0)
    (hvf : ℓf v = hf) (hv'f : ℓf v' = hf) (hvg : ℓg v = hg) (hv'g : ℓg v' = hg)
    (hva : la v = ha) (hv'a : la v' < ha) (hv'b : lb v' = hb) (hvb : lb v < hb)
    (hyf : ℓf y = hf) (hyg : ℓg y = hg) (hya : la y ≤ ha) (hyb : lb y ≤ hb) :
    y ∈ simplex ![v, v'] := by
  have hα : la v' - la v < 0 := by linarith
  set t := (la y - la v) / (la v' - la v) with ht
  have htα : t * (la v' - la v) = la y - la v := by rw [ht, div_mul_cancel₀ _ hα.ne]
  have hu : y - v - t • (v' - v) = 0 := hind _
    (by simp only [map_sub, map_smul, smul_eq_mul, hyf, hvf, hv'f]; ring)
    (by simp only [map_sub, map_smul, smul_eq_mul, hyg, hvg, hv'g]; ring)
    (by simp only [map_sub, map_smul, smul_eq_mul]; linarith)
  have hy : y = v + t • (v' - v) := by
    have := congrArg (· + (v + t • (v' - v))) hu; simp only [zero_add] at this; rw [← this]; abel
  have ht0 : 0 ≤ t := div_nonneg_of_nonpos (by linarith) hα.le
  have hlb : lb y = lb v + t * (lb v' - lb v) := by rw [hy]; simp only [map_add, map_smul, map_sub, smul_eq_mul]
  have ht1 : t ≤ 1 := by
    by_contra hc; push Not at hc
    have : 1 * (lb v' - lb v) < t * (lb v' - lb v) := mul_lt_mul_of_pos_right hc (by linarith)
    linarith
  refine ⟨![1 - t, t], ?_, ?_, ?_⟩
  · intro i; fin_cases i
    · show 0 ≤ 1 - t; linarith
    · exact ht0
  · simp [Fin.sum_univ_two]
  · rw [hy]; simp only [Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons]; module

/-! ### The fan of a face, from its edges -/

section localfan

variable {K : ℕ} [NeZero K]

/-- The frustum of a face: the face plane `ℓf ≤ hf`, its neighbours `g j ≤ hg j`, and the parallel plane `ℓf ≥ hf - 1`. -/
def locL (ℓf : R3 →ₗ[ℝ] ℝ) (g : Fin K → R3 →ₗ[ℝ] ℝ) : Fin K ⊕ Bool → R3 →ₗ[ℝ] ℝ
  | Sum.inl j => g j
  | Sum.inr true => ℓf
  | Sum.inr false => -ℓf

def locH (hf : ℝ) (hg : Fin K → ℝ) : Fin K ⊕ Bool → ℝ
  | Sum.inl j => hg j
  | Sum.inr true => hf
  | Sum.inr false => -hf + 1

lemma mem_loc {ℓf : R3 →ₗ[ℝ] ℝ} {g : Fin K → R3 →ₗ[ℝ] ℝ} {hf : ℝ} {hg : Fin K → ℝ} {y : R3} (hyf : ℓf y = hf)
    (hyg : ∀ j, g j y ≤ hg j) : y ∈ poly (locL ℓf g) (locH hf hg) := by
  rintro (j | _ | _)
  · exact hyg j
  · show -(ℓf y) ≤ -hf + 1; linarith
  · show ℓf y ≤ hf; linarith

/-- **#126's split of a face is a triangulation**, from the face's edges: the triangles `c, v j, v (j + 1)` cover the face
and have disjoint relative interiors. -/
theorem local_fan (ℓf : R3 →ₗ[ℝ] ℝ) (hf : ℝ) (g : Fin K → R3 →ₗ[ℝ] ℝ) (hg : Fin K → ℝ) (c : R3) (v : Fin K → R3)
    (hcf : ℓf c = hf) (hc : ∀ j, g j c < hg j)
    (hvf : ∀ j, ℓf (v j) = hf) (hvg : ∀ j, g j (v j) = hg j ∧ g j (v (j + 1)) = hg j)
    (hvle : ∀ j j', g j' (v j) ≤ hg j')
    (ha : ∀ j, g (j - 1) (v (j + 1)) < hg (j - 1)) (hb : ∀ j, g (j + 1) (v j) < hg (j + 1))
    (hind : ∀ j u, ℓf u = 0 → g j u = 0 → g (j - 1) u = 0 → u = 0)
    (β : ℝ) (hsum : ∀ u, ∑ j, g j u = β * ℓf u)
    (hthird : ∀ j j', j' ≠ j → g j' (v j) < hg j' ∨ g j' (v (j + 1)) < hg j') :
    (∀ y, ℓf y = hf → (∀ j, g j y ≤ hg j) → ∃ j, y ∈ simplex ![c, v j, v (j + 1)]) ∧
    (∀ j j' y, y ∈ relint ![c, v j, v (j + 1)] → y ∈ relint ![c, v j', v (j' + 1)] → j = j') := by
  have hvP : ∀ j, v j ∈ poly (locL ℓf g) (locH hf hg) ∧ v (j + 1) ∈ poly (locL ℓf g) (locH hf hg) :=
    fun j => ⟨mem_loc (hvf j) (hvle j), mem_loc (hvf (j + 1)) (hvle (j + 1))⟩
  have hvf' : ∀ j, locL ℓf g (Sum.inr true) (v j) = locH hf hg (Sum.inr true) ∧
      locL ℓf g (Sum.inr true) (v (j + 1)) = locH hf hg (Sum.inr true) := fun j => ⟨hvf j, hvf (j + 1)⟩
  constructor
  · intro y hyf hyg
    have : Nonempty (Fin K) := ⟨0⟩
    refine fan_cover (locL ℓf g) (locH hf hg) ?bdd (Sum.inr true) c (mem_loc hcf fun j => (hc j).le) hcf
      v (fun j => v (j + 1)) hvP hvf' ?edge (mem_loc hyf hyg) hyf
    case bdd =>
      intro u hu
      have h1 : ℓf u ≤ 0 := hu (Sum.inr true)
      have h2 : -(ℓf u) ≤ 0 := hu (Sum.inr false)
      have hz : ℓf u = 0 := by linarith
      have hgu : ∀ j, g j u ≤ 0 := fun j => hu (Sum.inl j)
      have hs : ∑ j, g j u = 0 := by rw [hsum, hz, mul_zero]
      have hall := (Finset.sum_eq_zero_iff_of_nonpos (fun j _ => hgu j)).mp hs
      exact hind 0 u hz (hall 0 (mem_univ _)) (hall _ (mem_univ _))
    case edge =>
      rintro (j | _ | _) hne z hz hzf hzj
      · have hzf' : ℓf z = hf := hzf
        have hzj' : g j z = hg j := hzj
        refine ⟨j, seg_of_planes ℓf (g j) (g (j - 1)) (g (j + 1)) hf (hg j) (hg (j - 1)) (hg (j + 1)) (v j) (v (j + 1)) z
          (hind j) (hvf j) (hvf (j + 1)) (hvg j).1 (hvg j).2 ?_ (ha j) (hvg (j + 1)).1 (hb j) hzf' hzj' (hz (Sum.inl _))
          (hz (Sum.inl _))⟩
        have := (hvg (j - 1)).2; rwa [sub_add_cancel] at this
      · exfalso; have h1 : -(ℓf z) = -hf + 1 := hzj; have h2 : ℓf z = hf := hzf; linarith
      · exact absurd rfl hne
  · intro j j' y h1 h2
    refine fan_disjoint (locL ℓf g) (locH hf hg) (Sum.inr true) c hcf ?hc v (fun j => v (j + 1)) Sum.inl hvP hvf'
      (fun j => hvg j) (fun _ => Sum.inl_ne_inr) Sum.inl_injective ?third h1 h2
    case hc =>
      rintro (j | _ | _) hne
      · exact hc j
      · show -(ℓf c) < -hf + 1; linarith
      · exact absurd rfl hne
    case third =>
      rintro e (j | _ | _) h1 h2
      · exact hthird e j (fun h => h2 (by rw [h]))
      · left; show -(ℓf (v e)) < -hf + 1; rw [hvf e]; linarith
      · exact absurd rfl h1

end localfan

/-! ### Corollary 2 with the hypothesis `hnot` -/

section cor2

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*}

/-- The conclusions of Corollary 2 (and Theorem 1) for the cones `X` from the apex `A` in the solid `P`. -/
def Cor2 (P : Set V) (A : V) {ι : Type*} (X : ι → Fin 3 → V) : Prop :=
  (P = ⋃ k, tet A (X k)) ∧
  (∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k') ∧
  (∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0) ∧
  (∀ (p p' : Piece ι) (x : V), x ∈ pieceOpen A X p → x ∈ pieceOpen A X p' → p = p') ∧
  (∀ (d : ℕ) (y : V), y ∈ P → ∀ μ : ℝ, 0 ≤ μ → μ ≤ 2 * (d + 1) / 3 →
    ∃ q : Piece ι, q.shell ≤ d ∧ A + μ • (y - A) ∈ pieceSet A X q)

/-- **Corollary 2**, with `hnot` of `coning_disjoint` in place of `hspan` and `hfacet`. -/
theorem corollary2' [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    (A : V) (hA : A ∈ poly ℓ h)
    {ι : Type*} [Nonempty ι] (X : ι → Fin 3 → V) (fc : ι → φ)
    (hfar : ∀ k, ℓ (fc k) A < h (fc k))
    (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k)) (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, fc k = f ∧ y ∈ simplex (X k))
    (hrel : ∀ k k', fc k = fc k' → ∀ y, y ∈ relint (X k) → y ∈ relint (X k') → k = k')
    (haff : ∀ k, ∀ w : Fin 3 → ℝ, ∑ i, w i = 0 → ∑ i, w i • X k i = 0 → ∀ i, w i = 0)
    (hnot : ∀ k g, ℓ g A < h g → g ≠ fc k → ∃ i, ℓ g (X k i) < h g) :
    Cor2 (poly ℓ h) A X := by
  have hU : poly ℓ h = ⋃ k, tet A (X k) := coning_eq_union ℓ h A hA hbdd X hX
    (fun f hf y hy hyf => by obtain ⟨k, -, hk⟩ := hcov f hf y hy hyf; exact ⟨k, hk⟩)
  have hD : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k' := fun k k' x h1 h2 =>
    coning_disjoint ℓ h A X fc (by norm_num) hfar hon hX hnot hrel h1 h2
  have hI : ∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 →
      s = 0 ∧ t = 0 ∧ r = 0 := by
    intro k s t r H
    have hw := cone_indep ℓ h A (fc k) (hfar k) (X k) (hon k) (haff k) ![2 / 3 * s, 2 / 3 * t, 2 / 3 * r] (by
      calc ∑ i, ![2 / 3 * s, 2 / 3 * t, 2 / 3 * r] i • (X k i - A)
          = s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 := by
            simp only [stp, Fin.sum_univ_three, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
              Matrix.tail_cons, Matrix.head_cons]
            module
        _ = 0 := H)
    have h0 : 2 / 3 * s = 0 := hw 0
    have h1 : 2 / 3 * t = 0 := hw 1
    have h2 : 2 / 3 * r = 0 := hw 2
    exact ⟨by linarith, by linarith, by linarith⟩
  refine ⟨hU, hD, hI, fun p p' x h1 h2 => growth_disjoint A X hI hD h1 h2, ?_⟩
  intro d y hy μ hμ0 hμ
  rw [hU] at hy
  obtain ⟨k, hk⟩ := Set.mem_iUnion.mp hy
  obtain ⟨q, -, hq, hmem⟩ := growth_cover A X d hk hμ0 hμ
  exact ⟨q, hq, hmem⟩

end cor2

/-! ### Small lemmas on triangles -/

/-- Three points, one off a plane through the other two, the other two distinct: affinely independent. -/
lemma aff3 {V : Type*} [AddCommGroup V] [Module ℝ V] (L : V →ₗ[ℝ] ℝ) (hL : ℝ) (c v v' : V) (hc : L c < hL)
    (hv : L v = hL) (hv' : L v' = hL) (hvv : v ≠ v') :
    ∀ w : Fin 3 → ℝ, ∑ i, w i = 0 → ∑ i, w i • ![c, v, v'] i = 0 → ∀ i, w i = 0 := by
  intro w hw0 hw
  simp only [Fin.sum_univ_three, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
    Matrix.tail_cons, Matrix.head_cons] at hw0 hw
  have hL' := congrArg L hw
  simp only [map_add, map_smul, smul_eq_mul, map_zero, hv, hv'] at hL'
  have h0 : w 0 = 0 := by
    have : w 0 * (L c - hL) = 0 := by linear_combination hL' - hL * hw0
    exact (mul_eq_zero.mp this).resolve_right (by linarith)
  have h2 : w 2 = -w 1 := by linarith
  rw [h0, h2, zero_smul, zero_add, neg_smul, ← sub_eq_add_neg, ← smul_sub] at hw
  have h1 : w 1 = 0 := (smul_eq_zero.mp hw).resolve_right (sub_ne_zero.mpr hvv)
  intro i; fin_cases i
  · exact h0
  · exact h1
  · show w 2 = 0; rw [h2, h1, neg_zero]

/-- The simplex on three points of a simplex lies in it. -/
lemma simplex_of_simplex3 {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ} (X : Fin m → V) (p q r : V)
    (hp : p ∈ simplex X) (hq : q ∈ simplex X) (hr : r ∈ simplex X) {y : V} (hy : y ∈ simplex ![p, q, r]) :
    y ∈ simplex X := by
  obtain ⟨a, ha0, ha1, rfl⟩ := hy
  obtain ⟨u, hu0, hu1, rfl⟩ := hp
  obtain ⟨u', hu0', hu1', rfl⟩ := hq
  obtain ⟨u'', hu0'', hu1'', rfl⟩ := hr
  simp only [Fin.sum_univ_three, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val_two,
    Matrix.tail_cons, Matrix.head_cons] at ha1 ⊢
  refine ⟨fun i => a 0 * u i + a 1 * u' i + a 2 * u'' i, fun i => ?_, ?_, ?_⟩
  · have := ha0 0; have := ha0 1; have := ha0 2
    have := hu0 i; have := hu0' i; have := hu0'' i
    positivity
  · simp only [Finset.sum_add_distrib, ← Finset.mul_sum, hu1, hu1', hu1'']; linarith
  · simp only [Finset.smul_sum, smul_smul, add_smul, Finset.sum_add_distrib]

lemma mem_simplex_vertex {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ} (X : Fin m → V) (i : Fin m) :
    X i ∈ simplex X := by
  classical
  refine ⟨fun j => if j = i then 1 else 0, fun j => by dsimp only; split_ifs <;> norm_num, by simp, by simp⟩

lemma mem_simplex_centre {V : Type*} [AddCommGroup V] [Module ℝ V] {m : ℕ} [NeZero m] (X : Fin m → V) :
    (1 / m : ℝ) • ∑ i, X i ∈ simplex X := by
  have hm : (m : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (NeZero.ne m)
  refine ⟨fun _ => 1 / m, fun _ => by positivity, ?_, by rw [Finset.smul_sum]⟩
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]; field_simp

/-! ### The solid tables -/

section tables

variable {F nP K : ℕ} (N : Fin F → R3) (H : Fin F → ℝ) (Pt : Fin nP → R3) (Z : Fin F → Fin nP → Bool)

/-- The incidence table is right: each point lies on the planes marked `true` and strictly inside the others. -/
def ZOK : Prop := ∀ f p, (Z f p = true → dotL (N f) (Pt p) = H f) ∧ (Z f p = false → dotL (N f) (Pt p) < H f)

/-- The solid. -/
def solid : Set R3 := poly (fun f => dotL (N f)) H

variable {N H Pt Z}

lemma ZOK.le (hZ : ZOK N H Pt Z) (f : Fin F) (p : Fin nP) : dotL (N f) (Pt p) ≤ H f := by
  cases h : Z f p
  · exact ((hZ f p).2 h).le
  · exact ((hZ f p).1 h).le

lemma ZOK.eq (hZ : ZOK N H Pt Z) {f : Fin F} {p : Fin nP} (h : Z f p = true) : dotL (N f) (Pt p) = H f := (hZ f p).1 h

lemma ZOK.lt (hZ : ZOK N H Pt Z) {f : Fin F} {p : Fin nP} (h : Z f p = false) : dotL (N f) (Pt p) < H f :=
  (hZ f p).2 h

lemma ZOK.mem (hZ : ZOK N H Pt Z) (p : Fin nP) : Pt p ∈ solid N H := fun f => hZ.le f p

variable [NeZero K]

/-- The cones of the fan sets: a face not containing the apex `Pt a` and an edge `j` of it. -/
abbrev FanCone (K : ℕ) (Z : Fin F → Fin nP → Bool) (a : Fin nP) := {p : Fin F × Fin K // Z p.1 a = false}

/-- The triangle of the cone: the face centre and the edge `fv f j, fv f (j + 1)`. -/
def fanX (Z : Fin F → Fin nP → Bool) (Pt : Fin nP → R3) (fv : Fin F → Fin K → Fin nP) (cf : Fin F → Fin nP) (a : Fin nP) :
    FanCone K Z a → Fin 3 → R3 :=
  fun p => ![Pt (cf p.1.1), Pt (fv p.1.1 p.1.2), Pt (fv p.1.1 (p.1.2 + 1))]

/-- The cones of the triangle sets: a face not containing the apex. -/
abbrev TriCone (Z : Fin F → Fin nP → Bool) (a : Fin nP) := {f : Fin F // Z f a = false}

def triX (Z : Fin F → Fin nP → Bool) (Pt : Fin nP → R3) (fv : Fin F → Fin 3 → Fin nP) (a : Fin nP) : TriCone Z a → Fin 3 → R3 := fun f i => Pt (fv f.1 i)

/-- The geometric facts on the tables, used by both theorems. -/
structure Geo (N : Fin F → R3) (H : Fin F → ℝ) (Pt : Fin nP → R3) (Z : Fin F → Fin nP → Bool)
    (fv : Fin F → Fin K → Fin nP) (eg : Fin F → Fin K → Fin F) (cf : Fin F → Fin nP) (β : Fin F → ℝ) : Prop where
  hZ : ZOK N H Pt Z
  sumN : ∑ f, N f = 0
  sumEg : ∀ f, ∑ j, N (eg f j) = β f • N f
  ind : ∀ f j, det3 (N f) (N (eg f j)) (N (eg f (j - 1))) ≠ 0
  cen : ∀ f, Pt (cf f) = (1 / K : ℝ) • ∑ j, Pt (fv f j)

/-- The combinatorial facts on the tables (each checked by `decide`). -/
structure Comb (Z : Fin F → Fin nP → Bool) (fv : Fin F → Fin K → Fin nP) (eg : Fin F → Fin K → Fin F)
    (cf : Fin F → Fin nP) : Prop where
  c1 : ∀ f j, Z f (fv f j) = true
  c2 : ∀ f j, Z (eg f j) (fv f j) = true ∧ Z (eg f j) (fv f (j + 1)) = true
  c3 : ∀ f, Z f (cf f) = true
  c4 : ∀ f g, g ≠ f → Z g (cf f) = false
  c5 : ∀ f j, Z (eg f (j - 1)) (fv f (j + 1)) = false
  c6 : ∀ f j, Z (eg f (j + 1)) (fv f j) = false
  c7 : ∀ f j j', j' ≠ j → Z (eg f j') (fv f j) = false ∨ Z (eg f j') (fv f (j + 1)) = false
  c8 : ∀ f j, eg f j ≠ f

variable {fv : Fin F → Fin K → Fin nP} {eg : Fin F → Fin K → Fin F} {cf : Fin F → Fin nP}

lemma Geo.bdd [NeZero F] {β : Fin F → ℝ} (G : Geo N H Pt Z fv eg cf β) :
    ∀ v : R3, (∀ f, dotL (N f) v ≤ 0) → v = 0 := by
  intro v hv
  have hs : ∑ f, dotL (N f) v = 0 := by rw [dotL_sum, G.sumN]; simp [dotL_apply]
  have hall := (Finset.sum_eq_zero_iff_of_nonpos (fun f _ => hv f)).mp hs
  exact ind_of_det (G.ind 0 0) v (hall 0 (mem_univ _)) (hall _ (mem_univ _)) (hall _ (mem_univ _))

/-- `local_fan` for the face `f` of the solid. -/
lemma face_fan {β : Fin F → ℝ} (G : Geo N H Pt Z fv eg cf β) (C : Comb Z fv eg cf) (f : Fin F) :
    (∀ y ∈ solid N H, dotL (N f) y = H f → ∃ j, y ∈ simplex ![Pt (cf f), Pt (fv f j), Pt (fv f (j + 1))]) ∧
    (∀ j j' y, y ∈ relint ![Pt (cf f), Pt (fv f j), Pt (fv f (j + 1))] →
      y ∈ relint ![Pt (cf f), Pt (fv f j'), Pt (fv f (j' + 1))] → j = j') := by
  have L := local_fan (dotL (N f)) (H f) (fun j => dotL (N (eg f j))) (fun j => H (eg f j)) (Pt (cf f))
    (fun j => Pt (fv f j)) (G.hZ.eq (C.c3 f)) (fun j => G.hZ.lt (C.c4 f _ (C.c8 f j)))
    (fun j => G.hZ.eq (C.c1 f j)) (fun j => ⟨G.hZ.eq (C.c2 f j).1, G.hZ.eq (C.c2 f j).2⟩)
    (fun j j' => G.hZ.le _ _) (fun j => G.hZ.lt (C.c5 f j)) (fun j => G.hZ.lt (C.c6 f j))
    (fun j u h1 h2 h3 => ind_of_det (G.ind f j) u h1 h2 h3) (β f)
    (fun u => by rw [dotL_sum, G.sumEg, dotL_smul])
    (fun j j' hne => (C.c7 f j j' hne).imp G.hZ.lt G.hZ.lt)
  exact ⟨fun y hy hyf => L.1 y hyf (fun j => hy _), L.2⟩

/-- **Corollary 2 for a fan set** (faces split at their centres): all its conclusions for the apex `Pt a`. -/
theorem fan_set [NeZero F] {β : Fin F → ℝ} (G : Geo N H Pt Z fv eg cf β) (C : Comb Z fv eg cf) (a : Fin nP)
    (hne : ∃ p : Fin F × Fin K, Z p.1 a = false) :
    Cor2 (solid N H) (Pt a) (fanX Z Pt fv cf a) := by
  obtain ⟨p0, hp0⟩ := hne
  have : Nonempty (FanCone K Z a) := ⟨⟨p0, hp0⟩⟩
  refine corollary2' (fun f => dotL (N f)) H G.bdd (Pt a) (G.hZ.mem a) (fanX Z Pt fv cf a) (fun p => p.1.1)
    (fun p => G.hZ.lt p.2) ?on ?hX ?cov ?rel ?aff ?not
  case hX => intro p i; fin_cases i <;> exact G.hZ.mem _
  case on =>
    rintro ⟨⟨f, j⟩, hp⟩ i; fin_cases i
    · exact G.hZ.eq (C.c3 f)
    · exact G.hZ.eq (C.c1 f j)
    · exact G.hZ.eq (C.c1 f _)
  case cov =>
    intro f hf y hy hyf
    have hZf : Z f a = false := by
      cases h : Z f a
      · rfl
      · exact absurd (G.hZ.eq h) (ne_of_lt hf)
    obtain ⟨j, hj⟩ := (face_fan G C f).1 y hy hyf
    exact ⟨⟨(f, j), hZf⟩, rfl, hj⟩
  case rel =>
    rintro ⟨⟨f, j⟩, hp⟩ ⟨⟨f', j'⟩, hp'⟩ hff y h1 h2
    simp only at hff
    subst hff
    have := (face_fan G C f).2 j j' y h1 h2
    subst this; rfl
  case aff =>
    rintro ⟨⟨f, j⟩, hp⟩
    refine aff3 (dotL (N (eg f j))) (H (eg f j)) _ _ _ (G.hZ.lt (C.c4 f _ (C.c8 f j))) (G.hZ.eq (C.c2 f j).1)
      (G.hZ.eq (C.c2 f j).2) ?_
    intro hvv
    have h1 : dotL (N (eg f (j - 1))) (Pt (fv f j)) = H (eg f (j - 1)) := by
      have := G.hZ.eq (C.c2 f (j - 1)).2; rwa [sub_add_cancel] at this
    have h2 := G.hZ.lt (C.c5 f j)
    rw [hvv] at h1; linarith
  case not =>
    rintro ⟨⟨f, j⟩, hp⟩ g _ hgf
    exact ⟨0, G.hZ.lt (C.c4 f g hgf)⟩

/-- The extra combinatorial fact for kept triangles: two faces share at most two corners. -/
def TriComb (Z : Fin F → Fin nP → Bool) (fv : Fin F → Fin 3 → Fin nP) : Prop :=
  ∀ f g, g ≠ f → ∃ i, Z g (fv f i) = false

/-- **Corollary 2 for a triangle set** (faces kept as triangles): all its conclusions for the apex `Pt a`. -/
theorem tri_set [NeZero F] {fv : Fin F → Fin 3 → Fin nP} {eg : Fin F → Fin 3 → Fin F} {β : Fin F → ℝ}
    (G : Geo N H Pt Z fv eg cf β) (C : Comb Z fv eg cf) (T : TriComb Z fv) (a : Fin nP)
    (hne : ∃ f, Z f a = false) :
    Cor2 (solid N H) (Pt a) (triX Z Pt fv a) := by
  obtain ⟨f0, hf0⟩ := hne
  have : Nonempty (TriCone Z a) := ⟨⟨f0, hf0⟩⟩
  refine corollary2' (fun f => dotL (N f)) H G.bdd (Pt a) (G.hZ.mem a) (triX Z Pt fv a) (fun f => f.1)
    (fun f => G.hZ.lt f.2) (fun f i => G.hZ.eq (C.c1 f.1 i)) (fun f i => G.hZ.mem _) ?cov ?rel ?aff ?not
  case cov =>
    intro f hf y hy hyf
    have hZf : Z f a = false := by
      cases h : Z f a
      · rfl
      · exact absurd (G.hZ.eq h) (ne_of_lt hf)
    obtain ⟨j, hj⟩ := (face_fan G C f).1 y hy hyf
    refine ⟨⟨f, hZf⟩, rfl, simplex_of_simplex3 _ _ _ _ ?_ (mem_simplex_vertex _ j) (mem_simplex_vertex _ (j + 1)) hj⟩
    rw [G.cen f]; exact mem_simplex_centre (fun i => Pt (fv f i))
  case rel =>
    rintro ⟨f, hf⟩ ⟨f', hf'⟩ hff _ _ _
    simp only at hff; subst hff; rfl
  case aff =>
    rintro ⟨f, hf⟩
    have e : triX Z Pt fv a ⟨f, hf⟩ = ![Pt (fv f 0), Pt (fv f 1), Pt (fv f 2)] := by
      funext i; fin_cases i <;> rfl
    rw [e]
    have h5 : Z (eg f 1) (fv f 0) = false := C.c5 f 2
    have h6 : Z (eg f 0) (fv f 2) = false := C.c6 f 2
    refine aff3 (dotL (N (eg f 1))) (H (eg f 1)) _ _ _ (G.hZ.lt h5) (G.hZ.eq (C.c2 f 1).1)
      (G.hZ.eq (C.c2 f 1).2) ?_
    intro hvv
    have h1 := G.hZ.eq (C.c2 f 0).2
    have h2 := G.hZ.lt h6
    simp only [zero_add] at h1
    rw [hvv] at h1; linarith
  case not =>
    rintro ⟨f, hf⟩ g _ hgf
    obtain ⟨i, hi⟩ := T f g hgf
    exact ⟨i, G.hZ.lt hi⟩

end tables

end CornerVariants
