module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell ch on hh, face by face -/

namespace KeyedStackings

theorem icheck_HH_CH_0 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HH_CH_1 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HH_CH_2 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HH_CH_3 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HH_CH_4 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HH_CH_5 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HH_CH_6 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HH_CH_7 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HH_CH_8 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HH_CH_9 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HH_CH_10 : faceOK iceHH iceCH iceExtra (iceHH.faces.getD 10 default) = true := by
  decide +kernel

theorem pairOK_iceHH_iceCH : pairOK iceHH iceCH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHH.faces.length = 11 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HH_CH_0
  · exact icheck_HH_CH_1
  · exact icheck_HH_CH_2
  · exact icheck_HH_CH_3
  · exact icheck_HH_CH_4
  · exact icheck_HH_CH_5
  · exact icheck_HH_CH_6
  · exact icheck_HH_CH_7
  · exact icheck_HH_CH_8
  · exact icheck_HH_CH_9
  · exact icheck_HH_CH_10

end KeyedStackings
