module

public import KeyedStackings.Statement

@[expose] public section

/-! # Ice: placements and admitted placements of one cell on another, counted by the kernel -/

namespace KeyedStackings

theorem ice_counts_cc_cc' :
    ((allPlacements iceCC iceCC).length, (allAdmitted iceCC iceCC).length) = (480, 318) := by
  decide +kernel

theorem ice_counts_cc_hh' :
    ((allPlacements iceCC iceHH).length, (allAdmitted iceCC iceHH).length) = (144, 0) := by
  decide +kernel

theorem ice_counts_cc_hc' :
    ((allPlacements iceCC iceHC).length, (allAdmitted iceCC iceHC).length) = (216, 72) := by
  decide +kernel

theorem ice_counts_cc_ch' :
    ((allPlacements iceCC iceCH).length, (allAdmitted iceCC iceCH).length) = (408, 228) := by
  decide +kernel

theorem ice_counts_hh_cc' :
    ((allPlacements iceHH iceCC).length, (allAdmitted iceHH iceCC).length) = (144, 0) := by
  decide +kernel

theorem ice_counts_hh_hh' :
    ((allPlacements iceHH iceHH).length, (allAdmitted iceHH iceHH).length) = (156, 66) := by
  decide +kernel

theorem ice_counts_hh_hc' :
    ((allPlacements iceHH iceHC).length, (allAdmitted iceHH iceHC).length) = (150, 42) := by
  decide +kernel

theorem ice_counts_hh_ch' :
    ((allPlacements iceHH iceCH).length, (allAdmitted iceHH iceCH).length) = (150, 6) := by
  decide +kernel

end KeyedStackings
