# Seminal geometers search: what to take up after Goldberg

Study date: 23 December 2026. Read-only web search; no sign-ups, no papers bought. With Claude (Anthropic).

**Purpose:** pick classical classifications and tables to rebuild exactly and check in Lean, and list the rest of Goldberg's series.

**Ranking (DICTO, "low hanging fruit"):** fastest to a complete paper plus a gate-clean Lean entry: small closed table, free source, exact coordinates, fits the library as it is, no deep new theory. Seminal value breaks ties.

Marks: [seen] = page opened and read; [snippet] = search text only; [memory] = not opened in this study.

## Part A: Goldberg's series

All DOIs resolved through the Crossref API [seen].

| # | Year | Citation | DOI | Count / status |
|---|---|---|---|---|
| 1 | 1972 | The space-filling pentahedra, JCTA 13(3) 437–443 | 10.1016/0097-3165(72)90077-5 | Part I (#129) |
| 2 | 1974 | Three infinite families of tetrahedral space-fillers, JCTA 16 348–354 | 10.1016/0097-3165(74)90058-2 | 3 families + 5 earlier cases [snippet] |
| 3 | 1974 | The space-filling pentahedra II, JCTA 17 375–378 | 10.1016/0097-3165(74)90101-0 | Part I |
| 4 | 1976 | Several new space-filling polyhedra, Geom. Dedicata 5(4) | 10.1007/BF00150781 | addendum, mixed face counts |
| 5 | 1977 | On the space-filling hexahedra, GD 6 | 10.1007/BF00181585 | Part II (#134) |
| 6 | 1978 | On the space-filling heptahedra, GD 7(2) 175–184 | 10.1007/BF00181630 | Part III (#135) |
| 7 | 1979 | Convex polyhedral space-fillers of more than twelve faces, GD 8(4) 491–500 | 10.1007/BF00183263 | — |
| 8 | 1980 | Some overlooked convex polyhedral space-fillers, GD 9 375–379 | 10.1007/BF00181180 | addendum |
| 9 | 1981 | On the dodecahedral space-fillers, GD 10 79–89 | 10.1007/BF01447413 | — |
| 10 | 1981 | On the space-filling octahedra, GD 10 323–335 | 10.1007/BF01447431 | Part IV (draft) |
| 11 | 1982 | On the space-filling enneahedra, GD 12(3) 297–306 | 10.1007/BF00147314 | at least 40 [snippet] |
| 12 | 1982 | On the space-filling decahedra, Structural Topology 7, 39–44 | hdl:2099/990 (open PDF, UPCommons) | "at least 26" [seen] |

Access: the JCTA papers are in Elsevier's free open archive [snippet]; the decahedra paper is open on UPCommons [seen]; the Geometriae Dedicata pages on Springer need a login.

Gaps: no separate Goldberg paper on eleven-faced fillers found (any would be inside rows 4, 7 or 8). The ten-of-diamonds decahedron is labelled 10-II in one source and 10-XXV in another [snippet]: to check.

Proposed Parts: V enneahedra (1982); VI decahedra (1982, open source); VII dodecahedra (1981, nearest the rhombic and trapezo-rhombic dodecahedra); VIII more than twelve faces (1979) with the 1980 overlooked shapes. The 1976 and 1980 addenda: each shape to the Part of its face count, after checking Parts I–IV. The 1974 tetrahedra: one Part, merged with candidate 2 below (one shape, one paper).

## Part B: candidates, ranked by low hanging fruit

### 1. Fedorov 1885 / Bilinski 1960: convex polyhedra with congruent rhombic faces (about 10 items)
- **Source:** Grünbaum, "The Bilinski dodecahedron, and assorted parallelohedra, zonohedra, monohedra, isozonohedra and otherhedra", Math. Intelligencer 32(4) (2010) 5–15, doi:10.1007/s00283-010-9138-7; free on the author's university page [seen].
- **Classification:** Fedorov listed four (rhombic triacontahedron, rhombic icosahedron, Kepler's rhombic dodecahedron, rhombohedra); Bilinski found a fifth, a second rhombic dodecahedron, and proved the list complete. All come from the triacontahedron by deleting zones [seen].
- **Errors named [seen]:** Fedorov's omission stood for 75 years; Coxeter (1962) said the Bilinski and Kepler dodecahedra are affinely equivalent, which is false; Schoenflies and Steinitz treated affine images of space partitions as equivalent; Bilinski did not note that his dodecahedron is a parallelohedron. Open: for even k ≥ 10, is there a rhombic monohedral parallelohedron with k faces in every zone?
- **Fit:** golden-rhombus solids in ℤ[φ]; hull = face planes; lattice FillsSpace certificates for both dodecahedra and the rhombohedra; an affine-invariant certificate against Coxeter's claim.
- **Completeness route (proposed here, not from a source):** congruent faces force equiangular zone directions; at most 6 equiangular lines in ℝ³, so a small Gram-determinant case split. To check against Bilinski's own proof (Glasnik Mat.-Fiz. Astr. 15, 1960 [memory], not yet read) and credit his method.
- **Prior formal work:** none found.

### 2. Sommerville 1923 / Hill 1896 space-filling tetrahedra, with Edmonds 2007 (about 8–10 items)
- **Sources:** Sommerville, Proc. Edinburgh Math. Soc. 41, doi:10.1017/S001309150007783X (free scan, no text layer) [seen]; Hill, Proc. London Math. Soc. 27 (1895–96) 39–53 [snippet; citations differ]; Edmonds, "Sommerville's missing tetrahedra", Discrete Comput. Geom. 2007, doi:10.1007/s00454-006-1293-4 [snippet].
- **Errata:** Sommerville missed case (xi); Edmonds proved the four complete for face-to-face, orientation-preserving tilings; the general question is open.
- **Fit:** FillsSpace and Dehn invariant zero per tile. Merge with Goldberg 1974 (Part A row 2).

### 3. Kepler 1619, Harmonices Mundi Book II: the 11 Archimedean tilings (about 34 items: 21 vertex types, 11 tilings, completeness)
- **Sources:** free scans on archive.org and the Library of Congress [snippet].
- **Fit:** completeness is an integer case split on the angle sum; coordinates in ℚ(√3). Planar.
- **Prior formal work:** none found. The most seminal of the eight.

### 4. Grünbaum 2009, "An enduring error": the fourteenth Archimedean solid (about 4 items)
- **Source:** Elem. Math. 64 (2009) 89–101, doi:10.4171/EM/118; free PDF from EMS Press [seen].
- **Content [seen]:** 14 Archimedean solids under the local definition, 13 under the global one; the fourteenth is Miller's pseudorhombicuboctahedron (1930; also Ashkinuse 1957).
- **Errors it names [seen]:** Andreini 1905 counted 25 uniform tilings of space (28 is right); Daublebsky 1895 counted 228 configurations (229 is right); one of Brückner's polytopes does not exist.
- **Fit:** ℤ[√2] coordinates and a graph-orbit certificate. Pairs with 3.

### 5. Andreini 1905 / Grünbaum 1994: the 28 uniform convex honeycombs (about 30 items)
- **Source:** Grünbaum, "Uniform tilings of 3-space", Geombinatorics 4(2) 1994. Errata in Andreini's list; Deza–Shtogrin say one entry is not uniform and nos. 25–28 were missed [snippet]. Completeness not proved in 1994 [snippet].
- **Fit:** 28 FillsSpace certificates in ℤ[√2]. Free access not confirmed.

### 6. Freudenthal–van der Waerden 1947: the 8 convex deltahedra (about 10 items)
- **Source:** Simon Stevin 25 (pages differ by source), in Dutch [snippet]; access not confirmed.
- **Fit:** short completeness proof; the snub disphenoid needs cubic coordinates, outside ℤ[φ].

### 7. Hirschhorn–Hunt 1985: equilateral convex pentagons that tile (about 15 items)
- **Source:** JCTA 39, 1–18 [snippet], free through the JCTA open archive.
- **Fit:** closed case analysis, but planar, outside the 3D library.

### 8. Fedorov 1885 / Delone 1929: the five parallelohedra (5 certificates and one hard theorem)
- **Fit:** existence is quick; completeness by the Minkowski–Venkov route needs new theory. Delone's 4D list missed one type, added by Shtogrin [snippet]. Shares solids with 1.

### Not ranked
- **Johnson 1966 / Zalgaller 1967, the 92 regular-faced solids:** Zalgaller free on Math-Net.Ru [snippet]; about 220 pages, algebraic coordinates. Seminal, not formalised: the long-term prize.
- **Coxeter–Longuet-Higgins–Miller 1954, the 75 uniform polyhedra:** the snubs make exact coordinates hard.
- **Grünbaum–Shephard 1977, isohedral tilings (81; later 93 in their book; Heesch–Kienzle 28):** planar and large [snippet].
- **Reinhardt / Rao pentagons:** half of Rao's proof reproduced by Hales; no formal proof found [snippet].
- **Dehn-invariant-zero tetrahedra:** Kedlaya–Kolpakov–Poonen–Rubinstein 2020; Chentouf–Sun survey arXiv:2312.01282 [seen: abstract]. A cross-check source for 2.
- **Flyspeck:** already formalised (Hales et al.), excluded.
- **Not low-hanging:** Heesch, Laves, Delone–Sandakova stereohedra, Engel's 38-faced stereohedron, Schmitt–Conway–Danzer, Conway–Torquato, the hat monotile.
- **Japanese source:** Akiyama et al., "Atoms for parallelohedra" (Springer 2013) [snippet], not free; a nesting cross-reference for 1 and 8.

## Recommendation
**First: candidate 1, Fedorov–Bilinski.** The smallest closed classification with a free source read in full; three named historical errors checkable exactly (Fedorov's omission, Coxeter's affine claim, Schoenflies/Steinitz); the library almost as it stands (ℤ[φ], hull = face planes, lattice FillsSpace); on DICTO's themes (rhombic dodecahedra, Kepler's triacontahedron, nesting by zone deletion). Risk: the completeness route is proposed here; check it against Bilinski's proof and credit his method.

**Second: candidate 2 merged with Goldberg 1974**, which is also the next Goldberg Part.

## Formalisation searches (Lean, Isabelle, Coq, HOL)
None found for: Hilbert's third problem / the Dehn invariant (beyond DICTO's own entries), the Platonic, Archimedean or Johnson classifications, Rao's pentagons, the hat monotile, wallpaper groups or Archimedean tilings, parallelohedra. One search each: check mathlib, the Archive of Formal Proofs and the Coq package index before claiming a first formalisation.

## Sources checked
Opened: Crossref records for all Goldberg DOIs; Wikipedia "Honeycomb (geometry)" bibliography; UPCommons 2099/990; Grünbaum's Bilinski article; Grünbaum, "An enduring error"; Sommerville PDF (scan); arXiv:2312.01282 abstract; Springer BF00181180 (login page).

Snippet only: MathWorld (space-filling polyhedra, deltahedra); Wolfram Demonstrations (space-filling tetrahedra); Wikipedia (Enneahedron, Ten-of-diamonds decahedron, Hill tetrahedron, Convex uniform honeycomb, Deltahedron, Pentagonal tiling, Parallelohedron, Johnson solid); MaRDI (Edmonds; Hirschhorn–Hunt); Elsevier open archive; Math-Net.Ru and EuDML (Zalgaller); archive.org and LoC (Kepler); Quanta 2017 and arXiv:2506.18473 (Rao's proof); Deza–Shtogrin math/9906034; AMS Feature Column 2013 (Fedorov); Garber arXiv:1008.5290; Cambridge (Grünbaum–Shephard 1977); AMS (1979 isogonal erratum); Springer (Akiyama 2013); lean-lang.org eval list; Lean Zulip archive (monotile; convex polytopes); arXiv:2512.05577.
