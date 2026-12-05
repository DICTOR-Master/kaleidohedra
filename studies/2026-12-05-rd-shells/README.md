# RD shells from DICTO heptahedra (5 Dec 2026)
DICTO: "can the cube version be made to be built on as RDs built as shells? the last version had a strange leftover cube aspect like a
pineapple crown"; "I prefer the cube one as there is only one piece". With Claude (Anthropic). Double precision.
scripts/rd_shells.py (shell rule of studies/2026-11-30-heptahedron-spacefiller: each piece makes copies moved by (2/3)(X - centre corner)
for its three cut corners X); data/cube_rd_tets.json (DICTO's 48-piece RD from the cube heptahedra, app recipe), data/rd_shells.json.

| core | shell | pieces (total) | overlap | hull area: RD / cube / other directions |
|---|---|---|---|---|
| cube-piece RD | 0 | 48 | none | 0.92 / 0.08 / 0 |
| cube-piece RD | 1 | 144 (192) | YES, depth 0.354 | 0.30 / 0.15 / 0.56 |
| cube-piece RD | 2 | 288 (480) | YES | 0.42 / 0.31 / 0.27 |
| RD's own piece | 0 | 48 | none | 0.82 / 0.08 / 0.10 |
| RD's own piece | 1 | 144 (192) | none | 0.94 / 0.03 / 0.03 |
| RD's own piece | 2 | 288 (480) | none | 0.97 / 0.01 / 0.02 |

Findings: (1) the plain shell rule does not work on the cube-piece RD: its 8 groups (each turning about its own cube corner) grow into
each other (overlaps from shell 1), so any shells built on it in the app must avoid those placements, leaving the cube-direction parts
DICTO saw (the "crown"). (2) The RD's own heptahedron grows clean shells (no overlaps) whose outline tends to the RD (RD face share
0.82 -> 0.94 -> 0.97), but it needs both hands. Open: another growth rule for the one-handed cube piece that keeps RD shells.
