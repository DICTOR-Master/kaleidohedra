# #127 Lean entry: Palomar submission summary (for DICTO; prepared 4 Dec 2026, nothing submitted, nothing pushed)

**What it proves, in plain words.** The heptahedron cut from the regular tetrahedron (three corners cut off a third of the way
along the edges) fills space, and its tiling falls into flat layers that no piece crosses. Turn everything above any layer
plane by 60° about a diamond bond, at any planes you like: for every word in c and h (finite, one-sided or two-sided, periodic
or not, e.g. the Fibonacci word) the result is again a tiling by this one piece, its cores are exactly the diamond network of
that stacking, every bond is a whole shared hexagon, the small tetrahedra meet corner to corner in pairs, and the bonds are
eclipsed exactly at the h planes (Theorem 2). At an h plane the cut triangles meet whole; at a c plane each lies inside the
face across (Proposition 3). In every stacking every piece touches ten pieces, and its counts (pieces two steps away, closed
walks of lengths 3 and 4) take only six sets of values, decided by the letters of the four planes nearest the piece
(Proposition 4), whereas diamond's atoms see the same walks and loops in every stacking (#102). 42 compared theorems.

**Entry.** Compute host folder `~/lean/hepta127-entry` (local git, branch main), commit
`eac4cc0f28f2f88112932716c7b326f089e7b8da`. Toolchain and Mathlib v4.35.0-rc2. CI workflow included (runs once pushed).

**Gate figures (exact commit, fresh clone).**

| gate | CPUs / memory cap | build | comparator (con-ron, NanoDa, Lean) | total vs 330 min | cgroup peak |
|---|---|---|---|---|---|
| A | 16 / 32 GB | 572 s | 363 s (113 s, 65 s, 132 s) | 15 min | 21.7 GB |
| B | 4 / 32 GB | 716 s | 460 s (160 s, 78 s, 160 s) | 19 min | 21.5 GB |
| B at 16 GB | 4 / 16 GB | 727 s | con-ron OOM-killed (needs about 19 GB on this export at any worker count) | n/a | 16 GB |

con-ron alone on the whole export needs 18.9 GB at 1 and at 4 workers (a base cost of the export), so a 16 GB machine
cannot check it; Palomar's runner has 32 GB, and both 32 GB gates leave about 10 GB to spare.

Controls: metadata passes Palomar's own parser; 42 of 42 theorems use only propext, Classical.choice, Quot.sound; no sorry
outside Challenge, no native_decide; the comparator rejects three changed statements (five bonds; 286 -> 288 in Proposition 4
(b); h and c swapped across a plane, two-sided).

**What to do, in order (your decisions).**
1. Release #127 first if you want the entry to cite a DOI (it now cites "paper #127, draft, not yet public"; review may
   accept that, since the README carries the statements and the proof account, but a public source is stronger). After the
   release `formalization.yaml` (source id/location), the README's first line and the "Source:" line of the Challenge module
   doc change (no statement changes); that new commit then gets gate A again (15 min).
2. Create a new public GitHub repository (name your choice) and push the entry folder at the commit above (or at the
   metadata-only commit of step 1).
3. Palomar form (https://submit.palomar-registry.org/): repository = that GitHub URL; commit = the full hash; Comparator
   configuration path = `comparator.json`; relationship = I am a responsible author/maintainer of the formalisation. The
   abstract shown is `project.description` from formalization.yaml; keep it as it is.

**Points for you (decisions by number).**
1. Paper #127 reference [4] pairs "Version 6" with DOI 10.5281/zenodo.24037664, which the Loop Equality entry gives as
   version 1; the entry cites version 6 as 10.5281/zenodo.24241321. Fix in the paper at its next edit.
2. The paper's title in the draft still names "the DICTO Heptahedra" (its own status box says that title would mislead); the
   entry calls it "The regular heptahedron in every diamond stacking". Your choice of title at release.
