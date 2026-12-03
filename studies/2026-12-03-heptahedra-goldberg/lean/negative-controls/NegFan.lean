-- NEGATIVE CONTROL (must FAIL to compile): the icosahedron build with the direction of corner 0 reversed (it becomes the
-- direction of another corner, so cones overlap and walls no longer separate). Expected: the kernel evaluates the certificate
-- check to false, so `decide` fails.
import DictoHeptahedra

open DictoHeptahedraProof

def badIco : BData := { icoData with dirs := zvNeg (icoData.dir 0) :: icoData.dirs.tail }

theorem neg_check : checkBuild badIco 20 = true := by decide +kernel
