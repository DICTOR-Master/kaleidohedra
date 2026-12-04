# The dodecahedron's centre tetrahedra and the Cleo-Icos: two pairings of the same thin cones (4 Dec 2026)
DICTO 4 Dec: "is there any relation between the dodecahedron's tetrahedrons (before turning to heptahedrons) and the Cleo-Icos of the
icosahedron"; "yes make it exact with a render". With Claude (Anthropic). scripts/pairings.py (exact, sympy in Q(sqrt5); job
dodeca-cleo FINAL ok), logs/pairings.out; render scripts/render_fig.html, figures/dodeca-cleo-pairings.png.

Setting: icosahedron I (vertices the cyclic permutations of (0, ±1, ±phi), edge 2) and its polar dodecahedron D at the common
midradius (their edges cross at right angles at common midpoints). The icosahedral symmetry's fundamental cone: over the spherical
triangle with corners on a 5-fold, a 3-fold and a 2-fold axis (the Möbius triangle); 120 of them tile the sphere.

Results (exact, all checks true):
- Each of D's 60 centre tetrahedra (centre, face centre F, edge ab) is exactly two Möbius cones (F, a, m), (F, b, m), m the edge
  midpoint, joined along F-m (5-fold to 2-fold), cut by D's face plane.
- Each of I's 20 Cleo-Icos (centre, triangle face) is exactly six Möbius cones (c, I_i, m_ij), c the face centre, joined in three
  pairs along c-m (3-fold to 2-fold), cut by I's face plane. 2 x 60 = 6 x 20 = 120.
- A cone of the D tetrahedron and a cone of the Cleo-Icos lie over the same spherical triangle (F on the axis of an I corner, a on
  the axis of an I face centre, m common). So the two pieces are the two pairings of the same 120 triangles: across the 5-2 mirror
  (dodecahedron) or across the 3-2 mirror, three pairs (icosahedron); the rhombic triacontahedron's pyramid takes 4.
- Volumes at the common midradius: D tetrahedron 1/6 + sqrt5/30; Cleo-Icos 1/2 + sqrt5/6; ratio (5 + sqrt5)/2 = phi*sqrt5 ~ 3.618;
  over one common triangle the Cleo-Icos' part is (5 + sqrt5)/6 times the dodecahedron piece's part (different cutting planes).
- Controls: 120 cones (positive); pairing the dodecahedron's cones along a-m instead of F-m gives no D piece (negative).
Figure: (a) the D tetrahedron in its 2 cones, (b) the Cleo-Icos in its 6 cones (3 pairs, 3 tones), (c) both at the common
midradius (Cleo-Icos see-through). First version; panel (c) is busy.
LEADS: the heptahedra of both (the D and I pieces of #126) over the same triangles; the RT pyramid as the 4-cone pairing; Book Two
Chapter 3 or #126 figure.
