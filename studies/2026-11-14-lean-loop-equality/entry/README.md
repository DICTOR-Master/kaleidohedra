# The Loop Equality in Lean

A Lean 4 / Mathlib formalisation of **Theorem 1 of DICTO's paper #102**,
*Every Site Hears the Same: the Loop Equality Is a Theorem* (Zenodo 2026,
[doi:10.5281/zenodo.24127070](https://doi.org/10.5281/zenodo.24127070)),
with its explicit count and an aperiodic companion.

Author and maintainer: DICTO. The Lean code was written with an AI agent
(Claude Code, Opus); see `formalization.yaml`, section `automation`.

## The result

Take any close-packed stacking σ : ℤ → ZMod 3 (neighbouring layers in different
positions; periodic or not) and its tetrahedral bond network: the network of
diamond, lonsdaleite, ice Ic/Ih, and every polytype and aperiodic stacking of
them. Then:

* **Loop Equality** (`loop_equality`, `nbLoops_finite`). At every site, the
  number of closed non-backtracking loops of length m equals the number at a
  site of diamond, for every m.
* **Explicit count** (`loop_count_eq`). That number is `loopCount m`, an
  explicit computable integer: 0 for odd m, and 24, 48, 480, 3432, 25704, …,
  27416593190640 for m = 6, 8, …, 34 (`loopCount_values`, `loopCount_values_34`).
* **Closed walks** (`W_closed`, with `bond_iff`). At every atom of every stacking
  the closed walks of length 2n number Σ_a C(n,a)² H(a), with H(a) the
  honeycomb closed-walk numbers: the Domb numbers 1, 4, 28, 256, 2716, …
  (`closedWalks_domb_small` for n < 10).
* **Local loop formula** (`Graph.loops_ncard_eq_FD`). In any graph, finite or
  infinite, in which every vertex has q + 1 neighbours and the same closed-walk
  counts, the closed non-backtracking loops at a vertex are an explicit integer
  combination of those counts.
* **Fibonacci stacking** (`fibonacci_isStacking`, `fibonacci_layer_type`,
  `isH_eq_word`, `fibonacci_not_periodic`, `fibonacci_loop_equality`). The
  stacking whose hexagonal layers follow the Fibonacci word is an aperiodic
  close-packed stacking, and the Loop Equality holds on it with the same count.
* **Polygons crossing each bilayer at most twice: Corollary A of #102**
  (`corollaryA1`, `corollaryA_everySite`, `polysAtMostTwice_finite`,
  `polysAtMostTwice_diamond_six_pos`). Polygons are minimal nonempty sets of bonds
  with every degree even (cycles). Those through a site with l edges that cross
  every bilayer at most twice are finitely many and as many at every site of every
  stacking as at diamond's site; at l = 6 there is at least one (a hexagon).
* **Profile by profile** (`corollaryA_profile`, `corollaryA_everySite_profile`).
  The same holds for each crossing profile (the number of crossings at each
  bilayer), as #102 states it; against diamond the profile is read from the site's
  bilayer (`profileFrom`).
* **Theorem B of #102, the flip formula** (`theoremB`, `theoremB_symmetric`).
  Flipping the c/h letter of one bilayer changes the number of polygons through a
  site below it by a finite sum counted before the flip (`theoremB`); in #102's
  own form, twice the change is minus the sum of products of the two halves'
  asymmetries under the half-turn (`theoremB_symmetric`).
* **Theorem 5 (a) of #102 to length 17** (`theorem5a_short`, `theorem5a_upto17`).
  At every site of every stacking the polygons through the site with l ≤ 17 edges
  are as many as at diamond's site, length by length; they are finitely many
  (`polysThrough_finite`).
* **Theorem 5 (b) of #102 at length 18** (`theorem5b_18`). At every site of every
  stacking the polygons of length 18 through the site are diamond's number minus
  #102's law term `law18`: for the lower atom of bilayer j,
  `12 h_{j-2} + 30 h_{j-1} + 42 h_j + 24 h_{j+1}` (h = 1 for the letter h), and the
  mirror image for the upper atom.

The non-backtracking loops are the rooted cycles counted by the Ihara zeta
function. For finite or periodic graphs, loop counts are usually reached through
the Ihara–Bass determinant formula; here the network is aperiodic in general,
and the count is proved at every single site, not on average.

## Files

- `Challenge.lean`: the statement surface (definitions and statements, every
  proof `sorry`), 29 compared theorems; read this first.
- `Solution.lean`: the same definitions and statements with proofs. Each proof
  transfers a theorem of the proof library (namespace `LoopEqualityProof`, whose
  definitions are copies of the Challenge's) by definitional unfolding, with
  small transfer lemmas for the recursive definitions; the values are checked
  again by kernel evaluation.
- `LoopEquality/`: the proof library (Defs, Graph, Levels, Network, Counts, Main,
  ClosedWalks, LocalFormula, Explicit, Fibonacci, Axioms; for Corollary A: Twist,
  Surgery, Polygons, TheoremA, CorollaryA1, Relabel, FlipRuns, Locality, Assembly,
  Finiteness, EverySite, Witness; for Theorem B: Linkage, Product, Degree, Parts,
  Transfer, Counting, TheoremB, Pairings, BSym; for Theorem 5 (b) at 18: ArcTable,
  FlipChange, Eighteen, Mt18, ShapeVal18, LetterLocal18, Complete18, CandTable,
  Prep18, Val18, Check18, CheckU, Cand2, CodeU, Data18T, Data18C, Data18V,
  Law18a–Law18e; for Theorem 5 (a): Split, MinRoot,
  Pairing14, Fourteen, FourPoint, Meet, Path, Enum, PathPairs, ArcCounts,
  Matching, Mt, Regroup, Sixteen, Weighted, ShapeVal, ArcLen, Height,
  LetterLocal, Complete16, Final16, Split16, Data16, Law16).
- `comparator.json`: the 29 compared theorems and the permitted axioms.
- `formalization.yaml`: metadata (v0.4).

## Proof account

The proof follows #102, Section 2, with two changes.

1. **Walks as coefficients** (`Levels`, `Counts`). A walk's planar displacement
   is the exponent of a monomial in the group ring ℤ[ℤ²], so the number of walks
   from x to y is a coefficient of a level generating function Q_i (this replaces
   #102's torus integral, Lemma 1). A gauge lemma (`Levels.Q_eq`) writes
   Q_i = H·E_i, where E_i depends only on N = up·dn, and N does not depend on
   the stacking (#102 fact (i); the layer gauge of He–Wilson–Ganesh 2024). With
   the conjugation and the order-3 rotation of ℤ² (`E_inv`), the walk counts at
   a site and along each kind of bond are the same for every stacking
   (`W_site`, `W_vert`, `W_cross`; #102 Lemma 2 (a), (b)).
2. **Loops from walks** (`Graph`). Non-backtracking walks are integer
   combinations of walks (the standard recursion, Hashimoto 1989, Bass 1992).
   The loops through a bond are determined by the walk counts on its four end
   pairs (`Graph.transfer`, #102 Lemma 3), and the loops at a vertex are edge
   sequences (`Graph.loops_ncard`). Each bond is compared with a reference bond
   of diamond of the same kind, so diamond's symmetry group is not needed.
3. **The count** (`Main`, `LocalFormula`, `Explicit`). Every site has one
   vertical and three slanted bonds, which gives `loop_equality`. Summing the
   bond recursions over the bonds at a vertex leaves only closed-walk counts
   (`Graph.sum_F_eq`), which gives the local loop formula and, with `W_closed`,
   `loop_count_eq`.
4. **Closed walks** (`ClosedWalks`). On diamond two steps from an even level give
   (1 + gY)(1 + ḡY⁻¹) in ℤ[ℤ²][Y, Y⁻¹]; its n-th power's constant term is
   Σ_a C(n,a)² (gḡ)^a, and the constant term of (gḡ)^a is H(a).
5. **Fibonacci** (`Fibonacci`). The letter at k is h iff ⌊(k+2)α⌋ ≠ ⌊(k+1)α⌋,
   α = (3 − √5)/2; steps follow Jagodzinski's rule. If the stacking had a period
   p, then ⌊(np+2)α⌋ = nc for all n, forcing pα = c and √5 rational.

6. **Corollary A** (`Twist` to `Witness`). Flipping the c/h letter of bilayer k
   is the same as turning the far side of the cut at k (the vertical bonds of
   bilayer k) a half-turn. A polygon that crosses the cut at most
   twice is turned with it, by the half-turn about the midpoint of its two
   crossing points (the idea of Whitney's 2-isomorphism theorem, 1933); this is
   a bijection that keeps the length and the crossing profile (`TheoremA`).
   Polygons through a site lie in a finite window of bilayers (`Locality`), so
   every stacking is reached from diamond by finitely many flips inside the
   window, and the counts agree at every site, profile by profile
   (`corollaryA_everySite_profile`).
7. **Theorem B** (`Linkage` to `BSym`). A polygon crossing the cut at the set P
   of crossing points splits into a root linkage and a far linkage with ends P;
   the polygons through v with crossing set P are the pairs of linkages whose
   pairings close into one cycle. After the flip the far linkages are the
   half-turned ones, so the change of the count is a finite sum of products of
   root counts through v and far counts (`theoremB`), and, symmetrised under the
   half-turn g, 2 · Δ = −Σ A_w · A_f (`theoremB_symmetric`).
8. **Theorem 5 (a) to length 17** (`Split` to `Law16`). By locality and the
   finite chain of flips of step 6, it suffices that one flip at any bilayer k
   leaves the count at length l unchanged at every site (`theorem5a_of_law`).
   The network is bipartite, so odd lengths have no polygons. A polygon with
   four or more crossings has at least 4 bonds on each side, so for l < 12 every
   polygon crosses each cut at most twice and step 6 applies
   (`theorem5a_short`). For l = 12, 14, 16 only four crossing points occur, and
   by Theorem B the change is the sum of the terms W · A_f (root count through v
   times far asymmetry; `flip_of_sum`). Two lemmas remove the terms with a side
   of minimal size: a far linkage with as many edges as crossing points has
   A_f = 0 (`Af_min`), and the terms whose root linkage is minimal cancel in
   pairs under a half-turn combined with the swap of the middle points, the root
   side read through the mirror of the stacking (`minRoot_zero`). This settles
   l = 12 and l = 14 (`flipLaw_14`). At l = 16 the remaining terms have 6 bonds
   on each side, i.e. pairs of arcs of 2 and 4 bonds:
   * locality of the asymmetry: A_f(P) = meet(gP) − meet(P), the number of pairs
     of far arcs that share an atom (`fc_four`, `Af_four`);
   * arcs are simple paths, listed by a verified enumerator (`ext`, `mem_ext`,
     `ext_nodup`, `arcList`), so W and A_f are computable counts (`Wc_four`,
     `Af_four_enum`);
   * arcs of at most 4 bonds stay in bilayers k and k + 1 (`arc_layer`; on the
     root side k − 1 and k by the mirror), so the terms depend only on the
     letters of bilayers k − 1, k, k + 1 (`G16_congr`) and are evaluated on
     two-letter stackings (`G16_eq_b`);
   * the sum over crossing sets is regrouped by lattice translation, with v
     moved instead (`regroup`, `sum16_regroup`, `sum_through_eq_weighted`);
   * completeness: every translation class with a non-zero term has a
     representative among 17 listed shapes per far letter, found from the 384
     anchored meeting pairs (`candQuads`, `G16_complete`, `G16b_complete`).
   The kernel then evaluates the listed shapes in 1,507 small checks
   (`Data16`: 102 far asymmetries, 918 root weights, 486 completeness pieces,
   and the shape sums), giving a zero change at l = 16 (`flipLaw_16`) and
   `theorem5a_upto17`.

Computational components: the values for m ≤ 34, the Domb comparison for n < 10,
the Ihara–Bass comparison for m ≤ 12, the word check for positions < 100 and the
length-16 certificates of step 8 (`Data16`, with Lean's time limit lifted for
them) are kernel evaluations (`decide`, `decide +kernel`). No `native_decide`, no `sorry`
outside `Challenge.lean`; `#print axioms` gives only `propext`,
`Classical.choice` and `Quot.sound` (module `LoopEquality.Axioms`).

## Correspondence with #102

| #102 | Lean (`DictoLoopEquality.`) |
|---|---|
| network of a stacking, loops | `IsStacking`, `diamond`, `Atom`, `IsSite`, `shortVecs`, `Bond`, `nbLoops` |
| Theorem 1 | `loop_equality`, `nbLoops_finite` |
| Theorem 1, "Explicitly", and the table of t_m | `loopCount`, `loop_count_eq`, `loopCount_values`, `loopCount_values_34` |
| Ihara–Bass series | `iharaBass`, `loopCount_eq_iharaBass_small` (m ≤ 12 only) |
| Lemma 2 (a), Proposition | `W_closed`, `closedWalks`, `closedWalks_domb_small` (n < 10 only) |
| Lemma 3 | `Graph.transfer`; summed: `Graph.loops_ncard_eq_FD` |
| Fibonacci stacking (#102 checks) | `fibonacci`, `fibonacci_*`, `isH_eq_word` |
| Lemmas 1, 2 (one flip is one twist); Theorem A for polygons crossing a bilayer at most twice; Corollary A (every stacking) | `IsPolygon`, `IsAbove`, `Crosses`, `crossings`, `polysAtMostTwice`, `corollaryA1` (library: `flip_is_twist`, `halfturn_two_points`, `surgery_polygon`, `bijOn_two_crossings`, `ncard_polysA1_flip`, `polysA1_local`) |
| Corollary A at every site, finite, not empty | `corollaryA_everySite`, `polysAtMostTwice_finite`, `polysAtMostTwice_diamond_six_pos` |
| Corollary A for each crossing profile | `polysWithProfile`, `corollaryA_profile`, `profileFrom`, `corollaryA_everySite_profile` |
| product structure (a polygon = two linkages joined at the cut, one cycle) | library: `polygon_deg_le_two`, `parts_to_polygon`, `polygon_to_parts`, `flip_transfer` |
| Theorem B | `theoremB` (counting form: `flipPairs`, `stayPairs`, `window`), `theoremB_symmetric` (#102's form: `rootCount`, `farCount`, `asymBelow`, `asymAbove`, `crossingFamily`, `pairingIndex`) |

**Not formalised:** the Ihara–Bass series for all m; Bala's identity for all n;
the cut-and-project = substitution identity of the Fibonacci word at every
position (classical, Morse–Hedlund 1940, Lothaire 2002); #102 Corollaries 1–3
and Lemma 2 (c); Theorem A for four or more crossings (its symmetric cases),
Theorem 5 (b) at length 20; equality of the vertical and slanted bond walk counts (not
needed).

## Literature and novelty

Known and credited: equal **closed-walk** counts in cubic and hexagonal ice
(Nagle 1966) and in periodic polytypes (Thorpe 1972); equal band structures of
all close-packed stackings through a layer gauge (He–Wilson–Ganesh 2024);
the non-backtracking recursion and the Ihara–Bass formula (Ihara 1966,
Hashimoto 1989, Bass 1992); for periodic stackings, the **site-averaged** loop
counts follow from Thorpe together with the Bass formula for periodic graphs
(Guido–Isola–Lapidus 2008); the Domb numbers (Domb 1960; OEIS A002895, with
Bala's chain form); Sturmian words (Morse–Hedlund 1940; Lothaire 2002).

A literature search (web and arXiv queries on non-backtracking walks, Ihara zeta
functions, walk-regular infinite graphs and polytypes; the 17 works citing
Thorpe 1972, by title; the Palomar database; the author's reference library)
found no earlier statement of the loop equality at every site, or for
aperiodic stackings. It is close to known results, and we claim no more than
this:

* the formal proof of `loop_count_eq` uses only the closed-walk counts
  (`W_closed`, Thorpe's equality extended to all stackings) and the local loop
  formula for (q+1)-regular graphs with equal closed-walk counts, which is a
  short consequence of the Hashimoto–Bass recursion; `loop_equality` follows
  from it;
* a loop of length m at a site sees only a bounded window of layers, and every
  such window occurs in a periodic polytype, so the aperiodic case reduces to
  the periodic one by locality;
* per-vertex and rooted Ihara zeta functions of infinite graphs are studied by
  Grigorchuk–Żuk (2004) and Lenz–Pogorzelski–Schmidt (2019).

What the entry adds is the explicit per-site statement for every close-packed
stacking, the explicit count, and a complete machine-checked proof. The
Fibonacci stacking and its aperiodicity are classical; only the loop statement
on it is new, as an instance of the main theorem. We know of no earlier Lean
formalisation of these statements.

Research context: polytypes and stacking disorder in close-packed materials,
spin ice and the residual entropy of ice polytypes (Isaev–McKay–Zhang 2024;
Xu–Lin–Zhang 2025; Chen–Ran 2026), and zeta functions of infinite and
aperiodic graphs (Clair–Mokhtari-Sharghi 2001; Guido–Isola–Lapidus 2008).

## Build and check

```text
lake exe cache get
lake build
python3 scripts/check-lean-sources.py
./scripts/verify-comparator.sh
```

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

## Licence

Apache-2.0 (`LICENSE`). The cited papers keep their own licences (DICTO's papers:
CC BY-SA 4.0).
