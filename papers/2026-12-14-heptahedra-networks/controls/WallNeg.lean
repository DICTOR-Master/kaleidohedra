import DictoHeptahedra.Ammann
namespace DictoHeptahedra.Shadow
open Real Lift Props Tied Walls
theorem wall_rhombohedron_neg : ∀ f ∈ faces, ∀ g ∈ faces, ∀ a ∈ f, ∀ b ∈ f, ∀ c ∈ f, ∀ d ∈ g,
    a ≠ b → a ∈ g → b ∈ g → c ∉ g → d ∉ f →
    (a.2 ≠ c.2 ∧ a.2 ≠ d.2 ∧ c.2 ≠ d.2) ∧
    (sc a ⬝ᵥ sc a = 2 + φ ∧ sc c ⬝ᵥ sc c = 2 + φ ∧ sc d ⬝ᵥ sc d = 2 + φ) ∧
    (√5 * (sc a ⬝ᵥ sc c) = 2 + φ ∧ √5 * (sc a ⬝ᵥ sc d) = 2 + φ ∧ √5 * (sc c ⬝ᵥ sc d) = 2 + φ) := by
  intro f hf g hg a ha b hb c hc d hd hab hag hbg hcg hdf
  have hac : a ≠ c := fun h => hcg (h ▸ hag)
  have had : a ≠ d := fun h => hdf (h ▸ ha)
  obtain ⟨hcd, h, hh, hch, hdh⟩ := wall_far f hf g hg c hc d hd (wall_two f hf g hg a ha b hb c hc ⟨hab, hag, hbg, hcg⟩) hcg hdf
  have hcd' : c ≠ (!d.1, d.2) := fun e => hcd (by rw [e])
  have e := (sc_adj hh hch hdh hcd').2
  rw [sc_flip, dotProduct_neg] at e
  refine ⟨⟨fun e => hac (mem_axes f hf a ha c hc e), fun e => had (mem_axes g hg a hag d hd e), hcd⟩,
    ⟨(sc_adj hf ha hc hac).1, (sc_adj hf hc ha hac.symm).1, (sc_adj hg hd hag had.symm).1⟩,
    (sc_adj hf ha hc hac).2, (sc_adj hg hag hd had).2, by linarith⟩

/-- **each face has three walls**: exactly three faces share exactly two corners with it -/

end DictoHeptahedra.Shadow
