# Palomar block: Reading the Voids, Theorem 1 (entry reading-the-voids-lean)
Status: REGISTERED 21 Dec 2026 as PALOMAR-2026-12-21-000041 v1 (public repo DICTOR-Master/reading-the-voids-lean @f519c41; official gate PASS; attribution fix 0d7502f goes into v2).
Source DOI: 10.5281/zenodo.25417664 (version 4, Zenodo date 19 Dec 2026). Related: Dehn Canon PALOMAR-2026-11-20-000003; Dehn Packets PALOMAR-2026-11-26-000007.
Not formalised: the 120 shared hexagon-rim edges as segments; "the obstruction lives only on the edges" as a separate statement; Theorem 2.
Known issue to fix in the other entries' copies: verify-comparator.sh in dehn-packets and diamond-stacking-rules ignores CON_RON_JOBS (16 workers -> out of memory at a 60 GB cage).

Version 2 (22 Dec 2026): commit ab90fa7e0b5cadf981b449ac365bf30c2f0c4557 adds Packets/OGEdges.lean, five compared theorems
(shared_rim_edges, og/cutOG_obstruction_on_edges, og/cutOG_dehn_on_edges); 13 theorems, Challenge 335 lines / 24,152 bytes.
Local gate rtv-v2-gate FINAL ok 22 Dec: build ok, AXIOMS 13 of 13 standard, 5 controls fail (Type mismatch), comparator
(con-ron 55787 declarations verified, NanoDa, Lean kernel) accepts, CON_RON_JOBS=1, 27.5 min.
Official gate palomar-gate-rtv2 (PalomarSubmission caa4979, mode full, request dictorvoids2) on ab90fa7: status pass, stage
complete, peak 17.37 GiB, con-ron 55791 declarations verified, NanoDa accepted, FINAL ok (22 Dec). Soft warning only:
Challenge 335 lines exceeds the preferred 300-line review surface (hard limit 1,000). Not submitted.
