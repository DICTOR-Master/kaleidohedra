"""Writes the Lean text for every wall (#136): the definitions block (Statement = Challenge, verbatim), the data and the
per-wall proofs of the s and t families. Input: walls.json from walls_gen.py (same machine)."""
import json, sys, sympy as sp
J = json.load(open(sys.argv[1])); outdir = sys.argv[2]
s5 = sp.sqrt(5)

def tri_list(T, n):
    return "[" + ", ".join(f"({a}, {b}, {c})" for a, b, c in T) + "]"

def rl(x):  # real entry, Lean
    x = sp.nsimplify(sp.sympify(x))
    return str(x).replace("sqrt(5)", "√5").replace("**", "^")

def vec(v): return "![" + ", ".join(v) + "]"

def z5(x, D):
    e = sp.expand(sp.nsimplify(sp.sympify(x)) * D)
    b = e.coeff(s5); a = sp.simplify(e - b * s5)
    assert a.is_integer and sp.sympify(b).is_integer, (x, D)
    return f"({int(a)}, {int(b)})"

T = {k: [tuple(t) for t in J[k]["tris"]] for k in ["tetra", "octa", "cube", "cuboct", "dodeca"]}
tetra = [["1", "1", "1"], ["1", "-1", "-1"], ["-1", "1", "-1"], ["-1", "-1", "1"]]
octa = [["1", "0", "0"], ["-1", "0", "0"], ["0", "1", "0"], ["0", "-1", "0"], ["0", "0", "1"], ["0", "0", "-1"]]
corners = [[str(x), str(y), str(z)] for x in (1, -1) for y in (1, -1) for z in (1, -1)]
cubeS = corners + [["s", "0", "0"], ["-s", "0", "0"], ["0", "s", "0"], ["0", "-s", "0"], ["0", "0", "s"], ["0", "0", "-s"]]
jit = []
for a, b in [(1, 1), (1, -1), (-1, 1), (-1, -1)]: jit.append(["0", str(a), ("t" if b > 0 else "-t")])
for a, b in [(1, 1), (1, -1), (-1, 1), (-1, -1)]: jit.append([("t" if a > 0 else "-t"), "0", str(b)])
for a, b in [(1, 1), (1, -1), (-1, 1), (-1, -1)]: jit.append([str(a), ("t" if b > 0 else "-t"), "0"])
dod = J["dodeca_pts"]

def vecs(P): return "![" + ",\n    ".join(vec(v) for v in P) + "]"

defs = f'''namespace Walls

open Seams

variable {{n : ℕ}}

/-- The corner of an oriented triangle opposite its directed edge `a → b`, if it has that edge. -/
def apex (a b : Fin n) : Fin n × Fin n × Fin n → Option (Fin n)
  | ⟨x, y, z⟩ => if x = a ∧ y = b then some z else if y = a ∧ z = b then some x else if z = a ∧ x = b then some y else none

/-- The walls of a surface of oriented triangles, one for each edge `a < b`: `(a, b, c, d)`, with `c` the third corner of
the triangle on this side and `d` that of the triangle across. -/
def walls (T : List (Fin n × Fin n × Fin n)) : List (Fin n × Fin n × Fin n × Fin n) :=
  T.flatMap fun ⟨x, y, z⟩ => [(x, y, z), (y, z, x), (z, x, y)].filterMap fun ⟨a, b, c⟩ =>
    if a < b then ((T.filterMap (apex b a)).head?).map fun d => (a, b, c, d) else none

/-- A closed surface: every directed edge of every triangle is met exactly once the other way. -/
def closed (T : List (Fin n × Fin n × Fin n)) : Bool :=
  T.all fun ⟨x, y, z⟩ => [(x, y), (y, z), (z, x)].all fun ⟨a, b⟩ => (T.filterMap (apex b a)).length == 1

/-- The lattice continues across the wall `w` of the parent with corners `p`. -/
def Tie (p : Fin n → Fin 3 → ℝ) (w : Fin n × Fin n × Fin n × Fin n) : Prop :=
  SameLattice (p w.1) (p w.2.1) (p w.2.2.1) (p w.2.2.2)

/-- The wall `w` is a seam both ways: neither sector's lattice holds the other's far corner. -/
def Break (p : Fin n → Fin 3 → ℝ) (w : Fin n × Fin n × Fin n × Fin n) : Prop :=
  Seam (p w.1) (p w.2.1) (p w.2.2.1) (p w.2.2.2) ∧ Seam (p w.1) (p w.2.1) (p w.2.2.2) (p w.2.2.1)

/-- The tetrahedron. -/
def tetra : Fin 4 → Fin 3 → ℝ := {vecs(tetra)}

def tetraTris : List (Fin 4 × Fin 4 × Fin 4) := {tri_list(T["tetra"], 4)}

/-- The octahedron. -/
def octa : Fin 6 → Fin 3 → ℝ := {vecs(octa)}

def octaTris : List (Fin 6 × Fin 6 × Fin 6) := {tri_list(T["octa"], 6)}

/-- The cube's corners `0 … 7` and its face centres `8 … 13` moved out to distance `s`: `s = 1` the cube coned from its
face centres, `s = 2` the rhombic dodecahedron. -/
def cubeS (s : ℝ) : Fin 14 → Fin 3 → ℝ := {vecs(cubeS)}

def cubeTris : List (Fin 14 × Fin 14 × Fin 14) := {tri_list(T["cube"], 14)}

/-- Fuller's movement: corners `(0, ±1, ±t)` and cyclic shifts, each square split along Fuller's diagonal; `t = 1` the
cuboctahedron, `t = φ` the icosahedron. -/
def jit (t : ℝ) : Fin 12 → Fin 3 → ℝ := {vecs(jit)}

def jitTris : List (Fin 12 × Fin 12 × Fin 12) := {tri_list(T["cuboct"], 12)}

/-- The dodecahedron: corners `0 … 19`, face centres `20 … 31`. -/
noncomputable def dodeca : Fin 32 → Fin 3 → ℝ := {vecs([[rl(x) for x in q] for q in dod])}

def dodecaTris : List (Fin 32 × Fin 32 × Fin 32) := {tri_list(T["dodeca"], 32)}

end Walls
'''
open(f"{outdir}/defs.lean", "w").write(defs)

# Z5 data
def z5vecs(P, D, sub=None):
    rows = []
    for v in P:
        rows.append("![" + ", ".join(z5((sub(x) if sub else x), D) for x in v) + "]")
    return "![" + ",\n    ".join(rows) + "]"
phi = (1 + s5) / 2
data = {
 "tetra5": (z5vecs(tetra, 1), 1, 4), "octa5": (z5vecs(octa, 1), 1, 6),
 "cube5": (z5vecs(cubeS, 1, lambda x: sp.sympify(x).subs(sp.Symbol('s'), 1)), 1, 14),
 "rd5": (z5vecs(cubeS, 1, lambda x: sp.sympify(x).subs(sp.Symbol('s'), 2)), 1, 14),
 "cuboct5": (z5vecs(jit, 1, lambda x: sp.sympify(x).subs(sp.Symbol('t'), 1)), 1, 12),
 "ico5": (z5vecs(jit, 2, lambda x: sp.sympify(x).subs(sp.Symbol('t'), phi)), 2, 12),
 "dodeca5": (z5vecs(dod, 10), 10, 32)}
txt = ""
for k, (v, D, n) in data.items():
    txt += f"def {k} : Fin {n} → Fin 3 → Z5 := {v}\n\n"
open(f"{outdir}/data.lean", "w").write(txt)

# family proofs
def fam(name, key, wallsname, p, n):
    W = [tuple(w) for w in J[key]["walls"]]
    H = J[name]
    lines = []
    for w, h in zip(W, H):
        ri, sig, eps, sxy, szz = h
        sig = "![" + ", ".join(str(x) for x in sig) + "]"
        eps = "![" + ", ".join("true" if e else "false" for e in eps) + "]"
        term = f"brk_of (σ := {sig}) (ε := {eps}) (by decide) r{ri} (by V) (by V) (by V) (by V)"
        if szz: term = f"brk_zz ({term})"
        if sxy: term = f"brk_xy ({term})"
        lines.append(f"  · exact {term}")
    pat = " | ".join(["rfl"] * len(W))
    lst = "[" + ", ".join(f"({a}, {b}, {c}, {d})" for a, b, c, d in W) + "]"
    return f"""  have hW : walls {wallsname} = {lst} := by decide +kernel
  intro w hw
  rw [hW] at hw
  simp only [List.mem_cons, List.not_mem_nil, or_false] at hw
  rcases hw with {pat}
""" + "\n".join(lines) + "\n"
open(f"{outdir}/sfam.lean", "w").write(fam("sfam", "cube", "cubeTris", "cubeS s", 14))
open(f"{outdir}/tfam.lean", "w").write(fam("tfam", "cuboct", "jitTris", "jit t", 12))
print("written", len(defs.splitlines()), "def lines")
