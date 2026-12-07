# The Bain path (DICTO 7 Dec 2026: "is there a possible transitional lattice"; "the RD hemis reforming into truncated octahedrons with odd hexagons")

The Bain path joins fcc and bcc through body-centred tetragonal (bct) lattices, c/a from √2 (fcc) to 1 (bcc); quenched high-carbon steel
martensite is bct with c/a slightly above 1 (carbon in octahedral holes). With Claude (Anthropic). Float.
scripts/bain_cells.py (FINAL ok; controls: TO with regular hexagons at c/a = 1, RD at c/a = √2):
- for every 1 ≤ c/a < √2 the atom cell is a truncated octahedron (24 corners, 6 four-sided faces, 8 hexagons) whose hexagons have
  two short opposite edges and four long ones (corrected 8 Dec: not alternating; ratio long/short 1.20 at 1.05, 2.37 at 1.20, 4.86 at 1.30, 42.6 at 1.40);
- at c/a = √2 the short edges collapse: the cell becomes the rhombic dodecahedron (the 8 hexagons fold into 8 rhombi, 4 side faces
  into the other 4 rhombi, and the 2 axial squares shrink to the RD's 4-valent corners).
So DICTO's "RD reforming into truncated octahedra with odd hexagons" is exactly the Bain path. Classical (credit): the bct Voronoi cell is
of truncated-octahedron type for c/a < √2 (Fedorov's parallelohedra). Next: the Hemi-RD reading (which half-RD units reform), heptahedra
along the path, a slider render; the graded fcc | bct | bcc interface as a bridge across the meteorite Network-Frustruus.

DICTO (7 Dec): 'maybe a place for Hybrid-Vacuus stars too'. Planned: along the path, Hybrid-Vacuus with the 8 odd hexagons excavated
(at the fcc end: pits in the 8 RD rhombi the hexagons fold into) and hybrid stars (spikes on one face kind; axial-square spikes merge into
the RD's 4-valent corners at the fcc end); slider render of plain cell + both families (compute host).

Render (scripts/bain_render.py, figures/bain_path.png): rows plain / Hybrid-Vacuus (hexagon faces excavated) / hybrid star (spikes on
four-sided faces); columns c/a = 1, 1.15, 1.30, √2. Faces classed by the neighbour they face, so at the fcc end the pits sit in the 8
rhombi the hexagons fold into and the spikes on the other 4 (first render classed by side count and lost them at the fcc end; fixed).

DICTO (7 Dec): 'Bain was one of the earliest sources of our unfound solids': the Bain elongated dodecahedra (studies/2026-10-31-novelty-searches:
regular-hexagon form known, Grünbaum 2010; the other and the φ²+2, φ³+½ members not found). They lie on the same bct line BEYOND fcc
(c/a > √2), where the cell is an elongated dodecahedron. Next: extend bain_cells.py past √2 and place DICTO's Bain EDs on the line.
