module

public import GoldbergRevisited.ChiralPentaMulti

@[expose] public section

/-!
# Controls for the chirality certificates on boxes

Each statement is a check that must fail, and does (`= false`, decided in the kernel):

* the sign test on a box that contains a zero of the polynomial;
* the search on a box that contains an achiral member (the right prisms of 5-XII and of 5-XIII-1, the achiral
  member of 5-XIII-0);
* the search of 5-XIV-1 and of 5-XIII-1 without their combinations (the combinations carry the proof there);
* a cover that leaves a gap between its two halves;
* extremality with the zero functional.
-/

namespace GoldbergRevisited

namespace Multi

/-- **control (a zero in the box)**: `x - y` on `0 < x`, `0 < y` -/
theorem control_nzB_zero : nzB ![.gt 0, .gt 0, .pt 0] [[[], [-1]], [[1]]] = false := by decide +kernel

/-- **control (a zero on a cut)**: `x - 1` on `0 < x < 2` fails, and passes on `1 < x < 2` -/
theorem control_nzB_cut : nzB ![.bnd 0 2, .pt 0, .pt 0] [[[-1]], [[1]]] = false ∧
    nzB ![.bnd 1 2, .pt 0, .pt 0] [[[-1]], [[1]]] = true := by decide +kernel

/-- **control (achiral member in the box)**: 5-XII on the face `a = 0`, the right prisms -/
theorem control_5XII_right : chkT gH cpM5XII wM5XII ![.pt 0, .gt 0, .pt 0] (.leaf []) = false := by
  decide +kernel

/-- **control (achiral member in the box)**: 5-XIII-0 on the line `h = 3 a` with `0 < τ < 2`, which contains the
achiral member `τ = 1` -/
theorem control_5XIII0_wide : chkT5 gL cpM5XIII0L wM5XIII0L ![.bnd 0 2, .pt 0, .pt 0] (.leaf []) = false := by
  decide +kernel

/-- **control (achiral members in the box)**: 5-XIII-1 on the whole face `a = 0`, which contains the right prisms
`h = 2 k` -/
theorem control_5XIII1_face : chkT gH cpM5XIII1 wM5XIII1 ![.pt 0, .gt 0, .gt 0] trM5XIII1 = false := by
  decide +kernel

/-- **control (the combination is needed)**: the search of 5-XIV-1 without its combination fails -/
theorem control_5XIV1_plain : chkT gH cpM5XIV1 wM5XIV1 bxM5XIV1 (.leaf []) = false := by decide +kernel

/-- **control (the combinations are needed)**: the search of 5-XIII-1 without its combinations fails -/
theorem control_5XIII1_plain : chkT gH cpM5XIII1 wM5XIII1 bxM5XIII1 (.leaf []) = false := by decide +kernel

/-- **control (a gap in the cover)**: two halves `x < 1` and `1 < x` do not cover `0 < x` -/
theorem control_gap :
    chkT gE cpM5VIII1 wM5VIII1 bxM5VIII1 (.splitO 0 1 1 (.leaf []) (.leaf [])) = false := by decide +kernel

/-- **control (extremality)**: the zero functional is rejected -/
theorem control_ext_zero : extB bxM5XII cpM5XII (fun _ => ![[], [], []]) = false := by decide +kernel

/-- **control (wrong witnesses)**: the functionals of 5-XIV-1 are not extremality witnesses for 5-XII, and the
check fails -/
theorem control_wrong_witness : chkT gH cpM5XII wM5XIV1 bxM5XII (.leaf []) = false := by decide +kernel

end Multi

end GoldbergRevisited
