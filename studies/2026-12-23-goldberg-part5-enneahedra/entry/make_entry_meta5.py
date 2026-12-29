"""Part V (23 Dec 2026): write formalization.yaml, CLAIMS.md and README.md of goldberg-revisited-part5-lean from comparator.json
(run make_entry5.py first, in the entry directory). Structure as Part IV's make_entry_meta.py. With Claude (Anthropic)."""
import json
T = json.load(open('comparator.json'))['theorem_names']
short = [t.split('.')[-1] for t in T]
ONE = "as rebuilt, one member"
C13 = " Rebuilt from Goldberg's top views (1979, Figs. 6 and 7) as interlocking layers, in the coordinates (x, y, z/h) where the corners are rational; one member."
KOCH = " Matched to Koch's polyhedron of that number (Dissertation, Marburg 1972; Koch and Fischer, Z. Kristallogr. 135 (1972) 73) by Goldberg's formula, number of edges and symmetry; neither the match nor that the hull is the Dirichlet region is a Lean statement; one member."
NOTE = {
 'goldberg9I1_fillsSpace': "9-I-1: the arm of the seven-cube star cluster (Part III's capped prism, box height 2), " + ONE + ".",
 'goldberg9I2_fillsSpace': "9-I-2: the arm of the thirteen-cube star (box height 4), " + ONE + ".",
 'goldberg9I3_fillsSpace': "9-I-3: the arm of the four-cube star (box height 1), " + ONE + ".",
 'goldberg9II_fillsSpace': "9-II: the half z >= 0 of the pencil cube stretched by every lam > 0 along (1, 1, 1).",
 'goldberg9II0_fillsSpace': "9-II-0: the half x + y <= 2z of the pencil cube stretched by every lam > 0 along (1, 1, 1); the plane passes through the two opposite corners on that axis.",
 'goldberg9III_fillsSpace': "9-III: the half of every right or inclined symmetric hexagonal prism (w, b, c, L > 0, every shear dx) by the plane 3y - 2z = -L through its centre (it cuts both bases when L < 3(b + c)); one plane for each prism. The statement is the instance n = (0, 3, -2), d = -L of `goldberg8IV_fillsSpace` of DICTO's Part IV entry, which is for every central plane.",
 'goldberg9IV_fillsSpace': "9-IV: the quarter of the truncated octahedron by the planes y = z and y = -z, " + ONE + ".",
 'goldberg9V_fillsSpace': "9-V: the quarter of the truncated octahedron by the planes z = 0 and x = 3y, " + ONE + ".",
 'goldberg9VI_fillsSpace': "9-VI: the quarter of 16-I nearest one of its four corners of degree 3 (the corner (2, 2, 2)), " + ONE + ".",
 'goldberg9VII_fillsSpace': "9-VII: the half of the ten-of-diamonds by the plane x = 3y through its axis, " + ONE + ".",
 'goldberg9VIII_fillsSpace': "9-VIII: the third of 16-I by half-planes from its 3-fold axis, " + ONE + ".",
 'goldberg9IX_fillsSpace': "9-IX: the third of 13-III by half-planes from its 3-fold axis (triangular frame), " + ONE + ".",
 'goldberg9IX0_fillsSpace': "9-IX-0: the third of 13-III-0 (triangular frame), " + ONE + ".",
 'goldberg9X_fillsSpace': "9-X and 9-X-2: the half z >= 0 of the rectangular cell 12-II, every a, b, u, w > 0, L >= 0 (L = 0: 9-X-2).",
 'goldberg9X1_fillsSpace': "9-X-1: the half of 12-II by the plane 2y = 3z through its axis x, every a, b, u, w > 0, L >= 0; one plane for each cell.",
 'goldberg9XI0_fillsSpace': "9-XI-0: the half z <= 0 of the trapezoidal cell 12-V-0 (its tiling by congruent layers built here), " + ONE + ".",
 'goldberg9XI1_fillsSpace': "9-XI-1: the half z <= 0 of the trapezoidal cell 12-V, " + ONE + ".",
 'goldberg9XI2_fillsSpace': "9-XI-2: the half of 12-V by the plane 4x = 3z through its 2-fold axis, " + ONE + ".",
 'goldberg9XII_fillsSpace': "9-XII and 9-XII-0: the half y <= 0 of the rhombic cell 12-III, every u > 0, L >= 0, p, q != 0 (L = 0: 9-XII-0).",
 'goldberg13I_fillsSpace': "13-I (the parent of 9-XV and 9-XVI): the convex hull of the exact corners of the Dirichlet region of (1/6, 1/3, 0) in the orbit of the p4g points (a, 1/2 - a), (a - 1/2, a), (-a, a - 1/2), (1/2 - a, -a), a = 1/6, the second and fourth raised by one layer, h^2 = 1/20 (by exact computation, not Lean: the hull is that region, with 1(10)20-1(20) and 32 edges)."+C13,
 'goldberg13I0_fillsSpace': "13-I-0 (the parent of 9-XIII and 9-XIV): the same construction with a = 1/8, h^2 = 1/4 (by exact computation, not Lean: 850-3(16), 30 edges)."+C13,
 'goldberg9XIII_fillsSpace': "9-XIII: the half of the stated 13-I-0 by its horizontal mirror z = 0; one member (by exact computation, not Lean: 10413-1(12), 20 edges).",
 'goldberg9XIV_fillsSpace': "9-XIV: the half of the stated 13-I-0 by its vertical mirror x + y = 1/2; one member (by exact computation, not Lean: 513-2(10), 19 edges).",
 'goldberg9XV_fillsSpace': "9-XV: the half of the stated 13-I by its horizontal mirror z = 0; one member (by exact computation, not Lean: 10512-(14), 21 edges).",
 'goldberg9XVI_fillsSpace': "9-XVI: the half of the stated 13-I by its vertical mirror x + y = 1/2; one member (by exact computation, not Lean: 630-(14), 21 edges).",
 'goldberg9XVII_fillsSpace': "9-XVII: 8-XXVII (Part III's 7-XXIX with f = 1/4 cut by the regular hexagonal prism of inradius 1/2) joined with its mirror image in its base, equal heights; the member of height sqrt 6/2 (circumradius 1), given scaled by sqrt 2 with the prism axis along (1, 1, 1), and every image of it under the stretch by a > 0 along that axis (every height of the prism; f = 1/4 and equal heights of the two parts only).",
 'goldberg9XVIII_fillsSpace': "9-XVIII: 8-XXVII-0 (8-XXVII with f = 1/4 without its bottom prism) joined with its mirror image in its base, equal heights; the same position and scale, and every stretch by a > 0 along the axis (every height of the prism; f = 1/4 and equal heights of the two parts only).",
 'goldberg9XIX_fillsSpace': "9-XIX: the half of the ten-faced third of the truncated octahedron by the plane x + y = z, " + ONE + ".",
 'goldberg9XX_fillsSpace': "9-XX: the half of the eleven-faced half of 16-I by the plane y = -3z, " + ONE + ".",
 'goldberg9XXI_fillsSpace': "9-XXI: the join of the eighth pin (1/4) 0 (7-XXVII) with its mirror image, " + ONE + ".",
 'goldberg9XXI1_fillsSpace': "9-XXI-1: the join of the eighth pin (1/4) (1/2) (7-XXVII-1) with its mirror image, " + ONE + ".",
 'goldberg9XXII_fillsSpace': "9-XXII: the half of the eleven-faced union of four 7-XXVII by the plane 2x - z = 3, " + ONE + ".",
 'goldberg9XXII1_fillsSpace': "9-XXII-1: the half of the eleven-faced union of four 7-XXVII-1 by the plane x/2 - 3z = 5, " + ONE + ".",
 'goldberg9XXX_fillsSpace': "9-XXX: the half of the twelve-faced union of four 7-XXIX (f = 1/4, two of each hand) by the plane -x - 4y + 2z = 6 through its 2-fold axis; the member of height sqrt 6/2, given scaled by sqrt 2 with the prism axis along (1, 1, 1), and every stretch by a > 0 along that axis (every height of the prism; f = 1/4 only).",
 'goldberg9XXIII_fillsSpace': "9-XXIII (Koch 9/10-1): the convex hull of the exact corners of the Dirichlet region of the point (0, 0, 1/4) in its orbit under the cubic space group I4_132 (no. 214; cubic cell edge 1) (by exact computation, not Lean: 234-46, 17 edges)."+KOCH,
 'goldberg9XXIV_fillsSpace': "9-XXIV (Koch 9/8-1): the convex hull of the exact corners of the Dirichlet region of the point (1/12, 1/4, 5/12) in its orbit under I432 (no. 211) (by exact computation, not Lean: 36-224, 15 edges)."+KOCH,
 'goldberg9XXV_fillsSpace': "9-XXV (Koch 9/8-2): the convex hull of the exact corners of the Dirichlet region of the point (1/12, 1/6, 1/4) in its orbit under Fm-3c (no. 226, origin at a point of site symmetry 432) (by exact computation, not Lean: 36-305, 15 edges)."+KOCH,
 'goldberg9XXVI_fillsSpace': "9-XXVI (Koch 9/10-2): the convex hull of the exact corners of the Dirichlet region of the point (1/12, 1/3, 1/3) in its orbit under I-43m (no. 217) (by exact computation, not Lean: 72-127, 17 edges)."+KOCH,
 'goldberg9XXVII_fillsSpace': "9-XXVII (Koch 9/12-2): the convex hull of the exact corners of the Dirichlet region of the point (1/12, 1/12, 1/4) in its orbit under I-43m (no. 217) (by exact computation, not Lean: 1080-2(10), 19 edges)."+KOCH,
 'goldberg9XXVIII_fillsSpace': "9-XXVIII: the half of the stated 9-XXIII by the plane y = 0 through its 2-fold axis; one member (by exact computation, not Lean: 10152-2(10), 19 edges).",
 'goldberg9XXIX_fillsSpace': "9-XXIX: the half of the stated 9-XXIV by the plane 2x + y + 2z = 5/4 through its 2-fold axis; one member (by exact computation, not Lean: 10134-119, 18 edges).",
 'further_fillsSpace': "Three further space-fillers, not in Goldberg's table; they may occur in Koch's dissertation (1972), which we have not seen: the half of the stated 9-XXIII by the plane -2y + z = 1/4, the half of the stated 9-XXIV by the plane x - y + z = 1/4, and the convex hull of the exact corners of the Dirichlet region of the point (0, 0, 1/8) in its orbit under I2_13 (no. 199). By exact computation, not Lean: each has nine faces, with 11124-2(10) and 19 edges, 10053-119 and 18 edges, 153-127 and 17 edges.",
 'p5Table_length': "Section 5: the table as transcribed has forty-one rows.",
 'p5Table_rows': "Section 5: every row of the transcribed table has nine faces, face sides summing to twice the edges, vertices = edges - 7, vertex degrees summing to twice the edges.",
 'p5Table_bruckner': "Section 5: every row with a Brueckner number (five in the data) is simple with fourteen vertices.",
 'p5Table_formulas': "Section 5 (A), thirty or thirty-one formulas: the transcribed table has 31 different polyhedron formulas.",
 'p5Table_formulas_ne_thirty': "Section 5 (A), thirty or thirty-one formulas: the number is not 30, the number in Goldberg's text.",
 'p5_control_edges': "Section 5: negative control, a row with one edge more fails the edge sum.",
}
for s in short: assert s in NOTE, s
PAR13 = ['goldberg13I_fillsSpace', 'goldberg13I0_fillsSpace']
FILL = [s for s in short if s.endswith('_fillsSpace') and s != 'further_fillsSpace' and s not in PAR13]; FACT = [s for s in short if not s.endswith('_fillsSpace')]
assert len(FILL) == 39 and len(short) == 48
LIBX = ("Proved but not compared, in the separate library `GoldbergFurther` (modules P5KB to P5KF; not a default target and not imported by `Solution`; `lake build GoldbergFurther` builds it, one module at a time), five more nine-faced "
        "Dirichlet regions that are not in Goldberg's table and may occur in Koch's dissertation (1972), which we have not seen: "
        "`ennea252_38_fillsSpace` (Pn-3m, no. 224, origin at -43m, point (1/12, 1/3, 1/3); 252-38, 18 edges), `ennea1125_127_fillsSpace` (I432, point (1/24, 7/24, 5/12); 1125-127, 17 edges), "
        "`ennea36_143_fillsSpace` (I-43d, no. 220, point (0, 0, 1/8); 36-143, 15 edges), `ennea1026_135_fillsSpace` (I4_132, point (1/24, 5/24, 7/24); 1026-135, 16 edges), "
        "`ennea216_135_fillsSpace` (I4_132, point (1/12, 1/3, 1/3); 216-135, 16 edges).")
PARAM = ['goldberg9II_fillsSpace', 'goldberg9II0_fillsSpace', 'goldberg9III_fillsSpace', 'goldberg9X_fillsSpace', 'goldberg9X1_fillsSpace', 'goldberg9XII_fillsSpace', 'goldberg9XVII_fillsSpace', 'goldberg9XVIII_fillsSpace', 'goldberg9XXX_fillsSpace']
NOT = ("the other members of 13-I and 13-I-0 and so of 9-XIII to 9-XVI (the cell changes its shape with a and h, so the members are not linear images of one another); "
       "that the rebuilt 13-I and 13-I-0 are the solids of Goldberg's two top views (they are fixed only by those drawings: the identification rests on his rows "
       "F13 E32 1(10)20-1(20) and F13 E30 850-3(16), his face list for 13-I and his statement that each divides into two congruent parts in two ways; Sections 4.11 and 6 of the paper); the "
       "other members of the one-member families; 9-XVII, 9-XVIII and 9-XXX for pinwheel fractions other than 1/4, and 9-XVII and 9-XVIII with parts of different heights (these are not linear images of the stated member; the certificate used here takes rational numbers, one member at a time); "
       "the other points of the positions of 9-XXIV, 9-XXV, 9-XXVI and 9-XXVII and the other cutting planes of 9-XXVIII and 9-XXIX (the region changes its shape with the point, so the members are not linear images of one another; the paper gives the ranges from exact spot checks on grids); "
       "that the regions stated for 9-XXIII to 9-XXVII are the polyhedra of Koch's numbers 9/10-1, 9/8-1, 9/8-2, 9/10-2 and 9/12-2 (Koch's coordinates are not available to us: the identification rests on Goldberg's formulas, numbers of edges and stated symmetry, and on the formulas of the two halves); "
       "that each stated hull of 9-XXIII to 9-XXVII, 13-I and 13-I-0 is the Dirichlet region of its point (exact Python check, not Lean; the Lean theorems are about the hulls and use the motions of the group only); that each stated solid has nine faces (thirteen for 13-I and 13-I-0), "
       "and its edge count and face-vertex formula (exact Python checks, not Lean); that the hulls given for 9-XVII, 9-XVIII, "
       "9-XXI, 9-XXI-1 and behind 9-XXII, 9-XXII-1 and 9-XXX are the unions of the pieces of Parts III and IV named in their "
       "descriptions, and that the hulls cell13z and trap12V0 are 13-III-0 and 12-V-0 (exact Python checks, not Lean); that the table data p5Table is a faithful transcription of the printed rows (read from the page images); Brueckner's "
       "numbers themselves; whether Goldberg's list is complete (open); the identification of each rebuilt solid with Goldberg's "
       "drawing (Table 1 and Section 4 of the paper give the reading).")
def wrap_md(t):
    out, line = [], ''
    for w in t.split():
        if len(line) + len(w) + 1 > 118: out.append(line); line = w
        else: line = (line + ' ' + w).strip()
    out.append(line); return '\n'.join(out)
SHARED = ("The definitions block opens with the Parts I-II block (the definitions of DICTO's Part I and Part II entries as registered, word for word) and a namespace Octahedra taken from DICTO's Part IV entry: 87 definitions of that entry's namespace Octahedra, their terms word for word (some docstrings are worded differently), and axisMap, a definition from an earlier commit of that entry that no statement here uses. It gives the Part III parents used here, the capped prisms, the pinwheel pieces, the truncated octahedron and the hexagonal prism, by corner lists, not in the wording of the Part III entry. The block also holds definitions of those entries that no statement here uses (the pentahedra and hexahedra of Parts I and II and most octahedra of Part IV); their terms are carried unchanged. "
          "The library modules of Parts I to IV that the proofs use are carried in "
          "GoldbergRevisited/ (the lane imports of scripts/chain_all.py only order the build). One statement is shared with the Part IV "
          "entry: goldberg9III_fillsSpace is the instance n = (0, 3, -2), d = -L of its goldberg8IV_fillsSpace (every central plane of the hexagonal prism). The proofs of "
          "goldberg9I1_fillsSpace, goldberg9I2_fillsSpace, goldberg9I3_fillsSpace and goldberg9VI_fillsSpace are library lemmas of Parts III and IV "
          "(capPrism2_fillsSpace, capPrism4_fillsSpace, capPrism1_fillsSpace, cell16Quarter_fillsSpace), which are not compared theorems of those entries.")
SHARED_MD = SHARED
for w in ['goldberg9III_fillsSpace', 'goldberg8IV_fillsSpace', 'goldberg9I1_fillsSpace', 'goldberg9I2_fillsSpace', 'goldberg9I3_fillsSpace', 'goldberg9VI_fillsSpace',
          'capPrism2_fillsSpace', 'capPrism4_fillsSpace', 'capPrism1_fillsSpace', 'cell16Quarter_fillsSpace', 'GoldbergRevisited/', 'scripts/chain_all.py', 'Octahedra', 'axisMap']:
    assert w in SHARED_MD, w
    SHARED_MD = SHARED_MD.replace(w, '`' + w + '`')
SHARED_MD = wrap_md(SHARED_MD)
def wrap(t, ind):
    out, line = [], ''
    for w in t.split():
        if len(line) + len(w) + 1 > 70: out.append(line); line = w
        else: line = (line + ' ' + w).strip()
    out.append(line); return '\n'.join(ind + l for l in out)
I6 = ' ' * 6
def src(s):
    if s in FILL: return "Part V Theorem 1 (the space-filling part), " + NOTE[s].split(':')[0]
    if s in PAR13: return "Part V Section 4.11, " + NOTE[s].split(':')[0].split(' (')[0]
    if s == 'further_fillsSpace': return "Part V Section 7, Table 2 (the three rows marked compared)"
    if 'formulas' in s: return "Part V Section 5 (A), thirty or thirty-one formulas"
    return "Part V Section 5, the printed cells"
al = '\n'.join(f'''    - source: "{src(s)}"
      lean: "GoldbergRevisited.Enneahedra.{s}"
      module: "Challenge"
      status: "proved"
      note: "{NOTE[s].replace('"', "'")}"''' for s in short)
y = f'''# yaml-language-server: $schema=https://raw.githubusercontent.com/mathlib-initiative/formalization.yaml/main/schema/formalization.schema.json
# formalization.yaml v0.4
version: "v0.4"

project:
  name: "Goldberg's space-filling enneahedra: the solid rebuilt for each of the forty-one symbols of his 1982 table fills space, and the table's arithmetic"
  description: >-
{wrap("Michael Goldberg's table of the known convex space-filling enneahedra (1982) lists forty-one symbols, 9-I-1 to 9-XXX. "
      "All forty-one are rebuilt exactly in DICTO's Part V paper (five of them, 9-XXIII to 9-XXVII, are convex hulls of the exact corners of Dirichlet regions, matched to E. Koch's by Goldberg's rows; four, 9-XIII to 9-XVI, are halves of 13-I and 13-I-0, rebuilt from Goldberg's top views); for each of them the rebuilt solid is proved to fill Euclidean "
      "3-space in the strict sense of Parts I to IV: a compact convex body with non-empty interior, and countably many isometric "
      "copies cover space, have pairwise disjoint interiors and are locally finite. Nine theorems hold for every parameter value "
      "in their hypotheses (9-II, 9-II-0, 9-III, 9-X with 9-X-2, 9-X-1, 9-XII with 9-XII-0, each with one stated cutting plane; "
      "9-XVII, 9-XVIII, 9-XXX for every prism height at pinwheel fraction 1/4); the other thirty symbols are proved for one "
      "stated member each. The arithmetic of all forty-one printed rows, as transcribed, is decided by the kernel, with the count "
      "of different formulas (31, not 30 as the text says). " + SHARED + " This formalises the space-filling part of Theorem 1 of "
      "DICTO's Part V paper (paper #140, DOI 10.5281/zenodo.25718870) for the rebuilt solid of each of the forty-one symbols "
      "(thirty-nine theorems: 9-X-2 and 9-XII-0 are the members L = 0 of the statements for 9-X and 9-XII), the parents 13-I and "
      "13-I-0, its Section 5 table facts, and three further space-fillers of its Section 7 that are not in Goldberg's table. The "
      "other part of Theorem 1, that each rebuilt solid is a convex enneahedron with Goldberg's printed number of edges and "
      "face-vertex formula, and the identification of each rebuilt solid with Goldberg's symbol, are exact computations and "
      "readings of the paper and are not formalised.", '    ')}
  authors:
    - "DICTO"
  license: "Apache-2.0"
  responsible_maintainers:
    - "DICTO"

classification:
  arxiv: ["math.MG"]
  msc2020: ["52C22", "52B10"]

sources:
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part V: The Enneahedra (paper #140, version 2, 28 December 2026; Theorem 1, Sections 5 and 7)"
    authors:
      - "DICTO"
    id: "doi:10.5281/zenodo.25718870"
    type: "paper"
    location: "https://doi.org/10.5281/zenodo.25718870 (all versions: https://doi.org/10.5281/zenodo.25677903)"
    relationship: "formalizes"
    note: >-
{wrap("The space-filling part of Theorem 1 for the rebuilt solid of each of the forty-one symbols (thirty-nine theorems, with the parents 13-I and 13-I-0), the table facts of Section 5, and three of the further space-fillers of Section 7, as stated in the theorems below. " + LIBX + " Not formalised: " + NOT, I6)}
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
{wrap("Goldberg's table of the space-filling enneahedra and his constructions, from which he concludes that each piece fills space. They supply the pieces and, for the parts and joins, the route of the proofs; 9-XXIII to 9-XXVII he lists by Koch's numbers only, and 13-I and 13-I-0 he gives by two top views (1979). The printed edges and formulas are transcribed into the table data p5Table.", I6)}
    author_endorsement: "n/a"
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part III: The Heptahedra (paper #135)"
    authors:
      - "DICTO"
    id: "doi:10.5281/zenodo.25150971"
    type: "paper"
    location: "https://doi.org/10.5281/zenodo.25150971"
    relationship: "background"
    note: "Part III's solids are parents here: the arms of 9-I and the pinwheel pieces. Library modules of Parts I to IV are carried."
    license: "CC-BY-SA-4.0"
    author_endorsement: "participated"
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part IV: The Octahedra (paper #139)"
    authors:
      - "DICTO"
    id: "doi:10.5281/zenodo.25677902"
    type: "paper"
    location: "https://doi.org/10.5281/zenodo.25677902"
    relationship: "background"
    note: "Part IV's parents (the namespace Octahedra: the pencil cube, the honeycomb cells 12-II, 12-III and 12-V, 13-III, 16-I, the ten-of-diamonds, the hexagonal prism and its central halves) are cut here."
    license: "CC-BY-SA-4.0"
    author_endorsement: "participated"
  - title: "Convex polyhedral space-fillers of more than twelve faces"
    authors:
      - "M. Goldberg"
    id: "doi:10.1007/BF00183263"
    type: "paper"
    location: "Geom. Dedicata 8 (1979) 491-500"
    relationship: "background"
    note: "The two top views (Figs. 6 and 7) from which 13-I and 13-I-0 are rebuilt; that the rebuilt cells are his is not formalised."
    author_endorsement: "n/a"

related_formalizations:
  - id: "PALOMAR-2026-12-06-000062"
    relationship: "other"
    note: "DICTO's Part I entry (goldberg-revisited-lean). Shared: the definitions Space, IsConvexBody, IsTiling, FillsSpace and the other Part I definitions of the Parts I-II block, word for word. New here: the namespace GoldbergRevisited.Enneahedra and all 48 theorems; no theorem of that entry is restated."
  - id: "PALOMAR-2026-12-12-000015"
    relationship: "other"
    note: "DICTO's Part II entry (goldberg-revisited-part2-lean). Shared: the Parts I-II definitions block, word for word, and library modules. New here: the namespace Enneahedra and all 48 theorems; no theorem of that entry is restated."
  - id: "PALOMAR-2026-12-19-000331"
    relationship: "other"
    note: "DICTO's Part III entry (goldberg-revisited-part3-lean). Shared: library modules; its capped prisms (the arms 9-I-1 to 9-I-3), pinwheel pieces, truncated octahedron and hexagonal prism are parents here, given by the corner lists of the namespace Octahedra, not in the wording of that entry's definitions. That the three capped prisms fill space is proved by library lemmas of that entry (capPrism2_fillsSpace, capPrism4_fillsSpace, capPrism1_fillsSpace), which are not among its compared theorems. New here: the namespace Enneahedra and all 48 theorems (forty-two FillsSpace theorems and six table statements); no compared theorem of that entry is restated."

status:
  scope: >-
{wrap("Formalised: FillsSpace for the solid rebuilt for each of the forty-one symbols of Goldberg's 1982 table, in thirty-nine theorems (" + ', '.join(FILL) + "), for the parents 13-I and 13-I-0 (" + ', '.join(PAR13) + "), for three further space-fillers (further_fillsSpace), and the table facts (" + ', '.join(FACT) + "). Not formalised: " + NOT, '    ')}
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
        wall_time: "23 to 26 December 2026"
        spend_usd: "subscription-based"
        hardware: "local Linux workstation"
      prompting_notes: >-
{wrap("DICTO set the project, the strict definition of filling space and the order of the series, and gave the reading of Goldberg's top views of 13-I and 13-I-0 as interlocking layers; the agent followed Goldberg's constructions symbol by symbol, with milestone builds and negative controls.", " " * 8)}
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

- Theorem 1 (the space-filling part), nine theorems with free parameters (eleven symbols: 9-II, 9-II-0, 9-III, 9-X with 9-X-2, 9-X-1, 9-XII with 9-XII-0, 9-XVII, 9-XVIII, 9-XXX): the stated solid fills space for every parameter value in the hypotheses; the six halves each with one stated cutting plane; 9-XVII, 9-XVIII and 9-XXX for every prism height at pinwheel fraction 1/4 only :: construction :: {', '.join(PARAM)} :: quantified over every parameter value in the hypotheses
- Theorem 1 (the space-filling part), the other thirty symbols: the rebuilt solid fills space, one stated member each (with the line above: a rebuilt solid for each of the forty-one symbols, thirty-nine theorems) :: construction :: {', '.join(s for s in FILL if s not in PARAM)} :: the stated member is the rebuilt solid itself (Section 4 of the paper); that it is Goldberg's solid, with nine faces and his edges and formula, is not a Lean statement
- Section 4.11, the parents 13-I and 13-I-0, as rebuilt from Goldberg's top views, fill space :: construction :: {', '.join(PAR13)} :: the stated members themselves
- Section 7, three further space-fillers that are not in Goldberg's table (the three rows of Table 2 marked compared) :: construction :: further_fillsSpace :: the three stated solids themselves
- Section 5, the arithmetic of the forty-one printed rows as transcribed and the count of formulas :: structure :: {', '.join(FACT)} :: decided by the kernel over the whole transcribed table; the control fails as it must

{LIBX}

Not formalised (one list, the same in README and formalization.yaml): {NOT}
'''
open('CLAIMS.md', 'w').write(c)
lst = '\n'.join(f'- `{s}`: {NOTE[s]}' for s in short)
r = f'''# Goldberg's Space-Filling Enneahedra in Lean

A Lean 4 / Mathlib formalisation of **the space-filling part of Theorem 1 of DICTO's Part V paper**, *Goldberg's
Space-Fillers Revisited: Knowns and Unknowns. Part V: The Enneahedra* (paper #140, version 2, 28 December 2026,
DICTO DOI: 10.5281/zenodo.25718870; all versions: 10.5281/zenodo.25677903), for the solid rebuilt for each of the
forty-one symbols, and of the table facts of its Section 5. The other part of Theorem 1, that each rebuilt solid is a
convex enneahedron with Goldberg's printed number of edges and face-vertex formula, is exact computation in the paper
and is not formalised.

**Known, new, and the question answered.** Michael Goldberg tabulated the known convex space-filling enneahedra in *On
the space-filling enneahedra* (Geom. Dedicata 12 (1982) 297–306): forty-one symbols, 9-I-1 to 9-XXX, each a part of a
solid that fills space, a join of pieces of a tiling, or one of E. Koch's Dirichlet regions. New: a machine-checked proof that **the
solid rebuilt for each of the forty-one symbols fills space** (thirty-nine theorems; 9-X-2 and 9-XII-0 are the members L = 0 of
the statements for 9-X and 9-XII; nine theorems hold for every parameter value in their hypotheses, the other thirty symbols are
proved for one stated member each), under the strict definition of Parts I to IV (compact convex body with non-empty interior,
countably many isometric copies, cover, pairwise disjoint interiors, locally finite), and the kernel's check of the
arithmetic of every printed row as transcribed: the table has 31 different formulas, not the 30 the text says. Question answered:
does the solid rebuilt for each symbol of Goldberg's table fill space? Yes, as stated below. That a rebuilt solid is the solid
of Goldberg's symbol is the paper's reading and is not a Lean statement.

This entry extends DICTO's Part I to Part IV entries. The Part V definitions are in the namespace
`GoldbergRevisited.Enneahedra`.
{SHARED_MD}
The whole definitions block is one verbatim stretch of `GoldbergRevisited/Statement.lean`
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
and the region 153-127. {LIBX}
They are kept out of `Challenge.lean` to keep it inside the size limit and to keep the build of `Solution` short.

Not formalised: {NOT}

## Checking

`lake build` builds the library, `Challenge` and `Solution`; `python3 scripts/compare_statements.py Challenge.lean
Solution.lean .` checks that the statements and definitions agree word for word; `scripts/verify-comparator.sh` runs
the comparator. Axioms: only `propext`, `Classical.choice`, `Quot.sound`.

No independent human line-by-line audit of the Lean code has been made; the paper has not had human peer review.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

## Credits

Goldberg (1976, 1979, 1981, 1982) for the pieces and constructions. The polyhedra 9-XXIII to 9-XXVII are E. Koch's
(*Wirkungsbereichspolyeder und Wirkungsbereichsteilungen zu kubischen Gitterkomplexen*, Dissertation, Marburg 1972; E. Koch and
W. Fischer, Z. Kristallogr. 135 (1972) 73); here each is rebuilt as the convex hull of the exact corners of a Dirichlet region, and their identification with Koch's
numbers rests on Goldberg's formulas, numbers of edges and symmetry. Federico, Brückner and Grace as cited in the paper. Mathlib and the Lean FRO toolchain.

## Licence

Apache-2.0 (code). The paper is CC BY-SA 4.0.
'''
open('README.md', 'w').write(r)
print('written formalization.yaml, CLAIMS.md, README.md;', len(short), 'theorems')
