module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell cc on cc, face by face -/

namespace KeyedStackings

theorem icheck_CC_CC_0 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CC_CC_1 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CC_CC_2 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CC_CC_3 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CC_CC_4 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CC_CC_5 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CC_CC_6 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CC_CC_7 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CC_CC_8 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CC_CC_9 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CC_CC_10 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CC_CC_11 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CC_CC_12 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CC_CC_13 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 13 default) = true := by
  decide +kernel

theorem icheck_CC_CC_14 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 14 default) = true := by
  decide +kernel

theorem icheck_CC_CC_15 : faceOK iceCC iceCC iceExtra (iceCC.faces.getD 15 default) = true := by
  decide +kernel

theorem pairOK_iceCC_iceCC : pairOK iceCC iceCC iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCC.faces.length = 16 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CC_CC_0
  · exact icheck_CC_CC_1
  · exact icheck_CC_CC_2
  · exact icheck_CC_CC_3
  · exact icheck_CC_CC_4
  · exact icheck_CC_CC_5
  · exact icheck_CC_CC_6
  · exact icheck_CC_CC_7
  · exact icheck_CC_CC_8
  · exact icheck_CC_CC_9
  · exact icheck_CC_CC_10
  · exact icheck_CC_CC_11
  · exact icheck_CC_CC_12
  · exact icheck_CC_CC_13
  · exact icheck_CC_CC_14
  · exact icheck_CC_CC_15

end KeyedStackings
