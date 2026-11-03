# Dual pairs through the dimensions (DICTO's question, 2026-11-03; paper #91)

DICTO asked: "can we find out similar interactions with the other Platonic solids with their duals through the dimensions".
The study (research branch, `studies/2026-11-03-dual-pairs-dimensions`, scripts `dp_lib.py`, `s1`–`s9`) follows each dual pair
(P, P*) through the sections S(μ) = P ∩ μP* of the 6D product P × P* and their polars, the hulls H(μ) = conv(P ∪ μP*), exact in
Q(√2, √5). This folder keeps the data the app's Dual-Pair Cycles world (Polyhedraverse) is built from and tested against:

| File | What |
|---|---|
| `data/s1-sweep-{co,di,tt}.json` | the nine stations of each sweep: exact μ, corners of S(μ) and of H(μ) |
| `data/s4-og-dharma.json` | DICTO's polar Dharma cycle through OG = Q(μ_TI, φ²) = H(μ_TI) ∩ φ²D*, closing at φ³ |
| `data/s4c-relatives-{L,G}.json` | the Lesser and Greater Golden OG (DICTO's names, 2026-11-03), Q(√5, φ²) and Q((13 + 6√5)/11, φ²) |
| `data/s6-cycles-{co,di,tt}.json` | tight cycles: the golden cycles (D·I at φ, C·O at φ, T·T at φ⁶) |
| `data/s7-hyper.json` | the cycles as slices of 4D honeycombs |
| `data/s8-rd-to.json` | cube ⊂ RD ⊂ 2 TO ⊂ 2 cube, closing at 2 |

Every file carries its own checks (all pass). The app's port is `src/app/dual-cycles-geometry.js`; `tests/unit/dual-cycles.test.mjs`
checks it against these files.
