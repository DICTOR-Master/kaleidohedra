# PROJECT RESIDUAL GEOMETERS — step 1: claims check, Boole Stott map, Sommerville map

Same method as PROJECT RESIDUAL GOLDBERG (`studies/2026-12-05-residual-goldberg/`): read the old workings, record exactly what each
author did and by what method, and list the GAPS that our exact tools could settle (exact congruence; torus-SAT tiling search, study
`2026-12-04-torus-sat-batch`; Dehn invariant; exact sweeps of 4-polytopes, #104 / #108 and Concordance concepts "scutoid tissue (sweep
of a 4-polytope)" and "balance law"; Lean).

**Purpose.** (1) Check nine historical claims against sources, each TRUE / CORRECTED / UNSUPPORTED, with the source and whether it
was READ or seen only as a snippet. (2) Map Alicia Boole Stott's sections: what she computed, how, what she could not do, who extended
it, and what our exact sweeps could still settle without repeating #63, #65, #76, #104, #108. (3) Map the space-filling tetrahedra
from Sommerville to 2023: what is settled, under which hypotheses, and which open cases our tools test most directly.
**Step 1 only:** reading and text extraction; no searches by computation, no jobs. Pass condition: every claim has a verdict and a
named source; both maps state exactly what is settled and by whom; gaps are ranked with the tool and checked against the later work
listed in §5. Nothing below is called new unless the later work named was checked; where it was not, the gap says so.

Folder: `studies/2026-12-05-residual-geometers/` (this README; `figures/` holds the six page images relied on).

---

## 1. PART 1 — claims table

| # | Claim (as given) | Verdict | Correct statement | Source checked (READ / snippet) |
|---|---|---|---|---|
| 1 | Alicia Boole Stott (c. 1900–1910) found by hand the 3D central sections of the regular 4-polytopes, including the 600-cell, by passing a 3-space through them. | **CORRECTED** | Her 1900 paper gives **series of parallel sections**, not only central ones: 3-spaces parallel to one bounding cell (cell-first), starting with that cell and stepping through the layers of vertices to the middle, after which "the other sections are now repeated in reverse order" (600-cell, §16). Series are given for the **16-cell, 24-cell, 120-cell and 600-cell**; the 8-cell is used only to explain the method (§2, after Hinton); the 5-cell is only counted (§1). The central section is the last member of each series. Method: synthetic construction (unfolding the neighbouring cells into the 3-space of the first cell), drawings as coloured flat plans, cardboard models; she credits "valuable suggestions from Mr. H. W. Curjel" for the 600-cell. The sections are in the 1900 paper only; the 1910 paper is on semiregular polytopes, not sections. The wording "central cross-sections of all the six regular polytopes" (Wikipedia; MacTutor quoting MacHale) is not what the 1900 paper contains. | A. Boole Stott, On certain series of sections of the regular four-dimensional hypersolids, Verh. Kon. Akad. Wet. Amsterdam (1e Sectie) 7 no. 3 (1900), 21 pp. + 5 plates, dated 6 Feb 1900 (library `history/BooleStott-1900-...pdf`): **READ** (text layer, §§1–17; plates viewed), `figures/boolestott1900-p3-method.png`. Wikipedia "Alicia Boole Stott" (library PDF): READ. MacTutor biography: READ (web page). |
| 2 | Fedorov (1885) found the five parallelohedra; the maximum number of faces of a stereohedron is open; Engel's computer search (1980s) found a 38-faced stereohedron. | **TRUE** (with precision) | Fedorov 1885 determined the five combinatorial types of 3D parallelohedra (Ch. 13 §75 defines stereohedra and parallelohedra). For stereohedra in general the maximum is open; the only general bound is Delone's (1961), which gives at most 390 faces in E³ (Grünbaum–Shephard 1980, p. 960). Engel's 38-faced Dirichlet stereohedron (plesiohedron, 70 vertices), found by computer enumeration, is cited by Grünbaum–Shephard as "Engel [1980], to appear" in Z. Kristallogr.; Engel told them of two more 38-faced and two 37-faced types (p. 965). For **Dirichlet** stereohedra (plesiohedra) Wikipedia states an upper bound of 38, citing Schmitt's 2016 FU Berlin thesis; not verified (thesis not read). | Grünbaum and Shephard, Tilings with congruent tiles, Bull. AMS 3 (1980) 951–973, pp. 957–966 (library): **READ**. Fedorov 1885 Ch. 13, library English working translation (machine-assisted, unofficial): **skimmed** §§74–76. Wikipedia "Plesiohedron": snippet. Schmitt 2016 (refubium.fu-berlin.de/handle/fub188/10176): record only. |
| 3 | Sommerville (1923) found space-filling tetrahedra; Goldberg (1974) added three infinite families; Senechal's survey "Which tetrahedra fill space?" (1981); the full classification is not settled. | **CORRECTED** | Sommerville, Space-filling tetrahedra in Euclidean space, Proc. Edinburgh Math. Soc. 41 (received 6 Apr 1923, read 9 June 1923), 49–57 (Cambridge Core lists the volume as Feb 1922): **four** tetrahedra that fill space with **directly congruent** copies; his proof is in Proc. Roy. Soc. Edinburgh 43 (cited by him as 1923; by Bongiovanni et al. as 1924), 85–116. He was not first to find space-filling tetrahedra: Hill's 1895 family (KKPR Remark 1.9) and the prism tetrahedra are older. Goldberg (1974, JCTA 16, 348–354) gave three infinite families, which in general need mirror images; his **first family is Sommerville's own prism case (2)**, which Sommerville described on p. 54 and then set aside because adjacent prisms are mirror images (p. 55), and it is Hill's 1895 family (dihedral angles (π/2, π/2, π−2x, π/3, x, x)). Senechal 1981, Math. Mag. 54(5) 227–243: citation confirmed, text not read. Settled: **face-to-face and orientation-preserving: exactly Sommerville's four** (Edmonds 2007 addressed concerns about Sommerville's proof and completed it). Not settled: tilings with mirror images (face-to-face: 10 of Bongiovanni et al.'s 25 edge-length types not characterized); general tilings (rational tetrahedra: at most 40 sporadic ones open, Chentouf–Sun 2023). Details in §3. | Sommerville 1923 (Cambridge PDF, free): **READ** in full, `figures/sommerville1923-p49.png`. Bongiovanni, Diaz, Kakkar, Sothanaphan, The least-area tetrahedral tile of space, arXiv:1709.04139v3 (2019), §§1–5: **READ**. Kedlaya, Kolpakov, Poonen, Rubinstein, Space vectors forming rational angles, arXiv:2011.14232 (2020), §1.2: **READ**. Chentouf and Sun, Tetrahedra tiling problem, arXiv:2312.01654 (2023), §1: **READ**. Edmonds 2007 (DCG 37, 287–296): **not read** (Springer PDF refused automated fetch); known through Bongiovanni et al. §3 and Gallagher et al. 2014 (snippet). Senechal 1981: citation only. |
| 4 | Brückner, Vielecke und Vielflache (1900), a large hand-drawn catalogue of polyhedra, stellations and models (the library has plates from it in plates/). | **CORRECTED** (minor) | M. Brückner, *Vielecke und Vielflache: Theorie und Geschichte*, Leipzig: Teubner 1900; title page: "mit 7 lithographierten und 5 Lichtdruck-Doppeltafeln sowie vielen Figuren im Text". It is a treatise on theory and history, with plates. The lithographed plates are drawings; the five collotype (Lichtdruck) plates are **photographs of Brückner's own paper models**, taken by Römmler & Jonas, Dresden (Vorwort: years of work making the models; the collection in his possession could be viewed). The library holds Tafel VII (lithograph) and Tafel XII (collotype of models 13–24), cropped from screenshots. | Brückner 1900, Internet Archive `vieleckeundvielf00bruoft` (title page and Vorwort, OCR text): **READ**. Library `plates/2026-12-03-polyhedra-plates/README.md`: READ. |
| 5 | Reinhardt (1918) five pentagon types; Kershner (1968) claimed completeness wrongly; 15 types by 2015 (Mann, McLoud, Von Derau); Rao (2017) computer proof of completeness. | **TRUE** (with precision) | Reinhardt's 1918 dissertation gave five types and "stopped short of flatly asserting" completeness; Kershner 1968 enlarged the list and claimed completeness; a reader of Gardner's 1975 column showed it incomplete (Grünbaum–Shephard 1980, p. 957). Mann, McLoud-Mann and Von Derau, arXiv:1510.01186 (Oct 2015): the 15th type, from a complete classification of pentagons admitting 1-, 2- and 3-block transitive tilings. Rao, Exhaustive search of convex pentagons which tile the plane, arXiv:1708.00274 (1 Aug 2017): "there are no more than the already 15 known families"; arXiv shows no journal reference. | Grünbaum–Shephard 1980 pp. 956–958: **READ**. arXiv abstracts of 1510.01186 and 1708.00274: **READ** (abstracts only). |
| 6 | Kelvin (1887) 14-faced foam cell; Weaire and Phelan beat it by computer (found 1993, published 1994), with cells that have pentagonal faces. | **TRUE** (snippet level) | Weaire and Phelan, A counter-example to Kelvin's conjecture on minimal surfaces, Phil. Mag. Lett. 69(2) (Feb 1994) 107–110, doi:10.1080/09500839408241577: about 0.3% less area, computed with Brakke's Surface Evolver; Surface Evolver Newsletter No. 6 (16 Dec 1993) already reports it, so "found 1993" holds. Their two cell kinds have pentagonal faces (12-faced and 14-faced cells). Kelvin's paper (Phil. Mag. 1887) not opened. | Search summaries (5 Dec 2026) of the publisher record, Surface Evolver news file, Wikipedia "Weaire–Phelan structure": **snippet**. Not READ. |
| 7 | Heesch numbers (Heesch 1968); highest known 6 (Bašić 2021). | **TRUE** (plane) | Bašić, A figure with Heesch number 6: pushing a two-decade-old boundary, Math. Intelligencer 43 (2021) (the previous record, 5, was Mann's). Still the largest known finite Heesch number in the plane per Bašić, arXiv:2610.24281 (16 Oct 2026), which proves that in E³ finite Heesch numbers are **unbounded** (preprint). Heesch 1968 is cited by Grünbaum–Shephard (Heesch [1968a]). | arXiv:2610.24281 abstract: **READ**. Grünbaum–Shephard 1980 (Heesch references): READ. Bašić 2021, MathWorld, Kaplan: **snippet**. |
| 8 | Andreini (1907) listed space-fillings by regular and semiregular polyhedra by hand, with errors found later (by whom). | **CORRECTED** | Andreini, Sulle reti di poliedri regolari e semiregolari e sulle corrispondenti reti correlative, Mem. Soc. Ital. Sci. (detta dei XL) ser. 3, 14, pp. 75–129: Grünbaum gives the year **1905**; it is often cited as 1907 (not resolved here). Errors found by **Branko Grünbaum** (Uniform tilings of 3-space, Geombinatorics 4 (1994) 49–56): of Andreini's 25 tilings listed as uniform, one (#13′) is not uniform, and four uniform ones are missing; 28 in all. Grünbaum states that **N. W. Johnson** had found the same 28 earlier (manuscript, 1991) and gives him priority. Andreini's method was vertex-by-vertex angle fitting ("close to the method followed by Andreini"). Boole Stott (1910, §1) built her derivation on Andreini's paper. | Grünbaum 1994 (library `cited/Grunbaum-1994-...`): **READ** in full. Boole Stott 1910 §1: READ. |
| 9 | Kepler, Harmonices Mundi (1619): a tiling with pentagons, decagons and "monsters"; the rhombic dodecahedron filling space (where Kepler states it). | **CORRECTED** (second half) | Book II (*De Congruentia Figurarum Harmonicarum*), p. 52, figure Aa: to continue the pentagon pattern "monstra quaedam sunt adjiciendae, duo Decagoni inter se commissi, extritis in utroque binis lateribus" (certain monsters must be added, two decagons joined, two sides rubbed out in each); the pattern has pentagons, pentagrams, decagons and these monsters (`figures/kepler1619-HM-II-p52-monstra.png`). The rhombic dodecahedron is Book II, Prop. XXVII, p. 61: twelve rhombi make a solid rhombus, "figura cellulae apiariae" (the figure of the bee's cell), beside the rhombic triacontahedron (`figures/kepler1619-HM-II-p61-prop-XXVII-rhombic.png`). **This page does not state that it fills space.** The space-filling statement is in *Strena seu de nive sexangula* (1611) (bees' cells, pomegranate, packing). | Kepler 1619 (library `history/Kepler-1619-Harmonices-mundi.pdf`, OCR + page images pp. 52, 61): **READ** those pages. Strena 1611 (library PDF): image only, OCR unusable; content from search summaries: **snippet**. |

---

## 2. PART 2 — Boole Stott map

### 2.1 What she computed (1900; READ)
- **Setting (§1):** her method needs only "the number of solids meeting at each vertex": a 3-space cutting the edges at one vertex
  equally gives a regular polyhedron (vertex figure), hence 4, 8 or 20 tetrahedra at a vertex (5-cell, 16-cell, 600-cell), 4 cubes
  (8-cell), 6 octahedra (24-cell), 4 dodecahedra (120-cell): "In this manner we meet successively all the regular cells of
  four-dimensional space." This is the classification (Schläfli's, then unpublished), found by her independently.
- **Method (§2), her words:** the cells on the faces (and edges, vertices) of the first cell Z "may be supposed to turn about those
  faces until they lie wholly in S"; a section parallel to Z then cuts each turned cell in a plane parallel to its contact face, which
  "could easily be determined after they have been brought into the space S". Footnote: "This way of dealing with the 8-cell is given
  in the 'Scientific Romances' ... by C. H. Hinton ... Also in considering the 600-cell I received some valuable suggestions from
  Mr. H. W. Curjel." §16: "In practically constructing the sections I have found that their symmetry is made more obvious by colouring
  the faces."
- **Series given:**
  - 8-cell (§2, illustration): three members, cube, mid-section cube, opposite cube.
  - 16-cell (§§4–5): spaces parallel to a cell through the quarter points of the edge AD′ (A₁/₄D′, A₁/₂D′, A₃/₄D′), ending in the
    opposite tetrahedron; Figs. 2–5.
  - 24-cell (§§6–7): through the midpoint of an edge (8 regular hexagons and 6 squares: "a combination of octahedron and cube, ... the
    octahedron predominating"), through vertices ("octahedron and cube in equilibrium", the cuboctahedron), and so on to the opposite
    octahedron; Figs. 6–8.
  - 120-cell (§8): one sentence only: "The sections of this cell can be deduced in a similar manner ... The plans are given in the
    diagrams VIII–XIV." (`figures/boolestott1900-plV-120cell-diagrams-VIII-XIV.png`)
  - 600-cell (§§9–16): the cells round the first tetrahedron named by type (5 types), the 120 vertices listed; sections through the
    vertex layers (§10 through A, B′, C′, D′; §11 through the six edge-points; ... §16), each found by projecting the icosahedral vertex
    figure and constructing division ratios a, c, f, h, m, n, p "times the edge"; diagrams I–VII are flat plans (nets) of one of the
    congruent regions of each section, faces lettered by colour (`figures/boolestott1900-plIV-600cell-diagrams-V-VII.png`). §17
    tabulates "Numbers of tetrahedra of each colour in the 600-cell as shewn by the sections", total 600.
- **Not in the paper:** no 5-cell series; no vertex-, edge- or face-first series; no sections between vertex layers; no numerical
  values for the division ratios in the OCR text read (to be confirmed on the page images); no derivation text for the 120-cell.

### 2.2 What she could not do, in her words and in her record
- Analytic geometry: "I am such a duffer at analytical work anyhow" (letter to G. I. Taylor, 1911, quoted by MacTutor; snippet).
  The constructions are synthetic throughout; Schoute supplied the analytic treatment.
- The 120-cell: plans only, no worked text (§8).
- Metric control: the ratios are fixed by construction, not computed; the plans are partial nets (one region of each section).

### 2.3 Later work that extended it
- **P. H. Schoute** worked independently on central sections ("Regelmässige Schnitte und Projectionen des Hundertzwanzigzelles und
  Sechshundertzelles im vierdimensionalen Raume", Verh. KAW (1e Sectie) II no. 7, 1894 per a later citation; a second treatise 1907,
  Deel IX no. 4) (search summaries; **not read**). In 1895 Stott saw that his drawings matched her models and sent him photographs; he
  urged publication (Wikipedia, MacTutor: READ). Schoute's "Analytical treatment of the polytopes regularly derived from the regular
  polytopes" appears in the same Verhandelingen volume XI as her 1910 paper (volume contents page: READ).
- **Boole Stott 1910**, Geometrical deduction of semiregular from regular polytopes and space fillings (Verh. KAW XI no. 1; volume
  dated June 1913): **READ** §§1–2 and §41. Two inverse operations, **expansion** and **contraction**, applied to the elements of a
  regular polytope; starting point Andreini's 3-space nets (stereoscopic photographs from his paper sent by Schoute). Her §41: Table I
  "gives the 48 polytopes of expansion (the regular polytopes included) and the 42 polytopes of contraction ... The first set consists
  of 39 different polytopes; the second set contains only eight new ones"; Table II gives 39 + 7 = 46 four-dimensional nets; Table III
  the nets of 3-space (tables' OCR unreadable; page images needed).
- **Coxeter**, *Regular Polytopes* (1948; 3rd ed. 1973): not read (Internet Archive copy access-restricted). Cited elsewhere for p. vi
  (her term "polytope"), pp. 258–259 (biography) and, per a Wikiversity talk page, p. 299 for the sections 1–15 of {5,3,3} beginning
  with a cell (snippet). DICTO's #63 (§8) says Regular Polytopes treats the vertex-first sections. Both statements unverified here.
- **Models:** Groningen holds a complete set for the 120-cell and 600-cell, with two sets of 600-cell section models; the Cambridge set
  duplicates most of the 600-cell sets with different colouring and has no 120-cell sections; George Hart and others rebuilt seven
  120-cell section models by hand from her templates (2006) (Phillips / Hart pages at math.stonybrook.edu: READ). No exact
  computational check of her drawings or models was found in the sources checked.
- **Polo-Blanco** (Historia Math. 35 (2008) 123–139; thesis, Groningen 2007): not read (repository behind a browser check).
- **DICTO's own work (READ, abstracts, theorems, prior-art sections):**
  - #63 *The White Queen 600-cell* (exact atlas in ℚ(√5) in four main directions, 62 slice patterns, vertex heights and one cut in
    every gap); its §8 credits her series and states: "This matches our eight cell-first cuts through layers of corners ... Her series
    has no cuts inside the gaps between layers and no vertex-, edge- or face-first series."
  - #65 *The Red Queen 120-cell* (exact atlas, 124 patterns; §7: her series "matches our eight cell-first cuts through corner layers";
    the truncated icosahedron and truncated dodecahedron lie in gaps she did not cut).
  - #76 *Between the Queens* (the five truncation stages 600-cell → 120-cell; 1401 exact slices in four directions; credits her 1910
    list).
  - #104 *Scutoid Tissues in Four Dimensions*: Theorem 1 (generic sweep of a simple 4-polytope: births, swaps, deaths = h₁, h₂, h₃),
    Theorem 1′ (d ≥ 4), Theorem 2 (120-cell (116, 366, 116); truncated 120-cell (716, 966, 716); bitruncated 600-cell (716, 2166,
    716)), Theorem 4 (balance law, two kinds of cells; 601 each way).
  - #108 *The Atlas of the Chains*: Theorem 1 (balance law for every generic sweep of every simple Wythoff polytope of the seven chain
    groups, by cell type), Theorem 3 (601 = loops of the 600-cell's skeleton), Observation 4 (central slices off the mirrors, exact),
    60 four-dimensional Wythoff polytopes built.
  - Studies `2026-11-03-4d-sections` (float search of main-direction sections for dataset solids, exact checks of four matches) and
    `2026-11-04-600cell-slices` (float IQ/Mahler/Dehn along two directions).

  **So already covered:** her cell-first series of the 600-cell and 120-cell at the vertex layers (as slice patterns, #63/#65), all
  gaps between layers and three more directions, the H4 truncation path (#76), and the combinatorics of generic sweeps of simple
  polytopes (#104/#108). **Not covered:** her drawings and numbers themselves; her 16-cell and 24-cell series; the non-simple
  polytopes' sweep events; the 1910 tables; the other uniform families' atlases.

### 2.4 GAPS (Boole Stott), ranked by how directly an exact test settles them
1. **Exact check of the 1900 paper's own content.** (a) The §17 colour table (tetrahedra per colour, total 600) and the vertex lists of
   diagrams I–VII against the exact cell-first slices of #63; (b) the division ratios a, c, f, h, m, n, p of §§10–15 as exact
   numbers in ℚ(√5); (c) diagrams VIII–XIV as exact partial nets of #65's cell-first layer slices (each face's shape and the
   adjacencies); (d) her 16-cell and 24-cell series (Figs. 2–8). Tool: exact congruence on the existing exact atlas data, no new
   search. Status: #63/#65 compared her series by slice pattern only; no exact check of her drawings found in the sources checked.
2. **The 1910 tables against the modern lists.** Table I (48 expansions, 39 distinct, + 8 from contraction), Table II (46 nets of
   4-space), Table III (nets of 3-space): does Table III repeat Andreini's non-uniform #13′ or miss his four omissions (Grünbaum 1994)?
   Does Table I match Conway–Guy 1965 / Möller 2004 for the Wythoff (non-snub) polytopes? Tool: page images (reading) + exact Wythoff
   construction as in #108 + exact congruence. Blocker for Table III: the OCR is unusable; the page images must be read.
3. **Exact atlases for the uniform 4-polytopes not yet mapped.** #63/#65/#76 cover 7 of the 15 H4 polytopes; still unmapped: the
   other 8 of H4, and the F4, B4, A4 families, the snub 24-cell and the grand antiprism. Tool: the #76 exact sweep (ℚ(√5), ℚ(√2)), four
   main directions, all change points. Prior art to check first: Klitzing's segmentochora (Convex segmentochora, Symmetry: Culture and
   Science 11 (2000)), Polytope Wiki and Wikiversity cross-section tables, Stella4D output (#76 already notes programs that draw
   slices exist, none tabulated and checked).
4. **Her symmetric sweeps in the #104 language.** Her series are non-generic (many corners at one height). (a) For the simple 120-cell:
   how the h-vector (116, 366, 116) splits over her 8 layers under a small generic tilt of the cell direction, layer by layer; (b) for
   the non-simple 600-cell, 24-cell and 16-cell, #104 Theorem 1 does not apply: what replaces births/swaps/deaths at a corner whose
   vertex figure is an icosahedron, cuboctahedron... (the slice's polyhedral change is a vertex-figure-sized event). Tool: exact sweeps
   with a tilt parameter; Lean for the counting identity. Status: #104/#108 state their theorems for simple polytopes only.
5. **The §1 classification argument in Lean.** Her vertex-figure argument (4, 8 or 20 tetrahedra; 4 cubes; 6 octahedra; 4
   dodecahedra) as a finite angle-sum statement. Tool: Lean (whether Mathlib or another library already has the regular 4-polytope
   classification is not checked).
6. **The second Groningen 600-cell series.** Which direction or spacing the second set of 600-cell models follows is not stated in
   the pages read; if it is not cell-first at the vertex layers, it is an unpublished series to check against #63. Blocker:
   Polo-Blanco 2008 / Groningen catalogue not read.

---

## 3. PART 3 — Sommerville tetrahedra map

### 3.1 The record, in order
- **Hill 1895** (Proc. London Math. Soc. 27 (1895/96), 39–53, as cited by KKPR; not read): the one-parameter family with dihedral angles (π/2, π/2, π − 2x, π/3, x, x),
  introduced as tetrahedra whose volume can be found without limits (scissors-congruent to a prism). KKPR Remark 1.9: "The first
  family in Theorem 1.8 was discovered in 1895 [Hil95, Art. 4]". (READ in KKPR; Hill not read.)
- **Sommerville 1923** (READ in full): from an examination answer (the three tetrahedra of a triangular prism called congruent, not
  only equal), he finds all ways the three tetrahedra AA′B′C, BB′C′A, CC′A′B′ can be congruent or mirror images: cases (1), (2), (3),
  (4) (= (3)), (5), "four different types of triangular prisms". Case (2) (a = b′ = c′, a′ = b = c; three asymmetric congruent
  tetrahedra; transverse section equilateral; dihedral angles 90°, 90°, sin⁻¹(b/a) twice, 180° − 2 sin⁻¹(b/a)) is a one-parameter
  family, 3(a² − b²) = d². §7: "since the adjacent prisms, of the six which can be fitted round an edge, are mirror images, we have in
  the case of No. (2) a mixture of tetrahedra and their mirror images. No. (1), which is composed of symmetrical tetrahedra, alone
  affords a true space-filling tetrahedron." From No. (1) (edges 2, 2 and four √3; dihedrals 90° and 60°) he derives the half (four
  round an edge make a square pyramid, six of those a cube), its double (12 at a corner make the cube, 24 the rhombic dodecahedron),
  and the quarter by the circumcentre: "In addition to these four, no space-filling tetrahedra exist in euclidean space." He also
  shows the prism construction fails in non-Euclidean space (§4). His notion of filling: copies congruent by direct motions; the
  face-to-face assumption is in the companion paper (as reported by Edmonds via Bongiovanni et al.).
- **Baumgartner 1968, 1971** (Math.-Phys. Semesterber. 15; Math. Nachr. 48): 4- and n-dimensional simplices; his 3D T2 (Hill's second
  type) is a member of Goldberg's second and third families (Bongiovanni et al. Prop. 3.5). (not read)
- **Goldberg 1974** (JCTA 16, 348–354; not held, see residual-goldberg G74a): three one-parameter families, which in general need
  mirror images. Family 1 (Bongiovanni et al. Fig. 2: a²/3 + b² = c², sin α = b/c; three edges of length b with dihedral angles α, α, π − 2α, one of length a with π/3, two of length c with π/2) = Sommerville's prism case
  (2) = Hill's family. Family 2: halves of family 1. Family 3: tiles only **non-face-to-face** in general (Bongiovanni et al. Prop.
  3.4: its single b-edge has a continuously variable angle α). Sommerville No. 1 = family 1 at α = π/3; No. 3 = family 2 at α = π/4;
  Nos. 2 and 4 are in no Goldberg family (Bongiovanni et al. Prop. 3.5). (READ in Bongiovanni et al. §3.)
- **Debrunner 1980** (Arch. Math. 35, 583–587): every polyhedron that tiles space has Dehn invariant zero (as cited in KKPR and Chentouf–Sun).
- **Senechal 1981**, Which tetrahedra fill space?, Math. Mag. 54, 227–243: survey; not read (closed access).
- **Edmonds 2007**, Sommerville's missing tetrahedra, DCG 37, 287–296: completes the proof that Sommerville's four are the only
  **face-to-face, orientation-preserving** tetrahedral tiles; finds Sommerville's case (xi) (d₁₂ = d₂₃ = d₃₄ = p, d₁₃ = d₁₄ = d₂₄ = q),
  which tiles face-to-face exactly when p/q = √(2/3) or √(3/2), but only with mirror images. (via Bongiovanni et al. §3, READ; Edmonds
  not read.)
- **Gallagher et al. 2014** (Rose-Hulman Undergrad. Math. J. 15): least-area face-to-face orientation-preserving tetrahedral tile is
  Sommerville No. 1.
- **Bongiovanni, Diaz, Kakkar, Sothanaphan 2017/2019** (arXiv:1709.04139v3; READ §§1–5): all tilings face-to-face; mirror images
  allowed. Tetrahedra split into 25 types by coincidences of edge lengths; tiles completely identified for 15 types; for the other 10
  only necessary conditions (§7). Theorem 5.6: the only face-to-face tetrahedral tiles with every dihedral angle of the form 2π/n are
  Sommerville Nos. 1, 2, 3 and Goldberg family 1 at α = 2π/8 and α = 2π/5; six other 2π/n tetrahedra (NT(A)–NT(F)) do not tile.
  Note on exactness: "this computation is numerical, so we can only confirm that edge lengths are distinct and not that they are
  identical", handled by arguing both cases. Theorem 1.1: least-area face-to-face tile (mirrors allowed) is Sommerville No. 1.
- **KKPR 2020** (READ §1.2): the rational tetrahedra (all six dihedral angles in ℚπ) are two one-parameter families (Hill's, and a new
  one (5π/6 − x, π/6 + x, 2π/3 − x, 2π/3 − x, x, x)) and 59 sporadic ones; 15 sporadic ones were known 1895–1974, 44 new.
- **Chentouf and Sun 2023** (arXiv:2312.01654; READ §1): general tilings (congruent copies, mirrors allowed, not required face-to-face).
  Theorem 1.1: of the two families exactly the Hill family tiles (the new family only at x = π/3, which is in the Hill family).
  Theorem 1.2: the sporadic tiles lie in an explicit set A of **40**; 19 are excluded. Corollary: not every Dehn-invariant-zero
  tetrahedron tiles. Their stated goal "not fully attained". Companion: Dehn invariant zero tetrahedra, arXiv:2312.01282 (title only).
  No later paper settling the 40 found (search 5 Dec 2026).

### 3.2 What is settled, by hypothesis
| Hypotheses | Status | By |
|---|---|---|
| face-to-face, copies directly congruent (orientation-preserving) | **settled**: exactly Sommerville's four | Sommerville 1923/24, completed by Edmonds 2007 |
| face-to-face, mirror images allowed | **partly**: 15 of 25 edge-length types characterized; all-2π/n case settled (5 tiles); Sommerville (xi) settled; least-area tile settled | Edmonds 2007; Bongiovanni et al. 2019 |
| any tiling, rational dihedral angles | **partly**: both families settled; 19 sporadic excluded; **40 sporadic open** | KKPR 2020; Chentouf–Sun 2023 |
| any tiling, Dehn invariant zero, irrational angles | open beyond the known families (Goldberg 1–3); partial classification announced | Chentouf–Sun, arXiv:2312.01282 (not read) |
| necessary condition for all cases | Dehn invariant zero | Debrunner 1980 |

### 3.3 GAPS (Sommerville), ranked by how directly testable
1. **The 40 open sporadic rational tetrahedra (Chentouf–Sun Theorem 1.2, set A).** For each, a torus-SAT search for a periodic tiling
   (face-to-face first, then with sliding); a SAT model is an exact certificate that the tetrahedron tiles; UNSAT excludes tilings
   only in the searched scope. Tool: torus SAT + exact verification (`verify.py`); Dehn invariant is zero for all, so it does not screen.
   Blocker: coordinate rings. Many angles in A (π/5, π/7, π/15, π/60 multiples) need fields beyond ℤ[φ], ℤ[√2] (the rings in the
   torus-SAT code); start with the members whose angles are in {π/2, π/3, π/4, π/5, π/6, 2π/5, ...} with coordinates in ℚ(√2), ℚ(√3),
   ℚ(√5). A periodic tiling, if one exists, has a lattice made of the tile's own edge vectors, which bounds the search.
2. **Make Bongiovanni et al. Theorem 5.6 exact.** Closed-form edge lengths of the 11 tetrahedra of their Table 1 (cyclotomic fields),
   exact edge-length graphs, exact tilings for the 5 tiles, and the finite search (n < 42) and parity argument (Cor. 4.5) in Lean.
   Tool: exact algebra + Lean. Directly testable; no search by SAT needed.
3. **The 10 uncharacterized edge-length types (Bongiovanni et al. §7).** Within each type's necessary conditions (linear relations on
   dihedral angles from edge-length graphs), enumerate the rational candidates (now finite by KKPR) and test each by torus SAT
   (face-to-face, mirrors allowed). Tool: KKPR's list ∩ type conditions, exact congruence, torus SAT.
4. **Goldberg's families under Edmonds' hypotheses.** Which members of families 2 and 3 tile face-to-face (family 3 needs α = 2π/n at
   its b-edge for that), and which tile with direct copies only (non-face-to-face). Tool: exact construction + torus SAT. Hand-sized.
5. **Lean: Sommerville's prism lemma and Edmonds' face-to-face proper case.** Sommerville's 24 vertex orders (12 congruences, 12
   symmetries) leading to cases (1)–(5) is a finite check; the full face-to-face orientation-preserving classification is a larger
   formalisation. Tool: Lean (finite case analysis first).
6. **Cross-link to residual-goldberg gap 4** (Dehn invariant of each family as a function of the parameter): Hill/Goldberg family 1
   has Dehn invariant b⊗α + b⊗α + b⊗(π − 2α) + a⊗(π/3) + 2c⊗(π/2) = b⊗π + (rational multiples of π) = 0 for every α, consistent with
   its tiling for irrational α; the same one-line exact check for families 2 and 3, then a screen for any new candidate.

---

## 4. Methods table (what each author did, re-runnable form)

| Author | Method | Our exact counterpart |
|---|---|---|
| Boole Stott 1900 | cells round a first cell unfolded into its 3-space; parallel sections found cell by cell; plans coloured by cell kind; cardboard models | exact slices in ℚ(√5) (#63/#65 code), exact congruence of her plans |
| Boole Stott 1910 | expansion / contraction of a regular polytope's elements; nets derived from Andreini's 3D nets | exact Wythoff construction (#108), exact congruence |
| Schoute 1894–1913 | analytic coordinates of sections and projections | the same in ℚ(√5) |
| Sommerville 1923 | divide a triangular prism into three tetrahedra; test the 24 vertex orders for congruence | exact congruence; Lean |
| Goldberg 1974 | prism dissection + halving through a 2-fold axis | exact construction; torus SAT |
| Edmonds 2007 | completion of the face-to-face proper case | Lean (target) |
| Bongiovanni et al. 2019 | edge-length graphs; 2π/n search; numerical edge lengths | exact algebra; Lean |
| KKPR 2020 | classification of rational-angle vector configurations (computer algebra, roots of unity) | input list for torus SAT |
| Chentouf–Sun 2023 | divisibility criteria on edges around a tiling | exact screen before SAT |

---

## 5. Sources checked (5 Dec 2026)

**Reference library** (`kaleidohedra-references` on the library host; file search for stott, boole, sommerville, senechal, goldberg,
edmonds, baumgartner, brückner, reinhardt, rao, kelvin, weaire, heesch, bašić, andreini, kepler, engel, fedorov, schoute, coxeter,
kershner, grünbaum, mann, stereohedr, tetrahedr; text by `pdftotext`, pages by `pdftoppm`):
- Boole Stott 1900 (`history/`): READ, text §§1–17, plates I–V viewed.
- Kepler 1619 Harmonices Mundi (`history/`): READ pp. 52 and 61 (page images) and Book II OCR around them; Kepler 1611 Strena: image only.
- Grünbaum–Shephard 1980 (`cited/`): READ pp. 956–966 and references.
- Grünbaum 1994 Uniform tilings of 3-space (`cited/`): READ in full.
- Fedorov 1885 Ch. 13 English working translation: skimmed §§74–76.
- Wikipedia "Alicia Boole Stott" (`cited/`): READ.
- `plates/2026-12-03-polyhedra-plates/README.md`: READ.
- Not in the library: Sommerville 1923, Boole Stott 1910, Bongiovanni et al., KKPR, Chentouf–Sun, Edmonds, Senechal, Coxeter RP,
  Polo-Blanco, Schoute, Andreini, Brückner (full), Reinhardt, Kershner, Rao, Weaire–Phelan, Bašić.

**Free web sources opened (5 Dec 2026):** Sommerville 1923 (Cambridge Core PDF; issue record): READ. Boole Stott 1910 (KNAW PDF via
Internet Archive Wayback, PU00011492): READ §§1–2, §41 and contents page. Brückner 1900 (Internet Archive OCR): title page and Vorwort
READ. arXiv:1709.04139 READ §§1–5 + refs; arXiv:2011.14232 READ §1.2; arXiv:2312.01654 READ §1; arXiv abstracts 1708.00274, 1510.01186,
2610.24281, 2610.02579; arXiv:1912.06156 (The Geometry of H4 Polytopes) skimmed: about inscribed 24-cells, not sections. MacTutor
"Alicia Boole Stott": READ. math.stonybrook.edu pages by T. Phillips (The Princess of Polytopia) and on Hart's models: READ. Semantic
Scholar / Crossref records for Edmonds 2007 and Senechal 1981 (abstracts elided).
**Refused or restricted:** Springer PDF of Edmonds 2007 (HTML login page); AMS Feature Column and Notices (Chas 2019) (HTTP 403);
Groningen repository (browser check) for Polo-Blanco's thesis; Internet Archive Regular Polytopes (access-restricted).

**Web searches (5 Dec 2026), summaries only:** "Edmonds Sommerville's missing tetrahedra Discrete Comput Geom arXiv"; "Senechal 1981
Which tetrahedra fill space Mathematics Magazine Sommerville Hill Baumgartner pdf"; "which of the 59 sporadic rational tetrahedra tile
space ..."; "Chentouf Sun rational tetrahedra tile space 40 sporadic remaining 2024 OR 2025 OR 2026"; "Sommerville's missing tetrahedra
Edmonds abstract face-to-face proper"; "Schmitt 2016 dissertation Dirichlet stereohedra maximum number of facets 38"; "Weaire Phelan
1994 A counter-example to Kelvin's conjecture ..."; "Heesch number record highest known Bašić 6 2021 ..."; "Kepler Strena 1611 rhombic
dodecahedron fills space ..."; "Polo-Blanco thesis Theory and history of geometric models ..."; "Schoute Regelmässige Schnitte und
Projectionen des Hundertzwanzigzelles und Sechshundertzelles ..."; "Boole Stott sections 600-cell 120-cell reconstruction modern
paper ...". Wikipedia pages "Plesiohedron", "Stereohedron" (fetched; summaries).

**DICTO's work read for overlap:** papers #63, #65, #76 (abstracts, prior-art sections), #104, #108 (abstracts, all theorems),
Concordance concepts scutoid-tissue and balance-law; studies 2026-11-03-4d-sections, 2026-11-04-600cell-slices,
2026-12-04-torus-sat-batch (method), 2026-12-05-residual-goldberg (template).

---

## 6. LEADS
- Add to the library (free, legal): Sommerville 1923 (Cambridge PDF), Boole Stott 1910 (KNAW), Bongiovanni et al. 2019, KKPR 2020,
  Chentouf–Sun 2023 (both arXiv papers), Brückner 1900 (Internet Archive), Mann–McLoud-Mann–Von Derau 2015 and Rao 2017 (arXiv).
- Edmonds 2007 is marked open-access (bronze) by Semantic Scholar: fetch by hand from Springer; Senechal 1981: free route not found.
- Boole Stott gap 1 is the cheapest exact step: the #63/#65 exact cell-first slices already exist; read her §17 table and the vertex
  lists of diagrams I–VII from the page images (OCR is poor) and compare.
- Boole Stott 1910 Tables I–III: render the table pages and transcribe before any comparison (gap 2).
- Sommerville gap 1 pilot: pick the members of Chentouf–Sun's set A whose coordinates lie in ℚ(√2) or ℚ(√5) (rings the torus-SAT code
  has), list them with exact vertices, then plan the batch (job gate, pilot first).
- Sommerville gap 2: Bongiovanni et al.'s code is on GitHub (folder `2pi_over_n`); re-derive exactly rather than copy.
- Resolve the dates: Andreini 1905 vs 1907 (volume's title page); Sommerville's companion paper 1923 vs 1924; Engel 1980/1981 (Z.
  Kristallogr. 154).
- Read Coxeter, Regular Polytopes Ch. XIII and pp. 258–259 when a copy is at hand, before citing what it says about her sections.
- Record each settled gap in the Concordance, with the author's own numbering (Sommerville's cases (1)–(5), Goldberg's families,
  Chentouf–Sun's set A, Boole Stott's diagram numbers) as the cross-reference.

## Edmonds 2007 now READ (5 Dec; copy obtained by DICTO through institutional access, kept outside the library repository; library link entry)
A. L. Edmonds, Sommerville's missing tetrahedra, Discrete Comput. Geom. 37 (2007) 287-296. Abstract (p. 287): "Sommerville's 1923
classification of tetrahedra that can tile 3-space in a proper, face-to-face manner is completed, by showing that the case he failed to
consider cannot occur, although it does occur in non-proper and in non-face-to-face tilings." So, confirmed at the source: under proper
congruence (orientation-preserving) and face to face there are exactly four tetrahedral tilers up to similarity; Sommerville's case (xi)
(three edges p in a chain, three edges q in a chain) is the missing case. Tile-transitive tetrahedral tilings are enumerated in his ref. [4].
Effect on the gaps: the Sommerville pilot targets only the non-proper and/or non-face-to-face cases (mirror images allowed), and the
Chentouf-Sun open list.

## Schmitt 2016 dissertation now READ (search + Chapter 2 opening; copy from DICTO, kept outside the library repository; link entry)
M. W. Schmitt, On Space Groups and Dirichlet-Voronoi Stereohedra, FU Berlin 2016, doi:10.17169/refubium-14374 (advisor G. M. Ziegler).
Claim 2 (stereohedra) confirmed at the source (Ch. 2, p. 24): Grunbaum-Shephard problem (G), the least upper bound of facets of a convex
monohedral prototile, "is open for n >= 3"; in 3D the record is >= 38 facets (Engel 1981, four combinatorial types, "none of his
presentations are fully rigorous, but we were able to confirm his results"), Delone's bound 390, Tarasov's 378. The Wikipedia statement
that 38 is also an upper bound for Dirichlet stereohedra was NOT found in the passages read. A residual-gold case in the text itself:
Koch "lacked the necessary computing power to fully investigate the space group IT(214) = I4_1 32" and passed it to Engel, who found the 38.
Searched the full text for pentagonal pyramids, trapezoids, bipyramids, octahedral space-fillers and Goldberg: none (the thesis is about
Dirichlet-Voronoi cells of space groups), so it does not bear on the pentagonal pyramid or on the octahedron (a) of the trapezoid-pyramid study.
