# Version 2 of the Platonic #126 bodies: pits filled, flat outside (10 Dec 2026)
DICTO (10 Dec): "do we need gaps in heptahedra for the platonic solids, you made the one for spheres without gaps" → "yes build version 2 for all five". With Claude (Anthropic). Float; scripts/flat.py (FINAL ok), scripts/flat_render.py.

The #126 cut leaves pits wherever cut corners meet (parent corners; for C and D also face centres). Version 2 fills each pit with its corner STAR (the union of the cut corners X + (T − X)/3 at that point), so the outside is the solid itself. Heptahedra + stars = the solid (volume remainder < 1e-13).

| solid | DICTO heptahedra | stars (kinds) | stars convex | dihedral angles of the stars | stars made of heptahedra? |
| tetrahedron | 4 | 4 (1) | NO (a small tetrahedron with a notch) | 70.53° (arccos 1/3) | no: Dehn ≠ 0 |
| octahedron | 8 | 6 (1) | yes | 54.74°, 109.47° (= 2 × 54.74°) | no: Dehn ≠ 0 |
| cube | 24 | 14 (6 face, 8 corner) | yes | 45°, 90°, 120° | OPEN: Dehn = 0 |
| icosahedron | 20 | 12 (1) | yes | 69.09°, 138.19° (= 2×), 144° | no: Dehn ≠ 0 (heptahedral-sphere study, f = 1) |
| dodecahedron | 60 | 32 (12 face, 20 corner) | yes | 58.28°, 120° / 90°, 116.57° (= 2 × 58.28°), 120°, 144° | no: Dehn ≠ 0 |

Dehn argument: every DICTO heptahedron has Dehn invariant 0 (#126 Prop. 4), so a union of heptahedra has D = 0. In each star of T, O, I, D the irrational angles are one angle θ (θ/π irrational: cos θ = 1/3, 1/√3, −√5/3 halves, or the β-family with tan β = 1/φ) and its doubles, so D = (Σ positive lengths) ⊗ θ ≠ 0: no star of those four is a union of heptahedra (float angles; the irrationality is classical/argued in the zonohedra paper). Cube stars have all angles rational multiples of π: the question stays open.

App: option "flat outside" for the #126 Platonic bodies (stars in cream) — on the live list; deploy only on DICTO's word.
