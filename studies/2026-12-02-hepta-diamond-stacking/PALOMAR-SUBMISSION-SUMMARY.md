# #127 Lean entry: Palomar submission summary (for DICTO; 4 Dec 2026: paper released, repository public, NOT submitted)

**What it proves.** The heptahedron cut from the regular tetrahedron (three corners cut off a third of the way
along the edges) fills space, and its tiling falls into flat layers that no piece crosses. Turn everything above any layer
plane by 60° about a diamond bond, at any planes you like: for every word in c and h (finite, one-sided or two-sided, periodic
or not, e.g. the Fibonacci word) the result is again a tiling by this one piece, its cores are exactly the diamond network of
that stacking, every bond is a whole shared hexagon, the small tetrahedra meet corner to corner in pairs, and the bonds are
eclipsed exactly at the h planes (Theorem 2). At an h plane the cut triangles meet whole; at a c plane each lies inside the
face across (Proposition 3). In every stacking every piece touches ten pieces, and its counts (pieces two steps away, closed
walks of lengths 3 and 4) take only six sets of values, decided by the letters of the four planes nearest the piece
(Proposition 4), whereas diamond's atoms see the same walks and loops in every stacking (#102). 42 compared theorems.

**Submission data (paste into https://submit.palomar-registry.org/).**

- Repository: https://github.com/DICTOR-Master/heptahedron-diamond-stackings-lean
- Commit (full hash): `27c0abb608360f2457bdd2a5c6d46fe067a4a7c4`
- Branch: `main`
- Comparator configuration path: `comparator.json`
- Relationship: responsible author/maintainer of the formalisation (as for the Loop Equality entry).
- Source paper: DICTO, One Piece in Every Diamond Stacking, paper #127, Version 1, 4 December 2026, DICTO DOI:
  10.5281/zenodo.24816786 (all versions 10.5281/zenodo.24816785).
- When: after the length-20 Loop Equality update clears its review (DICTO 4 Dec).

**Comment text.**

```
Formalises Proposition 1, Theorem 2, Proposition 3 (its set statements) and Proposition 4 of DICTO, "One Piece in Every Diamond Stacking", paper #127, Version 1, 4 December 2026, DICTO DOI: 10.5281/zenodo.24816786. The heptahedron cut from the regular tetrahedron (three corners cut off a third of the way along the edges) tiles space in layers that no piece crosses; turning everything above any layer plane by 60 degrees about a diamond bond gives, for every word in c and h (one-sided or two-sided), a tiling by this one piece whose cores form the diamond-type network of that stacking, every bond a whole shared hexagon. In every stacking every piece touches ten pieces, and its counts (pieces at distance 2, closed walks of lengths 3 and 4) take only six sets of values, decided by the four layer planes nearest it, whereas on diamond's own network the closed walks are the same in every stacking. 42 compared theorems, using only propext, Classical.choice and Quot.sound. Checked on a fresh clone of this commit with 16 cores and a 32 GB memory cap: clean build 572 s, comparator 361 s (con-ron, NanoDa and the Lean kernel accept), peak 21.2 GB; three changed statements are rejected. con-ron needs about 19 GB on this export, so the comparator job of the repository's GitHub workflow fails on a 16 GB runner for memory.
```

**Change since the prepared entry.** Commit `27c0abb` (on `e31cdf1`) changes only the source: formalization.yaml (source
title, id doi:10.5281/zenodo.24816786, location, notes), the README's first lines and authorship line, the "Source:" lines of
the Challenge and Solution module docs, and one module heading comment; DICTO's credit reads "proposed a proper stacking of
heptahedra and diamond" (no question framing, as in the paper). Statements unchanged.

**Gate A on 27c0abb (job hepta127-gateA2, 4 Dec 2026; fresh clone, 16 CPUs, 32 GB cgroup).** Metadata passes Palomar's
parser; sources check ok; no native_decide; clean build 572 s (largest process 14.6 GB); 42 of 42 theorems use only propext,
Classical.choice, Quot.sound; comparator 361 s (con-ron 114 s, NanoDa 64 s, Lean 133 s): "Your solution is okay!";
build + comparator 15 min of the 330-min allowance; cgroup peak 21.2 GB. Controls rejected: four bonds -> five; Proposition
4 (b) 286 -> 288; two-sided h and c swapped. FINAL ok.

**Earlier gates (prepared entry eac4cc0, same statements).**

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

