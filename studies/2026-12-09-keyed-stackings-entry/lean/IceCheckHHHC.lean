module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hc on hh, face by face -/

namespace KeyedStackings

theorem icheck_HH_HC_0 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HH_HC_1 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HH_HC_2 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HH_HC_3 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HH_HC_4 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HH_HC_5 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HH_HC_6 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HH_HC_7 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HH_HC_8 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HH_HC_9 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HH_HC_10 : faceOK iceHH iceHC iceExtra (iceHH.faces.getD 10 default) = true := by
  decide +kernel

theorem pairOK_iceHH_iceHC : pairOK iceHH iceHC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHH.faces.length = 11 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HH_HC_0
  · exact icheck_HH_HC_1
  · exact icheck_HH_HC_2
  · exact icheck_HH_HC_3
  · exact icheck_HH_HC_4
  · exact icheck_HH_HC_5
  · exact icheck_HH_HC_6
  · exact icheck_HH_HC_7
  · exact icheck_HH_HC_8
  · exact icheck_HH_HC_9
  · exact icheck_HH_HC_10

end KeyedStackings
