module

public import KeyedStackings.IceData

@[expose] public section

/-!
# Data of the global step for the ice cells: bonds, neighbours within distance² 25/24, Farkas certificates
-/

namespace KeyedStackings

/-- the three nearest in-plane offsets of a position `d` relative to the own (units of `1/24`) -/
def iUpv (d : ZMod 3) : List V3 :=
  if d = 1 then [⟨12, 4, 0⟩, ⟨-12, 4, 0⟩, ⟨0, -8, 0⟩] else [⟨0, 8, 0⟩, ⟨12, -4, 0⟩, ⟨-12, -4, 0⟩]

/-- the four bonds of an atom with window `w`: the vertical one and the three sideways ones -/
def iBondVecs (w : IWin) : List V3 :=
  if w.up then ⟨0, 0, -18⟩ :: (iUpv w.r2).map (fun v => ⟨v.x, v.y, 6⟩)
  else ⟨0, 0, 18⟩ :: (iUpv w.r2).map (fun v => ⟨v.x, v.y, -6⟩)

/-- the position of layer `j + K` relative to the atom's layer `j` (within the window) -/
def iRel (w : IWin) (K : ℤ) : Option (ZMod 3) :=
  if w.up then
    if K = -1 then some w.r1 else if K = 0 then some 0 else if K = 1 then some w.r2 else if K = 2 then some w.r3 else none
  else
    if K = -2 then some w.r1 else if K = -1 then some w.r2 else if K = 0 then some 0 else if K = 1 then some w.r3
    else none

/-- the height of the atom of a window within its layer (units of `1/24`): `18` upper, `0` lower -/
def iBase (w : IWin) : ℤ := if w.up then 18 else 0

/-- `d` is the difference of two sites, the second at the origin with window `w` -/
def iSiteDiff (w : IWin) (d : V3) : Bool :=
  let z := iBase w + d.z
  (z % 24 == 0 || z % 24 == 18) &&
    match iRel w (z / 24) with
    | some r => decide ((12 : ℤ) ∣ d.y - 4 * (r.val : ℤ)) && decide ((24 : ℤ) ∣ d.x - 3 * d.y)
    | none => false

/-- the neighbours across the faces of the window's cell -/
def iFaceNbrs (w : IWin) : List V3 := (iType w).faces.map fun f => (iKw w).ap f.nu

/-- the sites within distance² 25/24 that are not neighbours across a face, with Farkas multipliers -/
def iceRedundant : List (IWin × V3 × List (ℕ × ℤ × ℕ)) := [
  (⟨true, 1, 1, 0⟩, ⟨-12, 4, -24⟩, [(0, 5, 3), (1, 0, 1), (7, 1, 1)]),
  (⟨true, 1, 1, 0⟩, ⟨0, -8, -24⟩, [(0, 5, 3), (1, 0, 1), (8, 1, 1)]),
  (⟨true, 1, 1, 0⟩, ⟨12, 4, -24⟩, [(0, 5, 3), (1, 0, 1), (9, 1, 1)]),
  (⟨true, 1, 1, 0⟩, ⟨-12, 4, 24⟩, [(1, 0, 1), (7, 1, 1), (10, 3, 5)]),
  (⟨true, 1, 1, 0⟩, ⟨0, -8, 24⟩, [(1, 0, 1), (8, 1, 1), (10, 3, 5)]),
  (⟨true, 1, 1, 0⟩, ⟨12, 4, 24⟩, [(1, 0, 1), (9, 1, 1), (10, 3, 5)]),
  (⟨true, 1, 1, 2⟩, ⟨-12, 4, -24⟩, [(0, 5, 3), (1, 0, 1), (7, 1, 1)]),
  (⟨true, 1, 1, 2⟩, ⟨0, -8, -24⟩, [(0, 5, 3), (1, 0, 1), (8, 1, 1)]),
  (⟨true, 1, 1, 2⟩, ⟨12, 4, -24⟩, [(0, 5, 3), (1, 0, 1), (9, 1, 1)]),
  (⟨true, 1, 2, 0⟩, ⟨-12, -4, 24⟩, [(0, 0, 1), (10, 1, 1), (13, 3, 5)]),
  (⟨true, 1, 2, 0⟩, ⟨0, 8, 24⟩, [(0, 0, 1), (11, 1, 1), (13, 3, 5)]),
  (⟨true, 1, 2, 0⟩, ⟨12, -4, 24⟩, [(1, 0, 1), (12, 1, 1), (13, 3, 5)]),
  (⟨true, 2, 1, 0⟩, ⟨-12, 4, 24⟩, [(0, 0, 1), (10, 1, 1), (13, 3, 5)]),
  (⟨true, 2, 1, 0⟩, ⟨0, -8, 24⟩, [(0, 0, 1), (11, 1, 1), (13, 3, 5)]),
  (⟨true, 2, 1, 0⟩, ⟨12, 4, 24⟩, [(1, 0, 1), (12, 1, 1), (13, 3, 5)]),
  (⟨true, 2, 2, 0⟩, ⟨-12, -4, -24⟩, [(0, 5, 3), (1, 0, 1), (7, 1, 1)]),
  (⟨true, 2, 2, 0⟩, ⟨0, 8, -24⟩, [(0, 5, 3), (1, 0, 1), (8, 1, 1)]),
  (⟨true, 2, 2, 0⟩, ⟨12, -4, -24⟩, [(0, 5, 3), (1, 0, 1), (9, 1, 1)]),
  (⟨true, 2, 2, 0⟩, ⟨-12, -4, 24⟩, [(1, 0, 1), (7, 1, 1), (10, 3, 5)]),
  (⟨true, 2, 2, 0⟩, ⟨0, 8, 24⟩, [(1, 0, 1), (8, 1, 1), (10, 3, 5)]),
  (⟨true, 2, 2, 0⟩, ⟨12, -4, 24⟩, [(1, 0, 1), (9, 1, 1), (10, 3, 5)]),
  (⟨true, 2, 2, 1⟩, ⟨-12, -4, -24⟩, [(0, 5, 3), (1, 0, 1), (7, 1, 1)]),
  (⟨true, 2, 2, 1⟩, ⟨0, 8, -24⟩, [(0, 5, 3), (1, 0, 1), (8, 1, 1)]),
  (⟨true, 2, 2, 1⟩, ⟨12, -4, -24⟩, [(0, 5, 3), (1, 0, 1), (9, 1, 1)]),
  (⟨false, 0, 1, 1⟩, ⟨-12, 4, -24⟩, [(10, 3, 5), (7, 1, 1), (8, 0, 1)]),
  (⟨false, 0, 1, 1⟩, ⟨0, -8, -24⟩, [(10, 3, 5), (7, 0, 1), (8, 1, 1)]),
  (⟨false, 0, 1, 1⟩, ⟨12, 4, -24⟩, [(10, 3, 5), (7, 0, 1), (9, 1, 1)]),
  (⟨false, 0, 1, 1⟩, ⟨-12, 4, 24⟩, [(7, 1, 1), (8, 0, 1), (0, 5, 3)]),
  (⟨false, 0, 1, 1⟩, ⟨0, -8, 24⟩, [(7, 0, 1), (8, 1, 1), (0, 5, 3)]),
  (⟨false, 0, 1, 1⟩, ⟨12, 4, 24⟩, [(7, 0, 1), (9, 1, 1), (0, 5, 3)]),
  (⟨false, 0, 1, 2⟩, ⟨-12, 4, -24⟩, [(13, 3, 5), (10, 1, 1), (11, 0, 1)]),
  (⟨false, 0, 1, 2⟩, ⟨0, -8, -24⟩, [(13, 3, 5), (10, 0, 1), (11, 1, 1)]),
  (⟨false, 0, 1, 2⟩, ⟨12, 4, -24⟩, [(13, 3, 5), (10, 0, 1), (12, 1, 1)]),
  (⟨false, 0, 2, 1⟩, ⟨-12, -4, -24⟩, [(13, 3, 5), (10, 1, 1), (11, 0, 1)]),
  (⟨false, 0, 2, 1⟩, ⟨0, 8, -24⟩, [(13, 3, 5), (10, 0, 1), (11, 1, 1)]),
  (⟨false, 0, 2, 1⟩, ⟨12, -4, -24⟩, [(13, 3, 5), (10, 0, 1), (12, 1, 1)]),
  (⟨false, 0, 2, 2⟩, ⟨-12, -4, -24⟩, [(10, 3, 5), (7, 1, 1), (8, 0, 1)]),
  (⟨false, 0, 2, 2⟩, ⟨0, 8, -24⟩, [(10, 3, 5), (7, 0, 1), (8, 1, 1)]),
  (⟨false, 0, 2, 2⟩, ⟨12, -4, -24⟩, [(10, 3, 5), (7, 0, 1), (9, 1, 1)]),
  (⟨false, 0, 2, 2⟩, ⟨-12, -4, 24⟩, [(7, 1, 1), (8, 0, 1), (0, 5, 3)]),
  (⟨false, 0, 2, 2⟩, ⟨0, 8, 24⟩, [(7, 0, 1), (8, 1, 1), (0, 5, 3)]),
  (⟨false, 0, 2, 2⟩, ⟨12, -4, 24⟩, [(7, 0, 1), (9, 1, 1), (0, 5, 3)]),
  (⟨false, 1, 2, 2⟩, ⟨-12, -4, 24⟩, [(11, 0, 1), (7, 1, 1), (0, 5, 3)]),
  (⟨false, 1, 2, 2⟩, ⟨0, 8, 24⟩, [(10, 0, 1), (8, 1, 1), (0, 5, 3)]),
  (⟨false, 1, 2, 2⟩, ⟨12, -4, 24⟩, [(10, 0, 1), (9, 1, 1), (0, 5, 3)]),
  (⟨false, 2, 1, 1⟩, ⟨-12, 4, 24⟩, [(11, 0, 1), (7, 1, 1), (0, 5, 3)]),
  (⟨false, 2, 1, 1⟩, ⟨0, -8, 24⟩, [(10, 0, 1), (8, 1, 1), (0, 5, 3)]),
  (⟨false, 2, 1, 1⟩, ⟨12, 4, 24⟩, [(10, 0, 1), (9, 1, 1), (0, 5, 3)])]

/-- the redundant near sites of a window -/
def iRedundant (w : IWin) : List V3 := (iceRedundant.filter fun e => e.1 == w).map fun e => e.2.1

/-- the Farkas check: multipliers `λᵢ = numᵢ / denᵢ ≥ 0` of faces `i` with `Σ λᵢ (K νᵢ) = d` and
`Σ λᵢ |νᵢ|² ≤ |d|²` (all scaled by the product of the denominators) -/
def farkasOK (w : IWin) (d : V3) (c : List (ℕ × ℤ × ℕ)) : Bool :=
  let L : ℤ := (c.map fun e => (e.2.2 : ℤ)).prod
  let nu (i : ℕ) : V3 := ((iType w).faces.getD i default).nu
  let lam (e : ℕ × ℤ × ℕ) : ℤ := e.2.1 * (L / e.2.2)
  decide (0 < L) && c.all (fun e => decide (0 ≤ e.2.1) && decide (0 < e.2.2) && decide ((e.2.2 : ℤ) ∣ L) &&
      (iKw w).maps (nu e.1) ((iKw w).ap (nu e.1))) &&
    (c.foldl (fun acc e => acc.add (((iKw w).ap (nu e.1)).smul (lam e))) ⟨0, 0, 0⟩ == d.smul L) &&
    decide ((c.map fun e => lam e * (nu e.1).g (nu e.1)).sum ≤ L * d.g d)

/-- all Farkas certificates hold -/
def farkasAll : Bool := iceRedundant.all fun e => farkasOK e.1 e.2.1 e.2.2

/-- the heights (relative) at which sites lie within distance² `25/24` of an atom with window `w` -/
def iDzs (w : IWin) : List ℤ := if w.up then [-24, -18, 0, 6, 24, 30] else [-30, -24, -6, 0, 18, 24]

/-- every site within distance² `25/24` is the atom itself, a neighbour across a face, or a redundant site -/
def iBoxOK : Bool :=
  iceWins.all fun w => (List.range 49).all fun i => (List.range 29).all fun j => (iDzs w).all fun dz =>
    let d : V3 := ⟨(i : ℤ) - 24, (j : ℤ) - 14, dz⟩
    decide (1800 < d.g d) || !iSiteDiff w d || d == ⟨0, 0, 0⟩ || (iFaceNbrs w).contains d || (iRedundant w).contains d

/-- the canonical motions: motions with `t = 0`, with inverses -/
def iKwOK : Bool := iceWins.all fun w => (iKw w).isG && (iKw w).t == ⟨0, 0, 0⟩ && (iKw w).inv.isG &&
  (iKw w).inv.t == ⟨0, 0, 0⟩ && ((iKw w).comp (iKw w).inv).same idI && ((iKw w).inv.comp (iKw w)).same idI

/-- the keyed symmetries: motions with `t = 0`, closed under inverses, permuting the faces' neighbours -/
def iSymOK : Bool := iceCells.all fun A => (iSym A).all fun σ =>
  σ.isG && σ.t == ⟨0, 0, 0⟩ && (iSym A).any (fun σ' => (σ.comp σ').same idI) &&
    A.faces.all (fun φ => A.faces.any fun φ' => σ.maps φ.nu φ'.nu)

/-- every bond of a window lies across a bond face, for every keyed symmetry -/
def iCoverOK : Bool :=
  iceWins.all fun w => (iSym (iType w)).all fun σ => (iBondVecs w).all fun δ =>
    (iType w).faces.any fun f => isBond f && ((iKw w).comp σ).maps f.nu δ

/-- the lattice steps through the puckered bilayer: out along a sideways bond and back along another -/
def iLatSteps : List V3 := [⟨24, 0, 0⟩, ⟨-24, 0, 0⟩, ⟨12, 12, 0⟩, ⟨-12, -12, 0⟩]

def iSideOK : Bool :=
  iceWins.all fun w => iLatSteps.all fun l => (iBondVecs w).any fun δ => δ.z != (if w.up then -18 else 18) &&
    (iBondVecs (iWnext w δ iceCC)).any fun δ' => δ'.z == -δ.z && δ.add δ' == l &&
      iWnext (iWnext w δ iceCC) δ' iceCC == w

/-- half the vectors between nearest points of different positions in one layer -/
def iHalves : List V3 := [⟨6, 2, 0⟩, ⟨0, 4, 0⟩, ⟨-6, -2, 0⟩, ⟨0, -4, 0⟩]

def iMidOK : Bool :=
  iceWins.all fun w => strictIn (iType w) ⟨0, 0, 0⟩ 1 &&
    iHalves.all fun h => (iKw w).inv.maps h ((iKw w).inv.ap h) && strictIn (iType w) ((iKw w).inv.ap h) 1

def iTestVecs : List V3 := [⟨24, 0, 0⟩, ⟨12, 4, 24⟩, ⟨0, 8, 24⟩, ⟨12, 12, 0⟩, ⟨0, 0, 24⟩]

/-- different windows of one cell give different motions, whatever the keyed symmetries -/
def iWinOK : Bool :=
  iceWins.all fun w => iceWins.all fun w' => w == w' || iType w != iType w' ||
    (iSym (iType w)).all fun σ => (iSym (iType w')).all fun σ' =>
      iTestVecs.any fun v => ((iKw w).comp σ).maps v (((iKw w).comp σ).ap v) &&
        ((iKw w').comp σ').maps v (((iKw w').comp σ').ap v) && ((iKw w).comp σ).ap v != ((iKw w').comp σ').ap v

/-- the windows' entries: the next layer differs from the own one (`r2 ≠ 0`), and so on -/
def iWinValid : Bool := iceWins.all fun w =>
  if w.up then w.r1 != 0 && w.r2 != 0 && w.r3 != w.r2 else w.r2 != 0 && w.r3 != 0 && w.r1 != w.r2

/-- the neighbours across faces are site differences within distance² `25/24` -/
def iNbrOK : Bool := iceWins.all fun w => (iType w).faces.all fun f =>
  (iKw w).maps f.nu ((iKw w).ap f.nu) && iSiteDiff w ((iKw w).ap f.nu) && decide (f.nu.g f.nu ≤ 1800) &&
    decide (0 < f.nu.g f.nu)

end KeyedStackings
