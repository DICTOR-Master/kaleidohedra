import re
def edit(p, pairs):
    s = open(p).read()
    for old, new in pairs:
        assert s.count(old) == 1, (p, s.count(old), old[:80])
        s = s.replace(old, new)
    open(p, 'w').write(s)
edit('Challenge.lean', [("Zenodo 2026, version 2, DOI 10.5281/zenodo.24769694: Corollary 2, Proposition 3, the cone part of Theorem 7 and Theorem 8",
                         "Zenodo 2026, version 3 (all versions: DOI 10.5281/zenodo.24698637; version 2: 10.5281/zenodo.24769694): Corollary 2,\nProposition 3, the cone part of Theorem 7, Theorem 8 and Proposition 10 (the star law)")])
edit('README.md', [
 ("A Lean 4 / Mathlib formalisation of **Corollary 2, Proposition 3, the cone part of Theorem 7 and Theorem 8 for the\nicosahedron and dodecahedron builds of DICTO's paper #126**, *The DICTO Heptahedra: Every Tetrahedron Cut at Three\nCorners by a Third Fills Space* (Zenodo 2026, version 2,\n[doi:10.5281/zenodo.24769694](https://doi.org/10.5281/zenodo.24769694); all versions",
  "A Lean 4 / Mathlib formalisation of **Corollary 2, Proposition 3, the cone part of Theorem 7, Theorem 8 for the\nicosahedron, dodecahedron, octahedron and cube builds, and Proposition 10 (the star law) of DICTO's paper #126**, *The DICTO\nHeptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space* (Zenodo 2026, version 3; version 2\n[doi:10.5281/zenodo.24769694](https://doi.org/10.5281/zenodo.24769694); all versions"),
 ("which pieces cut from the centre of a solid fill space, and what do their skins build around it?",
  "which pieces cut from the centre of a solid fill space, and what do their skins build around it? And where do the cut\ncorners go: the corner cut at a point is the one-third homothety of its tetrahedron (1/27 of the volume, the heptahedron\nkeeping exactly 8/9), and at an atom of the close-packed honeycomb the 48 corners cut there form one solid star."),
 ("## Correspondence with the paper\n",
  "* **The star law, Proposition 10** (`Challenge.lean`, section Stars). The corner cut at `v` is the image of the tetrahedron\n  under the homothety of centre `v` and ratio `1/3` (`cornerAt_eq_third`); a tetrahedron is its heptahedron and its three cut\n  corners (`tetra_eq_cut_union`); the corner has `1/27` of the volume for any Haar measure in dimension 3\n  (`volume_cornerAt`), and in `ℝ³` the heptahedron has exactly `8/9` (`volume_cutTet`). The vertex star of the\n  tetrahedral-octahedral honeycomb (atom `0`, neighbours `(±6, ±6, 0)`, …; 48 corners indexed by `SIdx`): the corners\n  cover the octahedron `|x₀| + |x₁| + |x₂| ≤ 2` (`fcc_star_cover`), their open cones are disjoint (`fcc_star_disjoint`),\n  each wall through the atom belongs to exactly two corners (`fcc_star_walls`, kernel computation in 18 blocks), and there\n  are 48 (`fcc_star_card`).\n\n## Correspondence with the paper\n"),
 ("| Theorem 8 (a): the octahedron body is the truncated octahedron; the cube and octahedron networks (Figure 10) | `octBody`, `octBody_disjoint`, `oct_skin0_Q3`, `cub_skin0_truncOct`, `oct_bonds`, `cub_bonds` |\n",
  "| Theorem 8 (a): the octahedron body is the truncated octahedron; the cube and octahedron networks (Figure 10) | `octBody`, `octBody_disjoint`, `oct_skin0_Q3`, `cub_skin0_truncOct`, `oct_bonds`, `cub_bonds` |\n| Proposition 10 (a), (c): the cut corner is the one-third homothety; 1/27 and 8/9 of the volume | `cornerAt_eq_third`, `tetra_eq_cut_union`, `volume_cornerAt`, `volume_cutTet` |\n| Proposition 10 (b), the close-packed vertex star: one solid star of 48 corners | `fcc_star_cover`, `fcc_star_disjoint`, `fcc_star_walls`, `fcc_star_card` |\n"),
 ("for the icosahedron, dodecahedron, octahedron and cube builds (general convex solids: stated as the hypothesis `ClosedFan`).",
  "for the icosahedron, dodecahedron, octahedron and cube builds (general convex solids: stated as the hypothesis `ClosedFan`).\nFrom Proposition 10: part (b) for honeycombs other than the tetrahedral-octahedral vertex star (the paper's proof, through the\ntriangulation of space by the tetrahedra), and parts (d) (Vacuus fins) and (e) (Voronoi corners)."),
 ("55 compared theorems; read this", "63 compared theorems; read this"),
 ("- `comparator.json`: the 55 compared theorems", "- `comparator.json`: the 63 compared theorems"),
 ("Challenge statements (`n + e_k` in `pent_contact_iff`, `(d + 2)²` in `ico_pieces`) are rejected by the comparator.",
  "For Proposition 10, these fail to compile: the star cover claimed out to `3` (the corners reach only `2` along the axes), the\ndisjointness claimed for the closed cones, a corner cut at a half taken for the one-third homothety, and the wall count with\none corner removed (the kernel evaluates it to false).\nChallenge statements (`n + e_k` in `pent_contact_iff`, `(d + 2)²` in `ico_pieces`, skin 2 for C960, `9 *` for `27 *` in\n`volume_cornerAt`, one corner per wall in `fcc_star_walls`) are rejected by the comparator."),
])
s = open('formalization.yaml').read()
pairs = [
 ("    cube and of the truncated octahedron.\n  authors:",
  "    cube and of the truncated octahedron. For Proposition 10 (the star law): the\n    corner cut at v is the image of the tetrahedron under the homothety of\n    centre v and ratio 1/3, with 1/27 of its volume (any Haar measure in\n    dimension 3); a tetrahedron is its heptahedron and its three cut corners,\n    and in R^3 the heptahedron has exactly 8/9 of the volume; at an atom of\n    the tetrahedral-octahedral honeycomb the 48 corners cut there cover a\n    neighbourhood of the atom, have disjoint open cones, and each wall\n    through the atom belongs to exactly two of them.\n  authors:"),
 ('(paper #126, version 2; Corollary 2, Proposition 3, Theorems 7 and 8)"', '(paper #126, version 3; Corollary 2, Proposition 3, Theorems 7, 8 and 10)"'),
 ('    id: "doi:10.5281/zenodo.24769694"\n    type: "paper"\n    location: "https://doi.org/10.5281/zenodo.24769694"',
  '    id: "doi:10.5281/zenodo.24698637"\n    type: "paper"\n    location: "https://doi.org/10.5281/zenodo.24698637"'),
 ("      Goldberg polyhedra for skins d >= 4 and the lattice refinement of\n      Theorem 8 are not.",
  "      Goldberg polyhedra for skins d >= 4 and the lattice refinement of\n      Theorem 8 are not. Proposition 10: parts (a) and (c) and the close-packed\n      vertex star of part (b) are formalised; the general part (b), (d) and\n      (e) are not."),
 ("    leapfrog are GC(2,0) and GC(1,1) (cited).\n",
  "    leapfrog are GC(2,0) and GC(1,1) (cited).\n    Proposition 10, formalised: cornerAt_eq_third, tetra_eq_cut_union,\n    volume_cornerAt, volume_cutTet, fcc_star_cover, fcc_star_disjoint,\n    fcc_star_walls, fcc_star_card. Not formalised: part (b) for other\n    honeycombs and points, (d) and (e).\n"),
 ("      note: \"With dod_skin0_C60, ico_skin0_C20, ico_skin1_C80; skins 0 and 1 only.\"\n",
  "      note: \"With dod_skin0_C60, ico_skin0_C20, ico_skin1_C80; skins 2 and 3 in ico_skin2_C180, ico_skin3_C320, dod_skin2_C540, dod_skin3_C960.\"\n    - source: \"#126 Proposition 10 (a), (c): the corner is the one-third homothety; 1/27 and 8/9 of the volume\"\n      lean: \"DictoHeptahedra.volume_cutTet\"\n      module: \"Challenge\"\n      status: \"proved\"\n      note: \"With cornerAt_eq_third, tetra_eq_cut_union, volume_cornerAt.\"\n    - source: \"#126 Proposition 10 (b), the tetrahedral-octahedral vertex star\"\n      lean: \"DictoHeptahedra.fcc_star_walls\"\n      module: \"Challenge\"\n      status: \"proved\"\n      note: \"With fcc_star_cover, fcc_star_disjoint, fcc_star_card.\"\n"),
 ("    the global statement with all contacts of positive area does not follow; a\n    changed Challenge\n    statement is rejected by the comparator.",
  "    the global statement with all contacts of positive area does not follow;\n    for Proposition 10 the star cover claimed out to 3, disjointness of the closed\n    cones, a corner cut at a half and the wall count with one corner removed\n    fail; changed Challenge statements are rejected by the comparator."),
]
for old, new in pairs:
    assert s.count(old) == 1, ('yaml', s.count(old), old[:70]); s = s.replace(old, new)
open('formalization.yaml', 'w').write(s)
print('docs ok')
