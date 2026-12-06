import GoldbergRevisited.PentaControls

open GoldbergRevisited

/-! Negative control, expected to FAIL: the slicing lemma applied with heights `0`, `2`, `1` (not in order). -/
example : tp oStd !₂[0, 0, 1] (fun _ => 0) (fun _ => 1) =
    tp oStd !₂[0, 0, 1] (fun _ => 0) (fun _ => 2) ∪ tp oStd !₂[0, 0, 1] (fun _ => 2) (fun _ => 1) :=
  tp_slice oStd !₂[0, 0, 1] (by intro i; norm_num) (by intro i; norm_num)
