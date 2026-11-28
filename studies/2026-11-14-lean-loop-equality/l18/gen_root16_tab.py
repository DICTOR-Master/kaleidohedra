# Control for the table checker, root weights (29 Nov 2026, with Claude (Anthropic)): re-prove Data16's 918 root weights
# `wR4 (sigR a) 0 v m = W` through `wR4_eq_wRootZ` (ArcTable.lean): one kernel check per table (the enumerator's output,
# as integer keys, equals the literal table; all its atoms are near the origin), then one small check per shape.
# Usage: gen_far16_tab.py Data16.lean OUT.lean
import re, sys
src, out = sys.argv[1], sys.argv[2]
rows = re.findall(r'^theorem (wr_\w+) : wR4 \(sigR (\d)\) 0 (\(.*?\)) (\(\(-?\d+, -?\d+\), .*\)) = (-?\d+) := by decide \+kernel$',
                  open(src).read(), re.M)
assert len(rows) == 918, len(rows)
SV = [(1, 1), (-2, 1), (1, -2), (-1, -1), (2, -1), (-1, 2)]
def sg(b, j): return b if j == 1 else 0
def site(b, a): j, x, y, u = a; return x % 3 == sg(b, j) and y % 3 == sg(b, j)
def cand(w):
    j, x, y, u = w
    return [(j, x, y, 1 - u)] + [(j + 1, x + dx, y + dy, 0) for dx, dy in SV] + [(j - 1, x - dx, y - dy, 1) for dx, dy in SV]
def bond(b, v, w):
    if not (site(b, v) and site(b, w)): return False
    (j, x, y, u), (j2, x2, y2, u2) = v, w
    if j == j2 and (x, y) == (x2, y2) and u != u2: return True
    if j2 == j + 1 and u == 1 and u2 == 0 and (x2 - x, y2 - y) in SV: return True
    if j == j2 + 1 and u2 == 1 and u == 0 and (x - x2, y - y2) in SV: return True
    return False
def far(a): return a[0] > 0 or (a[0] == 0 and a[3] == 1)
def ext(b, n, p):
    if n == 0: return [p]
    return [l for x in cand(p[0]) if bond(b, p[0], x) and far(x) and x not in p for l in ext(b, n - 1, [x] + p)]
def key(a): j, x, y, u = a; return ((j * 512 + x) * 512 + y) * 2 + u
L = ['''import LoopEquality.ArcTable
import LoopEquality.Data16
/-! Control: the 918 root weights of `Data16` through the arc tables (mirror side: mirS (sigR a) has letter a at bilayer 1). -/
namespace LoopEqualityProof
namespace RootTab16
''']
for b in (0, 1, 2):
    for i in (2, 4):
        T = ext(b, i, [(0, 0, 0, 1)])
        L.append(f"set_option maxHeartbeats 0 in\ndef T_{b}_{i} : List (List ℤ) := [" +
                 ", ".join("[" + ", ".join(str(key(a)) for a in l) + "]" for l in T) + "]")
        L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\n"
                 f"theorem tab_{b}_{i} : (ext (mirS (sigR {b})) (-0) {i} [upA (-0) (0, 0)]).map (List.map keyZ) = T_{b}_{i} := by decide +kernel")
        L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\n"
                 f"theorem box_{b}_{i} : ∀ l ∈ ext (mirS (sigR {b})) (-0) {i} [upA (-0) (0, 0)], ∀ w ∈ l, SmallP 100 w.2.1 := by decide +kernel")
    L.append(f"def Tf_{b} (i : ℕ) : List (List ℤ) := if i = 2 then T_{b}_2 else T_{b}_4")
    L.append(f"theorem hT_{b} : ∀ i ∈ [2, 4], (ext (mirS (sigR {b})) (-0) i [upA (-0) (0, 0)]).map (List.map keyZ) = Tf_{b} i := by\n"
             f"  intro i hi; simp only [List.mem_cons, List.not_mem_nil, or_false] at hi\n"
             f"  rcases hi with rfl | rfl\n  · exact tab_{b}_2\n  · exact tab_{b}_4")
    L.append(f"theorem hN_{b} : ∀ i ∈ [2, 4], ∀ l ∈ ext (mirS (sigR {b})) (-0) i [upA (-0) (0, 0)], ∀ w ∈ l, SmallP 100 w.2.1 := by\n"
             f"  intro i hi; simp only [List.mem_cons, List.not_mem_nil, or_false] at hi\n"
             f"  rcases hi with rfl | rfl\n  · exact box_{b}_2\n  · exact box_{b}_4")
for nm, b, w, m, v in rows:
    L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\n"
             f"theorem {nm} : wR4 (sigR {b}) 0 {w} {m} = {v} :=\n"
             f"  (wR4_eq_wRootZ (T := Tf_{b}) hT_{b} hN_{b} (by decide +kernel)).trans (by decide +kernel)")
L.append("end RootTab16\nend LoopEqualityProof\n")
open(out, 'w').write("\n".join(L))
print("FINAL ok" if len(rows) == 918 and sum(l.startswith('theorem wr_') for l in open(out).read().splitlines()) == 918 else "FINAL FAIL (wrong number of checks written)")
