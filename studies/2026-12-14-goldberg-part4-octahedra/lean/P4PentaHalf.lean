module

public import GoldbergRevisited.Hepta7IIs

@[expose] public section

/-!
# Goldberg's 8-XXVIII (halves of the symmetric pentagonal prism) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XXVIII, "one-half of the symmetric
pentagonal prism" (ungulated pentagonal prism, F46, 18 edges, 11213-(12)).

Part III (`Hepta7IIs.lean`) proves that every half of the right prism of height `H` on its symmetric type-2 pentagon by a plane
through the 2-fold axis fills space (`goldberg7IIs_fillsSpace`, every slope `k`); its heptahedra 7-II-s and 7-II-s-0 are the
slopes outside and at the corner slopes. Between the corner slopes, `H/2 < |k| < 2H`, the half is an octahedron, F8, 18 edges,
11213-(12): Goldberg's 8-XXVIII (checked exactly at `H = 1, 3`, every regime, Part IV study `exact_xxviii_lean.py`).
-/

namespace GoldbergRevisited

/-- **Goldberg's 8-XXVIII**: the half of the symmetric type-2 pentagonal prism below `z - H/2 = k (y - x - 5/8)`; an octahedron
for `H/2 < |k| < 2H` -/
def goldberg8XXVIII (H k : ℝ) : Set Space := goldberg7IIs H k

/-- **every half of the symmetric pentagonal prism through its 2-fold axis fills space** (8-XXVIII among them) -/
theorem goldberg8XXVIII_fillsSpace {H : ℝ} (hH : 0 < H) (k : ℝ) : FillsSpace (goldberg8XXVIII H k) :=
  goldberg7IIs_fillsSpace hH k

end GoldbergRevisited
