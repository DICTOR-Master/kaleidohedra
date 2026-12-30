import CornerVariants.Growth

/-!
# Corollary 2: any point of a convex polyhedron, any split of the faces into triangles

`P = {x | ℓ f x ≤ h f}` bounded, `A` any point of `P`. Every face not containing `A` is split into triangles `X k` (on the
face `fc k`; covering the face; relative interiors disjoint; corners affinely independent). With `V` three-dimensional
(`hspan`) and each face a facet (`hfacet`: on face `f` there is a point of `P` off any other face `g`), `corollary2` gives:
the tetrahedra from `A` dissect `P` (union, and disjoint cone interiors), none is flat, and Theorem 1 applies: different
pieces have disjoint open parts, and the filled build of depth `d` contains `P` scaled by `2(d + 1)/3` about `A`.

With Claude (Anthropic).
-/

namespace CornerVariants

open DictoHeptahedra Finset

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*} {m : ℕ}

/-- A simplex spanning the space, on a facet `f`, does not lie on another facet `g` (both not containing `A`). -/
lemma not_on_two_faces (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (A : V) (X : Fin m → V) (f g : φ)
    (hf : ℓ f A < h f) (hon : ∀ i, ℓ f (X i) = h f) (hX : ∀ i, X i ∈ poly ℓ h)
    (hspan : ∀ v : V, ∃ s : Fin m → ℝ, v = ∑ i, s i • (X i - A))
    (hfacet : ∃ z ∈ poly ℓ h, ℓ f z = h f ∧ ℓ g z < h g) : ∃ i, ℓ g (X i) < h g := by
  by_contra H
  push Not at H
  have hg : ∀ i, ℓ g (X i) = h g := fun i => le_antisymm (hX i g) (H i)
  obtain ⟨z, -, hzf, hzg⟩ := hfacet
  obtain ⟨s, hs⟩ := hspan (z - A)
  have e1 : ℓ f (z - A) = (∑ i, s i) * (h f - ℓ f A) := by
    rw [hs]; simp only [map_sum, map_smul, map_sub, smul_eq_mul, hon, sum_mul]
  have e2 : ℓ g (z - A) = (∑ i, s i) * (h g - ℓ g A) := by
    rw [hs]; simp only [map_sum, map_smul, map_sub, smul_eq_mul, hg, sum_mul]
  rw [map_sub, hzf] at e1
  rw [map_sub] at e2
  have hS : ∑ i, s i = 1 := by
    have : (1 : ℝ) * (h f - ℓ f A) = (∑ i, s i) * (h f - ℓ f A) := by linarith
    exact (mul_right_cancel₀ (by linarith) this).symm
  rw [hS] at e2
  linarith

/-- **Corollary 2.** -/
theorem corollary2 [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    (A : V) (hA : A ∈ poly ℓ h)
    {ι : Type*} [Nonempty ι] (X : ι → Fin 3 → V) (fc : ι → φ)
    (hfar : ∀ k, ℓ (fc k) A < h (fc k))
    (hon : ∀ k i, ℓ (fc k) (X k i) = h (fc k)) (hX : ∀ k i, X k i ∈ poly ℓ h)
    (hcov : ∀ f, ℓ f A < h f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ∃ k, fc k = f ∧ y ∈ simplex (X k))
    (hrel : ∀ k k', fc k = fc k' → ∀ y, y ∈ relint (X k) → y ∈ relint (X k') → k = k')
    (haff : ∀ k, ∀ w : Fin 3 → ℝ, ∑ i, w i = 0 → ∑ i, w i • X k i = 0 → ∀ i, w i = 0)
    (hspan : ∀ k, ∀ v : V, ∃ s : Fin 3 → ℝ, v = ∑ i, s i • (X k i - A))
    (hfacet : ∀ f g, ℓ f A < h f → ℓ g A < h g → f ≠ g → ∃ z ∈ poly ℓ h, ℓ f z = h f ∧ ℓ g z < h g) :
    (poly ℓ h = ⋃ k, tet A (X k)) ∧
    (∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k') ∧
    (∀ k, ∀ s t r : ℝ, s • stp A (X k) 0 + t • stp A (X k) 1 + r • stp A (X k) 2 = 0 → s = 0 ∧ t = 0 ∧ r = 0) ∧
    (∀ (p p' : Piece ι) (x : V), x ∈ pieceOpen A X p → x ∈ pieceOpen A X p' → p = p') ∧
    (∀ (d : ℕ) (y : V), y ∈ poly ℓ h → ∀ μ : ℝ, 0 ≤ μ → μ ≤ 2 * (d + 1) / 3 →
      ∃ q : Piece ι, q.shell ≤ d ∧ A + μ • (y - A) ∈ pieceSet A X q) := by
  have hU : poly ℓ h = ⋃ k, tet A (X k) := coning_eq_union ℓ h A hA hbdd X hX
    (fun f hf y hy hyf => by obtain ⟨k, -, hk⟩ := hcov f hf y hy hyf; exact ⟨k, hk⟩)
  have hD : ∀ k k' x, x ∈ scone A (X k) → x ∈ scone A (X k') → k = k' := fun k k' x h1 h2 =>
    coning_disjoint ℓ h A X fc (by norm_num) hfar hon hX
      (fun k g hg hne => not_on_two_faces ℓ h A (X k) (fc k) g (hfar k) (hon k) (hX k) (hspan k)
        (hfacet (fc k) g (hfar k) hg (Ne.symm hne)))
      hrel h1 h2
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

end CornerVariants
