import CornerVariants.Coning

/-!
# #126's face split is a triangulation (the coning lemma inside a face)

#126 splits a face that is not a triangle at its centre into triangles over its edges. Here, for any face `f` of a polytope
`P = {x | ℓ g x ≤ h g}` and any point `c` of the face on no other face plane, with the edges of the face given as segments
`v e, v' e` (on `f` and on the neighbouring face `fe e`): if every point of `P` on `f` and on another face lies on one of these
segments, the triangles `c, v e, v' e` cover the face (`fan_cover`); if moreover each edge lies on no third face and each
neighbouring face carries one edge, their relative interiors do not meet (`fan_disjoint`). Both are `coning_eq_union` and
`coning_disjoint` (Coning.lean) applied to the face as a polytope of its own (`faceL`, `faceH`), with segments as simplices.

With Claude (Anthropic).
-/

namespace CornerVariants

open Finset

variable {V : Type*} [AddCommGroup V] [Module ℝ V] {φ : Type*}

/-- The face planes of the face `f` as a polytope of its own: those of `P` and `ℓ f ≥ h f`. -/
def faceL (ℓ : φ → V →ₗ[ℝ] ℝ) (f : φ) : Option φ → V →ₗ[ℝ] ℝ
  | none => -ℓ f
  | some g => ℓ g

def faceH (h : φ → ℝ) (f : φ) : Option φ → ℝ
  | none => -h f
  | some g => h g

lemma mem_face_poly {ℓ : φ → V →ₗ[ℝ] ℝ} {h : φ → ℝ} {f : φ} {y : V} :
    y ∈ poly (faceL ℓ f) (faceH h f) ↔ y ∈ poly ℓ h ∧ ℓ f y = h f := by
  constructor
  · intro hy
    have h1 : -(ℓ f y) ≤ -(h f) := hy none
    exact ⟨fun g => hy (some g), le_antisymm (hy (some f)) (by linarith)⟩
  · rintro ⟨hy, hf⟩ (_ | g)
    · show -(ℓ f y) ≤ -(h f); linarith
    · exact hy g

lemma tet2_simplex3 (c a b : V) {y : V} (hy : y ∈ tet c ![a, b]) : y ∈ simplex ![c, a, b] := by
  obtain ⟨s, hs0, hs1, rfl⟩ := hy
  have h0 := hs0 0
  have h1 := hs0 1
  rw [Fin.sum_univ_two] at hs1
  refine ⟨![1 - (s 0 + s 1), s 0, s 1], ?_, ?_, ?_⟩
  · intro i; fin_cases i
    · show 0 ≤ 1 - (s 0 + s 1); linarith
    · exact h0
    · exact h1
  · rw [Fin.sum_univ_three]; show 1 - (s 0 + s 1) + s 0 + s 1 = 1; ring
  · rw [Fin.sum_univ_three]
    show c + ∑ i, s i • (![a, b] i - c) = (1 - (s 0 + s 1)) • c + s 0 • a + s 1 • b
    rw [Fin.sum_univ_two]
    show c + (s 0 • (a - c) + s 1 • (b - c)) = _
    module

lemma relint3_scone (c a b : V) {y : V} (hy : y ∈ relint ![c, a, b]) : y ∈ scone c ![a, b] := by
  obtain ⟨w, hw, hw1, rfl⟩ := hy
  rw [Fin.sum_univ_three] at hw1
  refine ⟨![w 1, w 2], ?_, ?_⟩
  · intro i; fin_cases i
    · exact hw 1
    · exact hw 2
  · rw [Fin.sum_univ_three]
    show w 0 • c + w 1 • a + w 2 • b = c + ∑ i, ![w 1, w 2] i • (![a, b] i - c)
    rw [Fin.sum_univ_two]
    show w 0 • c + w 1 • a + w 2 • b = c + (w 1 • (a - c) + w 2 • (b - c))
    have : w 0 = 1 - w 1 - w 2 := by linarith
    rw [this]; module

/-- **The fan covers the face.** -/
theorem fan_cover [Fintype φ] (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (hbdd : ∀ v : V, (∀ f, ℓ f v ≤ 0) → v = 0)
    (f : φ) (c : V) (hcP : c ∈ poly ℓ h) (hcf : ℓ f c = h f)
    {ε : Type*} [Nonempty ε] (v v' : ε → V)
    (hvP : ∀ e, v e ∈ poly ℓ h ∧ v' e ∈ poly ℓ h) (hvf : ∀ e, ℓ f (v e) = h f ∧ ℓ f (v' e) = h f)
    (hedge : ∀ g, g ≠ f → ∀ y ∈ poly ℓ h, ℓ f y = h f → ℓ g y = h g → ∃ e, y ∈ simplex ![v e, v' e])
    {y : V} (hy : y ∈ poly ℓ h) (hyf : ℓ f y = h f) : ∃ e, y ∈ simplex ![c, v e, v' e] := by
  have hU := coning_eq_union (faceL ℓ f) (faceH h f) c (mem_face_poly.mpr ⟨hcP, hcf⟩)
    (fun u hu => hbdd u (fun g => hu (some g))) (fun e => ![v e, v' e])
    (by
      intro e i; fin_cases i
      · exact mem_face_poly.mpr ⟨(hvP e).1, (hvf e).1⟩
      · exact mem_face_poly.mpr ⟨(hvP e).2, (hvf e).2⟩)
    (by
      rintro (_ | g) hfar z hz hzg
      · exfalso; have : -(ℓ f c) < -(h f) := hfar; linarith
      · have hfar' : ℓ g c < h g := hfar
        have hgf : g ≠ f := by rintro rfl; linarith
        obtain ⟨hzP, hzf⟩ := mem_face_poly.mp hz
        exact hedge g hgf z hzP hzf hzg)
  have hmem : y ∈ poly (faceL ℓ f) (faceH h f) := mem_face_poly.mpr ⟨hy, hyf⟩
  rw [hU] at hmem
  obtain ⟨e, he⟩ := Set.mem_iUnion.mp hmem
  exact ⟨e, tet2_simplex3 c (v e) (v' e) he⟩

/-- **The fan triangles have disjoint relative interiors.** -/
theorem fan_disjoint (ℓ : φ → V →ₗ[ℝ] ℝ) (h : φ → ℝ) (f : φ) (c : V) (hcf : ℓ f c = h f)
    (hc : ∀ g, g ≠ f → ℓ g c < h g)
    {ε : Type*} (v v' : ε → V) (fe : ε → φ)
    (hvP : ∀ e, v e ∈ poly ℓ h ∧ v' e ∈ poly ℓ h) (hvf : ∀ e, ℓ f (v e) = h f ∧ ℓ f (v' e) = h f)
    (hve : ∀ e, ℓ (fe e) (v e) = h (fe e) ∧ ℓ (fe e) (v' e) = h (fe e)) (hfe : ∀ e, fe e ≠ f)
    (hinj : Function.Injective fe)
    (hthird : ∀ e g, g ≠ f → g ≠ fe e → ℓ g (v e) < h g ∨ ℓ g (v' e) < h g)
    {e e' : ε} {y : V} (h1 : y ∈ relint ![c, v e, v' e]) (h2 : y ∈ relint ![c, v e', v' e']) : e = e' := by
  refine coning_disjoint (faceL ℓ f) (faceH h f) c (fun e => ![v e, v' e]) (fun e => some (fe e)) (by norm_num)
    (fun e => (hc (fe e) (hfe e) : ℓ (fe e) c < h (fe e)))
    (by
      intro e i; fin_cases i
      · exact (hve e).1
      · exact (hve e).2)
    (by
      intro e i; fin_cases i
      · exact mem_face_poly.mpr ⟨(hvP e).1, (hvf e).1⟩
      · exact mem_face_poly.mpr ⟨(hvP e).2, (hvf e).2⟩)
    (by
      rintro e (_ | g) hfar hne
      · exfalso; have : -(ℓ f c) < -(h f) := hfar; linarith
      · have hfar' : ℓ g c < h g := hfar
        have hgf : g ≠ f := by rintro rfl; linarith
        have hge : g ≠ fe e := fun hh => hne (by rw [hh])
        rcases hthird e g hgf hge with h3 | h3
        · exact ⟨0, h3⟩
        · exact ⟨1, h3⟩)
    (fun e e' he _ _ _ => hinj (Option.some_injective _ he))
    (relint3_scone c (v e) (v' e) h1) (relint3_scone c (v e') (v' e') h2)

end CornerVariants
