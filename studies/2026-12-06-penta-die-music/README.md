# The Penta-die film's music: a score that composes itself from the pieces' own tones (6 Dec 2026)

DICTO: first "music based on Tubular Bells that composes itself"; then "perhaps we could do something with the musical theory we
investigated to do with heptahedra, chords etc."; and the style he hears: "Philip Glass minimalism and Tubular Bells tones and harmony".
With Claude (Anthropic). For DICTO, not for publication.

**Known:** the tones of a shape as a room with hard walls (Neumann Laplacian), the method of studies/2026-12-02-sound-of-heptahedra;
the film's schedule (studies/2026-12-06-penta-die-film). **New here:** the tones of the four Penta-die heptahedra R, S, A, B and of
their flip pairs, and a score generator that turns the film's placement timeline into music built only from those tones.
**Original:** no melody, motif, chord progression or arrangement of Tubular Bells, of any Glass work or of any other existing work is
quoted or imitated; the style words describe the means (a steady pulse, repeated short figures, additive growth, struck bells over a
sustained chord), and every pitch is a computed tone times a power of two.

> **Status box.** v1 scored and muxed (job pdmscore FINAL ok); v2 (124 s, closing passage of shell-4 copies) scored and muxed (job
> pdmscore2 FINAL ok). The v3 render (colours toned down) has exactly the same event timeline as v2
> (checked, logs/export_v2.out), so the v2 score is muxed into it unchanged (scripts/mux_v3.sh, job pdmv3b FINAL ok, into the delivered encode, inputs identical by checksum to the reading-folder films: WebM with
> Opus and mp4 with AAC, 3720 frames each, audio decoded end to end to 124 s, no decode errors; logs/mux_v3.out). Information only; nothing claimed about the tones.

## 1. The tones (scripts/tones.py; jobs pdmtones; logs/tones_n12/18/24.out, tones_table.out; data/tones_n*.json)

Method as the 2 Dec study: Neumann Laplacian, scikit-fem quadratic (P2) elements, the 13 lowest eigenvalues, reported at volume 1
and at true size (the die's own scale); flip = point reflection through O + (a1+a2+a3)/2, ai = (2/3)(Xi − O); piece + flip = the
parallelepiped on a1, a2, a3 (checked for all four: volume exactly 2 × piece). A′ and B′ are mirror images of A and B: same tones.

**One change: the mesh.** The study's mesh (the shape fanned from its centre, refined) did not settle for these pieces, which are
long and thin (from the die's centre out to a small face): levels 3 and 4 agreed in the lowest tone (1.4e-4) but differed by 3% in
tone 4 and 12% in tone 7 of R (logs/tones_fan_L3.out, tones_fan_L4_partial.out; that run was stopped). Each shape is now meshed in
its own cell coordinates X = O + α a1 + β a2 + γ a3: the pair is 0 ≤ α, β, γ ≤ 1 and the piece its half α + β + γ ≤ 3/2 (#126). With
u = α, v = α + β, w = α + β + γ every face plane has the form x_i = c or x_i − x_j = c, so the Kuhn (Freudenthal) triangulation of the
grid of step 1/n fits the shape exactly, with no cutting and no gaps. Checked: the mesh volume equals the shape's, and its hull corners
equal the heptahedron of penta_die_heptahedra.json.

**Controls.** The unit cube by the same mesher: largest error against π²(l²+m²+n²) 1.6e-4 (n = 12), 1.0e-5 (n = 24). Levels:
n = 18 against n = 24, tones 1-8, at most 2.5e-4 in λ (0.2 cents) for the pieces and 5e-5 for the pairs (n = 12 against 18: 1.4e-3).
The film's own shapes (app geometry) are congruent to R, S, A, B (sorted corner distances equal to 2e-16 after one common scale
3.07235; A_TWIN and B_TWIN up to mirror), so they carry the same tones.

**The earlier alert (pdmtones, first run).** The first run compared the FE tones of the film's A_TWIN with the json A and found
1.7e-2 (B_TWIN 2e-13). This was the centre-fan mesh, not the geometry: the film's own A differed from the json A by exactly the same
1.7e-2, because the two descriptions list the corners in different orders, so the fan triangulated A's faces differently, and that mesh
was not settled. The congruence check above shows that A, A_TWIN, B and B_TWIN in the app data are exact copies of the json pieces
(the twins as mirror images). There is no app data issue. The rerun passed and the alert is cleared.

**Table (n = 24, true size; cents from tone 1).**

| shape | λ1 at volume 1 | lowest tone, cents above R's | tones 2-8 above its own tone 1 (cents) |
|---|---|---|---|
| R | 1.00693 | +0.0 | 910, 1496, 1936, 2286, 2453, 2574, 2683 |
| S | 0.88937 | −3.5 | 910, 1496, 1937, 2286, 2474, 2575, 2707 |
| A | 0.97467 | −10.8 | 910, 1496, 1936, 2283, 2424, 2572, 2658 |
| B | 1.09349 | −0.1 | 910, 1496, 1936, 2170, 2286, 2458, 2576 |
| R pair | 0.67033 | −752.2 | 752, 1252, 1662, 1981, 2248, 2485, 2689 |
| S pair | 0.59201 | −755.8 | 752, 1252, 1662, 1981, 2248, 2485, 2689 |
| A pair | 0.64879 | −763.1 | 752, 1252, 1662, 1981, 2249, 2485, 2690 |
| B pair | 0.72830 | −751.9 | 752, 1251, 1662, 1981, 2248, 2485, 2689 |

Facts seen (information, not claims):
- At true size the four pieces sound almost in unison. Their lowest tones lie within 10.8 cents: R and B agree to 0.1 c, S is 3.5 c
  below R and A is 10.8 c below. Their first four tones stand in the same ratios (910, 1496, 1936 cents) to within 1 c.
- Every pair sounds 752 cents below its piece (R −752.2, S −752.3, A −752.3, B −751.8). That is 50 c wider than a just fifth
  (702 c) and 62 c narrower than a minor sixth (814 c). The same interval holds for all four kinds to within 0.5 c.
- (CORRECTED 6 Dec, tonal-harmonies study: these are the pair's tones 2, 4, 6, 8, its modes even under the point reflection, not tones 2-5.) The pair's even tones 2, 4, 6, 8 repeat the piece's tones 1-4 to within about 1 cent (R: 220.00 / 220.01, 372.13 / 372.16, 521.99 / 522.10,
  673.30 / 673.54 Hz on the score's scale). The flip "answers" its piece on the same notes, with one tone below them.
- Compare the 2 Dec study, where D, I and C (also long pieces) had pairs 585-745 c below.

## 2. The film's timeline (scripts/export_schedule.mjs; data/events_v1.json, events_v2.json; logs/export_v*.out)

The export **runs the film's own code** (read only). It cuts the timeline, helpers, schedule and camera sections out of page/film.js
by their section markers and runs them with three.js's core classes and the film's data.json. So the random waves, the reversal and the
camera are exactly the film's. For every piece it gives the landing time (film seconds), the kind, copy or flip, the passage and the
shell. In the reversal it also gives the lift-off and the landing again. It records where the piece is on screen at that moment
(for stereo).
v1 = film.js at commit 2eb459914 and v2 = film.js at commit 88234e11a (the v2 render). The script takes `git show <commit>:…` output.

Checks against the film's README and frames:
- v1: first R at 5.00 s; ring 6.20-8.30; body 10.09-26.00; flips 31.00-37.00; shell 1 39.30-50.95; shell 2 59.70-69.95;
  shell 3 75.10-84.45.
- v1 reversal: 5290 pieces lift off at 85.39-90.00 s (73.5% of shell 3, where the README says "about 70%") and all land again by
  95.61 s. 14400 pieces.
- v2: the same, plus the cap of 5400 shell-4 copies at 98.10-108.00 s; 19800 pieces; 124 s.
- story(film time) reproduces every landing to 1e-14 s.
- The v1 contact sheet (frames 138 + 275k) agrees: one piece in flight at 4.6 s, the flips half out at 32.1 s, shell 1's wave edge
  at 41.3 s, shell 2 starting at 59.6 s, the unpeeled edge at 87.1 s.

## 3. The mapping (scripts/score.py)

- **Pitch.** Tone k of a shape (k = 1..8) = ANCHOR × √(λ_k / λ_1(R)), at true size. ANCHOR (R's lowest tone) = 220 Hz is the one free
  number, the size of the room. The register comes from octave layers only (× ½, 1, 2, 4).
- **Chords.** The candidates are the six lowest tones of each shape, folded into one octave. The chord chosen is the most consonant
  set, scored by the distance in cents of every interval from the nearest simple just interval (1/1, 2/1, 3/2, 4/3, 5/4, 8/5, 6/5,
  5/3). The less simple intervals carry a small extra cost, and a large one applies when two notes are within 70 c of each other
  (no doubled or beating pitch).
- **Slow harmony.**
  - Opening: R alone.
  - As each new kind enters, one note changes.
  - At the flips (pair tones now exist): a new chord, plus an answer chord of pair tones.
  - At each shell: one note kept, two change.
  - The close: the last chord together with its answer.
- **Process.** A steady pulse of 0.25 s.
  - Each line is a short arpeggiated figure on the current chord. A line sounds on its beat when a piece lands in that beat, so it
    is locked to the placements.
  - From the body on, a line keeps repeating, softer and softer, while nothing lands.
  - A figure grows by one note as that line's pieces are added, and changes only at the end of a phrase, so every phrase repeats
    whole (additive).
  - Lines accumulate: body = one bell line, flips = an answering line on the off-beat, each shell adds a line (one or two octaves
    higher, with other figure lengths). Older lines go softer when a newer one enters.
- **Reversal.** Every lift-off sounds a time-reversed bell, which swells and ends on its beat. It steps the figures backwards, and
  the figures shrink as pieces leave (subtractive). Landing again runs them forward.
- **Turns.** The sustained chord swells (the kinds present; the answer as well once the flips exist). A deep bell marks each change
  of chord.
- **Close.** The fullest chord, struck in two octaves and gently rolled, then left to decay over the sustained chord to the film's
  fade.
- **Timbre.** A struck bell made of the shape's own eight tones. The chord note is one of them, brought out, with the others soft and
  the higher ones dying sooner, so no frequency is foreign to the shape. The struck notes sit over a soft bed of the chord in pure
  tones with slow shimmer.
- **Sound.** 48 kHz stereo. Each line has its own place, nudged by where the pieces land on screen. A simple reverb (an exponential
  noise tail of 2.8 s that grows darker as it decays). Band 35 Hz-11 kHz. Slow zero-lag levelling (2.5:1, so the full shells do not
  dwarf the single strikes). Peak normalised to −1 dBFS, 16-bit with dither.
- **Density.** There is at most one note per line per beat, so thousands of placements per second become a calm, steady pulse.
  The number of pieces in a beat sets only the loudness, which grows with log10 of the count.

**The harmony that came out** (v1/v2, cents above the chord's lowest note; nearest just interval and deviation):
- R alone (5 s): R4, R1 +463.5 (4/3 −34.5), R3 +759.3 (8/5 −54.3). An open, slightly tense chord.
- S, A, B enter (10.1-10.7 s): one note at a time, to A4, B1 +475.0 (4/3 −23.0), R3 +770.9.
- Flips (31 s): A2, A6 +314.1 (6/5 −1.5), R-pair3 +800.6 (8/5 −13.0). This is a major chord in first inversion, close to just.
  Its answer in pair tones is the same chord: A-pair4, A-pair5 +318.7 (+3.1), R-pair3 +800.3 (−13.4).
- The shells alternate between this chord and a near neighbour: A-pair4, A6 +313.8 (−1.9), B-pair3 +800.3 (−13.4). Its answer:
  S-pair4, A-pair5 +311.5, B-pair3 +793.0.
- The close: the chord with its answer, five notes. In v1 (close at 96 s) A-pair4 and S-pair4 lie 7.3 c apart and give a slow
  shimmer. In v2 (close at 108 s, after the shell-4 line of the cap) A2 and A-pair4 lie 0.3 c apart, A6 +314.1 and A-pair5 +319.1,
  and R-pair3 +800.6.

## 4. Outputs and checks

| version | length | notes (reversed) | peak | RMS | clipped samples | energy > 4 kHz | muxed film |
|---|---|---|---|---|---|---|---|
| v1 | 110.00 s | 1019 (95) | −1.00 dBFS | −15.5 dBFS | 0 | 0.00% | 3300 video frames = the film's, 1 audio stream, audio 110.000 s = video |
| v2 | 124.00 s | 1297 (95) | −1.00 dBFS | −14.8 dBFS | 0 | 0.00% | 3720 video frames = the film's, 1 audio stream, audio 124.000 s = video |

Excerpt first (26-46 s: the turn, the flips answering, shell 1 entering): peak −1.00, RMS −13.1 dBFS, 0 clipped. The dense check
(76-96 s: shell 3 and the reversal) passed the same checks. The check plots (spectrum, spectrogram, loudness over time; data/score_v1-check.png, score_v2-check.png) were looked at:
the music builds in steps at each passage, dips in the hold at 90-91 s, and decays at the close; there is nothing above about 5 kHz.

**Interlude** (DICTO wanted something to listen to while the film renders): the same generator driven by an imagined growth instead
of the film (scripts/interlude_events.py: the first R, ring, body, turn, flips, shell 1, turn, part of shell 2, close). 82 s, peak
−1.00 dBFS, RMS −15.1, 0 clipped (logs/interlude.out).

Reading folder: penta-die-music-interlude.ogg/.wav; penta-die-film-v1-music-excerpt.ogg; penta-die-shells-film-v1-music-excerpt.mp4;
penta-die-film-v1-music.wav/.m4a/.ogg; penta-die-shells-film-v1-music.mp4; the same for v2; and
penta-die-shells-film-v3-music.webm (Firefox) and penta-die-shells-film-v3-music.mp4. No audio is committed here.

## How to regenerate

1. Tones (job pdmtones): `tones.py N data/tones_nN.json <film page/data.json>` for N = 12, 18, 24 (sound venv), then
   `tones_table.py data/tones_n18.json data/tones_n24.json`.
2. Timeline: `git show <commit>:studies/2026-12-06-penta-die-film/page/film.js > film.js`, then
   `node export_schedule.mjs film.js <film page/data.json> <three r185 three.core.js> data/events_vX.json 1`.
3. Score and mux (jobs pdmscore, pdmscore2): `render_mux.sh data/tones_n24.json data/events_vX.json <film.mp4> <out prefix>
   <static ffmpeg dir>`. This writes the WAV, M4A, Ogg, check plot, log and the muxed mp4 (video copied unchanged). FINAL ok only
   when the score checks pass and the muxed film has the film's frames and a full-length audio track. An excerpt:
   `score.py tones events out START DUR`.

## 5. v4: singing bowls, a drone and an overtone chant (`score.py ... --bowls --palindrome`; job pdmbowls FINAL ok)

DICTO on the score in film v4: "music good, but a little more overtone-chant feeling, like singing bowls or overtone chants in
Tibet". Timeline: the film study's data/events_v4.json. Its forward half (types 0-2, 0-120 s) is the same event list as v2/v3, with
the close from the last landing (108 s) to the turning point (120 s). The 120-240 s half is the forward sound reversed in time, as the
film runs its frames backwards. The joint at 120 s is continuous, and the piece ends in silence, as it begins, so it loops.

What changed:
- **Singing bowls replace the bells.** Each bowl is made of the shape's own eight tones (the chord note brought out). Every tone is a
  pair of partials 0.5-3 Hz apart, so it beats slowly as real bowls do. The decay is very long: chord-change and closing bowls ring
  8-24 s, pulse bowls 2.5-7 s. The attack is softer (25 / 10 ms), and each bowl is the same on every run (fixed seeds).
- **Rubbed bowls on the held chords.** The bed's chord tones become rubbed bowls: two beating partials plus the shape's next tone,
  swelling slowly (periods of 11-25 s).
- **A drone,** continuous and very soft (about −16 dB against the rest). It sits on the current chord's lowest tone an octave down
  (83.6-92.4 Hz), with harmonics 2 and 3, each beating, and a soft sub-octave. It glides over about 3 s at each change of chord.
- **An overtone chant on the drone** (about −14 dB). The voice is the drone's harmonics 1-40 (amplitude 1/h^0.8) through a broad
  vowel formant (650 Hz). A narrow second formant (width 0.16 of a harmonic) sweeps slowly from harmonic to harmonic, holding each
  about 3.5 s with a 1.2 s glide, so single harmonics ring out one by one. It sings in phrases of 11 s with a 1.5 s breath. It sings
  only harmonics within 15 cents of a computed tone (any octave):
  - 83.60 Hz: harmonics 4, 7, 8, 11;
  - 84.01 Hz: 4, 6, 7, 8, 11, 12;
  - 92.44 Hz: 4, 5, 8, 10, 11.
  (Harmonics 4 and 8 are octaves of the drone, itself a computed tone.)
- **The pulse is softer:** the process lines are at 45% of their earlier level, so the bowls and the chant lead. The process itself
  is unchanged.
- It uses only the computed tones and is original: no chant, melody or piece of any tradition is quoted. The style words name the
  means only.

Checks: 240.00 s, peak −1.00 dBFS, RMS −14.7 dBFS, 0 clipped samples, energy above 4 kHz 0.00% (logs/score_v4_bowls.out). The check
plot (data/score_v4_bowls-check.png) is mirror-symmetric about 120 s, and the chant's breaths and the drone's glides are visible. A
30 s excerpt (28-58 s) was delivered first. Reading folder: penta-die-film-v4-bowls.ogg / .wav and penta-die-film-v4-bowls-excerpt.ogg.
The main session muxes it into the graded film.

## 6. The ground bowl: the seventh piece, the Penta-die's symmetry heptahedron (`--ground=data/ground_bowl.json`; job pdmground FINAL ok)

DICTO approved: the symmetry heptahedron as the great ground bowl at the turning points of the bowls score. Its tones are those of
studies/2026-12-06-tonal-harmonies section 5 (job tonal-sym2: Neumann, P2, Delaunay mesh; last-level change under 0.05 c; R by
the same mesher agrees with this study's n = 24 tones to 1.1e-4). At true size on this score's scale they are 214.14, 251.65,
367.98, 376.22, 448.86, 518.53, 542.33 and 569.37 Hz (data/ground_bowl.json).
- **The bowl.** Each of the eight tones is a pair of partials beating 0.5-3 Hz (different in the two channels, for width), and the
  lowest tone sounds an octave down too (107.07 Hz) for weight. Tone 1 rings about 26 s (higher tones a little less) and the sub
  about 30 s; the template is 70 s long.
- **Where it sounds.** The film is a palindrome, and anything placed in the forward half is mirrored. A struck bowl is not
  symmetric in time, so at the two turning points it is placed so that the mirror makes it whole:
  - At the turn (120 s), the forward half holds the bowl time-reversed, ending exactly at 120 s. The mirror adds the real ring after
    120 s. So the ground bowl swells into the turn and rings out after it.
  - At the loop's ends (0 / 240 s) a strike at 0 s works the same way: it rings out after 0 s, and its mirror swells into 240 s.
  - The partials start in phase as cosines, so at each mirror point the sound reaches its crest smoothly: no jump and no kink.
    Largest sample step at 120 s: 0.012, against a 99.99th percentile of 0.047. At the loop joint, the last sample equals the first.
  - It is also struck at 5.00 s, when the first piece arrives (a 30 ms soft attack). Its mirror is a swell into 235 s.
- **Level.** The bowl is kept out of the slow levelling (so it is not squashed), gets the same reverb, and is added after the
  levelling. Its first 6 s of ring is set 3 dB under the music's body (RMS of 20-100 s), so it crowns the music without covering it.
  Measured, 50 ms RMS against the bowls score without it:
  - 0-4 s: −22.6 dBFS (the music is silent there);
  - 5-12 s: −16.2 against −20.7;
  - 114-126 s: −13.8 against −15.3;
  - elsewhere unchanged within 0.4 dB.

Checks: 240.00 s, peak −1.00 dBFS, RMS −14.5 dBFS, 0 clipped samples, energy above 4 kHz 0.00% (logs/score_v4_bowls_ground.out;
data/score_v4_bowls_ground-check.png). Reading folder (DICTO's naming, identifier first): MUSIC-bowls-full-240s-with-ground-bowl.ogg,
with the .wav in old-films-and-audio/. The main session puts it under the film.

## 7. Exact timing where landings are sparse (`--exact`; job pdmexact FINAL ok)

DICTO: "yes, sounds more honest; the opening felt generalised to me". Wherever landings are sparse, every piece now strikes its own
bowl exactly at its landing time: no pulse quantisation and no merging. The bowl is made of the tones of the piece's own kind (R, S,
A/A′ or B/B′; a flip uses its pair's tones), with tone 1 brought out, in the octave layer of that passage's line.
- **Sparse.** A landing is sparse when its gap to the nearer neighbouring landing (landings and landings again, forward half) is over
  0.15 s. The weight fades smoothly from 0 at 0.10 s to 1 at 0.20 s, which is the crossfade between the two regimes.
- **Openings.** Each passage's opening always strikes exactly. For the flips, the shells and the cap (which open densely), that is
  the first landing, plus the landings after it, at most 6, while they are more than 0.03 s apart (the flips' first rays come 54,
  40, 36, 34 ms apart). The first R, the ring and the body's opening are sparse by the gap rule.
- **Count.** 32 landings strike exactly: the first R (5.00 s), the ring of four (6.20, 6.90, 7.60, 8.30 s), the body's opening
  pieces from 10.09 s, the flips' first rays, and the first landing of each shell and of the cap.
- **The pulse.** Pulse lines and their free repeats are scaled by (1 − weight) near each landing, so they sound only where landings
  are dense, with the grouping into chords and swells there as before.
- **Other strikes.** The deep chord-change bowls now strike exactly on the landing that brings the new kind (attack peak aligned).
  The ground bowl's strike at the first piece is aligned so that its attack peaks at 5.00 s.
- **Attack alignment.** The small bowl's 10 ms raised-cosine attack starts 10 ms before the landing, so its peak falls on the landing
  time. With --exact a bowl's beating partial pairs start in phase, so the sound peaks at the strike, not tens of ms later.

Checks (logs/score_v4_bowls_exact.out):
- Every exact strike's attack peak is placed within 0.010 ms of its landing.
- In each strike's own sound (its bowl as placed), the audible onset (the envelope's half-peak) is 3.5-5.2 ms before the landing,
  inside the 10 ms required.
- A check inside the mix is not possible, because the earlier bowls are still ringing when the next lands. A first try showed this.
- 240.00 s, peak −1.00 dBFS, RMS −15.1 dBFS, 0 clipped samples, energy above 4 kHz 0.00%.
- The ground bowl, drone, chant, levels and palindrome joints are as in sections 5-6.

Reading folder: MUSIC-bowls-exact-timing-240s.ogg (the .wav in old-films-and-audio/).
