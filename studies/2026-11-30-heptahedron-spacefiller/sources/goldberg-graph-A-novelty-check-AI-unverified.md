# Checking a triply truncated tetrahedron against Goldberg's 1978 catalog

Reference notes for use in Claude Code. Source: pasted AI-generated reply, lightly cleaned and converted to Markdown. Content is otherwise unchanged.

> **Verification status: treat as unverified leads, not facts.** Nothing here has been checked against Goldberg's paper. Known problems:
>
> 1. **The face count is wrong for the shape described.** Truncating 3 vertices of a tetrahedron (cuts not intersecting) gives **3 triangles + 3 pentagons + 1 hexagon** (V = 10, E = 15), not "4 triangles + 3 hexagons". The face opposite the untruncated apex loses all three corners and becomes a hexagon; the three faces through the apex each lose two corners and become pentagons. So "Graph A" as defined below does not describe that solid, and the "4 triangles are completely disjoint" criterion does not apply to it.
> 2. **The Sommerville No. 2 dihedral list contradicts itself** mid-sentence (the source's own "Wait:"). Do not use either version without checking.
> 3. The specific catalog claims (only two graphs; Types 7-XLIX to 7-LII; "two recipes") are uncited and may be invented.

---

If yours genuinely fill space, the real question is whether you have rediscovered one of Goldberg's 1978 families or found a novel space-filling heptahedron that he missed (which has happened in polyhedral geometry — for example, Engel, Glotzer, and others found space-fillers outside Goldberg's lists).

To prove yours is genuinely new (not one of Goldberg's), you only need to rule out his exact catalog of 4-triangle, 3-hexagon space-fillers. Below is the claimed blueprint of how Goldberg constructed every space-filling heptahedron with that topology.

## 1. Goldberg's catalog for the (4 triangles, 3 hexagons) topology

In Goldberg's 1978 paper (*On the Space-Filling Heptahedra*, Geometriae Dedicata 7, 175–184), there are only two distinct topological graphs of heptahedra with 4 triangles and 3 hexagons (both having V = 10, E = 15):

1. **Graph A (triply truncated tetrahedron graph):** the 4 triangles are completely disjoint (none share an edge or vertex with another triangle), and the 3 hexagons share edges with one another in a cycle.
2. **Graph B (truncated prism / wedge graph):** two triangles share an edge or vertex, or the hexagons do not form a 3-cycle around an untruncated apex.

Since yours is built by truncating 3 vertices of a tetrahedron without the cuts intersecting, your shape strictly has Graph A (the 4 triangles are completely isolated from each other, separated by the 3 hexagons). *(See note 1 above — this does not match the actual face structure.)*

In Goldberg's 1978 list of 56 heptahedra, Graph A appears in only a tiny handful of entries (specifically around Types 7-XLIX through 7-LII in his final group of "miscellaneous / dissected space-fillers"). Every one of Goldberg's Graph A constructions was produced by one of two strict recipes.

## 2. Goldberg's two recipes for Graph A (rule these out to claim novelty)

### Recipe 1: the "dissected rhombic dodecahedron / cube" construction

Goldberg took a rhombic dodecahedron (or a cube / hexagonal prism), bisected it into two congruent truncated-tetrahedron-like halves (or quarter-blocks), and sliced off corners along orthogonal or 60°/120° lattice planes.

- **Signature trait to rule out:** in these Goldberg types, the 3 hexagonal faces always meet at dihedral angles of 90°, 120°, or 60° (specifically, either two 90° edges and one 120° edge, or three 120° edges).
- **How yours beats it:** if the 3 dihedral angles between your 3 hexagonal faces (the 3 original tetrahedral edges meeting at the untruncated apex) are not combinations of 60°, 90°, or 120° — for instance, if they include angles like 70.53° (arccos(1/3)), 109.47°, or continuous parametric angles — it is NOT from Goldberg's prism/dodecahedron dissections.

### Recipe 2: the "corner-shifted Sommerville / Hill tetrahedron" construction

Goldberg took a known space-filling tetrahedron — most notably Sommerville's tetrahedra (No. 1, 2, 3, or 4) or Hill's tetrahedra — and transferred small tetrahedral corners from three vertices of one tile onto the faces/vertices of adjacent tiles in the honeycomb.

**Signature traits to rule out.** Because you are simply "moving" corner material from one tile to its neighbor in a pre-existing tetrahedral tiling:

1. Your 3 truncation planes must be strictly parallel to faces of neighboring tetrahedra in that honeycomb (meaning the dihedral angles along all 9 newly created edges of the 3 cut triangles are fixed by the Sommerville/Hill lattice — always 60°, 90°, 120°, or supplementary pairs θ and 180° − θ where θ is an original tetrahedral dihedral angle).
2. The base tetrahedron (obtained by extending your 3 hexagonal faces and 1 base triangle until they meet at 4 vertices) must be congruent to one of Sommerville's 4 tetrahedra, Hill's tetrahedra, or Goldberg's 3 infinite tetrahedral families (1974).

**How yours beats it.**

- **Test 1 (extend the 4 main faces):** extend your 3 hexagons and 1 base triangle (ignoring the 3 corner cuts) back to their 4 intersection points to recover the parent tetrahedron. Check its 6 dihedral angles:
  - Sommerville No. 1: 90°, 60°, 60°, 60°, 45°, 45°
  - Sommerville No. 2: 90°, 90°, 60°, 45°, 45°, arccos(1/3) ≈ 70.53° — *source then self-corrects:* "Sommerville No. 2 has 90°, 60°, 60°, 45°, 45°, and arccos(−1/3) / supplementary pairs — specifically, all Sommerville/Hill/Goldberg space-filling tetrahedra have at least two dihedral angles equal to 90°, 60°, or 45°." *(Unreliable; see note 2.)*
  - If your parent irregular tetrahedron has NO 90°, 60°, or 45° dihedral angles (for example, a tetragonal disphenoid with angles like 70.53°, 70.53°, 109.47°, or a non-Sommerville disphenoid whose non-zero Dehn invariant was cancelled out by the 3 corner truncations), then your parent tetrahedron is NOT a space-filling tetrahedron, and your construction is not in Goldberg's catalog.
- **Test 2 (non-parallel / skew truncations):** even if your parent tetrahedron is a Sommerville/Hill tetrahedron, if your 3 corner cuts are oblique (not parallel to the standard lattice planes of the tetrahedral honeycomb) and still fill space, that is also beyond Goldberg's 1978 static list.

## Quick summary: when yours is definitely original (not Goldberg's)

1. Your parent tetrahedron cannot fill space on its own (e.g., it lacks 90°/60°/45° angles, and the 3 corner cuts themselves are what cancel the Dehn invariant to zero — as with the 2012 Damasceno–Engel–Glotzer space-filling truncated tetrahedron, made by truncating all 4 corners of a regular tetrahedron at 1/4 depth, whose parent regular tetrahedron does not fill space).
2. Or, the 3 dihedral angles where your 3 hexagons meet are not drawn from {45°, 60°, 90°, 120°}.

**Caution:** double-check that your tiling truly fills 3D space with no tiny tetrahedral voids left at the vertices. When truncating tetrahedra, it is easy for the faces to pack tightly around edges while leaving small regular or irregular tetrahedral cavities at the 4-fold or 6-fold junctions.

## Possible follow-up

List the exact 6 dihedral angles of all known space-filling tetrahedra (Sommerville 1–4, Hill, and Goldberg's 3 families) to check whether a parent tetrahedron is among them.
