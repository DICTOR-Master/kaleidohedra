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

/-- the identity motion -/
def idI : RMotion := ⟨M3.one, ⟨0, 0, 0⟩, 1⟩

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

/-- `6 G⁻¹` and `3 G` as matrices -/
def gInvM : M3 := ⟨⟨6, 0, 0⟩, ⟨0, 2, 0⟩, ⟨0, 0, 9⟩⟩
def g3M : M3 := ⟨⟨3, 0, 0⟩, ⟨0, 9, 0⟩, ⟨0, 0, 2⟩⟩

/-- transpose -/
def M3.tr (A : M3) : M3 := M3.ofCols A.r0 A.r1 A.r2

/-- the inverse of a motion with `Lᵀ G L = G`: `x ↦ G⁻¹ Lᵀ G (x - T)` -/
def RMotion.inv (p : RMotion) : RMotion :=
  let A := gInvM.mul (p.N.tr.mul g3M)
  ⟨A.smul p.q, (A.app p.t).smul (-1), 18 * p.q * p.q⟩

/-- a bond face: not a triangle -/
def isBond (f : Face) : Bool := f.cls != 4

/-- one closure check across a bond face -/
def closeOneI (w : IWin) (σ : RMotion) (B : Cell) (f : Face) (p : RMotion) : Bool :=
  let m := (iKw w).comp σ
  let δ := m.ap f.nu
  let w' := iWnext w δ B
  let σ' := (iKw w').inv.comp ((RMotion.trans (δ.smul (-1))).comp (m.comp p))
  p.maps ⟨0, 0, 0⟩ f.nu && m.maps f.nu δ && iceWins.contains w' && iType w' == B &&
    (iSym B).any (fun s => s.same σ')

/-- the point `Z / d` lies strictly inside the image under `p` of the cell `B` (checked through the inverse) -/
def strictInMotion (B : Cell) (p : RMotion) (Z : V3) (d : ℕ) : Bool :=
  (p.comp p.inv).same idI && strictInImage B p.inv Z d

/-- the witness point two thirds of the way from the atom of `p`'s cell to the atom of `q`'s cell, as `Z / d` -/
def witness2 (p q : RMotion) : V3 × ℤ := ((p.t.smul q.q).add (q.t.smul (2 * p.q)), 3 * p.q * q.q)

/-- the witness normalised to a positive denominator -/
def witnessN (p q : RMotion) : V3 × ℕ :=
  let w := witness2 p q
  if 0 < w.2 then (w.1, w.2.toNat) else (w.1.smul (-1), (-w.2).toNat)

/-- **Exclusion of a placement `p` of `B` on the cell `A`**: some triangle face `t` of `A` is such that every admitted
placement `q` of any ice cell `C` on `t` has its atom elsewhere than `p`'s and a point strictly inside both placed
cells. In a packing the copy covering `t` would overlap the copy placed by `p`. -/
def excluded (A B : Cell) (p : RMotion) : Bool :=
  A.faces.any fun t => t.cls == 4 && iceCells.all fun C => C.faces.all fun g' => (admitted t g').all fun q =>
    q.t.smul p.q != p.t.smul q.q && 0 < (witnessN p q).2 &&
      strictInMotion B p (witnessN p q).1 (witnessN p q).2 && strictInMotion C q (witnessN p q).1 (witnessN p q).2

/-- the checks for an admitted placement on the ice cells: across a bond face, closure for every window of `A`'s
cell and every keyed symmetry, or exclusion -/
def iceExtra (A B : Cell) (f _g : Face) (p : RMotion) : Bool :=
  !isBond f || excluded A B p ||
    (iceWins.filter fun w => iType w == A).all fun w => (iSym A).all fun σ => closeOneI w σ B f p

end KeyedStackings
