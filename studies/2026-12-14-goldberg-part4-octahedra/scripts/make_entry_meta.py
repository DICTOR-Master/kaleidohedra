"""Part IV (23 Dec 2026): write formalization.yaml, CLAIMS.md and README.md of goldberg-revisited-part4-lean from the theorem
list of make_entry.py (run make_entry.py first, in the entry directory). With Claude (Anthropic)."""
import re, json
T = json.load(open('comparator.json'))['theorem_names']
short = [t.split('.')[-1] for t in T]
def sym(n):
    m = re.match(r'goldberg(\d+)([IVX]+)(s|a|0|1|2|3|sym)?(\d?)_', n)
    return n
NOTE = {
 'goldberg8VIfam_image': '8-VI for every member: ridge heights e1, e2 > 0 and every invertible linear image of the cell, so every gabled parallelepiped and in particular every gabled rhombohedron. The proof follows the structure of the tiling (translates fill a grooved slab; half-turns about the middle lines of the strips stack the slabs) and lists no neighbours. The one member `goldberg8VI` of the face data is the member e1 = e2 = 1/3 in the 60-degree rhombohedron with edge vectors (0, 1, 1), (1, 0, 1), (1, 1, 0) (`gfGable_eq_image` in `GoldbergRevisited/P4GableFam.lean`).',
 'goldberg8VI0fam_image': '8-VI-0 for every member (ridge offsets 0 < p, q < 1, depth s > 0) and every invertible linear image.',
 'goldberg8VIIIfam_fillsSpace': '8-VIII for every cap ratio 0 < r < 1: half of the double bee-cell, in the triangular frame.',
 'goldberg8IXfam_image': '8-IX for every member of 12-II with unequal caps (slopes p1, q1, p2, q2 > 0), every image under x -> a x times a map of the (y, z)-plane.',
 'goldberg13IIIfam_image': '13-III for every layer height h > 1, every image under diag(a, a, c).',
 'goldberg8XIVfam_image': '8-XIV (a third of 13-III) for every layer height h > 1, every image under diag(a, a, c).',
 'goldberg8XXfam_image': '8-XX for every member of 12-V (plan 1 < c < 2, height L > 0), every image under diag(a, a, k).',
 'goldberg8XXIfam_image': '8-XXI for every pinwheel parameter 0 < f < 1/2 and heights H1, H2 > 0, every image under diag(a, a, k).',
 'goldberg8XXI1fam_image': '8-XXI-1 for every f, H1, H2 and inserted prism height d > 0, every image under diag(a, a, k).',
 'goldberg8I_fillsSpace': "8-I: the right prism over a hexagon of the first family (Reinhardt type 1), not centrally symmetric; one member.",
 'goldberg8II_fillsSpace': "8-II: the right prism over a hexagon of the second family only; one member.",
 'goldberg8III_fillsSpace': "8-III: the right prism over a hexagon of the third family (angles 120 degrees at B, D, F), in the triangular frame; one member.",
 'goldberg8I1_fillsSpace': "8-I-1 (Goldberg's Fig. 1): the segment of the column over the regular hexagon between the cutting planes P_0 and P_1; one member (t = 1, rise 2).",
 'goldberg8I2_fillsSpace': "8-I-2: the segment between P_0 and P_2; one member (t = 1, rise 4).",
 'goldberg8I1fam_fillsSpace': "8-I-1 for every rise 2c > 0 and every tilt ct with 0 <= t < 2 (the critical tilt); the tiling certificate is linear in t.",
 'goldberg8I2fam_fillsSpace': "8-I-2 for every rise 4c > 0 and every tilt ct with 0 <= t < 8/3.",
 'goldberg8XXII_fillsSpace': "8-XXII: the join of two 7-XXVIII pinwheel pieces of different heights; one member.",
 'goldberg8XXIII_fillsSpace': "8-XXIII: the join of two 7-XXIX pinwheel pieces of different heights; one member.",
 'goldberg8XXII1_fillsSpace': "8-XXII-1: 8-XXII with a prism over the quadrilateral inserted; one member.",
 'goldberg8XXIII1_fillsSpace': "8-XXIII-1: 8-XXIII with a prism over the quadrilateral inserted; one member.",
 'goldberg8IIs_fillsSpace': "8-II-s and 8-II-s-0: the halves of a symmetric member of 8-II by every plane through its 2-fold axis (normal (-a1 t, a0 t, r)), every t, r not both zero.",
 'goldberg8IIIs_fillsSpace': "8-III-s and 8-III-s-0: the halves of 8-III by every plane through its 2-fold axis.",
 'goldberg8IV_fillsSpace': "8-IV: every half by a central plane of every right or inclined prism over a centrally symmetric hexagon with a mirror line.",
 'goldberg8V_fillsSpace': "8-V: the square bipyramid stretched by every lam > 0 along its 3-fold axis.",
 'goldberg8XXIX_fillsSpace': "8-XXIX: every central half of every 8-V.",
 'goldberg8VI0_fillsSpace': "8-VI-0: the fused prisms, one member.",
 'goldberg8VI0_image': "8-VI-0: every image under an invertible linear map (the tiling is a lattice tiling by translations).",
 'goldberg8VII1_fillsSpace': "8-VII-1: every half of the capped cube through its axis.",
 'goldberg8VII2_fillsSpace': "8-VII-2: every half of the capped double cube through its axis.",
 'goldberg8VII3_fillsSpace': "8-VII-3: every half of the capped half-cube through its axis.",
 'goldberg8VIII_fillsSpace': "8-VIII: half of the double bee-cell by its mirror x = y, one member.",
 'goldberg8VIII_image': "8-VIII: every image under an invertible linear map commuting with the mirror x <-> y.",
 'goldberg8IX_fillsSpace': "8-IX: half of 12-II through four edges, every a, b, u, w > 0, L >= 0 (equal caps).",
 'goldberg8IXa_fillsSpace': "8-IX from 12-II with unequal caps, one member.",
 'goldberg8IXa_image': "8-IX with unequal caps: every image under a times a 2x2 map of the (y, z)-plane, a (ps - qr) != 0.",
 'goldberg13III_fillsSpace': "13-III (the parent of 8-XIV), one member in the triangular frame.",
 'goldberg13III_image': "13-III: every image under diag(a, a, c), a, c != 0.",
 'goldberg8XIV_fillsSpace': "8-XIV: a third of 13-III, one member.",
 'goldberg8XIV_image': "8-XIV: every image under diag(a, a, c).",
 'goldberg8XX_image': "8-XX: every image under diag(a, a, c).",
 'goldberg8XXI_image': "8-XXI: every image under diag(a, a, c).",
 'goldberg8XXI1_image': "8-XXI-1: every image under diag(a, a, c).",
 'goldberg8XXIV_fillsSpace': "8-XXIV: every slice 0 < h <= H of 7-XXVII, 0 <= f <= 1/2.",
 'goldberg8XXV_fillsSpace': "8-XXV: every slice of 7-XXVIII.",
 'goldberg8XXVI_fillsSpace': "8-XXVI: every slice of 7-XXIX.",
 'goldberg8XXVII0_fillsSpace': "8-XXVII-0: every hexagonal cut of 7-XXIX.",
 'goldberg8XXVIII_fillsSpace': "8-XXVIII: every half of the symmetric pentagonal prism of every height through its 2-fold axis.",
}
def note(n):
    if n in NOTE: return NOTE[n]
    if n.endswith('_faces'):
        k = n.replace('_faces', '').replace('goldberg', '')
        extra = ' for every stretch lam > 0' if k == '8V' else (' for every invertible linear image' if k == '8VI0_image' else '')
        k = k.replace('_image', '')
        m = re.match(r'(\d)([IVX]+)(\d?)', k)
        name = f'{m.group(1)}-{m.group(2)}' + (f'-{m.group(3)}' if m.group(3) == '1' else ('-0' if m.group(3) == '0' else ''))
        return f'{name}{extra}: corners, face planes and every incidence; eight faces, the number of edges (pairs of faces sharing two corners), Euler, and Goldberg\'s face-vertex formula.'
    s = n.replace('_fillsSpace', '').replace('goldberg', '')
    m = re.match(r'(\d)([IVX]+)(\d?)', s)
    name = f'{m.group(1)}-{m.group(2)}' + (f'-{m.group(3)}' if m.group(3) else '')
    return f'{name}, as rebuilt (one member: the construction has no free parameter in the paper).'
names = ', '.join(short)
NOT = ("the inclined prisms over the three hexagon families (as in Part III); the parameter families of 8-XXII, 8-XXIII and their -1 "
       "forms (one member each); 8-XXX and 8-XXXVI (not found; Section 6 of the paper); the faces of the pieces given as cuts of a parent "
       "(no lemma here for the corners of a convex hull cut by a plane); the Federico numbers (symmetry and spanning trees of the edge graph: "
       "exact Python checks, not Lean); whether Goldberg's list is complete (open); the identification of each rebuilt solid with "
       "Goldberg's drawing (Table 1 and Section 4 of the paper give the reading).")
y = f'''# yaml-language-server: $schema=https://raw.githubusercontent.com/mathlib-initiative/formalization.yaml/main/schema/formalization.schema.json
# formalization.yaml v0.4
version: "v0.4"

project:
  name: "Goldberg's space-filling octahedra: every rebuilt symbol of his 1981 table fills space"
  description: >-
    Michael Goldberg's table of the known convex space-filling octahedra
    (1981) lists fifty-one symbols, 8-I to 8-XXXVI with their variants.
    Forty-nine are rebuilt exactly; for each the rebuilt solid fills
    Euclidean 3-space in the strict sense of Parts I to III: it is a compact
    convex body with non-empty interior, and countably many isometric copies
    cover space, have pairwise disjoint interiors and are locally finite.
    Families are proved for every member where the construction has free
    parameters and the proof covers them; one member, with the linear images
    that keep the tiling, elsewhere. The prisms 8-I to 8-III are right prisms.
    The definitions and library of DICTO's Part I to Part III entries are
    carried over unchanged. This formalises Theorem 1 of DICTO's Part IV
    paper (draft, 23 December 2026), except 8-XXX and 8-XXXVI, which are
    open.
  authors:
    - "DICTO"
  license: "Apache-2.0"
  responsible_maintainers:
    - "DICTO"

classification:
  arxiv: ["math.MG"]
  msc2020: ["52C22", "52B10"]

sources:
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part IV: The Octahedra (draft, 23 December 2026; Theorem 1)"
    authors:
      - "DICTO"
    type: "paper"
    location: "draft, not yet published"
    relationship: "formalizes"
    note: >-
      Theorem 1 for the forty-nine rebuilt symbols, as stated in the
      theorems below. Not formalised: {NOT}
    license: "CC-BY-SA-4.0"
    author_endorsement: "participated"
  - title: "On the space-filling octahedra"
    authors:
      - "M. Goldberg"
    type: "paper"
    location: "Geom. Dedicata 10 (1981) 323-335"
    relationship: "formalizes"
    note: >-
      Goldberg's table of the space-filling octahedra and his constructions,
      from which he concludes that each piece fills space. They supply the
      pieces and the route of each proof. His Federico numbers, edge counts
      and face-vertex formulas are not formalised.
    author_endorsement: "n/a"
  - title: "On paving the plane"
    authors:
      - "R. B. Kershner"
    id: "doi:10.1080/00029890.1968.11971075"
    type: "paper"
    location: "Amer. Math. Monthly 75 (1968) 839-844"
    relationship: "background"
    note: "The three hexagon families of 8-I to 8-III (they go back to Reinhardt, 1918)."
    author_endorsement: "n/a"
  - title: "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part III: The Heptahedra (paper #135)"
    authors:
      - "DICTO"
    id: "doi:10.5281/zenodo.25306905"
    type: "paper"
    location: "https://doi.org/10.5281/zenodo.25306905"
    relationship: "background"
    note: "Part III and its library (with Parts I and II), used here unchanged; several parents of the octahedra are Part III pieces."
    license: "CC-BY-SA-4.0"
    author_endorsement: "participated"

related_formalizations:
  - id: "PALOMAR-2026-12-06-000062"
    relationship: "other"
    note: "DICTO's Part I entry (goldberg-revisited-lean): its definitions are carried in the same definitions block."

status:
  scope: >-
    Formalised: FillsSpace for every rebuilt symbol of Goldberg's 1981
    table, as stated ({names}; namespace GoldbergRevisited.Octahedra).
    Not formalised: {NOT}
  sorry_count: 0
  sorry_in_definitions: 0
  axioms: []

automation:
  methods:
    - method: "agent"
      models: ["Claude Opus (Anthropic)"]
      framework: "Claude Code (Opus)"
      tool_setup: >-
        A Claude Code agent wrote the Lean statements and proofs in a terminal
        session, compiling with Lake against Mathlib v4.35.0-rc2 on a Linux
        workstation; tiling certificates generated by Python scripts from
        the exact study data and checked in Lean; plain Mathlib tactics
        otherwise.
      cost:
        wall_time: "17-24 December 2026"
        spend_usd: "subscription-based"
        hardware: "local Linux workstation"
      prompting_notes: >-
        DICTO set the project, the strict definition of filling space and the
        aim of proving every family for every member; the agent followed
        Goldberg's constructions symbol by symbol, with milestone builds and
        negative controls.
  spend_usd: "subscription-based"
  notes: >-
    DICTO directed the work; the Lean statements and proofs were written by
    the agent. Every milestone was checked by a Lake build and by #print
    axioms (only propext, Classical.choice and Quot.sound). No independent
    human line-by-line audit of the Lean code has been made.

fidelity:
  divergences: >-
    (1) Each symbol is given by explicit corners (or cutting planes), as one
    realization of its family or as a parameterized family; different
    parameter values can give similar pieces. (2) One-member symbols are
    widened by the linear images that commute with the motions of their
    tilings (the _image theorems); other members of Goldberg's families are
    not covered. (3) 13-III, 8-III, 8-III-s and 8-XIV are given in the
    triangular frame (u, v, z) -> (u + v/2, sqrt 3/2 v, z). (4) FillsSpace
    allows any isometries, reflections included. (5) Some theorems hold on
    a larger set than the octahedral members (every cutting plane through
    an axis); the extra members are other convex solids. (6) 8-VI is stated
    for every invertible linear image of the gabled cell (every gabled
    parallelepiped), a larger family than the paper's gabled rhombohedra.

review:
  status: "self-assessed"
  reviewers:
    - "none"
  notes: >-
    The statement file was compared with the Part IV paper (Table 1). The
    paper has not had human peer review.

alignment:
  namespace: "GoldbergRevisited.Octahedra"
  statements:
'''
for n in short:
    y += f'''    - source: "Part IV Theorem 1, {note(n).split(':')[0].split(',')[0]}"
      lean: "GoldbergRevisited.Octahedra.{n}"
      module: "Challenge"
      status: "proved"
      note: "{note(n)}"
'''
y += '''
acknowledgements: >-
  Mathlib and the Lean FRO toolchain; the Palomar template. Mathematical
  credits as listed under sources and as cited in the paper: Goldberg
  (1974, 1978, 1979, 1981); Reinhardt; Kershner; Stein; Federico.
'''
open('formalization.yaml', 'w').write(y)
c = '''# Claims and the theorems that prove them

Each line: claim :: kind :: checked theorems :: why the theorems prove the claim itself and not only instances of it.
`FillsSpace P` (Part I's definition, unchanged): `P` is compact and convex with non-empty interior, and countably many
isometric copies cover space, have pairwise disjoint interiors and are locally finite.

'''
fam = [n for n in short if 'fam_' in n or any(k in n for k in ('8IV_', '8V_', '8XXIX', '8VII', '8IX_', '8XXIV', '8XXV_', '8XXVI_', '8XXVII0', '8XXVIII', '8IIs_', '8IIIs_'))]
img = [n for n in short if n.endswith('_image') and 'fam_' not in n]
one = [n for n in short if n not in fam and n not in img]
c += f'- Theorem 1, the symbols whose constructions have free parameters fill space for every member in the hypotheses :: construction :: {", ".join(fam)} :: each theorem is quantified over all parameters of its construction (8-II-s and 8-III-s over every plane through the 2-fold axis of the stated symmetric prism)\n'
c += f'- Theorem 1, every other rebuilt symbol fills space (one member each, as rebuilt) :: construction :: {", ".join(one)} :: the paper rebuilds these as single solids (Goldberg gives one shape, or the proof covers one member); the statement is the rebuilt solid itself\n'
c += f'- Section 4, the linear images that keep the tiling of a one-member symbol fill space :: construction :: {", ".join(img)} :: quantified over every invertible map of the stated form\n\n'
c += 'Not formalised (one list, the same in README and formalization.yaml): ' + NOT + '\n'
open('CLAIMS.md', 'w').write(c)
r = f'''# Goldberg's Space-Filling Octahedra in Lean

A Lean 4 / Mathlib formalisation of **Theorem 1 of DICTO's Part IV paper**, *Goldberg's Space-Fillers Revisited: Knowns
and Unknowns. Part IV: The Octahedra* (draft, 23 December 2026), for the forty-nine rebuilt symbols.

**Known, new, and the question answered.** Michael Goldberg tabulated the known convex space-filling octahedra in *On
the space-filling octahedra* (Geom. Dedicata 10 (1981) 323–335): fifty-one symbols, 8-I to 8-XXXVI with their variants,
each a prism over a plane-filling hexagon (Reinhardt, Kershner) or a slice, half, third, quarter or sixth of a solid that
fills space. New: a machine-checked proof that **every rebuilt symbol fills space**, under the strict definition of
Parts I to III (compact convex body with non-empty interior, countably many isometric copies, cover, pairwise disjoint
interiors, locally finite). Question answered: does every octahedron of Goldberg's table that can be rebuilt fill
space? Yes, for the forty-nine rebuilt symbols, as stated; 8-XXX and 8-XXXVI are open (not found).

This entry extends DICTO's Part I to Part III entries: their definitions and library are carried over unchanged; the
Part I and II definitions open the definitions block of `Challenge.lean`, the Part IV definitions follow in the
namespace `GoldbergRevisited.Octahedra` (copied word for word in `GoldbergRevisited/Statement4.lean`).

Author and maintainer: DICTO. The Lean code was written with an AI agent (Claude Code, Opus); see `formalization.yaml`,
section `automation`.

## The result

{len(short)} theorems in `Challenge.lean` (statements, `sorry`) and `Solution.lean` (proofs from the library):

''' + '\n'.join(f'- `{n}`: {note(n)}' for n in short) + f'''

Not formalised: {NOT}

## Checking

`lake build` builds the library, `Challenge` and `Solution`; `python3 scripts/compare_statements.py Challenge.lean
Solution.lean .` checks that the statements and definitions agree word for word; `scripts/verify-comparator.sh` runs
the comparator. Axioms: only `propext`, `Classical.choice`, `Quot.sound`.

The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the
paper has not had human peer review.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

## Credits

Goldberg (1974, 1978, 1979, 1981) for the pieces and constructions; Reinhardt and Kershner for the hexagon families;
Stein and Federico as cited in the paper. Mathlib and the Lean FRO toolchain.

## Licence

Apache-2.0 (code). The paper is CC BY-SA 4.0.
'''
open('README.md', 'w').write(r)
print('formalization.yaml, CLAIMS.md, README.md written;', len(short), 'theorems')
