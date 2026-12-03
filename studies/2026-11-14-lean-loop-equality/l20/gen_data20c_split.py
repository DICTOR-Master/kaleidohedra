# Splits the completeness chunk checks k20_* of Data20C_x_y.lean so that no kernel declaration has more than BUD candidate
# quadruples (3 Dec). con-ron at --jobs=1 needs about 2.2 MB per candidate (k20_2_1_10_6_9: 1800 candidates, 4.0 GB);
# Palomar's runner checks with 16 workers on 32 GB, so each declaration must stay near 1 GB. A chunk
# `A.all (fun z₁ => (pieceS B z₁).all (okT ZT20)) = true` becomes pieces over consecutive runs of A (List.take / drop,
# so no new data), joined by all_split (Data20C.lean). Statements of k20_* are unchanged.
# Usage: gen_data20c_split.py IN.lean OUT.lean [BUD]
import re, sys
src, dst = sys.argv[1], sys.argv[2]
BUD = int(sys.argv[3]) if len(sys.argv) > 3 else 450
def kj(z): return (z + 262144) // 524288
def ku(z): return (z - kj(z) * 524288) % 2
s = open(src).read()
FC = {m.group(1): eval(m.group(2)) for m in re.finditer(r"def (FC20_\w+) : List \(List ℤ\) := (\[.*\])\n", s)}
npieces = 0; worst = 0
def repl(m):
    global npieces, worst
    name, a, b = m.group(1), m.group(2), m.group(3)
    A, B = FC[a], FC[b]
    cost = [sum(1 for z2 in B for x in z1 for y in z2 if kj(x) == kj(y) and ku(x) == ku(y)) for z1 in A]
    groups, cur, acc = [], [], 0
    for c in cost:
        if cur and acc + c > BUD:
            groups.append(cur); cur, acc = [], 0
        cur.append(c); acc += c
    groups.append(cur)
    worst = max(worst, max(sum(g) for g in groups))
    f = f"(fun z₁ => (pieceS {b} z₁).all (okT ZT20))"
    if len(groups) == 1:
        npieces += 1
        return m.group(0)
    out = []; base = a; names = []
    for gi, g in enumerate(groups):
        t = len(g)
        lst = f"({base}).take {t}" if gi < len(groups) - 1 else base
        out.append(f"theorem {name}_p{gi} : ({lst}).all {f} = true := by decide +kernel\n")
        names.append((gi, t, base))
        base = f"({base}).drop {t}"
        npieces += 1
    # all_split l t h1 h2 : l.all f = true, nested from the last piece back
    proof = f"{name}_p{len(groups) - 1}"
    for gi, t, bs in reversed(names[:-1]):
        proof = f"all_split ({bs}) {t} {name}_p{gi} ({proof})"
    out.append(f"theorem {name} : {a}.all {f} = true :=\n  {proof}\n")
    return "\n".join(out)
s2, k = re.subn(r"theorem (k20_\w+) : (FC20_\w+)\.all \(fun z₁ => \(pieceS (FC20_\w+) z₁\)\.all \(okT ZT20\)\) = true := by decide \+kernel\n", repl, s)
open(dst, "w").write(s2)
print("wrote", dst, "chunks", k, "declarations", npieces, "largest piece (candidates)", worst)
