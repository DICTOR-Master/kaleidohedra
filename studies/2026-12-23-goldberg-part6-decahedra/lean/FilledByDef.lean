module

public import GoldbergRevisited.Basic

@[expose] public section

/-! `FilledBy` as in the statement file of #134 v3 (goldberg-revisited-part2-lean), needed by the copied `HexaFill`. -/

namespace GoldbergRevisited

/-- **`n` copies of `P` fill `R`**: `n` isometric copies of `P` with pairwise disjoint interiors whose union is exactly
`R` (Goldberg's "`P` is 1/n of `R`") -/
def FilledBy (P : Set Space) (n : ℕ) (R : Set Space) : Prop :=
  ∃ g : Fin n → Space ≃ᵃⁱ[ℝ] Space, (⋃ i, g i '' P) = R ∧
    Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))

end GoldbergRevisited
