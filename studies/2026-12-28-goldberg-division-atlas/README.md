# The Goldberg Concordance (DICTO's name, 28 Dec 2026), with the division atlas

DICTO 28 Dec 2026: Goldberg's constructions do not exist in isolation: he worked only from paper models he already had (cutting,
joining, trimming), so all his papers are one connected study; what is solved should settle what is open, connections make the proofs,
and "if all divisions of parent solids are known there is probably little else to find". A new final paper on Goldberg will connect
his constructions and proofs across all his papers, built from a concordance of Goldberg that we also use to work through his papers.

- goldberg-concordance.json (scripts/concordance.py): one record per symbol: part, construction, parent and fraction, printed row,
  Lean space-filling theorem (by name), siblings (same parent). First version: 194 symbols, 76 with a parsed parent, 110 printed rows,
  109 Lean theorems by name. To fill: Parts II-III parents, the 1979 paper (13+ faces), drawing-fit status, the parent records'
  own links (e.g. "rectangular cell 12-II" -> 12-II).
- scripts/atlas.py, run_atlas.sh (job atlas001): every division of each parent known to Part V's exact engine (halves, quarters,
  sixths, thirds), matched against every printed row (scripts/targets.py: 122 rows, 8- to 12-).

## The 1979 paper (more than twelve faces): rows and connections (28 Dec)
- Table read from the page image (300 dpi), arithmetic of every row (scripts/rows1979.py, results/rows1979.out): 13 rows pass;
  14-V fails (its faces, 6 hexagons, 4 pentagons, 4 quadrilaterals as the text says, need 36 edges and 24 corners; printed 32 edges,
  20 corners, which fit 14-V-0's faces); 13-II fails (vertices printed 0,0,0,10 where 31 edges and 13 faces need 20 corners of
  degree sum 62); 13-IV's face row is printed with eight entries (1,0,0,2,2,2,2,4) under six columns. To settle by building them.
- Connections (his text): 16-I and 14-I built (Parts II, IV); 13-I, 13-I-0 built in Part V ("developed in the same manner as
  14-VIII", the Type 4 pentagon prism: so 14-VIII follows from Part V's two-layer reading); 13-III, 13-III-0 built in Part IV ("similar
  to 14-VI", triangular honeycomb: so 14-VI and 14-VII follow from Part IV's construction); 13-V = half of 16-I by a plane through the
  midpoints of two opposite long edges (atlas: 16-I halves); 13-IV = half of 14-IV (double Fejes Toth cell); 13-II = bee-cell joined
  with a Fejes Toth cell (one end of 12-VI's caps, one end of 14-IV's); 14-II asymmetric truncated octahedron; 14-III trigonal
  orthotetrakaidecahedron (modified triangular prism); 14-V = 14-IV with crossed ridges.
