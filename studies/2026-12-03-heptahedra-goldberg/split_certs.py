#!/usr/bin/env python3
"""Split the heavy kernel certificates of the #126 entry into block declarations (4 Dec 2026).

con-ron alone (--jobs=1) measured: isoD3_check > 12 GB, dod_check 11.6 GB, isoD2_check 7.7 GB, pg540_eq 7.7 GB,
pg960_eq 5.5 GB, isoD1_check 3.9 GB, isoI3_check 2.9 GB; at 16 workers the comparator needs about 16 x largest + 4-5 GB.
Statements of the split theorems are unchanged; each is now proved from block theorems (each `decide +kernel`).
Usage: split_certs.py <entry>/DictoHeptahedra  (edits Builds.lean and Iso.lean in place)."""
import sys, pathlib

D = pathlib.Path(sys.argv[1])

def blocks(name, total, size, fn):
    out = []
    n = (total + size - 1) // size
    for k in range(n):
        out.append(f"theorem {name}_b{k} : (List.range' ({k} * {size}) {size}).all {fn} = true := by decide +kernel\n")
    return out, n

def combine(n, size, total_expr, blk):
    cases = "\n".join(f"    · exact {blk}_b{k}" for k in range(n))
    return (f"  all_range_of_blocks _ ({total_expr}) {size} (by norm_num) fun j hj => by\n"
            f"    have hj' : j < {n} := by first | omega | (norm_num at hj; omega)\n"
            f"    interval_cases j\n{cases}\n")

# --- Builds.lean: dod_check by blocks of 5 cones (a local copy of the block lemma: IsoDefs imports Builds)
b = (D / "Builds.lean").read_text()
old = "theorem dod_check : checkBuild dodData 60 = true := by decide +kernel\n"
assert b.count(old) == 1
row = ("(fun t => chkInd dodData t && chkInj dodData t && (List.range 3).all (chkWall dodData 60 t) &&\n"
       "    (List.range 60).all (chkSep dodData t))")
lemma = '''/-- A check over `0, …, N - 1` from checks over blocks of length `B` (each block its own declaration). -/
lemma all_range_of_blocks (f : ℕ → Bool) (N B : ℕ) (hB : 0 < B)
    (h : ∀ j, j * B < N → (List.range' (j * B) B).all f = true) : (List.range N).all f = true := by
  rw [List.all_eq_true]
  intro t ht
  rw [List.mem_range] at ht
  have hj := h (t / B) (lt_of_le_of_lt (Nat.div_mul_le_self t B) ht)
  rw [List.all_eq_true] at hj
  exact hj t (List.mem_range'_1.mpr ⟨Nat.div_mul_le_self t B, by have := Nat.lt_div_mul_add (a := t) hB; omega⟩)

'''
bl, n = blocks("dod_check", 60, 5, row)
new = (lemma + "/-- The certificates of the dodecahedron build, five cones per declaration. -/\n" + "\n".join(bl) + "\n"
       + "theorem dod_check : checkBuild dodData 60 = true := by\n  unfold checkBuild\n  exact\n"
       + "\n".join("  " + l for l in combine(n, 5, "60", "dod_check").splitlines()) + "\n")
b = b.replace(old, new)
(D / "Builds.lean").write_text(b)

# --- IsoDefs.lean already has all_range_of_blocks; drop it there would clash: rename the Builds copy if IsoDefs has it
idefs = (D / "IsoDefs.lean").read_text()
if "lemma all_range_of_blocks" in idefs:
    b = (D / "Builds.lean").read_text()
    b = b.replace("lemma all_range_of_blocks (f", "lemma all_range_of_blocks_b (f").replace(
        "  all_range_of_blocks _ (60) 5", "  all_range_of_blocks_b _ (60) 5")
    (D / "Builds.lean").write_text(b)

# --- Iso.lean: isoI3, isoD1, isoD2, isoD3 by blocks of 40 members; pg540_eq, pg960_eq by blocks of 60 list entries
s = (D / "Iso.lean").read_text()

def iso(name, data, N, d, M, gp, pi, piinv, size=40):
    global s
    head = f"theorem {name} : isoOk {data} {N} {d} (by norm_num) ({N} * ({d} + 1) ^ 2) {gp} {pi} {piinv} = true := by\n  decide +kernel\n"
    assert s.count(head) == 1, name
    fn = f"(isoT {data} {N} {d} (by norm_num) ({N} * ({d} + 1) ^ 2) {gp} {pi} {piinv})"
    bl, n = blocks(name, M, size, fn)
    new = ("\n".join(bl) + "\n" + f"theorem {name} : isoOk {data} {N} {d} (by norm_num) ({N} * ({d} + 1) ^ 2) {gp} {pi} {piinv} = true := by\n  unfold isoOk\n  exact\n"
           + "\n".join("  " + l for l in combine(n, size, f"{N} * ({d} + 1) ^ 2", name).splitlines()) + "\n")
    s = s.replace(head, new)

iso("isoD1_check", "dodData", 60, 1, 240, "tiPoly.chNbrs", "piD1", "piInvD1")
iso("isoI3_check", "icoData", 20, 3, 320, "pgT320.nbrs", "piI3", "piInvI3")
iso("isoD2_check", "dodData", 60, 2, 540, "pgT540.nbrs", "piD2", "piInvD2", size=45)
iso("isoD3_check", "dodData", 60, 3, 960, "pgT960.nbrs", "piD3", "piInvD3")

pglemma = '''/-- A list equality from its length and blocks of entries (each block its own declaration). -/
lemma list_eq_of_blocks (L L' : List (List ℕ)) (B : ℕ) (hB : 0 < B) (hlen : L.length = L'.length)
    (h : ∀ j, j * B < L'.length →
      (List.range' (j * B) B).all (fun i => decide (L.getD i [] = L'.getD i [])) = true) : L = L' := by
  have hall := all_range_of_blocks (fun i => decide (L.getD i [] = L'.getD i [])) L'.length B hB h
  rw [List.all_eq_true] at hall
  apply List.ext_getElem hlen
  intro i h1 h2
  have hi := hall i (List.mem_range.mpr h2)
  simp only [decide_eq_true_eq] at hi
  simpa [List.getD_eq_getElem?_getD, List.getElem?_eq_getElem h1, List.getElem?_eq_getElem h2] using hi

lemma pg_eq_of_parts (G H : PG) (hn : G.n = H.n) (hnb : G.nb = H.nb) (hf : G.faces = H.faces) : G = H := by
  cases G; cases H; simp_all

'''

def pg(name, lhs, rhs, nbN, fN, size=20):
    global s
    head = f"theorem {name} : {lhs} = {rhs} := by decide +kernel\n"
    assert s.count(head) == 1, name
    parts = []
    out = []
    for comp, total in (("nb", nbN), ("faces", fN)):
        fn = f"(fun i => decide (({lhs}).{comp}.getD i [] = {rhs}.{comp}.getD i []))"
        bl, n = blocks(f"{name}_{comp}", total, size, fn)
        out += bl
        out.append(f"theorem {name}_{comp}_len : ({lhs}).{comp}.length = {rhs}.{comp}.length := by decide +kernel\n")
        out.append(f"theorem {name}_{comp}_len' : {rhs}.{comp}.length = {total} := by decide +kernel\n")
        out.append(f"theorem {name}_{comp} : ({lhs}).{comp} = {rhs}.{comp} :=\n"
                   f"  list_eq_of_blocks _ _ {size} (by norm_num) {name}_{comp}_len fun j hj => by\n"
                   f"    rw [{name}_{comp}_len'] at hj\n"
                   f"    have hj' : j < {n} := by omega\n"
                   f"    interval_cases j\n" + "\n".join(f"    · exact {name}_{comp}_b{k}" for k in range(n)) + "\n")
    out.append(f"theorem {name}_n : ({lhs}).n = {rhs}.n := by decide +kernel\n")
    out.append(f"theorem {name} : {lhs} = {rhs} :=\n  pg_eq_of_parts _ _ {name}_n {name}_nb {name}_faces\n")
    s = s.replace(head, "\n".join(out))

pg("pg960_eq", "PG.chamfer pgT240", "pgT960", 960, 482)
pg("pg540_eq", "PG.leapfrog pgT180", "pgT540", 540, 272)
anchor = "theorem pg20_eq : dodPG = pgT20 := by decide +kernel\n"
assert s.count(anchor) == 1
s = s.replace(anchor, pglemma + anchor)
(D / "Iso.lean").write_text(s)
print("split written")
