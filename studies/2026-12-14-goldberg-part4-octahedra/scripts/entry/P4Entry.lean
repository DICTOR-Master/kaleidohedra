module

public import GoldbergRevisited.Statement4
public import GoldbergRevisited.P4Bee
public import GoldbergRevisited.P4Bipyramid
public import GoldbergRevisited.P4CapHalves
public import GoldbergRevisited.P4Cell12
public import GoldbergRevisited.P4Cell12Asym
public import GoldbergRevisited.P4Cell13
public import GoldbergRevisited.P4Cell13Third
public import GoldbergRevisited.P4Cell16
public import GoldbergRevisited.P4Cell16Twelfths
public import GoldbergRevisited.P4Frame
public import GoldbergRevisited.P4Fused
public import GoldbergRevisited.P4Gable
public import GoldbergRevisited.P4HexHalves
public import GoldbergRevisited.P4HexPrisms
public import GoldbergRevisited.P4Images
public import GoldbergRevisited.P4ColJoins
public import GoldbergRevisited.P4Join21
public import GoldbergRevisited.P4Join21i
public import GoldbergRevisited.P4Pencil
public import GoldbergRevisited.P4PentaHalf
public import GoldbergRevisited.P4RD
public import GoldbergRevisited.P4Slice
public import GoldbergRevisited.P4Slice27
public import GoldbergRevisited.P4Slice3
public import GoldbergRevisited.P4Slice6
public import GoldbergRevisited.P4SqHoneycomb
public import GoldbergRevisited.P4Tod
public import GoldbergRevisited.P4Trap12V
public import GoldbergRevisited.P4TruncOct

@[expose] public section

/-!
# Part IV entry: the maps of the library as the functions of the statements

`hexF`, `pcMap`, `dE`, `p4hxA` (linear equivalences of the library) act as the explicit functions `hexMap`, `stretch111`,
`diagMap` and the turn-and-scale of `hexT` in `Statement4.lean`.
-/

namespace GoldbergRevisited

open Set

theorem hexF_image (S : Set Space) : (hexF : Space → Space) '' S = Octahedra.hexMap '' S := by
  congr 1; funext z; exact hexF_apply z

theorem pcMap_image (lam : ℝ) (hl : 0 < lam) (S : Set Space) : (pcMap lam hl : Space → Space) '' S = Octahedra.stretch111 lam '' S := by
  congr 1; funext z
  rw [pcMap, circE_apply]
  ext i; fin_cases i <;> simp [circL_apply, Octahedra.stretch111] <;> ring_nf <;> simp

theorem dE_fun {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0) : (dE ha hc : Space → Space) = Octahedra.diagMap a c :=
  funext fun z => dE_apply ha hc z

theorem hexT_eq (h : ℝ) : hexT h = Octahedra.hexT h := by
  unfold hexT Octahedra.hexT
  congr 1
  · funext z; rw [p4hxA_apply]; rfl
  all_goals rfl

end GoldbergRevisited
