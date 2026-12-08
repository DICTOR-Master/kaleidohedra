module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hc on ch, face by face -/

namespace KeyedStackings

theorem icheck_CH_HC_0 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CH_HC_1 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CH_HC_2 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CH_HC_3 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CH_HC_4 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CH_HC_5 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CH_HC_6 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CH_HC_7 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CH_HC_8 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CH_HC_9 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CH_HC_10 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CH_HC_11 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CH_HC_12 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CH_HC_13 : faceOK iceCH iceHC iceExtra (iceCH.faces.getD 13 default) = true := by
  decide +kernel

theorem pairOK_iceCH_iceHC : pairOK iceCH iceHC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCH.faces.length = 14 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CH_HC_0
  · exact icheck_CH_HC_1
  · exact icheck_CH_HC_2
  · exact icheck_CH_HC_3
  · exact icheck_CH_HC_4
  · exact icheck_CH_HC_5
  · exact icheck_CH_HC_6
  · exact icheck_CH_HC_7
  · exact icheck_CH_HC_8
  · exact icheck_CH_HC_9
  · exact icheck_CH_HC_10
  · exact icheck_CH_HC_11
  · exact icheck_CH_HC_12
  · exact icheck_CH_HC_13

end KeyedStackings
