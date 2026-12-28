module

public import GoldbergRevisited.Tiling

@[expose] public section

/-!
# The checks of a tiling certificate in small parts

Copied unchanged from the Part V entry (module `P5TetRow`, at daea0f8); only a lane import is dropped.

`Cert.tetSepOK` asks, for every placed copy, that the tetrahedra of the copy are separated in pairs. `Cert.tetRow k` is that check for
the copy `k`, and `Cert.tetSepOK_of` assembles the copies. `Cert.sepCell i j` is the part of `Cert.sepRow i` for the copy `j`, and
`Cert.sepRow_of` assembles a row. Each kernel evaluation then stays small.

DICTO, with Claude (Anthropic).
-/

namespace GoldbergRevisited

namespace Cert

variable (c : Cert)

/-- the tetrahedra of the copy `k` are separated in pairs -/
def tetRow (k : Fin c.m) : Bool :=
  (List.finRange c.tets.length).all fun p => (List.finRange c.tets.length).all fun q =>
    p == q || sepAny c.normals (c.tetPts k c.tets[p]) (c.tetPts k c.tets[q])

/-- the copy `i` is separated from every lattice translate of the copy `j` (but itself) -/
def sepCell (i j : Fin c.m) : Bool :=
  (rng c.reach).all fun a => (rng c.reach).all fun b => (rng c.reach).all fun d =>
    (i == j && a == 0 && b == 0 && d == 0) ||
      sepAny c.normals (c.copyL i) (shiftL (c.latQ ![a, b, d]) (c.copyL j))

variable {c}

theorem sepRow_of {i : Fin c.m} (h : ∀ j, c.sepCell i j = true) : c.sepRow i = true := by
  unfold sepRow
  rw [List.all_eq_true]
  intro j _
  exact h j

theorem tetSepOK_of (h : ∀ k, c.tetRow k = true) : c.tetSepOK = true := by
  unfold tetSepOK
  rw [List.all_eq_true]
  intro k _
  exact h k

end Cert

end GoldbergRevisited
