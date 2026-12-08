module

public import KeyedStackings.Statement

@[expose] public section

/-! # Ice: placements and admitted placements of one cell on another, counted by the kernel -/

namespace KeyedStackings

theorem ice_counts_hc_cc' :
    ((allPlacements iceHC iceCC).length, (allAdmitted iceHC iceCC).length) = (216, 72) := by
  decide +kernel

theorem ice_counts_hc_hh' :
    ((allPlacements iceHC iceHH).length, (allAdmitted iceHC iceHH).length) = (150, 42) := by
  decide +kernel

theorem ice_counts_hc_hc' :
    ((allPlacements iceHC iceHC).length, (allAdmitted iceHC iceHC).length) = (168, 60) := by
  decide +kernel

theorem ice_counts_hc_ch' :
    ((allPlacements iceHC iceCH).length, (allAdmitted iceHC iceCH).length) = (198, 72) := by
  decide +kernel

theorem ice_counts_ch_cc' :
    ((allPlacements iceCH iceCC).length, (allAdmitted iceCH iceCC).length) = (408, 228) := by
  decide +kernel

theorem ice_counts_ch_hh' :
    ((allPlacements iceCH iceHH).length, (allAdmitted iceCH iceHH).length) = (150, 6) := by
  decide +kernel

theorem ice_counts_ch_hc' :
    ((allPlacements iceCH iceHC).length, (allAdmitted iceCH iceHC).length) = (198, 72) := by
  decide +kernel

theorem ice_counts_ch_ch' :
    ((allPlacements iceCH iceCH).length, (allAdmitted iceCH iceCH).length) = (360, 180) := by
  decide +kernel

end KeyedStackings
