# Cell-contact sequences in closed form, proved in Lean (22 December 2026)

Study for DICTO's paper #138, "The Hägg Sum". With Claude (Anthropic).

## Purpose

The paper's cell-contact rule (Theorem 4) gives, for every c/h stacking of diamond, the number a(n) of atoms at
cell-contact distance n from an atom (two atoms are neighbours when their cells share a face; a(0) = 1). For cubic
diamond the paper states "the rule's counts equal 20n² − 10n + 6 for 1 ≤ n ≤ 200 (not proved here)". This study proves
that closed form, and those of 2H, 4H and 6H, in Lean 4 with Mathlib, so that they can enter an OEIS entry as proved
formulas (rule: prove before posting).

## Statements proved

All statements are about the count of the registered Lean entry (diamond-stacking-rules-lean):
`(StackingGeometry.TouchBall e a0 (n + 1) \ StackingGeometry.TouchBall e a0 n).ncard`, the number of atoms at distance
exactly n + 1 in walks from cell to touching cell, for an atom a0 (`IsAtom e a0`) of the stacking with Hägg signs e.
By `touch_shell_ncard` (from the entry's `touch_ball` and `neighbour_rule`) it equals the count of the cell-contact
network, `(CellContact.Ball e t0 (n + 1) \ CellContact.Ball e t0 n).ncard`. Nothing is re-defined.

| stacking, atoms | Lean theorem | closed form (n ≥ 1 unless said) |
|---|---|---|
| any, a(0) | `StackingGeometry.touch_count_zero` | a(0) = 1 |
| 3C cubic diamond, every atom | `touch_count_3C` (`CellContact.count_3C`) | a(n) = 20n² − 10n + 6 |
| 2H lonsdaleite, every atom | `touch_count_2H` (`count_2H`) | a(n) = 12n² − 6n + 5 |
| 4H, atoms of the h bilayers | `touch_count_hex4H` (`count_4H_2`, `count_4H_3`) | 4a(n) = 63n² − 30n + c, c = 20, 19, 12, 19 for n ≡ 0, 1, 2, 3 (mod 4) |
| 4H, atoms of the c bilayers | `touch_count_cub4H` (`count_4H_0`, `count_4H_1`) | 4a(n) = 63n² − 30n + c, c = 20 (n even), 23 (n odd) |
| 6H, lower atoms of the first c bilayer, upper atoms of the second | `touch_count_a6H` (`count_6H_0`, `count_6H_3`) | 3a(n) = 52n² − (24, 26, 22, 24, 26, 22)n + (15, 16, 10, 9, 13, 13) for n ≡ 0..5 (mod 6) |
| 6H, upper atoms of the first c bilayer, lower atoms of the second | `touch_count_b6H` (`count_6H_1`, `count_6H_2`) | 3a(n) = 52n² − (24, 20, 28)n + (15, 16, 22) for n ≡ 0, 1, 2 (mod 3) |
| 6H, atoms of the h bilayers | `touch_count_h6H` (`count_6H_4`, `count_6H_5`), `touch_start_h6H` | for n ≥ 6: 3a(n) = 52n² − (24, 26, 22, 24, 26, 22)n + (15, 13, 1, −3, 4, 10) for n ≡ 0..5 (mod 6); a(1..5) = 13, 54, 130, 245, 401 |

Exact Lean statement of the first target:

```lean
theorem StackingGeometry.touch_count_3C {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e3C a0) (n : ℕ) :
    ((TouchBall e3C a0 (n + 1) \ TouchBall e3C a0 n).ncard : ℤ) = 20 * ((n : ℤ) + 1) ^ 2 - 10 * ((n : ℤ) + 1) + 6
```

The words: `e3C = fun _ => true` (every Hägg sign +), `e2H k = decide (k % 2 = 0)` (signs alternate),
`e4H k = decide ((k + 1) % 4 < 2)` (+ + − −, letters c h), `e6H k = decide ((k + 1) % 6 < 3)` (+ + + − − −, letters c c h).
Bilayer k has its lower atoms in layer 2k and its upper atoms in layer 2k + 1; the kinds of atoms are given by the
layer modulo 4 (4H) or 6 (6H).

The forms agree with the fitted forms of the study 2026-12-22-hagg-oeis-candidates (fit_forms_2026-12-22.txt), which
were checked to n = 80 by computation; here they are proved for all n.

## Proof outline

1. The entry's `CellContact.four_count_succ` writes 4·a(n + 1) in the sums, over the layers first reached at each step m,
   of their number N(m), their costs K(m) and Q(m) = Σ (3κ(κ − 2) − w²).
2. The table of arrival steps d and costs κ is built bilayer by bilayer by `CellContact.next`. `next_shift`: the step
   commutes with adding constants to all d and all κ. Hence `run_periodic`: for a word of period P, once one period
   repeats up to added constants (a, b), every later row is a row of the first period plus multiples of (a, b).
   (3C: (1, 1) per bilayer; 2H: (2, 4) per 2 bilayers; 4H: (4, 6) per 4; 6H: (6, 8) per 6.)
3. So every row of the table is known in closed form (`f*` lemmas), the layers first reached at step m are four explicit
   layers for m beyond a short start (`dat*`, `data_3C`, `data_2H`), with explicit costs and Hägg sums, and N, K, Q and
   their partial sums are polynomials on each residue class (`nkq*`, `sumN*`, `sumK*`).
4. Substituting into `four_count_succ` gives the count (`cnt*`), a quadratic on each residue class of n.

3C and 2H are written by hand (CellContactClosed/Base.lean). For 4H and 6H the tables, layers and sums were found by
the script scripts/gen_closed.py and written out as Lean text; Lean checks every line (omega, ring, rfl), so the script
is not trusted.

## Controls

* `control_3C`: with the constant 7 in place of 6 the formula of cubic diamond is false. `control_2H`: the same with 6 for 5.
* `control_hex4H`, `control_cub4H`, `control_a6H`, `control_b6H`, `control_h6H`: the form of another kind of atom of the
  same stacking is false for the atom.
* Small distances for 4H and 6H are proved one by one from explicit layer lists (`cnts_*`), independently of the
  periodic part; the script asserts that its layers and sums reproduce the counts of Proposition 5 for n < 60 and the
  terms of the earlier study (results/fitted_forms.txt lists the first terms).

## Results

22 December 2026, job ccclosed-build (build machine, Lean v4.35.0-rc2, Mathlib v4.35.0-rc2): `lake build CellContactClosed`
completed without errors (Base 10 s, H4 79 s, H6a 69 s, H6b 81 s, H6h 94 s, root 2 s). `#print axioms` for the 16
theorems of CellContactClosed.lean and for `run_periodic`, `count_3C`, `count_2H`: each depends on `propext`,
`Classical.choice`, `Quot.sound` only (results/axioms.txt). No `sorry`, no `native_decide`, no new axiom; the kernel
tactic `decide` is used on closed finite statements (the first rows of the tables of 4H and 6H).

The seven controls are theorems of the same build. The fitted forms reported by the generator (results/fitted_forms.txt)
are those of fit_forms_2026-12-22.txt of the earlier study, kind by kind (c:0 = 3C, h:0 = 2H, ch:1 = hex4H, ch:0 = cub4H,
cch:0L/1U = a6H, cch:0U/1L = b6H, cch:2 = h6H, valid from n = 6).

## What is and is not proved

Proved: all five targets asked for (3C, 2H, 4H hexagonal, 4H cubic, the three 6H forms), for every n in the stated
range, for every atom of the stated kind, as statements about the entry's own count.
Not proved here: that the Lean count is the count of the paper's Voronoi cells beyond what the entry itself states
(the entry's fidelity notes apply unchanged); other polytypes; a general closed form for an arbitrary periodic word
(`run_periodic` is general, the layer lists are per word).

## Files

* lean/CellContactClosed/Base.lean: general lemmas, 3C, 2H.
* lean/CellContactClosed/H4.lean, H6a.lean, H6b.lean, H6h.lean: 4H and 6H (written by the script).
* lean/CellContactClosed.lean: the statements for the atoms as points of space, and the controls.
* scripts/gen_closed.py: the generator; results/fitted_forms.txt: its report; results/axioms.txt: `#print axioms`.

The modules build against the registered entry's modules (Mathlib v4.35.0-rc2) as an added library `CellContactClosed`.
