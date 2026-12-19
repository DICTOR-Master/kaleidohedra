# writes HeptaFormula/Formulas.lean, Controls.lean, Axioms.lean from the term modules that the sibling project
# (../hepta-angles, the terms proved from the 3D model) has built. Relative paths only. With Claude (Anthropic).
import os, re
T = '../hepta-angles/build/HeptaAngles/Terms'
have = {f[:-6] for f in os.listdir(T) if f.endswith('.olean')}
def rng(p, r2=False):
    n = 0
    while (p + str(n) + ('r2' if (r2 and n) else '')) in have: n += 1
    return n
NO, NT, NC, NI, NI2, ND, ND2 = rng('O'), rng('T'), rng('C'), rng('I'), rng('I', True), rng('D'), rng('D', True)
XD = [0, 0, 12, 48, 36, 60, 132, 120]; XD2 = [0, 0, 0, 24, 0, 24, 48, 72]
ND, ND2 = min(ND, len(XD)), min(ND2, len(XD2))
imp = []
for p, k, r2 in (('O', NO, 0), ('T', NT, 0), ('C', NC, 0), ('I', NI, 0), ('I', NI2, 1), ('D', ND, 0), ('D', ND2, 1)):
    for n in range(k):
        m = p + str(n) + ('r2' if (r2 and n) else '')
        if m not in imp: imp.append(m)
L = ['import HeptaFormula.Farey', 'import HeptaFormula.Defs'] + ['import HeptaAngles.Terms.' + m for m in imp]
L.append('''
/-!
# Heptahedra angle formula: agreement of the formulas with the proved terms

`a1 s n`, `a2 s n` (readings R1, R2) are the counts of distinct angles defined from the 3D model in `HeptaAngles.Shells`.
The formulas (`HeptaFormula.Defs`) are sums of Euler's totient `φ` (and, for the cube, of the number of totatives below
`m / 4`) plus a quadratic part. Each agreement `a1 s n = formula n` is decided by the kernel for the shells whose terms are
proved there. (For the octahedron, tetrahedron and cube the formula is proved for EVERY shell in `Octa`, `Tetra`, `Cube`.)
For the dodecahedron there is no closed formula: `fD`, `fD2` count what the angles would be without coincidences between
different cones, and the theorems give the gap exactly.

With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula
''')
thm = []
def block(lean, pre, f, k, r2, a):
    names = []
    for n in range(k):
        nm = f'{lean}_formula_{pre}_{n}'; names.append(nm)
        L.append(f'theorem {nm} : {a} {lean} {n} = {f} {n} := by\n  rw [{dict(octahedron="oct", tetrahedron="tet", cube="cube", icosahedron="ico", dodecahedron="dod")[lean]}_{pre}_{n}]\n  decide +kernel\n')
    if k:
        L.append(f'/-- {lean}, reading {pre}: the formula gives the proved term for every shell `n < {k}`. -/\ntheorem {lean}_formula_{pre} : ∀ n, n < {k} → {a} {lean} n = {f} n := by\n  intro n hn\n  interval_cases n\n' + ''.join(f'  · exact {x}\n' for x in names))
        thm.append(f'{lean}_formula_{pre}')
block('octahedron', 'R1', 'fO', NO, 0, 'a1'); block('tetrahedron', 'R1', 'fT', NT, 0, 'a1'); block('cube', 'R1', 'fC', NC, 0, 'a1')
block('icosahedron', 'R1', 'fI', NI, 0, 'a1'); block('icosahedron', 'R2', 'fI2', NI2, 1, 'a2')
for pre, f, k, X, a in (('R1', 'fD', ND, XD, 'a1'), ('R2', 'fD2', ND2, XD2, 'a2')):
    names = []
    for n in range(k):
        nm = f'dodecahedron_gap_{pre}_{n}'; names.append(nm)
        L.append(f'theorem {nm} : {f} {n} = {a} dodecahedron {n} + {X[n]} := by\n  rw [dod_{pre}_{n}]\n  decide +kernel\n')
    if k:
        xs = ', '.join(map(str, X[:k]))
        stmt = ' ∧\n    '.join(f'{f} {n} = {a} dodecahedron {n} + {X[n]}' for n in range(k))
        L.append(f'/-- Dodecahedron, reading {pre}: the structural count exceeds the proved term by exactly `[{xs}]` (shells `0..{k - 1}`). -/\n'
                 f'theorem dodecahedron_gap_{pre} :\n    {stmt} :=\n  ⟨' + ', '.join(names) + '⟩\n')
        thm.append(f'dodecahedron_gap_{pre}')
L.append('end HeptaFormula')
open('HeptaFormula/Formulas.lean', 'w').write('\n'.join(L) + '\n')
gen = ['red_eq_iff', 'axis_cone_same_angle', 'axis_cone_same_angle_iff_red', 'card_coprime_pairs']
# proved for every shell n (modules Sector, Octa, Plane, Tetra, Cube): main theorems first, then the steps they rest on
alln = ['octahedron_formula_all', 'octahedron_formula_all_R2', 'tetrahedron_formula_all', 'tetrahedron_formula_all_R2',
        'cube_formula_all', 'cube_formula_all_R2',
        'key2_eq_iff', 'card_sector', 'pres_only_if', 'pres_if', 'secKey_eq_iff', 'sameDir_111', 'angleCount_111',
        'presT_only_if_A', 'presT_only_if_B', 'presT_if', 'presC_only_if', 'presC_if', 'card_S2a_fiber']
open('HeptaFormula/Axioms.lean', 'w').write('import HeptaFormula.Formulas\nimport HeptaFormula.Cube\n\n' + '\n'.join(f'#print axioms HeptaFormula.{t}' for t in gen + alln + thm) + '\n')
# controls: one per theorem group; each must FAIL (the kernel evaluates the check to false)
C = ['import HeptaFormula.Formulas', 'import HeptaFormula.Cube', '', '/-!', '# Controls: every theorem `c_…` below must fail', '', 'One wrong variant per theorem group; the build of this file must report an error at each. With Claude (Anthropic).', '-/', '',
     'open HeptaAngles', '', 'namespace HeptaFormula', '',
     '-- red_eq_iff: without reducing, proportional pairs are different pairs',
     'theorem c_red : ((2, 4) : ℕ × ℕ) = (1, 2) := by decide +kernel',
     '-- card_coprime_pairs needs m ≥ 2: at m = 1 the count is 0, φ(1) = 1',
     'theorem c_pairs : ((Finset.range 1).filter (fun p => 1 ≤ p ∧ Nat.Coprime p (1 - p))).card = Nat.totient 1 := by decide +kernel',
     '-- octahedron: odd sum to 2n+1 in place of 2n+3',
     'theorem c_oct : 4 * (1 + phiSum 2 (3 + 1) isEven + phiSum 3 (2 * 3 + 1) isOdd) = 88 := by decide +kernel',
     '-- tetrahedron: without the bottom-face sum',
     'theorem c_tet : 3 * (1 + psi 4) = 108 := by decide +kernel',
     '-- cube: φ(m)/4 in place of the quarter count',
     'theorem c_cube : 6 * (1 + phiSum 2 (2 * 3 + 3) anyM) + 3 * phiSum (2 * 3 + 5) (4 * 3 + 5) isOdd = 300 := by decide +kernel',
     '-- icosahedron R1: without the 3 | n term',
     'theorem c_ico : fI2 3 + 10 * (2 * (3 * 3 / 4) + 1 - 3) = 500 := by decide +kernel',
     '-- icosahedron R2: the R1 formula',
     'theorem c_ico2 : fI 2 = 290 := by decide +kernel',
     '-- dodecahedron: the structural count is NOT the term from shell 2 on',
     'theorem c_dod : fD 2 = 1140 := by decide +kernel',
     'theorem c_dod2 : fD2 3 = 1860 := by decide +kernel',
     '-- the theorems for every shell: each used on a changed formula must fail',
     '-- octahedron, every n (R1, R2): odd sum to 2n+1 in place of 2n+3',
     'theorem c_oct_all : a1 octahedron 3 = 4 * (1 + phiSum 2 (3 + 1) isEven + phiSum 3 (2 * 3 + 1) isOdd) := by rw [octahedron_formula_all]; decide +kernel',
     'theorem c_oct_all2 : a2 octahedron 3 = 4 * (1 + phiSum 2 (3 + 1) isEven + phiSum 3 (2 * 3 + 1) isOdd) := by rw [octahedron_formula_all_R2]; decide +kernel',
     '-- tetrahedron, every n (R1, R2): without the bottom-face sum',
     'theorem c_tet_all : a1 tetrahedron 4 = 3 * (1 + psi 4) := by rw [tetrahedron_formula_all]; decide +kernel',
     'theorem c_tet_all2 : a2 tetrahedron 4 = 3 * (1 + psi 4) := by rw [tetrahedron_formula_all_R2]; decide +kernel',
     '-- cube, every n (R1, R2): φ(m)/4 in place of the quarter count',
     'theorem c_cube_all : a1 cube 3 = 6 * (1 + phiSum 2 (2 * 3 + 3) anyM) + 3 * phiSum (2 * 3 + 5) (4 * 3 + 5) isOdd := by rw [cube_formula_all]; decide +kernel',
     'theorem c_cube_all2 : a2 cube 3 = 6 * (1 + phiSum 2 (2 * 3 + 3) anyM) + 3 * phiSum (2 * 3 + 5) (4 * 3 + 5) isOdd := by rw [cube_formula_all_R2]; decide +kernel',
     '-- presence rules: a sum outside the rule (octahedron: 6 even > n + 1 = 4; tetrahedron: 6 is not 2n mod 6 at n = 4;',
     '-- cube: (2, 5) at n = 1 has its even entry not divisible by 4)',
     'theorem c_presO : presO 3 6 := by decide +kernel',
     'theorem c_presT : presT 4 6 := by decide +kernel',
     'theorem c_presC : presC 1 2 5 := by decide +kernel',
     '-- card_sector: the reduced pairs with p + q ≤ 5 number φ(2) + … + φ(5) = 9, not 8',
     'theorem c_sector : (sector 5 (fun m => m ≤ 5)).card = 8 := by decide +kernel',
     '-- key2_eq_iff, secKey_eq_iff: different directions have different keys',
     'theorem c_key2 : key2 1 2 = key2 2 1 := by decide +kernel',
     'theorem c_secKey : secKey Ms3 (1, 0) = secKey Ms3 (0, 1) := by decide +kernel',
     '-- quarter count (card_S2a_fiber): quarter 9 = 2 (r = 1, 2), not φ(9)/4',
     'theorem c_quarter : quarter 9 = 1 := by decide +kernel', '', 'end HeptaFormula']
open('HeptaFormula/Controls.lean', 'w').write('\n'.join(C) + '\n')
print('terms used: O', NO, 'T', NT, 'C', NC, 'I', NI, 'I R2', NI2, 'D', ND, 'D R2', ND2)
