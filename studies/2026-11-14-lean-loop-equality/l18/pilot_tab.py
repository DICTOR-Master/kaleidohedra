# Pilot 2 for Theorem 5 (b) (28 Nov 2026, with Claude (Anthropic)): far arcs enumerated ONCE per (letter, length) from the
# origin, written as literal tables grouped by end point; each far check reads the tables (translated by its start point)
# instead of re-enumerating. Writes PilotTab.lean: (1) tab_ok_b_i: the literal table equals the Nat-coded enumerator's output
# (one kernel evaluation per table); (2) the 102 far values of Data16 from the tables. Control: every value must equal
# Data16's; a changed value must be rejected. Timing compared with pilot 1 (25.5 s) and the current af checks (102 s).
import re, sys
src, out = sys.argv[1], sys.argv[2]
rows = re.findall(r'^theorem (af_\w+) : aF4 \(sigF (\d)\) 0 \(0, 0\) (\(.*\)) = (-?\d+) := by decide \+kernel$',
                  open(src).read(), re.M)
assert len(rows) == 102
def pt(s): return [tuple(map(int, p)) for p in re.findall(r'\((-?\d+), (-?\d+)\)', s)]
SV = [(1, 1), (-2, 1), (1, -2), (-1, -1), (2, -1), (-1, 2)]
def sg(b, j): return b if j == 1 else 0
def site(b, j, x, y): return x % 3 == sg(b, j) and y % 3 == sg(b, j)
def nb(b, a):
    j, x, y, u = a
    out = [(j, x, y, 1 - u)]
    if u == 1: out += [(j + 1, x + dx, y + dy, 0) for dx, dy in SV if site(b, j + 1, x + dx, y + dy)]
    else: out += [(j - 1, x - dx, y - dy, 1) for dx, dy in SV if site(b, j - 1, x - dx, y - dy)]
    return out
def far(a): return a[0] > 0 or (a[0] == 0 and a[3] == 1)
def ext(b, n, p):
    if n == 0: return [p]
    return [l for x in nb(b, p[0]) if far(x) and x not in p for l in ext(b, n - 1, [x] + p)]
def key(a): j, x, y, u = a; return (((j + 16) * 512 + x + 129) * 512 + y + 129) * 2 + u
ORG = (0, 0, 0, 1)
TAB = {}
for b in (1, 2):
    for i in (2, 4):
        ends = {}
        for l in ext(b, i, [ORG]):
            h = l[0]
            if h[0] == 0 and h[3] == 1: ends.setdefault((h[1], h[2]), []).append([key(a) for a in l])
        TAB[b, i] = ends
H = open(sys.argv[3]).read()   # PilotNat header (definitions of pilot 1)
H = H[:H.index('theorem ')]
L = [H, '''-- arcs from the origin, all end points: the enumerator's own list (checked against the table below)
def rawArcs (sg : Nat → Nat) (i : Nat) : List (List Nat) := (ext sg i [up 0 0]).filter (fun l => kj l.head!.succ.pred == 16 && ku l.head! == 1)
def shiftK (dx dy : Int) (k : Nat) : Nat := ((k : Int) + 1024 * dx + 2 * dy).toNat
def look (T : List ((Int × Int) × List (List Nat))) (e : Int × Int) : List (List Nat) :=
  match T.find? (fun z => z.1 == e) with | some z => z.2 | none => []
def arcsT (T : List ((Int × Int) × List (List Nat))) (a b : Int × Int) : List (List Nat) :=
  (look T (a.1 - b.1, a.2 - b.2)).map (fun l => l.map (shiftK b.1 b.2))
def meetT (T2 T4 : List ((Int × Int) × List (List Nat))) (a b c d : Int × Int) : Int :=
  ((((arcsT T2 a b) ×ˢ (arcsT T4 c d)).filter (fun x => !disj x.1 x.2)).length : Int) +
  ((((arcsT T4 a b) ×ˢ (arcsT T2 c d)).filter (fun x => !disj x.1 x.2)).length : Int)
def aFT (T2 T4 : List ((Int × Int) × List (List Nat))) (m : (Int × Int) × (Int × Int) × (Int × Int) × (Int × Int)) : Int :=
  meetT T2 T4 (ng m.1) (ng m.2.1) (ng m.2.2.1) (ng m.2.2.2) - meetT T2 T4 m.1 m.2.1 m.2.2.1 m.2.2.2
''']
for (b, i), ends in TAB.items():
    ents = ",\n  ".join("((%d, %d), [%s])" % (e[0], e[1], ", ".join("[" + ", ".join(map(str, l)) + "]" for l in ls))
                        for e, ls in sorted(ends.items()))
    L.append(f"def T_{b}_{i} : List ((Int × Int) × List (List Nat)) := [\n  {ents}]")
    flat = [l for e, ls in sorted(ends.items()) for l in ls]
    L.append(f"-- {len(flat)} arcs, {len(ends)} end points")
    L.append(f"theorem tab_ok_{b}_{i} : (T_{b}_{i}.flatMap (fun z => z.2)).length = (rawArcs (sgF {b}) {i}).length ∧ "
             f"(T_{b}_{i}.flatMap (fun z => z.2)).all (fun l => (rawArcs (sgF {b}) {i}).contains l) := by decide +kernel")
for nm, b, m, v in rows:
    p = pt(m); ms = "(" + ", ".join("(%d, %d)" % q for q in p) + ")"
    L.append(f"theorem {nm} : aFT T_{b}_2 T_{b}_4 {ms} = {v} := by decide +kernel")
L.append("end PilotNat\n")
open(out, 'w').write("\n".join(L))
print("tables", {k: sum(map(len, v.values())) for k, v in TAB.items()}, "; FINAL ok")
