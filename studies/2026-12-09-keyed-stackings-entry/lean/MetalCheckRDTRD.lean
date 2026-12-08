module

public import KeyedStackings.MetalData

@[expose] public section

/-! # Kernel checks: the placements of the TRD on the RD, face by face -/

namespace KeyedStackings

theorem check_rd_trd_0 : faceOK rd trd metalExtra (rd.faces.getD 0 default) = true := by
  decide +kernel

theorem check_rd_trd_1 : faceOK rd trd metalExtra (rd.faces.getD 1 default) = true := by
  decide +kernel

theorem check_rd_trd_2 : faceOK rd trd metalExtra (rd.faces.getD 2 default) = true := by
  decide +kernel

theorem check_rd_trd_3 : faceOK rd trd metalExtra (rd.faces.getD 3 default) = true := by
  decide +kernel

theorem check_rd_trd_4 : faceOK rd trd metalExtra (rd.faces.getD 4 default) = true := by
  decide +kernel

theorem check_rd_trd_5 : faceOK rd trd metalExtra (rd.faces.getD 5 default) = true := by
  decide +kernel

theorem check_rd_trd_6 : faceOK rd trd metalExtra (rd.faces.getD 6 default) = true := by
  decide +kernel

theorem check_rd_trd_7 : faceOK rd trd metalExtra (rd.faces.getD 7 default) = true := by
  decide +kernel

theorem check_rd_trd_8 : faceOK rd trd metalExtra (rd.faces.getD 8 default) = true := by
  decide +kernel

theorem check_rd_trd_9 : faceOK rd trd metalExtra (rd.faces.getD 9 default) = true := by
  decide +kernel

theorem check_rd_trd_10 : faceOK rd trd metalExtra (rd.faces.getD 10 default) = true := by
  decide +kernel

theorem check_rd_trd_11 : faceOK rd trd metalExtra (rd.faces.getD 11 default) = true := by
  decide +kernel

theorem pairOK_rd_trd : pairOK rd trd metalExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : rd.faces.length = 12 := by decide
  rw [this] at hk
  interval_cases k
  · exact check_rd_trd_0
  · exact check_rd_trd_1
  · exact check_rd_trd_2
  · exact check_rd_trd_3
  · exact check_rd_trd_4
  · exact check_rd_trd_5
  · exact check_rd_trd_6
  · exact check_rd_trd_7
  · exact check_rd_trd_8
  · exact check_rd_trd_9
  · exact check_rd_trd_10
  · exact check_rd_trd_11

end KeyedStackings
