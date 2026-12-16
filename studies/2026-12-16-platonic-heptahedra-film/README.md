# Platonic heptahedra film (DICTO 16 Dec 2026)
Decided: one film, D·I·C·T·O order, ~3 min forward + backwards loop, with sound; the five solids wait at the back as ghost outlines, each comes forward and builds (its ghost disappears); smaller solids slower (T 12, C/O 24 pieces); Penta-die film v4 look.

## Step 1: shells and flips fit? (scripts/check_platonic_flips.py)
Shell 1 pilot: I 240, C 96, T 48, O 96 copies, each with its flip: 0 overlapping pairs; dodecahedron control clean. Shell 3 (job platfilm-flips, FINAL ok): I 1200, C 480, T 240, O 480 copies, each with its flip: 0 overlapping pairs (worst depth 0); dodecahedron control 1200 + 1200 clean. All five solids can show three shells with flips.

## Step 2: film data (scripts/gen_film_data.py, data/film-data.json, FINAL ok)
For D, I, C, T, O (60, 60, 24, 12, 24 heptahedra; same circumradius): each piece with corners, faces and face roles (outer on the solid face, pit = cut triangle, side = shared round the face, edge = shared across the solid edge), its three shell vectors and its flip; each solid with its edges (ghost outline). Next: the film page (Penta-die v4 look), after DICTO picks the colours.
