# The Penta-die film: its heptahedra building up and growing in shells (6 Dec 2026)

DICTO: "an animation of the expansion of these shells could form a video that could replace my speeded-up plastic bottle construction...
various different, gradual construction speeds and piece placements and reversals in these colours on a plain black background would
suit, maybe with smaller multicoloured stars as flecks in the background like a colourful night sky"; and "I would like a few shells".
With Claude (Anthropic).

**What:** a 110 s film (1920x1080, 30 fps, 3300 frames, H.264 yuv420p CRF 18, no sound) of the Penta-die's 360 #126 heptahedra
building the body one piece at a time, their 360 flips bursting out, then shells 1, 2 and 3 (each piece with its flip) arriving one after
another, a reversal that unpeels the outermost shell, and the whole turning at the end: 14400 pieces in all. Plain black background with
a sparse field of small star flecks (soft points and small five-pointed stars in many soft colours, drifting very slowly and twinkling).
The DICTO mark faint in the bottom-right corner; no other text.

**Geometry (exact as the app's study recipes):** shapes, true-contact face colours (9 contact colours, light grey hexagons on the die's
surface, dark grey pit walls) and the body + flips placements come from the app's study branch (krp-core penta-die-hepta.js,
penta-die-contacts.js `pentaDieRecipes`), dumped by `scripts/dump_data.mjs` to `page/data.json`. Shell n (studies/2026-12-05-penta-die-
heptahedra, penta_shells.py): every body piece moved by a sum of n of its three shell vectors a_j = (2/3) X_j (X_j its tetrahedron's cut
corners, die centre at 0), as a multiset: 360 x 1, 3, 6, 10 = 360, 1080, 2160, 3600 pieces. The flip of a moved piece is its flip moved
the same way. Control in dump_data.mjs: shell 1 from the vectors equals the recipe's shell 1 (all 1080).

**Flips of the shell pieces checked first** (`scripts/check_shell_flips.py`, job pdfilmflips, FINAL ok, log in `logs/`): the 7200 copies
through shell 3 and all 7200 flips; every flip tested against every nearby piece by the LP overlap depth of penta_shells.py
(10,966,500 pairs): **0 overlapping pairs** (worst depth 0). Control: the regular dodecahedron's 60 to shell 3 with flips, 0 pairs.
(Earlier: copies through shell 3 clean, pdshell3; body flips clean, pdflips.) So the film shows each shell with its flips.

## Version 4 (6 Dec): one deeper look, the closed skin held, and a seamless loop
DICTO on v3 (with music): "good, but needs to loop, and still not showing mostly capped at end, and colours need a bit more depth, not
so bright"; "really an overall thing, not done one by one"; and on the loop: "it's alright to mix different ways, and then run the film
backwards to loop".

**One look for the whole film** (the same settings in every frame, no passage styled on its own): the app's true-contact colours as
they are, lit as in the app (ambient 0.5 + camera-borne 1.2, Lambert), opacity 0.4, lift 1.1 (v3: 1.6), a small edge-on rim 0.35, the
app's dark edges 0x0b1220 at opacity 0.7, the additive light pass weaker again (0.25 / built^0.7, capped at 0.01), bloom very subtle
(strength 0.15, threshold 0.9), no tone mapping; per-frame depth sort kept. Judged as one contact sheet of nine stills (frame 0, lone
piece, body, flips, shell 2, shell 3, cap, hold, last frame).

**The closed skin reads** by the camera alone: after the cap's last piece (108 s) the camera comes in to 0.85 of the framing distance
and slows (the orbit 0.04 rad/s instead of 0.09), so the end is a close look at the hexagon skin of the shell-4 copies with only the
short tips of the shell-3 flips at the rim.

**Loop: a palindrome.** The forward film is 120 s (3600 frames rendered); the delivered film is those frames followed by the same frames
in reverse (240 s, 7200 frames; frame N-1 and frame 0 each shown twice, so both turning points are held). For the reversal not to jerk,
everything comes to rest at both ends: the orbit speed eases to zero over the first and last 4 s, the camera's rise is a cosine with
zero speed at both ends, the zoom is smoothed with mirror reflection at the ends (zero speed there), and the stars' drift and the five-
pointed stars' turning follow 1 - cos(pi t / T) (at rest at both ends; twinkle is symmetric in time anyway). No fades (v3 faded in and
out). Frame 0 is the star field alone; the first piece flies in at 2 s.

**Passages (v4; forward timings identical to v2/v3 up to the cap):**

| time (s) | passage |
|---|---|
| 0-108 | as v2/v3: lone piece 2-5, ring, body 9.2-26, pause, flips 31-37, shells 1-3 with flips, reversal 85-96, cap 97.5-108 |
| 108-120 | the camera comes in close and slows on the closed skin; at rest at 120 |
| 120-240 | the same film run backwards (frames in reverse), ending at rest on the star field = frame 0 |

**Timeline for the score:** `scripts/export_timeline.mjs` (taken from the music study's export_schedule.mjs, which runs the film's own
code, and extended for the loop) writes `data/events_v4.json`: the forward events exactly as before (first R 5.00 s, ring 6.20-8.30,
body 10.09-26.00, flips 31.00-37.00, shells 39.30-50.95, 59.70-69.95, 75.10-84.45, reversal lifts 85.39-90.00, re-landings by 95.61,
cap 98.10-108.00; story(film time) reproduces every landing to 1.4e-14 s), and each mirrored into the backward half at
t' = (2N - 1)/30 - t with type + 10 (60,760 events). The forward timings match v2/v3, so the existing score fits 0-120 s. For
120-240 s either the score reversed in time or a score generated from the mirrored events works; which one the music uses is the
music study's choice.

**Encodes:** as v3 (scripts/encode.sh, two-pass, H.264 Main 4.1 at 3.5 Mb/s, VP9 at 3 Mb/s), now 240 s: `penta-die-shells-film-v4.mp4`
104.8 MB, `penta-die-shells-film-v4.webm` 89.8 MB. Job pdfilm4 FINAL ok: both 7200 frames at 1920x1080, full decode with no errors
(mp4: h264 Main, level 4.1, 3.49 Mb/s). The contact sheet (12 frames, every 20 s) is symmetric about the middle, as a palindrome must be.

## Version 3 (6 Dec): the app's colours, a little brighter; plays in Firefox
DICTO on v2: "video too bright. I liked the colours as I sent them; I thought a little bright okay, but it has washed the colours out";
and "video stopped playing at the end, said file was corrupt" (Firefox on Ubuntu; v2's mp4 decodes cleanly end to end with ffmpeg, but
it was H.264 High profile level 5.0, which Firefox's decoder may refuse).

**Look, back to his screenshots.** The faces are now lit as the app lights them (ambient 0.5 + a light 1.2 carried with the camera,
Lambert, divided by pi as in three.js) in the app's true-contact colours as they are (no saturation boost), at the app's opacity 0.4, no
tone mapping (as the app), with a lift of 1.6 for "a little bright" and a small edge-on rim (0.35). Edges: the app's dark edge colour
0x0b1220 at opacity 0.7 (chosen over thin light edges by comparing stills with his two screenshots: the dark web is what makes his
radiant star). The additive light pass is about 4x weaker (0.4 / built^0.7, capped at 0.015) and bloom gentle (strength 0.25,
threshold 0.85, only the brightest edges); the per-frame depth sort stays. Pilots: body, flips, shell 2, shell 3 and the capped end in
two edge variants and two brightness levels; the dense late frames keep their colours.

**Playback, at sizes that play everywhere** (DICTO: "it seems a bit pointless to make such a hi-res that won't play anywhere"): two
files only, both 1920x1080, 30 fps, yuv420p, two-pass (`scripts/encode.sh`): `penta-die-shells-film-v3.mp4`, H.264 Main profile level
4.1 at 3.5 Mb/s (max 5, buffer 10), faststart: 54.2 MB; `penta-die-shells-film-v3.webm`, VP9 at 3.0 Mb/s: 46.5 MB. Job pdenc3b, FINAL
ok: both have exactly 3720 frames and decode end to end with no errors; a 640x360 crop of a dense late frame (120 s) from each is clean
(no blocking). The first v3 encode (pdfilm3: H.264 Main 4.1 CRF 18, 150 MB; VP9 crf 28, 89 MB) was not delivered. Encode flags piloted
on 90 frames first (pdenc3). Passages and timings unchanged from v2 (a music score is being fitted to them).

## Version 2 (6 Dec): glowing glass, and the skin closed as far as whole pieces allow
DICTO: "video is mainly good, but why wasn't it translucent like the beautiful pictures I sent, and why didn't it cap completely on the
last cycle"; then "BUT IT'S A VIDEO, IT SHOULD SHOW THE MOST BEAUTIFUL GLOW, not look like coloured pencils".

**Translucent, then glowing.** His pictures were taken in the app's recipe mode: while a recipe guides the build, the app draws the built
pieces see-through (world-poly.js: opacity capped at 0.4, transparent, no depth writes, both sides, one merged mesh in build order with no
sorting; lit by an ambient light 0.5 and a camera-borne light 1.2; edges dark lines 0x0b1220). v2 starts from that (opacity 0.4, no depth
writes, both sides) and makes it glow:
- each face is drawn as light in its true-contact colour (unlit, saturation raised 1.9x, brighter where seen edge-on, like light caught
  in glass) at opacity 0.4 over what lies behind, so the inner structure shows through;
- all 19800 pieces are one instanced mesh sorted far to near every frame, so the layers blend in depth order (the app's unsorted order
  showed as large single-colour wedges in pilots); the six kinds share one 90-vertex template (each has 30 fan triangles), positions and
  colours fetched from a small float texture;
- edges are thin light lines (the face colour lightened), fading as the pieces get small on screen, instead of dark outlines;
- a second, additive pass of the same pieces adds faint light per face and per edge, scaled as 1 / (pieces built)^0.7: where many layers
  lie behind one another the light builds up, so the inside shines as a radiant star at every stage without burning out to white;
- bloom (three.js UnrealBloomPass, strength 0.65, radius 0.5, threshold 0.5) in a half-float target, then ACES tone mapping and sRGB.
Pilots: six rounds of nine stills looked at next to his two screenshots (fully additive glass washed the ball to white and lost the
colours; then alpha glass without the light pass looked flat; then the unsorted wedges; then saturation). Continuous pilot 3 s: no flicker
from the per-frame sort (frame-to-frame mean difference 2.7 grey levels, steady).

**The cap.** A single shell cannot close (its flips stand out as spikes with windows between them); what closes it with whole pieces was
worked out and checked in studies/2026-12-05-penta-die-heptahedra (penta_cap.py, job pdcap, FINAL ok): no set of whole pieces closes the
surface flat (the outer surface always spans at least one shell step); the best, reaching that bound, is to add the next shell's copies
without their flips. So v2 adds a closing passage: the 5400 shell-4 copies arrive in a wave from the first piece (0 overlaps with
everything, LP-checked) and close the windows of shell 3. After it the solid is closed to the die scaled by 10/3, a hexagon skin is
90-98% complete half a step further out, and only the tips of the shell-3 flips stand half a step proud (the v1 end had only half the area
covered at that level, with windows reaching a full step deeper).

**Passages (v2, 124 s, 3720 frames):** as v1 to 96 s, then

| time | passage |
|---|---|
| 96-97.5 | hold |
| 97.5-108 | the last pieces close the skin: shell-4 copies (5400, no flips), a wave across the sphere |
| 108-124 | the full structure (19800 pieces) turning; fade out 121-124 |

Output: `penta-die-shells-film-v2.mp4` and `penta-die-shells-film-v2-sheet.png` in the reading folder (v1 kept). Job pdfilm2 (8 workers;
`scripts/run_film.sh` now takes the three.js r185 package folder, whose `build/` and `examples/jsm/` the frame server serves as `vendor/`
and `addons/`). The description below is of v1, kept for the record of its look; the timeline and geometry hold for v2 up to 96 s.

## Passages (seconds of film)

| time | passage |
|---|---|
| 0-2 | stars only (fade in over 1.5 s) |
| 2-5 | the first R flies in alone, slowly turning into place |
| 5.5-8.3 | the other four R of its face: the ring of 5, one every 0.7 s |
| 8-26 | the body, face by face (355 pieces), accelerating: gaps from about 0.9 s down to 0.02 s |
| 26-31 | pause: the finished body turning (hexagon skin, dark pit fans) |
| 30-37 | the 360 flips burst out of their pieces as rays |
| 38-51 | shell 1: 1080 copies, each followed by its flip, a wave across the sphere from the first piece |
| 51-59 | slow turn (the slow middle passage) |
| 59-70 | shell 2: 2160 + 2160, faster |
| 70-74.5 | turn |
| 74.5-84.5 | shell 3: 3600 + 3600, faster again |
| 85-90 | reversal: shell 3 unpeels, pieces lifting off in reverse order (about 70% of it) |
| 90-91 | hold |
| 91-96 | forward again: shell 3 closes |
| 96-110 | the full structure turning slowly; fade out 107-110 |

Pieces ease into place (cubic ease-out) from slightly outward along their radial direction with a small turn; flips grow out of their own
piece. Camera: slow orbit (faster in the turns), gentle rise and fall, zooming out ahead of each shell so that its farthest corner stays in
frame. Faces: opaque, flat-shaded, soft key + fill light; edges crisp and thin (about 1.5 px, dark), drawn in the face shader so they
stay the same width at every distance.

## How

- `page/index.html`, `page/film.js`: three.js (r185; its build files `three.module.js`, `three.core.js` go in `page/vendor/`, not
  committed). No clock: `renderFrame(f)` sets the scene for frame f and returns the PNG. The reversal is a story-time function of film
  time, so it is exactly the forward build run backwards.
- `scripts/render.mjs`: headless Chromium (Playwright, software WebGL) renders a frame range to PNGs.
- `scripts/run_film.sh`: 6 workers, then ffmpeg (mark overlay, fades, H.264) and a 12-frame contact sheet; FINAL ok only when ffprobe
  counts 3300 frames at 1920x1080. Job pdfilm.
- Order of work: three pilots of spot frames (looked at: colours, edges, stars, black, framing; zoom fixed twice) and a 3 s continuous
  pilot, then the full film.

Output: `penta-die-shells-film.mp4` and `penta-die-shells-film-sheet.png` in the reading folder (the mp4 is not committed).

## Grade matched to DICTO's screenshots (6 Dec; DICTO: "colours too pasty and pastel"; "as I said from the very beginning, like my screenshots")
Measured (shape pixels, value > 0.12): DICTO's two recipe-mode screenshots: saturation 0.25-0.28, brightness (value) 0.31-0.32. Film v4
ungraded at 34/46/70 s: saturation 0.23-0.25, brightness 0.41-0.46: the pastel look was too much BRIGHTNESS, not too little colour.
A first grade (saturation 1.55, contrast 1.18; job pdgrade) overshot (saturation 0.40-0.44). Tuned on frames to eq=saturation 0.82,
contrast 1.10, gamma 1/1.30 (saturation ~0.29, brightness ~0.29-0.33), plus light sharpening; 720p VP8 4 Mb/s with Vorbis (job pdgrade2,
FINAL ok, 7200 frames), then the singing-bowl score (music study section 5) put under it: FILM-BEST-penta-die-loop-bowls.webm.
Colour changes are grades on the finished film (minutes), not re-renders.

Web release (6 Dec, deployed): light encodes for the site, job pdfilmlight: VP9 and H.264 Main at ~950 kb/s, 7200 frames each, 0 decode errors (FINAL ok after the encode; the job's last line was the later audio mux, so the gate flagged it), then the exact-timing score muxed: penta-die-film.webm 32.6 MB, .mp4 32.5 MB; home loop 7 MB. Site: dictospheres fc2ead2 + k-mix rebuild 09ba0aaf2 (CI success).
