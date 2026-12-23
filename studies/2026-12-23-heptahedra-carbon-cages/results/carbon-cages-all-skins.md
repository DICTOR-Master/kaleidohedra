# Every skin is a carbon cage: the networks of the DICTO Heptahedra are GP(n+1, 0) and GP(n+1, n+1)

23 Dec 2026. The heptahedra, their growth in skins and the link between the skins and the carbon cages are DICTO's
(paper #126, *The DICTO Heptahedra*, DICTO DOI 10.5281/zenodo.24830778). #126 proves the cage matches for skins 0 to 3 by
kernel-checked isomorphisms with independently built cage graphs. This note proves them for every skin.

## Theorem

For every skin n ≥ 0 (members joined by pentagon contacts, Theorem 8 of #126):

(a) **Icosahedron build.** The network of skin n is GP(n+1, 0) = GC(n+1, 0) of C20: C20, C80, C180, C320, C500, …,
20(n+1)² corners (T = (n+1)²).

(b) **Dodecahedron build.** The network of skin n is GP(n+1, n+1) = GC(n+1, 0) of C60 = GC(n+1, n+1) of C20: C60, C240, C540,
C960, C1500, …, 60(n+1)² corners (T = 3(n+1)²).

So the Goldberg–Coxeter parameters are **(h, k) = (n+1, 0)** for the icosahedron build and **(h, k) = (n+1, n+1)** for the
dodecahedron build, both counted from the dodecahedron C20 = GP(1, 0). Read from C60 = GP(1, 1), the dodecahedron build's
skin n is the Goldberg–Coxeter operation (n+1, 0) applied to C60. The identification skin n ↔ GP(n+1, n+1) (DICTO's reading
for C60, C240, C540, C960 = GP(1,1), GP(2,2), GP(3,3), GP(4,4)) is correct, and it is (n+1, n+1) and not just any class with
T = 3(n+1)²: T = 147 also has (11, 2) and T = 507 also has (22, 1), and the checks below show that GP(11, 2) and GP(22, 1) are
not the networks of skins 6 and 12. Chamfer = GC(2, 0) and leapfrog = GC(1, 1) give only n + 1 = 2^a 3^b; the theorem
covers every n.

## The two graphs

**The surface.** The icosahedron build has 20 cones over the faces of the icosahedron; the dodecahedron build has 60 cones over
the triangles (face centre, edge) of the dodecahedron, the faces of the pentakis dodecahedron. Write S for this triangulated
surface and L_t = (A, B, C) for the corner labels of triangle t, in the order of the cone's steps.

**The skin network (#126, Theorem 8; Lean `global_network`, `nbr_spec`).** In cone t the members of skin n are the pieces at
n ∈ ℕ³, Σn = n (up triangles) and the window pieces at m ∈ ℕ³, Σm = n − 1 (down triangles). Every member has exactly three
bond partners: a piece at n has, across side k, the window piece at n − e_k if n_k ≥ 1, and otherwise (n on the wall k) the
piece of the partner cone across that wall at the same wall position; a window piece at m has the pieces at m + e_k.

**The cage GC(m, 0) of the cubic graph S\*** dual to S (S\* = C20 for the icosahedron, C60 for the pentakis dodecahedron, which is
the dual of the truncated icosahedron). Name a point of the m-fold subdivision of triangle t by the formal combination
c_A A + c_B B + c_C C (c ≥ 0, Σc = m) of its corner labels. A point on a shared side or a shared corner gets the same name from
all its triangles, because only the labels with nonzero coefficient appear. The small triangles of t are the up triangles
{x + A, x + B, x + C} (Σx = m − 1) and the down triangles {y + B + C, y + A + C, y + A + B} (Σy = m − 2). Two different small
triangles are joined when they share a side (two corners). This is the dual graph of the class-(m, 0) subdivision of S, that
is GC(m, 0) of S\*.

## The bijection and the proof (uniform in n; m = n + 1)

φ sends a member of cone t to its small triangle: the piece at n goes to the up triangle x = n_A A + n_B B + n_C C, and the
window piece at m goes to the down triangle y = m_A A + m_B B + m_C C. In lattice coordinates the corners are n + e_i (up) and
m + 𝟙 − e_i (down), all with Σ = n + 1, which is the section of the member by the plane Σx = n + 1 (#126, `section_eq`).

1. *φ carries bonds to sides.* Piece n and window piece n − e_k: the two corners n + e_i, i ≠ k, are corners of both, because
   n − e_k + 𝟙 − e_j = n + e_i for {i, j, k} = {0, 1, 2}. Piece n on wall k and its partner piece: across the wall the partner
   cone carries the two wall labels in its wall positions, so the two wall corners n + e_i (i ≠ k, coefficient 0 at the label
   of position k) have the same names in both cones. Window piece m and piece m + e_k: as in the first case.
2. *Sides come only from bonds.* Let two members P = (t, X), Q = (t', Y) have two different common corners p, q.
   - If t = t', the names are lattice points of one triangle (the labels of t are different), and a small case analysis
     shows: two up triangles (or two down triangles) with two common corners are equal, because e_i − e_i' = e_j − e_j' with
     i ≠ i' forces i = j and i' = j'; an up triangle n and a down triangle m with two common corners have n − m = 𝟙 − e_i − e_i'
     = e_r, so m = n − e_r: a bond.
   - If t ≠ t', write p, q in the coordinates c, c' of t. They have the same coordinate sum and differ, so some j1 has
     c_j1 > c'_j1 ≥ 0 and some j2 has c_j2 < c'_j2. A label with nonzero coefficient in a name is a corner of every triangle
     carrying that name, so the labels at positions j1 ≠ j2 of t are labels of t'. Two triangles of S that share two labels are
     partners across the wall opposite the third position k, so t' is the partner of t across wall k; the third label of t is
     not a label of t', so c_k = c'_k = 0. Two corners of X with coordinate k equal to 0 force X to be a piece with n_k = 0 (a
     window piece has only one such corner). In the same way Y is a piece of t' on that wall, and comparing the two names in the
     wall coordinates gives the same wall position: Q is the partner of P across wall k.
3. *φ is one to one.* If φ(P) = φ(Q) with P ≠ Q, by 2 Q is a bond partner of P, and a bond partner never has all three corners
   of P: the corner n + e_k of a piece is not a corner of the window piece n − e_k (2e_k + e_j ≠ 𝟙), nor of the partner piece
   (its label at position k has coefficient 1 and is not a label of t'); the corner m + 𝟙 − e_k of a window piece is not a
   corner of the piece m + e_k.
4. *φ is onto*: the small triangles of triangle t are exactly the images of the members of cone t ((n+1)² of each).

So φ is a graph isomorphism from the skin-n network onto GC(n+1, 0) of S\*, for every n. The finite facts used about the
builds (labels of a triangle different; across each wall the partner carries the two wall labels in the wall positions and a
third label not in t; two triangles sharing two labels are partners) hold for both builds and are checked in Lean.

**(a) GC(m, 0) of C20 = GP(m, 0).** In Coxeter's construction of class (m, 0) the master triangle of each face of the
icosahedron is the face itself and the triangular lattice is aligned with its sides; the triangulation is the m-fold
subdivision of the icosahedron (Goldberg 1937; Caspar and Klug 1962; Coxeter 1971).

**(b) GC(m, 0) of C60 = GP(m, m).** In Coxeter's construction of class (m, m) put the vertex A of a face at 0, B at
z = m(1 + τ) and C at τz (τ the turn by 60°); T = |z|² = 3m². The face centre (A + B + C)/3 = z(1 + τ)/3 = m(1 + τ)²/3 = mτ (as
τ² = τ − 1) is a lattice point at distance m from A along a lattice direction. So for every edge VW of the icosahedron, with
faces f1 = VWX and f2 = VWY and centres g1, g2, the triangles V g1 g2 and W g1 g2 are lattice triangles of side m aligned with
the lattice (|g1 g2| = 2 · m/2 = m once the rhombus V g1 W g2 is unfolded flat). These 60 triangles tile the surface of the
icosahedron side to side, and their incidences are those of the pentakis dodecahedron: the 12 vertices of degree 5 and the 20
face centres of degree 6. Coxeter's class-(m, m) triangulation restricted to each of them is its m-fold subdivision, so the
class-(m, m) triangulation is the m-fold subdivision of the pentakis dodecahedron = GC(1, 1) of the icosahedron, and
GP(m, m) = GC(m, 0) of C60. Explicitly, the corner c = (c0, c1, c2) of cone (V, g1, g2) is the point of the icosahedron with
T-scaled barycentrics m(3c0 + c1 + 2c2) on V, m(c1 + 2c2) on W, m(c1 − c2) on X if c1 ≥ c2 (and symmetrically with Y if
c2 ≥ c1); for the icosahedron build the corner c of face (A, B, C) has barycentrics m(c0, c1, c2). This is the case
(1, 1)·(m, 0) = (m, m) of the Goldberg–Coxeter product rule (Deza and Dutour Sikirić, Goldberg–Coxeter construction for 3- and
4-valent plane graphs, 2004), proved here directly.

## Exact check, skins 0 to 12 (scripts/cages_check.py; results/check_skins0-12.json, results/check-run.log)

Three independent constructions, exact in ℤ and ℤ[φ]: the skin network from the build's coordinates (sections sharing two
corners, Theorem 8, corner directions read from the Lean data); GP(h, k) from Coxeter's lattice net on an icosahedron found from
the directions alone (own implementation: barycentrics (U, S, R)/T with S = a(h+k) + bk, R = bh − ak, unfolding across edges,
duplicates merged); the explicit bijection above, checked member by member and bond by bond.

- Skins 0 to 12, both builds: the map is a bijection onto the net's triangles and carries the bonds exactly onto the
  adjacencies (icosahedron 20 to 3,380 members, dodecahedron 60 to 10,140); all networks cubic; VF2++ graph isomorphism true
  for every skin (control).
- Must-fail controls, all failed as they must: a wrong map (the dodecahedron formula with the wrong face on one side) is not
  a bijection onto the net (skins 1 to 12); a 2-switch of two wall bonds and one wall read backwards (skins 1 to 12) give
  graphs that are not the cage (invariant: per-corner counts of 5- and 6-cycles and the distances between pentagon corners);
  the wrong class of the same size, GP(5, 3) for skin 6 and GP(8, 7) for skin 12 of the icosahedron build, GP(11, 2) for skin
  6 and GP(22, 1) for skin 12 of the dodecahedron build, are not the networks (same invariant). ALL_OK true.

## Lean (branch `all-skins` of the #126 entry, module `DictoHeptahedra/AllSkins.lean`; main branch untouched)

Proved for every d, standard axioms only (propext, Classical.choice, Quot.sound; no sorry, native_decide or axiom), full build
green:

- `bond_iso_gc`: for any closed fan whose corner labels pass the four finite checks (`Labels`), the bond graph of skin d is
  isomorphic to `gcGraph L (d + 1)`, the cage GC(d+1, 0) defined from the labels alone (small triangles named by formal
  combinations of labels, joined when they share two corners); the map is φ.
- `ico_skin_GC`, `dod_skin_GC`: the icosahedron and dodecahedron builds, every positive placement of the corners, every d.
- `icoL_dual_C20`, `dodL_dual_C60`: the build surfaces are the dual triangulations of the entry's C20 and C60 graphs
  (bijections triangles ↔ cage vertices and labels ↔ cage faces, the three corners of each triangle going to the three faces
  at its vertex).

Not formalised: GC(m, 0) of C60 = GP(m, m) and GC(m, 0) of C20 = GP(m, 0) as identities with Coxeter's net for all m (proved
on paper above; checked exactly for m ≤ 13). The obstacle: the entry's Coxeter net `gpNet` is a list computation with
duplicate removal, usable only for fixed (h, k) by `decide`; a uniform proof needs a structural formalisation of Coxeter's
class-(h, k) net (points of the icosahedron with T-scaled barycentrics and the unfolding), a separate module of about the size
of `AllSkins.lean`. For m ≤ 4 the identity is already in the entry through chamfer and leapfrog (`dod_skin1_C240` … `dod_skin3_C960`
with this theorem's `dod_skin_GC`).

## The Penta-die (DICTO's die, #35) grown with heptahedra (DICTO decided 23 Dec, "1a penta-die to carbon cages")

DICTO's Penta-die (the certified closing die of O in rTI; 72 pentagons: 12 regular on the dodecahedron's face directions and
60 congruent irregular ones; 110 corners) was grown with heptahedra for the first website film (recipes "Penta-die · body",
360 pieces, and "body + shell 1", 1440): one cone per triangle (face centre, edge), 72 × 5 = 360 cones, skin n = 360(n+1)²
members. DICTO noticed that the Penta-die has the same 72 faces (12 + 60) as GP(2, 1), the first chiral Goldberg polyhedron,
and asked whether its network is a Goldberg cage, and of which series.

**Answer: no, for every skin, and of no series.** The network of skin n is GC(n+1, 0) of the truncated dual of the Penta-die:
360(n+1)² corners, cubic and planar, with faces 72 pentagons (one per Penta-die face), 30 octagons (one per corner where four
faces meet) and 80 + 540n + 180n(n−1) hexagons (80, 620, 1,520, 2,780 for n = 0 to 3). It is not a Goldberg cage, for two
independent reasons:

1. It has 30 octagonal faces; the faces of a 3-connected planar graph are determined by the graph (Whitney), and a Goldberg
   cage has only pentagons and hexagons.
2. Counting alone (no contact geometry needed): skin n has 360(n+1)² members, and 360(n+1)² = 20T forces T = 18(n+1)²; a
   number h² + hk + k² has every prime ≡ 2 (mod 3) to an even power, and 18(n+1)² has the prime 2 to an odd power. So no
   GP(h, k) of any class has a skin's size; in particular not the chiral series GP(2j, j) (140j² corners; 360(n+1)² = 140j²
   is impossible, 7 dividing the right side to an odd power).

The resemblance to GP(2, 1) is in the face count only: the Penta-die's 72 faces all have five neighbours, while GP(2, 1) has
12 faces with five and 60 with six; their face graphs are not isomorphic.

**Method (scripts/pentadie_network.py; results/pentadie_network.json, results/pentadie-run.log).** The Penta-die's depth
(about 1.0018) is certified by interval arithmetic only, so we used an exact member of the same family with the same
combinatorics, coordinates in ℚ(√5): the all-pentagon Ih polyhedron with the 12 planes n·x ≤ 1, n in the orbit of (0, φ, 1),
and the 60 planes m·x ≤ 2402/861, m in the orbit of (0, φ, 1) + (124/95)(1, φ², 0). Every corner is certified exactly (solved
from three planes, equality on exactly its planes, strict inequality on the rest; faces close up, each edge on two faces,
Euler): 110 corners (80 of degree 3, 30 of degree 4), 180 edges, 72 pentagons, and its corner–face incidence is isomorphic to
that of the floating-point Penta-die (s = 0.6579, depth 1.0018, inside the certified bracket; floating point used only to
identify the combinatorics). The build: face centre = centroid of the face's corners (exact); skin networks from the sections
sharing two corners (Theorem 8; for this build the closed-fan hypothesis of Theorem 8 is assumed from convexity, not checked in
Lean; reason 2 above does not depend on it). Skins 0 to 3: 360, 1,440, 3,240, 5,760 members, cubic, planar, faces as above.
Positive control: the same code with the 60 moving planes pushed out gives the regular dodecahedron, whose build gives C60 and
C240, isomorphic to GP(1, 1) and GP(2, 2). Must-fail: the Penta-die body network against GP(2, 1), false; the Penta-die face
graph against the face graph of GP(2, 1), false.

## Credits and sources

DICTO: the heptahedra, their growth in skins, the carbon-cage link (#126), the Penta-die and its name (#35), the film build on
the Penta-die. Goldberg (1937) for the polyhedra GP(h, k); Caspar and Klug (1962) and Coxeter (1971) for the icosahedral
triangulations of class (h, k); Deza and Dutour Sikirić (2004) for the Goldberg–Coxeter operation and its product rule; Whitney
(1932) for the uniqueness of the faces of 3-connected planar graphs. Computations and Lean with Claude Code (Anthropic).
