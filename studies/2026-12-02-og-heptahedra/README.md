# The OG cut into heptahedra (DICTO 2 Dec 2026)

DICTO: "if you build any shape in this way it becomes a space filler, the OG for instance" -> "yes compute it for the OG".
With Claude (Anthropic). og_pieces.py / og_pieces.out (FINAL ok), shape DICTO_SC_OGDOECONTAHEDRON from the app (102 corners).

- Faces: 20 regular hexagons (120 degrees) and 60 KITES (sides 0.376/0.312, angles 55.69, 117.85, 68.62, 117.85), all flat;
  centre inside; convex. (The bridge study of 16 Oct also lists the kite angles.)
- Cutting (a), centre + face centre + edge: 360 pieces, 3 shapes (5 counting mirror images apart): 120 hexagon pieces of one
  shape (symmetric), and two kite shapes, each 60 + 60 mirror images.
- Cutting (b), kites split along their symmetry diagonal: 240 pieces, 2 shapes (3 counting mirror images): the 120 hexagon pieces
  and 120 kite halves as one mirror pair.
- Volume sum = OG volume; body = 8/9 of the OG (4.056017 of 4.563019).
- Each piece tiles space alone with its point reflection (#126 Corollary 2; for a piece without a mirror plane the reflection is
  its mirror image). The OG is convex with its centre inside, so its cones fill space and the build grows into a filling of space,
  solid inside its last skin (#126 Theorem 7). The OG itself is not a space filler.

## Figure for #126 Version 3 (4 Dec; queued since 3 Dec)
renders/: `scripts/og_scenes.py` (scenes; house renderer render3d.py and shots.mjs copied unchanged from the #126 v2 Goldberg
renders) -> `shots.mjs` (1600 px, on the print host) -> `scripts/og_compose.py` (card, #118 v2 style) -> `og-heptahedra.png`
(#126 v3 Figure 14). Checks asserted in og_scenes.py (FINAL ok, scripts/og_scenes.log): 80 faces (20 hexagons, 60 kites); 360
pieces (120 + 240), each with 10 corners and 7 faces (3 triangles, 3 pentagons, 1 hexagon); body volume 4.056017267 = 8/9 of the
solid's 4.563019426 (to 1e-9; floating point). Panels: the solid; its body; the body pulled apart (each face's pieces moved by 0.55 ×
face centre). Colours neutral (not a Platonic solid): solid sand, hexagon pieces slate, kite pieces taupe. With Claude (Anthropic).
