module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hh on hc, face by face -/

namespace KeyedStackings

theorem icheck_HC_HH_0 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HC_HH_1 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HC_HH_2 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HC_HH_3 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HC_HH_4 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HC_HH_5 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HC_HH_6 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HC_HH_7 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HC_HH_8 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HC_HH_9 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HC_HH_10 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_HC_HH_11 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_HC_HH_12 : faceOK iceHC iceHH iceExtra (iceHC.faces.getD 12 default) = true := by
  decide +kernel

theorem pairOK_iceHC_iceHH : pairOK iceHC iceHH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHC.faces.length = 13 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HC_HH_0
  · exact icheck_HC_HH_1
  · exact icheck_HC_HH_2
  · exact icheck_HC_HH_3
  · exact icheck_HC_HH_4
  · exact icheck_HC_HH_5
  · exact icheck_HC_HH_6
  · exact icheck_HC_HH_7
  · exact icheck_HC_HH_8
  · exact icheck_HC_HH_9
  · exact icheck_HC_HH_10
  · exact icheck_HC_HH_11
  · exact icheck_HC_HH_12

end KeyedStackings
