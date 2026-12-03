# Splits the row chunk checks of Rows20A_x_y / Rows20W_x_y to one orbit representative per kernel declaration (3 Dec).
# con-ron at --jobs=1 measured a 12-representative chunk at 8.6 GB (far rows rA20) and 4.9-6.8 GB (combined root rows
# rWall20); Palomar's runner checks with 16 workers on 32 GB, so each declaration must stay near 1 GB. Each chunk lemma
# (rA20_x_y_c, rWall20_x_y_c) keeps its statement and is now assembled from the per-representative checks by simp.
# Usage: gen_rows20_split.py ORBITS20.lean IN.lean OUT.lean   (row values are read from IN; nothing is recomputed)
import re, sys
orbf, src, dst = sys.argv[1:4]
o = open(orbf).read()
REP = {}
for c in range(8):
    i = o.index(f"def orb20c{c} ")
    j = o.index("\ndef ", i + 1) if f"def orb20c{c+1} " in o else o.index("def orb20 ", i)
    body = o[i:j]
    REP[c] = re.findall(r"\n  \((\(\(-?\d+, -?\d+\), \(-?\d+, -?\d+\), \(-?\d+, -?\d+\), \(-?\d+, -?\d+\)\)), \[", body)
assert sum(len(v) for v in REP.values()) == 96, {k: len(v) for k, v in REP.items()}
s = open(src).read()
def items(t):  # top-level elements of a Lean list literal
    t = t.strip(); assert t[0] == "[" and t[-1] == "]"
    out, d, cur = [], 0, ""
    for ch in t[1:-1]:
        if ch == "[": d += 1
        if ch == "]": d -= 1
        if ch == "," and d == 0:
            out.append(cur.strip()); cur = ""
        else:
            cur += ch
    if cur.strip(): out.append(cur.strip())
    return out
W = "rWall20" in s
if W:
    pat = r"def (RWall20_(\d_\d)_(\d)) : List \(List \(List ℤ\)\) := (\[.*\])\n"
    thm = r"set_option maxHeartbeats 0 in\ntheorem (rWall20_\d_\d_\d) : orb20c(\d)\.map \(fun x => (rowAll T20_\d_\d WS20_\d_\d) x\.1\) = (RWall20_\d_\d_\d) := by\n  decide \+kernel\n"
else:
    pat = r"def (RA20_(\d_\d)_(\d)) : List \(List ℤ\) := (\[.*\])\n"
    thm = r"set_option maxHeartbeats 0 in\ntheorem (rA20_\d_\d_\d) : orb20c(\d)\.map \(fun x => (rowA20 T20_\d_\d) x\.1\) = (RA20_\d_\d_\d) := by\n  decide \+kernel\n"
LIT = {m.group(1): items(m.group(4)) for m in re.finditer(pat, s)}
assert len(LIT) == 8, len(LIT)
n = 0
def repl(m):
    global n
    name, c, fn, rhs = m.group(1), int(m.group(2)), m.group(3), m.group(4)
    rows = LIT[rhs]; reps = REP[c]; assert len(rows) == len(reps)
    out = []
    for i, (q, r) in enumerate(zip(reps, rows)):
        out.append(f"set_option maxHeartbeats 0 in\ntheorem {name}_{i} : {fn} {q} = {r} := by\n  decide +kernel\n")
        n += 1
    out.append(f"theorem {name} : orb20c{c}.map (fun x => {fn} x.1) = {rhs} := by\n  simp only [orb20c{c}, List.map_cons, List.map_nil, "
               + ", ".join(f"{name}_{i}" for i in range(len(reps))) + f", {rhs}]\n")
    return "\n".join(out)
s2, k = re.subn(thm, repl, s)
assert k == 8, k
s2 = s2.replace("checked chunk by chunk by the kernel", "checked by the kernel one orbit representative at a time")
open(dst, "w").write(s2)
print("wrote", dst, "per-representative checks:", n)
