module

public import KeyedStackings.Contact
public import KeyedStackings.MetalCells

@[expose] public section

/-!
# Data of the global step for the close-packed cells: windows, canonical motions, keyed symmetries, neighbours
-/

namespace KeyedStackings

/-- a window `(d₁, d₂)`: the positions of the layers below and above, relative to the layer's own (`ZMod 3`, both
non-zero) -/
abbrev Win := ZMod 3 × ZMod 3

/-- the four windows -/
def windows : List Win := [(2, 1), (1, 2), (1, 1), (2, 2)]

/-- the window is h (TRD): the layers below and above over the same position -/
def wType (w : Win) : Bool := decide (w.1 = w.2)

/-- the close-packed cell of a letter: `true` the TRD (h), `false` the RD (c) -/
def cellOf (b : Bool) : Cell := if b then trd else rd

/-- the identity motion -/
def idM : RMotion := ⟨M3.one, ⟨0, 0, 0⟩, 1⟩

/-- the canonical motion of a window: the identity for the prototypes' windows `(2, 1)` (RD) and `(1, 1)` (TRD), the
reflection `z ↦ -z` for `(1, 2)`, the reflection `y ↦ -y` for `(2, 2)` -/
def Kw (w : Win) : RMotion :=
  if w = (1, 2) then ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩
  else if w = (2, 2) then ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩
  else idM

/-- the keyed symmetries of the RD (linear motions carrying the keyed cell to itself) -/
def rdSym : List RMotion := [
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨1, 1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨-1, 1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨-1, 1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨1, 1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, -1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩]

/-- the keyed symmetries of the TRD (linear motions carrying the keyed cell to itself) -/
def trdSym : List RMotion := [
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, 2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, 1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩,
  ⟨⟨⟨1, 3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨1, -3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 3, 0⟩, ⟨-1, -1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, -3, 0⟩, ⟨1, -1, 0⟩, ⟨0, 0, -2⟩⟩, ⟨0, 0, 0⟩, 2⟩,
  ⟨⟨⟨-1, 0, 0⟩, ⟨0, 1, 0⟩, ⟨0, 0, -1⟩⟩, ⟨0, 0, 0⟩, 1⟩]

/-- the keyed symmetries of the cell of a letter -/
def symOf (b : Bool) : List RMotion := if b then trdSym else rdSym

/-- the six in-plane neighbours (units of `1/24`) -/
def inplane : List V3 := [⟨24, 0, 0⟩, ⟨-24, 0, 0⟩, ⟨12, 12, 0⟩, ⟨-12, -12, 0⟩, ⟨12, -12, 0⟩, ⟨-12, 12, 0⟩]

/-- the three neighbours in the layer above, which lies over the position `d` relative to the layer's own -/
def upv (d : ZMod 3) : List V3 :=
  if d = 1 then [⟨12, 4, 24⟩, ⟨-12, 4, 24⟩, ⟨0, -8, 24⟩] else [⟨0, 8, 24⟩, ⟨12, -4, 24⟩, ⟨-12, -4, 24⟩]

/-- the three neighbours in the layer below, which lies over the position `d` relative to the layer's own -/
def downv (d : ZMod 3) : List V3 := (upv d).map fun v => ⟨v.x, v.y, -24⟩

/-- the twelve nearest neighbours of a site with window `w` -/
def nnList (w : Win) : List V3 := inplane ++ upv w.2 ++ downv w.1

/-- the window of the neighbour across `δ`, whose cell is of letter `b` -/
def wnext (w : Win) (δ : V3) (b : Bool) : Win :=
  if δ.z = 0 then w else if 0 < δ.z then (-w.2, if b then -w.2 else w.2) else (if b then -w.1 else w.1, -w.1)

/-- the image of an integer point under a motion, by integer division (exact when `maps` holds) -/
def RMotion.ap (m : RMotion) (v : V3) : V3 :=
  ⟨((m.N.app v).add m.t).x / m.q, ((m.N.app v).add m.t).y / m.q, ((m.N.app v).add m.t).z / m.q⟩

/-- one closure check: the cell of window `w` with symmetry `σ`, the admitted placement `p` of a cell of letter `b'`
on face `f`: `Kw w ∘ σ ∘ p = trans δ ∘ Kw w' ∘ σ'` with `δ` the neighbour of the face, `σ'` a keyed symmetry -/
def closeOne (w : Win) (σ : RMotion) (b' : Bool) (f : Face) (p : RMotion) : Bool :=
  let m := (Kw w).comp σ
  let δ := m.ap f.nu
  let w' := wnext w δ b'
  let σ' := (Kw w').comp ((RMotion.trans (δ.smul (-1))).comp (m.comp p))
  p.maps ⟨0, 0, 0⟩ f.nu && m.maps f.nu δ && (nnList w).contains δ && (δ.z != 0 || wType w == b') &&
    (symOf b').any (fun s => s.same σ')

/-- the closure checks for an admitted placement `p` of face `g` of `B` on face `f` of `A`: for every window of `A`'s letter
and every keyed symmetry -/
def metalExtra (A B : Cell) (f _g : Face) (p : RMotion) : Bool :=
  (windows.filter fun w => cellOf (wType w) == A).all fun w => (symOf (wType w)).all fun σ =>
    closeOne w σ (B == trd) f p

/-- every neighbour of a site is across a face, for every symmetry -/
def coverOK : Bool :=
  windows.all fun w => (symOf (wType w)).all fun σ => (nnList w).all fun δ =>
    (cellOf (wType w)).faces.any fun f => ((Kw w).comp σ).maps f.nu δ

/-- the keyed symmetries: motions with `t = 0`, closed under inverses (listed), carrying the neighbour vectors of the
faces to neighbour vectors of faces -/
def symOK : Bool :=
  [false, true].all fun b => (symOf b).all fun σ =>
    σ.isG && σ.t == ⟨0, 0, 0⟩ && (symOf b).any (fun σ' => (σ.comp σ').same idM) &&
      (cellOf b).faces.all (fun φ => (cellOf b).faces.any fun φ' => σ.maps φ.nu φ'.nu)

/-- the canonical motions: motions with `t = 0` and `q = 1`, involutions -/
def kwOK : Bool := windows.all fun w => (Kw w).isG && (Kw w).t == ⟨0, 0, 0⟩ && (Kw w).q == 1 &&
  ((Kw w).comp (Kw w)).same idM

/-- the windows are closed under the step, and the letter of the new window is the letter asked for -/
def wnextOK : Bool :=
  windows.all fun w => (nnList w).all fun δ => [false, true].all fun b =>
    !(δ.z != 0 || wType w == b) || (windows.contains (wnext w δ b) && wType (wnext w δ b) == b)

/-- the faces of the two cells are bisectors towards neighbours at distance one (`3 G` length `1728` in units) -/
def unitOK : Bool := [false, true].all fun b => (cellOf b).faces.all fun φ => φ.nu.g φ.nu == 1728

/-- half the vectors between nearest points of different positions in one layer -/
def halves : List V3 := [⟨6, 2, 0⟩, ⟨0, 4, 0⟩, ⟨-6, -2, 0⟩, ⟨0, -4, 0⟩]

/-- the midpoints towards a point of another position in the layer lie strictly inside every canonical cell; so does
the atom -/
def midOK : Bool :=
  windows.all fun w => strictIn (cellOf (wType w)) ⟨0, 0, 0⟩ 1 &&
    halves.all fun h => (Kw w).maps h ((Kw w).ap h) && strictIn (cellOf (wType w)) ((Kw w).ap h) 1

/-- test vectors telling the canonical motions of different windows apart -/
def testVecs : List V3 := [⟨24, 0, 0⟩, ⟨12, 4, 24⟩, ⟨0, 8, 24⟩, ⟨12, 12, 0⟩, ⟨0, 0, 24⟩]

/-- different windows of one letter give different motions, whatever the keyed symmetries -/
def winOK : Bool :=
  windows.all fun w => windows.all fun w' => w == w' || wType w != wType w' || (symOf (wType w)).all fun σ => (symOf (wType w')).all fun σ' =>
    testVecs.any fun v => ((Kw w).comp σ).maps v (((Kw w).comp σ).ap v) &&
      ((Kw w').comp σ').maps v (((Kw w').comp σ').ap v) && ((Kw w).comp σ).ap v != ((Kw w').comp σ').ap v

/-- the class of position offset of a neighbour: `0` in-plane, the window's letters above and below -/
def rhoOf (w : Win) (δ : V3) : ℤ := if δ.z = 0 then 0 else if 0 < δ.z then (w.2.val : ℤ) else (w.1.val : ℤ)

/-- every neighbour vector is a lattice vector plus the offset of its position class, and changes the layer by
`-1, 0, 1`; the canonical motions carry the faces' neighbours to the window's neighbours -/
def nnOK : Bool :=
  windows.all fun w => (nnList w).all (fun δ =>
      decide ((12 : ℤ) ∣ δ.y - 4 * rhoOf w δ) && decide ((24 : ℤ) ∣ δ.x - 3 * δ.y) &&
        (δ.z == 0 || δ.z == 24 || δ.z == -24)) &&
    (cellOf (wType w)).faces.all fun f => (Kw w).maps f.nu ((Kw w).ap f.nu) && (nnList w).contains ((Kw w).ap f.nu)

/-- the neighbours within distance one: every integer vector in the box `|x| ≤ 24, |y| ≤ 13, z ∈ {0, ±24}` that is a
difference of sites (layers `0, ±1` of a stacking with window `w`) and has `3 G` length at most `1728` is `0` or a
neighbour -/
def boxOK : Bool :=
  windows.all fun w => (List.range 49).all fun i => (List.range 27).all fun j => [(-24 : ℤ), 0, 24].all fun dz =>
    let d : V3 := ⟨(i : ℤ) - 24, (j : ℤ) - 13, dz⟩
    decide (1728 < d.g d) || !(decide ((12 : ℤ) ∣ d.y - 4 * rhoOf w d) && decide ((24 : ℤ) ∣ d.x - 3 * d.y)) ||
      d == ⟨0, 0, 0⟩ || (nnList w).contains d

end KeyedStackings
