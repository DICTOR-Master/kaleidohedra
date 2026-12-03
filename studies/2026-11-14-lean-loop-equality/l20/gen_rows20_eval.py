# Milestone 5c (1 Dec 2026, DICTO "continue milestone 5c"; with Claude (Anthropic)): writes a Lean file that prints, by Lean's own
# evaluator, the length-20 rows of every orbit representative of orb20: rowA20 for the 4 far patterns and rowW20 for the
# 4 root patterns x 5 site kinds, chunk by chunk (orb20c0..c7), and the orbit sizes. gen_rows20.py turns them into kernel checks.
import sys
OUT = sys.argv[1]
PAT = [(1, 0), (1, 2), (2, 0), (2, 1)]
KINDS = [(0, 0), (-1, 0), (-1, 1), (-2, 0), (-2, 1)]
L = ["import LoopEquality.Val20", "import LoopEquality.Orbits20", "import LoopEquality.Law18b", "open LoopEqualityProof", ""]
L.append('#eval IO.println s!"SIZES {orb20.map (fun x => x.2.length)}"')
for c in range(8):
    for x, y in PAT:
        L.append(f'#eval IO.println s!"A {x}_{y} {c} {{orb20c{c}.map (fun x => rowA20 T20_{x}_{y} x.1)}}"')
        for j, u in KINDS:
            L.append(f'#eval IO.println s!"W {x}_{y} {j} {u} {c} {{orb20c{c}.map (fun x => rowW20 T20_{x}_{y} (mirA (repA {x} {y} ({j}) {u})) x.1)}}"')
open(OUT, "w").write("\n".join(L) + "\n")
print("wrote", len(L), "lines")
