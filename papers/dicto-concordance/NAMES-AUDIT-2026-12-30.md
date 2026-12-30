# Names audit: the heptahedra and their neighbours (30 December 2026)

> **DECIDED 30 Dec 2026 (DICTO, 1a):** decision B1 is settled: the flat C60 piece is the **C60 Heptahedron** (replaces Cleo-IcosF; applied in the From Cube to C60 draft, 605e17f8f). Decisions B2 to B14 are still open.
> **DECIDED 30 Dec 2026 (DICTO: "all recommended"):** B2 2b, B3 3a, B4 4a, B5 5a, B6 6a, B7 7a, B8 8b, B9 9a, B10 10a, B11 11a, B12 12a, B13 13a, B14 14a. Apply per section C: working sources now; released papers at their next versions (note in each NEXT-VERSION notes); app labels on a branch for his look before any live push.

Asked by DICTO, 30 Dec 2026: "the Cleo-Icos is a tetrahedron; the heptahedron is just called the DICTO Icosahedron Heptahedron … maybe we need to clarify all names".

This is a read-only audit: nothing was changed anywhere except this file.

**Sources, in order of authority:**
1. His decisions: the memory files term-*.md, plus feedback-one-name-per-shape, known-names-rediscovery, names-default-dicto, names-are-decisions, full-names, naming-legibility, dignified-public-names, no-unprompted-renames and group-naming.
   Today's three corrections:
   - the Cleo-Icos is the tetrahedron;
   - the heptahedra are "the DICTO <Solid> Heptahedron";
   - Cleo-IcosF is the flat C60 piece.
2. concordance.json: names, concepts, papers and ledger.
3. Papers:
   - #44 (2026-10-21-aristotles-pyramid);
   - #126 (2026-11-30-dicto-heptahedra, live folder and release-title copy);
   - #127 (2026-12-02-hepta-diamond-stacking);
   - #130 (2026-12-07-heptahedra-lattices);
   - golden zonohedra (2026-12-09-centre-pyramids);
   - #136 (2026-12-14-heptahedra-networks);
   - counts (2026-12-24-heptahedra-counts);
   - deltahedra draft (2026-12-29-deltahedra-heptahedra);
   - "From Cube to C60" draft (2026-12-30-heptahedra-ladder);
   - every paper.html that names Cleo-Icos (63), CLEO (44), AXE (64), FUJI (43), Antonius (31), Oktaktis (10) or Narcissus (26). These were searched for the forms below, not read in full.
4. Studies:
   - 2026-11-30-heptahedron-spacefiller;
   - 2026-12-30-dodeca-icosa-heptahedra;
   - 2026-12-06-c60-proportioned-heptahedra;
   - a search of all studies for the I piece called "Cleo-Icos".
5. The app: ~/kaleidohedra/src/app/hepta-*.js, world-hepta-slider.js, fullerene-kits.js, the krp-core hepta modules and the user-facing strings in app/i18n.js.

**Rule used for proposals:**
- His decided name wins.
- A known shape keeps his name and carries an asterisk to the discoverer (rule of 20 Nov 2026, which replaces the 17 Nov form).
- New names are proposed only when he asks (naming-legibility: "sparing new names").

---

## (A) The table

Abbreviations:
- "D/I/C/T/O" = the dodecahedron, icosahedron, cube, tetrahedron and octahedron.
- "piece" = one of the five DICTO Heptahedra.
- **K** marks a conflict, numbered as in (B), or "C" when it is already settled by his decisions and only needs fixing (section C).

### A1–A5. The five centre tetrahedra

| # | Shape (plain) | Names in use (where) | His decided name (date, source) | Conflict | Proposed single name |
|---|---|---|---|---|---|
| A1 | The tetrahedron from the centre of the icosahedron to one face (20 fill the icosahedron) | **Cleo-Icos** (#29 first; #44 l.14, 19, 25; #126 l.17, 47; #136 l.67; From Cube to C60, names table; app i18n `ar.piece.icosahedron`, `cy.*`, `wq.*`, `heptaCones.caption.icosa`); **Oktaktis** (#43, as the OTT's octahedral ray; retired 23 Oct); "the icosahedron's face pyramid" / "I" (#44 l.25); "centre pyramid" (#126 l.47); "sector of the icosahedron" (#136 l.67); "Mackay's unit tetrahedron" (concordance names, l.2555–2560); "Euclid's piece" (From Cube to C60) | **Cleo-Icos**: named 16 Oct (#29); Oktaktis merged into it 23 Oct (feedback-one-name-per-shape); **30 Dec: "the Cleo-Icos is a tetrahedron"**, and never the heptahedron | **C** (used for the I heptahedron, see A7); **K8** (asterisk credit: Mackay or Euclid); **K13** (other "Cleo" shapes) | **Cleo-Icos\*** (\* note as decided in K8) |
| A2 | The dodecahedron's centre tetrahedron (centre, one face centre, the two ends of one edge of that face): 1/5 of the dodecahedron's face pyramid; 60 of them | "D's centre tetrahedron (centre, face centre F, edge)" (app hepta-cones-geometry.js l.8); "tetrahedron (centre, face centre, two adjacent corners)" (From Cube to C60); "the dodecahedron's 60 pieces" (app `heptaCones.desc`, `caption.cones`, `caption.dodeca`, which call the tetrahedra "pieces") | none (term-dicto-heptahedra describes it only) | **K7** | "the dodecahedron's centre tetrahedron" (no name of its own) |
| A3 | The cube's centre tetrahedron (centre, face centre, two adjacent corners): 1/4 of the cube's face pyramid; 24 of them | "tetrahedron (centre, face centre, two adjacent corners)" (From Cube to C60); "C" is the whole square pyramid in #44 | none | **K7** | "the cube's centre tetrahedron" |
| A4 | The regular tetrahedron's centre tetrahedron (centre + one face); 4 of them | "the tetrahedron's pyramid" / "T" (#44); "centre pyramid" (term-dicto-heptahedra); "T-pyramids" (spacefiller README l.179) | none | **K7** | "the tetrahedron's centre tetrahedron" |
| A5 | The octahedron's centre tetrahedron (centre + one face); 8 of them | "the octahedron's pyramid" / "O" (#44); "centre-to-face pyramid" (spacefiller l.145); "centre pyramid" (term-dicto-heptahedra) | none | **K7** | "the octahedron's centre tetrahedron" |

### A6–A13. The DICTO Heptahedra and related cut pieces

Each piece below is its centre tetrahedron with the three outer corners cut at a third, parallel to the opposite faces, and the centre corner kept. Each has 3 triangles, 3 pentagons and 1 hexagon.

| # | Shape (plain) | Names in use (where) | His decided name (date, source) | Conflict | Proposed single name |
|---|---|---|---|---|---|
| A6 | The dodecahedron's piece; 60 of them | "DICTO Dodecahedron Heptahedron (D piece)" (From Cube to C60); "Dodecahedron's heptahedron" (app `hepta.name.D`); "D piece" (dodeca-icosa README; concordance l.8203) | Family: **DICTO Heptahedra** (30 Nov). App pieces "by their solid": "the dodecahedron's heptahedron" (4 Dec). **30 Dec: "the DICTO <Solid> Heptahedron"** | **K2** (his 4 Dec and 30 Dec forms differ) | **DICTO Dodecahedron Heptahedron**; short form "D piece" |
| A7 | The icosahedron's piece; 20 of them; half of the prolate golden rhombohedron | "DICTO Icosahedron Heptahedron (I piece)" (From Cube to C60). "**Cleo-Icos heptahedron**" (#126 l.50, 56, 75, 90, 91, 115; concordance l.1230, 2560; Concordance paper l.597; book-space-fillers OUTLINE-ch3-v2 l.29; studies). "Cleo-Icos pieces" (#126 l.79; studies). "**the Cleo-Icos is the prolate Penrose half**" (#126 l.83). "the Cleo-Icos DICTO Heptahedron" (spacefiller l.233). "I = Cleo-Icos" (spacefiller l.153). "Icosahedron's heptahedron" (app `hepta.name.I`). "icosahedron heptahedra" (heptahedral-sphere README l.45). "prolate halves" (#126 l.91) | **30 Dec: "the DICTO Icosahedron Heptahedron"; never "Cleo-Icos"** (term-dicto-heptahedra). **30 Dec: it has NO pits**; the pits belong to the 20-piece body (term-cleo-icosf) | **C** (Cleo-Icos used for it); **K2** (app form) | **DICTO Icosahedron Heptahedron**; short form "I piece". Whether this half of the prolate golden rhombohedron is already in the literature is unchecked (#126 §5: Hafner, Kabai, Coxeter) |
| A8 | The cube's piece; 24 of them | "DICTO Cube Heptahedron (C piece)" (From Cube to C60); "Cube's heptahedron" (app); "C piece" (study) | as A6 | **K2** | **DICTO Cube Heptahedron**; short form "C piece" |
| A9 | The tetrahedron's piece; 4 of them (not the regular heptahedron of A11) | "DICTO Tetrahedron Heptahedron (T piece)" (From Cube to C60); "Tetrahedron's heptahedron" (app); "T-heptahedra" (spacefiller l.243, 253) | as A6 | **K2** | **DICTO Tetrahedron Heptahedron**; short form "T piece" |
| A10 | The octahedron's piece; 8 of them. Up to scale it is the **half-cube**: a cube cut by the central plane square to a body diagonal (regular-hexagon section) | "DICTO Octahedron Heptahedron (O piece) … a half-cube" (From Cube to C60); "half-cube Q" (same paper, a second row for the same shape); "Octahedron's heptahedron" (app); "O-heptahedra" (spacefiller l.254); "half cube" (#126 l.49, 83; spacefiller l.231, 260); "half-cube" (From Cube to C60; dodeca-icosa README l.15, 87); Goldberg's 7-XVII in its cube case (Goldberg 1978; #126 [16] for 1977); "Steinhaus's half cube" (unread lead) | as A6. The shape is known: asterisk (20 Nov rule) | **K3** (one shape, several names; "half-cube" also used for the affine type, A12) | **DICTO Octahedron Heptahedron\*** (\* the half-cube, Goldberg 7-XVII cube case) |
| A11 | The **regular heptahedron**: a regular tetrahedron cut at three corners by a third (not a centre tetrahedron) | "regular heptahedron" (#127 l.38, 89); "the regular piece" (#126 l.83); "regular (Conway–Torquato) heptahedron" (concordance l.1257, 2347); "Conway-Torquato piece" (spacefiller l.263) | none (a known shape: Conway and Torquato 2006, who gave it no name) | **K12** | "regular heptahedron (Conway and Torquato, 2006)" at first use |
| A12 | Not one shape but a class: every DICTO Heptahedron, and every tetrahedron cut this way, is half a parallelepiped (an affine image of A10) | "stretched half cube" (#126 l.37); "affine half-cube" (spacefiller l.211); "**the half-cube**" in the frame of each cone (#136 l.37, 126); "half-parallelepiped heptahedron" (spacefiller l.471); Goldberg's 7-XVI / 7-XVII; Federico No. 12 | none | **K3** ("half-cube" is used both for the metric cube case and for the whole affine class) | "Goldberg's 7-XVI (half parallelepipeds)"; "half-cube" only for A10 |
| A13 | **C60 Heptahedron** (earlier Cleo-IcosF): the Cleo-Icos with its three outer corners cut square to their axes (at t = (2 + 1/√5)/3). Equivalently, the truncated icosahedron cut by the three planes of one face cone. 3 triangles, 3 pentagons, 1 hexagon; 20 direct copies fill the canonical C60 flat | **Cleo-IcosF** (From Cube to C60 l.75, 77, 82; term-cleo-icosf). Earlier labels: "flat face-cone piece", "flat piece", "one-type flat heptahedron" (dodeca-icosa README l.103–104, 136–152, 161–162, 170). "the I piece with its pits filled" (concordance l.8203) | **C60 Heptahedron** (DICTO 30 Dec, decision 1a: "maybe C60 Heptahedra is best description"). Replaces **Cleo-IcosF** (his name from the morning of 30 Dec, now the earlier name) | **K1 decided 30 Dec**; **C** (earlier names and labels; "pits" on the I piece); near-clash with "C60 GBFCK-Heptahedron" (A27) | **C60 Heptahedron** (decided) |

### A14–A20. The other half and the pair hulls

A pair hull is a piece plus its point reflection: a parallelepiped.

| # | Shape (plain) | Names in use (where) | His decided name (date, source) | Conflict | Proposed single name |
|---|---|---|---|---|---|
| A14 | The **oblate golden half**: the same three-corner cut of the tetrahedron on the centre and three pairwise non-adjacent icosahedron corners. It is half the oblate golden rhombohedron and the partner of the I piece | "oblate golden half" (spacefiller l.238); "oblate halves" (#126 l.75, 90, 91; spacefiller l.245–246); "oblate Penrose half" (#126 l.83); "oblate heptahedra" (spacefiller l.251); "oblate part", "oblate piece" (#136); "the oblate half" (dodeca-icosa l.90) | none | **K4** | "oblate golden half" |
| A15 | **Prolate golden rhombohedron** (angles arccos(1/√5)): the pair hull of the I piece; the 3D Penrose prolate tile | "prolate golden rhombohedron" (#126 l.75, #136, app); "3D Penrose prolate tile" (#126 l.75, 115); "Cleo-Icos + Antonius + Cleo-Icos" (#44 l.54, from #20); "pair hull" (#126 §5); "M2a hull" (dodeca-icosa l.79, 90); "**I hull**" (dodeca-icosa l.12: "HULLS: I = half the prolate golden rhombohedron") | none (known: Ammann; Kramer–Neri 1984) | **K5** ("I hull" also means the body's hull, A22) | "prolate golden rhombohedron", the I piece's pair hull |
| A16 | **Oblate golden rhombohedron**: the pair hull of A14 | "oblate golden rhombohedron" (#126, #136); "Oblate" (app `golden.oblate`) | none (known) | none | "oblate golden rhombohedron" |
| A17 | The **109.47° rhombohedron**: the pair hull of the T piece; the primitive cell of the body-centred cubic lattice | "the rhombohedron of angle 109.47°" (#126 l.75); "the T-hull" (spacefiller l.243); "109.47 rhombohedron" (spacefiller l.248); "T rhombohedron" (this brief) | none (known) | **K5** | "the 109.47° rhombohedron (body-centred cubic primitive cell)" |
| A18 | The **D parallelepiped** (edges 1.3764, 1.7321, 1.7321; angles 37.38°, 37.38°, 41.81°): the pair hull of the D piece | "D parallelepiped" (From Cube to C60; dodeca-icosa Q1; concordance l.8203); "the D cell" (dodeca-icosa l.19, 45); "M2a hull" | none | **K5** | "D parallelepiped" |
| A19 | The **C parallelepiped** (edges 1, √3, √3; angles 54.74°, 54.74°, 70.53°): the pair hull of the C piece | "C parallelepiped"; "C cell" (dodeca-icosa) | none | **K5** | "C parallelepiped" |
| A20 | The cube: the pair hull of the O piece | "cube" (#126 §5) | known | none | "cube" |

### A21–A26. Bodies and their hulls

A body is the pieces of one kind round their common kept corner (#126's defined term).

| # | Shape (plain) | Names in use (where) | His decided name (date, source) | Conflict | Proposed single name |
|---|---|---|---|---|---|
| A21 | The **icosahedron body**: 20 I pieces, a truncated icosahedron with 12 pentagonal pits at the five-fold corners and the 20 hexagons full | "icosahedron body" (#126 l.56); "pitted truncated icosahedron" (spacefiller l.122, 146; dodeca-icosa l.14, 103); "I body" (dodeca-icosa Q2); "20 Cleo-Icos pieces … pitted" (five-heptahedra-one-solid README l.408) | "body" (#126, his construction) | **K6**; **C** (Cleo-Icos for its pieces) | "the icosahedron body" (short form "I body"), described as "a truncated icosahedron with 12 pentagonal pits" |
| A22 | The convex hull of A21: the Archimedean **truncated icosahedron**, canonical (the C60 shape) | "I hull" (dodeca-icosa l.127; concordance l.8203); "ICOSAHEDRON HULL = canonical C60" (dodeca-icosa l.14); "the canonical C60" (From Cube to C60 title and text) | known (Archimedes; C60 for the carbon cage) | **K5** ("I hull"); **K10** (four senses of "C60") | "the truncated icosahedron (C60)" |
| A23 | The **dodecahedron body**: 60 D pieces with 12 face-centre and 20 corner pits. Its hull is the dodecahedron cut at the 1/3 points of its edges (12 decagons + 20 triangles; not Archimedean) | "pitted dodecahedron-like body" (spacefiller l.142); "D body", "D hull" (dodeca-icosa Q2) | "body" | **K6** (minor) | "the dodecahedron body"; hull described, not named |
| A24 | The **cube body**: 24 C pieces with 6 face-centre and 8 corner pits. Its hull is the cube cut at the 1/3 points (6 octagons + 8 triangles; not Archimedean) | "C body", "C hull" (dodeca-icosa Q2); "pitted" (spacefiller l.256) | "body" | **K6** (minor) | "the cube body" |
| A25 | The **tetrahedron body**: 4 T pieces, a truncated tetrahedron with a low three-sided cap on each triangle. This is the Voronoi cell of diamond (Föppl 1914) | "the truncated tetrahedron with a low three-sided cap" (#126 l.49); "convex body with small triangular bumps" (term-dicto-heptahedra). **"an Archimedean truncated tetrahedron"** (spacefiller l.146) and **"4 T-heptahedra = the Archimedean TRUNCATED TETRAHEDRON"** (l.253): wrong | 1 Dec correction (term-dicto-heptahedra): **NOT the Archimedean truncated tetrahedron** | **C** | "the tetrahedron body\*" (\* the Voronoi cell of diamond, Föppl 1914) |
| A26 | The **octahedron body**: 8 O pieces = the truncated octahedron. This is the Voronoi cell of the body-centred cubic lattice and the permutohedron of order 4 | "truncated octahedron" (#126 l.49, 76); "O body" (#126 l.76); "TO" (dodeca-icosa); "pitted truncated octahedron" (spacefiller l.146, corrected at l.252) | known (Fedorov 1885) | none (the l.146 slip is corrected in the same file) | "the truncated octahedron (the octahedron body)" |

### A27–A32. Families and named neighbours of the heptahedra

| # | Shape (plain) | Names in use (where) | His decided name (date, source) | Conflict | Proposed single name |
|---|---|---|---|---|---|
| A27 | The **GBFCK-Heptahedra**: heptahedra that carry Goldberg / fullerene / virus cages, one per atom. First member: the pentakis-dodecahedron piece with the real C60 bond ratio (apex t = (3 − φ)·139/145; 60 pieces) | "GBFCK group", "GBFCK-Heptahedra" (term-gbfck; concordance l.2349, 5292–5295; app `wiz.poly.famGbfck`); "**C60 GBFCK-Heptahedron**" (app `fullHepta.name.C60.K`, fullerene-kits.js l.9–11, since 6 Dec, commit 52a936acf); "**C60 (proportions) - Pentakis heptahedron**" and "Fullerene heptahedra (study)" (c60 study README l.1, 9, 106; term-gbfck "first member"; app commit c75ccef00, replaced the same day) | **GBFCK group / GBFCK-Heptahedra** (6 Dec) | **K9** (two names for the first member); **K10**; near-clash with "C60 Heptahedron" (A13, decided) | **C60 GBFCK-Heptahedron** |
| A28 | **Hydra-teeth** (singular Hydra-tooth): his nickname for the three-corner-cut heptahedra in general | "Hydra-teeth" (concordance concept entry l.5267–5270; Concordance paper l.871; reports/2026-12-08-overview l.31) | **Hydra-teeth**, 4 Dec: "CHAT ONLY for now; papers/app only after he says where" | **K11** | "Hydra-teeth", in chat only |
| A29 | The heptahedra of the other solids: Catalan, Archimedean, Penta-die, rhombic triacontahedron, rhombic dodecahedron, TRD, Ogdoecontahedron | App labels "Truncated icosahedron heptahedron P / H", "Pentagonal hexecontahedron heptahedron S1–S3, L1, L2", "Penta-die heptahedron R, S, A, B (A′, B′)", "RT heptahedron" (DICTO 28 Dec), "RD heptahedron" (i18n l.2478–2516); "TRD heptahedra" (concordance l.6277); "DICTO Heptahedra of the … Catalan … solids" (#126) | "RT heptahedron" (28 Dec); the rest by the "named by solid" rule (4 Dec) | none found. If K2 → 2a, check whether these follow the same pattern | as now |
| A30 | The **three-heptahedra solid**: three heptahedra making a convex 11-faced space-filler; the cell of hexagonal ice | "three-heptahedra solid" (concordance l.2348, #131); "hh cell" (concordance l.1330) | his (concordance: "DICTO's three-heptahedra solid") | none | "three-heptahedra solid" |
| A31 | The **TT star**: a truncated tetrahedron core with a heptahedron on each hexagon, which closes into a regular tetrahedron with six V-grooves | "TT-core star", "TT star" (term-star-pyrochlore; heptahedron-rings study); "Sulcus-Solid (tetrahedron, 1/5)" (term-sulcus-solids). Star Pyrochlore names the whole arrangement | **Star Pyrochlore** (16 Dec, the arrangement); **Sulcus-Solids** (16 Dec, the family; member form "Sulcus-Solid (solid, ratio)") | minor (three labels; his member form exists) | "Sulcus-Solid (tetrahedron, 1/5)", the star of the Star Pyrochlore |
| A32 | **Eave** (7 faces, the bridge between the dodecahedron and its cube) and **Gable** (two Eaves) | "Eave", "Gable" (term-roof-family; concordance l.4366) | his, 10 Dec: "NOT made of DICTO heptahedra (never call it a heptahedron)" | none found (no text calls the Eave a heptahedron) | as decided |

### A33–A43. The Lotus seed pieces and the other names that appear beside them

| # | Shape (plain) | Names in use (where) | His decided name (date, source) | Conflict | Proposed single name |
|---|---|---|---|---|---|
| A33 | **CLEO**: a triangular pyramid with equilateral base 1/φ and side edges 1 (a different tetrahedron from the Cleo-Icos) | "CLEO" (#19 first; 44 papers); "Mosseri–Sadoc tile t4 (scaled by 1/φ)" (concordance aka) | **CLEO** = t4, confirmed 23 Oct (feedback-one-name-per-shape) | **K13** (shares the root "Cleo" with A1, A13, A40) | **CLEO\*** (\* Mosseri–Sadoc tile t4, scaled by 1/φ; Mosseri and Sadoc 1982) |
| A34 | **AXE**: a tetrahedron with five edges 1 and one edge 1/φ (the groove between two icosahedra) | "AXE" (#19 first; 64 papers); "Mosseri–Sadoc tile t6" (concordance aka) | **AXE** = t6, confirmed 23 Oct | none | **AXE\*** (\* Mosseri–Sadoc t6, scaled by 1/φ) |
| A35 | **FUJI**: a hexagonal pyramid on a truncated triangle (sides 1 and 1/φ), side edges 1 (D12) | "FUJI" (#19 first; 43 papers) | **FUJI** (his) | none (no earlier name found in the sources checked) | "FUJI" |
| A36 | **Hound Tooth** and **Tricap**: Mosseri–Sadoc t2 and t3 at 1/φ (krp-core icosa.js) | "Hound Tooth" (5 papers); "Tricap" (#48 on). Concordance l.3780 gives Tricap **by: "classical"** (aka t3); feedback-one-name-per-shape lists both among the K names at 1/τ | Hound Tooth: his. Tricap: unclear | **K14** (Tricap: his name or a classical one?) | Hound Tooth\* (t2); Tricap\* (t3) |
| A37 | **Antonius**: the middle piece of the prolate golden rhombohedron with its two sharp tips cut off; with the two tips (two Cleo-Icos) it makes the rhombohedron (D65) | "Antonius" (#44 l.14, 19, 54; fuji-family paper; 31 papers); "Antonius side" (DICTO Yantra) | **Antonius** (his) | **C** (record check: concordance l.2435 gives first use "#44", but #44 cites the fact to #20 and the fuji-family paper uses the name; first use to be confirmed) | "Antonius" |
| A38 | **Narcissus**: the self-mirroring 10-cornered HexOct h-piece (C3v). Also **Covenant** (two Narcissus with a 60° turn: a parallelohedron), **Twisted cube** (two Narcissus joined straight) and **Echo** (the cube in the c-layer) | "Narcissus" (#97, #98; 26 papers); "Goldberg 10-XII" (concordance aka: same combinatorial type; "join of two opposite-hand 7-XXIX"; metric match open); "Echo" as a role name (concordance: "DICTO to confirm") | **Narcissus** (4 Nov); DICTO 5 Dec: "Narcissus is Goldberg's" | none here (the asterisk to Goldberg 10-XII waits for the metric check; Echo's role is pending elsewhere) | **Narcissus\*** (\* Goldberg's 10-XII type, 1982) |
| A39 | **Oktaktis**: a retired name, not a separate shape (= A1) | #43 (published; stays); concordance names l.3380 and Cleo-Icos aka; DICTOnary translations and book-quanta-ja glossary as "also called" notes; book-quanta-ja/glossary/paper.html l.363 as a row of its own | **Retired** 23 Oct; never reuse | **C** (the Japanese glossary row) | none (history only) |
| A40 | Other shapes named after Cleo: **Cleo star** (triakis icosahedron, a Kleetope), **Hexagonal Cleo** (D43), **Penta-cleo** (D66), **Cleo Towers** and **Polar Cleo Towers** (D74, D75), **GBPC** ("golden conjugate of the Cleo-Icos", D32) and **Atraktos** (Cleo-Icos + dodecahedron corner pyramid, D24). The slope pairs **Cleo-Octangula** and **Cleo-Antonius** (#103) are pairings, not solids | concordance names; app ("Cleo core · 20 Cleo-Icos", i18n l.997, 3601) | all his | **K13** (bare "Cleo" in the app) | as now, each written in full |
| A41 | **Diminaxes** (padded J11) and **Fujiaxes** (padded FUJI) | term-diminaxes-fujiaxes | his, 8 Dec | none | as decided |
| A42 | The golden zonohedra built from pair hulls: Kepler's rhombic dodecahedron (8 T pieces), Bilinski's golden rhombic dodecahedron (4 I pieces + 4 oblate halves), the rhombic icosahedron (10 + 10) and the rhombic triacontahedron (20 + 20) | classical names (#126 §5; spacefiller l.243–251; golden-zonohedra paper) | known | none | classical names |
| A43 | Role names, not shapes: **window** piece (the point reflection, the other half of the pair hull), **moved** and **turned** pieces, **shell** | #126 §3; counts; deltahedra draft; app | his construction words | none | as now |

---

## Counts

- **Rows: 43.** That is 37 shapes or groups of shapes, 1 class of shapes (A12), 1 retired name (A39), 1 set of role names (A43) and the 3 hull/body descriptions that carry no name of their own (A22–A24 hulls).
- **Conflicts: 21** (14 sent to him; 1 decided since, so 13 open).
  - 14 needed a decision from him: K1–K14 in (B). K1 was decided on 30 Dec (C60 Heptahedron); K2–K14 are open.
  - 7 break decisions he has already made, or are record errors: in (C), to fix after he decides.

---

## (B) Decisions for DICTO

In each decision his names come first, and my recommendation is marked ★.

**1. The name of the flat C60 piece (A13): DECIDED by DICTO, 30 Dec 2026 (1a).** The piece is the **C60 Heptahedron** (plural C60 Heptahedra). This replaces Cleo-IcosF (his name from the morning of 30 Dec, now "earlier name"). No heptahedron now carries the Cleo-Icos name, which fits his correction of the same day. The paper draft "From Cube to C60" already uses the new name (commit 605e17f8f).
- **GBFCK labels, checked for a clash.** The first GBFCK-Heptahedron is labelled **"C60 GBFCK-Heptahedron"**:
  - app/i18n.js :2519 (`fullHepta.name.C60.K`) and :2521–2523 (the three kit labels "· body", "· body + flips", "· body + flips + shell 1"), with the same four keys in the other six languages (i18n.js :5121–5125, :7720–7724, :10319–10323, :12918–12922, :15517–15521, :18116–18120);
  - app/fullerene-kits.js :9–11;
  - krp-core/src/polyhedra/fullerene-hepta.js :6 and :81.

  Its earlier name, "C60 (proportions) - Pentakis heptahedron", survives only in the c60 study README (:1, :9, :106) and the memory note term-gbfck. No paper uses either GBFCK name.
- **The two are different shapes.**
  - The C60 Heptahedron: 20 per cage. It is the face-cone piece of the truncated icosahedron, and 20 fill it flat.
  - The C60 GBFCK-Heptahedron: 60 per cage, one per atom. It is the pentakis-dodecahedron piece set at C60's real bond ratio.
- **The real clash.** The two names differ only by the word "GBFCK". "C60 Heptahedra" could also be read as "one heptahedron per C60 atom", which is the GBFCK meaning. Suggested first-use sentence: "twenty C60 Heptahedra fill the truncated icosahedron (C60); they are not the GBFCK-Heptahedra, which carry one heptahedron per atom of the cage". Nothing in the app needs to change for this: the app has no "C60 Heptahedron" label, so the two never appear side by side there yet.

**2. The formal names of the five DICTO Heptahedra (A6–A10), and the app's labels.** Today you gave "the DICTO Icosahedron Heptahedron". On 4 Dec you had the app name pieces by their solid ("Icosahedron's heptahedron") and asked that "DICTO" appear only where it means you.
- 2a. "the DICTO <Solid> Heptahedron" everywhere: papers, Concordance and app labels.
- 2b ★. "the DICTO <Solid> Heptahedron" at first use in papers, the Concordance and the app's information text. After that, "the <solid>'s heptahedron" or the short "D / I / C / T / O piece". The app's piece labels keep your 4 Dec form ("Icosahedron's heptahedron"). This honours both of your decisions and the rule "DICTO only at first mention".
- 2c. Your 4 Dec form everywhere ("the icosahedron's heptahedron"), with "DICTO" only in the family name "DICTO Heptahedra".

**3. The octahedron's piece and the half-cube (A10, A12).** These are one shape with several names, and "half-cube" is also used for the whole stretched class.
- 3a ★. Your name with an asterisk: "DICTO Octahedron Heptahedron\*", with the note "\* the half-cube: Goldberg 1977/1978 (7-XVII, cube case)". "Half-cube" (hyphenated) is then used only for this shape in its cube frame (From Cube to C60, Section 2). The stretched class is called "Goldberg's 7-XVI (half parallelepipeds)", not "the half-cube" (#136 l.37, 126 change at the next version).
- 3b. "Half-cube" as the main name (the 17 Nov form), with your name in the note.
- 3c. Two names by role: "O piece" in the octahedron builds and "half-cube" in cube tilings, as "Echo" names a role.

**4. The oblate partner of the I piece (A14).** It has five names in use and none decided.
- 4a ★. "oblate golden half": it says what it is and pairs with "prolate golden rhombohedron".
- 4b. "oblate Penrose half" (#126 l.83).
- 4c. A name of its own, on your word only.

**5. "Hull" means two things (A15, A17–A19, A22).** It means the piece with its point reflection (a parallelepiped), and it also means the convex hull of a body. "I hull" is used for both the prolate golden rhombohedron and the truncated icosahedron.
- 5a ★. "Pair hull" (your #126 term) for the parallelepiped. "Hull" alone only for the convex hull of a body. Drop "M2a hull", "T-hull", "D cell" and "I hull" for parallelepipeds. The pair hulls keep plain names: the cube (O), the 109.47° rhombohedron (T), the prolate golden rhombohedron (I), the D parallelepiped and the C parallelepiped.
- 5b. "Cell" for the parallelepiped ("D cell", "C cell") and "hull" for the body.

**6. Names of the bodies (A21, A23, A24).**
- 6a ★. "<solid> body" (your #126 term): "the icosahedron body", short form "I body". "Pitted truncated icosahedron" and the like are used only as descriptions.
- 6b. "Pitted truncated icosahedron" as the name of the I body.

**7. The centre tetrahedra (A1–A5).** One word for the family, and whether D, C, T and O get names.
- 7a ★. "Centre tetrahedron" for all five (your 30 Nov definition; it covers C and D, whose faces are split). "Face pyramid" is kept only for #44's whole pyramids, because the cube's and the dodecahedron's face pyramids are not tetrahedra. D, C, T and O get no names of their own; the Cleo-Icos stays the only named one. The app's "the dodecahedron's 60 pieces" becomes "60 centre tetrahedra".
- 7b. "Centre pyramid" for all five.
- 7c. Names for the other four, on your word only.

**8. The asterisk note for the Cleo-Icos (A1).** Today you said "Euclid's". The Concordance and the app say "Mackay's unit tetrahedron (1962)". #44 credits Mackay and Hypsicles.
- 8a. "\* the icosahedron's centre tetrahedron (Euclid, Elements XIII)".
- 8b ★. "\* the icosahedron's centre tetrahedron: Euclid, Elements XIII (the icosahedron); its twenty pyramids in Hypsicles' 'Book XIV' (c. 150 BC); Mackay's unit tetrahedron (1962)". This is the full history, as #44 already credits it.

**9. The first GBFCK-Heptahedron (A27).**
- 9a ★. "C60 GBFCK-Heptahedron": in the app since 6 Dec, the later of your two names that day.
- 9b. "C60 (proportions) - Pentakis heptahedron": your first name that day; the study README and the memory note term-gbfck still use it.

**10. "C60" has four senses (A22, A27, the D network).** These are: the truncated icosahedron filled by Cleo-IcosF and hulling the I body; the C60 cage network carried by the 60 D pieces (#126 Theorem 8); the C60 GBFCK-Heptahedron; and your title "From Cube to C60". Since decision 1 (30 Dec), "C60 Heptahedron" is a fifth sense: the 20-piece flat filling. It is kept apart from the GBFCK piece by the first-use sentence given under decision 1.
- 10a ★. In running text write "the truncated icosahedron (C60)" for the solid and "the C60 cage" for the network. "C60 GBFCK-Heptahedron" stays as it is, and the title stays as you chose it.
- 10b. Leave as now.

**11. Hydra-teeth in documents (A28).** Your 4 Dec word: chat only until you say where. It now stands in the Concordance (concept entry, paper l.871) and in the 8 Dec overview report.
- 11a ★. Chat only, as you said: remove it from the Concordance and the overview at their next versions.
- 11b. Keep it in the Concordance only, as the record of your nickname (the entry already says "chat only").

**12. The regular heptahedron (A11).** It has four names in use.
- 12a ★. "the regular heptahedron (Conway and Torquato, 2006)" at first use, then "regular heptahedron" (#127's published form). Always kept apart from the T piece.
- 12b. "the Conway–Torquato heptahedron".

**13. The root "Cleo" on different shapes (A1, A13, A33, A40).** CLEO (t4), the Cleo-Icos, Cleo-IcosF, the Cleo star, Hexagonal Cleo, Penta-cleo and the Cleo Towers are all different shapes.
- 13a ★. Keep every name (all yours). Write each in full, never bare "Cleo": the app's "Cleo core" becomes "Cleo-Icos core". Keep them apart by the plain description and the asterisk at first use.
- 13b. Leave as now.

**14. Tricap (A36): your name or a classical one?** The Concordance says "classical". The one-name rule lists it with your K names.
- 14a ★. Your name for Mosseri–Sadoc t3 at 1/φ, with an asterisk like CLEO and AXE. This follows "all names are DICTO's unless a source says otherwise"; no source in our files gives "tricap" as a literature name.
- 14b. A classical name: keep the Concordance's "classical".

---

## (C) Texts that use a name against his decisions (fix only after he decides)

Published Zenodo versions are not edited: the fixes go into the next version of each (rule of 20 Nov).

**C1. The I piece called "Cleo-Icos"** (his decision 30 Dec: it is the DICTO Icosahedron Heptahedron).
- papers/2026-11-30-dicto-heptahedra/paper.html:50 (figure file `cleo-icos-heptahedron.png`, its alt text and caption: "The Cleo-Icos heptahedron"); :56 ("five Cleo-Icos heptahedra"); :75 ("the Cleo-Icos heptahedron is half of the 3D Penrose prolate tile"); :79 ("Cleo-Icos pieces blue"); :83 ("the Cleo-Icos is the prolate Penrose half"); :90 and :91 ("Cleo-Icos heptahedra"); :115 ("the Cleo-Icos heptahedron").
- papers/2026-11-30-dicto-heptahedra/release-title/paper.html:51, :57, :76, :80, :84, :91, :92, :116 (the same sentences).
- papers/dicto-concordance/concordance.json:1230 ("the Cleo-Icos heptahedron as half the prolate golden rhombohedron"); :2560 (Cleo-Icos note: "it gives the Cleo-Icos heptahedron").
- papers/dicto-concordance/paper.html:597 (the same note, typeset).
- papers/book-space-fillers/OUTLINE-ch3-v2.html:29 ("the Cleo-Icos heptahedron is half the prolate golden rhombohedron").
- Studies (internal records; fix only if he wants studies corrected):
  - 2026-11-30-heptahedron-spacefiller/README.md:153 ("I = Cleo-Icos"), :233–234, :244, :246, :251, :404;
  - 2026-12-09-heptahedral-sphere/README.md:45;
  - 2026-12-16-platonic-heptahedra-film/README.md:13;
  - 2026-12-16-five-heptahedra-one-solid/README.md:408;
  - 2026-12-29-heptahedra-pyramids/README.md:150;
  - 2026-12-29-real-world-parallels/README.md:66 ("Cleo-Icos piece (I)");
  - render scripts named render_cleo.py in five studies (file names and titles).

**C2. "Heptahedrons"** (his correction 30 Nov: "DICTO Heptahedra").
- studies/2026-11-30-heptahedron-spacefiller/README.md:153: a quotation of his first words. Keep the quotation and add "(his correction: Heptahedra)" if he agrees.

**C3. The C60 Heptahedron (decided 30 Dec, replacing Cleo-IcosF) not yet named where it is described, and "pits" given to the I piece** (decisions of 30 Dec: C60 Heptahedron; the I piece has no pits).
- papers/dicto-concordance/concordance.json:8203: "the I piece with its pits filled", and the piece is unnamed.
- studies/2026-12-30-dodeca-icosa-heptahedra/README.md:103–104, :136–152, :161–162, :170: "flat face-cone piece", "flat piece", "one-type flat heptahedron".
- Cleo-IcosF still used as the name, where the text should now say "C60 Heptahedron" or mark Cleo-IcosF as the earlier name:
  - studies/2026-12-30-dodeca-icosa-heptahedra/README.md:28, :180, :184, :190, :191, :194, :196, :202, :213, :218, :229, :233, :235, :240 (some may already be history notes; check each);
  - scripts/flat_c60_dehn.py:1 and scripts/render_flat_c60.py:1, :125, :129, :131, :147 (titles in that study);
  - papers/2026-12-30-heptahedra-ladder/scripts/fig_dodeca_icosa.py:62, :85 (figure labels; the paper text itself already says C60 Heptahedron, commit 605e17f8f);
  - memory note term-cleo-icosf.md (its name and title).

**C4. The tetrahedron body called "the Archimedean truncated tetrahedron"** (his correction 1 Dec).
- studies/2026-11-30-heptahedron-spacefiller/README.md:146 and :253.

**C5. "Placeholder" for his names** (his word 5 Nov: never print "placeholder").
- studies/2026-12-06-c60-proportioned-heptahedra/README.md:22 ("names are placeholders by DICTO's choice"). Same file :1, :9, :106 carry the earlier piece name (see decision 9).

**C6. Retired name Oktaktis listed as a row of its own** (retired 23 Oct; history only).
- papers/book-quanta-ja/glossary/paper.html:363. Line 281 already gives it as "also the Oktaktis". The other Oktaktis uses are "also called" notes, as the rule allows.

**C7. Record check: first use of Antonius.**
- papers/dicto-concordance/concordance.json:2435 gives "first": "#44". But #44 (papers/2026-10-21-aristotles-pyramid/paper.html:19, :54) cites the Cleo-Icos–Antonius fact to #20, and studies/2026-10-14-fuji-family/paper/paper-house.html uses the name. The first use is to be confirmed.

**Waiting on his decisions** (not breaches yet):
- K2: app i18n.js:2471–2475 (`hepta.name.D/I/C/T/O`, and the same keys in the other six languages); From Cube to C60 names table.
- K3: papers/2026-12-14-heptahedra-networks/paper.html:37 and :126 ("the half-cube" for every solid's piece in its frame); papers/2026-12-30-heptahedra-ladder/paper.html names table (two rows for one shape: "DICTO Octahedron Heptahedron" and "half-cube Q").
- K5: studies/2026-12-30-dodeca-icosa-heptahedra/README.md:12 and :14 ("I hull" in both senses).
- K7: app i18n.js:2400, :2403, :2406 ("the dodecahedron's 60 pieces" for the centre tetrahedra).
- K8: app i18n.js:1680 and :4283 ("Mackay, 1962"); concordance.json:2555–2559 ("Mackay's unit tetrahedron").
- K9: memory note term-gbfck ("first member: C60 (proportions) - Pentakis heptahedron").
- K11: concordance.json:5267–5270; papers/dicto-concordance/paper.html:871; papers/reports/2026-12-08-overview/paper.html:31.
- K13: app i18n.js:997 and :3601 ("Cleo core").
- K14: concordance.json:3780 (Tricap "by": "classical").
