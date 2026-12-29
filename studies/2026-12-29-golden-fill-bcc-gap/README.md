# The golden fill G′ of the bcc gap (10.22%): the golden zonohedra kit — 2026-12-29

DICTO · dictospheres.com · study with Claude Code

**Purpose.** DICTO, 29 Dec (Q4 C): fill the gap that his Ogdoecontahedra (OG) leave when packed body-centred
cubic, hexagon to hexagon, with pieces of the golden zonohedra kit: the two golden rhombohedra (acute and
obtuse), the Bilinski rhombic dodecahedron, the rhombic icosahedron and the rhombic triacontahedron; fewest
kinds, fewest pieces, exact. First step: golden rhombohedra alone. He had been told that this is likely
impossible "because rhombohedra have parallel faces in pairs": prove or refute.

**Status: exact computations done, 44 checks passed, 0 failed. The proof in §3 is new in this use; an
independent review (below) found that it holds with fixes, and the fixes are now in §3. A prior-art search
was made (§6); several of the classical sources could not be read in full.**

Everything below is exact in ℚ(√5) (`scripts/golden_fill_gap.py` → `results/golden-fill-gap.txt`, `.json`).

## Verdicts

| Question | Verdict |
|---|---|
| (1) The gap | One connected region (not separate cells). Per copy 132 + 72φ unit volumes, **10.2161%** of space, as paper #36. All walls golden: per copy 6 whole rhombi and 24 L-shaped hexagons; 24 sharp edges of 36° |
| (2) Golden rhombohedra alone | **Impossible** for rhombohedra set along the packing's own five-fold axes: any sizes, mixed sizes, face to face or not, periodic or not |
| The reason he was given (parallel faces in pairs) | **Not the reason.** The gap passes that test: every wall direction has equal area on its two sides. The real obstacle is a count by orientation class (§3) |
| (3) The full kit | **Impossible** for kit pieces set along the packing's five-fold axes. All five solids are sums of the same twenty classes with weight +1, so no kit of them set along those axes, of any sizes, fills the gap. No smallest kit exists in that setting |
| What any exact fill must contain | In every large part of the packing, pieces that have an edge off the packing's five-fold axes (this includes kit pieces turned out of the packing's frame) |
| Not covered | Kit pieces turned out of the frame (faces no longer parallel to the walls). Open |

## 1. The gap, exactly

**Frame and unit.** The OG's exact corners (study 2026-11-05-og-pentagons, `step1-ocd-exact.json`) sit in the
icosahedral frame whose five-fold axes are d₁…d₆ = (0, φ, 1), (1, 0, φ), (φ, 1, 0), (0, −φ, 1), (1, 0, −φ),
(−φ, 1, 0). The other icosahedral frame of the same cube, (0, 1, φ), fails the check; the first run of the
script used it and stopped there. One unit u = 2/(9φ²) of the OG frame; all lengths below are in units of
u·|d| (this unit is the paper's φ|v|/9).

**Checked against the sources.**
- The OG's golden envelope is the rhombic triacontahedron RT(3) of edge 3, inradius 2/3 in the OG frame: the
  OG reaches each of its 30 faces and no further.
- Joint hexagons lie on |x| + |y| + |z| = 2φ/3, so the eight joined neighbours sit at (4φ/9)(±1, ±1, ±1).
- Each joined pair of envelopes overlaps in exactly one **oblate golden rhombohedron of edge 2**; only the
  eight joined neighbours overlap a copy, and no three overlap.
- G′ = space minus the union of the envelopes (paper #36, §6: the golden region less the 24 GBPCs).

**Volume (per copy, unit volumes u³).** Cell 672 + 1088φ = 32φ⁹; envelope 540 + 1080φ; four overlaps 64φ;
gap **132 + 72φ**. Share of space −831/8 + (93/2)√5 = **0.102161**. In OG units the gap is
704/81 − 928√5/243 per cell of one copy and one overlap is (−704 + 320√5)/729, both as in paper #36.

**Shape.** G′ is not a set of separate cells. It is one connected region running through the whole packing
(its boundary is connected: each envelope's surface less eight corner patches is connected, and joined
envelopes share the rim of their overlap). Per copy:
- **Walls:** 30, all in golden planes (normal to two-fold axes). 6 whole golden rhombi of edge 3, facing the
  six second neighbours along the cube axes; 24 L-shaped hexagons, each an edge-3 rhombus less an edge-2
  corner where an overlap bites. Wall area 174 unit rhombi.
- **Normals:** all 15 golden normals occur, each with equal wall area on its two sides.
- **Edges:** all along five-fold axes. 24 convex edges per copy (the six rim edges of each overlap), each
  opening at exactly 36° (cos = φ/2).
- **Slabs:** between second neighbours a flat slab of thickness 2/φ units (0.104919 in the OG frame).

## 2. Tests that do not obstruct (possibility side)

- **Face normals.** Every face of every kit solid is normal to a two-fold axis; so is every wall of G′.
  No obstruction. Control on the fail side: the star tips of the larger region G (paper #36) are normal to
  (1, 1, 1), which is not a golden normal; that is why G needed the GBPC.
- **Parallel faces in pairs.** A union of solids with parallel faces in pairs has, in every direction, equal
  wall area on both sides. G′ has this property in all 15 directions, and its Hadwiger edge invariant
  vanishes (paper #36). No obstruction. So the reason DICTO was given does not prove anything here.
- **Volume.** One size (edge 1) would need 66 prolate and −30 oblate, the count of paper #36. With mixed
  sizes volume allows a fill: 46 prolate of edge 1 and 10 oblate of edge 1/φ have exactly the gap's volume.
  So volume alone does not decide it either.
- **Dehn invariant.** Zero for G′ (a combination of zonotopes, paper #36). No obstruction.

## 3. The obstacle: a count by orientation class

**Classes.** Three of the six axes span a rhombohedron; there are 20 choices: 10 prolate classes and 10
oblate classes. Four of the oblate classes are *joint classes*: the overlaps along the four cube diagonals.

**Theorem.** Let G′ be cut into parallelepipeds whose edges are parallel to the six five-fold axes of the
packing, with **finitely many pieces in every bounded region**. The pieces may have any sizes, the three
edges of one piece may differ in length, the pieces need not meet face to face, and the cutting need not
repeat. For a piece with edges ℓ₁, ℓ₂, ℓ₃ call ℓ₁ℓ₂ℓ₃ its lifted volume (its volume divided by 2φ² for a
prolate class, 2φ for an oblate class). Then for each of the 20 classes the lifted volume of the pieces of
that class in a cube of N³ cells equals N_class · N³ up to an error of order N², with

| Class | N per copy |
|---|---|
| 4 prolate classes | 9 |
| 6 prolate classes | 5 |
| 4 joint oblate classes | 9 |
| 6 other oblate classes | **−11** |

Lifted volumes are positive, so six classes would need a negative amount. **No cutting of G′ into pieces set
along the packing's five-fold axes exists.** The walls fix how much volume each of the 20 orientations must
fill.

The numbers add up to 66 over the prolate and −30 over the oblate classes, the count of paper #36, which was
found there by a different route (Galois conjugation, one size, face to face). They also reproduce the gap's
volume exactly.

**Proof.**

*Step 1. Two axes per plane.* Each golden plane contains exactly two of the six axes (checked). So wherever
two pieces touch along part of a plane, their faces there are parallelograms on the same two axes.

*Step 2. The lift.*
- *Inside.* On each piece send a step t·dᵢ to t·eᵢ in six dimensions. This gives a field that is constant on
  each piece, and by step 1 its part along every shared face is the same on both sides. With finitely many
  pieces in every bounded region the total face area there is finite, so the field has no curl and is locally
  the derivative of a continuous map X, linear on each piece. X is defined up to a constant, and up to
  periods round the loops of G′.
- *On the walls.* The six axes are independent over the rationals (their 6 × 6 determinant is 8, not zero),
  so a point has at most one set of rational coordinates on the six axes. Every wall edge lies along an axis
  and has rational length (3, 2 or 1). So every wall corner, measured from one envelope's centre, has
  rational axis coordinates, and "rational axis coordinates" is one well-defined map on all wall corners,
  linear on each wall along its two axes. A piece face on a wall lies along the same two axes (step 1), so on
  the walls X is this map plus a constant on each connected part. Being one map, it has no periods round any
  loop on the walls. The lift of a bond is (3, 3, 3, −1, −1, −1) and its turns, and the four bond lifts add
  to zero (checked).
- *No periods at all.* Every loop of G′ is homologous to a loop on its walls (Mayer–Vietoris for the gap and
  the union of envelopes in space), so X has no periods. The walls form one connected surface (§1), so
  after fixing one constant X is a single continuous map on all of G′, and on the walls it is the same for
  every cutting.

*Step 3. Comparison with a repeating map.*
- *The map Y exists.* Let A be the linear map that sends each bond to its lift. On the walls, X − A repeats
  with the packing. No two envelopes touch except bonded ones (checked: every other pair is separated along a
  golden normal, the nearest being second neighbours, 2/φ apart), and bonded envelopes share the rim of their
  overlap. So wall points that are close in space are close along the walls, the wall values have a bounded
  stretch, and X − A extends from the walls to all of G′ as a repeating function with a bounded stretch. Call
  the result Y: it has the same wall values as X and Y − A repeats with the packing.
- *X stays near Y.* X stretches no segment by more than a fixed factor (finitely many classes), and every
  point of G′ lies within a fixed distance of a wall, where X = Y. So X − Y is bounded on G′, by a bound
  that does not depend on the cutting.
- *Stokes.* For a class {i, j, k} the form dxᵢ ∧ dxⱼ ∧ dxₖ, pulled back by X, is ± the lifted volume on
  pieces of that class and zero on all other pieces. Pulled back by X and by Y, the two forms differ by an
  exact form whose potential carries a factor X − Y: it vanishes on the walls and is bounded elsewhere. Over
  a cube of N³ cells the only boundary left is the cut faces of the cube, of area of order N². So the two
  totals differ by **an error of order N²**. Nothing here uses a repeating cutting; only the walls repeat.

*Step 4. The value for Y.*
- Extend Y through the envelopes to all of space, still repeating up to A. Its integral over one cell is the
  3 × 3 minor of the lifted lattice in rows i, j, k (the integral of a constant form does not change under
  such a deformation).
- The union of the envelopes is not a union of whole triacontahedra, so its share is taken on lifted
  surfaces: **union = envelopes − overlaps.** This is justified because the lifts of two bonded envelopes
  agree on the rim of their overlap (the rim edges are axis edges of both, and the bond lift was defined so
  that the two corner lifts match), so the surface of each overlap carries the lift of an oblate
  rhombohedron of edge 2. The surface integrals, computed directly: **27 for every class on RT(3); 8 for the
  overlap's own class, 0 for the other 19** (checked; for face-to-face cuttings of a zonohedron this is
  Shephard 1974, statement (56)).
- Hence N = ± minor − 27 + 8·[joint class], with four overlaps per copy, one in each joint class. ∎

Step 3 follows the count of paper #36 §6 (`FABLE-GBPC-COUNT-CHECK.md`), with the real lift in place of
Galois conjugation. That change is what removes the need for one size and for face-to-face contact:
conjugation needs corners in the golden module, the lift does not.

**Controls** (the review adds controls on actual tilings, below).
- *Must pass:* triacontahedra RT(1) on the bcc lattice with bond d₁ + d₂ + d₃ (the known packing in which
  triacontahedra sharing an oblate rhombohedron along the three-fold axes fill space): gap volume 0, and all
  20 class numbers come out 0. The same at three times the size: all 0.
- *Must fail (rerun after the review):* the lift (2φ, 2φ, 2φ, 0, 0, 0) projects to the same bond but is not
  the lift the walls give, (3, 3, 3, −1, −1, −1). It would yield totals 68.89 and −34.67 in place of 66 and
  −30, with the volume still right. So the volume cannot tell the lifts apart, and the agreement with paper
  #36's independent count can.
- *Family:* RT(3) with bond lift (3, 3, 3, −j, −j, −j). j = 0: no gap, no negative class. j = 1: the OG
  packing, six negative classes. j = 2: overlap of edge 1, twelve negative classes. j = 3 (rechecked): the
  envelopes meet at corners only (overlap edge 0, no overlapping neighbours), gap share 0.375; the formula
  gives twelve negative classes, totals 162 and 162, and reproduces the gap volume. At j = 3 the walls hang
  together only through those corner points, so there the theorem's proof needs a separate look; the numbers
  are the formula's values only.

## 4. The full kit

Each kit solid is a zonohedron on some of the six axes, so it cuts into rhombohedra of its own edge, one per
class of its axes (checked for every choice of axes):

| Solid | Axes | Classes (prolate + oblate) |
|---|---|---|
| Golden rhombohedron, acute / obtuse | 3 | 1 + 0 / 0 + 1 |
| Bilinski rhombic dodecahedron | 4 | 2 + 2 |
| Rhombic icosahedron | 5 | 5 + 5 |
| Rhombic triacontahedron | 6 | 10 + 10 |

Every class enters with weight +1, so a fill by kit pieces of any sizes, set along the packing's five-fold
axes, is a cutting of the theorem's kind and cannot exist. The same holds for every convex solid all of whose
edges are parallel to the six axes: a face needs two edge directions, two axes span a golden plane, and that
plane holds no third axis (step 1), so every face is a parallelogram; a convex solid whose faces are all
centrally symmetric is a zonohedron (Alexandrov; Coxeter, Regular Polytopes §2.8, not re-read here); and a
zonohedron cuts into one parallelepiped per triple of its edge directions (Shephard 1974, Theorem (54) and
statement (56)).

**What a fill must contain.** In every large part of the packing an exact fill needs pieces with an edge off
the five-fold axes (two golden planes can also meet along two-fold, three-fold and other lines), or pieces
turned out of the frame. This agrees with paper #36, where only the Mudra and the Crown Jewel among the Bodhi
pieces could pay the oblate deficit.

## 5. Scope and what is open

- **Proved (reviewed, fixes applied):** no fill of G′ by golden rhombohedra or by the golden zonohedra kit
  when the pieces are set along the packing's five-fold axes and finitely many lie in every bounded region;
  any sizes, any mix, face to face or not, periodic or not. For pieces set along the packing's five-fold
  axes this closes the case paper #36 §6 left undecided ("whether G′ has a tiling that is not face to face").
- **Not proved:** "golden rhombohedra of any sizes cannot fill G′" without the clause "set along the
  packing's five-fold axes". A rhombohedron turned in a wall plane has edges off the axes; a plane may then
  hold more than two edge directions and the lift of step 2 is not available. Open.
- **Open:** cuttings with pieces piling up without end in a bounded region (outside the hypothesis).
- **Open:** the smallest set of extra pieces that completes a golden fill (paper #36: the best build with
  Bodhi pieces reaches 66.9%).
- **Open:** the family member j = 3 (corner contact only).

## 6. Prior art for the class count (search of 29 Dec)

**Sources checked, and how far each was read.**

| Source | Read | What it gives |
|---|---|---|
| Shephard, *Combinatorial properties of associated zonotopes*, Canad. J. Math. 26 (1974) 302–321 | full text | Theorem (54): every zonotope has a cubical dissection and all have the same number of cubes. Statement (56): each dissection has exactly one cube for each independent set of n components. (57): the volume formula. His dissections are cell complexes, that is face to face |
| Linde, Moore and Nordahl, *An n-dimensional generalization of the rhombus tiling*, DMTCS Proc. AA (2001) 23–42 | abstract, §1–2, Lemma 1 | Rhombohedra on four axes (the faces of a 4-cube); a one-dimensional height function, single-valued on simply connected regions. No count by class, no six axes |
| Kenyon, *Tiling a polygon with parallelograms*, Algorithmica 9 (1993) 382–397 | review (zbMATH) and later papers that cite it; the publisher's page did not load | A polygon can be tiled by parallelograms exactly when its edges can be matched by chains of tiles; quadratic-time algorithm. Whether it states the area per pair of directions was not seen |
| Kannan and Soroker, *Tiling polygons with parallelograms*, Discrete Comput. Geom. 7 (1992) 175–188 | abstract snippet only | Necessary and sufficient conditions for a polygon, and a description of all its tilings |
| Thurston, *Conway's tiling groups*, Amer. Math. Monthly 97 (1990) 757–773 | descriptions in later surveys only | Height function for lozenge and domino tilings, fixed on the boundary |
| Conway and Lagarias, *Tiling with polyominoes and combinatorial group theory*, J. Combin. Theory A 53 (1990) 183–208 | descriptions in later surveys only | Boundary-word invariants as necessary conditions for a tiling |
| de Bruijn (1981); Kramer and Neri (1984); Katz and Duneau (1986) | not reached | The lift of rhombus and rhombohedron tilings to higher dimension (as cited in paper #36) |
| Random-tiling literature (Henley; Li, Park and Widom, J. Stat. Phys. 66 (1992) 1) | search snippet only; the paper did not load | Tile densities of a periodic tiling are tied to its phason strain, that is to the lifted cell |
| Richter-Gebert and Ziegler, *Zonotopal tilings and the Bohne–Dress theorem* (1994) | search snippet only | Zonotopal tilings correspond to lifts of the oriented matroid |

**Known.**
- The lift to six dimensions, and that it is single-valued on simply connected regions.
- For a zonohedron cut face to face into parallelepipeds: exactly one piece per class (Shephard 1974).
- For a repeating tiling, that the tile numbers per class follow from the lifted cell. This is the 3 × 3
  minor of step 4. It is very likely stated in the random-tiling papers; I could not read one to confirm, so
  no credit line is written for it yet.
- Counting through a boundary-fixed lift and Stokes, for one size and face to face: paper #36 §6.

**Not found in what was read.** The count for pieces of any sizes that need not meet face to face; the count
on a region without end whose walls repeat, with the O(N²) error; and its use on G′ with the result −11.
"Not found" covers only the sources above, three of them in full or in part. Kenyon 1993 treats tilings that
need not be edge to edge and is the most likely place for a plane version; it must be read before any claim
of novelty for the lemma is made in a paper.

## Credits

The kit: Kowalewski (1938) for the building game of golden rhombohedra and the triacontahedron; Bilinski
(1960) for the rhombic dodecahedron of the second kind; the rhombic icosahedron is Fedorov's. The gap, the
GBPC, G′, the one-size count and the Stokes argument: paper #36, Golden Bodhi Pyrochlore (DICTO DOI
10.5281/zenodo.23451210) and its study 2026-10-16-ocd-pyrochlore. One parallelepiped per class in a zonohedron:
Shephard (1974). The method of additive counts goes back to Dehn (1903). The fixes to §3 are the independent
review's (below).

## Files

- `scripts/golden_fill_gap.py` — the whole computation; input `../2026-11-05-og-pentagons/step1-ocd-exact.json`.
- `results/golden-fill-gap.txt` — the run log (44 PASS, 0 FAIL); `results/golden-fill-gap.json` — the numbers,
  including all 20 class values and the controls.

## Mistakes caught on the way

- After the review: the family label read (3, 3, 3, j, j, j); it is (3, 3, 3, −j, −j, −j). For j = 3 I first
  wrote totals of 150 and −150 into a check without computing them; the computed totals are 162 and 162.

- First run used the frame (0, 1, φ); the OG data is in (0, φ, 1). Caught by the envelope check; fixed.
- "Per cell" in paper #36 is the cell of one copy, not the cube of two; my first comparison doubled it.
- I expected the four joint oblate classes to be the negative ones. The computation says the opposite: the
  joint classes get +9 and the six other oblate classes −11. The check was rewritten to the computed result.

## Independent review (29 Dec)

**PROOF HOLDS WITH FIXES.** Reviewer: a separate Claude Code session, asked to break the proof. The theorem
and all 20 class numbers stand. The proof text of §3 has four steps that are stated too briefly to count as
proved and one missing hypothesis; each is closed below. No step failed. Own code, exact in ℚ(√5), run on the
compute host: `review/review_recompute.py` → `review/review-recompute.txt` (71 PASS, 0 FAIL).

### The statement as it should read

Let G′ be cut into parallelepipeds whose edges are parallel to the six five-fold axes of the packing, with
**finitely many pieces in every bounded part** (pieces of any sizes, edges of one piece may differ in length,
no face-to-face rule, no periodicity). Then for each of the 20 classes the volume of the pieces of that
class, divided by the volume of the unit rhombohedron of the class, summed over a cube of N³ cells, equals
N_class · N³ up to an error of order N². Six classes have N = −11, so no such cutting exists.

Note that "lifted volume" ℓ₁ℓ₂ℓ₃ is just the ordinary volume of the piece divided by 2φ² (prolate) or 2φ
(oblate). The theorem says: **the walls fix how much volume each of the 20 orientations must fill.**

### The gaps, each named, and how each closes

1. **Missing hypothesis: finitely many pieces in every bounded part.** "Cut in any way" must exclude pieces
   shrinking towards a point or a face without end. Step 2 uses that a piecewise constant field whose part
   along each shared face agrees on both sides has no curl; with pieces piling up this needs the total face
   area in a bounded part to be finite. Add the hypothesis; it is the usual meaning of a tiling. Not proved
   without it.
2. **Step 2, the lift on the walls.** "Fixed by the walls themselves" needs a reason, and here it is: the six
   axes are independent over the rationals (6 × 6 determinant non-zero, checked), and every wall edge has
   rational length (3, 2 or 1). So along the walls the lift is the map "rational coordinates on the six
   axes". This is one well-defined map on all wall corners, so it has no mismatch round any loop on the
   walls; in particular the four bond lifts add to zero (checked). The step from wall loops to all loops of
   G′ (Mayer–Vietoris) is right. The "shrinking loop" sentence is right but is better replaced by: the field
   is constant on pieces and agrees along shared faces, so it has no curl.
3. **Step 3, the comparison map.** A map with the same wall values that repeats with the packing has to be
   shown to exist. It does: the wall values minus a linear map repeat with the packing, and they extend
   inwards with a bounded stretch because no two envelopes touch except the bonded ones (second neighbours
   are 2/φ apart, checked: no face, edge or point contacts). The Stokes step is then right: the difference
   of the two counts is the integral of an exact form whose potential vanishes on the walls (both maps agree
   there) and is bounded on the cut faces of the cube, so it is of order N².
   **Per copy, non-periodic tiling:** nothing in this uses a repeating tiling; only the walls repeat. The
   error is uniform, so the averages exist for every cutting and equal N_class.
4. **Step 4, "27 for an envelope, 8 for an overlap".** The union of envelopes is not a union of whole
   triacontahedra, so this needs the identity union = envelopes − overlaps on lifted surfaces: the lifts of
   two bonded envelopes agree on the rim of their overlap (the rim edges are axis edges of both), so the
   overlap's surface carries the lift of an oblate rhombohedron of edge 2. I computed all three terms as
   surface integrals of x_i dx_j ∧ dx_k over the lifted surfaces rather than assuming them: 27 for every
   class on RT(3); 8 for the overlap's own class, 0 for the other 19.
5. **§4, other convex pieces.** Right, with one more line: a face needs two edge directions, two axes span a
   golden plane, that plane holds no third axis, so every face is a parallelogram; a convex solid with all
   faces centrally symmetric is a zonohedron (Alexandrov; Coxeter, Regular Polytopes §2.8); a zonohedron
   cuts into one parallelepiped per triple of its edges (Shephard 1974). Edges of different lengths are
   allowed; the pieces are then parallelepipeds, which the theorem covers. Weight +1 for every class holds.
6. **Scope wording.** Every statement of the result must keep "set along the packing's five-fold axes".
   "Golden rhombohedra of any sizes cannot fill G′" without that clause is **not proved**: a rhombohedron
   turned in a wall plane has edges off the axes. §5 already says so; the verdict table and any paper must
   too.

Small slips, no effect on the result: the family label "(3, 3, 3, j, j, j)" should read
(3, 3, 3, −j, −j, −j); in step 2 integer lengths are not needed, rational is enough. I did not recheck the
family member j = 3 (corner contact only); j = 0, 1, 2 are confirmed (0, 6, 12 negative classes).

### The lemma, and whose it is

*Lemma.* Let a polyhedral region be cut into finitely many parallelepipeds with edges along vectors
d₁…d_n, no plane through two of them holding a third. Then there is a continuous map X to ℝⁿ, linear on
each piece, sending steps along dᵢ to steps along eᵢ; on each connected part of the boundary X is fixed by
the boundary up to a constant; and for each triple the signed volume of the pieces of that triple is the
integral of dxᵢ ∧ dxⱼ ∧ dxₖ over X, equal by Stokes to a boundary integral whenever X has no periods.

This is not new in kind. The lift is de Bruijn (1981), Kramer–Neri (1984), Katz–Duneau (1986). That the
boundary fixes the number of tiles of each kind is Thurston's height function (Conway's tiling groups,
1990) and Conway–Lagarias (1990) in the plane; Kenyon, *Tiling a polygon with parallelograms* (1993) for
parallelograms; Shephard (1974) for zonotopes; Linde, Moore and Nordahl (2001) for rhombohedra in higher
dimension. Those works count tiles in face-to-face tilings of bounded, simply connected regions. What I did
not find stated is the use here: pieces of any sizes without face-to-face contact, on an unbounded region
with repeating walls, read as volume per class per copy. **These references are from memory and must be
checked in the prior-art search before any credit line is written.**

### Numbers recomputed

All agree with §1 and §3: bond lift (3, 3, 3, −1, −1, −1) found as rational axis coordinates (a different
route from the study's "three steps out, three back"); cell 672 + 1088φ, envelope 540 + 1080φ, overlaps 64φ,
gap 132 + 72φ, share 0.102161; overlap = oblate rhombohedron of edge 2, exactly (cut out by one face of each
envelope); only the 8 bonded neighbours overlap. Class numbers: prolate 9 (four) and 5 (six); joint oblate 9
(four); other oblate **−11** (six); totals 66 and −30; volume reproduced; the four values are the four
orbits of the packing's symmetries on the 20 classes. The OG data was rechecked against RT(3) (102 corners
inside, all 30 faces reached, joint hexagons on |x| + |y| + |z| = 2φ/3).

### New controls on actual tilings

All tilings below use blocks of edge 1 with corners among the 64 lifted points of RT(1); the searches are
complete within that set.
- **Count fixed by the surface.** RT(1) has exactly 160 tilings by the 160 candidate blocks. Every one has
  one block of each class, as the surface integral says (1 for every class).
- **An actual tiling of space.** RT(1) less one corner block per diagonal can be tiled for 14 of the 16
  choices of corners (1 or 4 tilings each). One of them, repeated on the bcc lattice, is a tiling of all
  space by 16 blocks per cell (checked: full density, no overlaps with the 8 neighbour cells). Its count
  per class equals the signed 3 × 3 minor of the lifted lattice for all 20 classes. This tests the "value"
  step on a real tiling.
- **A tiled gap.** Envelopes on the even sites, gap on the odd sites of that packing. Gap = whole RT(1):
  formula gives 1 for all classes, as in all 160 tilings. Gap = the odd cells of the tiling above: formula
  gives the actual count (0 for the four joint classes, 1 for the others).
- **A gap that must fail, and does.** Gap = RT(1) less all 8 corner blocks: formula gives −1 for the four
  joint classes; the complete search finds no tiling. This is the small model of G′: negative class, no
  fill. Limit of this control: it rules out only unit blocks on the 64 points, not all sizes.

### What stays open after review

The hypothesis in 1 (pieces piling up); kit pieces turned out of the frame; the prior-art search.
