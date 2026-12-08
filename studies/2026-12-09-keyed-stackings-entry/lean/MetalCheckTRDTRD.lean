module

public import KeyedStackings.MetalData

@[expose] public section

/-! # Kernel checks: the placements of the TRD on the TRD, face by face -/

namespace KeyedStackings

theorem check_trd_trd_0 : faceOK trd trd metalExtra (trd.faces.getD 0 default) = true := by
  decide +kernel

theorem check_trd_trd_1 : faceOK trd trd metalExtra (trd.faces.getD 1 default) = true := by
  decide +kernel

theorem check_trd_trd_2 : faceOK trd trd metalExtra (trd.faces.getD 2 default) = true := by
  decide +kernel

theorem check_trd_trd_3 : faceOK trd trd metalExtra (trd.faces.getD 3 default) = true := by
  decide +kernel

theorem check_trd_trd_4 : faceOK trd trd metalExtra (trd.faces.getD 4 default) = true := by
  decide +kernel

theorem check_trd_trd_5 : faceOK trd trd metalExtra (trd.faces.getD 5 default) = true := by
  decide +kernel

theorem check_trd_trd_6 : faceOK trd trd metalExtra (trd.faces.getD 6 default) = true := by
  decide +kernel

theorem check_trd_trd_7 : faceOK trd trd metalExtra (trd.faces.getD 7 default) = true := by
  decide +kernel

theorem check_trd_trd_8 : faceOK trd trd metalExtra (trd.faces.getD 8 default) = true := by
  decide +kernel

theorem check_trd_trd_9 : faceOK trd trd metalExtra (trd.faces.getD 9 default) = true := by
  decide +kernel

theorem check_trd_trd_10 : faceOK trd trd metalExtra (trd.faces.getD 10 default) = true := by
  decide +kernel

theorem check_trd_trd_11 : faceOK trd trd metalExtra (trd.faces.getD 11 default) = true := by
  decide +kernel

theorem pairOK_trd_trd : pairOK trd trd metalExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : trd.faces.length = 12 := by decide
  rw [this] at hk
  interval_cases k
  · exact check_trd_trd_0
  · exact check_trd_trd_1
  · exact check_trd_trd_2
  · exact check_trd_trd_3
  · exact check_trd_trd_4
  · exact check_trd_trd_5
  · exact check_trd_trd_6
  · exact check_trd_trd_7
  · exact check_trd_trd_8
  · exact check_trd_trd_9
  · exact check_trd_trd_10
  · exact check_trd_trd_11

end KeyedStackings
