import DictoHeptahedra.Tied
open DictoHeptahedra.Tied DictoHeptahedra.Seams
/-- negative control: Z and Z' on the SAME side span the same lattice, but the lattice does not continue (k = +1);
    wall_iff must not apply: its opposite-sides hypothesis cannot be proved -/
example : SameLattice ![1, 0, 0] ![0, 1, 0] ![0, 0, 1] ![0, 0, 1] :=
  (wall_iff (by simp [det3])).mpr rfl
