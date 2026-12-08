module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell ch on ch, face by face -/

namespace KeyedStackings

theorem icheck_CH_CH_0 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CH_CH_1 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CH_CH_2 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CH_CH_3 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CH_CH_4 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CH_CH_5 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CH_CH_6 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CH_CH_7 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CH_CH_8 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CH_CH_9 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CH_CH_10 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CH_CH_11 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CH_CH_12 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CH_CH_13 : faceOK iceCH iceCH iceExtra (iceCH.faces.getD 13 default) = true := by
  decide +kernel

theorem pairOK_iceCH_iceCH : pairOK iceCH iceCH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCH.faces.length = 14 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CH_CH_0
  · exact icheck_CH_CH_1
  · exact icheck_CH_CH_2
  · exact icheck_CH_CH_3
  · exact icheck_CH_CH_4
  · exact icheck_CH_CH_5
  · exact icheck_CH_CH_6
  · exact icheck_CH_CH_7
  · exact icheck_CH_CH_8
  · exact icheck_CH_CH_9
  · exact icheck_CH_CH_10
  · exact icheck_CH_CH_11
  · exact icheck_CH_CH_12
  · exact icheck_CH_CH_13

end KeyedStackings
