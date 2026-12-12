module

public import GoldbergRevisited.Statement

@[expose] public section

/-! Stretching a tiling (Goldberg Revisited Part III, 12 Dec 2026).

If `P` tiles space by the motions `g i`, and a linear equivalence `D` of space carries each motion `g i` to a motion
`g' i` (`D ∘ g i = g' i ∘ D`), then `D '' P` tiles space by the motions `g' i`. Used for 7-XVIII: all its motions are
diagonal sign matrices with translations, so the stretch `diag(p, q, a)` carries the normalised cell to every cell.
With Claude (Anthropic). -/

namespace GoldbergRevisited

open Set

theorem isTiling_conj {ι : Type} {P : Set Space} {g g' : ι → Space ≃ᵃⁱ[ℝ] Space} (D : Space ≃L[ℝ] Space)
    (hP : IsTiling P g) (hc : ∀ i z, D (g i z) = g' i (D z)) : IsTiling (D '' P) g' := by
  obtain ⟨⟨hPc, hPv, hPi⟩, hcount, hU, hdis, hfin⟩ := hP
  have himg : ∀ i, g' i '' (D '' P) = D '' (g i '' P) := by
    intro i
    rw [image_image, image_image]
    exact image_congr fun z _ => (hc i z).symm
  have hint : ∀ X : Set Space, interior (D '' X) = D '' interior X := fun X =>
    (D.toHomeomorph.image_interior X).symm
  refine ⟨⟨hPc.image D.continuous, hPv.linear_image (D : Space →ₗ[ℝ] Space), ?_⟩, hcount, ?_, ?_, ?_⟩
  · rw [hint]; exact hPi.image _
  · simp only [himg, ← image_iUnion, hU]
    exact image_univ_of_surjective D.surjective
  · intro i j hij
    rw [himg, himg, hint, hint]
    exact (disjoint_image_iff D.injective).mpr (hdis hij)
  · intro B hB
    have hB' : Bornology.IsBounded (D.symm '' B) :=
      (D.symm : Space →L[ℝ] Space).lipschitz.isBounded_image hB
    refine (hfin _ hB').subset ?_
    intro i hi
    obtain ⟨z, hz1, hz2⟩ := hi
    rw [himg] at hz1
    obtain ⟨w, hw, rfl⟩ := hz1
    exact ⟨w, hw, D w, hz2, D.symm_apply_apply w⟩

theorem fillsSpace_conj {ι : Type} {P : Set Space} {g g' : ι → Space ≃ᵃⁱ[ℝ] Space} (D : Space ≃L[ℝ] Space)
    (hP : IsTiling P g) (hc : ∀ i z, D (g i z) = g' i (D z)) : FillsSpace (D '' P) :=
  ⟨ι, g', isTiling_conj D hP hc⟩

end GoldbergRevisited
