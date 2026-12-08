module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell ch on hc, face by face -/

namespace KeyedStackings

theorem icheck_HC_CH_0 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HC_CH_1 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HC_CH_2 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HC_CH_3 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HC_CH_4 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HC_CH_5 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HC_CH_6 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HC_CH_7 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HC_CH_8 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HC_CH_9 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HC_CH_10 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_HC_CH_11 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_HC_CH_12 : faceOK iceHC iceCH iceExtra (iceHC.faces.getD 12 default) = true := by
  decide +kernel

theorem pairOK_iceHC_iceCH : pairOK iceHC iceCH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHC.faces.length = 13 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HC_CH_0
  · exact icheck_HC_CH_1
  · exact icheck_HC_CH_2
  · exact icheck_HC_CH_3
  · exact icheck_HC_CH_4
  · exact icheck_HC_CH_5
  · exact icheck_HC_CH_6
  · exact icheck_HC_CH_7
  · exact icheck_HC_CH_8
  · exact icheck_HC_CH_9
  · exact icheck_HC_CH_10
  · exact icheck_HC_CH_11
  · exact icheck_HC_CH_12

end KeyedStackings
