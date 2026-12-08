module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hh on ch, face by face -/

namespace KeyedStackings

theorem icheck_CH_HH_0 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_CH_HH_1 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_CH_HH_2 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_CH_HH_3 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_CH_HH_4 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_CH_HH_5 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_CH_HH_6 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_CH_HH_7 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_CH_HH_8 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_CH_HH_9 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_CH_HH_10 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 10 default) = true := by
  decide +kernel

theorem icheck_CH_HH_11 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 11 default) = true := by
  decide +kernel

theorem icheck_CH_HH_12 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 12 default) = true := by
  decide +kernel

theorem icheck_CH_HH_13 : faceOK iceCH iceHH iceExtra (iceCH.faces.getD 13 default) = true := by
  decide +kernel

theorem pairOK_iceCH_iceHH : pairOK iceCH iceHH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceCH.faces.length = 14 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_CH_HH_0
  · exact icheck_CH_HH_1
  · exact icheck_CH_HH_2
  · exact icheck_CH_HH_3
  · exact icheck_CH_HH_4
  · exact icheck_CH_HH_5
  · exact icheck_CH_HH_6
  · exact icheck_CH_HH_7
  · exact icheck_CH_HH_8
  · exact icheck_CH_HH_9
  · exact icheck_CH_HH_10
  · exact icheck_CH_HH_11
  · exact icheck_CH_HH_12
  · exact icheck_CH_HH_13

end KeyedStackings
