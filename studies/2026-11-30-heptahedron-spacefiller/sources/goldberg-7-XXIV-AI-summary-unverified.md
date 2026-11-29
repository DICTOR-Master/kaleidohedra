# Goldberg Type 7-XXIV and related space-fillers

Reference notes for use in Claude Code. Source: pasted AI-generated summary, lightly cleaned (UI debris removed, table converted to Markdown). Content is otherwise unchanged.

> **Verification status:** not independently verified against Goldberg's paper.
> One internal inconsistency is known: the vertex-degree line below says V₂–V₅ are all degree 3,
> but the edge list gives V₂ and V₃ degree 4 (degrees 5, 3, 4, 4, 3, 3; sum 22 = 2E). Trust the edge list.

In Michael Goldberg's 1978 classification (*On the Space-Filling Heptahedra*, Geometriae Dedicata 7, 175–184), Type 7-XXIV is the primary space-filling heptahedron directly related to a triply truncated tetrahedral/prismatic form, alongside a small set of other space-fillers in Goldberg's broader catalog (such as Type 10-II and Type 6-X) that are constructed from or dual to truncated tetrahedra.

## 1. Definitive data: Goldberg Type 7-XXIV

Goldberg named Type 7-XXIV the "triply truncated quadrilateral prism" (24th in his list of 56 space-filling heptahedra). It is constructed by bisecting his ten-of-diamonds decahedron (Type 10-II) along its mirror symmetry plane (y = 0), which passes through the major diagonal of one rhombic face and the minor diagonal of the opposite rhombic face.

References:
- https://en.wikipedia.org/wiki/Ten-of-diamonds_decahedron
- https://ru.wikipedia.org/wiki/%D0%9C%D0%BD%D0%BE%D0%B3%D0%BE%D0%B3%D1%80%D0%B0%D0%BD%D0%BD%D0%B8%D0%BA_%C2%AB%D0%94%D0%B5%D1%81%D1%8F%D1%82%D0%BA%D0%B0_%D0%B1%D1%83%D0%B1%D0%B5%D0%BD%C2%BB
- https://polytope.miraheze.org/wiki/Ten-of-diamonds_decahedron

### Combinatorial and symmetry properties

- **Faces (F = 7):** 6 triangles and 1 isosceles trapezoid.
- **Vertices (V = 6):** one vertex of degree 5 (V₀), one vertex of degree 3 (V₁), and four vertices of degree 3 on the trapezoidal base (V₂, V₃, V₄, V₅). *(See note above: V₂, V₃ are degree 4 per the edge list.)*
- **Edges (E = 11):** satisfies Euler's formula (6 − 11 + 7 = 2).
- **Point group symmetry:** C_s (order 2, single reflection plane x = 0).

### Exact integer vertex coordinates

Taking the y ≥ 0 half of the canonical integer realization of the ten-of-diamonds decahedron:

| Vertex | Role | Coordinates |
|---|---|---|
| V₀ | apex, degree 5 | (0, 2, −1) |
| V₁ | upper ridge, degree 3 | (0, 1, 1) |
| V₂ | trapezoid long-base corner | (2, 0, 1) |
| V₃ | trapezoid long-base corner | (−2, 0, 1) |
| V₄ | trapezoid short-base corner | (1, 0, −1) |
| V₅ | trapezoid short-base corner | (−1, 0, −1) |

```python
V = [
    (0, 2, -1),   # V0
    (0, 1, 1),    # V1
    (2, 0, 1),    # V2
    (-2, 0, 1),   # V3
    (1, 0, -1),   # V4
    (-1, 0, -1),  # V5
]
E = [
    (0, 1), (0, 4), (0, 5), (1, 2), (1, 3), (2, 4), (3, 5),  # length sqrt(5)
    (0, 2), (0, 3),                                          # length 2*sqrt(3)
    (2, 3),                                                  # length 4
    (4, 5),                                                  # length 2
]
```

### Metric data (for the integer realization above)

- **Volume:** 16/3 ≈ 5.3333 cubic units.
- **Surface area:** 4√5 + 4√6 + 3√2 ≈ 19.7980 square units.
- **Edge lengths (11 total):**
  - 7 edges of length √5 ≈ 2.2361: (V₀V₁), (V₀V₄), (V₀V₅), (V₁V₂), (V₁V₃), (V₂V₄), (V₃V₅)
  - 2 edges of length 2√3 ≈ 3.4641: (V₀V₂), (V₀V₃)
  - 1 edge of length 4: (V₂V₃) — long base of trapezoid
  - 1 edge of length 2: (V₄V₅) — short base of trapezoid
- **Interior dihedral angles:**
  - 2 right angles (90°) along the trapezoid bases (V₂V₃) and (V₄V₅)
  - 2 angles of 120° (arccos(−1/2)) along (V₀V₂) and (V₀V₃)
  - 1 angle of ≈ 131.81° (arccos(−2/3)) along the ridge (V₀V₁)
  - 4 angles of ≈ 114.09° (arccos(−1/√6)) along (V₀V₄), (V₀V₅), (V₁V₂), (V₁V₃)
  - 2 angles of ≈ 65.91° (arccos(+1/√6)) along the trapezoid legs (V₂V₄) and (V₃V₅)
  - Note: 114.09° + 65.91° = 180°, ensuring zero Dehn invariant.

## 2. Other space-fillers related to truncated tetrahedra

In Goldberg's polyhedral catalogs (and later crystallography literature), several adjacent space-fillers connect directly to 7-XXIV or the truncated tetrahedron:

| Polyhedron / Goldberg ID | Faces (F) | V | E | Geometric relation to truncated tetrahedron / 7-XXIV |
|---|---|---|---|---|
| Goldberg Type 7-XXIV (triply truncated quadrilateral prism) | 7 (6 triangles, 1 trapezoid) | 6 | 11 | Degenerate triply truncated tetrahedron/prism; exact 1/2 dissection of Type 10-II. |
| Goldberg Type 10-II (ten-of-diamonds decahedron) | 10 (8 triangles, 2 rhombi) | 8 | 16 | Its polar dual (V=10, E=16, F=8) is a skew-truncated tetragonal disphenoid — a truncated tetrahedron where two opposite edges are contracted to zero length, turning four hexagons into pentagons. |
| Goldberg Type 6-X (ungulated quadrilateral pyramid) | 6 (4 triangles, 2 right trapezoids) | 6 | 10 | Exact 1/4 dissection of Type 10-II (and 1/2 dissection of Type 7-XXIV along its symmetry plane x = 0). |
| 1/4-truncated regular tetrahedron (Damasceno–Engel–Glotzer, 2012) | 8 (4 triangles, 4 non-regular hexagons) | 12 | 18 | Formed by cutting all 4 corners of an edge-length-4 regular tetrahedron at depth 1 (creating hexagons with alternating edges 1 and 2). |
| Archimedean truncated tetrahedron + regular tetrahedron (Föppl, 1914) | 8 + 4 | 12 + 4 | 18 + 6 | A uniform 1/3-truncated tetrahedron cannot tile space alone (θ = arccos(1/3) ≈ 70.53°), so it requires regular tetrahedra in a 1:1 ratio to fill space. |

## 3. Why true 3-corner truncations are rare in Goldberg's 7-face list

If you start with a general tetrahedron (F=4, V=4, E=6) and slice off 3 vertices without the cut planes intersecting:

- **Resulting combinatorics:** F = 7 (4 triangles and 3 pentagons/hexagons), V = 10, E = 15.
- **Space-filling constraint:** in Goldberg's 1978 catalog, heptahedra with 3 hexagons/pentagons and 4 triangles only fill space when derived from skewed space-filling tetrahedra (such as Sommerville or Hill tetrahedra) or bisected prisms/rhombic dodecahedra whose dihedral angles sum to submultiples of 360°.
- **Degenerate limit (7-XXIV):** when the three truncation planes expand until they meet along the original tetrahedral edges, the 3 hexagons collapse into triangles and a trapezoid, reducing the vertex count from 10 down to 6 and yielding Type 7-XXIV.

## Possible follow-ups

- Exact 2D net coordinates (unfolded edge lengths and angles) to fold Type 7-XXIV or Type 10-II from paper
- Lattice translation vectors showing how Type 7-XXIV packs with itself to fill 3D space
- Explicit coordinate derivations for one of the V=10, F=7 skewed truncated-tetrahedron heptahedra
