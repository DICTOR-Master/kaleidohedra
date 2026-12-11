module

public import GoldbergRevisited.HeptaHalf

@[expose] public section

/-!
# Goldberg's 7-XVI (Part III): every half of a parallelepiped by a plane through its centre fills space

Goldberg 1978, Section 4: "A rhombohedron (a rhombic prism, which may be a rectangular parallelepiped or a cube) has a
center of symmetry. A plane through this center divides the rhombohedron into two congruent space-fillers. … If it cuts
all six faces, then two congruent heptahedra are formed, shown as 7-XVI." Here for every parallelepiped `Q` (corner `o`,
edges `a`, `b`, `e` with `rdet a b e ≠ 0`) and every plane through its centre `c` (normal `n ≠ 0`): the half
`Q ∩ {⟪n, z − c⟫ ≤ 0}` fills space (`goldberg7XVI_fillsSpace`). The other half is its image under the point reflection
at `c`, which maps `Q` onto itself; the two halves meet in the plane, which has no interior, and the parallelepiped fills
space (`parallelepiped_fillsSpace`, Part II), so the split lemma applies. (That the half has seven faces exactly when the
plane cuts all six faces of `Q` is counted on the exact pieces, not here.)
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- the parallelepiped with corner `o` and edges `a`, `b`, `e` -/
def ppd (o a b e : Space) : Set Space :=
  convexHull ℝ {o, o + a, o + a + b, o + b, o + e, o + a + e, o + a + b + e, o + b + e}

/-- its centre -/
noncomputable def ppdCentre (o a b e : Space) : Space := o + (1 / 2 : ℝ) • (a + b + e)

/-- **7-XVI**: the half of a parallelepiped on one side of a plane through its centre -/
def goldberg7XVI (o a b e n : Space) : Set Space :=
  ppd o a b e ∩ {z | inner ℝ n (z - ppdCentre o a b e) ≤ 0}

theorem pointReflection_ppdCentre (o a b e z : Space) :
    AffineIsometryEquiv.pointReflection ℝ (ppdCentre o a b e) z = (2 : ℝ) • o + a + b + e - z := by
  rw [AffineIsometryEquiv.pointReflection_apply, vsub_eq_sub, vadd_eq_add, ppdCentre]; module

theorem ppd_pointReflection (o a b e : Space) :
    AffineIsometryEquiv.pointReflection ℝ (ppdCentre o a b e) '' ppd o a b e = ppd o a b e := by
  set σ := AffineIsometryEquiv.pointReflection ℝ (ppdCentre o a b e)
  set S : Set Space := {o, o + a, o + a + b, o + b, o + e, o + a + e, o + a + b + e, o + b + e}
  have key : ∀ z ∈ S, σ z ∈ S := by
    intro z hz
    simp only [S, Set.mem_insert_iff, Set.mem_singleton_iff] at hz ⊢
    rcases hz with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp only [σ, pointReflection_ppdCentre]
    · right; right; right; right; right; right; left; module
    · right; right; right; right; right; right; right; module
    · right; right; right; right; left; module
    · right; right; right; right; right; left; module
    · right; right; left; module
    · right; right; right; left; module
    · left; module
    · right; left; module
  have hinv : ∀ z, σ (σ z) = z := fun z => by simp only [σ, pointReflection_ppdCentre]; module
  have hS : σ '' S = S := by
    apply Set.Subset.antisymm
    · rintro _ ⟨z, hz, rfl⟩; exact key z hz
    · intro z hz; exact ⟨σ z, key z hz, hinv z⟩
  rw [ppd, image_hull, hS]

/-- **Goldberg's 7-XVI fills space**, for every parallelepiped and every plane through its centre. -/
theorem goldberg7XVI_fillsSpace (o a b e n : Space) (h : rdet a b e ≠ 0) (hn : n ≠ 0) :
    FillsSpace (goldberg7XVI o a b e n) := by
  set c := ppdCentre o a b e
  have hE : goldberg7XVI o a b e n = ppd o a b e ∩ {z | inner ℝ n z ≤ inner ℝ n c} := by
    ext z; simp only [goldberg7XVI, Set.mem_inter_iff, Set.mem_ofPred_eq, inner_sub_right, sub_nonpos, c]
  rw [hE]
  refine fillsSpace_half (parallelepiped_fillsSpace o a b e h) ((Set.toFinite _).isCompact_convexHull ℝ)
    (convex_convexHull ℝ _) (AffineIsometryEquiv.pointReflection ℝ c) (ppd_pointReflection o a b e)
    (fun z => by simp only [pointReflection_ppdCentre, c]; module) hn _ (fun z => ?_)
  rw [AffineIsometryEquiv.pointReflection_apply, vsub_eq_sub, vadd_eq_add, inner_add_right, inner_sub_right]; ring

/-- **Goldberg's 7-XVII** (½ of a rhombohedron): the half of the parallelepiped by the plane through its centre normal
to `a + b + e`, the 3-fold axis when the edges `a, b, e` have equal lengths and equal angles (a rhombohedron); it fills
space for every parallelepiped. -/
theorem goldberg7XVII_fillsSpace (o a b e : Space) (h : rdet a b e ≠ 0) :
    FillsSpace (goldberg7XVI o a b e (a + b + e)) := by
  refine goldberg7XVI_fillsSpace o a b e (a + b + e) h fun h0 => h ?_
  have hc : ∀ i, e i = -a i - b i := fun i => by
    have := congrArg (fun z : Space => z i) h0; simp at this; linarith
  simp only [rdet, hc]; ring

end GoldbergRevisited
