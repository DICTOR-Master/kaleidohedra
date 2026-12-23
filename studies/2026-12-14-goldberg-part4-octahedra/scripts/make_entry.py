"""Part IV (23 Dec 2026): compose the Palomar entry files Challenge.lean, GoldbergRevisited/Statement4.lean and Solution.lean of
goldberg-revisited-part4-lean from the library sources (corner lists copied verbatim from the modules that define them).
The definitions block of Challenge.lean is: the Part I-II block of GoldbergRevisited/Statement.lean (verbatim; the library defines
those definitions there, first in its module, so auxiliary names agree), then namespace Octahedra with self-contained copies of the
Part IV pieces. The Octahedra block is written into Statement.lean right after the Parts I-II block, so the whole definitions
block of Challenge.lean is one verbatim stretch of that module (auxiliary proof constants are matched by name); Statement4.lean
only re-exports it.
Usage (in the entry directory): python3 make_entry.py. With Claude (Anthropic)."""
import re, os
LIB = 'GoldbergRevisited'
def src(f): return open(os.path.join(LIB, f)).read()
def lit(name, f):
    s = src(f) + (src(f[:-5] + 'a.lean') if os.path.exists(os.path.join(LIB, f[:-5] + 'a.lean')) else '')  # split halves
    m = re.search(r'^def ' + re.escape(name) + r' : Set Space :=\s*(\{.*?\})\s*$', s, re.S | re.M)
    assert m, (name, f); return ' '.join(m.group(1).split())
def body(name, f):
    s = src(f); m = re.search(r'^(?:noncomputable )?def ' + re.escape(name) + r'\b[^\n]*:=\s*(.*?)(?=\n\n|\ntheorem|\n/-)', s, re.S | re.M)
    assert m, (name, f); return ' '.join(m.group(1).split())
stmt = src('Statement.lean')
# The Octahedra block lives in Statement.lean right after the Parts I-II block (Part V's fix): Challenge's definitions block is then
# one verbatim stretch of that module, so auxiliary proof constants get the same names on both sides. Rerunning replaces it.
_cut = stmt.index('namespace Octahedra') if 'namespace Octahedra' in stmt else stmt.index('namespace Heptahedra')
partI = stmt[stmt.index('namespace GoldbergRevisited'):_cut].rstrip() + '\n'

D = []   # Octahedra definitions, in order
def d(text): D.append(text.strip())
# the member e1 = e2 = 1/3 of gableFam in the 60-degree rhombohedron with edge vectors (0,1,1), (1,0,1), (1,1,0) (kept for the face data)
d('''/-- Goldberg's gabled rhombohedron (one member) -/
def gable : Set Space := convexHull ℝ {!₂[0, 0, 0], !₂[0, 1, 1], !₂[(1/6), (-1/3), (1/2)], !₂[(1/6), (2/3), (3/2)], !₂[1, 0, 1], !₂[1, 1, 0], !₂[1, 1, 2], !₂[1, 2, 1], !₂[(4/3), (11/6), (1/2)], !₂[2, 1, 1], !₂[2, 2, 2], !₂[(7/3), (11/6), (3/2)]}''')
d(f'''/-- Goldberg's fused triangular prisms (one member) -/
def fused : Set Space := convexHull ℝ {lit('fusedPts', 'P4Fused.lean')}''')
d(f'''/-- Goldberg's double bee-cell (the trapezo-rhombic dodecahedron, one member) -/
def doubleBee : Set Space := convexHull ℝ {lit('beePts', 'P4Bee.lean')}''')
d(f'''/-- Goldberg's rectangular honeycomb cell 12-II with unequal caps (one member) -/
def cell12a : Set Space := convexHull ℝ {lit('c12aPts', 'P4Cell12Asym.lean')}''')
d(f'''/-- Goldberg's trapezoidal honeycomb cell 12-V (one member) -/
def trap12V : Set Space := convexHull ℝ {lit('trapPts', 'P4Trap12V.lean')}''')
d(f'''/-- the join of 8-XXI (one member) -/
def join21 : Set Space := convexHull ℝ {lit('jnPts', 'P4Join21.lean')}''')
d(f'''/-- the join of 8-XXI-1 (one member) -/
def join21i : Set Space := convexHull ℝ {lit('jniPts', 'P4Join21i.lean')}''')
d(f'''/-- Goldberg's ten-of-diamonds -/
def tenOfDiamonds : Set Space := convexHull ℝ {lit('todPts', 'P4Tod.lean')}''')
d('''def todLow : Set Space := tenOfDiamonds ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 1 / 2}''')
d(f'''/-- the pencil cube -/
def pencil : Set Space := {body('pencil', 'P4Pencil.lean')}''')
d('''def pencilHalf : Set Space := pencil ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}''')
d(f'''/-- the truncated octahedron -/
def truncOct : Set Space := convexHull ℝ {lit('toPts', 'Hepta7XXII.lean')}''')
for c in ('p4XVIIIcone', 'p4XIXcone', 'p4XXVIIcone', 'p4XXXIcone'):
    d(f'def {c} : Set Space :=\n  {body(c, "P4TruncOct.lean")}')
d(f'''/-- Goldberg's sixteen-faced 16-I -/
def cell16 : Set Space := convexHull ℝ {lit('cell16Pts', 'P4Cell16.lean')}''')
d('''def cell16Half : Set Space := cell16 ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}''')
d(f'def q16cone : Set Space :=\n  {body("q16cone", "P4Cell16Twelfths.lean")}')
d('''def cell16Quarter : Set Space := cell16 ∩ q16cone''')
for c in ('wXXXIIcone', 'wXXXVIcone'):
    d(f'def {c} : Set Space :=\n  {body(c, "P4Cell16Twelfths.lean")}')
for k in ('1', '2', '4'):
    d(f'def capPrism{k} : Set Space := convexHull ℝ {lit("capPrism" + k + "Pts", "Hepta7XXXIV.lean")}')
d(f'''def bipyramid : Set Space :=\n  {body('bipyramid', 'P4Bipyramid.lean')}''')
d(f'''/-- the cell 12-II (and the rhombic dodecahedron, the square honeycomb cell): half-widths `a`, `b`, caps `u`, `w`, half-height `L` -/
def cell12 (a b u w L : ℝ) : Set Space :=
  convexHull ℝ {' '.join(re.search(r"def c12Pts : Set Space :=\s*(\{.*?\})", src('P4Cell12.lean'), re.S).group(1).split())}''')
d(f'''/-- the prism over the centrally symmetric hexagon with a mirror line (Part III) -/
def hexQ (w b c L dx : ℝ) : Set Space :=
  convexHull ℝ {' '.join(re.search(r"def hexPts : Set Space :=\s*(\{.*?\})", src('HeptaHex.lean'), re.S).group(1).split())}''')
def pts(name, f):
    return ' '.join(re.search(r"def " + name + r" \(H : ℝ\) : Set Space :=\s*(\{.*?\})", src(f), re.S).group(1).split()).replace('sq3', 'Real.sqrt 3')
d(f'''/-- Part III's pinwheel pieces of height `H` (7-XXVII, 7-XXVIII, 7-XXIX), without the prism below (`g = 0`) -/
def pinH (f H : ℝ) : Set Space := convexHull ℝ {pts('pinHPts', 'Hepta7XXVII.lean').replace('-H - g', '-H - 0')}''')
d(f'''def pin6H (f H : ℝ) : Set Space := convexHull ℝ {pts('pin6HPts', 'Hepta7XXVIII.lean').replace('-H - g', '-H - 0')}''')
d(f'''def pin3H (f H : ℝ) : Set Space := convexHull ℝ {pts('pin3HPts', 'Hepta7XXIX.lean').replace('-H - g', '-H - 0')}''')
d('''def zslab (h : ℝ) : Set Space := {z | -h ≤ z 2 ∧ z 2 ≤ h}''')
d('''/-- the regular hexagonal prism of inradius `1/2` and height `2h` (corners on the x- and y-axes as in 8-XXVII-0) -/
def hexT (h : ℝ) : Set Space :=
  (fun z : Space => !₂[-(Real.sqrt 3 / 3) * z 1, Real.sqrt 3 / 3 * z 0, z 2]) ''
    ({z | 0 * z 0 + 1 * z 1 + 0 * z 2 ≤ Real.sqrt 3 / 2} ∩ {z | 0 * z 0 + -1 * z 1 + 0 * z 2 ≤ Real.sqrt 3 / 2} ∩
      {z | Real.sqrt 3 * z 0 + 1 * z 1 + 0 * z 2 ≤ Real.sqrt 3} ∩ {z | -Real.sqrt 3 * z 0 + -1 * z 1 + 0 * z 2 ≤ Real.sqrt 3} ∩
      {z | -Real.sqrt 3 * z 0 + 1 * z 1 + 0 * z 2 ≤ Real.sqrt 3} ∩ {z | Real.sqrt 3 * z 0 + -1 * z 1 + 0 * z 2 ≤ Real.sqrt 3} ∩
      {z | 0 * z 0 + 0 * z 1 + 1 * z 2 ≤ h} ∩ {z | 0 * z 0 + 0 * z 1 + -1 * z 2 ≤ h})''')
d('''/-- Part III's prism over the type-2 pentagon `(0, 3/8), (-1/4, 5/8), (-11/8, 1/2), (-1, -3/8), (-3/8, -1/2)` of height `H` -/
def pent7II (H : ℝ) : Set Space :=
  convexHull ℝ ((fun p : ℝ × ℝ => !₂[p.1, p.2, 0]) '' {(0, 3 / 8), (-1 / 4, 5 / 8), (-1 / 4 - 1 / 2 * (2 + -1 / 4), 5 / 8 + 1 / 2 * (3 / 8 - 5 / 8)), (-1, -(3 / 8)), (-1 / 4 - 1 / 2 * (2 + -1 / 4) + 1, -(5 / 8 + 1 / 2 * (3 / 8 - 5 / 8)))} ∪
    (fun p : ℝ × ℝ => !₂[p.1, p.2, H]) '' {(0, 3 / 8), (-1 / 4, 5 / 8), (-1 / 4 - 1 / 2 * (2 + -1 / 4), 5 / 8 + 1 / 2 * (3 / 8 - 5 / 8)), (-1, -(3 / 8)), (-1 / 4 - 1 / 2 * (2 + -1 / 4) + 1, -(5 / 8 + 1 / 2 * (3 / 8 - 5 / 8)))})''')
d('''/-- the stretch by `lam` along `x = y = z` -/
noncomputable def stretch111 (lam : ℝ) : Space → Space :=
  fun z => !₂[(2 + lam) / 3 * z 0 + (lam - 1) / 3 * (z 1 + z 2), (2 + lam) / 3 * z 1 + (lam - 1) / 3 * (z 0 + z 2),
    (2 + lam) / 3 * z 2 + (lam - 1) / 3 * (z 0 + z 1)]''')
d('''/-- the triangular frame `(u, v, z) ↦ (u + v/2, √3/2 · v, z)` -/
noncomputable def hexMap : Space → Space := fun z => !₂[z 0 + z 1 / 2, Real.sqrt 3 / 2 * z 1, z 2]''')
d(f'''/-- Goldberg's thirteen-faced 13-III in the triangular frame (one member) -/
def cell13 : Set Space := convexHull ℝ {lit('c13Pts', 'P4Cell13.lean')}''')
d(f'def t13cone : Set Space :=\n  {body("t13cone", "P4Cell13Third.lean")}')
hp = src('P4HexPrisms.lean')
for k in ('p8I', 'p8II', 'p8IIs', 'p8III'):
    d(f'def {k}Prism : Set Space := convexHull ℝ {lit(k + "Pts", "P4HexPrisms.lean")}')
for k, fm in (('p8I1', 'P4CJ8I'), ('p8I2', 'P4CJ8I'), ('p8XXII', 'P4CJ8XXII'), ('p8XXIII', 'P4CJ8XXIII'), ('p8XXIIi', 'P4CJ8XXIIi'), ('p8XXIIIi', 'P4CJ8XXIIIi')):
    d(f'def {k}Prism : Set Space := convexHull ℝ {lit(k + "Pts", fm + ".lean")}')
d('''/-- **face data**: `P` is the convex hull of `nv` distinct corners `V i`; the `nf` planes `⟪(N j).1, z⟫ = (N j).2` have every corner
on the side `≤`; `I i j` says exactly which corners lie on which plane; each plane carries three corners that are not on a line (a
face), each corner lies on at least three planes (a vertex), and distinct planes carry distinct corner sets. An edge is a pair of
planes sharing two corners: there are `ne`, and `nv - ne + nf = 2`. `fs` lists `(k, number of faces with k corners)` and `vs`
lists `(k, number of corners on k faces)`, each complete; read from the largest `k` down, these are Goldberg's face-vertex formula. -/
def FaceData (P : Set Space) (nv nf ne : ℕ) (fs vs : List (ℕ × ℕ)) : Prop :=
  ∃ (V : Fin nv → Space) (N : Fin nf → Space × ℝ) (I : Fin nv → Fin nf → Bool),
    P = convexHull ℝ (Set.range V) ∧ Function.Injective V ∧
    (∀ i j, inner ℝ (N j).1 (V i) ≤ (N j).2) ∧
    (∀ i j, inner ℝ (N j).1 (V i) = (N j).2 ↔ I i j = true) ∧
    (∀ j, (N j).1 ≠ 0) ∧
    (∀ j, ∃ a b c, I a j = true ∧ I b j = true ∧ I c j = true ∧ LinearIndependent ℝ ![V b - V a, V c - V a]) ∧
    (∀ i, 3 ≤ (Finset.univ.filter fun j => I i j = true).card) ∧
    (∀ j k, j ≠ k → ∃ i, I i j ≠ I i k) ∧
    (Finset.univ.filter fun p : Fin nf × Fin nf =>
      p.1 < p.2 ∧ 2 ≤ (Finset.univ.filter fun i => I i p.1 = true ∧ I i p.2 = true).card).card = ne ∧
    nv + nf = ne + 2 ∧
    (∀ q ∈ fs, (Finset.univ.filter fun j => (Finset.univ.filter fun i => I i j = true).card = q.1).card = q.2) ∧
    (∀ q ∈ vs, (Finset.univ.filter fun i => (Finset.univ.filter fun j => I i j = true).card = q.1).card = q.2) ∧
    (fs.map Prod.snd).sum = nf ∧ (vs.map Prod.snd).sum = nv''')
d('''/-- `diag(a, a, c)` -/
def diagMap (a c : ℝ) : Space → Space := fun z => !₂[a * z 0, a * z 1, c * z 2]''')
d('''/-- `x ↦ a x` times the map `[[p, q], [r, s]]` of the `(y, z)`-plane -/
def yzMap (a p q r s : ℝ) : Space → Space := fun z => !₂[a * z 0, p * z 1 + q * z 2, r * z 1 + s * z 2]''')
d('''/-- the mirror `x ↔ y` -/
def swapXY : Space → Space := fun z => !₂[z 1, z 0, z 2]''')
# Part IV item 5: every member of the one-parameter constructions (pfam.py certificates); parameters as in the library modules
def famlit(name, f):
    m = re.search(r'^def ' + re.escape(name) + r' (\([^:]*: ℝ\) )+: Set Space :=\s*(\{.*?\})\s*$', src(f), re.S | re.M)
    assert m, (name, f); return ' '.join(m.group(2).split())
d(f"""/-- 8-VI-0 for every member: the two-strip piece with ridge offsets `p`, `q` and lower depth `s` -/
def fusedFam (p q s : ℝ) : Set Space := convexHull ℝ {famlit('fusfPts', 'P4FusedFam.lean')}""")
# 8-VI for every member (P4GableFam.lean: structural proof, no neighbour list)
d("""/-- 8-VI for every member, in coordinates of the lattice of the cell: the unit cube with a gable of ridge height `e1` on top (ridge along the second axis) and a gable of ridge height `e2` below (ridge along the first axis) -/
def gableFam (e1 e2 : ℝ) : Set Space := convexHull ℝ {!₂[0, 0, 0], !₂[1, 0, 0], !₂[0, 1, 0], !₂[1, 1, 0], !₂[0, 0, 1], !₂[1, 0, 1], !₂[0, 1, 1], !₂[1, 1, 1], !₂[1 / 2, 0, 1 + e1], !₂[1 / 2, 1, 1 + e1], !₂[0, 1 / 2, -e2], !₂[1, 1 / 2, -e2]}""")
d(f"""/-- the double bee-cell with cap ratio `r` in the triangular frame (`hexMap` places it in space) -/
def beeFam (r : ℝ) : Set Space := convexHull ℝ {famlit('beefPts', 'P4BeeFam.lean')}""")
d("""def beeHalf : Set Space := {z | 0 ≤ inner ℝ (!₂[0, (-1), 0] : Space) z}""")
d(f"""/-- 12-II over `[-1, 1]²` with bottom slopes `p1`, `q1` and top slopes `p2`, `q2` (vertical edges of length 1) -/
def cell12aFam (p1 q1 p2 q2 : ℝ) : Set Space := convexHull ℝ {famlit('c12fPts', 'P4Cell12aFam.lean')}""")
d(f"""/-- 12-V over the trapezoid `(±c, 1), (±(2 - c), -1)`, top and bottom of slope 1, vertical edges of length `L` -/
def trap12VFam (c L : ℝ) : Set Space := convexHull ℝ {famlit('trfPts', 'P4Trap12VFam.lean')}""")
d(f"""/-- 8-XXI: Part III's 7-XXVII piece (pinwheel parameter `f`, height `2 H1`) joined to the mirrored piece of height `2 H2` -/
def join21Fam (f H1 H2 : ℝ) : Set Space := convexHull ℝ {famlit('jnfPts', 'P4Join21Fam.lean')}""")
d(f"""/-- 8-XXI-1: the same with a prism of height `d` over the quad between -/
def join21iFam (f H1 H2 d : ℝ) : Set Space := convexHull ℝ {famlit('jnifPts', 'P4Join21iFam.lean')}""")
d(f"""/-- 13-III with layer height `h` in the triangular frame (`hexMap` places it in space) -/
def cell13Fam (h : ℝ) : Set Space := convexHull ℝ {famlit('c13fPts', 'P4Cell13Fam.lean')}""")
# the pieces
m3 = re.search(r'def goldberg8IIs \(t r : ℝ\) : Set Space := p8IIsPrism ∩ (\{z \| .*?\})\n', hp).group(1)
m4 = re.search(r'hexF \'\' \(p8IIIPrism ∩ (\{z \| .*?\})\)\n', hp).group(1)
P = [
 ('goldberg8I', '', 'p8IPrism', "8-I (one member): the right prism over a hexagon of the first family, not centrally symmetric"),
 ('goldberg8II', '', 'p8IIPrism', "8-II (one member): the right prism over a hexagon of the second family only"),
 ('goldberg8III', '', "hexMap '' p8IIIPrism", "8-III (one member): the right prism over a symmetric hexagon of the third family"),
 ('goldberg8I1', '', "hexMap '' p8I1Prism", "8-I-1 (one member): the segment of the column over the regular hexagon between planes P_0 and P_1 of Goldberg's Fig. 1"),
 ('goldberg8I2', '', "hexMap '' p8I2Prism", "8-I-2 (one member): the segment between P_0 and P_2"),
 ('goldberg8I1fam', ' (c t : ℝ)', ' '.join(re.search(r"def goldberg8I1fam \(c t : ℝ\) : Set Space := (convexHull ℝ \{.*?\})\n", src('P4ColFamily.lean'), re.S).group(1).split()),
  "8-I-1 for every rise 2c and tilt ct: the column over the regular hexagon of unit circumradius between z = c t u_0 . (x, y) and z = 2 c + c t u_1 . (x, y), u_k turning by 60 degrees"),
 ('goldberg8I2fam', ' (c t : ℝ)', ' '.join(re.search(r"def goldberg8I2fam \(c t : ℝ\) : Set Space := (convexHull ℝ \{.*?\})\n", src('P4ColFamily.lean'), re.S).group(1).split()),
  "8-I-2 for every rise 4c and tilt ct: the segment between z = c t u_0 . (x, y) and z = 4 c + c t u_2 . (x, y)"),
 ('goldberg8XXII', '', "hexMap '' p8XXIIPrism", "8-XXII (one member): the join of two 7-XXVIII pieces of different heights"),
 ('goldberg8XXIII', '', "hexMap '' p8XXIIIPrism", "8-XXIII (one member): the join of two 7-XXIX pieces of different heights"),
 ('goldberg8XXII1', '', "hexMap '' p8XXIIiPrism", "8-XXII-1 (one member): 8-XXII with a prism over the quadrilateral inserted"),
 ('goldberg8XXIII1', '', "hexMap '' p8XXIIIiPrism", "8-XXIII-1 (one member): 8-XXIII with a prism over the quadrilateral inserted"),
 ('goldberg8IIs', ' (t r : ℝ)', f'p8IIsPrism ∩ {m3}', "8-II-s and 8-II-s-0: halves of a symmetric member of 8-II by planes through its 2-fold axis"),
 ('goldberg8IIIs', ' (t r : ℝ)', f"hexMap '' (p8IIIPrism ∩ {m4})", "8-III-s and 8-III-s-0: halves of 8-III by planes through its 2-fold axis"),
 ('goldberg8IV', ' (w b c L dx n₀ n₁ n₂ d : ℝ)', 'hexQ w b c L dx ∩ {z | inner ℝ (!₂[n₀, n₁, n₂] : Space) z ≤ d}', "8-IV: central halves of the prism over a centrally symmetric hexagon with a mirror line"),
 ('goldberg8V', ' (lam : ℝ)', "stretch111 lam '' bipyramid", "8-V: the square bipyramid stretched along its 3-fold axis"),
 ('goldberg8XXIX', ' (lam : ℝ) (n : Space)', 'goldberg8V lam ∩ {z | inner ℝ n z ≤ 0}', "8-XXIX: central halves of 8-V"),
 ('goldberg8VI', '', 'gable', "8-VI: the gabled rhombohedron (one member, for the face data; every member: `gableFam`)"),
 ('goldberg8VI0', '', 'fused', "8-VI-0: the fused prisms"),
 ('goldberg8VII1', ' (a b : ℝ)', 'capPrism2 ∩ {z | inner ℝ (!₂[a, b, 0] : Space) z ≤ 0}', "8-VII-1: halves of the capped cube through its axis"),
 ('goldberg8VII2', ' (a b : ℝ)', 'capPrism4 ∩ {z | inner ℝ (!₂[a, b, 0] : Space) z ≤ 0}', "8-VII-2: halves of the capped double cube"),
 ('goldberg8VII3', ' (a b : ℝ)', 'capPrism1 ∩ {z | inner ℝ (!₂[a, b, 0] : Space) z ≤ 0}', "8-VII-3: halves of the capped half-cube"),
 ('goldberg8VIII', '', 'doubleBee ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0}', "8-VIII: half of the double bee-cell by its mirror"),
 ('goldberg8IX', ' (a b u w L : ℝ)', 'cell12 a b u w L ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}', "8-IX: half of 12-II through four edges"),
 ('goldberg8IXa', '', 'cell12a ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}', "8-IX from 12-II with unequal caps"),
 ('goldberg8X', '', 'todLow ∩ {z | inner ℝ (!₂[1, 1 / 2, 0] : Space) z ≤ 0}', "8-X: a quarter of the ten-of-diamonds"),
 ('goldberg8XI', '', 'todLow ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0}', "8-XI: a quarter of the ten-of-diamonds"),
 ('goldberg8XII', '', 'pencilHalf ∩ {z | inner ℝ (!₂[0, 1, 0] : Space) z ≤ 0}', "8-XII: a quarter of the pencil cube"),
 ('goldberg8XIII', '', 'cell12 (Real.sqrt 2) (Real.sqrt 2) 1 1 0 ∩ {z | inner ℝ (!₂[0, 0, -1] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[2, -1, 0] : Space) z ≤ 0}', "8-XIII: a quarter of the rhombic dodecahedron"),
 ('goldberg13III', '', "hexMap '' cell13", "13-III (one member)"),
 ('goldberg8XIV', '', "hexMap '' (cell13 ∩ t13cone)", "8-XIV: a third of 13-III"),
 ('goldberg8XV', '', '(cell12 1 1 (1 / 2) (1 / 2) (1 / 2) ∩ {z | inner ℝ (!₂[-1, -1, 2] : Space) z ≤ 0}) ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0}', "8-XV: a quarter of the square honeycomb cell"),
 ('goldberg8XVI', '', '(cell12 1 1 (1 / 2) (1 / 2) (1 / 2) ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0}) ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0}', "8-XVI"),
 ('goldberg8XVII', '', '(cell12 1 1 (1 / 2) (1 / 2) (1 / 2) ∩ {z | inner ℝ (!₂[3, 0, -4] : Space) z ≤ 0}) ∩ {z | inner ℝ (!₂[0, 1, 0] : Space) z ≤ 0}', "8-XVII"),
 ('goldberg8XVIII', '', 'truncOct ∩ p4XVIIIcone', "8-XVIII: a sixth of the truncated octahedron"),
 ('goldberg8XIX', '', 'truncOct ∩ p4XIXcone', "8-XIX"),
 ('goldberg8XX', '', 'trap12V ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}', "8-XX: half of 12-V by its mirror"),
 ('goldberg8XXI', '', 'join21', "8-XXI (one member)"),
 ('goldberg8XXI1', '', 'join21i', "8-XXI-1 (one member)"),
 ('goldberg8XXIV', ' (f H h : ℝ)', 'pinH f H ∩ zslab h', "8-XXIV: slices of 7-XXVII"),
 ('goldberg8XXV', ' (f H h : ℝ)', 'pin6H f H ∩ zslab h', "8-XXV: slices of 7-XXVIII"),
 ('goldberg8XXVI', ' (f H h : ℝ)', 'pin3H f H ∩ zslab h', "8-XXVI: slices of 7-XXIX"),
 ('goldberg8XXVII', '', 'truncOct ∩ p4XXVIIcone', "8-XXVII"),
 ('goldberg8XXVII0', ' (f H h : ℝ)', 'pin3H f H ∩ hexT h', "8-XXVII-0: hexagonal cuts of 7-XXIX"),
 ('goldberg8XXVIII', ' (H k : ℝ)', 'pent7II H ∩ {z | inner ℝ (!₂[k, -k, 1] : Space) z ≤ H / 2 - 5 / 8 * k}', "8-XXVIII: halves of the symmetric pentagonal prism through its 2-fold axis"),
 ('goldberg8XXXI', '', 'truncOct ∩ p4XXXIcone', "8-XXXI"),
 ('goldberg8XXXII', '', 'cell16Quarter ∩ wXXXIIcone', "8-XXXII: a third of the nine-faced quarter of 16-I"),
 ('goldberg8XXXIII', '', 'cell16Half ∩ {z | inner ℝ (!₂[0, 1, -1] : Space) z ≤ 0}', "8-XXXIII: a quarter of 16-I"),
 ('goldberg8XXXIV', '', 'cell16Half ∩ {z | inner ℝ (!₂[0, 1, 0] : Space) z ≤ 0}', "8-XXXIV: a quarter of 16-I"),
 ('goldberg8XXXV', '', 'pencil ∩ {z | inner ℝ (!₂[0, 1, -1] : Space) z ≤ 0}', "8-XXXV: half of the pencil cube"),
 ('goldberg7XXXVI', '', 'cell16Quarter ∩ wXXXVIcone', "7-XXXVI: a third of the nine-faced quarter of 16-I"),
]
for n, args, b, doc in P:
    d(f'/-- **{doc}** -/\ndef {n}{args} : Set Space :=\n  {b}')
import json as _json
_fs = _json.load(open('scripts/facedata_summary.json')) if os.path.exists('scripts/facedata_summary.json') else {}
_fmt = lambda L: '[' + ', '.join(f'({a}, {b})' for a, b in L) + ']'
import collections as _co
FDS = _co.defaultdict(lambda: '0 0 0 [] []', {k: f'{v[1]} {v[2]} {v[3]} {_fmt(v[4])} {_fmt(v[5])}' for k, v in _fs.items()})
T = [  # (name, binders, conclusion, proof)
 ('goldberg8I_fillsSpace', '', 'FillsSpace goldberg8I', 'exact _root_.GoldbergRevisited.goldberg8I_fillsSpace'),
 ('goldberg8II_fillsSpace', '', 'FillsSpace goldberg8II', 'exact _root_.GoldbergRevisited.goldberg8II_fillsSpace'),
 ('goldberg8III_fillsSpace', '', 'FillsSpace goldberg8III', "have h := _root_.GoldbergRevisited.goldberg8III_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8III, hexF_image] at h\n  exact h"),
 ('goldberg8I1_fillsSpace', '', 'FillsSpace goldberg8I1', "have h := _root_.GoldbergRevisited.goldberg8I1_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8I1, hexF_image] at h\n  exact h"),
 ('goldberg8I2_fillsSpace', '', 'FillsSpace goldberg8I2', "have h := _root_.GoldbergRevisited.goldberg8I2_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8I2, hexF_image] at h\n  exact h"),
 ('goldberg8I1fam_fillsSpace', ' (c t : ℝ) (hc : 0 < c) (ht0 : 0 ≤ t) (ht1 : t < 2)', 'FillsSpace (goldberg8I1fam c t)', 'exact _root_.GoldbergRevisited.goldberg8I1fam_fillsSpace c t hc ht0 ht1'),
 ('goldberg8I2fam_fillsSpace', ' (c t : ℝ) (hc : 0 < c) (ht0 : 0 ≤ t) (ht1 : t < 8 / 3)', 'FillsSpace (goldberg8I2fam c t)', 'exact _root_.GoldbergRevisited.goldberg8I2fam_fillsSpace c t hc ht0 ht1'),
 ('goldberg8XXII_fillsSpace', '', 'FillsSpace goldberg8XXII', "have h := _root_.GoldbergRevisited.goldberg8XXII_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8XXII, hexF_image] at h\n  exact h"),
 ('goldberg8XXIII_fillsSpace', '', 'FillsSpace goldberg8XXIII', "have h := _root_.GoldbergRevisited.goldberg8XXIII_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8XXIII, hexF_image] at h\n  exact h"),
 ('goldberg8XXII1_fillsSpace', '', 'FillsSpace goldberg8XXII1', "have h := _root_.GoldbergRevisited.goldberg8XXII1_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8XXII1, hexF_image] at h\n  exact h"),
 ('goldberg8XXIII1_fillsSpace', '', 'FillsSpace goldberg8XXIII1', "have h := _root_.GoldbergRevisited.goldberg8XXIII1_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8XXIII1, hexF_image] at h\n  exact h"),
 ('goldberg8IIs_fillsSpace', ' (t r : ℝ) (hn : ¬ (t = 0 ∧ r = 0))', 'FillsSpace (goldberg8IIs t r)', 'exact _root_.GoldbergRevisited.goldberg8IIs_fillsSpace t r hn'),
 ('goldberg8IIIs_fillsSpace', ' (t r : ℝ) (hn : ¬ (t = 0 ∧ r = 0))', 'FillsSpace (goldberg8IIIs t r)', "have h := _root_.GoldbergRevisited.goldberg8IIIs_fillsSpace t r hn\n  rw [_root_.GoldbergRevisited.goldberg8IIIs, hexF_image] at h\n  exact h"),
 ('goldberg8IV_fillsSpace', ' {w b c L dx : ℝ} (hw : 0 < w) (hb : 0 < b) (hc : 0 < c) (hL : 0 < L) {n₀ n₁ n₂ d : ℝ} (hn : ¬ (n₀ = 0 ∧ n₁ = 0 ∧ n₂ = 0)) (hd : 2 * d = n₀ * dx + n₂ * L)', 'FillsSpace (goldberg8IV w b c L dx n₀ n₁ n₂ d)', 'exact _root_.GoldbergRevisited.goldberg8IV_fillsSpace hw hb hc hL hn hd'),
 ('goldberg8V_fillsSpace', ' (lam : ℝ) (hl : 0 < lam)', 'FillsSpace (goldberg8V lam)', "have h := _root_.GoldbergRevisited.goldberg8V_fillsSpace lam hl\n  rw [_root_.GoldbergRevisited.goldberg8V, pcMap_image] at h\n  exact h"),
 ('goldberg8XXIX_fillsSpace', ' (lam : ℝ) (hl : 0 < lam) {n : Space} (hn : n ≠ 0)', 'FillsSpace (goldberg8XXIX lam n)', "have h := _root_.GoldbergRevisited.goldberg8XXIX_fillsSpace lam hl hn\n  rw [_root_.GoldbergRevisited.goldberg8XXIX, _root_.GoldbergRevisited.goldberg8V, pcMap_image] at h\n  exact h"),
 ('goldberg8VI0_fillsSpace', '', 'FillsSpace goldberg8VI0', 'exact _root_.GoldbergRevisited.goldberg8VI0_fillsSpace'),
 ('goldberg8VI0_image', ' (A : Space ≃L[ℝ] Space)', "FillsSpace (A '' goldberg8VI0)", 'exact _root_.GoldbergRevisited.goldberg8VI0_image A'),
 ('goldberg8VII1_fillsSpace', ' {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0))', 'FillsSpace (goldberg8VII1 a b)', 'exact _root_.GoldbergRevisited.goldberg8VII1_fillsSpace hn'),
 ('goldberg8VII2_fillsSpace', ' {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0))', 'FillsSpace (goldberg8VII2 a b)', 'exact _root_.GoldbergRevisited.goldberg8VII2_fillsSpace hn'),
 ('goldberg8VII3_fillsSpace', ' {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0))', 'FillsSpace (goldberg8VII3 a b)', 'exact _root_.GoldbergRevisited.goldberg8VII3_fillsSpace hn'),
 ('goldberg8VIII_fillsSpace', '', 'FillsSpace goldberg8VIII', 'exact _root_.GoldbergRevisited.goldberg8VIII_fillsSpace'),
 ('goldberg8VIII_image', ' (A : Space ≃L[ℝ] Space) (hA : ∀ z, A (swapXY z) = swapXY (A z))', "FillsSpace (A '' goldberg8VIII)", "exact _root_.GoldbergRevisited.goldberg8VIII_image A (fun z => by rw [sigXY_apply, sigXY_apply]; exact hA z)"),
 ('goldberg8IX_fillsSpace', ' {a b u w L : ℝ} (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L)', 'FillsSpace (goldberg8IX a b u w L)', 'exact _root_.GoldbergRevisited.goldberg8IX_fillsSpace ha hb hu hw hL'),
 ('goldberg8IXa_fillsSpace', '', 'FillsSpace goldberg8IXa', 'exact _root_.GoldbergRevisited.goldberg8IXa_fillsSpace'),
 ('goldberg8IXa_image', ' {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0)', "FillsSpace (yzMap a p q r s '' goldberg8IXa)", "have h' := _root_.GoldbergRevisited.goldberg8IXa_image h\n  rw [show (⇑(gE h) : Space → Space) = yzMap a p q r s from funext fun z => gE_apply h z] at h'\n  exact h'"),
 ('goldberg8X_fillsSpace', '', 'FillsSpace goldberg8X', 'exact _root_.GoldbergRevisited.goldberg8X_fillsSpace'),
 ('goldberg8XI_fillsSpace', '', 'FillsSpace goldberg8XI', 'exact _root_.GoldbergRevisited.goldberg8XI_fillsSpace'),
 ('goldberg8XII_fillsSpace', '', 'FillsSpace goldberg8XII', 'exact _root_.GoldbergRevisited.goldberg8XII_fillsSpace'),
 ('goldberg8XIII_fillsSpace', '', 'FillsSpace goldberg8XIII', 'exact _root_.GoldbergRevisited.goldberg8XIII_fillsSpace'),
 ('goldberg13III_fillsSpace', '', 'FillsSpace goldberg13III', "have h := _root_.GoldbergRevisited.goldberg13III_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg13III, hexF_image] at h\n  exact h"),
 ('goldberg13III_image', ' {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' goldberg13III)", "have h := _root_.GoldbergRevisited.c13_image ha hc\n  rw [_root_.GoldbergRevisited.goldberg13III, hexF_image, dE_fun] at h\n  exact h"),
 ('goldberg8XIV_fillsSpace', '', 'FillsSpace goldberg8XIV', "have h := _root_.GoldbergRevisited.goldberg8XIV_fillsSpace\n  rw [_root_.GoldbergRevisited.goldberg8XIV, hexF_image] at h\n  exact h"),
 ('goldberg8XIV_image', ' {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' goldberg8XIV)", "have h := _root_.GoldbergRevisited.goldberg8XIV_image ha hc\n  rw [_root_.GoldbergRevisited.goldberg8XIV, hexF_image, dE_fun] at h\n  exact h"),
 ('goldberg8XV_fillsSpace', '', 'FillsSpace goldberg8XV', 'exact _root_.GoldbergRevisited.goldberg8XV_fillsSpace'),
 ('goldberg8XVI_fillsSpace', '', 'FillsSpace goldberg8XVI', 'exact _root_.GoldbergRevisited.goldberg8XVI_fillsSpace'),
 ('goldberg8XVII_fillsSpace', '', 'FillsSpace goldberg8XVII', 'exact _root_.GoldbergRevisited.goldberg8XVII_fillsSpace'),
 ('goldberg8XVIII_fillsSpace', '', 'FillsSpace goldberg8XVIII', 'exact _root_.GoldbergRevisited.goldberg8XVIII_fillsSpace'),
 ('goldberg8XIX_fillsSpace', '', 'FillsSpace goldberg8XIX', 'exact _root_.GoldbergRevisited.goldberg8XIX_fillsSpace'),
 ('goldberg8XX_fillsSpace', '', 'FillsSpace goldberg8XX', 'exact _root_.GoldbergRevisited.goldberg8XX_fillsSpace'),
 ('goldberg8XX_image', ' {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' goldberg8XX)", "have h := _root_.GoldbergRevisited.goldberg8XX_image ha hc\n  rw [dE_fun] at h\n  exact h"),
 ('goldberg8XXI_fillsSpace', '', 'FillsSpace goldberg8XXI', 'exact _root_.GoldbergRevisited.goldberg8XXI_fillsSpace'),
 ('goldberg8XXI_image', ' {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' goldberg8XXI)", "have h := _root_.GoldbergRevisited.goldberg8XXI_image ha hc\n  rw [dE_fun] at h\n  exact h"),
 ('goldberg8XXI1_fillsSpace', '', 'FillsSpace goldberg8XXI1', 'exact _root_.GoldbergRevisited.goldberg8XXI1_fillsSpace'),
 ('goldberg8XXI1_image', ' {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' goldberg8XXI1)", "have h := _root_.GoldbergRevisited.goldberg8XXI1_image ha hc\n  rw [dE_fun] at h\n  exact h"),
 ('goldberg8XXIV_fillsSpace', ' {f H h : ℝ} (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H)', 'FillsSpace (goldberg8XXIV f H h)', 'exact _root_.GoldbergRevisited.goldberg8XXIV_fillsSpace hf0 hf1 hH hh hhH'),
 ('goldberg8XXV_fillsSpace', ' {f H h : ℝ} (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H)', 'FillsSpace (goldberg8XXV f H h)', 'exact _root_.GoldbergRevisited.goldberg8XXV_fillsSpace hf0 hf1 hH hh hhH'),
 ('goldberg8XXVI_fillsSpace', ' {f H h : ℝ} (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H)', 'FillsSpace (goldberg8XXVI f H h)', 'exact _root_.GoldbergRevisited.goldberg8XXVI_fillsSpace hf0 hf1 hH hh hhH'),
 ('goldberg8XXVII_fillsSpace', '', 'FillsSpace goldberg8XXVII', 'exact _root_.GoldbergRevisited.goldberg8XXVII_fillsSpace'),
 ('goldberg8XXVII0_fillsSpace', ' {f H h : ℝ} (hf0 : 0 ≤ f) (hf1 : f ≤ 1 / 2) (hH : 0 < H) (hh : 0 < h) (hhH : h ≤ H)', 'FillsSpace (goldberg8XXVII0 f H h)', "have h' := _root_.GoldbergRevisited.goldberg8XXVII0_fillsSpace hf0 hf1 hH hh hhH\n  rw [_root_.GoldbergRevisited.goldberg8XXVII0, hexT_eq] at h'\n  exact h'"),
 ('goldberg8XXVIII_fillsSpace', ' {H : ℝ} (hH : 0 < H) (k : ℝ)', 'FillsSpace (goldberg8XXVIII H k)', 'exact _root_.GoldbergRevisited.goldberg8XXVIII_fillsSpace hH k'),
 ('goldberg8XXXI_fillsSpace', '', 'FillsSpace goldberg8XXXI', 'exact _root_.GoldbergRevisited.goldberg8XXXI_fillsSpace'),
 ('goldberg8XXXII_fillsSpace', '', 'FillsSpace goldberg8XXXII', 'exact _root_.GoldbergRevisited.goldberg8XXXII_fillsSpace'),
 ('goldberg8XXXIII_fillsSpace', '', 'FillsSpace goldberg8XXXIII', 'exact _root_.GoldbergRevisited.goldberg8XXXIII_fillsSpace'),
 ('goldberg8XXXIV_fillsSpace', '', 'FillsSpace goldberg8XXXIV', 'exact _root_.GoldbergRevisited.goldberg8XXXIV_fillsSpace'),
 ('goldberg8XXXV_fillsSpace', '', 'FillsSpace goldberg8XXXV', 'exact _root_.GoldbergRevisited.goldberg8XXXV_fillsSpace'),
 ('goldberg7XXXVI_fillsSpace', '', 'FillsSpace goldberg7XXXVI', 'exact _root_.GoldbergRevisited.goldberg7XXXVI_fillsSpace'),
 ('goldberg8VIfam_image', ' (e1 e2 : ℝ) (he1 : 0 < e1) (he2 : 0 < e2) (A : Space ≃L[ℝ] Space)', "FillsSpace (A '' gableFam e1 e2)", 'exact _root_.GoldbergRevisited.goldberg8VIfam_image e1 e2 he1 he2 A'),
 ('goldberg8VI0fam_image', ' (p q s : ℝ) (hp0 : 0 < p) (hp1 : p < 1) (hq0 : 0 < q) (hq1 : q < 1) (hs : 0 < s) (A : Space ≃L[ℝ] Space)', "FillsSpace (A '' fusedFam p q s)", "have h := _root_.GoldbergRevisited.fusf_image p q s hp0 hp1 hq0 hq1 hs A\n  rw [show ((LinearEquiv.refl ℝ Space : Space ≃ₗ[ℝ] Space) : Space → Space) = id from rfl, Set.image_id] at h\n  exact h"),
 ('goldberg8VIIIfam_fillsSpace', ' (r : ℝ) (hr0 : 0 < r) (hr1 : r < 1)', "FillsSpace (hexMap '' (beeFam r ∩ beeHalf))", "have h := _root_.GoldbergRevisited.beefHalf_fillsSpace r hr0 hr1\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8IXfam_image', ' (p1 q1 p2 q2 : ℝ) (h1 : 0 < p1) (h2 : 0 < q1) (h3 : 0 < p2) (h4 : 0 < q2) {a p q r s : ℝ} (h : a * (p * s - q * r) ≠ 0)', "FillsSpace (yzMap a p q r s '' (cell12aFam p1 q1 p2 q2 ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}))", "have h' := _root_.GoldbergRevisited.c12fHalf_image p1 q1 p2 q2 h1 h2 h3 h4 h\n  rw [show (⇑(gE h) : Space → Space) = yzMap a p q r s from funext fun z => gE_apply h z] at h'\n  exact h'"),
 ('goldberg13IIIfam_image', ' (h : ℝ) (hh : 1 < h) {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' (hexMap '' cell13Fam h))", "have h' := _root_.GoldbergRevisited.c13f_image h hh ha hc\n  rw [hexF_image, dE_fun] at h'\n  exact h'"),
 ('goldberg8XIVfam_image', ' (h : ℝ) (hh : 1 < h) {a c : ℝ} (ha : a ≠ 0) (hc : c ≠ 0)', "FillsSpace (diagMap a c '' (hexMap '' (cell13Fam h ∩ t13cone)))", "have h' := _root_.GoldbergRevisited.c13fThird_image h hh ha hc\n  rw [hexF_image, dE_fun] at h'\n  exact h'"),
 ('goldberg8XXfam_image', ' (c L : ℝ) (hc1 : 1 < c) (hc2 : c < 2) (hL : 0 < L) {a k : ℝ} (ha : a ≠ 0) (hk : k ≠ 0)', "FillsSpace (diagMap a k '' (trap12VFam c L ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}))", "have h := _root_.GoldbergRevisited.trfHalf_image c L hc1 hc2 hL ha hk\n  rw [dE_fun] at h\n  exact h"),
 ('goldberg8XXIfam_image', ' (f H1 H2 : ℝ) (hf0 : 0 < f) (hf1 : f < 1 / 2) (hH1 : 0 < H1) (hH2 : 0 < H2) {a k : ℝ} (ha : a ≠ 0) (hk : k ≠ 0)', "FillsSpace (diagMap a k '' join21Fam f H1 H2)", "have h := _root_.GoldbergRevisited.jnf_image f H1 H2 hf0 hf1 hH1 hH2 ha hk\n  rw [show ((LinearEquiv.refl ℝ Space : Space ≃ₗ[ℝ] Space) : Space → Space) = id from rfl, Set.image_id] at h\n  rw [dE_fun] at h\n  exact h"),
 ('goldberg8XXI1fam_image', ' (f H1 H2 d : ℝ) (hf0 : 0 < f) (hf1 : f < 1 / 2) (hH1 : 0 < H1) (hH2 : 0 < H2) (hd : 0 < d) {a k : ℝ} (ha : a ≠ 0) (hk : k ≠ 0)', "FillsSpace (diagMap a k '' join21iFam f H1 H2 d)", "have h := _root_.GoldbergRevisited.jnif_image f H1 H2 d hf0 hf1 hH1 hH2 hd ha hk\n  rw [show ((LinearEquiv.refl ℝ Space : Space ≃ₗ[ℝ] Space) : Space → Space) = id from rfl, Set.image_id] at h\n  rw [dE_fun] at h\n  exact h"),
 ('goldberg8I_faces', '', 'FaceData goldberg8I ' + FDS['p8IPrism'], "exact _root_.GoldbergRevisited.fd_p8IPrism"),
 ('goldberg8II_faces', '', 'FaceData goldberg8II ' + FDS['p8IIPrism'], "exact _root_.GoldbergRevisited.fd_p8IIPrism"),
 ('goldberg8III_faces', '', 'FaceData goldberg8III ' + FDS['p8IIIPrism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8IIIPrism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8I1_faces', '', 'FaceData goldberg8I1 ' + FDS['p8I1Prism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8I1Prism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8I2_faces', '', 'FaceData goldberg8I2 ' + FDS['p8I2Prism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8I2Prism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8VI_faces', '', 'FaceData goldberg8VI ' + FDS['gable'], "exact _root_.GoldbergRevisited.fd_gable"),
 ('goldberg8VI0_faces', '', 'FaceData goldberg8VI0 ' + FDS['fused'], "exact _root_.GoldbergRevisited.fd_fused"),
 ('goldberg8XXI_faces', '', 'FaceData goldberg8XXI ' + FDS['join21'], "exact _root_.GoldbergRevisited.fd_join21"),
 ('goldberg8XXI1_faces', '', 'FaceData goldberg8XXI1 ' + FDS['join21i'], "exact _root_.GoldbergRevisited.fd_join21i"),
 ('goldberg8XXII_faces', '', 'FaceData goldberg8XXII ' + FDS['p8XXIIPrism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8XXIIPrism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8XXIII_faces', '', 'FaceData goldberg8XXIII ' + FDS['p8XXIIIPrism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8XXIIIPrism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8XXII1_faces', '', 'FaceData goldberg8XXII1 ' + FDS['p8XXIIiPrism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8XXIIiPrism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8XXIII1_faces', '', 'FaceData goldberg8XXIII1 ' + FDS['p8XXIIIiPrism'], "have h := faceData_image (_root_.GoldbergRevisited.fd_p8XXIIIiPrism) hexF.toContinuousLinearEquiv\n  simp only [LinearEquiv.coe_toContinuousLinearEquiv'] at h\n  rw [hexF_image] at h\n  exact h"),
 ('goldberg8V_faces', ' (lam : ℝ) (hl : 0 < lam)', 'FaceData (goldberg8V lam) ' + FDS['bipyramid'], "have h := faceData_image (_root_.GoldbergRevisited.fd_bipyramid) (pcMap lam hl)\n  rw [pcMap_image] at h\n  exact h"),
 ('goldberg8VI0_image_faces', ' (A : Space ≃L[ℝ] Space)', "FaceData (A '' goldberg8VI0) " + FDS['fused'], 'exact faceData_image (_root_.GoldbergRevisited.fd_fused) A'),
]
octa = 'namespace Octahedra\n\nopen Set\n\n' + '\n\n'.join(D) + '\n\nend Octahedra\n'
HDR = open('scripts/challenge_header.txt').read()
defs_block = partI + '\n' + octa + '\n-- END DEFINITIONS\n'
ch = HDR + defs_block + '\nnamespace Octahedra\n\nopen Set\n\n' + '\n\n'.join(
    f'theorem {n}{b} : {c} := by\n  sorry' for n, b, c, _ in T) + '\n\nend Octahedra\n\nend GoldbergRevisited\n'
open('Challenge.lean', 'w').write(ch)
rest = stmt[stmt.index('namespace Heptahedra'):]
newstmt = stmt[:stmt.index('namespace GoldbergRevisited')] + partI + '\n' + octa + '\n' + rest
assert newstmt[newstmt.index('namespace GoldbergRevisited'):].startswith(defs_block[:-len('\n-- END DEFINITIONS\n')])
open(os.path.join(LIB, 'Statement.lean'), 'w').write(newstmt)
open(os.path.join(LIB, 'Statement4.lean'), 'w').write(open('scripts/statement4_header.txt').read())
so = open('scripts/solution_header.txt').read() + '\n\n'.join(
    f'theorem {n}{b} : {c} := by\n  {p}' for n, b, c, p in T) + '\n\nend Octahedra\n\nend GoldbergRevisited\n'
open('Solution.lean', 'w').write(so)
import json
cj = json.load(open('comparator.json')); cj['theorem_names'] = ['GoldbergRevisited.Octahedra.' + n for n, _, _, _ in T]
json.dump(cj, open('comparator.json', 'w'), indent=2); open('comparator.json', 'a').write('\n')
print('Challenge.lean', ch.count('\n'), 'lines', len(ch.encode()), 'bytes;', len(T), 'theorems;', len(D), 'definitions')
