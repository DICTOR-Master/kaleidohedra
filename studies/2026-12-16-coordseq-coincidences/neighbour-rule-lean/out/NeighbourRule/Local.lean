module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Basic
public import NeighbourRule.Window
public import NeighbourRule.L_fff
public import NeighbourRule.L_fft
public import NeighbourRule.L_ftf
public import NeighbourRule.L_ftt
public import NeighbourRule.L_tff
public import NeighbourRule.L_tft
public import NeighbourRule.L_ttf
public import NeighbourRule.L_ttt
public import NeighbourRule.U_fff
public import NeighbourRule.U_fft
public import NeighbourRule.U_ftf
public import NeighbourRule.U_ftt
public import NeighbourRule.U_tff
public import NeighbourRule.U_tft
public import NeighbourRule.U_ttf
public import NeighbourRule.U_ttt

@[expose] public section

/-!
# The sixteen local cases of the neighbour rule, together

`local_L`, `local_U`: for a lower / an upper atom and any three Hägg signs, the cells touch exactly at the places of the
network. With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

theorem local_L (s1 s2 s3 : Bool) (r : ℤ × ℤ × ℤ) :
    TouchN (PL (sgn s1) (sgn s2) (sgn s3)) r ↔ r ∈ nbrL s1 s2 s3 := by
  cases s1 <;> cases s2 <;> cases s3
  · exact local_L_fff r
  · exact local_L_fft r
  · exact local_L_ftf r
  · exact local_L_ftt r
  · exact local_L_tff r
  · exact local_L_tft r
  · exact local_L_ttf r
  · exact local_L_ttt r

theorem local_U (s1 s2 s3 : Bool) (r : ℤ × ℤ × ℤ) :
    TouchN (PU (sgn s1) (sgn s2) (sgn s3)) r ↔ r ∈ nbrU s1 s2 s3 := by
  cases s1 <;> cases s2 <;> cases s3
  · exact local_U_fff r
  · exact local_U_fft r
  · exact local_U_ftf r
  · exact local_U_ftt r
  · exact local_U_tff r
  · exact local_U_tft r
  · exact local_U_ttf r
  · exact local_U_ttt r

end StackingGeometry
