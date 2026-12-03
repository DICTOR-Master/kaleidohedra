# Milestone 4a pilot (1 Dec 2026, with Claude (Anthropic)): the length-20 arc table of 8 edges for one far letter pattern,
# as Lean kernel data in the form of Data18T (tab_ and near_ theorems by decide +kernel), to measure its build cost.
# Usage: gen_tab20_pilot.py law20_terms.py OUT.lean X Y I
import sys
src = open(sys.argv[1]).read(); src = src[:src.index("import os, time")]
g = {}; exec(compile(src, "law20_terms", "exec"), g)
x, y, i = int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5])
def key(a): j, X, Y, u = a; return ((j * 512 + X) * 512 + Y) * 2 + u
sig = lambda j: {1: x, 2: y}.get(j, 0)
ext, _ = g["make"](sig)
L = ext(i, ((0, 0, 0, 1),))
assert max(abs(c) for l in L for a in l for c in a[1:3]) < 100
KS = "set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\n"
nm = f"{x}_{y}_{i}"
out = ["import LoopEquality.CodeU", "", "namespace LoopEqualityProof", "",
       KS + f"def P20_{nm} : List (List ℤ) := [" + ", ".join("[" + ", ".join(str(key(a)) for a in l) + "]" for l in L) + "]", "",
       KS + f"theorem ptab_{nm} : (ext (sg {x} {y}) 0 {i} [upA 0 (0, 0)]).map (List.map keyZ) = P20_{nm} := by decide +kernel", "",
       KS + f"theorem pnear_{nm} : ∀ l ∈ ext (sg {x} {y}) 0 {i} [upA 0 (0, 0)], ∀ w ∈ l, SmallP 100 w.2.1 := by decide +kernel", "",
       "end LoopEqualityProof", ""]
open(sys.argv[2], "w").write("\n".join(out))
print(f"pattern {x},{y} arcs of {i} edges: {len(L)} paths")
