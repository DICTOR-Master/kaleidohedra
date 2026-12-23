# The DICTO Heptahedra: every skin is a carbon cage (23 Dec 2026)

PURPOSE (DICTO decided 23 Dec 2026, "1a start carbon cages now"; avenue 4 of the avenues map in
studies/2026-12-21-heptahedra-whole-shells/README.md): prove that the contact network of DICTO's heptahedra in skin n is the
Goldberg cage GP(n+1, 0) for the icosahedron build and GP(n+1, n+1) for the dodecahedron build, for EVERY n, on paper and in
Lean. Addition (DICTO decided 23 Dec, "1a penta-die to carbon cages"): is the network of his Penta-die grown with heptahedra a
Goldberg cage, and of which series?

Credit: the heptahedra, their growth and the carbon-cage link are DICTO's (paper #126, The DICTO Heptahedra, DICTO DOI
10.5281/zenodo.24830778); the Penta-die is his die and his name (#35).

## Results
- results/carbon-cages-all-skins.md: the theorem and its proof for all n; the GC parameters ((n+1, 0) and (n+1, n+1) from
  C20; (n+1, 0) from C60); the exact check; the Lean status; the Penta-die section (not a Goldberg cage for any skin, of no
  series: 30 octagonal faces, and 360(n+1)^2 is never 20T with T = h^2 + hk + k^2).
- results/check_skins0-12.json, check-run.log: exact check skins 0 to 12 with controls, ALL_OK true.
- results/pentadie_network.json, pentadie-run.log: the exact Penta-die-family member, skins 0 to 3, controls.
- results/dual_maps.json: relabelling certificates (build triangles = dual triangulations of C20, C60) used in Lean.
- lean/AllSkins.lean: every skin is GC(n+1, 0) of C20 / C60 (bond_iso_gc, ico_skin_GC, dod_skin_GC).
- lean/CoxNet.lean (24 Dec): GP(h, k) built structurally from Coxeter's net; GC(m,0)[C20] = GP(m,0) and GC(m,0)[C60] = GP(m,m)
  for every m (gc_GP_ico, gc_GP_dod), and every skin is GP(n+1, 0) / GP(n+1, n+1) (ico_skin_GP, dod_skin_GP).
- lean/PentaDie.lean (24 Dec, DICTO decided 3a): h^2 + hk + k^2 = 18(n+1)^2 has no solution (pentaDie_T_impossible); no skin
  of a 360-cone build is a Goldberg cage (pentaDie_not_cage). The Penta-die build data and its octagons stay in the study.
  All three modules are in the #126 entry, main commit f7c7a14 (80 compared theorems, standard axioms only).
- results/cox_data.json, cox_tables.json: label maps and the 120 half-triangle tables (exact Z[phi] orientation) for CoxNet.

## Scripts
leandata.py (reads the Lean tables), cages_check.py, dual_maps.py, pentadie_network.py, cox_data.py, cox_tables.py. Run on the compute host with the
geometry Python; foreground runs under a minute.
