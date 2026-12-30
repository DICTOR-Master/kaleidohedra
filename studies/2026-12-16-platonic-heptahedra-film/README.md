# Platonic heptahedra film (DICTO 16 Dec 2026)
Decided: one film, D·I·C·T·O order, ~3 min forward + backwards loop, with sound; the five solids wait at the back as ghost outlines, each comes forward and builds (its ghost disappears); smaller solids slower (T 12, C/O 24 pieces); Penta-die film v4 look.

## Step 1: shells and flips fit? (scripts/check_platonic_flips.py)
Shell 1 pilot: I 240, C 96, T 48, O 96 copies, each with its flip: 0 overlapping pairs; dodecahedron control clean. Shell 3 (job platfilm-flips, FINAL ok): I 1200, C 480, T 240, O 480 copies, each with its flip: 0 overlapping pairs (worst depth 0); dodecahedron control 1200 + 1200 clean. All five solids can show three shells with flips.

## Step 2: film data (scripts/gen_film_data.py, data/film-data.json, FINAL ok)
For D, I, C, T, O (60, 60, 24, 12, 24 heptahedra; same circumradius): each piece with corners, faces and face roles (outer on the solid face, pit = cut triangle, side = shared round the face, edge = shared across the solid edge), its three shell vectors and its flip; each solid with its edges (ghost outline). Next: the film page (Penta-die v4 look), after DICTO picks the colours.

## Correction (20 Dec): the #126 pieces (scripts/gen_film_data.py, scripts/check_film_bodies.py)
Steps 1-2 split every face at its centre (I 60, T 12, O 24 pieces): wrong for the triangle-faced solids. In #126
(papers/2026-11-30-dicto-heptahedra) the icosahedron, tetrahedron and octahedron use the WHOLE face cone (O, X1, X2, X3) cut at a third
(I 20 DICTO Icosahedron Heptahedra, T 4, O 8); only the cube (24) and dodecahedron (60) split faces at the face centre. gen_film_data.py now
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

## Step 4: the full film, the loop, the grade and the score (20 Dec; jobs platfilm-tones, platfilm-full, platfilm-mux)
**Decisions (DICTO 20 Dec):** keep the pilot's colours (the family rule); end with all five finished solids resting in their places
(yes, as the pilot already did); go ahead with the sound and the full encode; everything in the manner of the approved Penta-die film
(studies/2026-12-06-penta-die-film, Version 4, its grade and web release; the music study studies/2026-12-06-penta-die-music, sections 5-7).

**Render and loop (scripts/run_film.sh, job platfilm-full FINAL ok):** the forward film rendered unchanged from the pilot page at
1920x1080, 30 fps (5430 frames, 8 workers, about 0.5 s per frame per worker); the loop = those frames, then the same frames backwards
(10860 frames, 362.0 s; the end frames each shown twice, a held moment). Everything is at rest at both ends (solids turned to rest, the
row of five built solids at 181 s, the star field at 0 s), so the loop does not jerk. Seven test stills at 1920x1080 from every passage
were looked at first, and twelve graded frames of the render (every passage) before the mux: pieces right, numbers legible, nothing clipped.

**Grade (as the Penta-die "Grade matched to DICTO's screenshots"):** scripts/grade_check.py measures mean HSV saturation and brightness
of the shape pixels (value > 0.12). The pilot stills ungraded: saturation 0.21-0.30, brightness 0.46-0.47 (too bright, as the Penta-die
film was). The Penta-die grade itself (eq saturation 0.82, contrast 1.10, gamma 1/1.30) gave saturation 0.24-0.35, brightness
0.34-0.35 here: still too bright and the icosahedron too saturated. Tuned on this film's frames (a grid of saturation 0.55-0.78, gamma
1/1.40-1/1.60): **eq=saturation 0.62, contrast 1.10, gamma 1/1.40, plus the same light sharpening (unsharp 5:5:0.5)**, one grade for
the whole film. Measured on frames of the delivered encode (the built solids): saturation 0.23-0.37 (mean about 0.28; the icosahedron's
teal highest), brightness 0.29-0.32, against the targets saturation 0.25-0.29, brightness 0.29-0.33. (The opening ghosts frame, thin
element-colour lines only, reads saturation 0.66 by its nature and is not a target.)

**Tones (scripts/tones.py, job platfilm-tones FINAL ok):** the Penta-die music study's exact cell-coordinate mesher (Kuhn triangulation,
P2 Neumann) on the film's five pieces at film size (one per solid; all pieces of a solid congruent to 1.7e-9), n = 12, 18, 24. Controls:
cube 1.0e-5 against pi^2 (l^2+m^2+n^2); mesh = piece (volume, corners); cross-check with the 2 Dec study (sound-of-heptahedra, fan
mesh, volume 1, lowest four) within 1.1e-4; n = 18 -> 24 changes every tone by at most 0.12 c. Tones (Hz; D tone 1 = 220 Hz, the
Penta-die anchor):

| piece | tones 1-8 (Hz) |
|---|---|
| D | 220.00, 366.66, 367.18, 482.04, 529.46, 549.64, 602.65, 665.30 |
| I | 231.14, 253.37 x2, 392.59, 423.36 x2, 459.98 x2 |
| C | 236.74, 250.67, 395.32, 429.64, 464.32, 527.18, 553.50, 572.27 |
| T | 170.62 x2, 286.64, 306.00 x2, 399.89, 400.80, 419.40 |
| O | 193.31 x2, 279.90, 338.88 x2, 374.32, 442.79, 442.80 |

**Score (scripts/score.py; logs/score.out, data/score-check.png):** the Penta-die score's sound engine unchanged (singing bowls of each
piece's own eight tones with beating partial pairs, rubbed bowls on the held chord, drone, overtone chant on harmonics within 15 c of a
computed tone, reverb, slow levelling, -1 dBFS), fitted to data/events.json:
- every landing that is sparse (gap over 0.10 s, whole above 0.20 s) or opens a shell strikes its own bowl exactly on its landing
  (226 of 1160: the tetrahedron and octahedron entirely, the openings of the others; audible onset 3.2-5.2 ms before the landing);
  where landings are dense, the Penta-die 0.25 s pulse, one line per shell, figures growing as the shell fills;
- harmony by the Penta-die rule: the dodecahedron's chord from its own tones (D2, D1, D6: a just minor chord within 1 c); as each solid
  comes forward one note changes to one of its tones (I7, C5, T4, O1; chord costs 7-34, as the Penta-die's); a deep bowl of that note on
  its first landing; the close (174 s, all five resting) the most consonant five notes with one tone of each solid, rolled;
- each term, as it appears on the strip, a large bowl on one of that solid's own tones (the three most consonant with its chord),
  rising core -> shell 1 -> shell 2; the fifteen pitches all distinct (closest 12 c);
- the ground bowl (in place of the Penta-die's symmetry heptahedron): the five pieces' lowest tones together (170.62, 193.31, 220.00,
  231.14, 236.74 Hz, and 85.31 Hz), struck at 0 s and the first landing (11.10 s), time-reversed into the turn at 181 s;
- the backwards half: the forward sound reversed in time (the music study's choice for the Penta-die loop); the audio mirror at 362 s
  and the frame mirror put every event in its own frame.
Checks: 362.00 s, peak -1.00 dBFS, 0 clipped samples, energy above 4 kHz 0.00%, second half exactly the first reversed, no jump at the turn.

**Encodes and mux (scripts/run_film.sh, scripts/mux.sh; jobs platfilm-full and platfilm-mux, both FINAL ok):** all 1920x1080, 30 fps,
10860 frames, 362.0 s, graded, with the score; every file decoded end to end (video and audio) with 0 errors, audio decoded to 6:02.00.

| file | what | size |
|---|---|---|
| platonic-heptahedra-film-hq.mp4 | for DICTO: H.264 High 4.2, CRF 16 (3.2 Mb/s), AAC 256 kb/s | 157.4 MB |
| platonic-heptahedra-film.mp4 | site: H.264 Main 4.0, two-pass 950 kb/s, keyframe every 300, AAC 128 kb/s, faststart | 49.2 MB |
| platonic-heptahedra-film.webm | site: VP9 two-pass 950 kb/s, keyframe every 300, Opus 112 kb/s | 49.4 MB |
| platonic-heptahedra-film-sheet.pdf | 12 graded frames of the hq encode (10 forward, 2 backwards) with loop and film times | 0.2 MB |

The web encodes use the Penta-die web release's bitrate (950 kb/s) at 1920x1080 as asked (the Penta-die web release itself was
1280x720 at level 3.1; 1080p needs H.264 level 4.0). Videos stay out of git. Reading folder: platonic-heptahedra-film-2012-0710.mp4
(the hq file), platonic-heptahedra-film-sheet-2012-0710.pdf. Not deployed to the site (needs DICTO's say). The 5430 rendered frames are
kept on the compute host, so a new grade or encode needs no re-render.

## Step 5: REBUILD on whole shells, the PILOT (22 Dec; page-v2/, job platfilm-whole-pilot FINAL ok)
**Decisions (DICTO 21-22 Dec, 2a; 22 Dec 1a 2a):** rebuild the film: each solid's heptahedra in its DICTO element colour (contact
classes as shades), the turned window fillers shown filling, number row from the recomputed (whole-shell) terms; pilot first = a short
clip of ONE solid with its fillers; the live film (page/, data/film-data.json, data/terms.json, data/events.json, the encodes) is
replaced only after DICTO watches it. Nothing of the live film was changed.

**Data (scripts/gen_film_data_whole.py, data/film-data-whole.json, data/terms-whole.json; FINAL ok):** gen_film_data.py rerun unchanged
equals the live film-data.json; each solid gets "whole": whole shell n (#126, studies/2026-12-21-heptahedra-whole-shells) = the core
pieces moved by a+b+c = n plus the turned pieces (the data's flip: point reflection in the parallelepiped centre) moved by a+b+c = n-1.
Terms read from that study's results/whole_shells_R1.json: D 162, 648, 1596; I 50, 160, 380; C 36, 96, 192; T 9, 24, 48; O 12, 32, 56.
**Check (scripts/check_film_whole.py, logs/check_film_whole.out, data/check-whole.json; FINAL ok):** for all five solids and whole
shells 0-2 the film's pieces equal the study's exact pieces (whole_shells.py geometry) as sets: D 60/240/540, I 20/80/180, C 24/96/216,
T 4/16/36, O 8/32/72 = (d+1)^2 x core, no duplicates. Controls (all 10 fail as they must): fillers unturned; fillers moved one step too far.

**Page (page-v2/film.js, a copy of page/film.js; scripts/render_v2.mjs = render.mjs serving page-v2/):** faces are shades of the
element colour by contact class: class 0 the colour itself, class 1 (C, D edge pentagon) 25 % toward white, hexagon 35 % toward white,
face pit 45 % and corner pits 30 % toward black (the app's light-hexagon / dark-pit roles kept; a first try with hexagon 62 % read pale,
not blue). Each whole shell is 2 s longer (D, I 5/9/11 s; C, O 6/9/10; T 7/9/10; forward film 201 s): its moved pieces land in the
first 60 % of the phase, then its turned pieces from 64 % to the end (flights at least 1.0 s), so they visibly arrive into the windows;
the term appears after the last turned piece lands. Page check: every whole shell (n+1)^2 x core pieces, n(n+1)/2 x core turned.
Everything else of the approved look unchanged. Timeline: data/events-whole.json (each landing marked turned 0/1).

**Pilot (scripts/run_pilot_whole.sh, job platfilm-whole-pilot FINAL ok):** the icosahedron passage 43-82.5 s (frames 1290-2474,
1185 frames, 39.5 s), 1280x720, H.264 Main 4.1, 2.4 Mb/s, 12.1 MB, 0 decode errors; six stills (first filler landing and filling in
whole shells 1 and 2, whole shell 1 complete with 50, 160, whole shell 2 complete with 50, 160, 380) as a contact-sheet PDF, all looked
at before delivery. Reading folder: platonic-film-pilot-whole-shells-2212-2348.mp4, platonic-film-pilot-whole-shells-stills-2212-2348.pdf.
Not done: full film render, grade, score and encodes (wait for DICTO's look; the score must be refitted to events-whole.json).

## Step 6: the FULL film on whole shells (23 Dec; jobs platfilm-whole-stills, platfilm-whole-full, both FINAL ok)
**Decisions (DICTO 23 Dec, after watching the pilot):** "outward points are going in after inward points; perhaps they can build
together at same time, but outward points a lighter color and inward points darker, but overall same color"; and "it's not so much to
show clearly as to emphasise the platonic shell shape, that the points are present but the linear aspect is more readable". The score
stays the existing one (score.py), refitted to the whole-shell timings; the Tonnetz material is for a separate study.

**Page (page-v2/film.js):** (1) each whole shell's moved (outward) and turned (inward) pieces now form ONE wave over the whole phase,
ordered by angle from the first piece, so each turned piece lands with the moved pieces round it (landings, e.g. I whole shell 2:
moved 65.20-75.50 s, turned 65.10-75.40 s; flights 0.6-2.2 s as before). (2) each piece's base colour is its element colour tinted by
direction, moved pieces (the core included) 18 % toward white, turned pieces 30 % toward black; the pilot's contact-class shades are
then taken from that base: one hue per solid. Phase lengths unchanged, so the forward film is still 201 s (6030 frames).

**Stills check first (scripts/run_stills_whole.sh):** data/events-whole.json rewritten; twelve graded stills at 1920x1080 and a 690-frame
icosahedron pilot clip (0 decode errors), all stills looked at: each shell reads as its solid (the tetrahedron's triangle and the cube
clearly, the icosahedron and dodecahedron as rounded polyhedra with their faces), the outward pieces carry the faces, the inward
pieces and points read as darker accents of the same colour, and in the building stills dark and light pieces arrive together.

**Full render, encodes, score (scripts/run_film_whole.sh, scripts/mux_whole.sh = run_film.sh and mux.sh on page-v2 and
events-whole.json):** 6030 frames, loop 12060 frames = 402 s, same grade and encodes; score: 1624 landings, 274 exact strikes (onsets
within 5.2 ms), chord changes at 7, 44, 81, 118, 156 s, close at 194 s, fifteen term pitches distinct (closest 12 c), 402.00 s, peak
-1.00 dBFS, 0 clipped (logs/score-whole.out, data/score-check-whole.png). platonic-film-full-hq.mp4 (168.9 MB), platonic-film-full.mp4
(54.7 MB), platonic-film-full.webm (54.8 MB): each 12060 frames at 1920x1080, audio 6:42.00, 0 decode errors. Reading folder:
platonic-film-full-2312-1230.mp4 (hq), platonic-film-full-stills-2312-1230.pdf (12 graded frames of the hq encode). Not deployed:
the live film stays until DICTO watches this one.

## Lighter tetrahedron and octahedron passages (platfilm-to-light1, 28 Dec 2026)
DICTO 28 Dec could not see the T and O gaps fill as clearly as the other three (the fill itself is exact: 0 overlaps, 0 of 1500 points uncovered). page-v2/film.js POINT_BY lightens the inward shade for T and O only (0.18 / -0.06); run_pilot_whole.sh takes SOLID from the environment. Clip: T 1215 frames, O 1185 frames, 0 decode errors; joined 2400 frames, 0 errors; reading folder platonic-film-TO-lighter-clip-2812-2052.mp4. Completed shells read as solid in the stills. Full re-render waits for DICTO's word.

## Jewel colours (DICTO 29 Dec)

DICTO: "deeper richer colours ... translucent but deep colours like jewels: amethyst, blue sapphire, emerald, ruby, citrine ... tips only, not too visible, so facets are the focus". film.js: deep element hues (D 6a1fb8, I 0d3fc4, C 078a4c, T b30a2c, O e39c0c), classes as depths of one jewel (no white tints), outward tips at alpha factor 0.45; ghost lines and number rows keep the element colours. Trial platfilm-jewels1 FINAL ok (stills of all five, T clip) looked at and shown to DICTO; he asked for the full re-render and the site swap (platfilm-jewels-full).

## Building block, wire outlines, tip fade (DICTO 29 Dec) and full render platfilm-jewels-full2
DICTO 29 Dec: "the spikes need to be fainter", "heptahedra go more transparent towards the tips … only by a fine degree",
"heptahedra should only be in one position as a placeholder the rest should be wire frames, only building one shows to show
what is building block", "do by volume". page-v2/film.js: tips beyond the current shell's facet planes fade (TIP_F 0.22,
TIP_D 0.04); each piece eases toward its tips (PIECE_TIP_A 0.72); the waiting solids keep wire outlines, and one heptahedron
(K0) stands at each solid's slot during its passage, scaled to equal volume (BLOCK_V = tetrahedron block volume at reach
0.85; scale cbrt(BLOCK_V / vol(K0))). Trials platfilm-jewels2..5 (stills, looked at). Full render platfilm-jewels-full2:
FINAL ok; frames compared with the trial stills (match); homepage loop 60.03 s, 0 decode errors. Queued for the site
(dictospheres 46acf2e, cache ?v=3). Stills-only runs now print a plain FINAL ok line (they had raised false failure alerts).
