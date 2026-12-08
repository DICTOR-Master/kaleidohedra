# Gap A: rigidity of the four keyed ice cells (#131 §5 "Open: rigidity"; DICTO 8 Dec 2026, "1 and 3 go ahead")

With Claude (Anthropic). Exact arithmetic throughout (Fractions in the u-coordinates of #131's exact_ice.py: real point = diag(1, √3, √(2/3)) u,
metric G = diag(1, 3, 2/3), every corner rational). All runs on the compute host, each under 5 minutes; logs in logs/. Method copied from
#133 (study 2026-12-08-metal-additions, exact_key.py and Theorem 6): census of every face-to-face placement of one cell on another, then a
local argument. Representative sectors only (one cell and its face neighbours, one edge star), no shells.

## Question
Does every face-to-face tiling of space by copies of the four keyed oxygen cells of #131 (cc, hh, hc, ch; key of §5: bumps/sockets on the
slanted hexagons, nine-gon only on nine-gon, bare horizontal hexagon only on bare horizontal hexagon, triangles unmarked) have the contacts
of a layered bond graph, i.e. is it a real ice stacking?

## Outcome: PROVED for tilings of space (published key, no extra mark needed)

### Step 1, census (scripts/ice_place.py, logs/ice_place.log, FINAL ok)
Every placement of a copy of B (any of the 4 cells) on a face f of A (any of the 4) with a face g of B covering f exactly, B on the far side,
every matching of corners (rotations and reversals), proper or improper isometry: **3696 placements (1848 proper)**. REAL = in some stacking
(A's type fixed, all layers around free; 32 windows per type) the placed keyed copy is exactly the keyed true cell across f (corners, type and
every mark). True face contacts checked: 1728 (all windows); every one is a real placement; **432 real placements**, all untilted.

| A face / B face | placements | admitted by the key | real | admitted, not real |
|---|---|---|---|---|
| nine-gon / nine-gon | 24 | 24 | 24 | 0 |
| bare horizontal hexagon / same | 48 | 48 | 24 | **24** |
| bare horizontal hexagon / slanted hexagon (both ways) | 576 | 0 | 0 | 0 |
| slanted hexagon / slanted hexagon | 1728 | 72 | 72 | 0 |
| triangle / triangle | 1320 | 1320 (unmarked) | 312 | 1008 (not used below) |

The key admits every real placement. On the bond faces (nine-gons and hexagons) it admits exactly **24 placements that are not real**: the
bare horizontal hexagons of two c-cells (pairs cc/cc, cc/ch, ch/cc, ch/ch, 6 each, 12 proper and 12 improper) met turned by 60° (eclipsed
instead of staggered); none tilted, none with the corners of a true cell. This is exactly the case #131 §5 named as not excluded by the key.
Controls: shape alone leaves 2256 bond-face placements not real (2016 tilted).

A corner mark cannot remove the 24: every corner of the bare horizontal hexagon lies on a slanted hexagon and the cell's 3-fold axis and
vertical mirrors carry each corner to every other (checked). An EDGE mark does: mark the three edges the bare hexagon shares with slanted
hexagons; a marked edge meets an unmarked edge. Key + edge mark: 0 bond-face placements admitted but not real, every true contact still
realised (faithful in the sense of #133). Control: "marked meets marked" keeps the 24 and rejects every real horizontal c contact.

### Step 2, the 24 cannot occur in a tiling (scripts/ice_close.py, logs/ice_close.log, FINAL ok)
For each of the 24, at each of the six edges e of A's bare hexagon: the face of A at e beyond the hexagon (a slanted hexagon on three edges,
a triangle on the other three) must be covered by one whole face of one cell C, and likewise B's face at e by a cell D. Exact
separating-plane / interior-point test (LP point rationalised and checked exactly; else a separating plane checked exactly).
- At each **triangle edge**, every one of the 48 placements of any of the four cells on A's triangle (triangles are unmarked, so these are all
  the geometric possibilities) overlaps B. (C = B is impossible: two convex cells cannot share two faces meeting at an edge.)
- At each slanted-hexagon edge, the 6 admitted cells C and 6 admitted cells D each fit alone, but no pair C, D is compatible (0 of 36).
So **all 24 are impossible in any face-to-face tiling of space.** Controls: a cell and its small translate overlap, a cell and a true
neighbour do not; every one of the 24 real horizontal contacts passes the same test (some compatible C, D at every edge).

### Theorem (rigidity of the keyed ice cells, space tilings)
Every face-to-face tiling of space by copies (proper or mirror) of the four keyed cells of #131 is the cell tiling of an ice stacking: its
bond faces are the bonds of a layered bond graph, every layer is complete and over one position, consecutive layers differ, and every cell is
the cell of its own letter and its bonded neighbour's letter. Scope: tilings of all space; finite clusters are not claimed (as in #133).

Proof. (1) By Steps 1-2 every contact across a nine-gon or hexagon is real: the neighbour is the keyed true cell of the bonded atom in a stacking
whose layers fixed by A's type (the layer below, A's, the next two) are those A's own cell encodes; it is untilted and sits on the same
lattice. (2) Every cell has all four bond faces covered, so starting from one cell and following bond faces we meet only atoms of one
lattice frame; each puckered bilayer (upper atoms of layer i, lower of i+1) is a connected honeycomb whose atoms are all present, so it is
complete and over one pair of positions; vertical bonds join bilayers column by column, so each layer has one position p_i and
consecutive positions differ. This component is a whole stacking, which already fills space, so it is the tiling. (3) Keep holds by face
shape (nine-gon only on nine-gon, bare horizontal hexagon only on bare horizontal hexagon) and swap by #131 Proposition 4, so by #131
Theorem 4 (Lean) the types form a word; and each type equals the geometric letters, because a cell's vertical partner and sideways partners
are true cells of a window agreeing with its type, so the layer below (resp. two above) lies over the position its type says (chain of
length at most two, as #133 Theorem 6 step (3)). ∎

## Concordance
Gap "ice rigidity" (#131 §5) closed for tilings of space; destination #131 next version (gaps.waiting). Optional strengthening for the
paper: the edge mark makes the key faithful contact by contact (no Step 2 needed), as #133's edge pair does for metals.

## Files
scripts/ice_place.py (census, keys, controls), scripts/ice_close.py (Step 2), logs/ice_place.log, logs/ice_close.log.
Imports exact_ice.py from study 2026-12-07-ice-heptahedra.
scripts/figs_v2_rigidity.py (Figure 8 of #131 Version 2: real vs eclipsed contact, the 48 cells on A's triangle all overlap the
eclipsed B, the edge mark; FINAL ok, logs/figs_v2_rigidity.log), figures/figs_v2_rigidity.png.
