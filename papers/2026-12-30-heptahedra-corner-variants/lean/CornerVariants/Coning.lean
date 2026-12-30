import Mathlib

/-!
# Coning a convex polytope from any of its points (Step 3 of Theorem 1; Corollary 2)

A convex polytope is given by its face planes, `P = {x | ℓ f x ≤ h f for every face f}`, with `P` bounded (no ray from the
apex stays in `P`). Take any point `A` of `P` (inside, on a face, on an edge or a corner) and, on every face `f` not containing
`A` (`ℓ f A < h f`), a triangulation: simplices whose corners lie on the face, which cover the face and whose relative
interiors do not meet. Then:

* `coning_cover`: the simplices from `A` over these simplices cover `P` (`tet_subset_poly`: and lie in `P`);
* `coning_disjoint`: their cones have disjoint interiors (all cone coordinates positive), provided no simplex of a face lies
  in another face not containing `A` (`hnot`; derived from facet data in `CornerVariants.Corollary2`);
* `cone_indep`: none of them is flat (the edges from `A` are independent).

The proof is the gauge argument: for `x ≠ A` in `P`, the face `f` maximising `ℓ f (x - A) / (h f - ℓ f A)` among the faces
not containing `A` is where the ray from `A` through `x` leaves `P`.

The dimension is arbitrary (`m` corners per simplex), so the same lemma applied inside a face gives the fan of a polygon from
an interior point (`CornerVariants.Fan`).

With Claude (Anthropic).
-/

namespace CornerVariants

open Finset

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*} {m : ℕ}

/-- The polytope given by its face planes: `ℓ f x ≤ h f` for every face `f`. -/
def poly (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) : Set V := {x | ∀ f, ℓ f x ≤ h f}

/-- The point `A + Σ sᵢ (Xᵢ - A)`. -/
def cpt (A : V) (X : Fin m → V) (s : Fin m → ℝ) : V := A + ∑ i, s i • (X i - A)

/-- The simplex on the apex `A` and the corners `X` (for `m = 3`, the tetrahedron). -/
def tet (A : V) (X : Fin m → V) : Set V :=
  {x | ∃ s : Fin m → ℝ, (∀ i, 0 ≤ s i) ∧ ∑ i, s i ≤ 1 ∧ x = cpt A X s}

/-- The interior of the cone from `A` over `X`, in coordinates: all coordinates positive. -/
def scone (A : V) (X : Fin m → V) : Set V := {x | ∃ s : Fin m → ℝ, (∀ i, 0 < s i) ∧ x = cpt A X s}

/-- The simplex on the corners `X`. -/
def simplex (X : Fin m → V) : Set V :=
  {y | ∃ w : Fin m → ℝ, (∀ i, 0 ≤ w i) ∧ ∑ i, w i = 1 ∧ y = ∑ i, w i • X i}

/-- Its relative interior: all barycentric coordinates positive. -/
def relint (X : Fin m → V) : Set V :=
  {y | ∃ w : Fin m → ℝ, (∀ i, 0 < w i) ∧ ∑ i, w i = 1 ∧ y = ∑ i, w i • X i}

lemma map_cpt (L : V →ₗ[ℝ] ℝ) (A : V) (X : Fin m → V) (s : Fin m → ℝ) :
    L (cpt A X s) = L A + ∑ i, s i * (L (X i) - L A) := by
  simp only [cpt, map_add, map_sum, map_smul, map_sub, smul_eq_mul]

lemma sum_smul_sub (A : V) (X : Fin m → V) (s : Fin m → ℝ) :
    ∑ i, s i • (X i - A) = ∑ i, s i • X i - (∑ i, s i) • A := by
  simp only [smul_sub, sum_sub_distrib, sum_smul]

/-- The simplices from `A` lie in `P` (convexity). -/
theorem tet_subset_poly (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (hA : A ∈ poly ℓ h) (X : Fin m → V)
    (hX : ∀ i, X i ∈ poly ℓ h) : tet A X ⊆ poly ℓ h := by
  rintro x ⟨s, hs0, hs1, rfl⟩ g
  rw [map_cpt]
  have h1 : ∑ i, s i * (ℓ g (X i) - ℓ g A) ≤ ∑ i, s i * (h g - ℓ g A) :=
    sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (by linarith [hX i g]) (hs0 i)
  rw [← sum_mul] at h1
  have h2 : (∑ i, s i) * (h g - ℓ g A) ≤ h g - ℓ g A := mul_le_of_le_one_left (by linarith [hA g]) hs1
  linarith

/-- **Cover** (the gauge argument): every point `x ≠ A` of `P` lies in one of the simplices from `A` over the triangulations of
the faces not containing `A`. -/
theorem coning_cover [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (hA : A ∈ poly ℓ h)
    (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    {ι : Type*} (X : ι → Fin m → V)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, y ∈ simplex (X k))
    {x : V} (hx : x ∈ poly ℓ h) (hxA : x ≠ A) : ∃ k, x ∈ tet A (X k) := by
  classical
  have hv : x - A ≠ 0 := sub_ne_zero.mpr hxA
  obtain ⟨g, hg⟩ : ∃ g, 0 < ℓ g (x - A) := by
    by_contra hcon
    push Not at hcon
    exact hv (hbdd _ hcon)
  have hgF : g ∈ (univ : Finset φ).filter (fun f => ℓ f A < h f) := by
    simp only [mem_filter, mem_univ, true_and]
    have := hx g; rw [map_sub] at hg; linarith
  obtain ⟨f, hfF, hfmax⟩ := ((univ : Finset φ).filter (fun f => ℓ f A < h f)).exists_max_image
    (fun f => ℓ f (x - A) / (h f - ℓ f A)) ⟨g, hgF⟩
  obtain ⟨r, hr⟩ : ∃ r, r = ℓ f (x - A) / (h f - ℓ f A) := ⟨_, rfl⟩
  have hfmax' : ∀ g' ∈ (univ : Finset φ).filter (fun f => ℓ f A < h f),
      ℓ g' (x - A) / (h g' - ℓ g' A) ≤ r := fun g' hg' => by rw [hr]; exact hfmax g' hg'
  simp only [mem_filter, mem_univ, true_and] at hfF
  have hcf : 0 < h f - ℓ f A := by linarith
  have hgpos : 0 < ℓ g (x - A) / (h g - ℓ g A) := by
    simp only [mem_filter, mem_univ, true_and] at hgF
    exact div_pos hg (by linarith)
  have hrpos : 0 < r := lt_of_lt_of_le hgpos (hfmax' g hgF)
  have hr1 : r ≤ 1 := by
    rw [hr, div_le_one hcf, map_sub]; linarith [hx f]
  have hrc : r * (h f - ℓ f A) = ℓ f (x - A) := by rw [hr, div_mul_cancel₀ _ hcf.ne']
  obtain ⟨y, hy⟩ : ∃ y, y = A + r⁻¹ • (x - A) := ⟨_, rfl⟩
  have hyP : y ∈ poly ℓ h := by
    intro g'
    rw [hy, map_add, map_smul, smul_eq_mul]
    rcases lt_or_eq_of_le (hA g') with hlt | heq
    · have hle := hfmax' g' (by simp only [mem_filter, mem_univ, true_and]; exact hlt)
      have hc' : 0 < h g' - ℓ g' A := by linarith
      have h3 : ℓ g' (x - A) ≤ r * (h g' - ℓ g' A) := (div_le_iff₀ hc').mp hle
      have h4 : r⁻¹ * ℓ g' (x - A) ≤ h g' - ℓ g' A := by
        rw [inv_mul_le_iff₀ hrpos]; linarith
      linarith
    · have h3 : ℓ g' (x - A) ≤ 0 := by rw [map_sub]; linarith [hx g']
      have h4 : r⁻¹ * ℓ g' (x - A) ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (inv_nonneg.mpr hrpos.le) h3
      linarith
  have hyf : ℓ f y = h f := by
    rw [hy, map_add, map_smul, smul_eq_mul, ← hrc, ← mul_assoc, inv_mul_cancel₀ hrpos.ne', one_mul]; ring
  obtain ⟨k, w, hw0, hw1, hyw⟩ := hcov f hfF y hyP hyf
  refine ⟨k, fun i => r * w i, fun i => mul_nonneg hrpos.le (hw0 i), ?_, ?_⟩
  · rw [← mul_sum, hw1, mul_one]; exact hr1
  · have hyA : y - A = ∑ i, w i • (X k i - A) := by
      rw [sum_smul_sub, hw1, one_smul, ← hyw]
    have hx' : x = A + r • (y - A) := by
      rw [hy, show A + r⁻¹ • (x - A) - A = r⁻¹ • (x - A) by abel, smul_smul, mul_inv_cancel₀ hrpos.ne', one_smul]
      abel
    rw [hx', hyA, smul_sum]
    simp only [cpt, smul_smul]

/-- **Cover and inclusion**: `P` is the union of the simplices from `A`. -/
theorem coning_eq_union [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (hA : A ∈ poly ℓ h)
    (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    {ι : Type*} [Nonempty ι] (X : ι → Fin m → V) (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, y ∈ simplex (X k)) :
    poly ℓ h = ⋃ k, tet A (X k) := by
  ext x; constructor
  · intro hx
    by_cases hxA : x = A
    · obtain ⟨k⟩ := ‹Nonempty ι›
      refine Set.mem_iUnion.mpr ⟨k, fun _ => 0, fun _ => le_refl _, by simp, ?_⟩
      simp [cpt, hxA]
    · obtain ⟨k, hk⟩ := coning_cover ℓ h A hA hbdd X hcov hx hxA
      exact Set.mem_iUnion.mpr ⟨k, hk⟩
  · intro hx
    obtain ⟨k, hk⟩ := Set.mem_iUnion.mp hx
    exact tet_subset_poly ℓ h A hA (X k) (hX k) hk

section disjoint

variable (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) {ι : Type*} (X : ι → Fin m → V) (fc : ι → φ)

lemma cone_face_eq (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k)) (k : ι) (s : Fin m → ℝ) :
    ℓ (fc k) (cpt A (X k) s) - ℓ (fc k) A = (∑ i, s i) * (h (fc k) - ℓ (fc k) A) := by
  rw [map_cpt, sum_mul]; simp only [hon k]; ring

lemma cone_face_lt (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hnot : ∀ k g, ℓ g A < h g → g ≠ fc k → ∃ i, ℓ g (X k i) < h g)
    (k : ι) (s : Fin m → ℝ) (hs : ∀ i, 0 < s i) (g : φ) (hg : ℓ g A < h g) (hne : g ≠ fc k) :
    ℓ g (cpt A (X k) s) - ℓ g A < (∑ i, s i) * (h g - ℓ g A) := by
  obtain ⟨i0, hi0⟩ := hnot k g hg hne
  rw [map_cpt, sum_mul]
  have : ∑ i, s i * (ℓ g (X k i) - ℓ g A) < ∑ i, s i * (h g - ℓ g A) :=
    sum_lt_sum (fun i _ => mul_le_mul_of_nonneg_left (by linarith [hX k i g]) (hs i).le)
      ⟨i0, mem_univ _, mul_lt_mul_of_pos_left (by linarith) (hs i0)⟩
  linarith

/-- **Disjoint interiors**: no point has positive coordinates in the cones of two different simplices. Simplices on one face:
the ray meets the face in a point of both relative interiors; on two faces `f ≠ g`: the gauges of `f` and `g` would each be
strictly smaller than the other. -/
theorem coning_disjoint (hm : 0 < m)
    (hfar : ∀ k, ℓ (fc k) A < h (fc k)) (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k))
    (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hnot : ∀ k g, ℓ g A < h g → g ≠ fc k → ∃ i, ℓ g (X k i) < h g)
    (hrel : ∀ k k', fc k = fc k' → ∀ y, y ∈ relint (X k) → y ∈ relint (X k') → k = k')
    {k k' : ι} {x : V} (h1 : x ∈ scone A (X k)) (h2 : x ∈ scone A (X k')) : k = k' := by
  obtain ⟨s, hs, rfl⟩ := h1
  obtain ⟨s', hs', he⟩ := h2
  by_cases hf : fc k = fc k'
  · have e1 := cone_face_eq ℓ h A X fc hon k s
    have e2 := cone_face_eq ℓ h A X fc hon k' s'
    rw [← he, ← hf] at e2
    have hc := hfar k
    have hS : ∑ i, s i = ∑ i, s' i := by
      have : (∑ i, s i) * (h (fc k) - ℓ (fc k) A) = (∑ i, s' i) * (h (fc k) - ℓ (fc k) A) := by rw [← e1, ← e2]
      exact mul_right_cancel₀ (by linarith) this
    have hne : (univ : Finset (Fin m)).Nonempty := ⟨⟨0, hm⟩, mem_univ _⟩
    have hSpos : 0 < ∑ i, s i := sum_pos (fun i _ => hs i) hne
    have hsum : ∑ i, s i • X k i = ∑ i, s' i • X k' i := by
      have := he
      simp only [cpt, sum_smul_sub, ← hS] at this
      exact sub_left_inj.mp (add_left_cancel this)
    refine hrel k k' hf ((∑ i, s i)⁻¹ • ∑ i, s i • X k i) ?_ ?_
    · refine ⟨fun i => (∑ i, s i)⁻¹ * s i, fun i => mul_pos (inv_pos.mpr hSpos) (hs i), ?_, ?_⟩
      · rw [← mul_sum, inv_mul_cancel₀ hSpos.ne']
      · rw [smul_sum]; simp only [smul_smul]
    · refine ⟨fun i => (∑ i, s i)⁻¹ * s' i, fun i => mul_pos (inv_pos.mpr hSpos) (hs' i), ?_, ?_⟩
      · rw [← mul_sum, ← hS, inv_mul_cancel₀ hSpos.ne']
      · rw [hsum, smul_sum]; simp only [smul_smul]
  · exfalso
    have a1 := cone_face_eq ℓ h A X fc hon k s
    have a2 := cone_face_eq ℓ h A X fc hon k' s'
    have b1 := cone_face_lt ℓ h A X fc hX hnot k s hs (fc k') (hfar k') (Ne.symm hf)
    have b2 := cone_face_lt ℓ h A X fc hX hnot k' s' hs' (fc k) (hfar k) hf
    rw [← he] at a2 b2
    have c1 := hfar k
    have c2 := hfar k'
    have d1 : (∑ i, s' i) * (h (fc k') - ℓ (fc k') A) < (∑ i, s i) * (h (fc k') - ℓ (fc k') A) := by linarith
    have d2 : (∑ i, s i) * (h (fc k) - ℓ (fc k) A) < (∑ i, s' i) * (h (fc k) - ℓ (fc k) A) := by linarith
    have := lt_of_mul_lt_mul_right d1 (by linarith)
    have := lt_of_mul_lt_mul_right d2 (by linarith)
    linarith

end disjoint

/-- **Not flat**: a simplex on a face not containing `A`, with affinely independent corners, spans a cone with independent
edges. -/
theorem cone_indep (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (f : φ) (hfar : ℓ f A < h f) (X : Fin m → V)
    (hon : ∀ i, ℓ f (X i) = h f)
    (haff : ∀ w : Fin m → ℝ, ∑ i, w i = 0 → ∑ i, w i • X i = 0 → ∀ i, w i = 0)
    (s : Fin m → ℝ) (hs : ∑ i, s i • (X i - A) = 0) : ∀ i, s i = 0 := by
  have h1 : ℓ f (∑ i, s i • (X i - A)) = (∑ i, s i) * (h f - ℓ f A) := by
    simp only [map_sum, map_smul, map_sub, smul_eq_mul, hon, sum_mul]
  rw [hs, map_zero] at h1
  have hS : ∑ i, s i = 0 := by
    rcases mul_eq_zero.mp h1.symm with h2 | h2
    · exact h2
    · linarith
  apply haff s hS
  have h3 := sum_smul_sub A X s
  rw [hS, zero_smul, sub_zero, hs] at h3
  exact h3.symm

end CornerVariants
