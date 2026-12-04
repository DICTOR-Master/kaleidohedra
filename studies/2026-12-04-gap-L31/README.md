# Gap L31: the Johnson solids about two centres, why both centres agree (4 December 2026)

For DICTO, not for publication. Concordance gap L31 (home #87, "other centres for solids of low symmetry"), main priority
(V SF A), DICTO 4 Dec: "4 6 and 8 ok go ahead". Computed on the compute host through the job runner (job gapL31, log
`logs/gapL31.log`, last line `FINAL ok`). Computation, checking and drafting with Claude (Anthropic).

> **Status box.** Verdict: **closed.** (1) J84–J90 exact: this part was **already closed on 24 Nov** by study
> 2026-11-24-vacuus-resonus-catalogue (published in #120: "all 92 Johnson polyhedra about two centres, every count in exact
> arithmetic", J84–J90 in fields of degree 6, 12, 8, 16, 32, 20, 24); the 3 Dec gap report missed it. Here all 92 are rebuilt
> independently, in smaller fields, and agree with it in every class and slice. (2) Why both centres agree: **proved**
> (Theorem below) and checked exactly for all 92. The guess of 24 Nov (LEAD 8: "every plate carrying two or more edges
> contains the solid's fixed axis or plane") is **false in exactly four solids**, J72, J74, J75 and J82; the Theorem covers
> them. No paper was changed.

## DICTO's definitions (quoted)

- #87 §2: "Let P be a solid bounded by a closed polyhedral surface, and O a point. Throughout, O is the corner centroid, the
  mean of the corners." DICTO's decision of 24 Nov (aim memory; study 2026-11-24-vacuus-enumeration): for the Johnson solids
  compute both centres, (a) the corner centroid and (b) the volume centroid.
- #120 §2.1 (from #110): the plate of an edge is the plane through O and the edge; "A plate is a full sheet if with each ridge f
  it carries the opposite ridge −f, a shared sheet if it carries two or more ridges but is not full, and a single fin if it
  carries one"; heart / non-heart / inherited heart as there. "A mirror of X is a hyperplane through O whose reflection maps X
  onto itself."
- "The Vacuus structure" below means what the 24 Nov table compares: which edges share a plate, the sheet kind of each plate,
  which plates are mirrors, hence the kind and the number of plates (not the slices).

## Result 1: all 92 Johnson solids exact, J84–J90 included (independent recheck)

Each solid is recognised from its Gram matrix: the dot products of its corners about the corner centroid (edge 1) lie in a
number field K = ℚ(θ), θ one Gram entry; the whole configuration is then built and checked exactly in K
(`scripts/exact_vacuus.py`): the Gram matrix has rank 3 (every entry equals x_iᵀG₀x_j for coordinates x_i in a basis of three
corners), the corner centroid is 0, every edge has length 1, every face is planar and regular and supporting (all other
corners strictly on one side), Euler holds. Signs are decided by Arb balls at the certified real root of θ's minimal
polynomial (python-flint), raising the precision until the ball excludes 0; equalities are polynomial identities in K. So every
statement below is exact. Field degrees of the Gram fields: 1, 2, 3, 4, 6, 8, 10, 12, 16; for J84–J90 they are **3, 6, 4, 8,
16, 10, 12**, exactly half of the coordinate-field degrees of the 24 Nov catalogue (6, 12, 8, 16, 32, 20, 24): the Gram field is
the index-2 subfield fixed by the choice of frame. Minimal polynomials: `data/table-j84-j90.md`; for J84,
32θ³ + 4θ² − 8θ + 1, with θ the Gram entry recorded in the data (θ ≈ −0.61455).

| J | solid | Gram field degree | group | fixed space | centres | kind | plates |
|---|---|---|---|---|---|---|---|
| 84 | snub disphenoid | 3 | 8 | point | equal | inherited heart | 14 |
| 85 | snub square antiprism | 6 | 16 | point | equal | inherited heart | 36 |
| 86 | sphenocorona | 4 | 4 | axis | differ | inherited heart | 20 |
| 87 | augmented sphenocorona | 8 | 2 | plane | differ | non-heart | 26 |
| 88 | sphenomegacorona | 16 | 4 | axis | differ | inherited heart | 24 |
| 89 | hebesphenomegacorona | 10 | 4 | axis | differ | inherited heart | 32 |
| 90 | disphenocingulum | 12 | 8 | point | equal | inherited heart | 34 |

Full classes with slices: `data/table-j84-j90.md`; all 92 rows: `data/exact-all.json` (J84–J90 from `data/exact-hi.json`).

## Result 2: why the two centres give the same Vacuus

Let G be the symmetry group of a convex polyhedron P and L its fixed space (the points fixed by all of G): a point, a line (an
axis) or a plane. Both centroids are fixed by G, so both lie in L.

**Theorem (centre lemma; exact, proved).** For a centre O in L inside P, call *special* (i) each set Π ∩ L, where Π is the plane
of two coplanar edges e, f and Π does not contain L (a point of an axis, or a line of a plane), and (ii) each point of L
through which the point reflection carries an edge e onto an edge f. Then the Vacuus structure about O depends only on which
special sets contain O. In particular it is the same for every centre in L that lies in no special set.

*Proof.* O is interior, so it lies on no edge's line. Two edges share a plate about O exactly when they are coplanar and O is in
their plane Π; if Π contains L this holds for every O in L, otherwise exactly when O ∈ Π ∩ L. A plate is a full sheet exactly
when the point reflection through O carries each of its edges to an edge on it; e goes to f only for the one point O = the
midpoint of the two edges' midpoints, a special point (ii) when it lies in L. A mirror of P contains L, so for O in L the plate of
an edge e is the mirror M exactly when e lies in M, whatever O is. ∎

**Corollary.** The corner centroid and the volume centroid give the same Vacuus structure whenever they lie in the same special
sets. Exact check, all 92 (`data/exact-all.json`, `data/special-centres.md`):
- 36 solids: L is a single point, so both centroids are that point.
- 52 solids with an axis and 4 with a plane (J78, J79, J82, J87): the two centroids lie in the same special sets in every one.
  In 52 of these 56 neither centroid is special. In J72, J74, J75 (the gyrate rhombicosidodecahedra) the two centroids are one
  point, the centre of the parent rhombicosidodecahedron, and it **is** special: the point reflection through it still
  exchanges most pairs of opposite edges, giving 45, 30 and 21 full sheets that do not contain the axis. In J82 the two
  centroids are different points on one special line of its mirror plane.
- So LEAD 8 of 24 Nov holds in 88 solids and fails in exactly J72, J74, J75, J82 (98 shared plates not containing L).

**Other centres (the gap's own question, "other centres for solids of low symmetry").** Moving the centre along the axis (or in
the mirror plane) changes the Vacuus only at the special centres. Inside the solids there are 399 special points on the axes of
50 of the 52 axis solids (none in J1, J2), and in the 4 plane solids 61 special points and 32 to 176 special lines
(`data/special-centres.md`: position, number of plates and kind at each special point). At every special point the structure
differs from the centroids' (checked), except the parent centre of J72, J74, J75, which is the centroid itself. So the Vacuus of
a Johnson solid is the same for **every** centre on its axis or mirror plane except finitely many special points and lines,
listed exactly.

## Controls (all pass; `scripts/verify.py`, `FINAL ok`)

- Positive: the 85 solids of the 24 Nov exact table (study 2026-11-24-vacuus-enumeration): kind, plates, plate classes with
  slices and face-parallel classes about both centres, and whether the centres coincide, equal row for row. All 92 equal the
  24 Nov catalogue of #120 (study 2026-11-24-vacuus-resonus-catalogue, its own fields) in plates, kind and every class with its
  slice, about both centres. J84–J90 equal the 24 Nov float pilot. Group orders equal the pilot's.
- The Theorem's prediction, tested in all 56 solids with an axis or plane: a generic rational centre of L inside the solid gives
  the corner centroid's structure exactly when the corner centroid is in no special set (true in 52, different in J72, J74, J75,
  J82, as predicted).
- Negative: the Vacuus at the special points inside the solids differs from the generic one (460 points, all differ except the
  three centroids above).

## Credits and sources

The Vacuus, its sheets and kinds, and the choice of both centres are DICTO's (#87, #110, #120; decision of 24 Nov). Johnson
solids: Johnson 1966, Zalgaller 1967; exact coordinates of J84–J90 first in our study 2026-11-24-vacuus-resonus-catalogue
(PARI/GP); published closed forms (Timofeenko) still not opened (that study's LEAD 1). Methods: LLL (Lenstra, Lenstra and
Lovász 1982) through FLINT for minimal polynomials and recognition; Arb ball arithmetic (Johansson) through python-flint;
mpmath for the polishing. Concordance cross-check (`crosscheck.py "johnson" "volume centroid" "corner centroid"`): the two
centres appear in #87 (definition), #120 (catalogue, §4, two centres for the Johnson polyhedra) and the 24 Nov studies; no
other paper uses the volume centroid. No new link.

## Proposal for #87's next version (not written into the paper)

In §2, after "Throughout, O is the corner centroid, the mean of the corners", add: "For a solid whose symmetry fixes only a
line or a plane L, the corner centroid is one choice among the points of L. The Vacuus changes along L only at finitely many
special points (and lines): where the plane of two coplanar edges meets L, or where the point reflection exchanges two edges.
Everywhere else in L, and in particular at the volume centroid, it is the same as at the corner centroid; for the 92 Johnson
solids the two centroids always lie in the same special sets, so they give the same Vacuus, and only in the gyrate
rhombicosidodecahedra J72, J74, J75 and in J82 is the centroid itself special (exact; study 2026-12-04-gap-L31)." The
per-solid table belongs with #120's Johnson catalogue (its next version), where the two centres are already compared;
DICTO to choose (decision 1 in the report).

## Files

- `scripts/polish.py` (numerical proposals: registry coordinates polished to 400, 1500 or 8000 digits), `scripts/nf.py` (exact
  number field with certified signs), `scripts/exact_vacuus.py` (recognition, exact build and checks, symmetry, fixed space,
  centroids, Vacuus, special sets, controls), `scripts/verify.py` (verdict and tables), `scripts/run_all.sh` (the job).
- `data/exact-all.json` (92 rows), `data/exact-hi.json` (J84–J90 at 8000 digits), `data/table-j84-j90.md`,
  `data/special-centres.md`, `data/polish*.json` (the polished starting values), reference copies
  `data/johnson-exact-24nov.json`, `data/johnson-pilot-24nov.json`, `data/catalogue-all-24nov.json`,
  `data/johnson-float-source.json` (app registry).
- `logs/gapL31.log`.
