# Platonic heptahedra film (DICTO 16 Dec 2026)
Decided: one film, D·I·C·T·O order, ~3 min forward + backwards loop, with sound; the five solids wait at the back as ghost outlines, each comes forward and builds (its ghost disappears); smaller solids slower (T 12, C/O 24 pieces); Penta-die film v4 look.

## Step 1: shells and flips fit? (scripts/check_platonic_flips.py)
Shell 1 pilot: I 240, C 96, T 48, O 96 copies, each with its flip: 0 overlapping pairs; dodecahedron control clean. Shell 3 (job platfilm-flips, FINAL ok): I 1200, C 480, T 240, O 480 copies, each with its flip: 0 overlapping pairs (worst depth 0); dodecahedron control 1200 + 1200 clean. All five solids can show three shells with flips.

## Step 2: film data (scripts/gen_film_data.py, data/film-data.json, FINAL ok)
For D, I, C, T, O (60, 60, 24, 12, 24 heptahedra; same circumradius): each piece with corners, faces and face roles (outer on the solid face, pit = cut triangle, side = shared round the face, edge = shared across the solid edge), its three shell vectors and its flip; each solid with its edges (ghost outline). Next: the film page (Penta-die v4 look), after DICTO picks the colours.

## Correction (20 Dec): the #126 pieces (scripts/gen_film_data.py, scripts/check_film_bodies.py)
Steps 1-2 split every face at its centre (I 60, T 12, O 24 pieces): wrong for the triangle-faced solids. In #126
(papers/2026-11-30-dicto-heptahedra) the icosahedron, tetrahedron and octahedron use the WHOLE face cone (O, X1, X2, X3) cut at a third
(I 20 Cleo-Icos heptahedra, T 4, O 8); only the cube (24) and dodecahedron (60) split faces at the face centre. gen_film_data.py now
follows #126 (C and D unchanged) and gives each face its contact class. check_film_bodies.py (FINAL ok): for all five solids the core
and shells 1, 2 built from film-data.json are exactly the angle-sequence bodies and shells (heptahedra-angle-sequence layer2.py), with
(n+1)(n+2)/2 x core pieces per shell, no duplicates; I, T, O overlap-free through shell 2 (200, 40, 80 pieces; worst LP depth 4e-10).
The shell-flip check of Step 1 was for the face-split pieces and does not carry over to I, T, O; the film shows no flips.

## Step 3: the film page and the PILOT (20 Dec; page/, scripts/render.mjs, scripts/run_pilot.sh, job platfilm-pilot FINAL ok)
**Decisions (DICTO):** one film, D·I·C·T·O order; about 3 min forward, delivered as a loop (forward, then the same frames backwards); with
sound (later: this pilot is silent); the five solids wait at the back as ghost outlines in space, each comes forward and builds, its ghost
disappearing as it comes; slower on the smaller bodies (#126: T 4, O 8, I 20, C 24, D 60 core pieces) so each heptahedron's placement can be followed;
Penta-die film v4 look. 20 Dec (1a 2a): each solid builds its core, then shells 1 and 2; along the bottom a row of numbers grows, each
shell's term appearing as the shell completes and staying ("as shells add the whole row of numbers add": 50 / 50, 140 / 50, 140, 300);
later the film becomes a link for the OEIS entries.

**What the page does (page/film.js, plays the whole loop in a browser: `node scripts/render.mjs <three r185 dir> --serve`, then open the
printed address; space pauses, arrows step 5 s, `?t=` starts later):**
- Look as Penta-die v4, unchanged: see-through glass at opacity 0.4 lit as the app lights it (ambient 0.5 + camera light 1.2), lift 1.1,
  rim 0.35, the app's dark edges 0x0b1220 at 0.7 (thinning as pieces get small on screen), weak additive light pass, bloom 0.15 / 0.9,
  black sky with the same soft star flecks (at rest at both ends), the DICTO mark (bottom right, faint), per-frame far-to-near sort.
- Face colours: the app's true-contact colours by the heptahedra family rule (family-hepta.js), one per contact class in the order
  met: C, D spoke pentagons (pieces round one face) 0x2bb5c9 and edge pentagon (across the solid's edge) 0xf4a261; I, T, O have one
  class (all three pentagons meet across solid edges) 0x2bb5c9; hexagon on the solid's face 0xd2cdc4, face pit 0x50505a, corner pits
  0x6e6e76. Ghost outlines and number rows in the element colours (D violet, I blue, C green, T red, O yellow).
- Shells: the counting construction of the angle sequence (heptahedra-angle-sequence layer2.py), shell n = every core piece moved by
  (2/3)(a X1 + b X2 + c X3), a + b + c = n (checked in the page: (n+1)(n+2)/2 x core pieces, no duplicates); no flips (the terms count
  the shells without them). Core in the data's build order (face by face, round each face); each shell a wave from the first piece.
- Number row: label "<Solid>: angles per shell" (light, grey-white), numbers in the element colour, each fading in at its place (the
  full row is centred so nothing moves as it grows). Terms are read from ONE file, data/terms.json. The exact recount confirmed all
  fifteen terms, so `"provisional": false` there (no mark; setting it true draws a small grey "provisional" after the row).
- The camera stands still; the solids turn (one slow turn, eased to rest at both ends of the film). The build is framed by its reach:
  it zooms out as each shell builds. After its hold each finished solid goes back to its own place in the line-up (decided here: the
  brief says where solids start, not where they end; the film ends with all five built in a row, a resting end for the loop).

**Timings (forward film 181 s = 5430 frames at 30 fps; the loop 362 s):**

| time (s) | passage |
|---|---|
| 0-1 | stars alone |
| 1-6.2 | the five ghosts appear one by one at the back (D, I, C, T, O) |
| 7-41 | dodecahedron: forward 7-10.5, core 10.5-15.5 (60), shell 1 17-24 (180), shell 2 25.5-34.5 (360), hold, back 37.5-41 |
| 40-74 | icosahedron: forward 40-43.5, core 43.5-48.5 (20), shell 1 50-57 (60), shell 2 58.5-67.5 (120), back 70.5-74 |
| 73-107 | cube: forward 73-76.5, core 76.5-82.5 (24), shell 1 84-91 (72), shell 2 92.5-100.5 (144), back 103.5-107 |
| 106-141 | tetrahedron: forward 106-109.5, core 109.5-116.5 (4), shell 1 118-125 (12), shell 2 126.5-134.5 (24), back 137.5-141 |
| 140-174 | octahedron: forward 140-143.5, core 143.5-149.5 (8), shell 1 151-158 (24), shell 2 159.5-167.5 (48), back 170.5-174 |
| 174-181 | the five built solids in their row, coming to rest |

Each term appears 0.25 s after its phase's last landing (fade 0.8 s). Flights: 4 x (phase length / pieces), between 0.6 and 2.2 s
(tetrahedron core: 4 pieces in 7 s, each flight 2.2 s; dodecahedron shell 2: 360 pieces in 9 s, each 0.6 s). Every landing, the
passages and the term times are in data/events.json (written by the page itself, `render.mjs --timeline`) for the sound.

**Pilot (job platfilm-pilot, FINAL ok, rerun after the correction):** the icosahedron passage 39-74.5 s (frames 1170-2234, 1065 frames,
35.5 s) at 1280x720, H.264 Main 4.1, 2.4 Mb/s, 10.8 MB, no decode errors; six stills (6.5 s opening ghosts; each solid 0.5 s before it
goes back, full row) as a contact-sheet PDF; data/events.json. Reading folder: platonic-heptahedra-film-pilot-2012-0629.mp4,
platonic-heptahedra-film-pilot-stills-2012-0629.pdf. Render speed 0.4-0.5 s/frame per worker at 1280x720 (the full film at 1920x1080:
5430 frames, about 1 h on 8 workers, estimate).

**Open for DICTO's look:** the contact-colour choice (the family rule; the Penta-die
film's own regular-face piece R used orange 0xf28e2b spoke / teal 0x3fb8af edge, an alternative); finished solids going back to the
line-up; the sound. Not done: the full-length render and encode (waits for DICTO's look at the pilot).
