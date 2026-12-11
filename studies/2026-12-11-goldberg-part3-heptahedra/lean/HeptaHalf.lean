module

public import GoldbergRevisited.HexaPrism
public import GoldbergRevisited.Split

@[expose] public section

/-!
# Halves by a symmetry (Part III, the heptahedra)

Many of Goldberg's heptahedra are "½ of" a space-filler: a plane through a centre or an axis of symmetry cuts it into two
congruent parts. `fillsSpace_half`: if `Q` fills space, an isometry `σ` with `σ (σ z) = z` maps `Q` onto itself, and `σ`
exchanges the two sides of the plane `⟪n, z⟫ = d` (`⟪n, σ z⟫ − d = −(⟪n, z⟫ − d)`), then the half
`Q ∩ {⟪n, z⟫ ≤ d}` fills space: the other half is its image, and the two meet in the plane, which has no interior.
-/

namespace GoldbergRevisited

open Set MeasureTheory

theorem fillsSpace_half {Q : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q) (hQv : Convex ℝ Q)
    (σ : Space ≃ᵃⁱ[ℝ] Space) (hσQ : σ '' Q = Q) (hσσ : ∀ z, σ (σ z) = z) {n : Space} (hn : n ≠ 0) (d : ℝ)
    (hswap : ∀ z, inner ℝ n (σ z) - d = -(inner ℝ n z - d)) :
    FillsSpace (Q ∩ {z | inner ℝ n z ≤ d}) := by
  have hhalf : IsClosed {z : Space | inner ℝ n z ≤ d} := isClosed_le (by fun_prop) continuous_const
  have hconv : Convex ℝ {z : Space | inner ℝ n z ≤ d} :=
    convex_halfSpace_le (f := fun z => inner ℝ n z) ⟨fun x y => inner_add_right _ _ _, fun r x => real_inner_smul_right _ _ _⟩ _
  have himg : σ '' (Q ∩ {z | inner ℝ n z ≤ d}) = Q ∩ {z | d ≤ inner ℝ n z} := by
    ext z
    constructor
    · rintro ⟨y, ⟨hyQ, hy⟩, rfl⟩
      refine ⟨by rw [← hσQ]; exact ⟨y, hyQ, rfl⟩, ?_⟩
      simp only [Set.mem_ofPred_eq] at hy ⊢
      have := hswap y; linarith
    · rintro ⟨hzQ, hz⟩
      refine ⟨σ z, ⟨by rw [← hσQ]; exact ⟨z, hzQ, rfl⟩, ?_⟩, hσσ z⟩
      simp only [Set.mem_ofPred_eq] at hz ⊢
      have := hswap z; linarith
  refine fillsSpace_of_split2 hQ σ (hQc.inter_right hhalf) (hQv.inter hconv) inter_subset_left ?_ ?_ ?_
  · rw [himg]; exact inter_subset_left
  · intro z hz
    rcases le_total (inner ℝ n z) d with hle | hge
    · left; exact ⟨hz, hle⟩
    · right; rw [himg]; exact ⟨hz, hge⟩
  · rw [himg, Set.disjoint_iff]
    intro z ⟨h1, h2⟩
    have hm : z ∈ interior {z : Space | inner ℝ n z ≤ d} ∩ interior {z : Space | d ≤ inner ℝ n z} :=
      ⟨interior_mono inter_subset_right h1, interior_mono inter_subset_right h2⟩
    rw [← interior_inter] at hm
    have hz : z ∈ interior (plane n d) := interior_mono (fun w (hw : w ∈ {z : Space | inner ℝ n z ≤ d} ∩ {z | d ≤ inner ℝ n z}) =>
      (le_antisymm hw.1 hw.2 : inner ℝ n w = d)) hm
    rw [interior_eq_empty_of_null (volume_plane hn d)] at hz
    exact hz

end GoldbergRevisited
