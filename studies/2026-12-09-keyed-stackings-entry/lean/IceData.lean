module

public import KeyedStackings.Contact
public import KeyedStackings.Statement

@[expose] public section

/-!
# Data of the global step for the ice cells: windows, canonical motions, keyed symmetries, bonds, the exclusion of
the eclipsed placements
-/

namespace KeyedStackings

/-- an ice window: an upper (`up`) or lower atom of layer `j`, and the positions (relative to layer `j`) of the layers
`j - 1, j + 1, j + 2` (upper atom) or `j - 2, j - 1, j + 1` (lower atom) -/
structure IWin where
  up : Bool
  r1 : ZMod 3
  r2 : ZMod 3
  r3 : ZMod 3
deriving DecidableEq

/-- the sixteen windows with their canonical motions -/
def iceKw : List (IWin × RMotion) := [
  (⟨true, 1, 1, 0⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 1, 1, 2⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 1, 2, 0⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 1, 2, 1⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 2, 1, 0⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 2, 1, 2⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 2, 2, 0⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨true, 2, 2, 1⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 0, 1, 1⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 0, 1, 2⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 0, 2, 1⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 0, 2, 2⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 1, 2, 1⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 1, 2, 2⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 2, 1, 1⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩),
  (⟨false, 2, 1, 2⟩, ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩)]

/-- the keyed symmetries of the cell cc -/
def iceSymCC : List RMotion := [
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩]

/-- the keyed symmetries of the cell hh -/
def iceSymHH : List RMotion := [
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩]

/-- the keyed symmetries of the cell hc -/
def iceSymHC : List RMotion := [
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩]

/-- the keyed symmetries of the cell ch -/
def iceSymCH : List RMotion := [
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩]

/-- the sixteen windows -/
def iceWins : List IWin := iceKw.map Prod.fst

/-- the canonical motion of a window -/
def iKw (w : IWin) : RMotion := ((iceKw.find? fun e => e.1 == w).map Prod.snd).getD idI

/-- the letters of a window's cell: its own layer's, then the other layer's (next for an upper atom, previous for a
lower atom); `true` = h -/
def iLetters (w : IWin) : Bool × Bool :=
  if w.up then (decide (w.r1 = w.r2), decide (w.r3 = 0)) else (decide (w.r2 = w.r3), decide (w.r1 = 0))


/-- the cell of a window -/
def iType (w : IWin) : Cell := iceCellOf (iLetters w)

/-- the keyed symmetries of a cell -/
def iSym (A : Cell) : List RMotion :=
  if A = iceCC then iceSymCC else if A = iceHH then iceSymHH else if A = iceHC then iceSymHC else iceSymCH

/-- the second letter of a cell -/
def secondH (B : Cell) : Bool := B == iceHH || B == iceCH

/-- the window of the neighbour across the bond `δ`, whose cell is `B` -/
def iWnext (w : IWin) (δ : V3) (B : Cell) : IWin :=
  if w.up then
    if δ.z < 0 then ⟨false, if secondH B then 0 else -w.r1, w.r1, w.r2⟩
    else ⟨false, w.r1 - w.r2, -w.r2, w.r3 - w.r2⟩
  else
    if 0 < δ.z then ⟨true, w.r2, w.r3, if secondH B then 0 else -w.r3⟩
    else ⟨true, w.r1 - w.r2, -w.r2, w.r3 - w.r2⟩

/-- one closure check across a bond face -/
def closeOneI (w : IWin) (σ : RMotion) (B : Cell) (f : Face) (p : RMotion) : Bool :=
  let m := (iKw w).comp σ
  let δ := m.ap f.nu
  let w' := iWnext w δ B
  let σ' := (iKw w').inv.comp ((RMotion.trans (δ.smul (-1))).comp (m.comp p))
  p.maps ⟨0, 0, 0⟩ f.nu && m.maps f.nu δ && iceWins.contains w' && iType w' == B &&
    (iSym B).any (fun s => s.same σ')

/-- the checks for an admitted placement on the ice cells: across a bond face, closure for every window of `A`'s
cell and every keyed symmetry, or exclusion -/
def iceExtra (A B : Cell) (f _g : Face) (p : RMotion) : Bool :=
  !isBond f || excluded A B p ||
    (iceWins.filter fun w => iType w == A).all fun w => (iSym A).all fun σ => closeOneI w σ B f p

end KeyedStackings
