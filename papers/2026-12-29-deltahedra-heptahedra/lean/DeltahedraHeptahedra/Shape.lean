/-
The heptahedra of the deltahedra: the shape of a piece (Lemma 3, the "if" directions), 1 January 2027.

In a Euclidean space of dimension 3:
* `exists_linearIsometry`: two tetrahedra `O, X₀, X₁, X₂` and `O', Y₀, Y₁, Y₂` (edges from `O` independent) with the same
  six edge lengths are related by a motion `x ↦ O' + L (x − O)`, `L` a linear isometry (mirror images allowed).
* `image_cutTet`: such a motion carries the piece of the first onto the piece of the second; `cutTet_perm`: the piece does
  not depend on the order of the three outer corners.
* `piece_congr_of_triples` (Lemma 3 (a), "if"): two tetrahedra with equilateral faces of the same edge opposite their kept
  corners, whose three distances from the kept corner agree as unordered triples, have congruent pieces (an isometry of
  the space carries one onto the other).
* `piece_mirror_of_two_equal` (Lemma 3 (b), "if"): if two of the three distances are equal, the piece has a mirror plane:
  an isometry, not the identity, equal to its own inverse, which fixes every point of the plane through `O`, the third
  corner and the midpoint of the opposite side, and carries the piece onto itself.

Reused, not reproved: `cutTet` of DICTO's #126 Lean (DICTOR-Master/heptahedra-carbon-cages-lean, commit 91f9b8f),
vendored in `DictoHeptahedra/`. With Claude (Anthropic).
-/
import DictoHeptahedra.Corollary

open scoped RealInnerProductSpace
open Module DictoHeptahedraProof

namespace DeltaHepta.Shape

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [Fact (finrank ℝ E = 3)]

/-- Equal edge lengths give equal inner products of the edges from the kept corner. -/
lemma inner_eq_of_dist {O O' : E} {X Y : Fin 3 → E} (hO : ∀ i, dist O (X i) = dist O' (Y i))
    (hX : ∀ i j, dist (X i) (X j) = dist (Y i) (Y j)) (i j : Fin 3) :
    ⟪X i - O, X j - O⟫ = ⟪Y i - O', Y j - O'⟫ := by
  have e1 := norm_sub_sq_real (X i - O) (X j - O)
  have e2 := norm_sub_sq_real (Y i - O') (Y j - O')
  have s1 : (X i - O) - (X j - O) = X i - X j := by abel
  have s2 : (Y i - O') - (Y j - O') = Y i - Y j := by abel
  rw [s1] at e1; rw [s2] at e2
  have d1 := hO i; have d2 := hO j; have d3 := hX i j
  rw [dist_eq_norm, dist_eq_norm, norm_sub_rev O, norm_sub_rev O'] at d1 d2
  rw [dist_eq_norm, dist_eq_norm] at d3
  rw [d1, d2, d3] at e1
  linarith

/-- **Equal edge lengths give a motion.** -/
theorem exists_linearIsometry {O O' : E} {X Y : Fin 3 → E} (hli : LinearIndependent ℝ (fun i => X i - O))
    (hO : ∀ i, dist O (X i) = dist O' (Y i)) (hX : ∀ i j, dist (X i) (X j) = dist (Y i) (Y j)) :
    ∃ L : E ≃ₗᵢ[ℝ] E, ∀ i, L (X i - O) = Y i - O' := by
  have hcard : Fintype.card (Fin 3) = finrank ℝ E := by
    rw [Fintype.card_fin]; exact (Fact.out : finrank ℝ E = 3).symm
  let b := basisOfLinearIndependentOfCardEqFinrank hli hcard
  have hb : ∀ i, b i = X i - O := fun i => by simp [b]
  let L₀ : E →ₗ[ℝ] E := b.constr ℝ (fun i => Y i - O')
  have hL : ∀ i, L₀ (X i - O) = Y i - O' := fun i => by rw [← hb i]; simp [L₀]
  have hg := inner_eq_of_dist hO hX
  have key : ∀ x y : E, ⟪L₀ x, L₀ y⟫ = ⟪x, y⟫ := by
    intro x y
    rw [← b.sum_repr x, ← b.sum_repr y]
    simp only [map_sum, map_smul, hb, hL, sum_inner, inner_sum, real_inner_smul_left, real_inner_smul_right, hg]
  let L₁ : E →ₗᵢ[ℝ] E := L₀.isometryOfInner key
  exact ⟨L₁.toLinearIsometryEquiv rfl, fun i => hL i⟩

/-- The piece, with its three outer corners indexed by `Fin 3`. -/
lemma mem_cutTet_iff (O : E) (X : Fin 3 → E) (x : E) :
    x ∈ cutTet O (X 0) (X 1) (X 2) ↔ ∃ l : Fin 3 → ℝ, (∀ i, 0 ≤ l i) ∧ ∑ i, l i ≤ 1 ∧ (∀ i, l i ≤ 2 / 3) ∧
      x = O + ∑ i, l i • (X i - O) := by
  constructor
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, hs, u1, u2, u3, rfl⟩
    refine ⟨![l₁, l₂, l₃], fun i => ?_, by simpa [Fin.sum_univ_three] using hs, fun i => ?_, ?_⟩
    · fin_cases i <;> simpa
    · fin_cases i <;> simpa
    · simp [Fin.sum_univ_three]; abel
  · rintro ⟨l, hl, hs, hu, rfl⟩
    refine ⟨l 0, l 1, l 2, hl 0, hl 1, hl 2, by simpa [Fin.sum_univ_three] using hs, hu 0, hu 1, hu 2, ?_⟩
    simp [Fin.sum_univ_three]; abel

/-- **A motion carries the piece onto the piece of the image.** -/
theorem image_cutTet (O O' : E) (X Y : Fin 3 → E) (L : E ≃ₗᵢ[ℝ] E) (hL : ∀ i, L (X i - O) = Y i - O') :
    (fun x => O' + L (x - O)) '' cutTet O (X 0) (X 1) (X 2) = cutTet O' (Y 0) (Y 1) (Y 2) := by
  ext y
  simp only [Set.mem_image, mem_cutTet_iff]
  constructor
  · rintro ⟨x, ⟨l, hl, hs, hu, rfl⟩, rfl⟩
    exact ⟨l, hl, hs, hu, by simp only [add_sub_cancel_left, map_sum, map_smul, hL]⟩
  · rintro ⟨l, hl, hs, hu, rfl⟩
    exact ⟨O + ∑ i, l i • (X i - O), ⟨l, hl, hs, hu, rfl⟩, by simp only [add_sub_cancel_left, map_sum, map_smul, hL]⟩

/-- **The piece does not depend on the order of its outer corners.** -/
theorem cutTet_perm (O : E) (X : Fin 3 → E) (σ : Equiv.Perm (Fin 3)) :
    cutTet O (X (σ 0)) (X (σ 1)) (X (σ 2)) = cutTet O (X 0) (X 1) (X 2) := by
  have h : ∀ (Z : Fin 3 → E) (τ : Equiv.Perm (Fin 3)),
      cutTet O (Z (τ 0)) (Z (τ 1)) (Z (τ 2)) ⊆ cutTet O (Z 0) (Z 1) (Z 2) := by
    intro Z τ x hx
    obtain ⟨l, hl, hs, hu, rfl⟩ := (mem_cutTet_iff O (Z ∘ τ) x).1 hx
    refine (mem_cutTet_iff O Z _).2 ⟨l ∘ τ.symm, fun i => hl _, ?_, fun i => hu _, ?_⟩
    · exact (Equiv.sum_comp τ.symm l).trans_le hs
    · rw [← Equiv.sum_comp τ (fun i => (l ∘ τ.symm) i • (Z i - O))]
      simp
  refine subset_antisymm (h X σ) ?_
  have e : cutTet O (X 0) (X 1) (X 2) = cutTet O ((X ∘ σ) (σ⁻¹ 0)) ((X ∘ σ) (σ⁻¹ 1)) ((X ∘ σ) (σ⁻¹ 2)) := by
    simp
  rw [e]
  exact h (X ∘ σ) σ⁻¹
/-- **Lemma 3 (a), "if"**: equilateral faces of the same edge `ℓ` and the same unordered triple of distances from the
kept corner give congruent pieces. -/
theorem piece_congr_of_triples (O O' : E) (X Y : Fin 3 → E) (ℓ : ℝ) (hli : LinearIndependent ℝ (fun i => X i - O))
    (hX : ∀ i j, i ≠ j → dist (X i) (X j) = ℓ) (hY : ∀ i j, i ≠ j → dist (Y i) (Y j) = ℓ) (σ : Equiv.Perm (Fin 3))
    (hd : ∀ i, dist O (X i) = dist O' (Y (σ i))) :
    ∃ φ : E → E, Isometry φ ∧ φ '' cutTet O (X 0) (X 1) (X 2) = cutTet O' (Y 0) (Y 1) (Y 2) := by
  have hXY : ∀ i j, dist (X i) (X j) = dist ((Y ∘ σ) i) ((Y ∘ σ) j) := by
    intro i j
    by_cases h : i = j
    · subst h; simp
    · rw [hX i j h]; exact (hY _ _ (fun e => h (σ.injective e))).symm
  obtain ⟨L, hL⟩ := exists_linearIsometry hli hd hXY
  refine ⟨fun x => O' + L (x - O), ?_, ?_⟩
  · refine Isometry.of_dist_eq fun x y => ?_
    rw [dist_eq_norm, dist_eq_norm, add_sub_add_left_eq_sub, ← map_sub, LinearIsometryEquiv.norm_map,
      sub_sub_sub_cancel_right]
  · rw [image_cutTet O O' X (Y ∘ σ) L hL]
    exact cutTet_perm O' Y σ

/-- **Lemma 3 (b), "if"**: if the kept corner is at equal distances from two corners of the equilateral face, the piece
has a mirror plane. -/
theorem piece_mirror_of_two_equal (O : E) (X : Fin 3 → E) (ℓ : ℝ) (hli : LinearIndependent ℝ (fun i => X i - O))
    (hX : ∀ i j, i ≠ j → dist (X i) (X j) = ℓ) (h01 : dist O (X 0) = dist O (X 1)) :
    ∃ φ : E → E, Isometry φ ∧ φ ≠ id ∧ (∀ x, φ (φ x) = x) ∧
      (∀ s t : ℝ, φ (O + s • (X 2 - O) + t • ((1 / 2 : ℝ) • ((X 0 - O) + (X 1 - O)))) =
        O + s • (X 2 - O) + t • ((1 / 2 : ℝ) • ((X 0 - O) + (X 1 - O)))) ∧
      φ '' cutTet O (X 0) (X 1) (X 2) = cutTet O (X 0) (X 1) (X 2) := by
  let σ : Equiv.Perm (Fin 3) := Equiv.swap 0 1
  have hd : ∀ i, dist O (X i) = dist O (X (σ i)) := by
    intro i; fin_cases i
    · simpa [σ] using h01
    · simpa [σ] using h01.symm
    · simp [σ, Equiv.swap_apply_of_ne_of_ne]
  have hXY : ∀ i j, dist (X i) (X j) = dist ((X ∘ σ) i) ((X ∘ σ) j) := by
    intro i j
    by_cases h : i = j
    · subst h; simp
    · rw [hX i j h]; exact (hX _ _ (fun e => h (σ.injective e))).symm
  obtain ⟨L, hL⟩ := exists_linearIsometry hli hd hXY
  have L0 : L (X 0 - O) = X 1 - O := by simpa [σ] using hL 0
  have L1 : L (X 1 - O) = X 0 - O := by simpa [σ] using hL 1
  have L2 : L (X 2 - O) = X 2 - O := by simpa [σ, Equiv.swap_apply_of_ne_of_ne] using hL 2
  have hne : X 0 ≠ X 1 := by
    intro e
    have := hli.injective.ne (show (0 : Fin 3) ≠ 1 by decide)
    exact this (by simp [e])
  -- L ∘ L fixes a basis, so it is the identity
  have hcard : Fintype.card (Fin 3) = finrank ℝ E := by
    rw [Fintype.card_fin]; exact (Fact.out : finrank ℝ E = 3).symm
  let b := basisOfLinearIndependentOfCardEqFinrank hli hcard
  have hb : ∀ i, b i = X i - O := fun i => by simp [b]
  have LL : ∀ v, L (L v) = v := by
    have : (L.toLinearEquiv.toLinearMap ∘ₗ L.toLinearEquiv.toLinearMap) = LinearMap.id := by
      refine b.ext fun i => ?_
      fin_cases i <;> simp [hb, L0, L1, L2]
    intro v; exact congrArg (fun f : E →ₗ[ℝ] E => f v) this
  refine ⟨fun x => O + L (x - O), ?_, ?_, ?_, ?_, ?_⟩
  · refine Isometry.of_dist_eq fun x y => ?_
    rw [dist_eq_norm, dist_eq_norm, add_sub_add_left_eq_sub, ← map_sub, LinearIsometryEquiv.norm_map,
      sub_sub_sub_cancel_right]
  · intro e
    have := congrFun e (X 0)
    simp only [L0, id_eq] at this
    exact hne (by rw [← this]; abel)
  · intro x; simp [LL]
  · intro s t
    show O + L (_ - O) = _
    rw [show O + s • (X 2 - O) + t • ((1 / 2 : ℝ) • ((X 0 - O) + (X 1 - O))) - O =
      s • (X 2 - O) + t • ((1 / 2 : ℝ) • ((X 0 - O) + (X 1 - O))) by abel]
    simp only [map_add, map_smul, L0, L1, L2]
    module
  · rw [image_cutTet O O X (X ∘ σ) L hL]
    exact cutTet_perm O X σ

end DeltaHepta.Shape
