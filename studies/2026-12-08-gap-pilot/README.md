# Gap pilot by representative sectors (DICTO 8 Dec 2026: "run a pilot of sectors to get all the necessary results"; "we don't need complete
# shells, just representative sectors"). With Claude (Anthropic). Float (random points).
Question: are the pits left by the #126 cut filled by further copies of the same heptahedra (DICTO's shell rule, with flips), with no gaps or
overlaps? Method (scripts/cell_fill.py): body + flips + NSH shells of copies + flips; for each cell, one sector per corner-distance class and
per face size (ball of radius 0.2 R round it, R = circumradius), 1500 points each; only pieces reaching the sector kept. Control: regular
dodecahedron (clean). Cells (scripts/make_cells.py): the five Fedorov lattice cells (generic samples), the cubic- and hexagonal-ice cells,
the two EKP fair dice.
Result with ONE shell: all corner sectors clean; small gap counts only in four face-centre sectors (diamond hexagon 6/1500, lonsdaleite hexagon
10, nine-gon 4, orthorhombic box square 2), where the ball reaches outside what one shell has built.
With TWO shells (NSH=2) those cells: ALL sectors 0 gaps, 0 overlaps.
**Conclusion (float, sampled): in every cell tested (5 lattice types, 2 ice cells, 2 dice) the pits are filled by further copies of the same
heptahedra, with no gaps and no overlaps in any representative sector.** Not a proof.

8 Dec, referee re-review: the result is in fact EXACT. In the basis b_k = (2/3)(T_k - O), the #126 heptahedron of a cone tetrahedron is the
unit box cut by x + y + z <= 3/2, its flip the other half, the shells the boxes at the non-negative integer points; so the pieces tile each
cone over T, and the cones partition space (central paper, Proposition 3). The filling pieces cross the cell's faces: the build grows from one
centre; it is not a division of every lattice cell at once. The sampled run above is a check of the proof. (Cell files and logs were written
on the compute host only; the proof replaces them.)
