module

public import Mathlib
public import LoopEquality.Val20

@[expose] public section

/-!
# Root rows of several site kinds at once

`rowW20 TR w q` reads, for each of the nine (matching, side) pairs of the shape `q`, the disjoint pairs of arcs from the
table and counts the atoms of the kind of `w` on them. The pairs do not depend on `w`, so `rowAll TR ws q` computes them
once (`prs9`) and counts for every site kind in `ws`; `rowAll_eq`: it is the list of the rows `rowW20 TR w q`. The kernel
then checks the rows of the five site kinds of a letter pattern in one pass instead of five.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

/-- The disjoint arc pairs of a matching `m` with a root side of `n` edges, one list per first-arc length. -/
def prsZ (TR : ℕ → List (List ℤ)) (n : ℕ) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List (List (List ℤ × List ℤ)) :=
  (Ls20 n).map (fun i => ((arcsZ 0 (TR i) m.1 m.2.1) ×ˢ (arcsZ 0 (TR (n - i)) m.2.2.1 m.2.2.2)).filter
    (fun x => disjZ x.1 x.2))

/-- The count of atoms of the kind of `w` over such pairs. -/
def cntZ (w : Atom) (P : List (List (List ℤ × List ℤ))) : ℤ :=
  (P.map (fun l => (l.map (fun x => ((x.1 ++ x.2).countP (typZ w) : ℤ))).sum)).sum

/-- The pairs of the nine (matching, side) combinations of a shape, in the order of `rowW20`. -/
def prs9 (TR : ℕ → List (List ℤ)) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List (List (List (List ℤ × List ℤ))) :=
  let m₁ := (q.1, q.2.1, q.2.2.1, q.2.2.2); let m₂ := (q.1, q.2.2.1, q.2.1, q.2.2.2)
  let m₃ := (q.1, q.2.2.2, q.2.1, q.2.2.1)
  [prsZ TR 6 m₁, prsZ TR 6 m₂, prsZ TR 6 m₃, prsZ TR 8 m₁, prsZ TR 8 m₂, prsZ TR 8 m₃, prsZ TR 10 m₁, prsZ TR 10 m₂,
    prsZ TR 10 m₃]

/-- The root rows of one shape for the site kinds `ws`, with the arc pairs computed once. -/
def rowAll (TR : ℕ → List (List ℤ)) (ws : List Atom) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) : List (List ℤ) :=
  let P := prs9 TR q
  ws.map (fun w => P.map (cntZ w))

theorem wZ20_eq (TR : ℕ → List (List ℤ)) (w : Atom) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) :
    wZ20 TR w m n = cntZ w (prsZ TR n m) := by
  simp [wZ20, wRootGZ, cntZ, prsZ, List.map_map, Function.comp_def]

theorem rowW20_eq (TR : ℕ → List (List ℤ)) (w : Atom) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :
    rowW20 TR w q = (prs9 TR q).map (cntZ w) := by
  simp [rowW20, prs9, wZ20_eq]

/-- **The combined rows are the rows of the single kinds.** -/
theorem rowAll_eq (TR : ℕ → List (List ℤ)) (ws : List Atom) (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :
    rowAll TR ws q = ws.map (fun w => rowW20 TR w q) := by
  simp [rowAll, rowW20_eq]

/-- The row of the `k`-th kind, read from the combined rows. -/
theorem rowW20_of_all (TR : ℕ → List (List ℤ)) {ws : List Atom} {k : ℕ} (hk : k < ws.length)
    (q : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) :
    rowW20 TR ws[k] q = (rowAll TR ws q).getD k [] := by
  rw [rowAll_eq, List.getD_eq_getElem?_getD, List.getElem?_map, List.getElem?_eq_getElem hk]
  rfl

end LoopEqualityProof
