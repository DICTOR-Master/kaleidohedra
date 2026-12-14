import DictoHeptahedra.Seams
open DictoHeptahedra.Seams
-- negative control: the cuboctahedron square wall is NOT a seam; this must fail
theorem wrong : Seam ![0, 1, 1] ![0, -1, 1] ![1, 0, 1] ![-1, 0, 1] := jitterbug_square_seam (by norm_num)
