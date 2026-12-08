module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hc on hc, face by face -/

namespace KeyedStackings

theorem icheck_HC_HC_0 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HC_HC_1 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HC_HC_2 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HC_HC_3 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HC_HC_4 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HC_HC_5 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HC_HC_6 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HC_HC_7 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HC_HC_8 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HC_HC_9 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HC_HC_10 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_HC_HC_11 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_HC_HC_12 : faceOK iceHC iceHC iceExtra (iceHC.faces.getD 12 default) = true := by
  decide +kernel

theorem pairOK_iceHC_iceHC : pairOK iceHC iceHC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHC.faces.length = 13 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HC_HC_0
  · exact icheck_HC_HC_1
  · exact icheck_HC_HC_2
  · exact icheck_HC_HC_3
  · exact icheck_HC_HC_4
  · exact icheck_HC_HC_5
  · exact icheck_HC_HC_6
  · exact icheck_HC_HC_7
  · exact icheck_HC_HC_8
  · exact icheck_HC_HC_9
  · exact icheck_HC_HC_10
  · exact icheck_HC_HC_11
  · exact icheck_HC_HC_12

end KeyedStackings
