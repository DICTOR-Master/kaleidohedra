# #126 Lean entry: Palomar submission summary (for DICTO; prepared 4 Dec 2026, nothing submitted, nothing pushed)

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
