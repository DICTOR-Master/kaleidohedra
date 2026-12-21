# #138 last line: do all atoms' coordination sequences fix the polytype? (21 Dec 2026)

Question (#138: "The sequences of all atoms of a polytype together narrow the family further."): do the coordination
sequences of all atoms of a polytype together fix it, up to shift, turning over and changing every sign?

Method: by #138 Theorem 2 an atom's sequence is exactly its Hägg sums |w_k| up and |v_k| down. Every primitive Hägg word
of period n (rhombohedral ones included) was taken up to shift, turning over and changing every sign; for each, the
multiset over its atoms of (|w_k|, |v_k|), k ≤ 2n, both unordered (weakest data) and ordered. Script scripts/allatoms.py.
Controls: 200 random words give identical data for shifted, negated and reversed copies; 3C and 2H differ.

Result (dbb job allatoms2, FINAL ok): periods 1–23, 197,550 polytypes in all (1, 1, 1, 2, 3, 5, 8, 14, 21, 39, 62, 112, …,
92,204 at period 23): NO two different polytypes of the same period share their atom data, even unordered.
So, as DICTO understood it, the polytype is fixed by all its atoms' sequences, up to turning over and the other two
symmetries, to period 23. (A first run without the rhombohedral words, 1–22, also had none.)

Limits: polytypes of the same period only; evidence, not proof. Next: a proof, and the comparison across periods.

## Proof (draft, 22 Dec 2026): the atoms' sequences fix the polytype, across all periods

Setting as in #138 Theorem 2: the stacking is a periodic word s of signs ±1 with running sum S; the atom at layer i has
up-sums W_i(k) = |S_{i+k} − S_i| and down-sums V_i(k) = |S_i − S_{i−k}| (k ≥ 1), and its coordination sequence gives
exactly these two sequences (which one is up is not needed below). Let σ be the sum of s over one period.

Key fact. If a walk T(k) = S_{i+k} − S_i (or S_i − S_{i−k}) never takes a negative value, or never a positive one, then its
absolute value is ±T itself, and the steps of |T| read off s from layer i onwards (or backwards), up to changing every sign.
Call such a component *one-signed*. Any one-signed component therefore gives the whole periodic word, up to the three
allowed symmetries (shift, turning over, changing every sign), and so its period too.

Case σ = 0 (S bounded). Let h be the largest value taken by any component of any atom; h = max S − min S, the range.
A component reaches h only if its atom sits at a lowest or highest point of S, and then the walk from it never goes below
(or above) zero: it is one-signed. So: pick any component that reaches the largest value in the data; it is one-signed.

Case σ ≠ 0 (say σ > 0, else change every sign). Take any layer j, let M be the least value of S at or after j (it exists, S
drifts upwards), and let i be the last layer where S = M. Then S_{i+k} > S_i for all k ≥ 1, so W_i never returns to 0. A
walk with steps ±1 that never returns to 0 keeps one sign, so a component that never returns to 0 is one-signed, and one
exists. So: pick any component that never returns to 0.

In both cases the choice uses the data alone, and the chosen component gives the word. Hence the set of all atoms'
sequences (not even their multiplicities) fixes the polytype up to shift, turning over and changing every sign, whatever
the period. This explains the search (no collisions to period 23) and settles the comparison across periods.
Status: PROVED IN LEAN 22 Dec 2026 (lean/HaggAllAtoms.lean, theorem atoms_fix_polytype; standard axioms only; control control_no_sign_change shows the sign change cannot be dropped). Awaits DICTO's read.

## Palomar entry version 2 (22 Dec 2026)
Added to DICTOR-Master/diamond-stacking-rules-lean (PALOMAR-2026-12-20-000140) as module HaggAllAtoms; compared theorems now 15
(+ atoms_fix_polytype, control_no_sign_change). Commit 32580eb44f15558c24ef44241e18ff29603bba7c. Local comparator (job haggv2cmp):
con-ron (21592 declarations), NanoDa and Lean kernel accept, FINAL ok. Official gate (job haggatoms0v2, request_id haggatoms0v2):
status pass, stage complete, con-ron 21596 declarations and NanoDa accepted, peak 11.72 GiB, FINAL ok. Not submitted; DICTO submits.
