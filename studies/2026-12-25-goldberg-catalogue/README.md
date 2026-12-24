# Goldberg catalogue for the apps (DICTO decision 1, 24 Dec 2026)

Purpose: one file of every Goldberg space-filler we rebuilt, by Goldberg's number, with exact corners of one member and the
tiling certificate behind it, for the Polyhedraverse family "Goldberg's space-fillers" (numbered as the originals, with a
Fill button from the certificate) and a Kaleidohedra dropdown of notable shapes. Build from Tue 29 Dec.

`build_catalogue.py` -> `goldberg-catalogue.json`. First pass (25 Dec): 142 shapes from the existing study data:
19 pentahedra and 26 hexahedra (Parts I-II), all 56 heptahedra (Part III), 41 octahedra (Parts I-II run). 31 are in a
non-Cartesian frame (metric G given; the app needs the Cholesky factor of G to draw them).
To add: Part IV's own exact data (studies/2026-12-14-goldberg-part4-octahedra/results), Part V (enneahedra catalogue and
Koch's seven), the tetrahedra (Hill, Sommerville, Baumgartner; Lean entry definitions), Part VI when done; then a check
that every corner list is the hull of its pieces' first copy and that each certificate passes the study's exact checker.
