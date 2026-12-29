# The golden fill G′ of the bcc gap (10.22%): the golden zonohedra kit — 2026-12-29

DICTO · dictospheres.com · study with Claude Code

**Purpose.** DICTO, 29 Dec (Q4 C): fill the gap that his Ogdoecontahedra (OG) leave when packed body-centred
cubic, hexagon to hexagon, with pieces of the golden zonohedra kit: the two golden rhombohedra (acute and
obtuse), the Bilinski rhombic dodecahedron, the rhombic icosahedron and the rhombic triacontahedron; fewest
kinds, fewest pieces, exact. First step: golden rhombohedra alone. He had been told that this is likely
impossible "because rhombohedra have parallel faces in pairs": prove or refute.

**Status: exact computations done, 35 checks passed, 0 failed. The proof in §3 is new and has had no
independent review yet; it should have one before it enters a paper.**

Everything below is exact in ℚ(√5) (`scripts/golden_fill_gap.py` → `results/golden-fill-gap.txt`, `.json`).

## Verdicts

| Question | Verdict |
|---|---|
| (1) The gap | One connected region (not separate cells). Per copy 132 + 72φ unit volumes, **10.2161%** of space, as paper #36. All walls golden: per copy 6 whole rhombi and 24 L-shaped hexagons; 24 sharp edges of 36° |
| (2) Golden rhombohedra alone | **Impossible** for rhombohedra set along the packing's own five-fold axes: any sizes, mixed sizes, face to face or not, periodic or not |
| The reason he was given (parallel faces in pairs) | **Not the reason.** The gap passes that test: every wall direction has equal area on its two sides. The real obstacle is a count by orientation class (§3) |
| (3) The full kit | **Impossible**, same scope. All five solids are sums of the same twenty classes with weight +1, so no kit of them, of any sizes, fills the gap. No smallest kit exists |
| What any exact fill must contain | In every large part of the packing, pieces that have an edge off the five-fold axes, or pieces turned out of the packing's frame |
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

**Theorem.** Let G′ be cut in any way into parallelepipeds whose edges are parallel to the six five-fold
axes of the packing (in particular golden rhombohedra of any sizes; the pieces need not meet face to face
and need not repeat). For a piece with edges ℓ₁, ℓ₂, ℓ₃ call ℓ₁ℓ₂ℓ₃ its lifted volume. Then for each of the
20 classes the lifted volume per copy, averaged over large parts of the packing, is a fixed number N:

| Class | N per copy |
|---|---|
| 4 prolate classes | 9 |
| 6 prolate classes | 5 |
| 4 joint oblate classes | 9 |
| 6 other oblate classes | **−11** |

Lifted volumes are positive, so six classes would need a negative amount. **No such cutting exists.**

The numbers add up to 66 over the prolate and −30 over the oblate classes, the count of paper #36, which was
found there by a different route (Galois conjugation, one size, face to face). They also reproduce the gap's
volume exactly.

**Proof.**
1. *Two axes per plane.* Each golden plane contains exactly two of the six axes (checked). So wherever two
   pieces touch along part of a plane, their faces there are parallelograms on the same two axes.
2. *The lift.* Send a step t·dᵢ inside a piece to t·eᵢ in six dimensions. By 1 the lifts of two touching
   pieces agree on their common face up to a constant, so the lift continues from piece to piece. Around a
   piece edge it returns to itself: shrinking a loop towards the edge shrinks its lifted length to zero while
   the mismatch stays the same, so the mismatch is zero. Hence the only possible mismatches are along loops of
   G′, and every loop of G′ is homologous to one on its walls (Mayer–Vietoris for the gap and the envelopes in
   space). On the walls the lift is fixed by the walls themselves: every wall is an integer patch on its two
   axes. Since the walls form one connected surface, there is one continuous lift X of all of G′, and on the
   walls it does not depend on the cutting. Along a bond it advances by (3, 3, 3, −1, −1, −1) and its turns
   (three steps to the envelope's corner and three back, less one edge-2 overlap).
3. *Counting with a closed form.* For a class {i, j, k} the form dxᵢ ∧ dxⱼ ∧ dxₖ, pulled back by X, is the
   lifted volume on pieces of that class and zero on all others. It is exact, and X stays within a bounded
   distance of any fixed periodic map with the same wall values (every point of G′ is near a wall, and X
   cannot stretch a segment by more than a fixed factor). So by Stokes the totals over N³ cells differ from
   the periodic map's by O(N²).
4. *The value.* For the periodic map the integral over the cell is the 3 × 3 minor of the lifted lattice
   in rows i, j, k; over an envelope it is 27 for every class; over an overlap it is 8 for its own class.
   N = ± minor − 27 + 8·[joint class]. ∎

Step 3 follows the count of paper #36 §6 (`FABLE-GBPC-COUNT-CHECK.md`), with the real lift in place of
Galois conjugation. That change is what removes the need for one size and for face-to-face contact:
conjugation needs corners in the golden module, the lift does not.

**Controls.**
- *Must pass:* triacontahedra RT(1) on the bcc lattice with bond d₁ + d₂ + d₃ (the known packing in which
  triacontahedra sharing an oblate rhombohedron along the three-fold axes fill space): gap volume 0, and all
  20 class numbers come out 0. The same at three times the size: all 0.
- *Must fail:* the lift (2φ, 2φ, 2φ, 0, 0, 0), which projects to the same bond but is not the lift the walls
  give, would yield totals 68.89 and −34.67 in place of 66 and −30, with the volume still right. So the volume
  cannot tell the lifts apart, and the agreement with paper #36's independent count can.
- *Family:* RT(3) with bond lift (3, 3, 3, j, j, j): j = 0 no gap and no negative class; j = 1 the OG packing,
  six negative classes; j = 2 and 3, twelve negative classes.

## 4. The full kit

Each kit solid is a zonohedron on some of the six axes, so it cuts into rhombohedra of its own edge, one per
class of its axes (checked for every choice of axes):

| Solid | Axes | Classes (prolate + oblate) |
|---|---|---|
| Golden rhombohedron, acute / obtuse | 3 | 1 + 0 / 0 + 1 |
| Bilinski rhombic dodecahedron | 4 | 2 + 2 |
| Rhombic icosahedron | 5 | 5 + 5 |
| Rhombic triacontahedron | 6 | 10 + 10 |

Every class enters with weight +1, so a fill by kit pieces of any sizes, set along the packing's axes, is a
cutting of the theorem's kind and cannot exist. The same holds for every convex solid all of whose edges are
parallel to the six axes: by step 1 its faces are parallelograms, so it is a zonohedron on these axes.

**What a fill must contain.** In every large part of the packing an exact fill needs pieces with an edge off
the five-fold axes (two golden planes can also meet along two-fold, three-fold and other lines), or pieces
turned out of the frame. This agrees with paper #36, where only the Mudra and the Crown Jewel among the Bodhi
pieces could pay the oblate deficit.

## 5. Scope and what is open

- **Proved (pending review):** no fill of G′ by golden rhombohedra or by the golden zonohedra kit when the
  pieces are set along the packing's five-fold axes; any sizes, any mix, face to face or not, periodic or
  not. This closes the case paper #36 §6 left undecided ("whether G′ has a tiling that is not face to face").
- **Open:** kit pieces turned out of the frame. Their faces are then not parallel to the walls and the lift
  of step 2 is not available (a plane may then hold more than two edge directions).
- **Open:** the smallest set of extra pieces that completes a golden fill (paper #36: the best build with
  Bodhi pieces reaches 66.9%).
- **Not done:** a prior-art search for the class count. The lift of rhombohedral tilings to six dimensions is
  standard (de Bruijn 1981; Kramer and Neri 1984; Katz and Duneau 1986).

## Credits

The kit: Kowalewski (1938) for the building game of golden rhombohedra and the triacontahedron; Bilinski
(1960) for the rhombic dodecahedron of the second kind; the rhombic icosahedron is Fedorov's. The gap, the
GBPC, G′, the one-size count and the Stokes argument: paper #36, Golden Bodhi Pyrochlore (DICTO DOI
10.5281/zenodo.23451210) and its study 2026-10-16-ocd-pyrochlore. The method of additive counts goes back to
Dehn (1903).

## Files

- `scripts/golden_fill_gap.py` — the whole computation; input `../2026-11-05-og-pentagons/step1-ocd-exact.json`.
- `results/golden-fill-gap.txt` — the run log (35 PASS, 0 FAIL); `results/golden-fill-gap.json` — the numbers,
  including all 20 class values and the controls.

## Mistakes caught on the way

- First run used the frame (0, 1, φ); the OG data is in (0, φ, 1). Caught by the envelope check; fixed.
- "Per cell" in paper #36 is the cell of one copy, not the cube of two; my first comparison doubled it.
- I expected the four joint oblate classes to be the negative ones. The computation says the opposite: the
  joint classes get +9 and the six other oblate classes −11. The check was rewritten to the computed result.
