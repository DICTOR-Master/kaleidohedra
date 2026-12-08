module

public import KeyedStackings.MetalData

@[expose] public section

/-! # Kernel checks: the placements of the RD on the RD, face by face -/

namespace KeyedStackings

theorem check_rd_rd_0 : faceOK rd rd metalExtra (rd.faces.getD 0 default) = true := by
  decide +kernel

theorem check_rd_rd_1 : faceOK rd rd metalExtra (rd.faces.getD 1 default) = true := by
  decide +kernel

theorem check_rd_rd_2 : faceOK rd rd metalExtra (rd.faces.getD 2 default) = true := by
  decide +kernel

theorem check_rd_rd_3 : faceOK rd rd metalExtra (rd.faces.getD 3 default) = true := by
  decide +kernel

theorem check_rd_rd_4 : faceOK rd rd metalExtra (rd.faces.getD 4 default) = true := by
  decide +kernel

theorem check_rd_rd_5 : faceOK rd rd metalExtra (rd.faces.getD 5 default) = true := by
  decide +kernel

theorem check_rd_rd_6 : faceOK rd rd metalExtra (rd.faces.getD 6 default) = true := by
  decide +kernel

theorem check_rd_rd_7 : faceOK rd rd metalExtra (rd.faces.getD 7 default) = true := by
  decide +kernel

theorem check_rd_rd_8 : faceOK rd rd metalExtra (rd.faces.getD 8 default) = true := by
  decide +kernel

theorem check_rd_rd_9 : faceOK rd rd metalExtra (rd.faces.getD 9 default) = true := by
  decide +kernel

theorem check_rd_rd_10 : faceOK rd rd metalExtra (rd.faces.getD 10 default) = true := by
  decide +kernel

theorem check_rd_rd_11 : faceOK rd rd metalExtra (rd.faces.getD 11 default) = true := by
  decide +kernel

theorem pairOK_rd_rd : pairOK rd rd metalExtra = true := by
  apply List.all_of_getD _ default
  intro k hk
  have : rd.faces.length = 12 := by decide
  rw [this] at hk
  interval_cases k
  · exact check_rd_rd_0
  · exact check_rd_rd_1
  · exact check_rd_rd_2
  · exact check_rd_rd_3
  · exact check_rd_rd_4
  · exact check_rd_rd_5
  · exact check_rd_rd_6
  · exact check_rd_rd_7
  · exact check_rd_rd_8
  · exact check_rd_rd_9
  · exact check_rd_rd_10
  · exact check_rd_rd_11

end KeyedStackings
