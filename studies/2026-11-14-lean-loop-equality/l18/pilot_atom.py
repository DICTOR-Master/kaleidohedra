# Pilot 3 for Theorem 5 (b) (29 Nov 2026, with Claude (Anthropic)): the table method on the library's OWN atoms and
# enumerator (no new encoding to prove). For each far letter b and length i in {2, 4}, one kernel check
# `ext (sigF b) 0 i [upA 0 (0, 0)] = T` with T the literal list in the enumerator's order; the 102 far values of Data16 are
# then computed from the tables translated by posA. Control: values equal Data16's; a changed value and a corrupted table
# are rejected. Timing compared with the current af checks (~99 s kernel) and pilot 2 (Nat tables, ~2 s).
import re, sys
src, out = sys.argv[1], sys.argv[2]
rows = re.findall(r'^theorem (af_\w+) : aF4 \(sigF (\d)\) 0 \(0, 0\) (\(.*\)) = (-?\d+) := by decide \+kernel$',
                  open(src).read(), re.M)
assert len(rows) == 102
def pt(s): return [tuple(map(int, p)) for p in re.findall(r'\((-?\d+), (-?\d+)\)', s)]
SV = [(1, 1), (-2, 1), (1, -2), (-1, -1), (2, -1), (-1, 2)]
def sg(b, j): return b if j == 1 else 0
def site(b, a): j, x, y, u = a; return x % 3 == sg(b, j) and y % 3 == sg(b, j)
def cand(w):   # the library's order: vertical partner, six above, six below
    j, x, y, u = w
    return [(j, x, y, 1 - u)] + [(j + 1, x + dx, y + dy, 0) for dx, dy in SV] + [(j - 1, x - dx, y - dy, 1) for dx, dy in SV]
def bond(b, v, w):
    if not (site(b, v) and site(b, w)): return False
    (j, x, y, u), (j2, x2, y2, u2) = v, w
    if j == j2 and (x, y) == (x2, y2) and u != u2: return True
    if j2 == j + 1 and u == 1 and u2 == 0 and (x2 - x, y2 - y) in SV: return True
    if j == j2 + 1 and u2 == 1 and u == 0 and (x - x2, y - y2) in SV: return True
    return False
def nbrs(b, w): return [x for x in cand(w) if bond(b, w, x)]
def far(a): return a[0] > 0 or (a[0] == 0 and a[3] == 1)
def ext(b, n, p):
    if n == 0: return [p]
    return [l for x in nbrs(b, p[0]) if far(x) and x not in p for l in ext(b, n - 1, [x] + p)]
def A(a): return "(%d, (%d, %d), %d)" % a
L = ['''import LoopEquality.Final16
/-! Pilot 3 (not part of the entry): far values at l = 16 from enumerated tables, on the library's own atoms. -/
namespace LoopEqualityProof
namespace PilotAtom
def sgF (b : ZMod 3) (j : ℤ) : ZMod 3 := if j = 1 then b else 0
def arcsT (T : List (List Atom)) (a b : ℤ × ℤ) : List (List Atom) :=
  (T.filter (fun l => l.head? == some (upA 0 (a - b)))).map (fun l => l.map (posA b))
def meetT (T2 T4 : List (List Atom)) (a b c d : ℤ × ℤ) : ℤ :=
  ((((arcsT T2 a b) ×ˢ (arcsT T4 c d)).filter (fun x => !disjB x.1 x.2)).length : ℤ) +
  ((((arcsT T4 a b) ×ˢ (arcsT T2 c d)).filter (fun x => !disjB x.1 x.2)).length : ℤ)
def aFT (T2 T4 : List (List Atom)) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : ℤ :=
  meetT T2 T4 (-m.1) (-m.2.1) (-m.2.2.1) (-m.2.2.2) - meetT T2 T4 m.1 m.2.1 m.2.2.1 m.2.2.2
''']
for b in (1, 2):
    for i in (2, 4):
        T = ext(b, i, [(0, 0, 0, 1)])
        L.append(f"-- {len(T)} paths")
        L.append(f"def T_{b}_{i} : List (List Atom) := [\n  " + ",\n  ".join("[" + ", ".join(A(a) for a in l) + "]" for l in T) + "]")
        L.append(f"set_option maxRecDepth 100000 in\ntheorem tab_{b}_{i} : ext (sgF {b}) 0 {i} [upA 0 (0, 0)] = T_{b}_{i} := by decide +kernel")
for nm, b, m, v in rows:
    p = pt(m); ms = "(" + ", ".join("(%d, %d)" % q for q in p) + ")"
    L.append(f"set_option maxRecDepth 100000 in\ntheorem {nm} : aFT T_{b}_2 T_{b}_4 {ms} = {v} := by decide +kernel")
L.append("end PilotAtom\nend LoopEqualityProof\n")
open(out, 'w').write("\n".join(L))
print("FINAL ok" if len(rows) == 102 and open(out).read().count('theorem af_') == 102 else "FINAL FAIL (wrong number of checks written)")
