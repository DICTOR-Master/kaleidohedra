module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell cc on hc, face by face -/

namespace KeyedStackings

theorem icheck_HC_CC_0 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HC_CC_1 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HC_CC_2 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HC_CC_3 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HC_CC_4 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HC_CC_5 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HC_CC_6 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HC_CC_7 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HC_CC_8 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HC_CC_9 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HC_CC_10 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_HC_CC_11 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_HC_CC_12 : faceOK iceHC iceCC iceExtra (iceHC.faces.getD 12 default) = true := by
  decide +kernel

theorem pairOK_iceHC_iceCC : pairOK iceHC iceCC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHC.faces.length = 13 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HC_CC_0
  · exact icheck_HC_CC_1
  · exact icheck_HC_CC_2
  · exact icheck_HC_CC_3
  · exact icheck_HC_CC_4
  · exact icheck_HC_CC_5
  · exact icheck_HC_CC_6
  · exact icheck_HC_CC_7
  · exact icheck_HC_CC_8
  · exact icheck_HC_CC_9
  · exact icheck_HC_CC_10
  · exact icheck_HC_CC_11
  · exact icheck_HC_CC_12

end KeyedStackings
