module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hc on cc, face by face -/

namespace KeyedStackings

theorem icheck_CC_HC_0 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CC_HC_1 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CC_HC_2 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CC_HC_3 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CC_HC_4 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CC_HC_5 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CC_HC_6 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CC_HC_7 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CC_HC_8 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CC_HC_9 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CC_HC_10 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CC_HC_11 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CC_HC_12 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CC_HC_13 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 13 default) = true := by
  decide +kernel

theorem icheck_CC_HC_14 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 14 default) = true := by
  decide +kernel

theorem icheck_CC_HC_15 : faceOK iceCC iceHC iceExtra (iceCC.faces.getD 15 default) = true := by
  decide +kernel

theorem pairOK_iceCC_iceHC : pairOK iceCC iceHC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCC.faces.length = 16 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CC_HC_0
  · exact icheck_CC_HC_1
  · exact icheck_CC_HC_2
  · exact icheck_CC_HC_3
  · exact icheck_CC_HC_4
  · exact icheck_CC_HC_5
  · exact icheck_CC_HC_6
  · exact icheck_CC_HC_7
  · exact icheck_CC_HC_8
  · exact icheck_CC_HC_9
  · exact icheck_CC_HC_10
  · exact icheck_CC_HC_11
  · exact icheck_CC_HC_12
  · exact icheck_CC_HC_13
  · exact icheck_CC_HC_14
  · exact icheck_CC_HC_15

end KeyedStackings
