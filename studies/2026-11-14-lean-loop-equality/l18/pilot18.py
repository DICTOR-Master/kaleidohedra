# Pilot for Data18 (30 Nov 2026, with Claude (Anthropic)): kernel time of one root weight (r = 8), one far meeting count
# (n = 8) and one completeness piece (candZ restricted to one i), through the key tables of ArcTable / CandTable.
# Writes Pilot18.lean: tables for the far stacking (letters b1, b2 at bilayers 1, 2) and the mirrored root stacking (a1, a2),
# lengths 2, 4, 6, each checked against ext once; then the three evaluations, timed by the profiler.
import sys, importlib.util
spec = importlib.util.spec_from_file_location("lt", sys.argv[1]); lt = importlib.util.module_from_spec(spec)
src = open(sys.argv[1]).read(); src = src[:src.index("LAW = {")]          # definitions only, no main loop
exec(compile(src, "law18_terms", "exec"), lt.__dict__)
out = sys.argv[2]
def key(a): j, x, y, u = a; return ((j * 512 + x) * 512 + y) * 2 + u
def table(sig, i):
    ext, _ = lt.make(sig)
    return [[key(a) for a in l] for l in ext(i, ((0, 0, 0, 1),))]
b1, b2, a1, a2 = 1, 2, 1, 2
sigF = lambda j: {1: b1, 2: b2}.get(j, 0); sigR = lambda j: {1: a1, 2: a2}.get(j, 0)
extF, arcsF = lt.make(sigF)
Z = sorted(lt.classes(extF, 8, [2, 4, 6]), key=lambda S: sorted(S))
S = sorted(Z[len(Z) // 2]); print("shape", S, "of", len(Z))
L = ["import LoopEquality.CandTable", "import LoopEquality.Data16", "namespace LoopEqualityProof", "namespace Pilot18",
     "def sg (x y : ZMod 3) (j : ℤ) : ZMod 3 := if j = 1 then x else if j = 2 then y else 0"]
for name, sig, (x, y) in (("F", sigF, (b1, b2)), ("R", sigR, (a1, a2))):
    for i in (2, 4, 6):
        T = table(sig, i)
        L.append(f"set_option maxHeartbeats 0 in\ndef T{name}{i} : List (List ℤ) := [" + ", ".join("[" + ", ".join(map(str, l)) + "]" for l in T) + "]")
        L.append(f"-- {len(T)} paths")
        L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\ntheorem tab{name}{i} : (ext (sg {x} {y}) 0 {i} [upA 0 (0, 0)]).map (List.map keyZ) = T{name}{i} := by decide +kernel")
    L.append(f"def T{name} (i : ℕ) : List (List ℤ) := if i = 2 then T{name}2 else if i = 4 then T{name}4 else T{name}6")
p = lambda q: "(%d, %d)" % q
m = f"{p(S[0])} {p(S[1])} {p(S[2])} {p(S[3])}"
v = "(0, (0, 0), 0)"
L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\ntheorem wr8 : wRootGZ 0 TR [2, 4, 6] 8 {m} (mirA {v}) = wRootGZ 0 TR [2, 4, 6] 8 {m} (mirA {v}) := by decide +kernel")
L.append(f"#eval wRootGZ 0 TR [2, 4, 6] 8 {m} (mirA {v})")
L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\ntheorem mf8 : 0 ≤ meetGZ 0 TF [2, 4, 6] 8 {m} := by decide +kernel")
L.append(f"set_option maxRecDepth 100000 in\nset_option maxHeartbeats 0 in\ntheorem cand2 : 0 ≤ (candZ TF [2] 8).length := by decide +kernel")
L.append(f"#eval (candZ TF [2] 8).length")
L.append("end Pilot18\nend LoopEqualityProof\n")
open(out, "w").write("\n".join(L))
print("FINAL ok" if len(Z) > 100 else "FINAL FAIL (unexpected class count)")
