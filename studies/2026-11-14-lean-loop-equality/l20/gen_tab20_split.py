# Milestone 4a pilot 2 (1 Dec 2026, with Claude (Anthropic)): the length-20 arc table of I edges for one far pattern, split
# by its first D steps: ext (m + n) p = (ext m p).flatMap (ext n) (ext_add, proved once), the prefixes listed by kernel,
# one small kernel check per prefix, then assembly by rewriting. Measures whether the split makes the cost linear.
# Usage: gen_tab20_split.py law20_terms.py OUT.lean X Y I D
import sys
src = open(sys.argv[1]).read(); src = src[:src.index("import os, time")]
g = {}; exec(compile(src, "law20_terms", "exec"), g)
x, y, I, D = (int(a) for a in sys.argv[3:7])
def key(a): j, X, Y, u = a; return ((j * 512 + X) * 512 + Y) * 2 + u
def A(a): j, X, Y, u = a; return f"({j}, ({X}, {Y}), {u})"
def AL(l): return "[" + ", ".join(A(a) for a in l) + "]"
def KL(L): return "[" + ", ".join("[" + ", ".join(str(key(a)) for a in l) + "]" for l in L) + "]"
sig = lambda j: {1: x, 2: y}.get(j, 0)
ext, _ = g["make"](sig)
o = ((0, 0, 0, 1),)
pre = ext(D, o)
chunks = [ext(I - D, p) for p in pre]
assert sum(chunks, []) == ext(I, o)
KS = "set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\n"
nm = f"{x}_{y}_{I}"; S = f"(sg {x} {y})"; O = "[upA 0 (0, 0)]"
out = ["import LoopEquality.CodeU", "", "namespace LoopEqualityProof", "",
"""theorem ext_add (σ : ℤ → ZMod 3) (k : ℤ) (m n : ℕ) (p : List Atom) :
    ext σ k (m + n) p = (ext σ k m p).flatMap (ext σ k n) := by
  induction m generalizing p with
  | zero => simp [ext]
  | succ m ih =>
    cases p with
    | nil => rw [show m + 1 + n = (m + n) + 1 by omega]; simp [ext]
    | cons h r =>
      rw [show m + 1 + n = (m + n) + 1 by omega]
      simp only [ext, List.flatMap_assoc]
      congr 1; funext x; split_ifs <;> simp [ih]
""",
KS + f"theorem spre_{nm} : ext {S} 0 {D} {O} = [" + ", ".join(AL(p) for p in pre) + "] := by decide +kernel", ""]
for c, (p, L) in enumerate(zip(pre, chunks)):
    out.append(KS + f"def SC_{nm}_{c} : List (List ℤ) := {KL(L)}")
    out.append(KS + f"theorem stab_{nm}_{c} : (ext {S} 0 {I - D} {AL(p)}).map (List.map keyZ) = SC_{nm}_{c} := by decide +kernel")
    out.append(KS + f"theorem snear_{nm}_{c} : ∀ l ∈ ext {S} 0 {I - D} {AL(p)}, ∀ w ∈ l, SmallP 100 w.2.1 := by decide +kernel")
n = len(pre)
out.append(f"def S20_{nm} : List (List ℤ) := " + " ++ ".join(f"SC_{nm}_{c}" for c in range(n)))
out.append(f"""theorem stab_{nm} : (ext {S} 0 {I} {O}).map (List.map keyZ) = S20_{nm} := by
  rw [show ({I} : ℕ) = {D} + {I - D} by norm_num, ext_add, spre_{nm}]
  simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil, List.map_append, """ + ", ".join(f"stab_{nm}_{c}" for c in range(n)) + f"""]
  simp only [S20_{nm}, List.append_assoc]
""")
out.append(f"""theorem snear_{nm} : ∀ l ∈ ext {S} 0 {I} {O}, ∀ w ∈ l, SmallP 100 w.2.1 := by
  rw [show ({I} : ℕ) = {D} + {I - D} by norm_num, ext_add, spre_{nm}]
  intro l hl
  simp only [List.flatMap_cons, List.flatMap_nil, List.append_nil, List.mem_append] at hl
  rcases hl with """ + " | ".join("h" for _ in range(n)) + "\n" + "\n".join(f"  · exact snear_{nm}_{c} l h" for c in range(n)) + "\n")
out += ["end LoopEqualityProof", ""]
open(sys.argv[2], "w").write("\n".join(out))
print(f"pattern {x},{y}, {I} edges, split at {D}: {n} prefixes, chunk sizes {[len(L) for L in chunks]}")
