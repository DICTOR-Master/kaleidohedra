# DICTO's heptahedra on a member of the Penta-die family: the whole-shell angle count, compared with the dodecahedron's (23 Dec 2026)

For DICTO, not for publication. Avenue 3, first body, as DICTO decided on 23 Dec. DICTO's Penta-die and DICTO's heptahedra
(#126, The DICTO Heptahedra) are his; the count, the axis and the comparison follow study 2026-12-21-heptahedra-whole-shells and
its dodecahedron formula notes (results/dodecahedron-formula-2312.md there). Computation, checking and drafting with Claude
(Anthropic). Exact arithmetic in Q(√5) throughout. (The folder carries the date of the task; the work was done on the evening of 23 Dec.)

> **Status box.** Known before: the dodecahedron's whole-shell angle count a(n) = F(n) − X(n), with F closed (a Farey/totient part
> 12Ψ(n) + 6 from the axis cones plus a quasi-polynomial) and X(n), the merges, growing like n (20n to 65n). New here: the same count on
> an exact member of the Penta-die family (72 pentagons, 110 corners). (1) **Proved for every shell n ≥ 1:** a(n) = F(n) − X(n) with
> F(n) = 12Ψ(n) + 1566n² + 2298n + 966 + 6(−1)ⁿ − 960[3 | n], and X(n) ≥ 12. The Farey/totient part is the dodecahedron's own,
> 12Ψ(n) + 6, term for term. (2) **Exact on all terms, n = 0..40:** X(n) stays between 12 and 84 (member A) and is 12 except 24 at
> n = 33, 34 (member B), against 36 to 1704 for the dodecahedron; so a(n) = F(n) − 12 holds at 14 of the shells 1..40 for member A (none after n = 26) and
> at 38 for member B. (3) **The count depends on the member**, only through X(n) − 12. (4) **Proved: X(n) − 12 is unbounded for both
> members**: many middle cones of the member are cut by a plane through the axis that is not a mirror
> plane, a source of merges the dodecahedron does not have; most of their rays have large levels, so they show little by shell 40. (5) **Open:** a
> closed form of X(n), and whether X(n) is o(n²); the obstacles are named in section 7. Nothing here is in Lean. No paper was changed.

## 1. The member: exact, with the Penta-die's combinatorics

DICTO's Penta-die (the first certified closing die of O ⊂ rTI, #35; study 2026-12-04-gap-R14-L4) is fixed by solid-angle equations, so it
has no exact coordinates. Its family, "D12 + 60 on the arc D–I", has members with exact coordinates. scripts/member.py chooses one and
proves its combinatorics exactly.

- **Frame.** The heptahedra study's frame (dodecahedron with corners (±1, ±1, ±1), (0, ±1/φ, ±φ) and cyclic). Its face directions are the
  orbit of c = (0, φ, 1), the family's five-fold directions D; x = (1, φ², 0) is a three-fold direction I.
- **Member A (the one counted).** 12 planes g·c·y = φ² (exactly the dodecahedron's face planes) and 60 planes g·n·y = ρφ² with
  n = c + μx, g in the icosahedral group; **μ = 7√5/12**, **ρ = 23/16 + 29√5/48**. In the family's own parameters (certify.py: direction
  (1 − s)ĉ + s x̂, depth = support of the 60 faces / support of the 12):
  **s = 0.65774810…**, exactly (s/(1 − s))² = 49√5·φ/48, inside the certified closing bracket [411/625, 3289/5000]; **depth = 1.00178691…**,
  exactly depth² = ρ²|c|²/|n|², between the fair depths at the two ends of that bracket (1.0017852 and 1.0018140). μ is the simplest
  number (p + qφ)/r, by height, with s in the bracket; ρ the simplest with the depth in that range (search mode of member.py, exact tests).
  It is not the Penta-die itself (the Penta-die is fair; this member is not claimed fair) but "the Penta-die family member at s = 0.6577481…".
- **Member B (second member, to see what depends on the choice).** μ = 19/30 + 3√5/10, ρ = 7/4 + 13√5/28; s = 0.65771026…, depth 1.00179859…,
  both also inside the brackets.
- **Combinatorics, proved exactly for both** (results/member-run.log): 110 corners, 180 edges, 72 faces, Euler characteristic 2; every face a
  convex pentagon (exact cross products); every edge on exactly two planes and in exactly two faces; 80 corners on exactly three planes and
  30 on four, those 30 on two-fold axes where the planes form one orbit of the corner's stabiliser (forced for every member, as certify.py's
  type test); 20 corners on three-fold axes, 30 on two-fold axes, 60 others; the 12 faces on the D directions are regular pentagons (equal
  edges and equal circumradius, exact), the other 60 irregular and one orbit (congruent). Why this is the whole solid: every corner found
  satisfies all 72 inequalities, so the faces found are pieces of the facets, and they close up into a surface without boundary (every edge
  in two faces); a closed surface inside the boundary sphere of a convex solid is all of it, so there is no other corner or face.
- **Same as DICTO's Penta-die of the website film.** The 110 corners of the float Penta-die in DICTO's film build (k-mix study branch,
  krp-core polyhedra/penta-die-hepta.js; data/penta_die_float_kmix.json) match the member's one to one (largest distance 8.2·10⁻⁵ for
  member A, 5.7·10⁻⁵ for B, next-nearest corner 0.41 away), and its 72 faces are the member's 72 faces under that matching.
- **Control (must fail, fails):** μ = 1/10, ρ = 1 gives a plane with no corners: not this combinatorial type.

## 2. What is counted

As the 21 Dec study and #126: each face fanned from its centre (the corner mean, as the film's pieces) to its edges, one cone
T = (O; C_F, P, Q) per edge PQ of face F: **360 cones** (the film's "Penta-die · body" has 360 pieces). Whole shell n = the pieces moved by
(2/3)(aX₁ + bX₂ + cX₃), a + b + c = n, plus the turned pieces moved with a + b + c = n − 1, in every cone. The nodes are all corners of
those pieces; the angle of a node is the direction of its projection on the plane through the centre perpendicular to the axis; nodes on the
axis are left out; a(n) = number of angles. **Axis:** the three-fold corner axis through A = (φ, 0, 1/φ), the dodecahedron's axis corner;
the member has a corner on it (corner 69 of member A; it has a corner on each of the 20 three-fold axis rays). The reference
direction is the dodecahedron run's, so the angles of the two solids can be compared one by one. Cones holding A or −A: **12 axis cones**
(6 at A, 6 at −A, as for the dodecahedron); the other **348 are the middle cones** (48 for the dodecahedron).

## 3. Terms (exact; scripts/shells.py; job pdshells, FINAL ok; results/shells_A.json, shells_B.json)

a(n), n = 0..40:

- **Member A:** 1104, 4896, 11976, 21228, 35580, 52128, 70800, 94632, 120648, 148800, 182088, 217548, 255132, 297936, 342888, 389952,
  442020, 496524, 552972, 614736, 678624, 744552, 815724, 889092, 964404, 1045140, 1127832, 1212660, 1302756, 1395168, 1489332, 1588872,
  1690656, 1794456, 1903488, 2014860, 2127864, 2246364, 2367084, 2489796, 2617764
- **Member B:** equal to A at n = 0..6, 9..14, 23, 26; otherwise larger by 12 to 72: 1104, 4896, 11976, 21228, 35580, 52128, 70800, 94644,
  120660, 148800, 182088, 217548, 255132, 297936, 342888, 389964, 442068, 496536, 552984, 614748, 678636, 744576, 815736, 889092, 964428,
  1045176, 1127832, 1212732, 1302828, 1395192, 1489368, 1588908, 1690668, 1794492, 1903524, 2014884, 2127900, 2246400, 2367096, 2489844, 2617812
- **Dodecahedron** (recomputed in the same run; equal to the 21 Dec study at every shell, regression): 162, 648, 1596, 2844, 4788, 7176, 9624,
  12936, 16692, 20652, 25284, 30456, 35580, 41892, 48228, 54864, 61968, 70116, 78048, 86904, 96096, 105504, 115596, 126192, 136644, 148680,
  160296, 172320, 185400, 199020, 211728, 226104, 240912, 256104, 271440, 287820, 303588, 320700, 337884, 355524, 373680

All terms are multiples of 12 (both members). a(40)/40² = 1636.1 (member A); the dodecahedron's is 233.6.

## 4. Proved for every shell (both members)

Notation as the dodecahedron notes: i3(n) = (9n² − 3n + 2)/2, i2(n) = 6n + 1 − 2[3 | n], b(n) = ⌊(5n − 1)/2⌋,
Ψ(n) = Σ φ(m) over 2 ≤ m ≤ n + 1 plus Σ φ(m) over odd m, n + 2 ≤ m ≤ 2n + 3 (φ Euler's totient). The presence rule of the node triples
(round 1, step 1 of the notes) depends only on the pieces, not on the solid, so it holds here unchanged.

**Theorem.** For n ≥ 1, a(n) = F(n) − X(n), where

    F(n) = AX(n) + R(n) − M(n) = 12Ψ(n) + 1566n² + 2298n + 966 + 6(−1)ⁿ − 960[3 | n],

and X(n) ≥ 12 is the number of merges (rays of the middle cones, outside the axis cones and the mirror planes through the axis, that share
an angle with another such ray or with an axis class). a(0) = 1104 (AX 30, R 1200, M 114, X 12).

1. **Axis classes: AX(n) = 12Ψ(n) + 6, exactly the dodecahedron's.** The three mirror planes through the axis carry the three neighbours of
   A and the three face centres round A (the same six directions as for the dodecahedron: equal keys, exact), so each 60° sector holds one
   cone at A, (C, A, B), and one at −A whose two boundary corners are parallel to B and C with factors λ₁, λ₂ in Q(√5). In a cone at ±A the
   angle depends only on the reduced pair of the two other coefficients (notes, round 1, step 3), and a class of the cone at A equals one of
   the cone at −A only if λ₁/λ₂ is rational. It is not (structure.py: exact, all six sectors, both members; also for the dodecahedron).
   So the 12 cones give 12 sets of Ψ(n) open classes and the 6 boundary directions: 12Ψ(n) + 6. Checked against the count at every shell.
2. **Rays of the middle cones: R(n) = 348 i3(n) + 516 i2(n) + 168.** As the notes' step 5 (purely combinatorial): every cone's corners are
   independent, so different primitive triples are different rays; 348 cones contribute their interiors; of the 540 walls (360 from a face
   centre to a corner, 180 through an edge) 24 belong to the axis cones, of the 182 corner and centre rays 14. Equal to the count at every shell.
3. **Mirror-plane rays: M(n) = 36 i2(n) + 24 b(n) + 54.** Exact census (structure.py, section 3; every middle cone against each mirror
   plane, as rational solution spaces of the triple coordinates): 36 walls lie in the mirror planes (i2(n) rays each), 24 half-cones are
   halved by them (the plane β = γ of a cone whose face the mirror bisects; b(n) rays each, notes step 6), 42 corner or centre rays, and the
   12 rays (0, 1, 1) where those half-planes meet the edge walls (each shared by the two cones across the edge; present at every shell).
   All these rays lie in the six boundary classes. Equal to the count at every shell. (Dodecahedron: 6 walls, 12 half-cones, 6 points,
   6 rays (0, 1, 1), the notes' M = 3(2 i2 + 4b + 4).)
4. **X(n) ≥ 12 at every shell.** 12 pairs of solid points (a corner or face centre with another), off the axis cones, lie in a common
   half-plane through the axis that is not a mirror plane (exact coplanarity and same side, structure.py); a corner or centre ray is present at
   every shell. Each pair is one merge. The dodecahedron has no such pair.
5. **X(n) − 12 is unbounded (both members).** The special plane of a middle cone (the plane through the axis on which the cone's projected
   lattice is a K-line, notes step 4) cuts the open cone, and is not a mirror plane, in 96 cones of member A (12 of regular faces, 84 of
   irregular ones) and 132 of member B (24 and 108); exact, structure.py (the dodecahedron: none; its special planes that cut a cone are mirror
   planes). All rays of such a cone in that plane have one angle, and the plane meets the open cone in a sector, which holds infinitely many
   primitive rays. Take m of them, of levels s₁, …, s_m: at every shell n that is a multiple of lcm(s₁, …, s_m) all m are present (a ray
   of level s is present when s divides n), giving at least m − 1 merges besides the 12. So X(n) − 12 is unbounded.

So a(n) ≤ F(n) − 12 for every n ≥ 1, with equality exactly when there is no other merge, and the equality fails at infinitely many n.

## 5. Exact on all terms (n = 0..40): the merges

X(n) = F(n) − a(n), computed both as AX + R − M − a and class by class (equal at every shell):

- **Member A:** 12, 12, 12, 12, 12, 12, 12, 24, 24, 12, 12, 12, 12, 12, 12, 24, 60, 24, 24, 24, 24, 36, 24, 12, 36, 48, 12, 84, 84, 36, 48,
  48, 24, 60, 60, 36, 48, 48, 24, 60, 60.
- **Member B:** 12 at every shell except 24 at n = 33 and 34.
- **Dodecahedron** (for size): 0, 36, 72, 132, 204, 180, 348, 456, 420, 456, …, 1704 at n = 40 (the notes' X(n)).

Where member A's merges beyond the 12 come from (scripts/merges.py on the dumped classes): **only from the 60 cones of the 12 regular faces.**
Summed over shells 0..40: 492 point-point (12 per shell), 406 inside one cone, 374 between different regular-face cones, 0 involving an
irregular-face cone. Inside one cone: 12 regular-face cones have a special plane (the plane of the cone whose projected nodes lie on one line
through the axis, notes step 4) that cuts the open cone and is not a mirror plane, e.g. normal (−28, 23, 5) in the cone's triple
coordinates; its rays have large levels (the first, (1, 1, 1), then rays such as (24, 29, 1) of level 54), so they meet seldom. The 84
irregular-face cones with such a plane gave no merge by shell 40 (their first rays lie higher still). Member B's two
extra merges (n = 33, 34; results/merges-B.log) are of the same kind: 12 each, inside one regular-face cone (its special plane). Kinds over 0..40 (member A): point-point, II, IW, III, IIW, IIII, IIIW; **no merge with an axis
class** at any shell.

## 6. Comparison with the dodecahedron

- **Common angles, shell by shell** (member A, same axis and reference): 18 at n = 0, then 24 to 216, except **1236 at n = 27 and 1308 at
  n = 28**: 18, 24, 24, 24, 24, 24, 24, 36, 48, 48, 24, 24, 24, 24, 48, 48, 72, 72, 60, 84, 48, 36, 36, 48, 72, 36, 36, 1236, 1308, 48, 84,
  36, 48, 48, 96, 72, 156, 216, 168, 96, 96. The 6 mirror directions are always common; the axis classes are counted alike (12Ψ + 6) but
  lie at different angles (the boundary ratios differ), so they are not common. At n = 26 the common rays off the mirror lines are 12
  interior rays of regular-face cones and 18 corner rays; at n = 27 and 28 they are 1212 and 1284 directions from the regular-face cones, of which 1140
  and 1212 come from rays of level 57 = 2n + 3 (n = 27) or 2n + 1 (n = 28) and most of the rest from level 19: the member's regular pentagons are the dodecahedron's, turned to point at its edge midpoints
  and scaled about the face centre by r = −3/4 + 15√5/28, and at that level the two cone lattices share directions (for example the member
  ray (1, 28, 28) points at an edge midpoint of the dodecahedron). Measured exactly; the arithmetic reason for 57 is not derived here.
- **Main term.** Both counts have the same Farey/totient part, 12Ψ(n) + 6 (proved for both; the axis cones are the only source of
  totients in either). The quadratic part is the gnomon i3(n) per middle cone in both: 48 i3(n) for the dodecahedron (216n²), 348 i3(n)
  for the member (1566n²). If X(n) = o(n²), a(n)/n² → 1566 + 108/π² = 1576.94 for the member (216 + 108/π² for the dodecahedron, proved there
  in round 5).
- **Merges.** The dodecahedron's X(n) is of order n (36 to 1704 here; 0.46 % of a(40)); the member's is 12 to 84 (0.002 % of a(40)) and,
  for member B, 12 at 39 of 41 shells. The member's middle cones are seven times as many, but their projected lattices almost never align.
- **The dodecahedron's closed families, and their counterparts:**
  - **X_lin (golden merges along linear partner maps):** the member has linear cone pairs too (det(B₀ + xB₁) = 0 for all x: 3228 ordered
    pairs of middle cones, against the dodecahedron's 192, both members; structure.py), but they carry almost nothing: member B has no merge
    between different cones except at n = 33, 34; member A's cross-cone merges are in the regular-face cones only, with multipliers of many
    norms (φ and 1/φ occur at n = 24, 25, 29, 35 among others). No counterpart of the five maps A–E was found.
  - **L (a plane of rays with the angle of an axis class) and S (conics):** counterparts exist as sets: for 36 pairs (middle cone, axis cone)
    of member A the form Q_jk is a product of rational planes and for 324 it is a conic, crossing the region where the axis class is positive
    (numerical screen; B: 24 and 372; the dodecahedron: 12 and 36, which carry its L and S). But no such ray of level ≤ 90 exists on any of
    them (exact enumeration, both members; so none of them gives a merge before shell 44, as a ray of level s needs s ≤ 2n + 3), none of
    level ≤ 30 in any of the 4176 pairs (member A, exhaustive, so the screen missed nothing before shell 14), and none of level ≤ 3000 on
    the planes; the planes have coefficients of size 10⁶ to 10¹⁴ (e.g. 802396 t₁ + 1480126 t₂ = 1630535 t₃). None was seen to shell 40.
    Least rays on the planes (planefirst.py, level by level to 200000, exact verification; results/planefirst_*.json): of member A's three
    plane types, two do not meet the region at all (the real interval is empty at every level; the region on a plane is a fixed sector), and
    the third, 802396 t₁ + 1480126 t₂ = 1630535 t₃ (in 12 pairs), has its least ray at level 12312, t = (75, 6395, 5842), with the axis
    class (1022350 : 3170561); that ray merges first at shell 2,105,350. So member A **has a counterpart of L** (in 12 regular-face cones), but
    it is invisible on any shell that can be built; other rays of the same plane may merge earlier (not searched by shell), but none before
    shell 44. Member B: none of its plane factors meets the region (all 48), so **member B has no counterpart of L**.
  - **Q (wall rays against interior rays), w, κ (classes of three or more rays):** in member A IW merges occur at n = 15, 16, 27, 28, 32, 33,
    35, and classes of three or four rays from n = 24 on, all in regular-face cones; none of the dodecahedron's wall family w (one wall ray
    against an axis class) occurs.

## 7. Not settled, with the obstacle

- **A closed form for X(n) − 12.** For member A it is a sum over the special planes of 12 regular-face cones (a count of primitive points of
  a plane lattice of index 28 over the lattice spanned by its two wall rays, with the presence rule: finite work of the kind of the notes'
  family C, not done) plus merges between different regular-face cones (quadratic partner maps, of the kind of the dodecahedron's Iq,
  which has no closed form there either). Since member B lacks almost all of it, it is an arithmetic accident of member A, not a feature of
  the family.
- **X(n) = o(n²).** Round 5 of the notes proves X(n) = O(n^(3/2+ε)) for the dodecahedron from finite facts about its cone pairs and a
  bound for integer points on surfaces. Transferring it needs those finite facts for the member's 120,756 ordered middle pairs and 4176
  middle/axis pairs (the base points and the non-vanishing of q_ji); only the rank-3 fact (all 348 cones) and the linear-pair list were
  checked here.
- **When the L and S counterparts first contribute.** Member A's plane family exists (least ray at level 12312, first merge of that ray at
  shell 2,105,350); the earliest merge of the whole family is not computed (it needs the least class level over the plane, a second
  search of the same kind). For the conics (S), no rational point of level ≤ 90 lies in the region; whether they have rational points at
  all (Legendre's criterion on forms with coefficients up to 10¹⁴) is not decided.

## 8. Checks and controls

- Dodecahedron terms recomputed in the same code equal the 21 Dec study at every shell 0..40 (regression), and its X(n) equals the notes'
  X(n) (0, 36, 72, 132, 204, 180, 348, …).
- Member R(n) equals 348 i3 + 516 i2 + 168 at every shell 1..40 (computed by distinct rays, not by the formula).
- formula.py (results/formula-run.log, FINAL ok): AX, R, M, F and a = F − X at every shell, both members; controls that must fail and do:
  the dodecahedron's F on the member, and M with b(n + 1) in place of b(n).
- structure.py controls on the dodecahedron: 192 linear ordered pairs (as the notes' round 5), its L planes and S conics found, axis
  ratio irrational, rank 3 in all 48 middle cones. axisfam.py control: the dodecahedron's families start at shell 3 (the conic S1, level 9).
- member.py control μ = 1/10 fails the combinatorics.

## 9. For DICTO to decide

1. (recommended) Treat the Penta-die family count as member-dependent: record F(n) − 12 (closed, an upper bound for every member, equal to
   a(n) at most shells) as the family's term, with member A's exact terms as the worked example; no sequence entry yet.
2. Fix member A (simplest parameter in the closing bracket) as the reference member and take its terms as the sequence.
3. Search the family for a member whose special planes all avoid the open cones (then X(n) − 12 could stay small); for members A and B
   a(n) = F(n) − 12 is false infinitely often (section 4, item 5).

## Programs and results

- scripts/member.py (search; verify MU RHO TAG), scripts/shells.py TAG NMAX [NDOD], scripts/structure.py TAG, scripts/formula.py,
  scripts/merges.py TAG, scripts/axisfam.py TAG LMAX [all], scripts/planefirst.py TAG SMAX. shells.py reuses the 21 Dec study's exact
  geometry (angle_seq_20dec.py, layer2.py) unchanged.
- results: member-run.log, shells_A.json, shells_B.json, structure_A.json, structure_B.json, formula-run.log, axisfam_*.json,
  planefirst_*.json, planefirst-run.log, merges-A.log, merges-B.log. data: member_A.json, member_B.json (exact corners, faces, planes), penta_die_float_kmix.json.
- Jobs (compute host, single core): pdshells, pdstruct, pdaxis, pdplane.

## Credits

DICTO: the Penta-die, the DICTO Heptahedra (#126), the whole-shell count and the decision to study it on the Penta-die family (avenue 3).
Methods from this research's earlier studies: the exact angle count (2026-12-20/21 heptahedra studies), the structural split and the
pair tests (dodecahedron formula notes, rounds 1–5), the family and its certification (2026-12-04-gap-R14-L4, with the Krawczyk test and
Arb as credited there).
