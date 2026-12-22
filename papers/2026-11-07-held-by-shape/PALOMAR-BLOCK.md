# Palomar block: Held by Shape Alone, Proposition 2 (entry held-by-shape-lean)
Status: SUBMITTED 21 Dec 2026 (link private, followups.list). Earlier: OFFICIAL GATE PASS 21 Dec 2026 (mode full, default runner; request id dictoheldsh1) on public repo DICTOR-Master/held-by-shape-lean @24e4146; block given to DICTO.
Source DOI 10.5281/zenodo.24030329 (version 1). Related: ZPhi.lean shared with PALOMAR-2026-12-04-000069 and PALOMAR-2026-12-18-000123 v1.
For #101 next version: Figure 4 caption says "all nine tested" cubes; the study and Lean test 12 (every cube free holds).

## Version 2 (22 Dec 2026)
Registered: PALOMAR-2026-12-21-000076 v1 (@24e4146). Version 2 prepared on main, commit 199a49a254b7cbcb68b41c499e0b87916f8803e2: Proposition 1 (octet_octahedra_locked, octet_tetrahedra_lift; layer: octet_faces, octet_layer, octet_shared), face_pyramids_exit, cubes_exit, slideFree_of_liftsOut, locked_scale, slideLocked_scale, free_scale, slideFree_scale; 36 compared theorems; Challenge 602 lines, 102,004 bytes.
Local gate hbs2-local (22 Dec 15:34, FINAL ok): validate ok; sources ok; statement comparison 36 of 36; clean build ok (1:17, 3.3 GB); axioms 36 of 36 standard; no native_decide/axiom/sorry outside Challenge; controls 1-6 rejected; comparator ok (Lean kernel, NanoDa, con-ron 25198 declarations, CON_RON_JOBS=1; 3:01, 0.84 GB).
OFFICIAL GATE palomar-gate-hbs3 (22 Dec 15:42, FINAL ok): PalomarSubmission caa4979, mode full, default runner, request id dictoheldsh3, commit 199a49a; fixed limits ok (Challenge 602 lines, 102,004 bytes); status pass, stage complete; execute 410 s; peak 8.58 GiB; con-ron accepted (25202 declarations), NanoDa accepted. Warning only: Challenge over the preferred 32 KiB / 300-line review surface (as in v1). Not submitted: DICTO submits as version 2 of PALOMAR-2026-12-21-000076.

### Paste block, version 2 (palomar_check OK 22 Dec)
Repository: https://github.com/DICTOR-Master/held-by-shape-lean
Commit: 199a49a254b7cbcb68b41c499e0b87916f8803e2
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author or maintainer
Title: Held by Shape Alone, Propositions 1 and 2: the octet's mixed layer and the Admiral layer
Paper: DICTO, Held by Shape Alone: the Octet's Mixed Layer and the Admiral Layer (paper #101), Zenodo, Version 1, DICTO DOI: 10.5281/zenodo.24030329

Reviewer comment:
Version 2 of PALOMAR-2026-12-21-000076. This version adds Proposition 1 of the paper (in a single (111) layer of the octet every octahedron is locked against slides and twists, octet_octahedra_locked, and every tetrahedron lifts straight out through its face on the layer's surface with u . m < 0, octet_tetrahedra_lift, both for every translate, on a layer whose listed faces are proved to be faces with outward normals and whose side faces are proved to be whole faces of neighbours: octet_faces, octet_layer, octet_shared); states that each free piece leaves along the outward normal of its base (face_pyramids_exit, cubes_exit, with slideFree_of_liftsOut); and states that scaling the data by positive factors changes no result (locked_scale, slideLocked_scale, free_scale, slideFree_scale). The 24 theorems of version 1 are unchanged; 36 compared theorems, standard axioms only, three further controls rejected. The note on the omitted cube face (the bottom face z = 0) is in README and CLAIMS.md. The Lean code was written with Claude (Anthropic), as declared in formalization.yaml.
