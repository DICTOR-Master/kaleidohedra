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
L = ['import HeptaFormula.Farey'] + ['import HeptaAngles.Terms.' + m for m in imp]
L.append('''
/-!
# Heptahedra angle formula: the formulas, and their agreement with the proved terms

`a1 s n`, `a2 s n` (readings R1, R2) are the counts of distinct angles defined from the 3D model in `HeptaAngles.Shells`.
The formulas below are sums of Euler's totient `φ` (and, for the cube, of the number of totatives below `m / 4`) plus a
quadratic part. Each agreement `a1 s n = formula n` is decided by the kernel for the shells whose terms are proved there.
For the dodecahedron there is no closed formula: `fD`, `fD2` count what the angles would be without coincidences between
different cones, and the theorems give the gap exactly.

With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula

/-- Sum of `φ(m)` over `lo ≤ m ≤ hi` with `c m`. -/
def phiSum (lo hi : ℕ) (c : ℕ → Bool) : ℕ := (((List.range (hi + 1)).filter (fun m => decide (lo ≤ m) && c m)).map Nat.totient).sum

/-- The number of `1 ≤ r ≤ m / 4` prime to `m`. -/
def quarter (m : ℕ) : ℕ := ((List.range (m / 4 + 1)).filter (fun r => decide (1 ≤ r) && decide (Nat.gcd r m = 1))).length

def isOdd (m : ℕ) : Bool := m % 2 == 1
def isEven (m : ℕ) : Bool := m % 2 == 0
def anyM (_ : ℕ) : Bool := true

/-- One open axis sector: reduced pairs with `p + q ≤ n + 1`, or `p + q` odd and at most `2 n + 3`. -/
def psi (n : ℕ) : ℕ := phiSum 2 (n + 1) anyM + phiSum (n + 2) (2 * n + 3) isOdd

/-- Octahedron. -/
def fO (n : ℕ) : ℕ := 4 * (1 + phiSum 2 (n + 1) isEven + phiSum 3 (2 * n + 3) isOdd)

/-- Tetrahedron. -/
def fT (n : ℕ) : ℕ :=
  3 * (1 + psi n + phiSum (n + 2) (2 * n) (fun m => isEven m && (m % 6 == (2 * n) % 6)))

/-- Cube. -/
def fC (n : ℕ) : ℕ :=
  6 * (1 + phiSum 2 (2 * n + 3) anyM
    + 2 * (((List.range (4 * n + 6)).filter (fun m => decide (2 * n + 5 ≤ m) && isOdd m)).map quarter).sum)

/-- Icosahedron, reading R2 (new nodes only). -/
def fI2 (n : ℕ) : ℕ := 10 * (2 * n * n + 3 * n + 3 + phiSum 3 (n + 1) anyM + phiSum (n + 2) (2 * n + 3) isOdd)

/-- Icosahedron, reading R1. -/
def fI (n : ℕ) : ℕ :=
  if n = 0 then 50 else fI2 n + 10 * (2 * (n * n / 4) + 1 - n) - (if n % 3 = 0 then 20 else 0)

/-- Dodecahedron, reading R2: the count without coincidences between different cones. -/
def fD2 (n : ℕ) : ℕ := 12 * psi n + 96 * n * n + 216 * n + 120 + (if n % 2 = 0 then 18 else 0)

/-- Dodecahedron, reading R1: the count without coincidences between different cones. -/
def fD (n : ℕ) : ℕ :=
  if n = 0 then 162 else 12 * psi n + 120 * n * n + 198 * n + 114 + (if n % 2 = 0 then 6 else 0) - (if n % 3 = 0 then 120 else 0)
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
open('HeptaFormula/Axioms.lean', 'w').write('import HeptaFormula.Formulas\n\n' + '\n'.join(f'#print axioms HeptaFormula.{t}' for t in gen + thm) + '\n')
# controls: one per theorem group; each must FAIL (the kernel evaluates the check to false)
C = ['import HeptaFormula.Formulas', '', '/-!', '# Controls: every theorem `c_…` below must fail', '', 'One wrong variant per theorem group; the build of this file must report an error at each. With Claude (Anthropic).', '-/', '',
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
     'theorem c_dod2 : fD2 3 = 1860 := by decide +kernel', '', 'end HeptaFormula']
open('HeptaFormula/Controls.lean', 'w').write('\n'.join(C) + '\n')
print('terms used: O', NO, 'T', NT, 'C', NC, 'I', NI, 'I R2', NI2, 'D', ND, 'D R2', ND2)
