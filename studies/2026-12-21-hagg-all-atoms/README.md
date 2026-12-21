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
