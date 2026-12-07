# Meteorite iron: the taenite | kamacite interface (DICTO 7 Dec 2026: "let's follow it where it leads")

Context: in iron meteorites, bcc kamacite plates grow in fcc taenite along the four {111} planes (octahedrites), locked by the
Nishiyama-Wassermann / Kurdjumov-Sachs relations (fcc close-packed plane || bcc {110}). Ice stacking changes gave a FINITE set of 4
cells and a key; does the fcc|bcc interface? With Claude (Anthropic). Float.

scripts/nw_interface.py (FINAL ok): fcc (a = 3.59 A) below, bcc (a = 2.866 A; typical meteoritic Fe-Ni values, to cite) above, in
the Nishiyama-Wassermann orientation; Voronoi cells of the fcc atoms in the interface layer, classified by their sorted corner radii
(rounded 0.001 A). Control: fcc continued above: 1 cell at every patch size (the rhombic dodecahedron), as it must.
| patch | interface atoms | distinct cells |
|---|---|---|
| R = 3 | 35 | 11 |
| R = 5 | 85 | 25 |
| R = 7 | 173 | 49 |
**The count keeps growing with the patch: the two lattices never come back into step (an incommensurate, moire-like interface), so
the meteorite interface has no finite cell catalogue** (in this ideal, unrelaxed model), unlike the ice stacking changes (4 cells).
Known physics this matches (to credit, not claim): misfit between the two lattices, accommodated in real crystals by misfit
dislocations. Caveats: the interface gap (mean of the two layer spacings) and the rounding are choices; the growth, not the exact
numbers, is the result.
Lead: near-coincidence sizes where the moire almost repeats would give "approximant" interfaces with a finite cell set (cf. the
quasicrystal approximant item); and whether a relaxed, periodic interface admits a key like ice's.

Names (DICTO, 7 Dec, settled): this interface is a **Network-Frustruus** (open, between extended networks of incommensurable orders); gap (d) of the stellation cycle is a **Cellular-Frustruus**. Commensurate meetings (ice stacking changes) are not a Frustruus.

## Approximant interfaces (scripts/nw_approximants2.py, FINAL ok; control: identical nets give the one-atom cell with misfit 0)
(The first search, nw_approximants.py, measured misfit only along two long nearly parallel vectors and returned spurious one-atom
patches; superseded.) True 2x2 strain (both stretches): smallest repeating patch for misfit < 4%: 11 fcc + 10 bcc interface atoms;
< 2%: 77 + 74; < 1%: 94 + 90; < 0.5%: 97 + 93 (stretches 1.0028, 0.9951). At these sizes the Network-Frustruus is finite (at most as many
rooms as interface atoms in the patch). Next: count the actual rooms of the 4% and 0.5% approximants; compare patch sizes with
observed misfit-dislocation spacings in meteoritic or Fe-Ni interfaces (literature, labelled measured).
