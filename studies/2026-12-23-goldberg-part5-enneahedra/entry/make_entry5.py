"""Part V (23 Dec 2026): compose the Palomar-style entry files of goldberg-revisited-part5-lean: Challenge.lean (statements with
sorry), GoldbergRevisited/Statement5.lean (the Enneahedra definitions, copied word for word from Challenge.lean), Solution.lean
(proofs from the library) and comparator.json. The definitions block of Challenge.lean is the Part I-IV block of the Part IV repository at commit b2d10a0
(verbatim but for three docstrings: Statement.lean and Statement4.lean), then namespace Enneahedra. Corner lists and cones are copied verbatim from the library
modules that define them (P5VIII, P5IX, P5Cell13z, P5Trap12z, P5XIX, P5Join, P5Stretch, P5Tri17, P5Tri18, P5Tri30, P5K23b, P5K24b, P5K25g, P5K26b, P5K27j, P5KAf, P5C13b, P5C130b); the table rows from the study's table_check.py.
Usage (in the entry directory): python3 make_entry5.py <path of table_check.py>. With Claude (Anthropic)."""
import re, os, sys, json
LIB = 'GoldbergRevisited'
def src(f): return open(os.path.join(LIB, f)).read()
def lit(name, f):
    s = src(f); m = re.search(r'^def ' + re.escape(name) + r' : Set Space :=\s*(.*?)\n\n', s, re.S | re.M)
    assert m, (name, f); return ' '.join(m.group(1).split())
def hull_lit(name, f):
    s = src(f); m = re.search(r'^def ' + re.escape(name) + r' : Set Space := convexHull ℝ (\{.*?\})\s*$', s, re.S | re.M)
    assert m, (name, f); return ' '.join(m.group(1).split())
def def_rhs(name, f):
    m = re.search(r'^def ' + re.escape(name) + r' : Set Space := (.*)$', src(f), re.M); assert m, (name, f); return m.group(1).replace('{', '{{').replace('}', '}}') if False else m.group(1)
g = {}; tsrc = open(sys.argv[1]).read(); exec(tsrc[:tsrc.index('ok = True; bad = []')], g); T, digits = g['T'], g['digits']
import subprocess   # the Part IV Challenge.lean, from the Part IV commit this entry starts from
old = subprocess.run(['git', 'show', 'b2d10a0:Challenge.lean'], capture_output=True, text=True, check=True).stdout
i0 = old.index('namespace GoldbergRevisited'); i1 = old.index('-- END DEFINITIONS')
defs4 = old[i0:i1].rstrip()
assert defs4.endswith('end Octahedra')
# docstring corrections of the 29 Dec 2026 geometry recheck (texts only, no definition term changed): the Part IV block as
# carried here; the definitions themselves stay word for word
for _old, _new in (('(corners on the x- and y-axes as in 8-XXVII-0)', '(two corners on the y-axis and the midpoints of two sides on the x-axis, as in 8-XXVII-0)'),
                   ('`(0, 3/8), (-1/4, 5/8), (-11/8, 1/2), (-1, -3/8), (-3/8, -1/2)`', '`(0, 3/8), (-1/4, 5/8), (-9/8, 1/2), (-1, -3/8), (-1/8, -1/2)`'),
                   ('**8-V: the square bipyramid stretched along its 3-fold axis**', '**8-V: the square bipyramid stretched along `(1,1,1)`**')):
    assert defs4.count(_old) == 1, _old; defs4 = defs4.replace(_old, _new)
HDR = '''module

public import Mathlib

@[expose] public section

/-!
# Goldberg Revisited, Part V: Goldberg's space-filling enneahedra fill space (statements)

**What "fills space" means here** (as in Parts I to IV). `IsTiling P g` (for a family `g : ι → Space ≃ᵃⁱ[ℝ] Space` of
isometries of Euclidean 3-space) says: `P` is a convex body (compact, convex, with non-empty interior); the index type
is countable; the copies `g i '' P` cover space; they have pairwise disjoint interiors; and they are locally finite.
`FillsSpace P` says that some such family exists.

**The pieces.** M. Goldberg, "On the space-filling enneahedra", Geom. Dedicata 12 (1982) 297–306, the table of the known
convex space-filling enneahedra, 9-I to 9-XXX. Each piece is the convex hull of its corners, or the part of a parent solid
cut off by planes or half-planes through its centre, rebuilt from Goldberg's constructions and from the parents he defines in
his other papers (namespace `GoldbergRevisited.Enneahedra` below; the parents of Part IV are reused from the namespace
`GoldbergRevisited.Octahedra`). Stated for every parameter value in the hypotheses: 9-II and 9-II-0
(every stretch along `(1,1,1)`), 9-III, 9-X, 9-X-1 and 9-XII (every prism or cell, with one cutting plane each), and 9-XVII,
9-XVIII, 9-XXX as said below; one member elsewhere. The parents 13-III and 13-III-0 and their
thirds are given in the triangular frame `hexMap : (u, v, z) ↦ (u + v/2, √3/2 · v, z)`. The table facts are statements about
Goldberg's printed rows, given as data (`p5Table`). 9-XVII, 9-XVIII and the union behind 9-XXX are pieces of the equilateral
triangular prism; they are given as the member of height `√6/2` (circumradius 1), scaled by `√2` and placed with the axis of the
prism along `(1,1,1)`, where all corners are rational; the theorems are for the image of that member under every stretch
`Octahedra.stretch111 a`, `a > 0`, along the axis, that is for every height of the prism. 9-XXIII to
9-XXVII are convex hulls of the exact corners of the Dirichlet region of one point of an orbit of a cubic space group, one
member each, matched to E. Koch's regions (Dissertation, Marburg 1972) by Goldberg's rows. Where a definition below says "the
Dirichlet region", it is this hull; that the hull is the region, the match with Koch's numbers, the numbers of faces and edges,
and that the rebuilt 13-I and 13-I-0 are Goldberg's, are not Lean statements. 9-XIII to 9-XVI are the halves of Goldberg's 13-I and 13-I-0 (1979), rebuilt from
interlocking layers, one member each, given in the coordinates `(x, y, z/h)` where the corners are rational; `further_fillsSpace` is for three nine-faced solids that are not in Goldberg's table. The definitions block begins with the Parts I-II block and the namespace
`Octahedra` taken from the Part IV entry (the terms word for word; some docstrings are worded differently; `axisMap` is from an earlier commit of that entry), because the statements use `Space`, `FillsSpace` and the parents from them.
-/

'''
H = lambda n: '{z | inner ℝ (!₂[' + n + '] : Space) z ≤ 0}'
rows = ',\n  '.join(f'({E}, {digits(fs)}, {digits(vs)}, {"true" if br else "false"})' for sym, E, fs, vs, br in T)
syms = ', '.join(r[0] for r in T)
ENN = f'''namespace Enneahedra

open Set

/-- **9-I-1: the arm of the cluster of seven cubes** (Part III's `capPrism2`) -/
def goldberg9I1 : Set Space :=
  Octahedra.capPrism2

/-- **9-I-2: the arm of the thirteen-cube cluster** (Part III's `capPrism4`) -/
def goldberg9I2 : Set Space :=
  Octahedra.capPrism4

/-- **9-I-3: the arm of the cube with half a cube on each face** (Part III's `capPrism1`) -/
def goldberg9I3 : Set Space :=
  Octahedra.capPrism1

/-- **9-II: half of the pencil cube**, stretched by `lam` along `(1,1,1)`, by the plane `z = 0` -/
def goldberg9II (lam : ℝ) : Set Space :=
  Octahedra.stretch111 lam '' Octahedra.pencil ∩ {H('0, 0, -1')}

/-- **9-II-0: half of the pencil cube**, stretched by `lam` along `(1,1,1)`, by the plane `x + y = 2z` -/
def goldberg9II0 (lam : ℝ) : Set Space :=
  Octahedra.stretch111 lam '' Octahedra.pencil ∩ {H('1, 1, -2')}

/-- **9-III: half of the symmetric hexagonal prism** by the plane `3y - 2z = -L` through its centre -/
def goldberg9III (w b c L dx : ℝ) : Set Space :=
  Octahedra.goldberg8IV w b c L dx 0 3 (-2) (-L)

/-- **9-IV: a quarter of the truncated octahedron** (`y ≤ z`, `y + z ≤ 0`) -/
def goldberg9IV : Set Space :=
  Octahedra.truncOct ∩ {H('0, 1, -1')} ∩ {H('0, 1, 1')}

/-- **9-V: a quarter of the truncated octahedron** (`z ≥ 0`, `x ≤ 3y`) -/
def goldberg9V : Set Space :=
  Octahedra.truncOct ∩ {H('0, 0, -1')} ∩ {H('1, -3, 0')}

/-- **9-VI: a quarter of 16-I** (Part IV's nine-faced quarter) -/
def goldberg9VI : Set Space :=
  Octahedra.cell16Quarter

/-- **9-VII: half of the ten-of-diamonds** by the plane `x = 3y` through its axis -/
def goldberg9VII : Set Space :=
  Octahedra.tenOfDiamonds ∩ {H('1, -3, 0')}

/-- the 120-degree wedge about `(1,1,1)` between the half-planes towards `(2,-1,-1)` and `(-1,-1,2)` -/
def p5w8cone : Set Space :=
  {lit('p5w8cone', 'P5VIII.lean')}

/-- **9-VIII: a third of 16-I** -/
def goldberg9VIII : Set Space :=
  Octahedra.cell16 ∩ p5w8cone

/-- the 120-degree wedge about the 3-fold axis of 13-III in the frame (half-planes at 60 and 180 degrees) -/
def p9ixcone : Set Space :=
  {lit('p9ixcone', 'P5IX.lean')}

/-- **9-IX: a third of 13-III**, cut in the frame -/
def goldberg9IX : Set Space :=
  Octahedra.hexMap '' (Octahedra.cell13 ∩ p9ixcone)

/-- 13-III-0 in the triangular frame (layer height 1, one member) -/
def cell13z : Set Space := convexHull ℝ {lit('c13PtsZ', 'P5Cell13z.lean')}

/-- **9-IX-0: a third of 13-III-0**, cut in the frame -/
def goldberg9IX0 : Set Space :=
  Octahedra.hexMap '' (cell13z ∩ p9ixcone)

/-- **9-X (`L > 0`) and 9-X-2 (`L = 0`): half of 12-II, 12-II-0** by the plane `z = 0` -/
def goldberg9X (a b u w L : ℝ) : Set Space :=
  Octahedra.cell12 a b u w L ∩ {H('0, 0, -1')}

/-- **9-X-1: half of 12-II** by the plane `2y = 3z` through its axis `x` -/
def goldberg9X1 (a b u w L : ℝ) : Set Space :=
  Octahedra.cell12 a b u w L ∩ {H('0, 2, -3')}

/-- the trapezoidal honeycomb cell 12-V-0 (one member) -/
def trap12V0 : Set Space := convexHull ℝ {lit('trapPtsZ', 'P5Trap12z.lean')}

/-- **9-XI-0: half of 12-V-0** by the plane `z = 0` -/
def goldberg9XI0 : Set Space :=
  trap12V0 ∩ {H('0, 0, 1')}

/-- **9-XI-1: half of 12-V** by the plane `z = 0` -/
def goldberg9XI1 : Set Space :=
  Octahedra.trap12V ∩ {H('0, 0, 1')}

/-- **9-XI-2: half of 12-V** by the plane `4x = 3z` through its 2-fold axis `y` -/
def goldberg9XI2 : Set Space :=
  Octahedra.trap12V ∩ {H('4, 0, -3')}

/-- the planar map `(x, y, z) ↦ (p x - p y, q x + q y, z)` (square to rhombus) -/
def planarMap (p q : ℝ) : Space → Space := fun z => !₂[p * z 0 + -p * z 1, q * z 0 + q * z 1, z 2]

/-- **9-XII (`L > 0`) and 9-XII-0 (`L = 0`): half of the rhombic honeycomb cell 12-III, 12-III-0** by the plane `y = 0` through
its axis and two opposite corners of the rhombus -/
def goldberg9XII (u L p q : ℝ) : Set Space :=
  planarMap p q '' Octahedra.cell12 1 1 u u L ∩ {H('0, 1, 0')}

/-- **9-XVII: two 8-XXVII fused at their bases** (one member, equal heights: Part III's 7-XXIX with `f = 1/4` cut by the regular
hexagonal prism, joined with its mirror image in its base; height `√6/2`, scaled by `√2`, prism axis along `(1,1,1)`) -/
def goldberg9XVII : Set Space := convexHull ℝ {hull_lit('goldberg9XVII', 'P5Tri17.lean')}

/-- **9-XVIII: two 8-XXVII-0 fused at their bases** (one member, equal heights: 8-XXVII without its bottom prism, joined with its
mirror image in its base; scaled by `√2`, prism axis along `(1,1,1)`) -/
def goldberg9XVIII : Set Space := convexHull ℝ {hull_lit('goldberg9XVIII', 'P5Tri18.lean')}

/-- the 120-degree wedge about `(1,1,1)` between the half-planes towards `(1,0,-1)` and `(0,-1,1)` -/
def p19cone : Set Space :=
  {lit('p19cone', 'P5XIX.lean')}

/-- **9-XIX: a sixth of the truncated octahedron**, the half of its ten-faced third by the plane `x + y = z` -/
def goldberg9XIX : Set Space :=
  Octahedra.truncOct ∩ p19cone ∩ {H('1, 1, -1')}

/-- **9-XX: half of the eleven-faced half of 16-I** by the plane `y = -3z` -/
def goldberg9XX : Set Space :=
  Octahedra.cell16Half ∩ {H('0, 1, 3')}

/-- **9-XXI: Part III's pinwheel eighth 7-XXVII joined with its mirror image** (one member) -/
def goldberg9XXI : Set Space := convexHull ℝ {hull_lit('goldberg9XXI', 'P5Join.lean')}

/-- **9-XXI-1: Part III's pinwheel eighth 7-XXVII-1 joined with its mirror image** (one member) -/
def goldberg9XXI1 : Set Space := convexHull ℝ {hull_lit('goldberg9XXI1', 'P5Join.lean')}

/-- the union of four eighths `pin (1/4) 0` (two of each hand: the eighth, its mirror image in `x = 1`, the mirror images of both in
the base plane `z = -1`; eleven faces, 74-74) -/
def union9XXII : Set Space := convexHull ℝ {hull_lit('p5union0', 'P5Join.lean')}

/-- **9-XXII: half of the eleven-faced union of four 7-XXVII** by the plane `2x - z = 3` through its 2-fold axis -/
def goldberg9XXII : Set Space :=
  union9XXII ∩ {{z | inner ℝ (!₂[2, 0, -1] : Space) z ≤ 3}}

/-- the union of four eighths `pin (1/4) (1/2)` (two of each hand; eleven faces, 10(10)0-4(10)) -/
def union9XXII1 : Set Space := convexHull ℝ {hull_lit('p5union1', 'P5Join.lean')}

/-- **9-XXII-1: half of the eleven-faced union of four 7-XXVII-1** by the plane `x/2 - 3z = 5` through its 2-fold axis -/
def goldberg9XXII1 : Set Space :=
  union9XXII1 ∩ {{z | inner ℝ (!₂[1/2, 0, -3] : Space) z ≤ 5}}

/-- the union of four sixths `pin3 (1/4) 0` of the equilateral triangular prism (7-XXIX, two of each hand: the sixth, its mirror
image in a side, the mirror images of both in the base plane; twelve faces, 66-92; height `√6/2`, scaled by `√2`, prism axis along
`(1,1,1)`) -/
def union9XXX : Set Space := convexHull ℝ {hull_lit('union9XXX', 'P5Tri30.lean')}

/-- **9-XXX: half of the twelve-faced union of four 7-XXIX** by the plane `-x - 4y + 2z = 6` through its 2-fold axis -/
def goldberg9XXX : Set Space :=
  union9XXX ∩ {{z | inner ℝ (!₂[-1, -4, 2] : Space) z ≤ 6}}

/-- **9-XXIII** (Koch 9/10-1): the Dirichlet region of the point `(0, 0, 1/4)` in its orbit under the cubic space group I4_132 (no. 214; cell edge 1) -/
def goldberg9XXIII : Set Space := convexHull ℝ {hull_lit('goldberg9XXIII', 'P5K23b.lean')}

/-- **9-XXIV** (Koch 9/8-1): the Dirichlet region of the point `(1/12, 1/4, 5/12)` in its orbit under I432 (no. 211) -/
def goldberg9XXIV : Set Space := convexHull ℝ {hull_lit('goldberg9XXIV', 'P5K24b.lean')}

/-- **9-XXV** (Koch 9/8-2): the Dirichlet region of the point `(1/12, 1/6, 1/4)` in its orbit under Fm-3c (no. 226, origin at a point 432) -/
def goldberg9XXV : Set Space := convexHull ℝ {hull_lit('goldberg9XXV', 'P5K25g.lean')}

/-- **9-XXVI** (Koch 9/10-2): the Dirichlet region of the point `(1/12, 1/3, 1/3)` in its orbit under I-43m (no. 217) -/
def goldberg9XXVI : Set Space := convexHull ℝ {hull_lit('goldberg9XXVI', 'P5K26b.lean')}

/-- **9-XXVII** (Koch 9/12-2): the Dirichlet region of the point `(1/12, 1/12, 1/4)` in its orbit under I-43m (no. 217) -/
def goldberg9XXVII : Set Space := convexHull ℝ {hull_lit('goldberg9XXVII', 'P5K27j.lean')}

/-- **9-XXVIII**: the half of 9-XXIII by the plane `y = 0` through its 2-fold axis -/
def goldberg9XXVIII : Set Space := {def_rhs('goldberg9XXVIII', 'P5K23b.lean')}

/-- **9-XXIX**: the half of 9-XXIV by the plane `2x + y + 2z = 5/4` through its 2-fold axis -/
def goldberg9XXIX : Set Space := {def_rhs('goldberg9XXIX', 'P5K24b.lean')}

/-- **13-I** (Goldberg 1979, Fig. 6), rebuilt from interlocking layers: the Dirichlet region of `(1/6, 1/3, 0)` in the orbit of the p4g points
`(a, 1/2 - a)`, `(a - 1/2, a)`, `(-a, a - 1/2)`, `(1/2 - a, -a)` (`a = 1/6`), the second and fourth raised by one layer of height `h`,
`h^2 = 1/20`; in the coordinates `(x, y, z/h)` (rational corners; the same numbers of faces, edges and corners) -/
def goldberg13I : Set Space := convexHull ℝ {hull_lit('goldberg13I', 'P5C13b.lean')}

/-- **13-I-0** (Goldberg 1979, Fig. 7), rebuilt in the same way with `a = 1/8`, `h^2 = 1/4`; coordinates `(x, y, z/h)` -/
def goldberg13I0 : Set Space := convexHull ℝ {hull_lit('goldberg13I0', 'P5C130b.lean')}

/-- **9-XIII**: the half of 13-I-0 by the horizontal mirror `z = 0` -/
def goldberg9XIII : Set Space := {def_rhs('goldberg9XIII', 'P5C130b.lean')}

/-- **9-XIV**: the half of 13-I-0 by the vertical mirror `x + y = 1/2` -/
def goldberg9XIV : Set Space := {def_rhs('goldberg9XIV', 'P5C130b.lean')}

/-- **9-XV**: the half of 13-I by the horizontal mirror `z = 0` -/
def goldberg9XV : Set Space := {def_rhs('goldberg9XV', 'P5C13b.lean')}

/-- **9-XVI**: the half of 13-I by the vertical mirror `x + y = 1/2` -/
def goldberg9XVI : Set Space := {def_rhs('goldberg9XVI', 'P5C13b.lean')}

/-- not in Goldberg's table (11124-2(10), 19 edges): the half of 9-XXIII by the plane `-2y + z = 1/4` through its 2-fold axis -/
def ennea11124_2_10 : Set Space := {def_rhs('ennea11124_2_10', 'P5K23b.lean')}
/-- not in Goldberg's table (10053-119, 18 edges): the half of 9-XXIV by the plane `x - y + z = 1/4` through its 2-fold axis -/
def ennea10053_119 : Set Space := {def_rhs('ennea10053_119', 'P5K24b.lean')}
/-- not in Goldberg's table (153-127, 17 edges): the Dirichlet region of the point `(0, 0, 1/8)` in its orbit under I2_13 (no. 199) -/
def ennea153_127 : Set Space := convexHull ℝ {hull_lit('ennea153_127', 'P5KAf.lean')}

/-- `Σ (k + 3) c_k`: the number of sides (or of edge ends) from counts listed triangles (degree 3) first -/
def p5wsum (l : List ℕ) : ℕ := ((List.range l.length).zip l).foldr (fun p s => (p.1 + 3) * p.2 + s) 0

/-- **Goldberg's table (1982), as printed**: edges, face counts (triangles first), vertex counts (degree 3 first), and
whether a Brückner number is printed; rows in the order {syms} -/
def p5Table : List (ℕ × List ℕ × List ℕ × Bool) := [
  {rows}]

end Enneahedra
'''
THMS = [
 ('goldberg9I1_fillsSpace', '', 'FillsSpace goldberg9I1', 'exact _root_.GoldbergRevisited.goldberg9I1_fillsSpace'),
 ('goldberg9I2_fillsSpace', '', 'FillsSpace goldberg9I2', 'exact _root_.GoldbergRevisited.goldberg9I2_fillsSpace'),
 ('goldberg9I3_fillsSpace', '', 'FillsSpace goldberg9I3', 'exact _root_.GoldbergRevisited.goldberg9I3_fillsSpace'),
 ('goldberg9II_fillsSpace', ' (lam : ℝ) (hl : 0 < lam)', 'FillsSpace (goldberg9II lam)',
  'have h := _root_.GoldbergRevisited.goldberg9II_fillsSpace lam hl\n  rw [_root_.GoldbergRevisited.goldberg9II, pcMap_image] at h\n  exact h'),
 ('goldberg9II0_fillsSpace', ' (lam : ℝ) (hl : 0 < lam)', 'FillsSpace (goldberg9II0 lam)',
  'have h := _root_.GoldbergRevisited.goldberg9II0_fillsSpace lam hl\n  rw [_root_.GoldbergRevisited.goldberg9II0, pcMap_image] at h\n  exact h'),
 ('goldberg9III_fillsSpace', ' {w b c L dx : ℝ} (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L)', 'FillsSpace (goldberg9III w b c L dx)',
  'exact _root_.GoldbergRevisited.goldberg9III_fillsSpace hw hb hc hL'),
 ('goldberg9IV_fillsSpace', '', 'FillsSpace goldberg9IV', 'exact _root_.GoldbergRevisited.goldberg9IV_fillsSpace'),
 ('goldberg9V_fillsSpace', '', 'FillsSpace goldberg9V', 'exact _root_.GoldbergRevisited.goldberg9V_fillsSpace'),
 ('goldberg9VI_fillsSpace', '', 'FillsSpace goldberg9VI', 'exact _root_.GoldbergRevisited.goldberg9VI_fillsSpace'),
 ('goldberg9VII_fillsSpace', '', 'FillsSpace goldberg9VII', 'exact _root_.GoldbergRevisited.goldberg9VII_fillsSpace'),
 ('goldberg9VIII_fillsSpace', '', 'FillsSpace goldberg9VIII', 'exact _root_.GoldbergRevisited.goldberg9VIII_fillsSpace'),
 ('goldberg9IX_fillsSpace', '', 'FillsSpace goldberg9IX',
  'have h := _root_.GoldbergRevisited.goldberg9IX_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg9IX, hexF_image] at h\n  exact h'),
 ('goldberg9IX0_fillsSpace', '', 'FillsSpace goldberg9IX0',
  'have h := _root_.GoldbergRevisited.goldberg9IX0_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg9IX0, hexF_image] at h\n  exact h'),
 ('goldberg9X_fillsSpace', ' {a b u w L : ℝ} (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L)', 'FillsSpace (goldberg9X a b u w L)',
  'exact _root_.GoldbergRevisited.goldberg9X_fillsSpace ha hb hu hw hL'),
 ('goldberg9X1_fillsSpace', ' {a b u w L : ℝ} (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L)', 'FillsSpace (goldberg9X1 a b u w L)',
  'exact _root_.GoldbergRevisited.goldberg9X1_fillsSpace ha hb hu hw hL'),
 ('goldberg9XI0_fillsSpace', '', 'FillsSpace goldberg9XI0', 'exact _root_.GoldbergRevisited.goldberg9XI0_fillsSpace'),
 ('goldberg9XI1_fillsSpace', '', 'FillsSpace goldberg9XI1', 'exact _root_.GoldbergRevisited.goldberg9XI1_fillsSpace'),
 ('goldberg9XI2_fillsSpace', '', 'FillsSpace goldberg9XI2', 'exact _root_.GoldbergRevisited.goldberg9XI2_fillsSpace'),
 ('goldberg9XII_fillsSpace', ' {u L p q : ℝ} (hu : 0 < u) (hL : 0 ≤ L) (hp : p ≠ 0) (hq : q ≠ 0)', 'FillsSpace (goldberg9XII u L p q)',
  'have hpq : p * q - (-p) * q ≠ 0 := by\n    rw [show p * q - (-p) * q = 2 * (p * q) by ring]; exact mul_ne_zero two_ne_zero (mul_ne_zero hp hq)\n'
  '  have h := _root_.GoldbergRevisited.goldberg9XII_fillsSpace hu hL hpq\n  rw [_root_.GoldbergRevisited.goldberg9XII, _root_.GoldbergRevisited.rhomb12, p5E_image] at h\n  exact h'),
 ('goldberg13I_fillsSpace', '', 'FillsSpace goldberg13I', 'exact _root_.GoldbergRevisited.goldberg13I_fillsSpace'),
 ('goldberg13I0_fillsSpace', '', 'FillsSpace goldberg13I0', 'exact _root_.GoldbergRevisited.goldberg13I0_fillsSpace'),
 ('goldberg9XIII_fillsSpace', '', 'FillsSpace goldberg9XIII', 'exact _root_.GoldbergRevisited.goldberg9XIII_fillsSpace'),
 ('goldberg9XIV_fillsSpace', '', 'FillsSpace goldberg9XIV', 'exact _root_.GoldbergRevisited.goldberg9XIV_fillsSpace'),
 ('goldberg9XV_fillsSpace', '', 'FillsSpace goldberg9XV', 'exact _root_.GoldbergRevisited.goldberg9XV_fillsSpace'),
 ('goldberg9XVI_fillsSpace', '', 'FillsSpace goldberg9XVI', 'exact _root_.GoldbergRevisited.goldberg9XVI_fillsSpace'),
 ('goldberg9XVII_fillsSpace', ' {a : ℝ} (ha : 0 < a)', "FillsSpace (Octahedra.stretch111 a '' goldberg9XVII)", 'exact _root_.GoldbergRevisited.goldberg9XVII_stretch_fillsSpace ha'),
 ('goldberg9XVIII_fillsSpace', ' {a : ℝ} (ha : 0 < a)', "FillsSpace (Octahedra.stretch111 a '' goldberg9XVIII)", 'exact _root_.GoldbergRevisited.goldberg9XVIII_stretch_fillsSpace ha'),
 ('goldberg9XIX_fillsSpace', '', 'FillsSpace goldberg9XIX', 'exact _root_.GoldbergRevisited.goldberg9XIX_fillsSpace'),
 ('goldberg9XX_fillsSpace', '', 'FillsSpace goldberg9XX', 'exact _root_.GoldbergRevisited.goldberg9XX_fillsSpace'),
 ('goldberg9XXI_fillsSpace', '', 'FillsSpace goldberg9XXI', 'exact _root_.GoldbergRevisited.goldberg9XXI_fillsSpace'),
 ('goldberg9XXI1_fillsSpace', '', 'FillsSpace goldberg9XXI1', 'exact _root_.GoldbergRevisited.goldberg9XXI1_fillsSpace'),
 ('goldberg9XXII_fillsSpace', '', 'FillsSpace goldberg9XXII', 'exact _root_.GoldbergRevisited.goldberg9XXII_fillsSpace'),
 ('goldberg9XXII1_fillsSpace', '', 'FillsSpace goldberg9XXII1', 'exact _root_.GoldbergRevisited.goldberg9XXII1_fillsSpace'),
 ('goldberg9XXX_fillsSpace', ' {a : ℝ} (ha : 0 < a)', "FillsSpace (Octahedra.stretch111 a '' goldberg9XXX)", 'exact _root_.GoldbergRevisited.goldberg9XXX_stretch_fillsSpace ha'),
 ('goldberg9XXIII_fillsSpace', '', 'FillsSpace goldberg9XXIII', 'exact _root_.GoldbergRevisited.goldberg9XXIII_fillsSpace'),
 ('goldberg9XXIV_fillsSpace', '', 'FillsSpace goldberg9XXIV', 'exact _root_.GoldbergRevisited.goldberg9XXIV_fillsSpace'),
 ('goldberg9XXV_fillsSpace', '', 'FillsSpace goldberg9XXV', 'exact _root_.GoldbergRevisited.goldberg9XXV_fillsSpace'),
 ('goldberg9XXVI_fillsSpace', '', 'FillsSpace goldberg9XXVI', 'exact _root_.GoldbergRevisited.goldberg9XXVI_fillsSpace'),
 ('goldberg9XXVII_fillsSpace', '', 'FillsSpace goldberg9XXVII', 'exact _root_.GoldbergRevisited.goldberg9XXVII_fillsSpace'),
 ('goldberg9XXVIII_fillsSpace', '', 'FillsSpace goldberg9XXVIII', 'exact _root_.GoldbergRevisited.goldberg9XXVIII_fillsSpace'),
 ('goldberg9XXIX_fillsSpace', '', 'FillsSpace goldberg9XXIX', 'exact _root_.GoldbergRevisited.goldberg9XXIX_fillsSpace'),
 ('further_fillsSpace', '', 'FillsSpace ennea11124_2_10 ∧ FillsSpace ennea10053_119 ∧ FillsSpace ennea153_127',
  'exact ⟨_root_.GoldbergRevisited.ennea11124_2_10_fillsSpace, _root_.GoldbergRevisited.ennea10053_119_fillsSpace, _root_.GoldbergRevisited.ennea153_127_fillsSpace⟩'),
 ('p5Table_length', '', 'p5Table.length = 41', 'decide +kernel'),
 ('p5Table_rows', '', '∀ r ∈ p5Table, r.2.1.sum = 9 ∧ p5wsum r.2.1 = 2 * r.1 ∧ r.2.2.1.sum + 7 = r.1 ∧ p5wsum r.2.2.1 = 2 * r.1', 'decide +kernel'),
 ('p5Table_bruckner', '', '∀ r ∈ p5Table, r.2.2.2 = true → r.2.2.1 = [14]', 'decide +kernel'),
 ('p5Table_formulas', '', '(p5Table.map fun r => (r.2.1, r.2.2.1)).dedup.length = 31', 'decide +kernel'),
 ('p5Table_formulas_ne_thirty', '', '(p5Table.map fun r => (r.2.1, r.2.2.1)).dedup.length ≠ 30', 'decide +kernel'),
 ('p5_control_edges', '', 'p5wsum [0, 3, 6] ≠ 2 * 22', 'decide +kernel'),
]
DOC = {'goldberg9XII_fillsSpace': 'every rhombic member', 'p5Table_formulas': "31 distinct polyhedron formulas (Goldberg's Section 5 says 30)",
       'p5_control_edges': 'control: the row of 9-IV with one edge more fails the edge count'}
def thm(n, b, c, pf): return f'theorem {n}{b} : {c} := by\n  {pf}\n'
ch = HDR + defs4 + '\n\n' + ENN + '\n-- END DEFINITIONS\n\nnamespace Enneahedra\n\nopen Set\n\n' + '\n'.join(thm(n, b, c, 'sorry') for n, b, c, _ in THMS) + '\nend Enneahedra\n\nend GoldbergRevisited\n'
open('Challenge.lean', 'w').write(ch)
st5 = '''module

public import GoldbergRevisited.Statement
public import GoldbergRevisited.Statement4

@[expose] public section

/-!
# Goldberg Revisited, Part V: the definitions of the statements (copied from Challenge.lean)

The namespace `GoldbergRevisited.Enneahedra` of `Challenge.lean`, copied word for word, in the same order. The definitions that
precede it in `Challenge.lean` are those of `GoldbergRevisited/Statement.lean` and `GoldbergRevisited/Statement4.lean`, word for
word. The definitions here contain no proofs and no pattern matches.
-/

namespace GoldbergRevisited

''' + ENN + '\nend GoldbergRevisited\n'
open(os.path.join(LIB, 'Statement5.lean'), 'w').write(st5)
sol = '''module

public import Mathlib
public import GoldbergRevisited.Statement5
public import GoldbergRevisited.P4Entry
public import GoldbergRevisited.P5Entry

@[expose] public section

/-!
# Goldberg Revisited, Part V: Goldberg's space-filling enneahedra fill space (proofs)

Each theorem of `Challenge.lean`, stated word for word, proved from the library (`GoldbergRevisited/P5*.lean`, on the Part III
and Part IV parents). The frame `hexF`, the stretch `pcMap` and the map `p5E` of the library are the functions `hexMap`,
`stretch111` and `planarMap` of the statements (`P4Entry.lean`, `P5Entry.lean`). The table facts are decided by the kernel.
-/

namespace GoldbergRevisited

open Set

namespace Enneahedra

''' + '\n'.join(thm(n, b, c, pf) for n, b, c, pf in THMS) + '\nend Enneahedra\n\nend GoldbergRevisited\n'
open('Solution.lean', 'w').write(sol)
cj = json.load(open('comparator.json')); cj['theorem_names'] = ['GoldbergRevisited.Enneahedra.' + n for n, _, _, _ in THMS]
json.dump(cj, open('comparator.json', 'w'), indent=2); open('comparator.json', 'a').write('\n')
print('Challenge.lean', ch.count('\n'), 'lines', len(ch.encode()), 'bytes;', len(THMS), 'theorems')

# ---- the definitions module (23 Dec 2026, after the comparator check): the comparator matches the auxiliary proof constants
# (`X._proof_k`, made by Lean for numerals such as `Nat.AtLeastTwo` facts) by name, and Lean reuses such constants only within
# one module. So the Octahedra and Enneahedra definitions go into GoldbergRevisited/Statement.lean itself, right after the
# Parts I-II block and in the order of Challenge.lean: the whole definitions block of Challenge.lean is then one verbatim
# stretch of Statement.lean, and every auxiliary constant gets the same name on both sides. Statement4.lean and
# Statement5.lean keep only the import, so that the library modules that import them build unchanged.
stmt0 = subprocess.run(['git', 'show', 'b2d10a0:GoldbergRevisited/Statement.lean'], capture_output=True, text=True, check=True).stdout
k = stmt0.index('namespace Heptahedra'); head = stmt0[:k].rstrip(); tail = stmt0[k:]
oblock = defs4[defs4.index('namespace Octahedra'):]
eblock = ENN[ENN.index('namespace Enneahedra'):].rstrip()
assert re.search(r':= by|\bmatch\b|\bfun\s*\|', oblock + eblock) is None, 'a definition contains a proof or a match'
newstmt = head + '\n\n' + oblock + '\n\n' + eblock + '\n\n' + tail
i0 = newstmt.index('namespace GoldbergRevisited')
cb = ch[ch.index('namespace GoldbergRevisited'):ch.index('-- END DEFINITIONS')].rstrip()
assert newstmt[i0:newstmt.index('namespace Heptahedra')].rstrip() == cb, 'Statement.lean stretch is not the Challenge block'
open(os.path.join(LIB, 'Statement.lean'), 'w').write(newstmt)
for nm, part in (('Statement4.lean', 'IV (namespace Octahedra)'), ('Statement5.lean', 'V (namespace Enneahedra)')):
    open(os.path.join(LIB, nm), 'w').write(f'''module

public import GoldbergRevisited.Statement

@[expose] public section

/-!
# Goldberg Revisited, Part {part}: the definitions of the statements

They are in `GoldbergRevisited/Statement.lean`, right after the Parts I-II block and in the order of `Challenge.lean`, so that
the definitions block of `Challenge.lean` is one verbatim stretch of that module and Lean's auxiliary proof constants get the
same names on both sides (the comparator matches them by name). This module only re-exports it.
-/
''')
print('Statement.lean: Octahedra and Enneahedra blocks placed after the Parts I-II block; Statement4/5 re-export it')
