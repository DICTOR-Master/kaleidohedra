import DodAngles.CuspForms1
import DodAngles.CuspForms2
import DodAngles.CuspForms3
import DodAngles.CuspForms4
import DodAngles.WinMain

/-! The literal corners of `CuspForms` are the middle cones `cone j` of the project (kernel check). -/

namespace DodAngles.Cusp

open HeptaAngles DodAngles

theorem corners_cone : corners (cone 0) = W0 ∧ corners (cone 3) = W3 ∧ corners (cone 4) = W4 ∧ corners (cone 5) = W5 ∧ corners (cone 7) = W7 ∧ corners (cone 8) = W8 ∧ corners (cone 10) = W10 ∧ corners (cone 11) = W11 ∧ corners (cone 12) = W12 ∧ corners (cone 13) = W13 ∧ corners (cone 14) = W14 ∧ corners (cone 15) = W15 ∧ corners (cone 16) = W16 ∧ corners (cone 17) = W17 ∧ corners (cone 18) = W18 ∧ corners (cone 19) = W19 ∧ corners (cone 20) = W20 ∧ corners (cone 21) = W21 ∧ corners (cone 22) = W22 ∧ corners (cone 25) = W25 ∧ corners (cone 26) = W26 ∧ corners (cone 27) = W27 ∧ corners (cone 28) = W28 ∧ corners (cone 29) = W29 ∧ corners (cone 30) = W30 ∧ corners (cone 31) = W31 ∧ corners (cone 32) = W32 ∧ corners (cone 33) = W33 ∧ corners (cone 34) = W34 ∧ corners (cone 36) = W36 ∧ corners (cone 37) = W37 ∧ corners (cone 38) = W38 ∧ corners (cone 40) = W40 ∧ corners (cone 41) = W41 ∧ corners (cone 42) = W42 ∧ corners (cone 43) = W43 ∧ corners (cone 44) = W44 ∧ corners (cone 45) = W45 ∧ corners (cone 47) = W47 ∧ corners (cone 49) = W49 ∧ corners (cone 50) = W50 ∧ corners (cone 51) = W51 ∧ corners (cone 52) = W52 ∧ corners (cone 55) = W55 ∧ corners (cone 56) = W56 ∧ corners (cone 57) = W57 ∧ corners (cone 58) = W58 ∧ corners (cone 59) = W59 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

end DodAngles.Cusp
