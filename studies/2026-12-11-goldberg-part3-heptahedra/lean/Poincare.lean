module

public import Mathlib.Topology.Homotopy.Lifting

@[expose] public section

/-! Poincare's polygon theorem, step 1 (Goldberg Revisited Part III, decision 1; 12 Dec 2026).

A covering map onto a simply connected, locally path-connected space from a connected space is injective:
lift the identity through the covering (unique lifting for simply connected sources) to a section `s`; then
`s ∘ p` and `id` both lift `p` and agree at one point, so they are equal (unique lifting from connected spaces).
With Claude (Anthropic). -/

namespace GoldbergRevisited

theorem covering_injective_of_simplyConnected {E X : Type*} [TopologicalSpace E] [TopologicalSpace X]
    {p : E → X} (cov : IsCoveringMap p) [SimplyConnectedSpace X] [LocallyPathConnectedSpace X]
    [PreconnectedSpace E] : Function.Injective p := by
  intro e₁ e₂ h
  obtain ⟨s, ⟨hs0, hs⟩, -⟩ := cov.existsUnique_continuousMap_lifts (ContinuousMap.id X) (p e₁) e₁ rfl
  have key : (s ∘ p) = id := by
    refine cov.eq_of_comp_eq (s.continuous.comp cov.continuous) continuous_id ?_ e₁ ?_
    · funext e
      have := congrFun hs (p e)
      simpa using this
    · simpa using hs0
  calc e₁ = s (p e₁) := (congrFun key e₁).symm
    _ = s (p e₂) := by rw [h]
    _ = e₂ := congrFun key e₂

end GoldbergRevisited
