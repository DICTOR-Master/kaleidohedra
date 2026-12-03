module

public import Mathlib
public import LoopEquality.FarNeg20
public import LoopEquality.Rows20W_2_0
@[expose] public section

/-!
# Far rows at length 20, pattern (2, 1)

The far letters (2, 1) are the negations of (1, 2), so the far rows of the 96 orbit representatives are those of
pattern (1, 2) with the opposite sign (`rows_RA20_neg`, from the half-turn); no kernel computation.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

def RA20_2_1 : List (List ℤ) := RA20_1_2.map (List.map (fun z => -z))

theorem rows_RA20_2_1 : orb20.map (fun x => rowA20 T20_2_1 x.1) = RA20_2_1 :=
  rows_RA20_neg sg_neg_2_1 tabOK20_1_2 tabOK20_2_1 rows_RA20_1_2

end LoopEqualityProof
