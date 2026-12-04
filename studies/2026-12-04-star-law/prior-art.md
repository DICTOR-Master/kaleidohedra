# Prior art for #126 Theorem 10 (the star law and the 1/9 law), 4 Dec 2026
DICTO 4 Dec, "1-6 ok", decision 4(a). With Claude (Anthropic). Raw record; the condensed list is printed in #126 v3 Section 8.

Claims searched: (b) the corners cut at a third from the centre tetrahedra of a honeycomb gather at each vertex and face centre into
one solid star h_v(St(v)); (c) 8/9 heptahedra : 1/9 stars; (d) star surface = one-third Vacuus fins (face centres, triangle-faced
vertices); (e) one-third Voronoi corners (Delaunay cells, circumcentres). Relations asked: truncation of tilings, Delaunay/Voronoi
duality, orthoschemes / barycentric subdivisions, the Conway-Torquato tiling's small tetrahedra.

## Reference library (DICTO's reference library and its full-text index, 7730 passages)
Keyword search of the full text and catalogue, 4 Dec: "barycentric subdivision" (1 hit: catalogue only, Backman-Castillo 2026,
Polytopal bases for barycentric subdivisions, not relevant: algebraic bases); "orthoscheme" (0); "vertex star" (6: Baake-Grimm 2012
diffraction, Grünbaum 2010 Bilinski p.29 "congruent vertex stars" of Archimedean solids, both other senses); "star of a vertex",
"star of v" (0); "homothet" (13: Dietl-Eschenburg 2016, Cutler-Schulte 2011, Firsching 2015, Garber-Gavrilyuk-Magazinov 2012;
other senses); "truncation of" (6: Akpanya et al. 2024 p.22-23 read: truncating blocks of the tetrahedral-octahedral honeycomb for
interlocking, not corner gathering; Bianchi-Dona-Speziale 2011, Surya 2019: other senses); "Delaunay"/"Delone" (75/128: lattice and
Voronoi reduction theory, parallelohedra; the duality only); "dual tessellation" (0); "8/9" (6: Gabbrielli-Jiao-Torquato 2012 [2]
(passage read): 8/9 is the packing fraction of octahedra in the LO tiling, unrelated; Hopkins-Stillinger-Torquato 2012; Kepler 1619);
"one ninth" (0); "1/9" (4, unrelated); "cut off the corners", "corners cut" (0); "truncated tetrahedr" (84), "small tetrahedr" (15),
"Welsh" (10), "retessellat" (24): Gabbrielli-Jiao-Torquato 2012 [2] (passages read: retessellations of the fcc tiling, quarter-cubic
tilings by tetrahedra and truncated tetrahedra) and Torquato-Jiao 2009 (passages read, pp.18-19, 36, 48: the "primitive Welsh"
tessellation of space into truncated large regular tetrahedra and small regular tetrahedra; removing the small tetrahedra gives a
packing of truncated tetrahedra of density 23/24).
Not in the library: Conway-Torquato 2006 [1] (read for Version 1; PMC and PNAS refused automated access on 4 Dec, so not reopened).

## Web (4 Dec 2026)
Searches: "honeycomb cells cut into tetrahedra from centre, corners cut at one third reassemble around vertex star"; "truncated
cubic honeycomb truncated vertices form octahedra vertex figure cells truncation of honeycomb"; "dual block barycentric subdivision
star of vertex dual cell complex Voronoi Delaunay"; "space-filling heptahedra tetrahedron three vertices truncated one third Goldberg
tiling small tetrahedra assemble"; "homothetic copy star of the vertex tetrahedra truncation tiling scaled by 1/3 vertex
neighbourhood"; "orthoscheme barycentric subdivision of honeycomb truncate simplices vertices one third dissection"; "Coxeter Regular
Polytopes truncation of honeycomb new cells at vertices are vertex figures".
Pages opened and read: Wikipedia, Truncated cubic honeycomb (truncated cubes and octahedra 1:1; square pyramid vertex figure);
Wikipedia, Quarter cubic honeycomb (tetrahedra and truncated tetrahedra 1:1; no corner-gathering statement); Wikipedia, Vertex figure
(vertex figure as the cut exposed when a corner is sliced off; one octahedron and four truncated cubes at each vertex of the
truncated cubic honeycomb). Seen as search snippets only: Wikipedia Schläfli orthoscheme (barycentric subdivision of a regular
polytope into characteristic orthoschemes; Coxeter "Trisecting an orthoscheme" 1989); arXiv 2004.05719 and 1208.0354 (dual blocks
of the barycentric subdivision; circumcentric dual = Voronoi only for Delaunay); arXiv 1603.03113, 1411.6337 (vertex star, dual cell);
MathWorld Space-filling polyhedron/tetrahedron/hexahedron; Wikipedia Tetragonal disphenoid honeycomb, Triakis truncated tetrahedral
honeycomb; arXiv 2411.06584 (inside-out dissections). Refused: PNAS / PMC page of [1] (403 / browser check).

## Verdict
- Known / elementary: (a) the corner at a third is a homothetic copy, 1/27 of the volume; hence 8/9 and 1/9 (c) once (b) holds.
  The closed star of a vertex of a triangulation is a neighbourhood of it (standard). Delaunay-Voronoi duality (e) is classical;
  (e) is that duality read in the star.
- The mechanism of (b) is the classical one of truncating a honeycomb: corners cut at a vertex by the same homothety gather into a
  cell round the vertex (the octahedra of the truncated cubic honeycomb are the corners cut from the cubes). Stated in the paper as
  known; not claimed.
- Conway-Torquato / Welsh: in the tiling of the regular piece the small regular tetrahedra of the primitive Welsh (quarter-cubic)
  tessellation are the kept corners (piece = truncated tetrahedron + small tetrahedron); regular tetrahedra do not fill space, so
  that tiling has no stars. No overlap with (b)-(d).
- Barycentric subdivision / orthoschemes: the tetrahedra (Z, F, a, b) are unions of two barycentric simplices (Z, F, m, a), (Z, F,
  m, b) (m the edge midpoint); the dual blocks of the barycentric subdivision are classical; we found no statement of the one-third
  corners of these tetrahedra gathering into stars.
- Not found in the sources checked: (b) for this cut (stars at vertices and face centres as h_v(St(v))), and (d) (one-third Vacuus
  fins; the Vacuus is DICTO's #87). Scope: as far as the sources above show; Coxeter's Regular Polytopes and Conway et al. not reopened.
