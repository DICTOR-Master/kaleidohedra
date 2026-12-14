import DictoHeptahedra.Seams
open DictoHeptahedra.Seams
-- negative control: at s = 2 (rhombic dodecahedron) the edge wall continues (rd_edge_same), so the seam theorem cannot apply:
-- its hypothesis s < 2 must fail to be proved at s = 2
example : Seam ![1, 1, 1] ![1, 1, -1] ![2, 0, 0] ![0, 2, 0] := cube_rd_edge_seam (s := 2) (by norm_num) (by norm_num)
-- positive twin of the control (must compile): the same theorem at s = 3/2
example : Seam ![1, 1, 1] ![1, 1, -1] ![3/2, 0, 0] ![0, 3/2, 0] := cube_rd_edge_seam (s := 3/2) (by norm_num) (by norm_num)
