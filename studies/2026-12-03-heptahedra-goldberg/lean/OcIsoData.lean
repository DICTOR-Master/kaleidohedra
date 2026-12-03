module

public import Mathlib

@[expose] public section

/-! Swap-graph certificates (found by search; checked by the kernel in `OcBuilds.lean`). -/

namespace DictoHeptahedraProof

def piO0 : List ℕ := [0, 4, 2, 6, 1, 5, 3, 7]
def piInvO0 : List ℕ := [0, 4, 2, 6, 1, 5, 3, 7]
def piC0 : List ℕ := [0, 17, 14, 6, 3, 23, 20, 9, 12, 7, 1, 15, 18, 10, 4, 21, 5, 19, 22, 11, 2, 13, 16, 8]
def piInvC0 : List ℕ := [0, 10, 20, 4, 14, 16, 3, 9, 23, 7, 13, 19, 8, 21, 2, 11, 22, 1, 12, 17, 6, 15, 18, 5]

end DictoHeptahedraProof
