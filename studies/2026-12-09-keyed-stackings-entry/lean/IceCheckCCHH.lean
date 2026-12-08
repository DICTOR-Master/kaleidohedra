module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hh on cc, face by face -/

namespace KeyedStackings

theorem icheck_CC_HH_0 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CC_HH_1 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CC_HH_2 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CC_HH_3 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CC_HH_4 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CC_HH_5 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CC_HH_6 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CC_HH_7 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CC_HH_8 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CC_HH_9 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CC_HH_10 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CC_HH_11 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CC_HH_12 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CC_HH_13 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 13 default) = true := by
  decide +kernel

theorem icheck_CC_HH_14 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 14 default) = true := by
  decide +kernel

theorem icheck_CC_HH_15 : faceOK iceCC iceHH iceExtra (iceCC.faces.getD 15 default) = true := by
  decide +kernel

theorem pairOK_iceCC_iceHH : pairOK iceCC iceHH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCC.faces.length = 16 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CC_HH_0
  · exact icheck_CC_HH_1
  · exact icheck_CC_HH_2
  · exact icheck_CC_HH_3
  · exact icheck_CC_HH_4
  · exact icheck_CC_HH_5
  · exact icheck_CC_HH_6
  · exact icheck_CC_HH_7
  · exact icheck_CC_HH_8
  · exact icheck_CC_HH_9
  · exact icheck_CC_HH_10
  · exact icheck_CC_HH_11
  · exact icheck_CC_HH_12
  · exact icheck_CC_HH_13
  · exact icheck_CC_HH_14
  · exact icheck_CC_HH_15

end KeyedStackings
