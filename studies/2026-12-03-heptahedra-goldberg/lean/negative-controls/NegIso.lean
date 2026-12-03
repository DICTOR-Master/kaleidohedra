-- NEGATIVE CONTROL (must FAIL to compile): the C240 certificate composed with the transposition of the Goldberg vertices
-- 0 and 1 (inverse adjusted, so only the adjacency test can fail). Expected: the kernel evaluates the check to false.
import DictoHeptahedra

open DictoHeptahedraProof

def badPi : List ℕ := piD1.map fun x => if x = 0 then 1 else if x = 1 then 0 else x
def badInv : List ℕ := (piInvD1.set 0 (piInvD1.getD 1 0)).set 1 (piInvD1.getD 0 0)

theorem neg_iso : isoOk dodData 60 1 (by norm_num) 240 tiPoly.chNbrs badPi badInv = true := by decide +kernel
