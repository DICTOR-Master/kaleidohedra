"""Part V (23 Dec 2026): write formalization.yaml, CLAIMS.md and README.md of goldberg-revisited-part5-lean from comparator.json
(run make_entry5.py first, in the entry directory). Structure as Part IV's make_entry_meta.py. With Claude (Anthropic)."""
import json
T = json.load(open('comparator.json'))['theorem_names']
short = [t.split('.')[-1] for t in T]
ONE = "as rebuilt, one member"
KOCH = " Koch's polyhedron (Dissertation, Marburg 1972; Koch and Fischer, Z. Kristallogr. 135 (1972) 73), rebuilt from the definition; one member."
NOTE = {
 'goldberg9I1_fillsSpace': "9-I-1: the arm of the seven-cube star cluster (Part III's capped prism, box height 2), " + ONE + ".",
 'goldberg9I2_fillsSpace': "9-I-2: the arm of the thirteen-cube star (box height 4), " + ONE + ".",
 'goldberg9I3_fillsSpace': "9-I-3: the arm of the four-cube star (box height 1), " + ONE + ".",
 'goldberg9II_fillsSpace': "9-II: the half z >= 0 of the pencil cube stretched by every lam > 0 along (1, 1, 1).",
 'goldberg9II0_fillsSpace': "9-II-0: the half of the pencil cube by the plane through two opposite corners, stretched by every lam > 0 along (1, 1, 1).",
 'goldberg9III_fillsSpace': "9-III: the half of every right or inclined symmetric hexagonal prism (w, b, c, L > 0, every shear dx) by the plane 3y - 2z = -L through its centre (it cuts both bases when L < 3(b + c)).",
 'goldberg9IV_fillsSpace': "9-IV: the quarter of the truncated octahedron by the planes y = z and y = -z, " + ONE + ".",
 'goldberg9V_fillsSpace': "9-V: the quarter of the truncated octahedron by the planes z = 0 and x = 3y, " + ONE + ".",
 'goldberg9VI_fillsSpace': "9-VI: the quarter of 16-I nearest one hexagon, " + ONE + ".",
 'goldberg9VII_fillsSpace': "9-VII: the half of the ten-of-diamonds by the plane x = 3y through its axis, " + ONE + ".",
 'goldberg9VIII_fillsSpace': "9-VIII: the third of 16-I by half-planes from its 3-fold axis, " + ONE + ".",
 'goldberg9IX_fillsSpace': "9-IX: the third of 13-III by half-planes from its 3-fold axis (triangular frame), " + ONE + ".",
 'goldberg9IX0_fillsSpace': "9-IX-0: the third of 13-III-0 (triangular frame), " + ONE + ".",
 'goldberg9X_fillsSpace': "9-X and 9-X-2: the half z >= 0 of the rectangular cell 12-II, every a, b, u, w > 0, L >= 0 (L = 0: 9-X-2).",
 'goldberg9X1_fillsSpace': "9-X-1: the half of 12-II by a plane through its axis x, every a, b, u, w > 0, L >= 0.",
 'goldberg9XI0_fillsSpace': "9-XI-0: the half z <= 0 of the trapezoidal cell 12-V-0 (its tiling by congruent layers built here), " + ONE + ".",
 'goldberg9XI1_fillsSpace': "9-XI-1: the half z <= 0 of the trapezoidal cell 12-V, " + ONE + ".",
 'goldberg9XI2_fillsSpace': "9-XI-2: the half of 12-V by the plane 4x = 3z through its 2-fold axis, " + ONE + ".",
 'goldberg9XII_fillsSpace': "9-XII and 9-XII-0: the half y <= 0 of the rhombic cell 12-III, every u > 0, L >= 0, p, q != 0 (L = 0: 9-XII-0).",
 'goldberg9XVII_fillsSpace': "9-XVII: 8-XXVII (Part III's 7-XXIX with f = 1/4 cut by the regular hexagonal prism of inradius 1/2) joined with its mirror image in its base, equal heights; the member of height sqrt 6/2 (circumradius 1), given scaled by sqrt 2 with the prism axis along (1, 1, 1), and every image of it under the stretch by a > 0 along that axis (every height of the prism; f = 1/4 and equal heights of the two parts only).",
 'goldberg9XVIII_fillsSpace': "9-XVIII: 8-XXVII-0 (8-XXVII with f = 1/4 without its bottom prism) joined with its mirror image in its base, equal heights; the same position and scale, and every stretch by a > 0 along the axis (every height of the prism; f = 1/4 and equal heights of the two parts only).",
 'goldberg9XIX_fillsSpace': "9-XIX: the half of the ten-faced third of the truncated octahedron by the plane x + y = z, " + ONE + ".",
 'goldberg9XX_fillsSpace': "9-XX: the half of the eleven-faced half of 16-I by the plane y = -3z, " + ONE + ".",
 'goldberg9XXI_fillsSpace': "9-XXI: the join of the eighth pin (1/4) 0 (7-XXVII) with its mirror image, " + ONE + ".",
 'goldberg9XXI1_fillsSpace': "9-XXI-1: the join of the eighth pin (1/4) (1/2) (7-XXVII-1) with its mirror image, " + ONE + ".",
 'goldberg9XXII_fillsSpace': "9-XXII: the half of the eleven-faced union of four 7-XXVII by the plane 2x - z = 3, " + ONE + ".",
 'goldberg9XXII1_fillsSpace': "9-XXII-1: the half of the eleven-faced union of four 7-XXVII-1 by the plane x/2 - 3z = 5, " + ONE + ".",
 'goldberg9XXX_fillsSpace': "9-XXX: the half of the twelve-faced union of four 7-XXIX (f = 1/4, two of each hand) by the plane -x - 4y + 2z = 6 through its 2-fold axis; the member of height sqrt 6/2, given scaled by sqrt 2 with the prism axis along (1, 1, 1), and every stretch by a > 0 along that axis (every height of the prism; f = 1/4 only).",
 'goldberg9XXIII_fillsSpace': "9-XXIII (Koch 9/10-1): the Dirichlet region of the point (0, 0, 1/4) in its orbit under the cubic space group I4_132 (no. 214; cubic cell edge 1); 234-46, 17 edges."+KOCH,
 'goldberg9XXIV_fillsSpace': "9-XXIV (Koch 9/8-1): the Dirichlet region of the point (1/12, 1/4, 5/12) in its orbit under I432 (no. 211); 36-224, 15 edges."+KOCH,
 'goldberg9XXV_fillsSpace': "9-XXV (Koch 9/8-2): the Dirichlet region of the point (1/12, 1/6, 1/4) in its orbit under Fm-3c (no. 226, origin at a point of site symmetry 432); 36-305, 15 edges."+KOCH,
 'goldberg9XXVI_fillsSpace': "9-XXVI (Koch 9/10-2): the Dirichlet region of the point (1/12, 1/3, 1/3) in its orbit under I-43m (no. 217); 72-127, 17 edges."+KOCH,
 'goldberg9XXVII_fillsSpace': "9-XXVII (Koch 9/12-2): the Dirichlet region of the point (1/12, 1/12, 1/4) in its orbit under I-43m (no. 217); 1080-2(10), 19 edges."+KOCH,
 'goldberg9XXVIII_fillsSpace': "9-XXVIII: the half of the stated 9-XXIII by the plane y = 0 through its 2-fold axis; 10152-2(10), 19 edges; one member.",
 'goldberg9XXIX_fillsSpace': "9-XXIX: the half of the stated 9-XXIV by the plane 2x + y + 2z = 5/4 through its 2-fold axis; 10134-119, 18 edges; one member.",
 'further_fillsSpace': "Further nine-faced space-fillers, not in Goldberg's table; they may occur in Koch's dissertation (1972), which we have not seen: the half of the stated 9-XXIII by the plane -2y + z = 1/4 (11124-2(10), 19 edges), the half of the stated 9-XXIV by the plane x - y + z = 1/4 (10053-119, 18 edges), and the Dirichlet region of the point (0, 0, 1/8) in its orbit under I2_13 (no. 199; 153-127, 17 edges).",
 'p5Table_length': "Section 5: the table as transcribed has forty-one rows.",
 'p5Table_rows': "Section 5: every row has nine faces, face sides summing to twice the edges, vertices = edges - 7, vertex degrees summing to twice the edges.",
 'p5Table_bruckner': "Section 5: every row with a Brueckner number (five in the data) is simple with fourteen vertices.",
 'p5Table_formulas': "Section 5, disagreement 2: the table has 31 different polyhedron formulas.",
 'p5Table_formulas_ne_thirty': "Section 5, disagreement 2: not 30, as Goldberg's text says.",
 'p5_control_edges': "Section 5: negative control, a row with one edge more fails the edge sum.",
}
for s in short: assert s in NOTE, s
FILL = [s for s in short if s.endswith('_fillsSpace') and s != 'further_fillsSpace']; FACT = [s for s in short if not s.endswith('_fillsSpace')]
assert len(FILL) == 35 and len(short) == 42
LIBX = ("Proved but not compared, in the separate library `GoldbergFurther` (modules P5KB to P5KF; not a default target and not imported by `Solution`; `lake build GoldbergFurther` builds it, one module at a time), five more nine-faced "
        "Dirichlet regions that are not in Goldberg's table and may occur in Koch's dissertation (1972), which we have not seen: "
        "`ennea252_38_fillsSpace` (Pn-3m, no. 224, origin at -43m, point (1/12, 1/3, 1/3); 252-38, 18 edges), `ennea1125_127_fillsSpace` (I432, point (1/24, 7/24, 5/12); 1125-127, 17 edges), "
        "`ennea36_143_fillsSpace` (I-43d, no. 220, point (0, 0, 1/8); 36-143, 15 edges), `ennea1026_135_fillsSpace` (I4_132, point (1/24, 5/24, 7/24); 1026-135, 16 edges), "
        "`ennea216_135_fillsSpace` (I4_132, point (1/12, 1/3, 1/3); 216-135, 16 edges).")
PARAM = ['goldberg9II_fillsSpace', 'goldberg9II0_fillsSpace', 'goldberg9III_fillsSpace', 'goldberg9X_fillsSpace', 'goldberg9X1_fillsSpace', 'goldberg9XII_fillsSpace', 'goldberg9XVII_fillsSpace', 'goldberg9XVIII_fillsSpace', 'goldberg9XXX_fillsSpace']
NOT = ("9-XIII to 9-XVI (their parents 13-I and 13-I-0 are fixed only by Goldberg's two top views; a rebuild by layers of prisms "
       "over the plane-filling pentagon gives his 14-VIII but not the faces he lists for 13-I, Section 6 of the paper); the "
       "other members of the one-member families; 9-XVII, 9-XVIII and 9-XXX for pinwheel fractions other than 1/4, and 9-XVII and 9-XVIII with parts of different heights (these are not linear images of the stated member; the certificate used here takes rational numbers, one member at a time); "
       "the other points of the positions of 9-XXIV, 9-XXV, 9-XXVI and 9-XXVII and the other cutting planes of 9-XXVIII and 9-XXIX (the region changes its shape with the point, so the members are not linear images of one another; the paper gives the ranges from exact spot checks on grids); "
       "that the regions stated for 9-XXIII to 9-XXVII are the polyhedra of Koch's numbers 9/10-1, 9/8-1, 9/8-2, 9/10-2 and 9/12-2 (Koch's coordinates are not available to us: the identification rests on Goldberg's formulas, numbers of edges and stated symmetry, and on the formulas of the two halves); "
       "that each stated hull is the Dirichlet region of its point (exact Python check, not Lean; the Lean theorems are about the hulls and use the motions of the space group only); the edge counts "
       "and face-vertex formulas of the rebuilt solids (exact Python checks, not Lean); that the hulls given for 9-XVII, 9-XVIII, "
       "9-XXI, 9-XXI-1 and behind 9-XXII, 9-XXII-1 and 9-XXX are the unions of the pieces of Parts III and IV named in their "
       "descriptions, and that the hulls cell13z and trap12V0 are 13-III-0 and 12-V-0 (exact Python checks, not Lean); Brueckner's "
       "numbers themselves; whether Goldberg's list is complete (open); the identification of each rebuilt solid with Goldberg's "
       "drawing (Table 1 and Section 4 of the paper give the reading).")
def wrap(t, ind):
    out, line = [], ''
    for w in t.split():
        if len(line) + len(w) + 1 > 70: out.append(line); line = w
        else: line = (line + ' ' + w).strip()
    out.append(line); return '\n'.join(ind + l for l in out)
I6 = ' ' * 6
al = '\n'.join(f'''    - source: "Part V {'Theorem 1' if s in FILL else 'Section 5'}, {NOTE[s].split(':')[0]}"
      lean: "GoldbergRevisited.Enneahedra.{s}"
      module: "Challenge"
      status: "proved"
      note: "{NOTE[s].replace('"', "'")}"''' for s in short)
y = f'''# yaml-language-server: $schema=https://raw.githubusercontent.com/mathlib-initiative/formalization.yaml/main/schema/formalization.schema.json
# formalization.yaml v0.4
version: "v0.4"

project:
  name: "Goldberg's space-filling enneahedra: thirty-seven symbols of his 1982 table fill space, and the table's arithmetic"
  description: >-
{wrap("Michael Goldberg's table of the known convex space-filling enneahedra (1982) lists forty-one symbols, 9-I-1 to 9-XXX. "
      "Thirty-seven are rebuilt exactly in DICTO's Part V paper (five of them, 9-XXIII to 9-XXVII, are E. Koch's Dirichlet regions, rebuilt from the definition); for each of them the rebuilt solid is proved to fill Euclidean "
      "3-space in the strict sense of Parts I to IV: a compact convex body with non-empty interior, and countably many isometric "
      "copies cover space, have pairwise disjoint interiors and are locally finite. Families are proved for every member where "
      "the construction has free parameters and the proof covers them; one member elsewhere. The arithmetic of all forty-one "
      "printed rows is decided by the kernel, with the count of different formulas (31, not 30 as the text says). The definitions "
      "of DICTO's Part I to Part IV entries that the statements use are carried over word for word, and their library unchanged in "
      "statements and proofs (the lane imports of scripts/chain_all.py only order the build). This formalises Theorem 1 of DICTO's "
      "Part V paper (draft, 24 December 2026) for those thirty-seven symbols (thirty-five theorems: 9-X-2 and 9-XII-0 are the members "
      "L = 0 of the statements for 9-X and 9-XII), its Section 5 table facts, and three further nine-faced space-fillers of its Section 7 that are not in Goldberg's table.", '    ')}
  authors:
    - "DICTO"
  license: "Apache-2.0"
  responsible_maintainers:
    - "DICTO"

classification:
  arxiv: ["math.MG"]
  msc2020: ["52C22", "52B10"]

sources:
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part V: The Enneahedra (draft, 24 December 2026; Theorem 1, Section 5)"
    authors:
      - "DICTO"
    type: "paper"
    location: "draft, not yet published"
    relationship: "formalizes"
    note: >-
{wrap("Theorem 1 for the thirty-seven rebuilt symbols (thirty-five theorems), the table facts of Section 5, and three of the further nine-faced space-fillers of Section 7, as stated in the theorems below. " + LIBX + " Not formalised: " + NOT, I6)}
    license: "CC-BY-SA-4.0"
    author_endorsement: "participated"
  - title: "On the space-filling enneahedra"
    authors:
      - "M. Goldberg"
    id: "doi:10.1007/BF00147314"
    type: "paper"
    location: "Geom. Dedicata 12 (1982) 297-306"
    relationship: "formalizes"
    note: >-
{wrap("Goldberg's table of the space-filling enneahedra and his constructions, from which he concludes that each piece fills space. They supply the pieces and the route of each proof; the printed edges and formulas are transcribed into the table data p5Table.", I6)}
    author_endorsement: "n/a"
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part III: The Heptahedra (paper #135)"
    authors:
      - "DICTO"
    id: "doi:10.5281/zenodo.25150971"
    type: "paper"
    location: "https://doi.org/10.5281/zenodo.25150971"
    relationship: "background"
    note: "Part III and its library (with Parts I, II and IV), used here unchanged; the arms of 9-I and the pinwheel pieces are Part III's."
    license: "CC-BY-SA-4.0"
    author_endorsement: "participated"

related_formalizations:
  - id: "PALOMAR-2026-12-06-000062"
    relationship: "other"
    note: "DICTO's Part I entry (goldberg-revisited-lean): its definitions are carried in the same definitions block; new here: namespace GoldbergRevisited.Enneahedra."
  - id: "PALOMAR-2026-12-12-000015"
    relationship: "other"
    note: "DICTO's Part II entry: its definitions and library are carried; no enneahedron is stated there."
  - id: "PALOMAR-2026-12-19-000331"
    relationship: "other"
    note: "DICTO's Part III entry: the capped prisms (9-I arms) and the pinwheel pieces are its solids; new here: the thirty-six FillsSpace statements for the enneahedra and the six table statements."

status:
  scope: >-
{wrap("Formalised: FillsSpace for the thirty-seven rebuilt symbols of Goldberg's 1982 table, as stated in thirty-five theorems (" + ', '.join(FILL) + "), for three further nine-faced space-fillers (further_fillsSpace), and the table facts (" + ', '.join(FACT) + "). Not formalised: " + NOT, '    ')}
  sorry_count: 0
  sorry_in_definitions: 0
  axioms: []

automation:
  methods:
    - method: "agent"
      models: ["Claude Opus (Anthropic)"]
      framework: "Claude Code (Opus)"
      tool_setup: >-
{wrap("A Claude Code agent wrote the Lean statements and proofs in a terminal session, compiling with Lake against Mathlib v4.35.0-rc2 on a Linux workstation; tiling certificates generated by Python scripts from the exact study data and checked in Lean; plain Mathlib tactics otherwise.", " " * 8)}
      cost:
        wall_time: "23 and 24 December 2026"
        spend_usd: "subscription-based"
        hardware: "local Linux workstation"
      prompting_notes: >-
{wrap("DICTO set the project, the strict definition of filling space and the order of the series; the agent followed Goldberg's constructions symbol by symbol, with milestone builds and negative controls.", " " * 8)}
  spend_usd: "subscription-based"
  notes: >-
{wrap("DICTO directed the work; the Lean statements and proofs were written by the agent. Every milestone was checked by a Lake build and by #print axioms (only propext, Classical.choice and Quot.sound). No independent human line-by-line audit of the Lean code has been made.", '    ')}

fidelity:
  divergences: >-
{wrap("(1) Each symbol is given by explicit corners or cutting planes, as one realization of its family or as a parameterized family; different parameter values can give similar pieces. (2) One-member symbols cover only the member stated. (3) 9-IX and 9-IX-0 are given in the triangular frame (u, v, z) -> (u + v/2, sqrt 3/2 v, z); 9-XII through the linear map (x, y) -> (p(x - y), q(x + y)); 9-XVII, 9-XVIII and the union behind 9-XXX, pieces of the equilateral triangular prism, as the member of height sqrt 6/2 (circumradius 1) scaled by sqrt 2 and placed with the prism axis along (1, 1, 1), where the corners are rational, and its images under the stretch Octahedra.stretch111 a along that axis, a > 0, which are the members of every other height (a similar copy fills space exactly when the piece does). (4) FillsSpace allows any isometries, reflections included. (5) The family theorems hold for every parameter value in their hypotheses (every lam > 0; every w, b, c, L > 0 and dx; every a, b, u, w > 0 and L >= 0; every u > 0, L >= 0, p, q != 0; every stretch a > 0); that the set then has nine faces is checked in the paper at stated members only, and for some values it has not (the plane of 9-III misses the bases when L >= 3(b + c)); the extra members are other convex solids or the -0 members. (6) The table data p5Table is a transcription of the printed rows (edges, face counts, vertex counts, Brueckner flag), not a computation from solids.", '    ')}

review:
  status: "self-assessed"
  reviewers:
    - "none"
  notes: >-
    The statement file was compared with the Part V paper (Table 1). The
    paper has not had human peer review.

alignment:
  namespace: "GoldbergRevisited.Enneahedra"
  statements:
{al}

acknowledgements: >-
{wrap("Mathlib and the Lean FRO toolchain; the Palomar template. Mathematical credits as listed under sources and as cited in the paper: Goldberg (1976, 1979, 1981, 1982); E. Koch (Dissertation, Marburg 1972) and E. Koch and W. Fischer (Z. Kristallogr. 135 (1972) 73) for the polyhedra 9-XXIII to 9-XXVII; Federico; Brueckner; Grace.", '  ')}
'''
open('formalization.yaml', 'w').write(y)
c = f'''# Claims and the theorems that prove them

Each line: claim :: kind :: checked theorems :: why the theorems prove the claim itself and not only instances of it.
`FillsSpace P` (Part I's definition, unchanged): `P` is compact and convex with non-empty interior, and countably many
isometric copies cover space, have pairwise disjoint interiors and are locally finite.

- Theorem 1, the symbols whose constructions have free parameters fill space for every member in the hypotheses :: construction :: {', '.join(PARAM)} :: quantified over every parameter value in the hypotheses
- Theorem 1, the thirty-seven rebuilt symbols fill space (thirty-five theorems with the line above); the others among them one member each, as rebuilt :: construction :: {', '.join(s for s in FILL if s not in PARAM)} :: the stated member is the rebuilt solid itself (Section 4 of the paper)
- Section 7, three further nine-faced space-fillers that are not in Goldberg's table :: construction :: further_fillsSpace :: the three stated solids themselves
- Section 5, the arithmetic of the forty-one printed rows and the count of formulas :: structure :: {', '.join(FACT)} :: decided by the kernel over the whole transcribed table; the control fails as it must

{LIBX}

Not formalised (one list, the same in README and formalization.yaml): {NOT}
'''
open('CLAIMS.md', 'w').write(c)
lst = '\n'.join(f'- `{s}`: {NOTE[s]}' for s in short)
r = f'''# Goldberg's Space-Filling Enneahedra in Lean

A Lean 4 / Mathlib formalisation of **Theorem 1 of DICTO's Part V paper**, *Goldberg's Space-Fillers Revisited: Knowns
and Unknowns. Part V: The Enneahedra* (draft, 24 December 2026), for all thirty-seven rebuilt symbols, and of the table facts
of its Section 5.

**Known, new, and the question answered.** Michael Goldberg tabulated the known convex space-filling enneahedra in *On
the space-filling enneahedra* (Geom. Dedicata 12 (1982) 297–306): forty-one symbols, 9-I-1 to 9-XXX, each a part of a
solid that fills space, a join of pieces of a tiling, or one of E. Koch's Dirichlet regions. New: a machine-checked proof that **the thirty-seven rebuilt
symbols fill space** (thirty-five theorems; 9-X-2 and 9-XII-0 are the members L = 0 of the statements for 9-X and 9-XII), under the strict definition of Parts I to IV (compact convex body with non-empty interior,
countably many isometric copies, cover, pairwise disjoint interiors, locally finite), and the kernel's check of the
arithmetic of every printed row: the table has 31 different formulas, not the 30 the text says. Question answered:
do these symbols of Goldberg's table fill space? Yes, as stated.

This entry extends DICTO's Part I to Part IV entries: the definitions of the Part I to Part IV entries that the statements
use are carried over word for word, and their library unchanged in statements and proofs (the lane imports of
`scripts/chain_all.py` only order the build); the Part I to IV definitions open the definitions block of `Challenge.lean`, the Part V definitions follow in the
namespace `GoldbergRevisited.Enneahedra`. The whole block is one verbatim stretch of `GoldbergRevisited/Statement.lean`
(the Parts I-II block, then the namespaces Octahedra and Enneahedra), so that Lean's auxiliary proof constants get the
same names in `Challenge` and `Solution`; the comparator matches them by name.

Author and maintainer: DICTO. The Lean code was written with an AI agent (Claude Code, Opus); see `formalization.yaml`,
section `automation`.

## The result

{len(short)} theorems in `Challenge.lean` (statements, `sorry`) and `Solution.lean` (proofs from the library):

{lst}

## Further nine-faced space-fillers

The search for Koch's regions (all 36 cubic space groups, orbits of points with coordinates k/24) met eight nine-faced
space-fillers that are not in Goldberg's table; they may occur in Koch's dissertation (1972), which we have not seen.
Three are compared (`further_fillsSpace`, above): two halves of 9-XXIII and 9-XXIV by other planes through the 2-fold axis,
and the Dirichlet region 153-127. {LIBX}
They are kept out of `Challenge.lean` to keep it inside the size limit and to keep the build of `Solution` short.

Not formalised: {NOT}

## Checking

`lake build` builds the library, `Challenge` and `Solution`; `python3 scripts/compare_statements.py Challenge.lean
Solution.lean .` checks that the statements and definitions agree word for word; `scripts/verify-comparator.sh` runs
the comparator. Axioms: only `propext`, `Classical.choice`, `Quot.sound`.

The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the
paper has not had human peer review.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

## Credits

Goldberg (1976, 1979, 1981, 1982) for the pieces and constructions. The polyhedra 9-XXIII to 9-XXVII are E. Koch's
(*Wirkungsbereichspolyeder und Wirkungsbereichsteilungen zu kubischen Gitterkomplexen*, Dissertation, Marburg 1972; E. Koch and
W. Fischer, Z. Kristallogr. 135 (1972) 73); here they are rebuilt from the definition, and their identification with Koch's
numbers rests on Goldberg's formulas, numbers of edges and symmetry. Federico, Brückner and Grace as cited in the paper. Mathlib and the Lean FRO toolchain.

## Licence

Apache-2.0 (code). The paper is CC BY-SA 4.0.
'''
open('README.md', 'w').write(r)
print('written formalization.yaml, CLAIMS.md, README.md;', len(short), 'theorems')
