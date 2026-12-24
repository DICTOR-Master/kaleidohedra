# Seven tetrapaks

This directory checks a single finite counterexample to Conjecture 1 of
J. Akiyama and H. Seong, [Pentadral Complices](https://doi.org/10.2197/ipsjjip.23.246),
*Journal of Information Processing* 23 (2015), 246–251. See the definitions
on p. 247 and the conjecture on p. 251. The assertion concerns face-to-face
tilings of space by congruent copies of the assembled convex polyhedron.

## Run

Extract the archive. In the directory containing these three files, run

```text
python verify.py
```

Python 3.9 or later is sufficient. There are no dependencies outside the
standard library. No network, installation, rendering or search data are
needed. The default input is next to the script. To check a different copy
of the data, use `python verify.py path/to/witness.json`. Checks remain
active under `python -O`. Success has exit status 0. A failed check
produces a nonzero status.

## Input

`witness.json` is a UTF-8 JSON object. Coordinates are Cartesian, in one
common unit. Each uppercase letter is a point label. Strings of labels
denote unordered sets of vertices. They do not specify a boundary walk.

- `points` gives nine distinct integer triples. U, V and W are the
  midpoints of DE, DF and EF respectively.
- `hull` gives the six vertices of the convex hull Q.
- `cells` lists seven closed tetrahedra. Each is the convex hull of its
  four named points. The first three are corners. The remaining four
  join CU to the sides of the square ABWV.
- `edge` specifies the starting edge for the tiling obstruction.

The omitted apex H = (−1, −1, 1) is unnecessary for verification.
For a geometric reconstruction, A, B and C bisect HD, HE and HF.
Remove the small corner HABC from HDEF, retaining the cut face ABC.

## Expected result

```text
Cells: 7    Hull volume: 14/3
Pairs (empty, vertex, edge, triangle): (0, 6, 8, 7)
Maximal facets (vertex sets): ABC ABDE ACDF BCEF DEF
Reachable edges: AC BC
Each sector is 120 degrees between one triangle and one quadrilateral.
PASS. Three sectors cannot alternate the two facet types cyclically.
```

## Why these checks suffice

1. At each vertex of each cell the incident squared lengths are 3, 3, 4.
   This forces the two long edges to be opposite. The determinant gives
   six times the volume, equal to 4 for every cell.
2. Supporting planes are reconstructed from triples of vertices. All
   cells lie in Q. For each of the 21 cell pairs, the verifier intersects
   the two lists of closed halfspaces. It solves all nonsingular triples
   of boundary equations over the rationals and keeps the feasible
   points. This finds every extreme point, including when the intersection
   has smaller dimension. A bounded polytope is the convex hull of its
   extreme points. The result must be exactly the common face specified
   by the shared vertices, or empty.
3. The hull volume is computed independently by triangulating its maximal
   facets and coning to the mean of its vertices. It equals the sum of the
   seven volumes. The finite union is closed. Any missed point would have
   a relatively open neighbourhood of positive volume in Q. Thus there
   are no gaps.
4. For each incident facet, all bijections onto every hull facet of the
   same size are tested against every pairwise squared distance. This
   includes reflected matches. Iterating the possible images of the
   marked edge reaches only AC and BC. At both, one facet is a triangle
   and one is a quadrilateral. The outward normals have positive dot
   product and squared normalised dot product 1/4. Their angle is 60
   degrees, giving an interior dihedral angle of 120 degrees.
5. In a face-to-face tiling, intersect a small neighbourhood of an
   interior point of the edge with a perpendicular plane. Every successive
   sector must be one of the checked types. Three sectors fill the circle,
   but then the interface types would have to alternate around an odd
   cycle. This is impossible.

No restriction on orientation, reflection or periodicity is used. The
check makes no assertion about tilings that allow partial facet contact
or about the minimum number of pieces. A rejected input means a check
failed. It gives no general test for whether another solid tiles space.
