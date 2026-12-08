module

public import KeyedStackings.IceData

@[expose] public section

/-! # Kernel checks: the placements of the ice cell hh on hh, face by face -/

namespace KeyedStackings

theorem icheck_HH_HH_0 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 0 default) = true := by
  decide +kernel

theorem icheck_HH_HH_1 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 1 default) = true := by
  decide +kernel

theorem icheck_HH_HH_2 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 2 default) = true := by
  decide +kernel

theorem icheck_HH_HH_3 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 3 default) = true := by
  decide +kernel

theorem icheck_HH_HH_4 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 4 default) = true := by
  decide +kernel

theorem icheck_HH_HH_5 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 5 default) = true := by
  decide +kernel

theorem icheck_HH_HH_6 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 6 default) = true := by
  decide +kernel

theorem icheck_HH_HH_7 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 7 default) = true := by
  decide +kernel

theorem icheck_HH_HH_8 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 8 default) = true := by
  decide +kernel

theorem icheck_HH_HH_9 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 9 default) = true := by
  decide +kernel

theorem icheck_HH_HH_10 : faceOK iceHH iceHH iceExtra (iceHH.faces.getD 10 default) = true := by
  decide +kernel

theorem pairOK_iceHH_iceHH : pairOK iceHH iceHH iceExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : iceHH.faces.length = 11 := by decide
  rw [this] at hk
  interval_cases k
  · exact icheck_HH_HH_0
  · exact icheck_HH_HH_1
  · exact icheck_HH_HH_2
  · exact icheck_HH_HH_3
  · exact icheck_HH_HH_4
  · exact icheck_HH_HH_5
  · exact icheck_HH_HH_6
  · exact icheck_HH_HH_7
  · exact icheck_HH_HH_8
  · exact icheck_HH_HH_9
  · exact icheck_HH_HH_10

end KeyedStackings
