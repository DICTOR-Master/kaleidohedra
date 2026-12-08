module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell ch on cc, face by face -/

namespace KeyedStackings

theorem icheck_CC_CH_0 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CC_CH_1 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CC_CH_2 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CC_CH_3 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CC_CH_4 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CC_CH_5 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CC_CH_6 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CC_CH_7 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CC_CH_8 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CC_CH_9 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CC_CH_10 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CC_CH_11 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CC_CH_12 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CC_CH_13 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 13 default) = true := by
  decide +kernel

theorem icheck_CC_CH_14 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 14 default) = true := by
  decide +kernel

theorem icheck_CC_CH_15 : faceOK iceCC iceCH iceExtra (iceCC.faces.getD 15 default) = true := by
  decide +kernel

theorem pairOK_iceCC_iceCH : pairOK iceCC iceCH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCC.faces.length = 16 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CC_CH_0
  · exact icheck_CC_CH_1
  · exact icheck_CC_CH_2
  · exact icheck_CC_CH_3
  · exact icheck_CC_CH_4
  · exact icheck_CC_CH_5
  · exact icheck_CC_CH_6
  · exact icheck_CC_CH_7
  · exact icheck_CC_CH_8
  · exact icheck_CC_CH_9
  · exact icheck_CC_CH_10
  · exact icheck_CC_CH_11
  · exact icheck_CC_CH_12
  · exact icheck_CC_CH_13
  · exact icheck_CC_CH_14
  · exact icheck_CC_CH_15

end KeyedStackings
