# Keyed DNA kit (9 December 2026)

For DICTO, not for publication. DICTO's idea (9 Dec 2026: "i thought of DNA before can a useful DNA model be built?", queued after the
scaling test). Computation, checking and drafting with Claude (Anthropic). All computation and rendering on the compute host.

Known: the B-DNA double helix is right-handed, 34.3° twist and 3.32 Å rise per base pair, 10.5 base pairs per turn, diameter 20 Å
(table in Wikipedia "Nucleic acid double helix", opened 9 Dec 2026). It is a helix, not a lattice. The Boerdijk–Coxeter helix
(regular tetrahedra face to face; Boerdijk 1952, Coxeter) has an irrational twist. Every tetrahedron with three corners cut at a third,
one corner kept, is the DICTO heptahedron of #126; for the trirectangular tetrahedron it is the half-cube, and piece + flip = the cube.
New here: which cuts make a sound tetrahelix column; a model kit of DNA in which one piece shape, with marks, admits only the pairs A–T,
T–A, G–C, C–G, keeps the two strands antiparallel, and stacks only by a 36° (or 720/21°) right-handed screw, each proved by a complete
exact census with controls. Question answered: can a useful keyed DNA model be built from DICTO heptahedra? Yes, as a model kit
(teaching): one shape, four letters, one hand. This is not a space filling of DNA and not new biology.

> **Status box.** Steps 1–3 exact (Fractions; sympy for the 36° and 720/21° turns: zero tests by `.equals`, signs by sympy's certified
> evaluation; the 720/21° case relies on sympy's evaluation of cos(2π/21)). Contact areas and render geometry in floats. Mark positions
> are points (bumps and sockets at points of the faces); physical studs need radius below the margin 0.071 (edge 1). Proportions are not
> DNA's (see Step 2). No paper changed; no app, no public action.

## Step 1. The tetrahelix cut as in #126 (scripts/tetrahelix.py, FINAL ok, logs/tetrahelix.log)

Vertices v_n = (r cos nθ, r sin nθ, n h), r = 3√3/10, h = 1/√10, cos θ = −2/3 (edge 1). All squared distances are rational
((27/50)(1 − cos kθ) + k²/10), so every vertex has rational coordinates in the affine frame of v0..v3: exact.

- **Works, with exactly one rule.** Of the 16 choices of kept corner in two consecutive tetrahedra, exactly 4 meet on the whole shared face
  (hexagon on hexagon, or pentagon on pentagon with the same kept corner); they form one cycle, so the whole column is forced up to
  4 phases: **keep every fourth vertex of the helix** (v3, v7, v11, …), four pieces round each kept vertex, consecutive groups meeting
  hexagon to hexagon. Every uniform rule (the same corner in every tetrahedron) fails (control).
- No overlaps: T_k, T_k+1 and T_k, T_k+2 separated by planes (exact, k < 20); T_m for m ≥ 3 lies above T_0. Pieces are 8/9 of their
  tetrahedra (cut corners 1/9, exact). One piece kind (the regular DICTO heptahedron, achiral); the column itself is handed.
- **Twist.** Per piece arccos(−2/3) = 131.81°, an irrational fraction of a turn (Niven: 2 cos θ = −4/3 is not an algebraic integer).
  Each of the three strands (v_n, v_n+3, …) turns 3θ − 360° = **35.43° per step (cos = 22/27), 10.16 steps per turn**, rise 0.949,
  against B-DNA 34.3°, 10.5 per turn. Close in twist, far in shape: rise/diameter 0.913 against B-DNA 3.32/20 = 0.166. No rational
  twist, so no key can be periodic along it; this is why Step 2 builds its own column.

## Step 2. The screw column (scripts/dna_kit.py, FINAL ok, logs/dna_kit.log)

- **Base pair = the unit cube cut by its regular hexagon** x + y + z = 3/2 into two half-cubes (#126 pieces of the trirectangular
  tetrahedron), kept corners O = (0,0,0) and O′ = (1,1,1). The second half is the first turned by the half-turn R about the horizontal
  line through the centre along (1, −1, 0) (exact: it is the point reflection composed with the piece's own mirror x ↔ y). R plays the
  dyad: it reverses up and down, so **the two strands run antiparallel**. One piece shape for every base.
- **Column:** pair k = S^k(pair 0), S = turn by φ about the vertical axis through (1/2, 1/2) and rise 1; φ = 36° (10 per turn) or
  720/21° = 34.2857° (21 pairs in two turns, 10.5 per turn, 0.014° from B-DNA's 34.3°). R S R⁻¹ = S⁻¹, so the second strand is the
  same screw run downward. Pairs lie in the slabs k ≤ z ≤ k + 1, the two halves on the two sides of the hexagon: no overlaps; the
  hexagons meet whole; pair on pair the contact is 0.834 of the square, triangle on pentagon along a strand 0.084 (of the triangle's 0.125),
  the same at every step.
- **Works as a model kit.** The bare cubes do not force the twist (control: every turn fits); the keys of Step 3 do. Honest differences
  from B-DNA: rise/diameter 0.707 (B-DNA 0.166: the kit is about four times too tall per pair), and the two strands are half a turn
  apart (equal grooves; B-DNA has a major and a minor groove).

## Step 3. The keys (scripts/dna_kit.py)

Ice-key method (paper 2026-12-07-ice-stackings §5): bumps shaped by the piece's own letter, sockets shaped by its partner's letter;
a contact fits when every bump meets a socket of its shape and bare meets bare.

- **Pairing key (hexagon).** Every isometry mapping the hexagon onto itself: 24; proper with the second piece on the far side: 6.
  A complete search over all 728 non-empty markings of the six hexagon corners (bare / bump / socket) finds 6 that fit exactly the
  Watson–Crick pairs in the dyad placement and nothing else; the chosen one has two marks: **a bump of the own letter at corner
  h2 = (1/2, 1, 0), a socket of the partner letter at h4 = (0, 1/2, 1)** (R swaps h2 and h4; drawn pulled 0.62 of the way toward the
  hexagon centre). Census: of 16 letter pairs × 6 placements, it fits exactly 4: A–T, T–A, G–C, C–G, each in the dyad placement.
  Controls: unkeyed hexagon fits 96 of 96; A–C, G–T, A–A rejected.
- **Stacking key.** Two studs on each piece's small triangle (z = 1): (7/40, 9/40) and (13/40, 3/40) (grid search, denominator 40,
  for the largest margin; margin 0.071 for both twists); two sockets on its pentagon (z = 0) at the stud positions turned back by φ.
  Census (every proper placement of a pair on a pair with every bump in a socket, both ways): **exactly 1, and it is the screw S**, for
  φ = 36° and 720/21°, with two stud shapes and also with one stud shape. The pair's marks are carried to themselves by R, so turning the
  upper pair over adds nothing. Controls: turns 0°, −36°, 72°, 18°, 216°, 34° rejected (36° kit); unkeyed pairs fit every turn; mixing
  the two kits in one step admits no placement.
- **Polarity (5′→3′).** Along one strand a piece pointing up fits on a piece pointing up in exactly one way (the screw); a piece pointing
  down (triangle on triangle) in none: studs meet studs. With the pairing key fixing the dyad, the strands are forced antiparallel.

## Step 4. The kit and the renders (scripts/figs.py, shots.sh, compose.py, all FINAL ok)

- **Kit:** one piece shape (the half-cube); **four kinds** (A, T, G, C: the hexagon bump shaped by the own letter, the socket by the
  partner's; stacking marks the same on all); **one hand**: the bare half-cube is achiral, the marked piece is chiral (no mirror keeps its
  marks, exact), so the kit builds only the right-handed column; its mirror kit would build the left-handed one. Per turn: 10 base pairs =
  20 pieces (36° kit) or 21 pairs = 42 pieces per two turns (720/21° kit). No separate backbone pieces: the kept corners are the
  backbone, two helices of corners at radius √2/2.
- **Card:** renders/cards/dna-kit.png (copy: ~/Documents/papers-to-read/RENDER-dna-kit-0912.png): one base pair A–T pulled apart; the
  pairing key opened like a book about the dyad axis; a G–C pair's top face from above and the next pair's bottom face from below; one
  turn (strand 1 ATGCGTACCA) lying on its side with the two strands through the kept corners. Shots: renders/shots/kit/p0–p4.png.
  Colours label letters (neutral palette), not the app's solid colours.

Run order (compute host): `python3 tetrahelix.py`, `python3 dna_kit.py` (writes logs/kit.json), `python3 figs.py`,
`PLAYWRIGHT_DIR=… ./shots.sh kit`, `python3 compose.py`.

## Sources

Opened: Wikipedia, "Nucleic acid double helix" (table of A-, B-, Z-DNA: B-DNA right-handed, 34.3°, 10.5 bp/turn, 3.32 Å, 20 Å; the
page cites Rich, Nordheim & Wang 1984, Annu. Rev. Biochem. 53:791, doi:10.1146/annurev.bi.53.070184.004043; Sinden 1994; Ho 1994,
PNAS 91:9549 — not opened). Wikipedia, "Boerdijk–Coxeter helix" (coordinates, irrational twist; cites A. H. Boerdijk, "Some remarks
concerning close-packing of equal spheres", Philips Res. Rep. 7 (1952) 303–313, and H. S. M. Coxeter, Regular Complex Polytopes,
Cambridge 1974 — neither opened). Coordinates r = 3√3/10, h = 1/√10 checked exactly here (all edges 1). Methods: #126 (the cut),
papers 2026-12-07-ice-stackings §5 (the key rule and census style) and 2026-12-07-metal-stacking-key (placement census).
