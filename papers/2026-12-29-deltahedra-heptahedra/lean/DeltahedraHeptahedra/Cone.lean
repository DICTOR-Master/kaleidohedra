/-
The heptahedra of the deltahedra: the pieces fill each cone, and all of space (Theorem 1 (c)), 1 January 2027.

For a tetrahedron `O, X₁, X₂, X₃` (edges from `O` independent and spanning) let `cone` be the closed cone from `O` over the
face `X₁X₂X₃`. The translates of the piece `cutTet O X₁ X₂ X₃` by `i a + j b + k c` (a, b, c = two thirds of the edges
from `O`) and of its point reflection (the piece turned by a half-turn about the centre of its parallelepiped), over
natural numbers `i, j, k`, lie in the cone (`tile_sub_cone`), cover it (`cone_cover`), and two different tiles have
disjoint interiors (`tile_disjoint`, from Corollary 2 of #126). `space_tiling`: if the F cones of a solid from its centre
`O` cover space and have pairwise disjoint interiors, the tiles of all F cones cover space and two different tiles have
disjoint interiors: the filled builds, each containing the last, fill all of space without overlap.

The cone cover of each deltahedron (the F closed cones from `O` over its faces cover space, with disjoint interiors) is a
hypothesis here, as in `Counts`; it holds for every convex solid with `O` inside.

Reused, not reproved: `cutTet_eq_half1`, `half2_eq_refl`, `par_eq_union`, `corollary2`, `mem_tshift` of DICTO's #126 Lean
(DICTOR-Master/heptahedra-carbon-cages-lean, commit 91f9b8f), vendored in `DictoHeptahedra/`. With Claude (Anthropic).
-/
import DictoHeptahedra.Tiling

open Set DictoHeptahedraProof

namespace DeltaHepta.Cone

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

/-- The closed cone from `O` over the face `X₁X₂X₃`. -/
def cone (O X₁ X₂ X₃ : V) : Set V :=
  {x | ∃ l₁ l₂ l₃ : ℝ, 0 ≤ l₁ ∧ 0 ≤ l₂ ∧ 0 ≤ l₃ ∧ x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O)}

/-- The tile with natural coordinates `i, j, k`: the piece (`b = false`) or its point reflection (`b = true`),
translated by `i a + j b + k c`. -/
noncomputable def tile (O X₁ X₂ X₃ : V) (b : Bool) (i j k : ℕ) : Set V :=
  tshift (latv (stp O X₁) (stp O X₂) (stp O X₃) i j k)
    (if b then refl O (stp O X₁) (stp O X₂) (stp O X₃) '' cutTet O X₁ X₂ X₃ else cutTet O X₁ X₂ X₃)

/-- **Every tile lies in the cone.** -/
theorem tile_sub_cone (O X₁ X₂ X₃ : V) (b : Bool) (i j k : ℕ) : tile O X₁ X₂ X₃ b i j k ⊆ cone O X₁ X₂ X₃ := by
  intro x hx
  rw [tile, mem_tshift] at hx
  cases b
  · obtain ⟨l₁, l₂, l₃, h1, h2, h3, -, -, -, -, hx⟩ := hx
    refine ⟨l₁ + 2 / 3 * i, l₂ + 2 / 3 * j, l₃ + 2 / 3 * k, by positivity, by positivity, by positivity, ?_⟩
    have e : x = (x - latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) + latv (stp O X₁) (stp O X₂) (stp O X₃) i j k := by
      abel
    rw [e, hx]; simp only [latv, stp]; push_cast; module
  · obtain ⟨y, ⟨l₁, l₂, l₃, -, -, -, -, h1, h2, h3, rfl⟩, hy⟩ := hx
    refine ⟨2 / 3 * (1 + i) - l₁, 2 / 3 * (1 + j) - l₂, 2 / 3 * (1 + k) - l₃, ?_, ?_, ?_, ?_⟩
    · have : (0 : ℝ) ≤ i := by positivity
      linarith
    · have : (0 : ℝ) ≤ j := by positivity
      linarith
    · have : (0 : ℝ) ≤ k := by positivity
      linarith
    have e : x = (x - latv (stp O X₁) (stp O X₂) (stp O X₃) i j k) + latv (stp O X₁) (stp O X₂) (stp O X₃) i j k := by
      abel
    rw [e, ← hy]; simp only [latv, stp, DictoHeptahedraProof.refl]; push_cast; module

/-- **The tiles with natural coordinates cover the cone.** -/
theorem cone_cover (O X₁ X₂ X₃ : V) {x : V} (hx : x ∈ cone O X₁ X₂ X₃) :
    ∃ b : Bool, ∃ i j k : ℕ, x ∈ tile O X₁ X₂ X₃ b i j k := by
  obtain ⟨l₁, l₂, l₃, h1, h2, h3, rfl⟩ := hx
  set s := 3 / 2 * l₁
  set t := 3 / 2 * l₂
  set r := 3 / 2 * l₃
  have hs : 0 ≤ s := by positivity
  have ht : 0 ≤ t := by positivity
  have hr : 0 ≤ r := by positivity
  have hmem : O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O) -
      latv (stp O X₁) (stp O X₂) (stp O X₃) (⌊s⌋₊ : ℕ) (⌊t⌋₊ : ℕ) (⌊r⌋₊ : ℕ) ∈
      half1 O (stp O X₁) (stp O X₂) (stp O X₃) ∪ half2 O (stp O X₁) (stp O X₂) (stp O X₃) := by
    rw [← par_eq_union]
    refine ⟨s - ⌊s⌋₊, t - ⌊t⌋₊, r - ⌊r⌋₊, by linarith [Nat.floor_le hs], by linarith [Nat.lt_floor_add_one s],
      by linarith [Nat.floor_le ht], by linarith [Nat.lt_floor_add_one t], by linarith [Nat.floor_le hr],
      by linarith [Nat.lt_floor_add_one r], ?_⟩
    simp only [pt, latv, stp, s, t, r]; push_cast; module
  rcases hmem with h | h
  · refine ⟨false, ⌊s⌋₊, ⌊t⌋₊, ⌊r⌋₊, ?_⟩
    rw [tile, mem_tshift]; simp only [Bool.false_eq_true, ↓reduceIte]
    rw [cutTet_eq_half1]; simpa [stp] using h
  · refine ⟨true, ⌊s⌋₊, ⌊t⌋₊, ⌊r⌋₊, ?_⟩
    rw [tile, mem_tshift]; simp only [↓reduceIte, stp]
    rw [cutTet_eq_half1, ← half2_eq_refl]; simpa [stp] using h

variable [TopologicalSpace V] [IsTopologicalAddGroup V] [ContinuousSMul ℝ V]

/-- **Two different tiles of one cone have disjoint interiors** (Corollary 2 of #126). -/
theorem tile_disjoint (O X₁ X₂ X₃ : V)
    (hspan : ∀ x : V, ∃ l₁ l₂ l₃ : ℝ, x = O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O))
    (hind : ∀ l₁ l₂ l₃ : ℝ, l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O) = 0 → l₁ = 0 ∧ l₂ = 0 ∧ l₃ = 0)
    {b b' : Bool} {i j k i' j' k' : ℕ} (hne : (b, i, j, k) ≠ (b', i', j', k')) :
    Disjoint (interior (tile O X₁ X₂ X₃ b i j k)) (interior (tile O X₁ X₂ X₃ b' i' j' k')) := by
  obtain ⟨-, d11, d22, d12⟩ := corollary2 O X₁ X₂ X₃ hspan hind
  have cast_ne : (i, j, k) ≠ (i', j', k') → ((i : ℤ), (j : ℤ), (k : ℤ)) ≠ ((i' : ℤ), (j' : ℤ), (k' : ℤ)) := by
    intro h e; apply h; simp only [Prod.mk.injEq, Nat.cast_inj] at e ⊢; exact e
  cases b <;> cases b' <;> simp only [tile, Bool.false_eq_true, ↓reduceIte]
  · exact d11 _ _ _ _ _ _ (cast_ne (fun e => hne (congrArg (Prod.mk false) e)))
  · exact d12 _ _ _ _ _ _
  · exact (d12 _ _ _ _ _ _).symm
  · exact d22 _ _ _ _ _ _ (cast_ne (fun e => hne (congrArg (Prod.mk true) e)))

/-- **Theorem 1 (c), assembled**: if the cones from `O` over the faces `X f` of a solid cover space and have pairwise
disjoint interiors, the tiles of all cones (piece or turned piece, natural coordinates) cover space, and two different
tiles have disjoint interiors. -/
theorem space_tiling {ι : Type*} (O : V) (X : ι → V × V × V)
    (hcov : ∀ x : V, ∃ f, x ∈ cone O (X f).1 (X f).2.1 (X f).2.2)
    (hdisj : ∀ f g, f ≠ g →
      Disjoint (interior (cone O (X f).1 (X f).2.1 (X f).2.2)) (interior (cone O (X g).1 (X g).2.1 (X g).2.2)))
    (hspan : ∀ f, ∀ x : V, ∃ l₁ l₂ l₃ : ℝ,
      x = O + l₁ • ((X f).1 - O) + l₂ • ((X f).2.1 - O) + l₃ • ((X f).2.2 - O))
    (hind : ∀ f, ∀ l₁ l₂ l₃ : ℝ, l₁ • ((X f).1 - O) + l₂ • ((X f).2.1 - O) + l₃ • ((X f).2.2 - O) = 0 →
      l₁ = 0 ∧ l₂ = 0 ∧ l₃ = 0) :
    (∀ x : V, ∃ f, ∃ b : Bool, ∃ i j k : ℕ, x ∈ tile O (X f).1 (X f).2.1 (X f).2.2 b i j k) ∧
    (∀ f g : ι, ∀ b b' : Bool, ∀ i j k i' j' k' : ℕ, (f, b, i, j, k) ≠ (g, b', i', j', k') →
      Disjoint (interior (tile O (X f).1 (X f).2.1 (X f).2.2 b i j k))
        (interior (tile O (X g).1 (X g).2.1 (X g).2.2 b' i' j' k'))) := by
  refine ⟨fun x => ?_, fun f g b b' i j k i' j' k' hne => ?_⟩
  · obtain ⟨f, hf⟩ := hcov x
    obtain ⟨b, i, j, k, h⟩ := cone_cover _ _ _ _ hf
    exact ⟨f, b, i, j, k, h⟩
  · by_cases hfg : f = g
    · subst hfg
      exact tile_disjoint _ _ _ _ (hspan f) (hind f) (fun e => hne (congrArg (Prod.mk f) e))
    · exact (hdisj f g hfg).mono (interior_mono (tile_sub_cone _ _ _ _ _ _ _ _))
        (interior_mono (tile_sub_cone _ _ _ _ _ _ _ _))

end DeltaHepta.Cone
