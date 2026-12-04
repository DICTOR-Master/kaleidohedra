# #126 Lean entry: Palomar submission summary (for DICTO; 4 Dec 2026: paper #126 Version 3 released, repository public; f8a5d25 refused by Palomar for the Challenge line cap, fixed in 8ea5c38; NOT resubmitted)

**Submission data (paste into https://submit.palomar-registry.org/; DICTO submits only after #127 clears Palomar's review).**

- Repository: https://github.com/DICTOR-Master/heptahedra-carbon-cages-lean
- Commit (full hash): `8ea5c38b4af5ad353a7bcece45fb498cfd8342c6`
- Branch: `main`
- Comparator configuration path: `comparator.json`
- Relationship: responsible author/maintainer of the formalisation (as for the Loop Equality and #127 entries).
- Source paper: DICTO, The DICTO Heptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space, paper #126,
  Version 3, 4 December 2026, DICTO DOI: 10.5281/zenodo.24822634 (all versions 10.5281/zenodo.24698637).

**Comment text.**

```
Formalises Corollary 2 (tiling part), Proposition 3, the cone part of Theorem 7, Theorem 8 and parts of Proposition 10 of DICTO, "The DICTO Heptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space", paper #126, Version 3, 4 December 2026, DICTO DOI: 10.5281/zenodo.24822634. Keep one corner of any tetrahedron and cut the other three off a third of the way along the edges: the heptahedron that remains, half of a parallelepiped cut through its centre, tiles space with its point reflection. Built outward from a solid's centre, cone by cone, the pieces of skin d that touch through pentagon faces form exactly the dual of the surface cut into (d + 1)^2 small triangles per face, for every d and every closed fan of cones (neighbouring cones share a wall, any two others are separated by a plane through the centre) (Theorem 8, global network). The icosahedron, dodecahedron, octahedron and cube builds satisfy this from exact coordinates; their skin d has 20(d + 1)^2, 60(d + 1)^2, 8(d + 1)^2 and 24(d + 1)^2 pieces, each with three bonds; for skins 0 to 3 the networks are matched by kernel-checked isomorphisms with the Goldberg cages C20, C80, C180, C320 and C60, C240, C540, C960, built independently from the dodecahedron and the truncated icosahedron by chamfer and leapfrog (that these are the Goldberg-Coxeter operations GC(2,0) and GC(1,1) is cited from Dutour Sikiric and Deza 2004, not formalised); the octahedron's body is the truncated octahedron, and the bodies of the octahedron and cube builds have the networks of the cube and of the truncated octahedron. Proposition 10 (the star law): in any real vector space the corner cut at a vertex is the one-third homothety of the tetrahedron, and the tetrahedron is its heptahedron together with its three corners; for any Haar measure in dimension three the corner has 1/27 of the volume, and in R^3 the heptahedron exactly 8/9; at an atom of the tetrahedral-octahedral honeycomb the 48 cut corners cover the octahedron |x1| + |x2| + |x3| <= 2, their open cones are disjoint, and each of the 144 faces through the atom is a face of exactly two corners (72 walls). 63 compared theorems, using only propext, Classical.choice and Quot.sound. Checked on a fresh clone of this commit with 16 cores and a 32 GB memory cap: clean build 827 s, comparator 1008 s (con-ron, NanoDa and the Lean kernel accept), 31 min in all, peak 22.3 GB; five changed statements are rejected. The repository's GitHub workflow also passes the comparator on a standard runner.
```

**Palomar refusal of f8a5d25 and the fix (4 Dec).** Palomar refused the submission of f8a5d25 (verification run
47337351234): the Challenge source exceeded the 1,000-line hard cap (CONTRIBUTING.md 2.2: 1,000 lines and 100 KiB, comments and
blank lines count; Challenge.lean had 1,180 lines). Commit `8ea5c38` (on `f8a5d25`) removes blank lines from Challenge.lean only
(1,180 to 937 lines, 67,010 bytes); no other change: statements, doc comments and comparator.json (63 theorems) unchanged.
Palomar's source rules (palomar_source_check.py): FINAL ok. Pushed to the public repository's main (main = 8ea5c38).

**Gate A on 8ea5c38 (job hepta126-gateA5, 4 Dec 2026; fresh clone, 16 CPUs, 32 GB cgroup).** Metadata passes Palomar's
parser; README submission link ok; sources ok; Palomar source rules ok (Challenge 937 lines); no native_decide; clean build
827 s (largest process 11.9 GB); 63 of 63 theorems use only propext, Classical.choice, Quot.sound; comparator 1008 s (con-ron
130 s, NanoDa 144 s, Lean 674 s): "Your solution is okay!"; build + comparator 30 min of the 330-min allowance; cgroup peak
22.3 GB. The same five controls rejected. FINAL ok. (The comment text's timings, 509 s / 627 s / 18 min / 24.3 GB, are from gate
A on f8a5d25, whose Lean content differs from 8ea5c38 only by blank lines.)

**GitHub CI on 8ea5c38 (run 47345005497, checked once, 4 Dec).** Check metadata and Apache licence default: passed (11 s);
Check where the README sends a submitter: passed (8 s); Build with Lean: passed (16 min 0 s); Check statement against solution:
passed (28 min 42 s); Build API documentation: still running at the check.

**Change since the prepared entry.** Commit `f8a5d25` (on `44b45a5`) changes only the source: formalization.yaml (source
title "paper #126, Version 3, 4 December 2026; Corollary 2, Proposition 3, Theorems 7 and 8, Proposition 10", id
doi:10.5281/zenodo.24822634, location; DICTO's contribution worded "had the idea", as in the paper), the README's first lines
and authorship line (with DICTO's proposal of the T and O heptahedra connecting and turning, from which the stars came), and the
"Source:" line of the Challenge module doc (Solution.lean has no source line). Statements unchanged.

**Gate A on f8a5d25 (job hepta126-gateA4, 4 Dec 2026; fresh clone, 16 CPUs, 32 GB cgroup).** Metadata passes Palomar's
parser; README submission link ok; sources check ok; no native_decide; clean build 509 s (largest process 11.9 GB); 63 of 63
theorems use only propext, Classical.choice, Quot.sound (four use propext alone); comparator 627 s (con-ron 98 s, NanoDa 92 s,
Lean 404 s): "Your solution is okay!"; build + comparator 18 min of the 330-min allowance; cgroup peak 24.3 GB. Controls
rejected: pentagon lemma n - e_k -> n + e_k; ico_pieces (d + 1)^2 -> (d + 2)^2; C960 at skin 2; corner volume 27 -> 9; star
walls 2 -> 1. FINAL ok.

**GitHub CI on f8a5d25 (run 47309981537, checked once, 4 Dec).** Check metadata and Apache licence default: passed (23 s); Check where
the README sends a submitter: passed (10 s); Build with Lean: passed (14 min 21 s); Check statement against solution: passed
(28 min 30 s; con-ron, NanoDa and the Lean kernel accept, "Your solution is okay!") on GitHub's standard runner, so the
comparator fits 16 GB for this entry; Build API documentation: still running at the check (it took 1 h 28 min for #127).

**Earlier notes (prepared entry, before the release).**
**Update 4 Dec (paper #126 Version 3 draft): entry commit 060f8f77652f2efa1035fa6aecd04733ff53207b, 63 compared theorems** (the 55
below and 8 for Theorem 10, the star law: module Stars). Gate A on that commit: build 515 s, comparator 623 s (three kernels
accept), 18 min of 330, cgroup peak 23.7 GB of 32, axioms 63 of 63 standard, five comparator controls rejected. Gate B not rerun.
Submit only after Version 3 is released (the metadata points to the all-versions DOI until then). The figures below are for 663e06f.

**What it proves, in plain words.** Keep one corner of any tetrahedron and cut the other three off a third of the way along the
edges: the heptahedron that remains fills space with its point reflection (Corollary 2; it is half of a parallelepiped cut
through its centre, Proposition 3, a space-filling type Goldberg found in 1978). Built outward from a solid's centre, cone by
cone over its surface triangles, the build is solid inside its last skin (cone part of Theorem 7), and the pieces of skin d that
touch through pentagon faces form exactly the dual of the surface cut into (d + 1)² small triangles per face, for every d
(Theorem 8, `global_network`). For the icosahedron and dodecahedron builds (checked from exact coordinates in ℤ[φ]) this is the
network of the Goldberg cages C20, C80, C180, C320 and C60, C240, C540, C960 for skins 0 to 3, one piece for each atom and one
pentagon contact for each bond, matched by kernel-checked isomorphisms; for the octahedron and cube builds, the cube graph
and the truncated octahedron. 55 compared theorems.

**Entry.** Compute host folder `~/lean/hepta126-entry` (local git), commit `663e06f3ddcfb3943bb63108c2ddc6f3c968e0b9`.
Toolchain and Mathlib v4.35.0-rc2. CI workflow included (runs once pushed).

**Why the commit changed.** The earlier commit 1061c82 did not fit Palomar's runner: in a 16-CPU / 32 GB measurement the
comparator was OOM-killed a minute after it started. Seven certificates were each 3 to over 12 GB in con-ron. They are now proved
from block declarations of about 1 GB each (statements unchanged; Challenge and Solution untouched apart from the module doc).

**Gate figures (exact commit, fresh clone).**

| gate | CPUs / memory cap | build | comparator (con-ron, NanoDa, Lean) | total vs 330 min | cgroup peak |
|---|---|---|---|---|---|
| A | 16 / 32 GB | 508 s | 504 s (92 s, 84 s, 308 s) | 16 min | 23.6 GB |
| B | 4 / 32 GB | 622 s | 707 s (224 s, 98 s, 362 s) | 22 min | 10.3 GB |

Controls: metadata passes Palomar's own parser; all 55 theorems use only propext, Classical.choice, Quot.sound (four use
propext alone); no sorry outside Challenge, no native_decide; the comparator rejects three changed statements (n + e_k in the
pentagon lemma, (d + 2)² in `ico_pieces`, skin 2 for C960). Library controls (compile failures) as listed in the README.

**Every class (h, k) (M3: C140, C260, C380).** Proved in the library (modules Builds2, GPNet, ClassData, ClassIsoData,
ClassBuilds, which are in this repository and build with it) but not compared, so not part of the submission: the Solution
cannot yet bridge the lattice net `gpNet` to the library (elaborating the per-class equality times out), and con-ron needed
43.9 GB on the earlier attempt. The README states this. A separate M3 entry is not ready.

**What to do, in order (your decisions).**
1. Push the entry folder at the commit above to a public GitHub repository (name your choice).
2. Palomar form (https://submit.palomar-registry.org/): repository = that URL; commit = the full hash; Comparator
   configuration path = `comparator.json`; relationship = I am a responsible author/maintainer. The abstract shown is
   `project.description`; keep it.
