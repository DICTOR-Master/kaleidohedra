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
