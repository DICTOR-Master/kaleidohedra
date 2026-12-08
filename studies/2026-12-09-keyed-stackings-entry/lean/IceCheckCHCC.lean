module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell cc on ch, face by face -/

namespace KeyedStackings

theorem icheck_CH_CC_0 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CH_CC_1 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CH_CC_2 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CH_CC_3 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CH_CC_4 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CH_CC_5 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CH_CC_6 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CH_CC_7 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CH_CC_8 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CH_CC_9 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CH_CC_10 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CH_CC_11 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CH_CC_12 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CH_CC_13 : faceOK iceCH iceCC iceExtra (iceCH.faces.getD 13 default) = true := by
  decide +kernel

theorem pairOK_iceCH_iceCC : pairOK iceCH iceCC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCH.faces.length = 14 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CH_CC_0
  · exact icheck_CH_CC_1
  · exact icheck_CH_CC_2
  · exact icheck_CH_CC_3
  · exact icheck_CH_CC_4
  · exact icheck_CH_CC_5
  · exact icheck_CH_CC_6
  · exact icheck_CH_CC_7
  · exact icheck_CH_CC_8
  · exact icheck_CH_CC_9
  · exact icheck_CH_CC_10
  · exact icheck_CH_CC_11
  · exact icheck_CH_CC_12
  · exact icheck_CH_CC_13

end KeyedStackings
