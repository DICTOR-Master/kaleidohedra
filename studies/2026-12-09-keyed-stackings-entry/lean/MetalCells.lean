module

public import KeyedStackings.Defs

@[expose] public section

namespace KeyedStackings

/-- the rhombic dodecahedron (c): the cell of a site of a layer over A, the layers below and above over C and B; faces in cyclic order -/
def rd : Cell where
  faces := [
  { nu := ⟨-12, -4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, 4, -12⟩, ⟨-12, -4, -6⟩, ⟨0, -8, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, 8, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, 4, -12⟩, ⟨0, 8, -6⟩, ⟨12, 4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, -4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨0, -8, -12⟩, ⟨12, -4, -6⟩, ⟨12, 4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, 4, -12⟩, ⟨-12, -4, -6⟩, ⟨-12, -4, 12⟩, ⟨-12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨-12, 4, -12⟩, ⟨0, 8, -6⟩, ⟨0, 8, 12⟩, ⟨-12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨0, -8, -12⟩, ⟨-12, -4, -6⟩, ⟨-12, -4, 12⟩, ⟨0, -8, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨12, 4, -12⟩, ⟨0, 8, -6⟩, ⟨0, 8, 12⟩, ⟨12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨0, -8, -12⟩, ⟨12, -4, -6⟩, ⟨12, -4, 12⟩, ⟨0, -8, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, 4, -12⟩, ⟨12, -4, -6⟩, ⟨12, -4, 12⟩, ⟨12, 4, 6⟩]
    cls := 1, cmarks := [0, 0, 0, 0], emarks := [false, true, false, true] },
  { nu := ⟨-12, 4, 24⟩
    corners := [⟨-12, 4, 6⟩, ⟨-12, -4, 12⟩, ⟨0, 0, 18⟩, ⟨0, 8, 12⟩]
    cls := 3, cmarks := [2, 0, 1, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, -8, 24⟩
    corners := [⟨-12, -4, 12⟩, ⟨0, -8, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] },
  { nu := ⟨12, 4, 24⟩
    corners := [⟨0, 8, 12⟩, ⟨12, 4, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] }]

/-- the trapezo-rhombic dodecahedron (h): the cell of a site of a layer over A, the layers below and above over B and B; faces in cyclic order -/
def trd : Cell where
  faces := [
  { nu := ⟨-12, 4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, -4, -12⟩, ⟨-12, 4, -6⟩, ⟨0, 8, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, -8, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨-12, -4, -12⟩, ⟨0, -8, -6⟩, ⟨12, -4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, 4, -24⟩
    corners := [⟨0, 0, -18⟩, ⟨0, 8, -12⟩, ⟨12, 4, -6⟩, ⟨12, -4, -12⟩]
    cls := 3, cmarks := [1, 0, 2, 0], emarks := [false, false, false, false] },
  { nu := ⟨-24, 0, 0⟩
    corners := [⟨-12, -4, -12⟩, ⟨-12, 4, -6⟩, ⟨-12, 4, 6⟩, ⟨-12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨-12, 12, 0⟩
    corners := [⟨0, 8, -12⟩, ⟨-12, 4, -6⟩, ⟨-12, 4, 6⟩, ⟨0, 8, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨-12, -12, 0⟩
    corners := [⟨-12, -4, -12⟩, ⟨0, -8, -6⟩, ⟨0, -8, 6⟩, ⟨-12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, 12, 0⟩
    corners := [⟨0, 8, -12⟩, ⟨12, 4, -6⟩, ⟨12, 4, 6⟩, ⟨0, 8, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨12, -12, 0⟩
    corners := [⟨12, -4, -12⟩, ⟨0, -8, -6⟩, ⟨0, -8, 6⟩, ⟨12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨24, 0, 0⟩
    corners := [⟨12, -4, -12⟩, ⟨12, 4, -6⟩, ⟨12, 4, 6⟩, ⟨12, -4, 12⟩]
    cls := 2, cmarks := [0, 0, 0, 0], emarks := [false, false, false, false] },
  { nu := ⟨-12, 4, 24⟩
    corners := [⟨-12, 4, 6⟩, ⟨-12, -4, 12⟩, ⟨0, 0, 18⟩, ⟨0, 8, 12⟩]
    cls := 3, cmarks := [2, 0, 1, 0], emarks := [false, false, false, false] },
  { nu := ⟨0, -8, 24⟩
    corners := [⟨-12, -4, 12⟩, ⟨0, -8, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] },
  { nu := ⟨12, 4, 24⟩
    corners := [⟨0, 8, 12⟩, ⟨12, 4, 6⟩, ⟨12, -4, 12⟩, ⟨0, 0, 18⟩]
    cls := 3, cmarks := [0, 2, 0, 1], emarks := [false, false, false, false] }]

/-- the two close-packed cells -/
def metalCells : List Cell := [rd, trd]

end KeyedStackings
