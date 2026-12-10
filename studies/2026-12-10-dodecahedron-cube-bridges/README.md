# Bridges between DICTO's parent solids: the dodecahedron in its cube (10 Dec 2026)
DICTO (10 Dec): "are there demonstrable ways of using constructs of DICTO heptahedra to bridge their own solids and allow them to fill space in a more conventional way, other than stacking heptahedra and growing the parent outwards?" → test the envelope bridge on the dodecahedron in its circumscribed cube; then "all the roofs of next door cubes to start". With Claude (Anthropic). Float (scripts/dode_cube.py; volumes match closed forms to 9 digits).

- Dodecahedron (cube edge 2 frame), circumscribed cube [−φ, φ]³ (edge 2φ), touching along the six roof ridges. Gap (2φ)³ − (10 + 2√5) = 12φ.
- Cut by the dodecahedron's own cones (one per pentagon): 12 congruent convex bridge pieces ("cube bridges", named EAVES by DICTO 10 Dec), one per pentagon and one per CUBE EDGE (each rests on the two cube faces at its edge), each with 7 faces (the pentagon, 3 triangles, 3 quadrilaterals), 8 corners, volume φ, with a mirror (one kind).
- So dodecahedron + 12 bridge heptahedra = the cube, and dodecahedra in the cubic lattice fill space with one kind of bridge.
- Next-door cubes (DICTO's "roofs of next door cubes"): one piece from each of two face-neighbouring cubes, across the shared face, makes ONE CONVEX unit: 11 faces (two pentagons, one from each dodecahedron), volume 2φ — a roof spanning between two neighbouring dodecahedra (which touch along a whole ridge). Four pieces round a lattice edge are not convex (hull 6.787 > 4φ = 6.472).
- Not yet: exact certification; whether the bridge heptahedron is cut by the #126 rule into DICTO heptahedra; the same test for the icosahedron and other parents in their lattice cells.
Render: RENDER-dodecahedron-cube-bridges-1012.png (first look; panel 3 seen face-on).

## Is the bridge made of DICTO heptahedra? (DICTO 10 Dec: "check if the bridge is made of dicto heptahedra") — NO
scripts/bridge_hepta.py (sampled): in each of the dodecahedron's 60 #126 cones (centre, face centre, two ends of an edge; basis b = (2/3)(T − O)), the heptahedra and flips are the unit boxes halved by x + y + z = n + 3/2. The bridge (inside the cube, beyond the face plane x + y + z = 3/2) meets 349 of them; the cube's faces cut through every one (fractions inside from < 1 % to about 80 %); none lies wholly in the bridge. The bridge piece is also not congruent to the dodecahedron's DICTO heptahedron (8 corners against 10). Reason: only planes of the skew grid (x_i = integer, x + y + z = n + 3/2) follow the pieces; the cube's faces do not. Envelopes that follow them are the shells of the growth (DICTO's second formulation). Open (outside this test): a shell of the growth that fills space or is a lattice cell would give a third formulation made of whole DICTO heptahedra. Naming: this piece DICTO named it the Eave (10 Dec); two Eaves across a shared face: the Gable.

## Does a shell of the growth fill space? (DICTO 10 Dec: "test if a shell of the growth fills space") — not in the natural lattices
#126 Theorem 7: shell hulls are the parent scaled; only the cube's hulls tile. Filled builds (Theorem 7(b)) of the cube, depths 0–2 (24, 120, 336 bodies; volume 24·N·(8/9)·vol(T)), tested against the simple cubic, body-centred and face-centred lattices of equal cell volume (scripts/shell_tile.py, 60,000 sampled points per test, float):
| depth | simple cubic (spacing) holes / overlaps | body-centred | face-centred |
| 0 | 1.923: 8.7 % / 8.1 % | 19 % / 19 % | 21 % / 20 % |
| 1 | 3.288: 4.1 % / 4.0 % | 19 % / 19 % | 21 % / 19 % |
| 2 | 4.635: 2.5 % / 2.6 % | 20 % / 20 % | 20 % / 17 % |
The mismatch (window bumps against pits) shrinks with depth but does not vanish. Not a proof: tilted lattices and non-lattice arrangements not tested. Conclusion for DICTO's question: the formulations made of whole DICTO heptahedra remain stacking and growth; the conventional periodic route (cubic lattice of dodecahedra) works through the cube bridges, which are pieces of their own.

## Names (DICTO, 10 Dec 2026, from the suggestions): Eave (the bridge piece), Gable (two Eaves across a shared face); and for #47's connectors: Roofed Cube (was Y), Hollow-Roof Cube (was X).

## A dodecahedron with six Eaves (DICTO 11 Dec: "with the 12 bridge pieces dodecahedra how about one with six bridge pieces as a space filler"; "12 it becomes a cube") — IMPOSSIBLE, every choice of six
Exact, by the Dehn invariant (no computation): the cube = D + 12 congruent Eaves and Dehn(cube) = 0, so Dehn(Eave) = −Dehn(D)/12, and
Dehn(D + k Eaves) = (1 − k/12)·Dehn(D). Dehn(D) ≠ 0 (dihedral arccos(−1/√5) not a rational multiple of π: Dehn 1901). A polyhedron whose
congruent copies fill space has Dehn invariant 0 (Debrunner 1980). So D + 6 Eaves, on any six cube edges, does not fill space; nor does
D + k Eaves for any k = 0, …, 11; nor any mixture of such pieces (all invariants positive multiples of Dehn(D)). Only adding loose
Eaves (six per piece) gives invariant 0, and that is the cube lattice again. Twelve is forced.
