# The tetrapak study (24 December 2026)

Study decided by DICTO on 23 December 2026. Exact computation in Python (integers and
fractions only). Everything here is reproduced by `run_all.sh`. The five-piece result is also proved in
Lean (see "What would go into Lean").

## The question

Akiyama and Seong (2015, Section 3): "A convex polyhedron is called a space-filler if its
copies fills the space in a face-to-face gluing manner. For a given polyhedron P, a P-complex
is a convex polyhedron which is constructed by copies of P (including mirror images of P) in a
face-to-face gluing manner. We say a polyhedron P is a seed of a space-filler (briefly seed) if
any P-complex is a space-filler." Their Conjecture 1 (p. 251): "A tetrapak is a seed." The
tetrapak is Sommerville's No. 1: two opposite edges 2, four edges √3. (Read in the original;
quotations in `akiyama-seong-2015/SOURCE.md`.)

Seamons (21 December 2026) disproves it with seven pieces: the tetrapak enlarged twice (eight
tetrapaks) with one corner removed. At a short edge of the cut triangle every copy brings a
120° sector with the triangle on one side and a trapezoid on the other; three sectors cannot
alternate. He writes: "We make no claim that seven is the smallest possible number of
pieces." His record cites DICTO's Solids (screened, no match).

DICTO's questions:

1. His first positive case: the three-corner cut of #126 at scale k = 3. Does the tetrapak
   enlarged three times divide into 27 copies, and do the 24 pieces of the cut, with what
   completes them, fill it face to face?
2. Corner cuts of enlarged Sommerville tetrahedra in general, k ≤ 4, all choices of corners,
   Sommerville's four and Baumgartner's T2.
3. Is there a counterexample with fewer than seven pieces?

## Answers

**1. The dissection is exact; the heptahedron is not a positive case for the tetrapak.**
(`q1_k3.py`, `log_q1.txt`.) Coordinates: tetrapak (0,0,0), (0,0,2), (1,1,1), (1,−1,1).

- The tetrapak enlarged three times, corners (0,0,0), (0,0,6), (3,−3,3), (3,3,3), volume 18,
  is the union of exactly 27 tetrapaks (all with squared edges 3,3,3,3,4,4; volume sum
  27 · 2/3 = 18). Of the 351 pairs, 123 are disjoint, 120 share a corner, 72 an edge, 36 a
  whole face; of the 72 triangles, 36 are shared by exactly two pieces and 36 lie on the
  boundary. So the 27 fill it face to face.
- The cut of #126 (three corners cut by a third, the corner at the origin kept) removes
  three single pieces, each the one-third copy at its corner. The 24 others form the
  heptahedron H: 10 corners, 15 edges, faces 3 triangles + 3 pentagons + 1 hexagon, volume
  16 = 8/9 · 18. 24 + 3 = 27: the 24 pieces with the three corners fill the enlarged
  tetrapak face to face.
- H tiles space (#126, Corollary 2: with its point reflection, lattice 2(Xᵢ − O); checked
  here on the atoms), but **not face to face**: the four short edges where a cut triangle
  meets a pentagon (squared length 3, dihedral angle 120°) cannot be surrounded by copies of
  H at all. This is Seamons' obstruction again; three independent searches agree (no first
  corona). H is therefore a second, 24-piece counterexample, not a positive case.
- The positive case exists one tetrahedron further on: for **Sommerville's No. 2** (half a
  tetrapak), enlarged three times and cut at three corners by a third, keeping the corner
  with three right angles, the heptahedron is a face-to-face complex of 24 copies of No. 2
  **and tiles space face to face** (periodic, 8 copies per period, verified twice).

**2. All 795 corner cuts are decided; 41 tile face to face, 754 do not.** (`q2_cuts.py`,
`q2_open.py`, `q2_complex.py`, `RESULTS.txt`.) For T in S1..S4, T2 and k = 2, 3, 4: at each
corner a homothetic corner of depth d/k is cut, d = 0..k−1, with d + d' ≤ k along every edge;
cases that are a smaller k scaled up are skipped (15, 47, 97 cuts for k = 2, 3, 4). Cuts by
one piece per corner (d ≤ 1) are the ones asked for; the deeper cuts complete the family.

| T | k = 2 | k = 3 | k = 4 | which cuts tile |
|---|---|---|---|---|
| S1 tetrapak | 3 of 15 | 4 of 47 | 4 of 97 | both ends of a long edge cut, depths adding to k; and at k = 2 all four corners (the octahedron of 4 pieces) |
| S2 | 3 of 15 | 7 of 47 | 9 of 97 | two-corner cuts with depths adding to k (three edges); the heptahedra at the right-angled corner (1011; 1012, 1021, 2011) |
| S3 | 2 of 15 | 2 of 47 | 2 of 97 | two-corner cuts with depths adding to k (two edges) |
| S4 | 0 of 15 | 0 of 47 | 0 of 97 | none |
| T2 | 1 of 15 | 2 of 47 | 2 of 97 | two-corner cut on one edge, depths adding to k |

For the tetrapak no single-corner cut and no three-corner cut tiles, at any k ≤ 4. Each
enlarged S1, S2, S3 divides face to face into k³ copies (k = 2, 3, 4); `RESULTS.txt` says for
every tiling cut whether it is itself a face-to-face complex of copies of T. For S4 and T2
that question (is k·T a complex of k³ copies) was not examined: they are not unions of the
atoms used; the tiling verdicts do not depend on it.

**3. Yes: five pieces, and five is the minimum.** (`q3_minimal.py`, `crosscheck.py`.)
Every convex face-to-face complex of n tetrapaks, n ≤ 7, was listed and decided:

| n | shapes | convex | tile face to face | do not |
|---|---|---|---|---|
| 1 | 1 | 1 | 1 | 0 |
| 2 | 1 | 1 | 1 | 0 |
| 3 | 2 | 1 | 1 | 0 |
| 4 | 5 | 2 | 2 | 0 |
| 5 | 14 | 2 | 1 | **1** |
| 6 | 47 | 5 | 4 | 1 |
| 7 | 172 | 3 | 1 | 2 (one is Seamons') |

The 172 at n = 7 agrees with Dobbelaere, Kagey, Thomas and Vindas-Meléndez (A385024, as
cited by Seamons). The five-piece counterexample is the tetrapak enlarged twice with
**three** corners cut: the midpoint octahedron (four pieces) with one corner piece left on.
In the coordinates above: corners (0,0,0), (0,0,2), (1,±1,±1), (2,0,0); 7 corners, 12 edges,
faces 4 triangles + 3 quadrilaterals, volume 10/3. In Seamons' letters: ABCU, BCUW, CUVW,
ACUV and ADUV. It is the #126 cut at k = 2. Every one of its edges passes Seamons' edge test;
the obstruction is at a corner: the pole of the octahedron that lies in the corner piece
cannot be surrounded (19 neighbouring cells, search tree of 20 nodes). All five convex
complexes of at most four tetrapaks tile face to face (periodic tilings given), so no
counterexample has fewer than five pieces. The six-piece one is the twice-enlarged tetrapak
with two corners cut at the ends of a short edge.

## Method

Three engines, all exact.

- **A, the edge-cycle test** (`tp_core.py`). Seamons' argument automated for any convex
  polyhedron: facets, edges, exact dihedral angles, all facet congruences (reflections
  included); a copy at an edge is a flag; consecutive copies share a whole facet; the angles
  must add to 360°. An edge with no closed cycle proves there is no face-to-face tiling.
  Angles are exact multiples of 15°, except for S4 and T2 cuts, where cos² is rational but
  the angle is not a rational multiple of π (Niven); there sums are compared with a margin of
  10⁻⁷ against float error below 10⁻¹¹, which can only make the test more lenient.
- **B, the complex K** (`tp_complex.py`). S1, S2, S3 are unions of the simplices ("atoms",
  volume 1/6) cut out by the planes xᵢ = k, xᵢ ± xⱼ = 2k. For each tile it is checked that
  every facet congruence is realised by a symmetry of K (48 signed permutations with the
  translations a ≡ b ≡ c mod 2); then every copy in a face-to-face tiling is an aligned
  copy, and the search is finite: either no first corona exists (exhaustive backtracking,
  proof of no tiling), or a periodic tiling is found over all period lattices of increasing
  index. Two aligned copies meet in the hull of their common complex corners, so "face of
  both" is a test on sets of integer points.
- **G, generic gluing** (`tp_generic.py`). No background complex: copies arise only by gluing
  across whole facets with exact rational isometries; used for S4 and T2 and as a third
  check. It refuses (and says so) if a needed gluing is irrational; this did not occur.

Checks. Every periodic tiling is re-verified from half-spaces alone (`verify_periodic`,
`verify_tiles`): copies congruent, number of copies × volume = covolume, every pair of
copies over all lattice translates meeting in nothing or in a whole face of both. Seamons'
Q is reproduced (edges AC, BC fail; 14/3). The five-piece result is confirmed by a second
implementation on whole tetrapaks with half-space intersections (`crosscheck.py`,
`log_q3_five_crosscheck.txt`) and by engine G (782 nodes). Counts 1, 1, 2, 5, 14, 47, 172
match the published polyform count at n = 7.

Scope of "exact". All verdicts are exact finite computations. The "does not tile" verdicts
rest on (i) an edge with no cycle, or (ii) the alignment check plus an exhaustive corona
search, or (iii) the exhaustive generic gluing search. Only the five-piece verdict is also a Lean proof.

## What would go into Lean

1. The five-piece counterexample: the solid, its five tetrapaks (face to face, convex), and
   "no face-to-face tiling", from the corner obstruction (a 20-node case tree).
2. Minimality: the five convex complexes of at most four tetrapaks with their periodic
   tilings (the `Cert` machinery of the tetrahedra entry, with a face-to-face predicate
   added), and the list of convex complexes (1, 1, 1, 2).
3. Question 1: 27 pieces of the thrice-enlarged tetrapak; H = 24 pieces; H has no
   face-to-face tiling (edge obstruction), beside #126's Corollary 2 (it does tile).
4. The positive case: the S2 heptahedron (24 copies) with its periodic face-to-face tiling.

**In Lean since 24 December 2026** (local repository `tetrapak-five-lean`, standard axioms, 15
compared theorems): item 1 in full, for every family of isometric copies (mirror images
included): the solid, its five tetrapaks, and no face-to-face tiling, by a kernel-checked
case tree at the corner (0, 0, 0) (141 nodes; larger than the 20 nodes above because every
isometry that matches three corners is refuted, not only the aligned copies). Item 2: the
five solids tile face to face and are complexes of tetrapaks. Not in Lean: that these five
are all convex complexes of at most four tetrapaks (the enumeration), and items 3 and 4.

## Sources checked

- Seamons, *A Seven-Piece Counterexample to the Akiyama–Seong Tetrapak Conjecture*,
  Zenodo, doi:10.5281/zenodo.25468198 (CC BY 4.0), PDF and verification archive in
  `seamons-record/`; read in full; his verifier was read, not run.
- Akiyama and Seong, *Pentadral Complices*, J. Inf. Process. 23 (2015) 246–251,
  doi:10.2197/ipsjjip.23.246: read in the original (J-STAGE PDF); exact statements in
  `akiyama-seong-2015/SOURCE.md`.
- DICTO, *Goldberg Revisited: the tetrahedra* (Lean entry
  `goldberg-revisited-tetrahedra-lean`): corners of Sommerville's Nos. 1–4 and of T2.
- DICTO, #126 *the DICTO Heptahedra* (Version 4, DICTO DOI 10.5281/zenodo.24830778; Lean
  entry `heptahedra-carbon-cages-lean`): the cut at three corners by a third, Corollary 2,
  Proposition 10.

## Prior-art search for a counterexample with fewer than seven pieces (24 December 2026)

Verdict: **no five-piece or smaller example found; no work on the conjecture other than
Seamons' record found.**

| Source | Query | Verdict |
|---|---|---|
| J-STAGE, https://www.jstage.jst.go.jp/article/ipsjjip/23/3/23_246/_pdf | the paper itself | read; conjecture as quoted; its negative results concern pentadral complexes, none a complex of whole tetrapaks |
| OpenAlex, https://api.openalex.org/works?filter=cites:W4249681394 | works citing the paper | 2: *The Pentadron* (Akiyama–Matsunaga 2015, doi:10.1007/978-4-431-55843-9_16) and Seamons; neither has fewer pieces |
| OpenAlex search, https://api.openalex.org/works?search=tetrapak%20Sommerville%20tetrahedron | tetrapak, Sommerville tetrahedron; title "tetrapak conjecture" | Seamons; *Double Duty Solids* (Akiyama–Matsunaga 2024, doi:10.1007/978-981-99-8608-8_10; title and index only, text not open); the paper itself |
| OpenCitations, https://api.opencitations.net/index/v2/citations/doi:10.2197/ipsjjip.23.246 | citations | 1: *The Pentadron* (2015) |
| Crossref, https://api.crossref.org/works/10.2197/ipsjjip.23.246 | is-referenced-by | 1 |
| Semantic Scholar, https://api.semanticscholar.org/graph/v1/paper/DOI:10.2197/ipsjjip.23.246/citations | citations | none listed; the keyword search was refused (rate limit) |
| arXiv API, https://export.arxiv.org/api/query | tetrapak; "Sommerville tetrahedron"; Pentadral; pentadron; space-filler + seed + tetrahedron; Akiyama + tetrahedron | 0 hits, except arXiv:2512.07315 (longest-edge bisection of tetrahedra; unrelated) |
| Zenodo API, https://zenodo.org/api/records | "25468198"; "Pentadral Complices"; title:tetrapak; title:tetrapaks; "tetrapak" AND "face to face"; "Sommerville" AND "tetrahedra" AND "seed" | only Seamons' record (25468198); no record cites it yet |
| Google Scholar, https://scholar.google.com/scholar | "tetrapak" "seed" Akiyama Seong "Pentadral Complices"; "a tetrapak is a seed" OR "tetrapak conjecture" | pages returned without any result entry (automated access; not confirmed by eye) |
| Web search (three queries) | tetrapak seed space-filler Akiyama Seong counterexample; "Pentadral Complices" "a tetrapak is a seed"; Seamons tetrapak five pieces / fewer than seven; Akiyama seed space-filler later paper | nothing on the conjecture beyond general pages (MathWorld Space-Filling Tetrahedron, an EPFL pentadron poster) |
| Seamons' own search (his p. 2, to 20 December 2026) | citations of the paper, arXiv, GitHub, Zenodo, DataCite, MathOverflow, AI registers | "no earlier witness resolving the conjecture"; he makes "no claim that seven is the smallest" |

Not reachable: the text of Akiyama and Matsunaga's 2024 chapters (Springer, not open) and
Google Scholar's "cited by" list by eye.

## Credits

J. Akiyama and H. Seong: the conjecture, seeds and complexes. J. W. G. Seamons: the first
counterexample (seven pieces) and the edge-sector argument, used here as engine A.
D. M. Y. Sommerville: the four space-filling tetrahedra. M. Goldberg: the families of
tetrahedral space-fillers; L. Baumgartner: T2. B. Dobbelaere, P. Kagey, D. Thomas and
A. R. Vindas-Meléndez: the polyform counts used as a check. DICTO: the question, the
three-corner cut of #126 and the idea of testing it on the enlarged tetrapak. Computation
with Claude Code.

## Files

`tp_core.py` (geometry, engine A) · `tp_complex.py` (engine B, verifier) · `tp_generic.py`
(engine G, verifier) · `crosscheck.py` (second corona search) · `q1_k3.py`, `q2_cuts.py`,
`q2_open.py`, `q2_complex.py`, `q3_minimal.py` · `summarize.py` → `RESULTS.txt` ·
`results_*.json` (every case, with lattices and placements of the tilings) · `log_*.txt` ·
`t_engineA.py`, `t_engineB.py`, `t_generic.py` (tests) · `run_all.sh`.
