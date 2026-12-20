# Prior-art search for "The Hägg Sum" (rule paper), 20 Dec 2026

Purpose: before release, find out whether anyone has already published (a) the shell counts (coordination sequences) of the
atoms of diamond-type or close-packed stackings as a function of the stacking word, for every stacking; (b) anything
equivalent to Theorem 2 (equal counts), Theorem 3 (which atomic Voronoi cells touch) or Theorem 4 (cell-contact counts).
This search extends the sources already in plan-rule-paper/hagg-background.md and Section 8 of the draft. It does not
repeat them, except where Sloane's work had to be read in full.

Method: web search, then each candidate opened at its abstract (publisher, arXiv, OpenAlex or Semantic Scholar metadata)
or full text. "Not seen" means it could not be opened, and nothing is claimed for it beyond its title.
Search started 20 Dec 2026, 16:18 by the clock.

## 1. Sloane's own work (read first and most carefully)

1. J. H. Conway, N. J. A. Sloane, Low-dimensional lattices VII: coordination sequences, Proc. R. Soc. Lond. A 453 (1997)
   2369–2389, doi:10.1098/rspa.1997.0126. Full text read (author's scan neilsloane.com/doc/Me220.pdf, OCR text).
   - §1 defines the Voronoi graph ("two vertices are joined if the corresponding Voronoi cells ... are adjacent") and says
     "Although we will not study it here".
   - §4 (Barlow packings, i.e. close-packed stackings of A2 layers) states Theorem 4.1 (10n²+2 ≤ S(n) ≤ ⌊21n²/2⌋+2; fcc
     least, hcp greatest). The proof: "The nth crystal ball with respect to an arbitrary point of L consists of a stack of
     2n+1 hexagons {H(a_i, b_i): −n ≤ i ≤ n}, for some choice of integers ..."; "At each stage, as we proceed from
     H(a_i, b_i) to H(a_{i+1}, b_{i+1}), ... just one of a_i and b_i drops by 1"; "The crystal ball for the FCC is obtained
     if we always reduce b (say), and that for the h.c.p. if we alternately reduce a and b"; then
     S(n) = fcc(n) + a_{−n}b_{−n} + a_n b_n (4.3) and G(n) = G_fcc(n) + Σ a_i b_i (4.4).
   - §5 (concluding remarks) asks for proofs for A*_d, D_d, sodalite and for coordination sequences of Voronoi graphs of
     A*_d, D*_d, E6, E7. Nothing on stackings.
   - Diamond, tetrahedral nets, polytypes, Hägg, Zhdanov, Jagodzinski, h/c: not mentioned anywhere in the text (diamond
     appears only in reference titles: O'Keeffe 1991; Sloane 1987 theta series).
   - How close to the Hägg sum rule: (4.3) is a count for every close-packed stacking, and it is the mechanism the paper
     borrows (already credited in Sections 2 and 7 of the draft). It differs from Theorem 1 in three ways. (i) It is for
     close-packed stackings (the 12-connected contact graph), not for the 4-connected tetrahedral network. (ii) a_i, b_i
     are not given as a function of the stacking word: they are "some choice of integers", with only the two extreme
     cases (fcc, hcp) named. The identification a_i − b_i = running Hägg sum to layer i, and the statement that the count
     depends only on |Σ signs|, are not written. (iii) There is no per-layer count with the vertical-bond/slanted-bond
     structure, no closed form in the Hägg sums, no equality criterion (Theorem 2), and no Voronoi-cell contact rule or
     count (Theorems 3, 4). Verdict: partly (close packing, implicit in the stacking); no for diamond-type.
2. R. W. Grosse-Kunstleve, G. O. Brunner, N. J. A. Sloane, Algebraic description of coordination sequences and exact
   topological densities for zeolites, Acta Cryst. A 52 (1996) 879–889, doi:10.1107/S0108767396007519. Abstract
   (OpenAlex) and the author page neilsloane.com/doc/ac96cs/ read: "Coordination sequences (CS) have been calculated for
   all approved zeolite topologies, all dense SiO2 polymorphs and 16 selected non-tetrahedral structures". Tridymite
   (topologically lonsdaleite) is one structure in the tables; polytypes, stackings, SiC: not mentioned. No.
3. C. Goodman-Strauss, N. J. A. Sloane, A coloring-book approach to finding coordination sequences, Acta Cryst. A 75 (2019)
   121–134, doi:10.1107/S2053273318014481, arXiv:1803.08530 (full text grepped). Two-dimensional tilings only; 3D
   structures are mentioned only as a use of coordination sequences ("especially useful when dealing with
   three-dimensional structures, as in (Grosse-Kunstleve, Brunner & Sloane, 1996)"). No stacking, diamond or close
   packing. No.
4. O'Keeffe–Sloane joint notes: none found (Sloane's publication list neilsloane.com/doc/pub.html and /doc/ refused the
   automated fetch, not seen; no such title turned up in searches or in OEIS references).
5. Conway, Sloane, What are all the best sphere packings in low dimensions?, Discrete Comput. Geom. 13 (1995) 383–403,
   doi:10.1007/BF02574051. Not seen (publisher refused). Known from Remark 4.2 of item 1 only: it shows "there are
   Barlow packings with G(2) = 55, 56 and 57" (single values, not a rule).
6. OEIS entries (fetched 20 Dec 2026, text format; every %C, %D, %H, %F line read):
   - A008253 (diamond): formulas a(2m) = 10m²+2, a(2m+1) = 10m²+10m+4 (Sloane); refs Conway–Sloane 1997, GKBS 1996, RCSR.
     No stacking content.
   - A008264 (tridymite, lonsdaleite, wurtzite): %D "Michael O'Keeffe, Topological and geometrical characterization of
     sites in silicon carbide polytypes, Chemistry of Materials 3 (2) (1991), 332-335. (Eq. (2) gives an empirical
     formula for a(n). - N. J. A. Sloane, Apr 07 2018)"; %F "a(4*m+k) = 42*m^2 + 21*k*m + [ 2, 4, 12, 25 ]" (Sloane);
     %C (J. Baker, 16 Nov 2026) on the 4H cubic atoms, empirical. Formulas are for this one net, not a function of stacking.
   - A005893 (sodalite, 2n²+2), A007899 (hcp, ⌊21n²/2⌋+2, refs Conway–Sloane 1997 and O'Keeffe 1995): no stacking rule.
   - Keyword searches "polytype(s)", "Barlow", "Zhdanov", "Jagodzinski", "silicon carbide", "SiC", "close-packed
     stacking", "Hagg"/"Hägg" (no results), "Ramsdell" (no results). Hits: the Barlow/polytype enumeration sequences
     (A011768, A011946–A011959, A114438; counting stackings, not shells; refs McLarnan 1981, Estevez-Rams et al. 2005);
     A400949 and A402231 (closed non-backtracking walks; credit Nagle 1966 and Thorpe 1972 for closed walks); A401221
     (Euclidean shells of hcp only); and the polytype coordination sequences A403005, A403066, A403291, A401417, A403317,
     A403318, all entered in Nov–Dec 2026 from DICTO's work, each with an empirical recurrence or g.f. for one polytype.
     No OEIS line gives a count as a function of the stacking word.
7. Papers citing Conway–Sloane 1997 (Semantic Scholar citation list, 92 citing records, all titles read). None extends §4
   to diamond-type or tetrahedral stackings. The ones nearest the topic, each opened at its abstract:
   - C. P. Herrero, R. Ramírez, Topological characterization of crystalline ice structures from coordination sequences,
     Phys. Chem. Chem. Phys. 15 (2013) 16676, doi:10.1039/C3CP52167B, arXiv:1307.4611 (full text grepped): ice Ih and
     Ic (lonsdaleite and diamond topologies) as two single structures, "Ices Ih and Ic are found to depart from the general
     trend"; the word "stacking" does not occur. No.
   - C. P. Herrero, Structural characterization of ice polymorphs from self-avoiding walks, Chem. Phys. (2014),
     doi:10.1016/j.chemphys.2014.05.015 (abstract): eight polymorphs, connective constants. No.
   - A. Shutov, A. Maleev, Coordination sequences and layer-by-layer growth of periodic structures, Z. Kristallogr. (2018),
     doi:10.1515/zkri-2018-2144 (abstract): a general method, worked on the 2-homogeneous kra graph. No.
   - A. Shutov, A. Maleev, Coordination sequences of 2-uniform graphs, Z. Kristallogr. 235 (2020), doi:10.1515/zkri-2020-0002
     (abstract): "Explicit formulas for coordination sequences of all 20 plane 2-uniform graphs are proved". Plane graphs. No.
   - Y. Nakamura, R. Sakamoto, T. Mase, J. Nakagawa, Coordination sequences of crystals are of quasi-polynomial type, Acta
     Cryst. A 77 (2021), doi:10.1107/S2053273320016769 (abstract): general periodic graphs; covers each periodic stacking
     separately (quasi-polynomial), with no dependence on the word. No.
   - V. G. Rau, A. A. Pugaev, T. F. Rau, Coordination sequences and coordination waves in matter, Crystallogr. Rep. 51 (2006)
     2–10, doi:10.1134/S1063774506010020 (abstract, OpenAlex): polycube partitions, "planar periodic partitions". No.
   - P. W. Kuchel, 92.81 10n²+2 revealed, Math. Gazette 92 (2008) 546–551, doi:10.1017/S0025557200183901: no abstract;
     first page is an image, not seen. (The title is the fcc count, the lower bound of Theorem 4.1.)

## 2. Other sources (coordination sequences, polytypes, Hägg notation)

| Source | What it states | Shells as a function of the stacking word, every stacking? |
|---|---|---|
| M. F. Thorpe, Random walks in polytype structures, J. Math. Phys. 13 (1972) 294–299, doi:10.1063/1.1665973 (abstract via OpenAlex) | "the total number of walks, starting and ending at the same point and having the same number of steps, is the same for all polytype structures in the fcc, hcp series and in the zincblende, wurtzite series and is independent of the starting point" | No (closed walks, which do not depend on the stacking; not shells). A statement for every stacking, of a different quantity. |
| A. E. Madison, Phys. Solid State 41 (1999) 160–163, doi:10.1134/1.1130748 (abstract, OpenAlex; already in Section 8) | "By expanding the Θ series in the Jacobi parameter, one obtains sequences of coordination numbers for crystallographically nonequivalent atomic sites in the main SiC polytypes" | No (Euclidean shells, main polytypes only). |
| M. O'Keeffe, N-dimensional diamond, sodalite and rare sphere packings, Acta Cryst. A 47 (1991) 748–753, doi:10.1107/S0108767391006633 (abstract, OpenAlex; listed "not seen" in Section 8) | "Simple analytic expressions are given for coordination sequences for diamonds, sodalites and the primitive hypercubic lattice"; lonsdaleite generalised to N dimensions | No (single nets). |
| M. O'Keeffe, Coordination sequences for lattices, Z. Kristallogr. 210 (1995) 905–908 (abstract, OpenAlex) | "It is conjectured that hexagonal closest packing is topologically the densest packing in three dimensions." | No. |
| M. O'Keeffe, Chem. Mater. 3 (1991) 332–335, doi:10.1021/cm00014a025 | No abstract in OpenAlex or Semantic Scholar; ACS refused the fetch. Pages 333–335 still not seen. Sloane's OEIS note says its Eq. (2) is an empirical formula for lonsdaleite. | Not seen beyond Section 8. |
| C. Cheng, R. J. Needs, V. Heine, Inter-layer interactions and the origin of SiC polytypes, J. Phys. C 21 (1988) 1049–1063, doi:10.1088/0022-3719/21/6/012 (abstract, OpenAlex) | "interaction energies J1 to J4 between SiC double layers"; "stabilise the phase (3) (in Zhdanov notation)" | No (energies of layer–layer spin couplings; no neighbour counts). |
| C. Cheng, V. Heine, R. J. Needs et al., Confirmation of an ANNNI-like model for polytypism in SiC, Europhys. Lett. 3 (1987), doi:10.1209/0295-5075/3/4/014 (abstract) | J1, J2 between SiC double layers | No. |
| G. D. Price, J. M. Yeomans, Acta Cryst. B 40 (1984) 448–454 (ANNNI and polytypism) | Abstract not opened (only bibliographic references found) | Not seen. |
| S. Limpijumnong, W. R. L. Lambrecht, Total energy differences between SiC polytypes revisited, arXiv:cond-mat/9709191 (opened) | "parallel spins represent a locally cubic stacking and antiparallel spins represent a locally hexagonal stacking"; J_n couple σ_iσ_{i+n} | No. |
| P. Bak, R. Bruinsma, PRL 49 (1982) 249 (devil's staircase) | Known only through a citing abstract (Phys. Rev. E 66, 041605): an Ising chain with long-range forces | Not seen. No counts expected. |
| Polytypism in the ground state structure of the Lennard-Jonesium, Phys. Chem. Chem. Phys. (2017), doi:10.1039/c7cp02923c, arXiv:1705.01751 (opened) | "As different polytypes have different numbers of neighbours in each shell" (no counts given); ANNNI appendix | No. |
| C. H. Loach, G. J. Ackland, Stacking characteristics of close packed materials, PRL 119 (2017) 205701, arXiv:1708.01460 (opened) | α_n = Σ δ_{i,i+n}/M, δ = 1 when layers i and i+n have the same ABC letter; enthalpy linear in α_n | No (layer coincidences, not neighbour shells). |
| R. Ganesh, A. K. Nasr, Correlations in randomly stacked solids, Phys. Rev. E 108 (2023) 035003, arXiv:2306.13569 (opened) | Uses the Hägg code: two layers match when "the net number of steps is a multiple of three" | No. The nearest Hägg-sum statement found: the layer letter is the running Hägg sum mod 3 (position, not counts). |
| P. M. Riechers, D. P. Varn, J. P. Crutchfield, Pairwise correlations in layered close-packed structures, arXiv:1407.7159 (abstract) | "analytical expressions for the pairwise correlation functions between the layers" | No. |
| E. Rodriguez-Horta, E. Estevez-Rams, R. Neder, R. Lora-Serrano, Close packed structure with finite range interaction, arXiv:1706.07852 (full text) | Ising next-nearest-neighbour model of stacking, computational mechanics | No. |
| E. Estevez-Rams, C. Azanza Ricardo, J. Martínez García, B. Aragón-Fernández, On the algebra of binary codes representing close-packed stacking sequences, Acta Cryst. A 61 (2005) 201–208, doi:10.1107/S0108767304034294 (abstract, OpenAlex) | "binary codes derived from the Hagg symbol are used to study close-packed polytypes ... The number of non-equivalent polytypes of a given length are calculated" | No (counts polytypes, not shells). |
| R. Ramakrishnan, S. Jain, Band gaps of long-period polytypes ..., arXiv:2306.17756 (full text grepped) | Ising-type additivity model in Hägg notation for band gaps | No. |
| A. Robles-Navarro, S. Cooper, A. Travesset, P. Schwerdtfeger, Barlow packings all have maximum packing fraction ..., arXiv:2611.07197 (4 Nov 2026; opened) | Lattice sums in Bessel expansions; fcc stacking fraction; "The kissing number ... for a Barlow packing is κ=12" | No. |
| The theory of Barlow packings: basic properties and cohesive energies from exact lattice summations within the sticky hard-sphere model, J. Chem. Phys. 162 (2025) 014105 | Publisher page and repository copy did not load | Not seen. |
| ToposPro / TOPOS (Blatov), IUCr Computing Commission Newsletter 7 | Page refused (bot check). Search listing only: a data set "on topologies of polytypic close packings, SiC, NiAs ... up to 12-layered". This would be computed tables per polytype | Not seen. |
| Ramsdell 1947; Patterson & Kasper (Int. Tables 1959); Verma & Krishna 1966; O'Keeffe & Hyde, Crystal Structures I (1996) | Not found online | Not seen. |
| J. F. Kelly, P. Barnes, G. R. Fisher, Radiat. Phys. Chem. 45 (1995) 509–522 (opened) | Which polytypes lie next to each other in SiC crystals ("polytype nearest neighbour relationships") | No (not atomic neighbours). |

## 3. Theorems 2, 3, 4

- Theorem 2 (equal counts if and only if equal |w_k|, |v_k|): no statement found. The nearest are O'Keeffe's 1991 site
  classification (already in Section 8; local h/c environment) and the per-polytype equalities in OEIS comments (A403317:
  the middle cubic atoms of 8H "agrees with A403005 for n <= 200", empirical, from DICTO's own work).
- Theorem 3 (atomic Voronoi cells that touch, every stacking): no statement found. Conway–Sloane 1997 §1 defines the
  Voronoi graph and §5 asks for its coordination sequences for lattices only ("Although we will not study it here").
- Theorem 4 (cell-contact counts with the 3σ law): no statement found.

## 4. How close is the nearest statement

The nearest prior statement is Conway–Sloane 1997, eq. (4.3), for close-packed stackings, which the paper already
credits as its mechanism. It gives every Barlow packing's count as fcc(n) + a_{−n}b_{−n} + a_n b_n with hexagon sides
(a_i, b_i), but it does not tie (a_i, b_i) to the stacking word (only fcc and hcp are named). It does not treat the
tetrahedral network, and it has no equality criterion and no cell-contact results. For the diamond-type stackings the
only general formulas are Ryu Keonwoo's (GitHub, 18 Dec 2026) and Gunuganti's 6H note (Zenodo, 14 Dec 2026), both
already in the draft as independent work.

VERDICT: no prior statement found
