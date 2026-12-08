module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell cc on hh, face by face -/

namespace KeyedStackings

theorem icheck_HH_CC_0 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HH_CC_1 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HH_CC_2 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HH_CC_3 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HH_CC_4 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HH_CC_5 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HH_CC_6 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HH_CC_7 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HH_CC_8 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HH_CC_9 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HH_CC_10 : faceOK iceHH iceCC iceExtra (iceHH.faces.getD 10 default) = true := by
  decide +kernel

theorem pairOK_iceHH_iceCC : pairOK iceHH iceCC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHH.faces.length = 11 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HH_CC_0
  · exact icheck_HH_CC_1
  · exact icheck_HH_CC_2
  · exact icheck_HH_CC_3
  · exact icheck_HH_CC_4
  · exact icheck_HH_CC_5
  · exact icheck_HH_CC_6
  · exact icheck_HH_CC_7
  · exact icheck_HH_CC_8
  · exact icheck_HH_CC_9
  · exact icheck_HH_CC_10

end KeyedStackings
