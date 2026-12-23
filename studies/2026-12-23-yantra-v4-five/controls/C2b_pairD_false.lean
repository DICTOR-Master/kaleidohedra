import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
-- companion of C2 (it must succeed): the check is decided false, not merely stuck
example : ¬ PairOK (lo1 dataD.c dataD.r) (hi1 dataD.c dataD.r) 10 12 := by decide +kernel
