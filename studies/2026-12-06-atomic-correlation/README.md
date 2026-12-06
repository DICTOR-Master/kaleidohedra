# Real atomic structures and the DICTO Heptahedra: a literature comparison (6 December 2026)

For DICTO, not for publication. Known: the DICTO Heptahedra (#126) build the networks of the icosahedral carbon cages in
their skins, one heptahedron per cage corner (#126, Theorem 8); the Penta-die (DICTO's name; 72 pentagons, 110 corners,
30 of them four-valent on the two-fold axes) splits into 360 heptahedra (study 2026-12-05-penta-die-heptahedra) and lies
exactly halfway between the two hands of GP(2,1) (study 2026-12-06-penta-die-goldberg-morph). New here: a check of the
literature for real structures (molecules, clusters, alloys; virus capsids labelled separately) that match these
constructions. Question answered: what correlates with real structures, what does not, and what is unknown. Literature
search, reading and drafting with Claude (Anthropic).

> **Status box.** Every claim below is from a source that was opened (full text, or the abstract where so marked), with
> the exact place. Sources that were searched for but could not be opened are listed separately and are not used as
> evidence. One exact count check was run on the compute host (`scripts/count_check.py`, `logs/count_check.log`, ends
> `FINAL ok`). Statements marked **derived here** follow from counts already proved in the DICTO studies named; they are
> not literature claims. No paper changed.

## The constructions compared (from the DICTO sources)

- #126 Theorem 8 (paper #126, Version 4): the network of skin d of the dodecahedron build is that of GP(d + 1, d + 1):
  C60, C240, C540, C960, …; of the icosahedron build, GP(d + 1, 0): C20, C80, C180, C320, …; for every class (h, k) a set
  of heptahedra has body network GP(h, k), the chiral C140, C260, C380 included. Skin d has 60(d + 1)² pieces
  (dodecahedron) or 20(d + 1)² (icosahedron). The shells (without the window pieces) of the dodecahedron build have
  60, 180, 360, 600, … = 60 × (1, 3, 6, 10, …) pieces. #126 already credits OEIS A063497: the running totals 60, 300,
  840, 1800 of the filled dodecahedron build equal the numbers of atoms in the first 1 to 4 shells of the type I
  hyperfullerene (the icosahedral carbon onion C60, C240, C540, …), citing T. P. Martin, Phys. Rep. 273 (1996) 199–241.
- Penta-die: 12 regular and 60 irregular pentagons; 80 three-valent and 30 four-valent corners, the 30 on the 15 two-fold
  axes, two on each; Ih. 360 heptahedra; shells 360 × (1, 3, 6, 10). Splitting the 30 four-valent corners in one of the
  only two consistent ways gives GP(2,1) or its mirror image GP(1,2) (the C140 (I) cage graph); contracting the 30 edges
  centred on the two-fold axes of either hand gives back the Penta-die's map. Map = Hart's quinto-dodecahedron qD.

## 1. Which of the cages exist as real molecules?

| cage | status found in the sources opened | source |
|---|---|---|
| C20 (Ih map; GP(1,0)) | Made in the gas phase as the cage isomer and characterised by anion photoelectron spectroscopy, from dodecahedrane (C20H20) via bromination and gas-phase debromination; the bowl isomer was made the same way. Not isolated in bulk in any source opened. Schwerdtfeger et al.: the real cage is "slightly deformed due to Jahn-Teller distortion". | [P00] abstract; [S15] |
| C60 (Ih; GP(1,1)) | Isolated and characterised: found by mass spectrometry in 1985 (Kroto et al.), made in quantity by Krätschmer et al. | [S15] Introduction; [W-F] |
| C80 (Ih; GP(2,0)) | Empty C80-Ih: not reported as isolated in the sources opened; Schwerdtfeger et al.: "the most stable fullerene is not the high symmetry C80-Ih isomer". Endohedral: Sc3N@C80 made in an arc reactor; the Nature abstract says the Sc3N unit is encapsulated in a "highly symmetric, icosahedral C80 cage". | [S15]; [St99] abstract |
| C140 (I; GP(2,1), chiral) | No isolated or characterised C140-I molecule in any source opened. Heinl et al. (2015): "the most stable isomer of C140 fullerene was calculated to be icosahedral I-C140" (citing Terrones & Terrones 2003; Cai et al. 2005; Xu et al. 2006) and "the structural motif of the I-C140 fullerene has not yet been proven experimentally". They report a real cluster whose outer scaffold "shows topological analogy" to I-C140: [{CpBIGFe(η5:2:1:1:1:1:1-P5)}12Cu70Br83], outer shell of 12 cyclo-P5 rings and 60 six-membered P2Cu3Br rings (170 scaffold positions, P60Cu60Br50), with 30 out-of-plane Br bridging "the 30 Cu–Cu edges of the outer framework"; icosahedral symmetry "violated by small distortions"; crystals monoclinic C2/c. The paper does not say which atoms play the 140 positions, does not discuss chirality, and does not say where the 30 bridged edges lie. Caution: in the experimental literature "C140" often names the C70 dimer (two C70 cages joined by two bonds), e.g. the single-molecule transistor of Pasupathy et al. 2005; that molecule is not the I cage. | [H15]; [Pa05] |
| C240 (Ih; GP(2,2)) | Computed: geometry optimised by analytic DFT among "the most stable" icosahedral C240, C540, C960, C1500, C2160 (Dunlap & Zope). Not isolated as a molecule in any source opened. As a shell of carbon onions (C60@C240@C540…), "well-known experimentally (Ugarte, 1995)" per Dechant et al.; Schwerdtfeger et al.: "C60 fits nicely into C240, and C240 just into C540" (after Bates & Scuseria 1998) and C60@C240 formation is exothermic in their analysis. The onion identification is a model of the observed onion-like particles, not an isolated C240 molecule. | [DZ06]; [D14] §3; [S15] |
| C540 (Ih; GP(3,3)) | Computed (Dunlap & Zope). As above for onions. | [DZ06]; [D14]; [S15] |
| C260 (I; GP(3,1), chiral) | Nothing found. Schwerdtfeger et al. mention only a different object, a "C260-I[5, 7] fulleroid derived from C140-I" (with heptagons, a figure caption). | [S15] Fig. 25 caption |

Further, from the opened sources: Schwerdtfeger et al.: "every fullerene of Ih or I symmetry is a Goldberg-Coxeter
transform of C20" and these occur exactly when N = 20(k² + kl + l²); Goldberg's construction "was discovered
independently, and applied to the shapes of vira, by Caspar and Klug". Dechant et al. note that carbon onions starting
at C120 and C140 "are known, but are in fact chiral (Terrones et al., 2002)". Schwerdtfeger et al.: "Au72-I is the dual
of C140-I" (golden fullerenes; the cited paper, Karttunen et al. 2008, is titled "Icosahedral Au72: a predicted chiral
and spherically aromatic golden fullerene"; not opened).

**Answer.** Real, isolated: C60. Made in the gas phase and characterised: C20 (cage). Real only as an endohedral cage:
C80-Ih (Sc3N@C80). Computed only: C240, C540 (and their role as onion shells is a model of observed particles). C140-I:
computed as the most stable C140 isomer (per Heinl et al.), never shown experimentally as carbon; its topology is
realised by one real P/Cu/Br cluster (distorted). C260-I: nothing found.

## 2. Is there a real structure with the Penta-die's pattern?

**Atoms and clusters: none found.** No source opened describes a molecule, cluster, clathrate cage or alloy cluster with
72 pentagonal faces and 30 four-valent corners. In the sources opened, real cage-type atom polyhedra are three-valent
with pentagons and hexagons (fullerenes, [S15]) or are coordination shells (Tsai, Bergman: question 3). Frank–Kasper
structures are tilings by tetrahedra whose vertex figures have 20, 24, 26 or 28 faces [DDD10, abstract]; none of these is
the Penta-die. **Derived here:** the Penta-die's dual has 72 corners, 180 edges and 110 faces (80 triangles + 30
quadrilaterals); the golden fullerene Au72-I, the dual of C140-I [S15], is a triangulation with 72 corners and 140
triangles; adding one diagonal to each of the Penta-die dual's 30 quadrilaterals gives that triangulation for one choice
of diagonals (this is the dual statement of the morph study's splitting). Au72-I itself is a prediction, not an
observation, in the sources seen.

**Virus capsids (not atoms; a structural correlation, clearly labelled).** This is the closest real match found.
- Polyomavirus and papillomavirus (Papovaviridae) capsids are built only of pentamers. ViralZone (T=7 icosahedral
  capsid protein): "composed solely of pentameric capsomeres for a total of 360 capsid proteins … their icosahedral
  structure is that of a T=7 capsid in which pentamers occupy hexavalent positions". Salunke, Caspar & Garcea (1989,
  abstract): "the 72-capsomere icosahedral virus capsid". Keef, Taormina & Twarock (2005, §2): "360 protein subunits
  organised in 72 pentamers"; "the pentamers located at the twelve global five-fold axes of the tiling are surrounded by
  five kite tiles, and the sixty other pentamers are surrounded by three rhomb tiles and two kite tiles each" (§5); the
  bonds include strict dimer bonds "along the global 2-fold axes", and the assembly formula counts them 30 times
  (180a + 60b + 30c, §5.2). Caspar–Klug count: 12 pentamers and 10(T − 1) hexamers [TL19], i.e. 72 capsomers at T = 7.
- Penta-die: 72 faces, all pentagons, 12 on the five-fold axes and 60 in one other orbit, with 30 distinguished corners
  on the two-fold axes. The counts 72 = 12 + 60, "all five-sided", and "30 special sites on the two-fold axes" agree
  with SV40/polyoma. **Not established:** that the Penta-die's faces and corners correspond one to one with the
  pentamers and bonds of the capsid. The tiling's tile counts are not stated in the sources, and the capsid's contact
  pattern (kites and rhombs) is not the Penta-die's corner pattern; no source makes the comparison.
- Hand. Keef et al. (glossary): "SV40 corresponds to h = 2, k = 1, hence T = 7 dextro (d) [the case h = 1, k = 2 yields
  T = 7 laevo (l)]". The ideal T = 7d rhomb-and-kite tiling "does not have a centre of inversion" (ElSawy et al. 2008,
  §2), but from the 1SVA structure ElSawy et al. "argue that the small deviations in Table 3 are consistent with the
  assumption that the viral capsid has an approximate centre of inversion" (per-chain deviations 0.70 to 7.64 Å at
  3.1 Å resolution, §3). So the real all-pentamer T = 7 capsid is formally of one hand but nearly centrosymmetric; the
  Penta-die is the exactly centrosymmetric (Ih) all-pentagon form between the two hands. This is a correlation of
  pattern only; no source connects the two. The morph study's hand convention (left turn seen from outside) was not
  matched to the Caspar–Klug d/l convention; which hand is "d" for GP(2,1) as built there is not settled here.

## 3. Icosahedral atomic clusters with shells: do the counts match?

- Mackay: points on the surface of the icosahedron (or cuboctahedron) a(n) = 10n² + 2: 12, 42, 92, 162, … (OEIS A005901;
  the entry itself does not name Mackay; it links Teo & Sloane 1985, "Magic numbers in polygonal and polyhedral
  clusters", not opened). Totals 1, 13, 55, 147, 309, 561.
- Heptahedra: shells 60 T(n) (dodecahedron), 360 T(n) (Penta-die); filled skins 60m², 20m².
- **Exact (derived here; checked to n < 2000 in `logs/count_check.log`, proved for all n):** no heptahedra count equals a
  Mackay count. Every heptahedra count and running total is a multiple of 20; 10n² + 2 ≡ 2 or 12 (mod 20); the Mackay
  totals are odd (1 plus even numbers). So the counts never match, per shell or in total, either way.
- **Exact relation that does hold (derived here):** Mackay shell n has 10n² + 2 sites, which is the number of corners of
  the class-(n, 0) geodesic triangulation of the icosahedron (V = 10n² + 2, E = 30n², F = 20n²); #126 Theorem 8 puts one
  heptahedron on each of its 20n² triangles in skin n − 1 of the icosahedron build. Counts of corners and of triangles
  of one triangulation: a duality, not an equality. That the Mackay shell's sites sit at those corners as a lattice is
  the standard picture but was not read in a primary source here (Mackay 1962 not opened).
- Carbon onions: the dodecahedron build's filled-skin sequence 60, 240, 540, 960 = 60m² is the onion C60, C240, C540,
  C960, …, "n = 60z²" (Dechant et al. 2014, §3), and #126 already credits A063497 for the totals. Dechant et al. describe
  the icosahedron-build sequence C80, C180, C320 (n = 80, 180, 320 is 20m² for m = 2, 3, 4) as "the well-known carbon
  onion C80 − C180 − C320 − …", within their affine-extension framework. Real carbon onions exist (Ugarte; [S15] refs
  271–278); their identification with these exact icosahedral cages is a model.
- Tsai cluster (Au–Ge–Yb 1/1 approximant, Deguchi et al. 2015): disordered tetrahedron (4) at the centre, dodecahedron,
  icosahedron, icosidodecahedron, inside a triacontahedral cage. Fujita et al. 2013: pseudo-Mackay cluster (centre,
  dodecahedron 20, icosahedron 12 + icosidodecahedron 30) and Bergman-type cluster (centre, icosahedron 12, dodecahedron
  20). Nakayama et al. 2018: the Bergman cluster of the Zn–Mg–Al T phase has six shells, "the icosahedron, dodecahedron,
  icosahedron, truncated icosahedron, dodecahedron, and icosahedron".
- **Correlation found:** the vertex sets of the dodecahedron (20) and truncated icosahedron (60) shells of real Bergman
  and Tsai clusters are those of the C20 and C60 cages, i.e. of the icosahedron build's body network and the
  dodecahedron build's body network. These are atom positions, not bonded cages, and the sequences do not continue to
  C80/C240; no growth law matches the heptahedra shells.

## 4. Is "one heptahedron per cage corner" a known model?

- Duality: the dual of a fullerene is "a triangulation with 12 vertices of degree 5 and the remaining of degree 6"
  [S15]; Theorem 8 is stated as the network of skin d being the dual of the subdivided triangulation, and #126 credits
  Goldberg, Caspar–Klug, Coxeter and (for chamfer and leapfrog as Goldberg–Coxeter operations) Dutour Sikirić and Deza.
  So "one cage corner per triangle" is the classical duality; the leapfrog is the case k = l = 1 of the Goldberg–Coxeter
  transform [S15]. Credit stays as in #126.
- Space-filling cells per atom: no source found that assigns a space-filling solid cell (cone, Voronoi or other) to each
  atom of a fullerene cage. Frank–Kasper structures assign tetrahedral tilings with fixed vertex figures [DDD10], a
  different relation (there the coordination polyhedra are the units; the Voronoi reading was seen only in a talk title,
  not opened). The tetrahedron build's body is the Voronoi cell of diamond (#126 study, 1 Dec), the one Voronoi
  correspondence in the DICTO work; it is not a per-cage-atom statement.
- Answer: the combinatorial part (cage = dual of the triangulation, one atom per triangle) is classical and credited;
  the solid realisation, a gap-free build with one space-filling heptahedron per atom, was not found in any source
  checked (as #126 reported on 3 December; unchanged).

## 5. The two hands of T = 7 and a four-valent midpoint

- No source found on a transition between laevo and dextro T = 7 capsids, or between the two hands of a chiral
  icosahedral fullerene, through four-valent intermediates. ViralZone: T = 7 capsids "are skewed and are therefore
  referred to as either right-handed (dextro) or left-handed (laevo)". No source opened reports one capsid protein
  forming both hands.
- Stone–Wales: rotating one bond by 90° turns four hexagons into "two five-membered rings and two seven-membered rings"
  (Wikipedia, Stone–Wales defect; Stone & Wales 1986 not opened). Schwerdtfeger et al.: the Stone–Wales transformation
  is "the most prominent example for formal isomerizations", can be "generalized by allowing a variable distance between
  the two pentagons", a concerted mechanism is "Woodward-Hoffmann forbidden in the electronic ground state", and a
  Stone–Wales step in C540-D2h "costs 260 kcal/mol"; the Goldberg–Coxeter transform "can introduce, reverse, or remove
  chirality".
- **Derived here (combinatorial, from the morph study):** shrinking one bond to a four-valent point and re-opening it
  across is the Stone–Wales bond rotation seen on the map: the two faces that shared the bond lose a side and the two at
  its ends gain one. In GP(2,1) the 30 two-fold edges each lie between hexagons with hexagons at their ends, so one such
  flip alone would give two pentagons and two heptagons (a Stone–Wales-type defect of four hexagons); all 30 at once,
  through the Penta-die, give GP(1,2), the mirror image, with only pentagons and hexagons. No source states this
  concerted, symmetric path; the morph study's earlier search also found none.
- Wikipedia's Goldberg polyhedron page (whirl operator): "the whirl operator, w, generates GP(2,1)"; reversing chiral
  directions changes the result; it does not describe a degenerate midpoint.

## Summary

- **Correlates (real):** C60 (isolated), C20 (gas-phase cage), C80-Ih (as Sc3N@C80) are real cages whose networks the
  heptahedra skins and bodies carry. The C60-C240-C540 onion sequence of the dodecahedron skins is the nested-onion model
  of real carbon onions (credited already in #126). Real Bergman/Tsai alloy clusters have dodecahedral (20) and
  truncated-icosahedral (60) atom shells, the vertex sets of C20 and C60. A real P/Cu/Br cluster has the topology of
  I-C140, the chiral cage between whose hands the Penta-die lies.
- **Strongest correlation found (not atoms):** the all-pentamer T = 7 capsids of polyoma and papilloma viruses: 72
  five-fold units, 12 on the five-fold axes and 60 others, 30 strict-dimer contacts on the two-fold axes, formally T = 7d
  but argued to be nearly centrosymmetric (SV40). The Penta-die has 72 pentagons split 12 + 60, 30 four-valent corners on
  the two-fold axes, and is the exactly centrosymmetric form between the T = 7 hands. Pattern agreement only; no
  one-to-one correspondence shown, and no source links them.
- **Does not correlate:** Mackay shell counts (10n² + 2, totals 13, 55, 147, …) never equal any heptahedra count (exact,
  mod 20 and parity). No atomic structure with the Penta-die's 72-pentagon, 30-four-valent pattern was found.
- **Unknown:** whether C140-I (or C260-I) carbon exists; whether any real cluster realises the Penta-die's pattern; any
  physical path between the two T = 7 hands; any prior statement of one space-filling solid cell per cage atom.

## Sources opened (citations; what each gave)

- [S15] P. Schwerdtfeger, L. N. Wirz, J. Avery, The topology of fullerenes, WIREs Comput. Mol. Sci. 5 (2015) 96–145,
  doi:10.1002/wcms.1207, open access PMC4313690 (CC BY-NC-ND). Read through all parts: Goldberg–Coxeter and icosahedral
  fullerenes, dual triangulation, leapfrog, Stone–Wales, C20 Jahn–Teller, C80-Ih not most stable, Au72-I dual of
  C140-I, onions, Caspar–Klug remark; bibliography entries 271–278, 303, 346–348.
- [H15] S. Heinl, E. Peresypkina, J. Sutter, M. Scheer, Giant spherical cluster with I-C140 fullerene topology, Angew.
  Chem. Int. Ed. 54 (2015) 13431–13435, doi:10.1002/anie.201505516, PMC4691335. C140-I status and the real cluster.
- [P00] H. Prinzbach, A. Weiler, P. Landenberger, F. Wahl, J. Wörth, L. T. Scott, M. Gelmont, D. Olevano,
  B. v. Issendorff, Gas-phase production and photoelectron spectroscopy of the smallest fullerene, C20, Nature 407 (2000)
  60–63, doi:10.1038/35024037. Abstract only (RePEc record).
- [St99] S. Stevenson, G. Rice, T. Glass, K. Harich, F. Cromer, M. R. Jordan, J. Craft, E. Hadju, R. Bible,
  M. M. Olmstead, K. Maitra, A. J. Fisher, A. L. Balch, H. C. Dorn, Small-bandgap endohedral metallofullerenes in high
  yield and purity, Nature 401 (1999) 55–57, doi:10.1038/43415. Abstract only (RePEc record).
- [DZ06] B. I. Dunlap, R. R. Zope, Efficient quantum-chemical geometry optimization and the structure of large
  icosahedral fullerenes, Chem. Phys. Lett. 422 (2006) 451, arXiv:cond-mat/0603225. Computed C240 … C2160.
- [D14] P.-P. Dechant, J. Wardman, T. Keef, R. Twarock, Viruses and fullerenes: symmetry as a common thread?, Acta
  Cryst. A70 (2014) 162–167, arXiv:1402.4393 (library copy). Onions C60-C240-C540 (n = 60z²), C80-C180-C320, chiral
  onions from C120/C140 (citing Terrones et al. 2002), Kustov's allowed n = 60z, 60z + 20.
- [Pa05] A. N. Pasupathy, J. Park, C. Chang, A. V. Soldatov, S. Lebedkin, R. C. Bialczak, J. E. Grose, L. A. K. Donev,
  J. P. Sethna, D. C. Ralph, P. L. McEuen, Vibration-assisted electron tunneling in C140 transistors, Nano Lett. 5
  (2005) 203–207 (author-page copy). "C140" = two C70 balls joined by two bonds.
- [W-F] Wikipedia, Fullerene (library copy saved 2026-10-11). Pointer only (history of C60; isomer table).
- [KTT05] T. Keef, A. Taormina, R. Twarock, Assembly models for Papovaviridae based on tiling theory, arXiv:q-bio/0508031
  (2005). 72 pentamers, kites and rhombs, bond types a, b, c, T = 7d glossary.
- [E08] K. M. ElSawy, A. Taormina, R. Twarock, L. Vaughan, Dynamical implications of viral tiling theory, J. Theor. Biol.
  252 (2008) 357–369, doi:10.1016/j.jtbi.2008.02.003, arXiv:0711.0541. Ideal T = 7d tiling without inversion centre;
  SV40 approximately centrosymmetric (Table 3).
- [TL19] R. Twarock, A. Luque, Structural puzzles in virology solved with an overarching icosahedral design principle,
  Nat. Commun. 10 (2019) 4414, doi:10.1038/s41467-019-12367-3 (library copy). 12 pentamers and 10(T − 1) hexamers;
  Polyoma/Papilloma tilings cited (refs 45, 50, 51).
- [SCG89] D. M. Salunke, D. L. D. Caspar, R. L. Garcea, Polymorphism in the assembly of polyomavirus capsid protein VP1,
  Biophys. J. 56 (1989) 887–900, doi:10.1016/S0006-3495(89)82735-3, PMC1280588. Abstract: 72-capsomere capsid.
- [VZ] ViralZone (SIB), T=7 icosahedral capsid protein, viralzone.expasy.org/804 (read 6 Dec 2026). Pentamers at
  hexavalent positions; dextro/laevo; cites Caspar & Klug 1962.
- [De15] K. Deguchi et al., Crystal structure of superconducting 1/1 cubic Au-Ge-Yb approximant with Tsai-type cluster,
  J. Phys. Soc. Jpn. (2015), arXiv:1501.01722 (library copy). Tsai cluster shells.
- [F13] N. Fujita, H. Takano, A. Yamamoto, A.-P. Tsai, Cluster packing geometry for Al-based F-type icosahedral alloys,
  Acta Cryst. A69 (2013) 322, arXiv:1301.6823 (library copy). Pseudo-Mackay and Bergman-type cluster shells.
- [N18] K. Nakayama, M. Nakagawa, Y. Koyama, Possible nucleus of the Bergman cluster in the Zn-Mg-Y alloy system, Philos.
  Mag. 98 (2018) 219, doi:10.1080/14786435.2017.1400703, arXiv:1710.02941. Six Bergman shells incl. truncated
  icosahedron.
- [A005901], [A063497] OEIS (read 6 Dec 2026). 10n² + 2; type I hyperfullerene totals (Martin 1996, eq. 14).
- [W-SW] Wikipedia, Stone–Wales defect (read 6 Dec 2026). Definition; cites A. J. Stone, D. J. Wales, Chem. Phys. Lett.
  128 (1986) 501–503.
- [W-GP] Wikipedia, Goldberg polyhedron (library copy saved 2026-10-11). Whirl operator generates GP(2,1).
- [DDD10] M. Dutour Sikirić, O. Delgado-Friedrichs, M. Deza, Space fullerenes: a computer search for new Frank-Kasper
  structures, Acta Cryst. A (2010), doi:10.1107/S0108767310022932. Abstract only (ANU repository record).
- DICTO sources: #126 The DICTO Heptahedra (Version 4, HTML); studies 2026-11-30-heptahedron-spacefiller,
  2026-12-05-penta-die-heptahedra, 2026-12-06-penta-die-goldberg-morph (READMEs); working overview
  2026-12-06-platonic-to-penta-die.

Opened, nothing relevant: Wikipedia Endohedral fullerene (no cage symmetry for Sc3N@C80; C140, C540 absent);
H. Terrones, M. Terrones, Curved nanostructured materials, New J. Phys. 5 (2003) 126 (abstract: no C140); A. S.
Baltenkov, arXiv:1812.07878 (C20 coordinates only); Kramer 2011 and Kleman 2013 (library copies; no cluster shell
counts).

Searched for, not opened (not used as evidence): P. W. Fowler, D. E. Manolopoulos, An Atlas of Fullerenes (not free);
A. L. Mackay, Acta Cryst. 15 (1962) 916 (not opened); T. P. Martin, Shells of atoms, Phys. Rep. 273 (1996) (not free);
I. Rayment et al., Polyoma virus capsid structure at 22.5 Å, Nature 295 (1982) 110–115 (paywall); R. C. Liddington et
al. 1991 (not opened); D. L. D. Caspar, A. Klug 1962 (not opened); Nature 323 (1986) 703, doi:10.1038/323703a0 (paywall;
a search summary says it predicts C80 and C140 open shell: unverified); A. J. Karttunen et al., Chem. Commun. (2008)
465–467 (publisher refused); W. Cai et al., J. Chem. Phys. 122 (2005) 184318 and L. Xu et al., J. Phys. Chem. A 110
(2006) 9247–9253 (not free); Noël et al., giant icosahedral fullerenes to C6000 (publisher refused); B. K. Teo,
N. J. A. Sloane 1985 (not opened); Heggie et al., Phil. Trans. R. Soc. A (2016) on Stone–Wales (not opened); two PMC
articles behind a browser check (PMC1564238 on Bergman clusters, PMC4142696 on T = 7 hands).

Sources opened and used: 21 outside works (plus the DICTO sources); opened with nothing relevant: 5; searched for but
not opened: 15.

## Files

- `scripts/count_check.py`: Mackay counts against the heptahedra counts; Euler for the (n, 0) triangulations; ends
  `FINAL ok`. Run on the compute host; output in `logs/count_check.log`.

## Bond lengths of the dodecahedron's C60 skin (6 Dec; DICTO: are the hexagons irregular, as the heptahedra are to form pentagons?)
Atoms placed at each of the 60 dodecahedron heptahedra (vertex average, or the centre of its hexagon face: both give the same ratio).
Bonds: the 60 pentagon sides (between pieces of one face, the 6-5 bonds) and the 30 bonds across the dodecahedron's edges (between
pieces of two faces, the 6-6 bonds). Each set has a single length (symmetry). Ratio 6-5 / 6-6 = 1.3820 = 3 - phi (= 1 + 1/phi^2) for
both choices (double precision; exact form recognised numerically to 1e-4, not proved). Pentagons are regular (five-fold symmetry);
hexagons alternate long and short sides. Real C60: the 6-5 bonds are also the longer ones (about 1.45 against 1.39 Angstrom, ratio
about 1.04): the same direction, far smaller difference.

## Copying the atomic dimensions: the pentakis dodecahedron build (6 Dec; DICTO: "how would the heptahedra be if they copied the atomic dimensions")
The dodecahedron build's ratio 3 - phi cannot be tuned (the third-cut is fixed by #126). Instead build from the pentakis dodecahedron
(the triangle-faced Catalan family #126 already covers: one heptahedron per face, every tetrahedron fills space), with its pyramid apex
at distance a from the centre (a = inradius of the dodecahedron: flat = the dodecahedron itself, ratio 1.3818, matching the build above).
Atoms at the 60 heptahedra (hexagon-face centre or vertex average: same values). Ratio 6-5 / 6-6 falls steadily with a:
equal bonds (ratio 1) at a / inradius = 1.381966 (= 3 - phi to the printed digits; not proved); real C60 (1.45 / 1.39 = 1.0432) at
a / inradius = 1.324781. One kind of heptahedron, 60 pieces, one per carbon position, and it fills space at every a.
Double precision, root by bisection.

UPDATE (6 Dec, study 2026-12-06-c60-proportioned-heptahedra): now EXACT, with proof. Atoms at hexagon centres = centroids of the outer
triangles; the 6-5 bond is (v_i - v_{i+2})/3, independent of the apex; the 6-6 bond is t (c_f - c_g)/3. Hence ratio 6-5/6-6 =
(3 - phi)/t, t = apex / inradius (the "1.3818" and "not proved" above are superseded: flat t = 1 gives exactly 3 - phi = 1.381966...).
Equal bonds exactly at t = 3 - phi, where the pentakis dodecahedron IS the rhombic triacontahedron (adjacent triangles coplanar);
real C60 at t = (3 - phi) 139/145 = 139/58 - (139/290) sqrt 5.
