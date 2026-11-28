# Pilot for Theorem 5 (b): is a Nat-coded evaluator much faster in Lean's kernel than the generic one? (28 Nov 2026,
# with Claude (Anthropic)). Reads the 102 far checks of Data16.lean (aF4 (sigF b) 0 (0, 0) m = V) and writes
# PilotNat.lean: the same 102 values computed by aF4N (atoms as Nat keys, coordinates offset by 129 = 3 * 43, sites by
# Nat % 3, neighbours generated directly). Control: every value must equal Data16's (the kernel checks it); the timing is
# compared with the 102 s of the af checks alone (job l18-split16). No proofs yet: speed and agreement only.
import re, sys
src, out = sys.argv[1], sys.argv[2]
rows = re.findall(r'^theorem (af_\w+) : aF4 \(sigF (\d)\) 0 \(0, 0\) (\(.*\)) = (-?\d+) := by decide \+kernel$',
                  open(src).read(), re.M)
assert len(rows) == 102, len(rows)
def pt(s): return [tuple(map(int, p)) for p in re.findall(r'\((-?\d+), (-?\d+)\)', s)]
O, J = 129, 16
H = r'''import Mathlib.Data.List.ProdSigma
/-! Pilot (not part of the entry): Nat-coded far evaluation at l = 16, against Data16's 102 values. -/
namespace PilotNat
-- key of atom (j, (x, y), u): ((j' * 512 + x') * 512 + y') * 2 + u, with j' = j + 16, x' = x + 129, y' = y + 129
def key (j x y u : Nat) : Nat := ((j * 512 + x) * 512 + y) * 2 + u
def kj (a : Nat) : Nat := a / 2 / 512 / 512
def kx (a : Nat) : Nat := a / 2 / 512 % 512
def ky (a : Nat) : Nat := a / 2 % 512
def ku (a : Nat) : Nat := a % 2
-- short vectors, each as (dx + 2, dy + 2)
def sv : List (Nat × Nat) := [(3, 3), (0, 3), (3, 0), (1, 1), (4, 1), (1, 4)]
def site (sg : Nat → Nat) (j x y : Nat) : Bool := x % 3 == sg j && y % 3 == sg j
-- neighbours of a site a of the stacking with letters sg
def nb (sg : Nat → Nat) (a : Nat) : List Nat :=
  let j := kj a; let x := kx a; let y := ky a
  key j x y (1 - ku a) ::
  (if ku a == 1 then
     (sv.map (fun d => (x + d.1 - 2, y + d.2 - 2))).filter (fun p => site sg (j + 1) p.1 p.2) |>.map (fun p => key (j + 1) p.1 p.2 0)
   else
     (sv.map (fun d => (x + 2 - d.1, y + 2 - d.2))).filter (fun p => site sg (j - 1) p.1 p.2) |>.map (fun p => key (j - 1) p.1 p.2 1))
def far (a : Nat) : Bool := kj a > 16 || (kj a == 16 && ku a == 1)
def ext (sg : Nat → Nat) : Nat → List Nat → List (List Nat)
  | 0, p => [p]
  | _ + 1, [] => []
  | n + 1, h :: r => (nb sg h).flatMap (fun x => if far x && !((h :: r).contains x) then ext sg n (x :: h :: r) else [])
def up (x y : Int) : Nat := key 16 (x + 129).toNat (y + 129).toNat 1
def arcs (sg : Nat → Nat) (a b : Int × Int) (i : Nat) : List (List Nat) :=
  (ext sg i [up b.1 b.2]).filter (fun l => l.head? == some (up a.1 a.2))
def disj (l₁ l₂ : List Nat) : Bool := l₁.all (fun w => !(l₂.contains w))
def meet (sg : Nat → Nat) (a b c d : Int × Int) : Int :=
  ([2, 4].map (fun i => ((((arcs sg a b i) ×ˢ (arcs sg c d (6 - i))).filter (fun x => !disj x.1 x.2)).length : Int))).sum
def ng (p : Int × Int) : Int × Int := (-p.1, -p.2)
def aF (sg : Nat → Nat) (m : (Int × Int) × (Int × Int) × (Int × Int) × (Int × Int)) : Int :=
  meet sg (ng m.1) (ng m.2.1) (ng m.2.2.1) (ng m.2.2.2) - meet sg m.1 m.2.1 m.2.2.1 m.2.2.2
def sgF (b : Nat) (j : Nat) : Nat := if j == 17 then b else 0
'''
L = [H]
for nm, b, m, v in rows:
    p = pt(m)
    ms = "(" + ", ".join("(%d, %d)" % q for q in p) + ")"
    L.append(f"theorem {nm} : aF (sgF {b}) {ms} = {v} := by decide +kernel")
L.append("end PilotNat\n")
open(out, 'w').write("\n".join(L))
print("wrote", out, len(rows), "checks; FINAL ok")
