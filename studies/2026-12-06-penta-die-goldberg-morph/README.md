# The Penta-die halfway between the two hands of the Goldberg polyhedron GP(2,1), with Scutoid-Frusta between (6 December 2026)

For DICTO, not for publication. DICTO, 5 Dec: "this would be an interesting die to change into a regular Goldberg with
Scutoid-Frusta and back again"; "yes please". Computed on the compute host (each script ends with `FINAL ok`; logs in
`logs/`). Computation, checking and drafting with Claude (Anthropic).

> **Status box.** **Known:** the Penta-die (DICTO's name; the first certified closing die of #35, study 2026-12-04-gap-R14-L4)
> has 72 pentagonal faces and 110 corners. The Goldberg polyhedron GP(2,1) (Goldberg 1937; T = 7) has 12 pentagons, 60
> hexagons and 140 corners. It is chiral, and its mirror image is GP(1,2). **New here:** the claim is proved on the maps,
> exactly. Splitting each of the Penta-die's 30 four-face corners into two three-face corners joined by a new edge gives
> GP(2,1) or GP(1,2), and nothing else. Of all 2^30 ways to split, exactly two turn every irregular face into a hexagon.
> These two are the two hands. In the other direction, shrinking the 30 two-fold edges of either hand to points gives back
> the Penta-die. A convex morph with planar faces runs GP(1,2) → Penta-die → GP(2,1), ending in the canonical GP(2,1).
> Stacking the morph's surfaces gives a layer of 60 Scutoid-Frusta and 12 frusta. **Prior art (credited):** the Penta-die's
> map is Hart's quinto-dodecahedron qD, and GP(2,1) is the whirled dodecahedron wD (extended Conway notation). We did not
> find the statement "qD is the common degeneration of wD and its mirror" in any source we checked (list below). It is the
> five-fold truncation of the classical relation between the deltoidal and pentagonal hexecontahedra (see Credits).
> **Question answered:** yes, the Penta-die is exactly the halfway point. It changes into a Goldberg polyhedron and back,
> along either hand.

## Results

**1. Combinatorics (exact; `scripts/combinatorics.py`, `logs/combinatorics.log`, `data/combinatorics.json`).**
- Penta-die: 72 pentagons: 12 regular ones on the five-fold axes (edge 0.325483659915) and 60 irregular ones in one orbit.
  110 corners: 80 where three faces meet and 30 where four meet. 180 edges. Map symmetry Ih: 60 rotations and 60
  reflections. The die was rebuilt from its normals and depths and matches the earlier study's 110 corners to 1e-12.
- The 30 four-face corners lie on the 15 two-fold axes, two on each. No regular face meets one: all four faces at each are
  irregular. Each irregular face meets exactly two of these corners.
- At each four-face corner the stabiliser in Ih has order 4: the half-turn and two mirrors. It acts transitively on the four
  faces, so four planes meeting in one point is **forced by symmetry**; it is not a coincidence of the depth. The four faces
  make a ring of edge-sharing faces with two opposite pairs. The half-turn keeps each pair, and both mirrors swap them.
- Split each such corner so that one opposite pair shares the new edge. That pair gains a side each, and the other pair
  stays the same. **Of the 2^30 choices, exactly 2 make every irregular face gain exactly one side** (exhaustive search). Both
  are invariant under the rotation group I, and a reflection carries one to the other. Each gives 12 pentagons (the regular
  faces, untouched) + 60 hexagons, 140 corners all of degree 3, and 180 + 30 = 210 edges.
- Independent GP(2,1): the class-III geodesic {3,5+}_{2,1}, built from the 3 Eisenstein-lattice points inside each face of
  an icosahedron (12 + 60 = 72 points), then convex hull and dual. Hand convention: from any pentagon, 2 steps straight
  across hexagons, turn 60° **left** (seen from outside), 1 step, and you reach a pentagon. Here all 60 such walks do.
  Its map has 60 rotations and no reflections, so it is chiral.
- Two independent tests agree: split choice "GP(2,1)" is isomorphic to the independent GP(2,1) as an oriented map, and its
  Goldberg-Coxeter walk turns left. The other choice is isomorphic to the mirror and turns right, so it is GP(1,2). As
  abstract graphs, without orientation, both are the C140 (I) cage graph.
- Common degeneration: in the independent GP(2,1), and in its mirror, exactly 30 edges are centred on two-fold axes.
  Contracting them takes one side from each hexagon and gives a map isomorphic to the Penta-die, with orientation.
- `scripts/quinto_check.py`: the Penta-die's map is isomorphic, with orientation, to t5oD = qD. This is the deltoidal
  hexecontahedron with its 12 five-fold corners truncated, built from the dodecahedron map. Quinto counts: v + 3e = 110,
  6e = 180, f + 2e = 72. Whirl counts: v + 4e = 140, 7e = 210, f + 2e = 72. The difference is exactly the e = 30 new
  edges.

**2. The morph (`scripts/morph.py`, `logs/morph.log`, `data/morph_check.json`, `data/canonical_gp21.json`).**
- Method (support numbers): each solid is the intersection of 72 half-spaces, so faces are planar and the solid is convex
  by construction. The half-spaces are the 12 five-fold normals at depth h5 and the I-orbit of
  u(θ, ε) = cos ε (cos θ D + sin θ D⊥) + sin ε m at depth h6. Here D = (0, φ, 1)/|·|, D⊥ points toward (1, φ², 0) in the
  mirror plane of the arc D–I, and m is that mirror's unit normal. The Penta-die is θ = 0.4324646172, ε = 0, h5 = 1,
  h6 = 1.001814023056679. **Moving the 60 normals off their mirrors (ε ≠ 0) keeps I and opens every four-face corner
  along one diagonal: ε > 0 gives GP(2,1), ε < 0 gives GP(1,2).**
- End point: the canonical GP(2,1), with all 210 edges tangent to the unit sphere. By symmetry there are four tangency
  equations, one per I-orbit of edges (60 + 60 + 60 + 30), in four unknowns. Solved with mpmath at 40 digits (residual
  9e-41): θ = 0.396128214730076453131572194267, ε = 0.0895948938372111350142887019433,
  h5 = 0.985321135949190572717423197560, h6 = 0.972732850565595865317929780746. Every edge touches the sphere at an interior
  point, and the tangency points have centroid 0. Pentagon edge 0.2480576606; hexagon edges 0.2480576606 to 0.2779611686.
  The longest are the 30 new edges. The canonical form is unique up to isometry (Mani 1971; Springborn 2005), so this is
  *the* canonical GP(2,1). All 15 starting points converged to it.
- Path: (θ, ε, h5, h6) runs linearly in |t| from the Penta-die (t = 0) to the canonical GP(2,1) (t = 1). For t < 0, ε
  changes sign, and P(−t) is then exactly the mirror image of P(t) (checked at t = 0.3, 0.7, 1). Checked at t = k/200,
  k = −200..200, in double precision. At every t ≠ 0, all 140 corners clear every other plane; the least margin is 5.8e-4,
  at |t| = 0.005. An independent half-space intersection finds the same corners: GP(2,1) for t > 0, GP(1,2) for t < 0.
  The 30 new edges are equal and positive. Their length is 0.001943, 0.088364, 0.16178 and 0.277961 at t = 0.005, 0.25,
  0.5 and 1 (close to proportional to t).
- At t = 1 the twelve pentagons have turned 13.106403° about their axes relative to the Penta-die's. The chirality shows up
  as this turn.

**3. The layer of Scutoid-Frusta (`scripts/layer.py`, `logs/layer.log`, `data/scutoid_frusta_layer.json`).**
Scutoid-Frusta (DICTO's geometric formalisation; distinct from the biological "scutoids" of Gómez-Gálvez et al. 2018, whom
we credit). Construction: the morph surfaces at t = 0, 0.1, …, 1 are stacked radially at radius 1 + 0.6t. The inside is
the Penta-die; the outside is the canonical GP(2,1) scaled by 1.6. Each of the 72 cells runs from its face on the
Penta-die to its face on GP(2,1). Its side walls are ruled between levels: each quadrilateral is split into four triangles
from its centre, the same split for both neighbours and for every symmetry image. Checks:
- each level lies strictly inside the next;
- every cell boundary is closed and consistently oriented;
- the volumes sum to vol(outer) − vol(inner) = 12.164592597767;
- 4000 random points of the layer each lie in exactly one cell (winding numbers: a numerical control).
- **60 Scutoid-Frusta** run from a pentagon on the Penta-die to a hexagon on GP(2,1), each of volume 0.1758561029. **12
  frusta** run from pentagon to pentagon, turned 13.1°, each of volume 0.1344355354.
- Cells in contact along an edge: 180 pairs on the Penta-die, 210 on GP(2,1). The 30 new pairs are the opposite pairs at the
  30 four-face corners. The swap's Y-corner sits exactly on the Penta-die, where four cells meet in a point. In the
  enumeration's convention (study 2026-11-24-scutoid-frusta-enumeration) this is the four-edged limit case.
- Planar side walls: `scripts/planar_walls_search.py` keeps the Penta-die inside and asks for an I-symmetric outer surface
  with every wall planar. From 135 starts, all valid roots have ε = 0 (|ε| ≤ 4e-14): they are die-type outer surfaces, not
  Goldberg polyhedra. **Open, with the blocker stated:** no Goldberg outer surface with planar walls was found. This is a
  numerical locator, not a proof that none exists. The walls are therefore ruled, not flat, so these are Scutoid-Frusta of
  the general tier, not the convex one.

**4. Data for an app slider (`data/morph_samples.json`).** The file has the parameter formula, the frame, the 60
rotations, face lists for each branch (faces_plus / corner_triples_plus for t > 0, and the minus lists for t < 0), and
21 samples t = −1, −0.9, …, 1. Each sample gives vertices and parameters; t = 0 also carries the Penta-die itself
(110 corners, pentagons). Corner k is the point on the three planes in corner_triples[k]. At t = 0 the two corners of each
new edge coincide, so the same labels animate continuously. Faces 0–11 are the pentagons; 12–71 are the faces that change.

**5. Figures** (also in the reading folder):
- `figures/penta-die-goldberg-morph.png`: the solids at t = −1, −1/2, 0, 1/2, 1, viewed down a two-fold axis and in a
  general view. Slate: the 12 pentagons. Sand: the 60. Orange: the new edges (at t = 0, dots at the four-face corners).
- `figures/penta-die-goldberg-scutoid-frusta.png`: the 72 cells pulled apart (front half), with one Scutoid-Frustum shown
  from the side and from outside.

## Credits
- M. Goldberg, "A class of multi-symmetric polyhedra", Tohoku Math. J. 43 (1937) 104–108: the polyhedra GP(m, n).
- H. S. M. Coxeter, "Virus macromolecules and geodesic domes" (1971): the geodesic {3,5+}_{m,n} and the lattice
  construction used in `combinatorics.py`.
- G. W. Hart, extended Conway notation: quinto q and whirl w. Wikipedia, "Conway polyhedron notation" (library copy 2026)
  states the counts and qD = t5deD. Wikipedia, "Goldberg polyhedron" and "Order-5 truncated pentagonal hexecontahedron"
  state wD = GP(2,1) = t5gD. We checked the identification qD ≅ Penta-die ourselves.
- The edge rotation that turns one hand into the other (30 rotations at once, the Penta-die being the moment all 30 edges
  have length 0) is the same graph move as the Stone–Wales bond rotation of fullerene chemistry (A. J. Stone, D. J. Wales,
  Chem. Phys. Lett. 128 (1986) 501). In foams it is the T1 neighbour swap.
- Dually, this is the five-fold truncation of the classical relation between the rhombicosidodecahedron and the two snub
  dodecahedra: each square splits along one diagonal or the other. In Conway terms these are o and g: oD is the deltoidal
  hexecontahedron, and gD is the pentagonal hexecontahedron in either hand.
- Canonical form: existence and uniqueness up to isometry (P. Mani 1971; B. Springborn, Math. Z. 2005). Algorithm practice:
  G. W. Hart, "Calculating canonical polyhedra" (1997).
- Scutoids (biology): A. Gómez-Gálvez et al., Nature Communications 9 (2018) 2960. Scutoid-Frusta: DICTO's term.
- Renderer: the study 2026-12-04-torus-sat-batch (render_cleo.py), extended with grouped triangles in `scripts/render_lib.py`.

## Sources checked for prior art
Library first:
- Goldberg 1937 (PDF; no text layer: nothing on degenerations);
- Wikipedia "Conway Polyhedron Notation" (2026 copy): quinto and whirl in its operator table, no relation between them;
- Wikipedia "Goldberg polyhedron" (2026 copy): whirl → GP(2,1), enantiomorphs, nothing on degeneration;
- Wikipedia "Fullerene" (2026 copy);
- Dechant, Wardman, Keef, Twarock 2014: chiral C140 mentioned, no degeneration.

Web (free sources):
- Wikipedia "Conway polyhedron notation" (live): counts for q, L0, L, w, m, b; nothing ties an achiral operator to whirl;
- Wikipedia "Order-5 truncated pentagonal hexecontahedron": wD = t5gD = GP(2,1), chiral; no quinto;
- antitile documentation, "Notes on operations on polyhedra" (B. R. S. Recht): q achiral, w chiral, no relation stated;
- G. Brinkmann, P. Goetschalckx, S. Schein, "Goldberg, Fuller, Caspar, Klug and Coxeter and a general approach to local
  symmetry-preserving operations", arXiv:1705.02848 (Proc. R. Soc. A 2017): quinto as an lsp operation, whirl as a lopsp
  operation; no relation between them, and no degenerate case;
- P. Goetschalckx, K. Coolsaet, N. Van Cleemput, "Local orientation-preserving symmetry preserving operations on
  polyhedra", arXiv:2004.05501: no mention of quinto, whirl or degenerations;
- searches on Stone–Wales rotations in chiral icosahedral fullerenes: Heggie et al. 2016 (abstract), and others. No source
  found stating that the two C140 (I) hands are related by 30 simultaneous rotations.

Not opened, only seen as references:
- Deza and Dutour, "Goldberg–Coxeter constructions for 3- and 4-valent plane graphs", Electron. J. Combin. 11 (2004) R20;
- Deza, Dutour Sikirić, Shtogrin 2015 (Springer; not free);
- Schein and Gayed, PNAS 2014;
- Goetschalckx, Coolsaet, Van Cleemput, arXiv:1908.11622;
- Van den Camp and McKay 2024.

These stay to be read before any public claim of novelty.

## Leads
- An app slider (the data is ready). Per the no-crossover rule, the app place is DICTO's decision.
- Other seeds: whether qX lies halfway between wX and its mirror for other seeds X (expected from the local picture; not
  checked here) can be tested by rerunning the map checks of `combinatorics.py`.
- A flat-walled layer (convex Scutoid-Frusta): it would need a different inner/outer pair, or proof that none exists.
- Read Deza–Dutour 2004 and Schein–Gayed 2014 for the novelty check.
